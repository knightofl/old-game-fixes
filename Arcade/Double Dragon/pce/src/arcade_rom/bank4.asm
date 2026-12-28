; Bank 4 of the arcade ROM ($4000-$7FFF), HuCard banks 24-25. The game reads tables and data here at their old addresses; words are high byte first.
; The 6809 code between them is never run. It stays because some routines of the original read behind the end of a table.

        .segment "ARC4"

; 6809 code 4000-4078, not run: col_map_check (code3/bank4.asm)
        .byte $34,$7E,$CE,$0B,$4A,$86,$0B,$1F,$8B,$0F,$4A,$0F,$4B,$0F,$4C,$0F
        .byte $4D,$0F,$6E,$0F,$6F,$0F,$70,$0F,$71,$9F,$54,$8E,$0B,$31,$DC,$35
        .byte $D3,$33,$DD,$35,$DC,$3B,$D3,$39,$DD,$3B,$96,$3D,$84,$FF,$27,$08
        .byte $00,$3E,$00,$41,$00,$44,$00,$47,$BD,$40,$7F,$DC,$37,$F3,$40,$79
        .byte $DD,$4E,$DC,$39,$F3,$40,$7B,$DD,$50,$DC,$3B,$F3,$40,$7B,$F3,$40
        .byte $7D,$DD,$52,$BD,$40,$AF,$BD,$45,$07,$DC,$4E,$B3,$40,$79,$DD,$4E
        .byte $DC,$50,$B3,$40,$7B,$DD,$50,$DC,$52,$B3,$40,$7B,$B3,$40,$7D,$DD
        .byte $52,$DC,$52,$93,$50,$DD,$52,$35,$FE

; constant offset between the object position and the point tested: X + 2
col_bias_x:
        .dbyt $0002                      ; 4079

; Y + 6
col_bias_y:
        .dbyt $0006                      ; 407B

; height + 0
col_bias_z:
        .dbyt $0000                      ; 407D

; 6809 code 407F-40A5, not run: col_get_move_dir (code3/bank4.asm)
        .byte $10,$8E,$40,$A6,$DC,$31,$10,$93,$37,$2C,$04,$31,$22,$20,$04,$26
        .byte $02,$31,$21,$DC,$33,$10,$93,$39,$2F,$04,$31,$26,$20,$04,$26,$02
        .byte $31,$23,$A6,$A4,$97,$59,$39

; rows: to the back, same depth, to the front; columns: left, same, right
col_dir_tbl:
        .byte $08,$01,$02                ; 40A6  back: back left, back, back right
        .byte $07,$00,$03                ; 40A9  left, none, right
        .byte $06,$05,$04                ; 40AC  front left, front, front right

; 6809 code 40AF-412F, not run: col_test_map (code3/bank4.asm), col_get_probe (code3/bank4.asm)
        .byte $C6,$01,$D7,$58,$BD,$40,$E6,$4D,$27,$24,$BD,$41,$54,$10,$AE,$9F
        .byte $0B,$56,$BD,$41,$A7,$BD,$41,$E0,$4D,$27,$03,$BD,$42,$51,$9E,$56
        .byte $30,$02,$9F,$56,$EC,$9F,$0B,$56,$10,$83,$FF,$FF,$26,$DF,$0C,$58
        .byte $D6,$58,$C1,$05,$25,$CE,$39,$8E,$0B,$31,$86,$03,$D6,$58,$5A,$3D
        .byte $CB,$0D,$3A,$A6,$84,$AA,$01,$AA,$02,$27,$35,$E6,$84,$1D,$D3,$4E
        .byte $DD,$5A,$E6,$01,$1D,$D3,$50,$DD,$5E,$E6,$02,$1D,$D3,$52,$93,$5E
        .byte $83,$00,$01,$DD,$60,$8E,$41,$30,$D6,$59,$58,$58,$3A,$DC,$5A,$E3
        .byte $84,$2A,$03,$CC,$00,$00,$DD,$5A,$DC,$5E,$E3,$02,$DD,$5E,$86,$FF
        .byte $39

; step ahead in X and Y for col_move_dir 0-8: 6 pixels across, 4 in depth
col_lookahead:
        .dbyt $0000,$0000                ; 4130  no move
        .dbyt $0000,$0004                ; 4134  to the back
        .dbyt $0006,$0004                ; 4138  back right
        .dbyt $0006,$0000                ; 413C  right
        .dbyt $0006,$FFFC                ; 4140  front right
        .dbyt $0000,$FFFC                ; 4144  to the front
        .dbyt $FFFA,$FFFC                ; 4148  front left
        .dbyt $FFFA,$0000                ; 414C  left
        .dbyt $FFFA,$0004                ; 4150  back left

; 6809 code 4154-4316, not run: col_find_list (code3/bank4.asm), col_give_up (code3/bank4.asm), col_load_box (code3/bank4.asm), col_inside_box
; (code3/bank4.asm), col_respond (code3/bank4.asm)
        .byte $DC,$60,$D3,$5E,$C6,$80,$3D,$34,$06,$DC,$5A,$58,$49,$48,$1F,$89
        .byte $4F,$E3,$E1,$C3,$47,$80,$1F,$01,$EC,$84,$26,$03,$BD,$41,$A1,$DC
        .byte $60,$D3,$5E,$4F,$54,$54,$54,$58,$E3,$84,$1F,$01,$10,$AE,$84,$10
        .byte $9F,$56,$8E,$0B,$31,$96,$37,$81,$20,$25,$03,$BD,$41,$A1,$96,$3B
        .byte $26,$03,$BD,$41,$A1,$81,$04,$25,$03,$BD,$41,$A1,$39,$35,$10,$12
        .byte $35,$10,$39,$EC,$22,$DD,$64,$EC,$24,$93,$64,$DD,$66,$A6,$29,$84
        .byte $C0,$81,$40,$24,$0E,$EC,$A4,$93,$64,$DD,$62,$DC,$5A,$93,$5E,$DD
        .byte $5C,$20,$18,$26,$0E,$EC,$A4,$D3,$64,$DD,$62,$DC,$5A,$D3,$5E,$DD
        .byte $5C,$20,$08,$EC,$A4,$DD,$62,$DC,$5A,$DD,$5C,$39,$4F,$E6,$28,$26
        .byte $01,$4C,$34,$06,$4F,$E6,$27,$26,$01,$4C,$34,$06,$4F,$E6,$26,$26
        .byte $01,$4C,$34,$06,$DC,$62,$10,$93,$5C,$2E,$4E,$E3,$E4,$10,$93,$5C
        .byte $2F,$47,$DC,$64,$10,$93,$5E,$2E,$40,$E3,$62,$10,$93,$5E,$2F,$39
        .byte $DC,$66,$10,$93,$60,$2E,$32,$E3,$64,$10,$93,$60,$2F,$2B,$D6,$5D
        .byte $D0,$63,$D7,$69,$E6,$26,$5A,$D0,$69,$D7,$6B,$D6,$5F,$D0,$65,$D7
        .byte $6A,$E6,$27,$5A,$D0,$6A,$D7,$6C,$D6,$61,$D0,$67,$D7,$6D,$E6,$28
        .byte $5A,$D0,$6D,$D7,$68,$86,$FF,$20,$01,$4F,$32,$66,$39,$C6,$06,$A6
        .byte $2A,$8E,$0B,$68,$44,$25,$04,$6F,$84,$6A,$84,$30,$01,$5A,$26,$F4
        .byte $BD,$43,$29,$5D,$27,$18,$81,$07,$26,$0F,$F6,$0A,$F8,$C4,$C1,$10
        .byte $27,$00,$9F,$C1,$C1,$10,$27,$00,$99,$97,$4A,$7E,$43,$16,$86,$01
        .byte $8E,$0B,$68,$E6,$84,$27,$16,$E1,$86,$22,$3F,$4C,$81,$06,$26,$F7
        .byte $4F,$34,$06,$D3,$52,$DD,$52,$35,$06,$D3,$60,$DD,$60,$9E,$54,$A6
        .byte $88,$15,$85,$40,$27,$14,$8E,$41,$30,$D6,$59,$58,$58,$3A,$DC,$4E
        .byte $E3,$84,$DD,$4E,$DC,$5A,$E3,$84,$DD,$5A,$A6,$29,$84,$0F,$81,$04
        .byte $24,$01,$4F,$BD,$44,$CA,$0C,$6F,$20,$48,$A6,$29,$84,$0F,$81,$0F
        .byte $26,$05,$BD,$44,$9A,$20,$3B,$81,$0E,$26,$08,$9E,$54,$A6,$01,$81
        .byte $02,$24,$2F,$A6,$29,$84,$0F,$81,$0D,$26,$1A,$9E,$54,$A6,$01,$81
        .byte $02,$25,$12,$DC,$5E,$10,$83,$00,$48,$24,$0A,$96,$59,$81,$03,$27
        .byte $11,$81,$07,$27,$0D,$BD,$43,$43,$20,$08,$8E,$43,$17,$D6,$59,$58
        .byte $AD,$95,$39

; reaction per col_move_dir 0-7; used only by the unreachable code at $430E, and direction 8 is missing
col_dir_reactions:
        .dbyt $4343                      ; 4317  col_push_nearest
        .dbyt $4363                      ; 4319  col_push_y_down
        .dbyt $43FD                      ; 431B  col_push_xy_low
        .dbyt $4406                      ; 431D  col_push_x_down
        .dbyt $4427                      ; 431F  col_push_x_low_y_high
        .dbyt $442F                      ; 4321  col_push_y_up
        .dbyt $4468                      ; 4323  col_push_xy_high
        .dbyt $4470                      ; 4325  col_push_x_up
        .dbyt $4491                      ; 4327  col_push_x_high_y_low

; 6809 code 4329-433D, not run: col_is_zone (code3/bank4.asm)
        .byte $8E,$43,$3E,$A6,$29,$84,$0F,$C6,$FF,$A1,$84,$27,$07,$30,$01,$E1
        .byte $84,$26,$F6,$5F,$39

col_zone_types:
        .byte $04,$05,$06,$07,$FF        ; 433E

; 6809 code 4343-43EA, not run: col_push_nearest (code3/bank4.asm), col_push_y_down (code3/bank4.asm), col_snap_ladder (code3/bank4.asm)
        .byte $8E,$44,$06,$96,$69,$91,$6A,$23,$05,$8E,$43,$63,$96,$6A,$91,$6B
        .byte $23,$05,$8E,$44,$70,$96,$6B,$91,$6C,$23,$03,$8E,$44,$2F,$6E,$84
        .byte $4F,$D6,$6A,$C1,$FF,$26,$03,$BD,$45,$CF,$34,$06,$10,$8C,$57,$73
        .byte $26,$0A,$9E,$54,$A6,$84,$84,$0F,$81,$02,$27,$3C,$A6,$29,$84,$0F
        .byte $27,$18,$81,$04,$24,$14,$0C,$71,$BD,$44,$CA,$BD,$43,$BE,$10,$8C
        .byte $57,$73,$26,$12,$86,$0F,$97,$4A,$20,$0C,$0C,$70,$86,$02,$97,$4B
        .byte $A6,$61,$8B,$01,$A7,$61,$DC,$50,$A3,$E4,$DD,$50,$DC,$5E,$A3,$E4
        .byte $DD,$5E,$DC,$52,$A3,$E4,$DD,$52,$32,$62,$39,$8E,$43,$EB,$CC,$FF
        .byte $FF,$10,$AC,$84,$27,$09,$30,$04,$10,$A3,$84,$26,$F4,$20,$04,$EC
        .byte $02,$DD,$4E,$8E,$41,$30,$D6,$59,$58,$58,$3A,$DC,$50,$E3,$02,$DD
        .byte $50,$DC,$52,$E3,$02,$DD,$52,$39

; ladders: box, X the climber is set to; ends with FFFF
col_ladder_tbl:
        .dbyt col_box_4F75               ; 43EB  mission 1, left ladder of the building
        .dbyt $020A                      ; 43ED
        .dbyt col_box_4FC2               ; 43EF  mission 1, right ladder of the building
        .dbyt $030A                      ; 43F1
        .dbyt col_box_5844               ; 43F3  mission 2, ladder in the factory
        .dbyt $07AE                      ; 43F5
        .dbyt col_box_5773               ; 43F7  mission 2, narrow ladder right of the striped wall
        .dbyt $0618                      ; 43F9
        .dbyt $FFFF                      ; 43FB

; 6809 code 43FD-44E6, not run: col_push_xy_low, col_push_x_down (code3/bank4.asm), col_push_x_low_y_high, col_push_y_up (code3/bank4.asm),
; col_push_xy_high, col_push_x_up (code3/bank4.asm), col_push_x_high_y_low, col_ramp (code3/bank4.asm), col_report (code3/bank4.asm)
        .byte $96,$69,$91,$6A,$25,$03,$7E,$43,$63,$4F,$D6,$69,$C1,$FF,$26,$03
        .byte $BD,$45,$CF,$CB,$01,$34,$06,$DC,$4E,$A3,$E4,$DD,$4E,$DC,$5A,$A3
        .byte $E1,$DD,$5A,$86,$01,$97,$4B,$0C,$70,$39,$96,$69,$91,$6C,$25,$D9
        .byte $20,$00,$D6,$6C,$C1,$FF,$26,$03,$BD,$45,$CF,$10,$8C,$57,$CB,$26
        .byte $0A,$9E,$54,$A6,$84,$84,$0F,$81,$02,$27,$1F,$4F,$CB,$01,$34,$06
        .byte $0C,$70,$DC,$50,$E3,$E4,$DD,$50,$DC,$5E,$E3,$E4,$DD,$5E,$DC,$52
        .byte $E3,$E4,$DD,$52,$32,$62,$86,$08,$97,$4B,$39,$96,$6C,$91,$6B,$25
        .byte $C1,$20,$00,$4F,$D6,$6B,$C1,$FF,$26,$03,$BD,$45,$CF,$CB,$01,$34
        .byte $06,$DC,$4E,$E3,$E4,$DD,$4E,$DC,$5A,$E3,$E1,$DD,$5A,$86,$04,$97
        .byte $4B,$0C,$70,$39,$96,$6B,$91,$6A,$25,$D9,$7E,$43,$63,$D6,$6C,$C1
        .byte $FF,$26,$03,$BD,$45,$CF,$4F,$C3,$00,$01,$34,$06,$0C,$6E,$DC,$50
        .byte $E3,$E4,$DD,$50,$DC,$5E,$E3,$E4,$DD,$5E,$DC,$52,$E3,$E4,$83,$00
        .byte $01,$DD,$52,$DC,$60,$83,$00,$01,$DD,$60,$32,$62,$39,$4D,$27,$02
        .byte $97,$4A,$8E,$44,$E7,$48,$30,$86,$A6,$01,$D6,$58,$5A,$27,$04,$44
        .byte $5A,$26,$FC,$E6,$84,$AA,$C5,$A7,$C5,$39

; per type: offset of the result byte from col_surface, bit of probe 1
col_report_tbl:
        .byte $03,$80                    ; 44E7  0 ordinary floor: col_floor b7-b4
        .byte $03,$08                    ; 44E9  1-3 climbable front: col_floor b3-b0
        .byte $03,$08                    ; 44EB
        .byte $03,$08                    ; 44ED
        .byte $00,$00                    ; 44EF  4-7 zones: nothing to report here
        .byte $00,$00                    ; 44F1
        .byte $00,$00                    ; 44F3
        .byte $00,$00                    ; 44F5
        .byte $02,$80                    ; 44F7  8-C special surface: col_floor2 b7-b4, tested by the callers next to col_floor
        .byte $02,$80                    ; 44F9
        .byte $02,$80                    ; 44FB
        .byte $02,$80                    ; 44FD
        .byte $02,$80                    ; 44FF
        .byte $00,$00                    ; 4501  D-F: type only, no support bit
        .byte $00,$00                    ; 4503
        .byte $00,$00                    ; 4505

; 6809 code 4507-453A, not run: col_test_items (code3/bank4.asm)
        .byte $8E,$07,$5B,$9F,$56,$C6,$10,$34,$04,$6D,$84,$2A,$1A,$A6,$88,$17
        .byte $8E,$45,$3B,$C6,$FF,$A1,$84,$27,$08,$30,$05,$E1,$84,$26,$F6,$20
        .byte $06,$10,$AE,$03,$AD,$98,$01,$9E,$56,$30,$88,$21,$9F,$56,$35,$04
        .byte $5A,$26,$D4,$39

; 5 bytes per kind: item kind, routine, box relative to the item; ends with FF
col_item_tbl:
        .byte $01                        ; 453B  kind 1 = lift
        .dbyt $4546                      ; 453C  col_test_item
        .dbyt col_item1_box              ; 453E
        .byte $04                        ; 4540  kind 4 = crate
        .dbyt $45AC                      ; 4541  col_test_item4
        .dbyt col_item4_box              ; 4543
        .byte $FF                        ; 4545

; 6809 code 4546-45B8, not run: col_test_item (code3/bank4.asm), col_load_item_box (code3/bank4.asm), col_test_item4 (code3/bank4.asm)
        .byte $C6,$01,$D7,$58,$BD,$40,$E6,$4D,$27,$0C,$BD,$45,$65,$BD,$41,$E0
        .byte $4D,$27,$03,$BD,$42,$51,$0C,$58,$D6,$58,$C1,$05,$25,$E6,$39,$9E
        .byte $56,$EC,$06,$E3,$22,$DD,$64,$EC,$08,$E3,$24,$93,$64,$D3,$64,$DD
        .byte $66,$A6,$29,$84,$C0,$81,$40,$24,$10,$EC,$04,$E3,$A4,$93,$64,$DD
        .byte $62,$DC,$5A,$93,$5E,$DD,$5C,$20,$1C,$26,$10,$EC,$04,$E3,$A4,$D3
        .byte $64,$DD,$62,$DC,$5A,$D3,$5E,$DD,$5C,$20,$0A,$EC,$04,$E3,$A4,$DD
        .byte $62,$DC,$5A,$DD,$5C,$39,$9E,$56,$E6,$88,$1B,$C4,$7F,$26,$03,$BD
        .byte $45,$46,$39

; box of the lift: X, Y, height relative to the item
col_item1_box:
        .dbyt $FFF4,$FFE4,$FFF0          ; 45B9  X - 12, Y - 28, height - 16
        .byte $48,$1A,$10,$48,$01        ; 45BF  72 wide, 26 deep, 16 high; form 1, type 8; only the top counts

; box of a crate
col_item4_box:
        .dbyt $0000,$0000,$0000          ; 45C4
        .byte $18,$10,$18,$8B,$1F        ; 45CA  24 wide, 16 deep, 24 high; upright, type B; all sides but the bottom count

; 6809 code 45CF-45E3, not run: col_error_hang (code3/bank4.asm)
        .byte $34,$16,$AE,$64,$CC,$25,$32,$FD,$21,$D0,$F7,$21,$D2,$35,$06,$12
        .byte $12,$12,$7E,$45,$DE

; Leftover of an older build up to $47FF: not executed and not read
        .byte $35,$10,$39,$8A,$02,$97,$00,$CC,$00,$00,$93,$03,$DD,$03,$EC,$24 ; 45E4
        .byte $A3,$04,$DD,$01,$2A,$0D,$96,$00,$8A,$01,$97,$00,$CC,$00,$00,$93 ; 45F4
        .byte $01,$DD,$01,$35,$FE,$34,$7E,$10,$9E,$00,$0F,$00,$EC,$26,$A3,$06 ; 4604
        .byte $DD,$03,$2A,$0D,$96,$00,$8A,$02,$97,$00,$CC,$00,$00,$93,$03,$DD ; 4614
        .byte $03,$EC,$24,$A3,$04,$DD,$01,$2A,$0D,$96,$00,$8A,$01,$97,$00,$CC ; 4624
        .byte $00,$00,$93,$01,$DD,$01,$EC,$28,$A3,$08,$DD,$05,$2A,$0D,$96,$00 ; 4634
        .byte $8A,$04,$97,$00,$CC,$00,$00,$93,$05,$DD,$05,$35,$FE,$34,$7E,$32 ; 4644
        .byte $71,$BD,$45,$D6,$BD,$46,$A2,$25,$3D,$D6,$02,$0D,$01,$27,$02,$C6 ; 4654
        .byte $FF,$4F,$ED,$E4,$D6,$04,$0D,$03,$27,$02,$C6,$FF,$4F,$ED,$62,$E3 ; 4664
        .byte $E4,$ED,$64,$E6,$61,$96,$00,$27,$06,$81,$03,$27,$02,$E6,$63,$86 ; 4674
        .byte $40,$3D,$10,$AE,$64,$BD,$48,$B0,$ED,$64,$10,$8E,$46,$9E,$96,$00 ; 4684
        .byte $A6,$A6,$AB,$65,$1C,$FE,$32,$6F,$35,$FE,$00,$40,$C0,$80,$32,$7C ; 4694
        .byte $EC,$04,$ED,$E4,$EC,$06,$E3,$08,$ED,$62,$EC,$E4,$C3,$00,$20,$81 ; 46A4
        .byte $FF,$27,$25,$10,$93,$3C,$25,$20,$DC,$3C,$C3,$01,$20,$10,$A3,$E4 ; 46B4
        .byte $25,$16,$EC,$62,$C3,$00,$20,$81,$FF,$27,$0D,$10,$93,$3F,$25,$08 ; 46C4
        .byte $DC,$3F,$C3,$01,$20,$10,$A3,$62,$32,$64,$39,$34,$34,$32,$7B,$BD ; 46D4
        .byte $45,$D6,$96,$00,$1F,$89,$48,$48,$48,$84,$08,$97,$00,$58,$C4,$04 ; 46E4
        .byte $DA,$00,$D7,$00,$DC,$01,$10,$93,$03,$25,$0F,$0C,$00,$0C,$00,$44 ; 46F4
        .byte $56,$10,$93,$03,$24,$0F,$0C,$00,$20,$0B,$DC,$03,$44,$56,$10,$93 ; 4704
        .byte $01,$24,$02,$0C,$00,$10,$8E,$47,$25,$D6,$00,$A6,$A5,$32,$65,$35 ; 4714
        .byte $B4,$00,$20,$40,$20,$80,$60,$40,$60,$00,$E0,$C0,$E0,$80,$A0,$C0 ; 4724
        .byte $A0,$34,$66,$32,$7F,$EE,$88,$2D,$A6,$02,$84,$7F,$81,$7F,$10,$27 ; 4734
        .byte $00,$7F,$10,$8E,$02,$81,$B6,$03,$A1,$81,$10,$10,$24,$00,$72,$C6 ; 4744
        .byte $08,$3D,$31,$AB,$A6,$88,$16,$84,$06,$27,$0C,$E6,$41,$E7,$A4,$84 ; 4754
        .byte $02,$27,$08,$A6,$42,$20,$06,$A6,$01,$A7,$A4,$A6,$02,$A7,$21,$EC ; 4764
        .byte $04,$ED,$22,$EC,$06,$ED,$24,$EC,$08,$ED,$26,$A6,$88,$1B,$84,$3F ; 4774
        .byte $81,$06,$27,$16,$81,$0A,$27,$12,$81,$08,$27,$0E,$86,$07,$26,$22 ; 4784
        .byte $A6,$01,$81,$04,$25,$1C,$81,$08,$24,$18,$A6,$01,$81,$02,$25,$08 ; 4794
        .byte $A6,$41,$81,$01,$26,$0C,$27,$04,$81,$00,$27,$06,$A6,$A4,$8A,$80 ; 47A4
        .byte $A7,$A4,$CE,$03,$81,$B6,$03,$A1,$C6,$02,$3D,$10,$AF,$CB,$7C,$03 ; 47B4
        .byte $A1,$32,$61,$35,$E6,$34,$36,$D6,$35,$C1,$04,$24,$07,$8E,$00,$31 ; 47C4
        .byte $A7,$85,$0C,$35,$35,$B6,$CC,$00,$00,$A3,$0F,$ED,$0F,$39,$67,$0F ; 47D4
        .byte $66,$88,$10,$39,$A6,$0F,$2B,$0A,$81,$01,$24,$12,$CC,$01,$00,$ED ; 47E4
        .byte $0F,$39,$EC,$0F,$83,$00,$00,$25,$05,$CC,$FF,$00 ; 47F4

; LIVE DATA to $73E6: the boxes of the map collision, in four groups (missions 1-4), each group = grids, lists, boxes.
; How a position becomes boxes: v = Y + height of the probe. Row v / 256 (1-3) and column X / 128 give the pointer to a grid here,
; the grid gives one list for each strip of 8 lines of v, the list names the boxes that can matter there.
; col_block_tbl: 3 rows (v = 01xx, 02xx, 03xx) of 64 pointers, one per 128 pixels of X; 0 = no boxes here.
; col_grid_xxxx: 32 pointers to lists, entry = (v & $FF) / 8.
; col_list_xxxx: pointers to boxes, ends with FFFF; 382 lists for 100 grids. The order matters: each push changes the position for the next.
; col_box_xxxx, 11 bytes, 179 boxes:
; +0 word X of the left side at the front, +2 word Y of the front side, +4 word Y + height of the bottom,
; +6 size in X, +7 size in depth, +8 size in height (0 = 256; only +6 has that),
; +9 b7-b6 form: 0 = left and right side run to the right with the depth (45 degrees), 1 = to the left, 2 = upright, 3 not used;
; b5-b4 always 0; b3-b0 surface type 0-F, meaning of each at $4251 (used: 0-A, D, F),
; +A sides that push out or carry: b0 top, b1 left, b2 front, b3 right, b4 back, b5 bottom (no box has b5).
; Typical: $01 = floor (top $0100 = street level), $04 = house wall behind the street, $10 = front limit of the walk, $00 = zone.
; The boxes are the shapes seen in the picture: a wall box is drawn at Y + height, so its bottom line is the foot of the wall on the screen.
col_block_tbl:
        .dbyt $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 4800
        .dbyt $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 4810
        .dbyt col_grid_58F4              ; 4820  X 0800, Y+height 01xx
        .dbyt col_grid_5934              ; 4822  X 0880, Y+height 01xx
        .dbyt col_grid_5974              ; 4824  X 0900, Y+height 01xx
        .dbyt col_grid_59B4              ; 4826  X 0980, Y+height 01xx
        .dbyt col_grid_5A74              ; 4828  X 0A00, Y+height 01xx
        .dbyt col_grid_5AB4              ; 482A  X 0A80, Y+height 01xx
        .dbyt col_grid_5B74              ; 482C  X 0B00, Y+height 01xx
        .dbyt col_grid_5BB4              ; 482E  X 0B80, Y+height 01xx
        .dbyt col_grid_5C74              ; 4830  X 0C00, Y+height 01xx
        .dbyt col_grid_5CB4              ; 4832  X 0C80, Y+height 01xx
        .dbyt col_grid_5DF4              ; 4834  X 0D00, Y+height 01xx
        .dbyt col_grid_5E34              ; 4836  X 0D80, Y+height 01xx
        .dbyt col_grid_5E74              ; 4838  X 0E00, Y+height 01xx
        .dbyt col_grid_5EB4              ; 483A  X 0E80, Y+height 01xx
        .dbyt col_grid_5F74              ; 483C  X 0F00, Y+height 01xx
        .dbyt col_grid_5FB4              ; 483E  X 0F80, Y+height 01xx
        .dbyt col_grid_6074              ; 4840  X 1000, Y+height 01xx
        .dbyt col_grid_60B4              ; 4842  X 1080, Y+height 01xx
        .dbyt col_grid_6174              ; 4844  X 1100, Y+height 01xx
        .dbyt col_grid_61B4              ; 4846  X 1180, Y+height 01xx
        .dbyt col_grid_6274              ; 4848  X 1200, Y+height 01xx
        .dbyt col_grid_62B4              ; 484A  X 1280, Y+height 01xx
        .dbyt col_grid_6374              ; 484C  X 1300, Y+height 01xx
        .dbyt col_grid_63B4              ; 484E  X 1380, Y+height 01xx
        .dbyt col_grid_6474              ; 4850  X 1400, Y+height 01xx
        .dbyt col_grid_64B4              ; 4852  X 1480, Y+height 01xx
        .dbyt col_grid_6BFB              ; 4854  X 1500, Y+height 01xx
        .dbyt col_grid_6C3B              ; 4856  X 1580, Y+height 01xx
        .dbyt col_grid_6C7B              ; 4858  X 1600, Y+height 01xx
        .dbyt col_grid_6CBB              ; 485A  X 1680, Y+height 01xx
        .dbyt col_grid_6CFB              ; 485C  X 1700, Y+height 01xx
        .dbyt col_grid_6D3B              ; 485E  X 1780, Y+height 01xx
        .dbyt col_grid_6D7B              ; 4860  X 1800, Y+height 01xx
        .dbyt col_grid_6DBB              ; 4862  X 1880, Y+height 01xx
        .dbyt col_grid_6DFB              ; 4864  X 1900, Y+height 01xx
        .dbyt col_grid_6E3B              ; 4866  X 1980, Y+height 01xx
        .dbyt col_grid_6E7B              ; 4868  X 1A00, Y+height 01xx
        .dbyt col_grid_6EBB              ; 486A  X 1A80, Y+height 01xx
        .dbyt col_grid_6F7B              ; 486C  X 1B00, Y+height 01xx
        .dbyt col_grid_6FBB              ; 486E  X 1B80, Y+height 01xx
        .dbyt $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 4870
        .dbyt col_grid_4980              ; 4880  X 0000, Y+height 02xx
        .dbyt col_grid_49C0              ; 4882  X 0080, Y+height 02xx
        .dbyt col_grid_4A00              ; 4884  X 0100, Y+height 02xx
        .dbyt col_grid_4A40              ; 4886  X 0180, Y+height 02xx
        .dbyt col_grid_4B00              ; 4888  X 0200, Y+height 02xx
        .dbyt col_grid_4B40              ; 488A  X 0280, Y+height 02xx
        .dbyt col_grid_4C00              ; 488C  X 0300, Y+height 02xx
        .dbyt col_grid_4C40              ; 488E  X 0380, Y+height 02xx
        .dbyt col_grid_4D00              ; 4890  X 0400, Y+height 02xx
        .dbyt col_grid_4D40              ; 4892  X 0480, Y+height 02xx
        .dbyt col_grid_503B              ; 4894  X 0500, Y+height 02xx
        .dbyt col_grid_507B              ; 4896  X 0580, Y+height 02xx
        .dbyt col_grid_513B              ; 4898  X 0600, Y+height 02xx
        .dbyt col_grid_517B              ; 489A  X 0680, Y+height 02xx
        .dbyt col_grid_523B              ; 489C  X 0700, Y+height 02xx
        .dbyt col_grid_527B              ; 489E  X 0780, Y+height 02xx
        .dbyt col_grid_533B              ; 48A0  X 0800, Y+height 02xx
        .dbyt col_grid_537B              ; 48A2  X 0880, Y+height 02xx
        .dbyt col_grid_59F4              ; 48A4  X 0900, Y+height 02xx
        .dbyt col_grid_5A34              ; 48A6  X 0980, Y+height 02xx
        .dbyt col_grid_5AF4              ; 48A8  X 0A00, Y+height 02xx
        .dbyt col_grid_5B34              ; 48AA  X 0A80, Y+height 02xx
        .dbyt col_grid_5BF4              ; 48AC  X 0B00, Y+height 02xx
        .dbyt col_grid_5C34              ; 48AE  X 0B80, Y+height 02xx
        .dbyt col_grid_5CF4              ; 48B0  X 0C00, Y+height 02xx
        .dbyt col_grid_5D34              ; 48B2  X 0C80, Y+height 02xx
        .dbyt col_grid_5D74              ; 48B4  X 0D00, Y+height 02xx
        .dbyt col_grid_5DB4              ; 48B6  X 0D80, Y+height 02xx
        .dbyt col_grid_5EF4              ; 48B8  X 0E00, Y+height 02xx
        .dbyt col_grid_5F34              ; 48BA  X 0E80, Y+height 02xx
        .dbyt col_grid_5FF4              ; 48BC  X 0F00, Y+height 02xx
        .dbyt col_grid_6034              ; 48BE  X 0F80, Y+height 02xx
        .dbyt col_grid_60F4              ; 48C0  X 1000, Y+height 02xx
        .dbyt col_grid_6134              ; 48C2  X 1080, Y+height 02xx
        .dbyt col_grid_61F4              ; 48C4  X 1100, Y+height 02xx
        .dbyt col_grid_6234              ; 48C6  X 1180, Y+height 02xx
        .dbyt col_grid_62F4              ; 48C8  X 1200, Y+height 02xx
        .dbyt col_grid_6334              ; 48CA  X 1280, Y+height 02xx
        .dbyt col_grid_63F4              ; 48CC  X 1300, Y+height 02xx
        .dbyt col_grid_6434              ; 48CE  X 1380, Y+height 02xx
        .dbyt col_grid_64F4              ; 48D0  X 1400, Y+height 02xx
        .dbyt col_grid_6534              ; 48D2  X 1480, Y+height 02xx
        .dbyt $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 48D4
        .dbyt $0000,$0000                ; 48E4
        .dbyt col_grid_6EFB              ; 48E8  X 1A00, Y+height 02xx
        .dbyt col_grid_6F3B              ; 48EA  X 1A80, Y+height 02xx
        .dbyt col_grid_6FFB              ; 48EC  X 1B00, Y+height 02xx
        .dbyt col_grid_703B              ; 48EE  X 1B80, Y+height 02xx
        .dbyt $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 48F0
        .dbyt $0000,$0000                ; 4900
        .dbyt col_grid_4A80              ; 4904  X 0100, Y+height 03xx
        .dbyt col_grid_4AC0              ; 4906  X 0180, Y+height 03xx
        .dbyt col_grid_4B80              ; 4908  X 0200, Y+height 03xx
        .dbyt col_grid_4BC0              ; 490A  X 0280, Y+height 03xx
        .dbyt col_grid_4C80              ; 490C  X 0300, Y+height 03xx
        .dbyt col_grid_4CC0              ; 490E  X 0380, Y+height 03xx
        .dbyt $0000,$0000                ; 4910
        .dbyt col_grid_50BB              ; 4914  X 0500, Y+height 03xx
        .dbyt col_grid_50FB              ; 4916  X 0580, Y+height 03xx
        .dbyt col_grid_51BB              ; 4918  X 0600, Y+height 03xx
        .dbyt col_grid_51FB              ; 491A  X 0680, Y+height 03xx
        .dbyt col_grid_52BB              ; 491C  X 0700, Y+height 03xx
        .dbyt col_grid_52FB              ; 491E  X 0780, Y+height 03xx
        .dbyt col_grid_53BB              ; 4920  X 0800, Y+height 03xx
        .dbyt col_grid_53FB              ; 4922  X 0880, Y+height 03xx
        .dbyt $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 4924
        .dbyt $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 4934
        .dbyt $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 4944
        .dbyt $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 4954
        .dbyt $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 4964
        .dbyt $0000,$0000,$0000,$0000,$0000,$0000 ; 4974

; X 0000-007F, Y+height 0200-02FF
col_grid_4980:
        .dbyt col_list_4D94              ; 4980
        .dbyt col_list_4D8E              ; 4982
        .dbyt col_list_4D8E              ; 4984
        .dbyt col_list_4D8A              ; 4986
        .dbyt col_list_4D8A              ; 4988
        .dbyt col_list_4D8A              ; 498A
        .dbyt col_list_4D8A              ; 498C
        .dbyt col_list_4D84              ; 498E
        .dbyt col_list_4D84              ; 4990
        .dbyt col_list_4D80              ; 4992
        .dbyt col_list_4D80              ; 4994
        .dbyt col_list_4D80              ; 4996
        .dbyt col_list_4D80              ; 4998
        .dbyt col_list_4D80              ; 499A
        .dbyt col_list_4D80              ; 499C
        .dbyt col_list_4D80              ; 499E
        .dbyt col_list_4D80              ; 49A0
        .dbyt col_list_4D80              ; 49A2
        .dbyt col_list_4D80              ; 49A4
        .dbyt col_list_4D80              ; 49A6
        .dbyt col_list_4D80              ; 49A8
        .dbyt col_list_4D80              ; 49AA
        .dbyt col_list_4D80              ; 49AC
        .dbyt col_list_4D80              ; 49AE
        .dbyt col_list_4D80              ; 49B0
        .dbyt col_list_4D80              ; 49B2
        .dbyt col_list_4D80              ; 49B4
        .dbyt col_list_4D80              ; 49B6
        .dbyt col_list_4D80              ; 49B8
        .dbyt col_list_4D80              ; 49BA
        .dbyt col_list_4D80              ; 49BC
        .dbyt col_list_4D80              ; 49BE

; X 0080-00FF, Y+height 0200-02FF
col_grid_49C0:
        .dbyt col_list_4DAC              ; 49C0
        .dbyt col_list_4DA6              ; 49C2
        .dbyt col_list_4DA6              ; 49C4
        .dbyt col_list_4DA2              ; 49C6
        .dbyt col_list_4DA2              ; 49C8
        .dbyt col_list_4DA2              ; 49CA
        .dbyt col_list_4DA2              ; 49CC
        .dbyt col_list_4D9C              ; 49CE
        .dbyt col_list_4D9C              ; 49D0
        .dbyt col_list_4D98              ; 49D2
        .dbyt col_list_4D98              ; 49D4
        .dbyt col_list_4D98              ; 49D6
        .dbyt col_list_4D98              ; 49D8
        .dbyt col_list_4D98              ; 49DA
        .dbyt col_list_4D98              ; 49DC
        .dbyt col_list_4D98              ; 49DE
        .dbyt col_list_4D98              ; 49E0
        .dbyt col_list_4D98              ; 49E2
        .dbyt col_list_4D98              ; 49E4
        .dbyt col_list_4D98              ; 49E6
        .dbyt col_list_4D98              ; 49E8
        .dbyt col_list_4D98              ; 49EA
        .dbyt col_list_4D98              ; 49EC
        .dbyt col_list_4D98              ; 49EE
        .dbyt col_list_4D98              ; 49F0
        .dbyt col_list_4D98              ; 49F2
        .dbyt col_list_4D98              ; 49F4
        .dbyt col_list_4D98              ; 49F6
        .dbyt col_list_4D98              ; 49F8
        .dbyt col_list_4D98              ; 49FA
        .dbyt col_list_4D98              ; 49FC
        .dbyt col_list_4D98              ; 49FE

; X 0100-017F, Y+height 0200-02FF
col_grid_4A00:
        .dbyt col_list_4DC4              ; 4A00
        .dbyt col_list_4DBE              ; 4A02
        .dbyt col_list_4DBE              ; 4A04
        .dbyt col_list_4DBA              ; 4A06
        .dbyt col_list_4DBA              ; 4A08
        .dbyt col_list_4DBA              ; 4A0A
        .dbyt col_list_4DBA              ; 4A0C
        .dbyt col_list_4DB4              ; 4A0E
        .dbyt col_list_4DB4              ; 4A10
        .dbyt col_list_4DB0              ; 4A12
        .dbyt col_list_4DB0              ; 4A14
        .dbyt col_list_4DB0              ; 4A16
        .dbyt col_list_4DB0              ; 4A18
        .dbyt col_list_4DB0              ; 4A1A
        .dbyt col_list_4DB0              ; 4A1C
        .dbyt col_list_4DB0              ; 4A1E
        .dbyt col_list_4DB0              ; 4A20
        .dbyt col_list_4DB0              ; 4A22
        .dbyt col_list_4DB0              ; 4A24
        .dbyt col_list_4DB0              ; 4A26
        .dbyt col_list_4DB0              ; 4A28
        .dbyt col_list_4DB0              ; 4A2A
        .dbyt col_list_4DB0              ; 4A2C
        .dbyt col_list_4DB0              ; 4A2E
        .dbyt col_list_4DB0              ; 4A30
        .dbyt col_list_4DB0              ; 4A32
        .dbyt col_list_4DB0              ; 4A34
        .dbyt col_list_4DB0              ; 4A36
        .dbyt col_list_4DB0              ; 4A38
        .dbyt col_list_4DB0              ; 4A3A
        .dbyt col_list_4DB0              ; 4A3C
        .dbyt col_list_4DB0              ; 4A3E

; X 0180-01FF, Y+height 0200-02FF
col_grid_4A40:
        .dbyt col_list_4DEE              ; 4A40
        .dbyt col_list_4DE8              ; 4A42
        .dbyt col_list_4DE8              ; 4A44
        .dbyt col_list_4DE4              ; 4A46
        .dbyt col_list_4DE4              ; 4A48
        .dbyt col_list_4DE4              ; 4A4A
        .dbyt col_list_4DE4              ; 4A4C
        .dbyt col_list_4DDC              ; 4A4E
        .dbyt col_list_4DDC              ; 4A50
        .dbyt col_list_4DD6              ; 4A52
        .dbyt col_list_4DD6              ; 4A54
        .dbyt col_list_4DD6              ; 4A56
        .dbyt col_list_4DD6              ; 4A58
        .dbyt col_list_4DD6              ; 4A5A
        .dbyt col_list_4DD6              ; 4A5C
        .dbyt col_list_4DD6              ; 4A5E
        .dbyt col_list_4DD6              ; 4A60
        .dbyt col_list_4DD6              ; 4A62
        .dbyt col_list_4DD6              ; 4A64
        .dbyt col_list_4DD6              ; 4A66
        .dbyt col_list_4DD6              ; 4A68
        .dbyt col_list_4DD6              ; 4A6A
        .dbyt col_list_4DD6              ; 4A6C
        .dbyt col_list_4DCE              ; 4A6E
        .dbyt col_list_4DCE              ; 4A70
        .dbyt col_list_4DC8              ; 4A72
        .dbyt col_list_4DC8              ; 4A74
        .dbyt col_list_4DC8              ; 4A76
        .dbyt col_list_4DC8              ; 4A78
        .dbyt col_list_4DC8              ; 4A7A
        .dbyt col_list_4DC8              ; 4A7C
        .dbyt col_list_4DC8              ; 4A7E

; X 0100-017F, Y+height 0300-03FF
col_grid_4A80:
        .dbyt col_list_4DF2              ; 4A80
        .dbyt col_list_4DF2              ; 4A82
        .dbyt col_list_4DF2              ; 4A84
        .dbyt col_list_4DF2              ; 4A86
        .dbyt col_list_4DF2              ; 4A88
        .dbyt col_list_4DF2              ; 4A8A
        .dbyt col_list_4DF2              ; 4A8C
        .dbyt col_list_4DF2              ; 4A8E
        .dbyt col_list_4DF2              ; 4A90
        .dbyt col_list_4DF2              ; 4A92
        .dbyt col_list_4DF2              ; 4A94
        .dbyt col_list_4DF2              ; 4A96
        .dbyt col_list_4DF2              ; 4A98
        .dbyt col_list_4DF2              ; 4A9A
        .dbyt col_list_4DF2              ; 4A9C
        .dbyt col_list_4DF2              ; 4A9E
        .dbyt col_list_4DF2              ; 4AA0
        .dbyt col_list_4DF2              ; 4AA2
        .dbyt col_list_4DF2              ; 4AA4
        .dbyt col_list_4DF2              ; 4AA6
        .dbyt col_list_4DF2              ; 4AA8
        .dbyt col_list_4DF2              ; 4AAA
        .dbyt col_list_4DF2              ; 4AAC
        .dbyt col_list_4DF2              ; 4AAE
        .dbyt col_list_4DF2              ; 4AB0
        .dbyt col_list_4DF2              ; 4AB2
        .dbyt col_list_4DF2              ; 4AB4
        .dbyt col_list_4DF2              ; 4AB6
        .dbyt col_list_4DF2              ; 4AB8
        .dbyt col_list_4DF2              ; 4ABA
        .dbyt col_list_4DF2              ; 4ABC
        .dbyt col_list_4DF2              ; 4ABE

; X 0180-01FF, Y+height 0300-03FF
col_grid_4AC0:
        .dbyt col_list_4DF2              ; 4AC0
        .dbyt col_list_4DF2              ; 4AC2
        .dbyt col_list_4DF2              ; 4AC4
        .dbyt col_list_4DF2              ; 4AC6
        .dbyt col_list_4DF2              ; 4AC8
        .dbyt col_list_4DF2              ; 4ACA
        .dbyt col_list_4DF2              ; 4ACC
        .dbyt col_list_4DF2              ; 4ACE
        .dbyt col_list_4DF2              ; 4AD0
        .dbyt col_list_4DF2              ; 4AD2
        .dbyt col_list_4DF2              ; 4AD4
        .dbyt col_list_4DF2              ; 4AD6
        .dbyt col_list_4DF2              ; 4AD8
        .dbyt col_list_4DF2              ; 4ADA
        .dbyt col_list_4DF2              ; 4ADC
        .dbyt col_list_4DF2              ; 4ADE
        .dbyt col_list_4DF2              ; 4AE0
        .dbyt col_list_4DF2              ; 4AE2
        .dbyt col_list_4DF2              ; 4AE4
        .dbyt col_list_4DF2              ; 4AE6
        .dbyt col_list_4DF2              ; 4AE8
        .dbyt col_list_4DF2              ; 4AEA
        .dbyt col_list_4DF2              ; 4AEC
        .dbyt col_list_4DF2              ; 4AEE
        .dbyt col_list_4DF2              ; 4AF0
        .dbyt col_list_4DF2              ; 4AF2
        .dbyt col_list_4DF2              ; 4AF4
        .dbyt col_list_4DF2              ; 4AF6
        .dbyt col_list_4DF2              ; 4AF8
        .dbyt col_list_4DF2              ; 4AFA
        .dbyt col_list_4DF2              ; 4AFC
        .dbyt col_list_4DF2              ; 4AFE

; X 0200-027F, Y+height 0200-02FF
col_grid_4B00:
        .dbyt col_list_4E22              ; 4B00
        .dbyt col_list_4E1C              ; 4B02
        .dbyt col_list_4E1C              ; 4B04
        .dbyt col_list_4E18              ; 4B06
        .dbyt col_list_4E18              ; 4B08
        .dbyt col_list_4E18              ; 4B0A
        .dbyt col_list_4E18              ; 4B0C
        .dbyt col_list_4E10              ; 4B0E
        .dbyt col_list_4E10              ; 4B10
        .dbyt col_list_4E0A              ; 4B12
        .dbyt col_list_4E0A              ; 4B14
        .dbyt col_list_4E0A              ; 4B16
        .dbyt col_list_4E0A              ; 4B18
        .dbyt col_list_4E0A              ; 4B1A
        .dbyt col_list_4E0A              ; 4B1C
        .dbyt col_list_4E0A              ; 4B1E
        .dbyt col_list_4E0A              ; 4B20
        .dbyt col_list_4E0A              ; 4B22
        .dbyt col_list_4E0A              ; 4B24
        .dbyt col_list_4E02              ; 4B26
        .dbyt col_list_4E02              ; 4B28
        .dbyt col_list_4E02              ; 4B2A
        .dbyt col_list_4E02              ; 4B2C
        .dbyt col_list_4DFA              ; 4B2E
        .dbyt col_list_4DFA              ; 4B30
        .dbyt col_list_4DF6              ; 4B32
        .dbyt col_list_4DF6              ; 4B34
        .dbyt col_list_4DF6              ; 4B36
        .dbyt col_list_4DF6              ; 4B38
        .dbyt col_list_4DF6              ; 4B3A
        .dbyt col_list_4DF6              ; 4B3C
        .dbyt col_list_4DF6              ; 4B3E

; X 0280-02FF, Y+height 0200-02FF
col_grid_4B40:
        .dbyt col_list_4E44              ; 4B40
        .dbyt col_list_4E3E              ; 4B42
        .dbyt col_list_4E3E              ; 4B44
        .dbyt col_list_4E3A              ; 4B46
        .dbyt col_list_4E3A              ; 4B48
        .dbyt col_list_4E3A              ; 4B4A
        .dbyt col_list_4E3A              ; 4B4C
        .dbyt col_list_4E34              ; 4B4E
        .dbyt col_list_4E34              ; 4B50
        .dbyt col_list_4E30              ; 4B52
        .dbyt col_list_4E30              ; 4B54
        .dbyt col_list_4E30              ; 4B56
        .dbyt col_list_4E30              ; 4B58
        .dbyt col_list_4E30              ; 4B5A
        .dbyt col_list_4E30              ; 4B5C
        .dbyt col_list_4E30              ; 4B5E
        .dbyt col_list_4E30              ; 4B60
        .dbyt col_list_4E30              ; 4B62
        .dbyt col_list_4E30              ; 4B64
        .dbyt col_list_4E30              ; 4B66
        .dbyt col_list_4E30              ; 4B68
        .dbyt col_list_4E30              ; 4B6A
        .dbyt col_list_4E30              ; 4B6C
        .dbyt col_list_4E2A              ; 4B6E
        .dbyt col_list_4E2A              ; 4B70
        .dbyt col_list_4E26              ; 4B72
        .dbyt col_list_4E26              ; 4B74
        .dbyt col_list_4E26              ; 4B76
        .dbyt col_list_4E26              ; 4B78
        .dbyt col_list_4E26              ; 4B7A
        .dbyt col_list_4E26              ; 4B7C
        .dbyt col_list_4E26              ; 4B7E

; X 0200-027F, Y+height 0300-03FF
col_grid_4B80:
        .dbyt col_list_4E48              ; 4B80
        .dbyt col_list_4E48              ; 4B82
        .dbyt col_list_4E48              ; 4B84
        .dbyt col_list_4E48              ; 4B86
        .dbyt col_list_4E48              ; 4B88
        .dbyt col_list_4E48              ; 4B8A
        .dbyt col_list_4E48              ; 4B8C
        .dbyt col_list_4E48              ; 4B8E
        .dbyt col_list_4E48              ; 4B90
        .dbyt col_list_4E48              ; 4B92
        .dbyt col_list_4E48              ; 4B94
        .dbyt col_list_4E48              ; 4B96
        .dbyt col_list_4E48              ; 4B98
        .dbyt col_list_4E48              ; 4B9A
        .dbyt col_list_4E48              ; 4B9C
        .dbyt col_list_4E48              ; 4B9E
        .dbyt col_list_4E48              ; 4BA0
        .dbyt col_list_4E48              ; 4BA2
        .dbyt col_list_4E48              ; 4BA4
        .dbyt col_list_4E48              ; 4BA6
        .dbyt col_list_4E48              ; 4BA8
        .dbyt col_list_4E48              ; 4BAA
        .dbyt col_list_4E48              ; 4BAC
        .dbyt col_list_4E48              ; 4BAE
        .dbyt col_list_4E48              ; 4BB0
        .dbyt col_list_4E48              ; 4BB2
        .dbyt col_list_4E48              ; 4BB4
        .dbyt col_list_4E48              ; 4BB6
        .dbyt col_list_4E48              ; 4BB8
        .dbyt col_list_4E48              ; 4BBA
        .dbyt col_list_4E48              ; 4BBC
        .dbyt col_list_4E48              ; 4BBE

; X 0280-02FF, Y+height 0300-03FF
col_grid_4BC0:
        .dbyt col_list_4E48              ; 4BC0
        .dbyt col_list_4E48              ; 4BC2
        .dbyt col_list_4E48              ; 4BC4
        .dbyt col_list_4E48              ; 4BC6
        .dbyt col_list_4E48              ; 4BC8
        .dbyt col_list_4E48              ; 4BCA
        .dbyt col_list_4E48              ; 4BCC
        .dbyt col_list_4E48              ; 4BCE
        .dbyt col_list_4E48              ; 4BD0
        .dbyt col_list_4E48              ; 4BD2
        .dbyt col_list_4E48              ; 4BD4
        .dbyt col_list_4E48              ; 4BD6
        .dbyt col_list_4E48              ; 4BD8
        .dbyt col_list_4E48              ; 4BDA
        .dbyt col_list_4E48              ; 4BDC
        .dbyt col_list_4E48              ; 4BDE
        .dbyt col_list_4E48              ; 4BE0
        .dbyt col_list_4E48              ; 4BE2
        .dbyt col_list_4E48              ; 4BE4
        .dbyt col_list_4E48              ; 4BE6
        .dbyt col_list_4E48              ; 4BE8
        .dbyt col_list_4E48              ; 4BEA
        .dbyt col_list_4E48              ; 4BEC
        .dbyt col_list_4E48              ; 4BEE
        .dbyt col_list_4E48              ; 4BF0
        .dbyt col_list_4E48              ; 4BF2
        .dbyt col_list_4E48              ; 4BF4
        .dbyt col_list_4E48              ; 4BF6
        .dbyt col_list_4E48              ; 4BF8
        .dbyt col_list_4E48              ; 4BFA
        .dbyt col_list_4E48              ; 4BFC
        .dbyt col_list_4E48              ; 4BFE

; X 0300-037F, Y+height 0200-02FF
col_grid_4C00:
        .dbyt col_list_4E98              ; 4C00
        .dbyt col_list_4E92              ; 4C02
        .dbyt col_list_4E92              ; 4C04
        .dbyt col_list_4E8E              ; 4C06
        .dbyt col_list_4E8E              ; 4C08
        .dbyt col_list_4E8E              ; 4C0A
        .dbyt col_list_4E8E              ; 4C0C
        .dbyt col_list_4E86              ; 4C0E
        .dbyt col_list_4E7C              ; 4C10
        .dbyt col_list_4E70              ; 4C12
        .dbyt col_list_4E70              ; 4C14
        .dbyt col_list_4E66              ; 4C16
        .dbyt col_list_4E66              ; 4C18
        .dbyt col_list_4E66              ; 4C1A
        .dbyt col_list_4E66              ; 4C1C
        .dbyt col_list_4E66              ; 4C1E
        .dbyt col_list_4E66              ; 4C20
        .dbyt col_list_4E66              ; 4C22
        .dbyt col_list_4E66              ; 4C24
        .dbyt col_list_4E5A              ; 4C26
        .dbyt col_list_4E5A              ; 4C28
        .dbyt col_list_4E5A              ; 4C2A
        .dbyt col_list_4E5A              ; 4C2C
        .dbyt col_list_4E50              ; 4C2E
        .dbyt col_list_4E50              ; 4C30
        .dbyt col_list_4E4C              ; 4C32
        .dbyt col_list_4E4C              ; 4C34
        .dbyt col_list_4E4C              ; 4C36
        .dbyt col_list_4E4C              ; 4C38
        .dbyt col_list_4E4C              ; 4C3A
        .dbyt col_list_4E4C              ; 4C3C
        .dbyt col_list_4E4C              ; 4C3E

; X 0380-03FF, Y+height 0200-02FF
col_grid_4C40:
        .dbyt col_list_4EBA              ; 4C40
        .dbyt col_list_4EB4              ; 4C42
        .dbyt col_list_4EB4              ; 4C44
        .dbyt col_list_4EB0              ; 4C46
        .dbyt col_list_4EB0              ; 4C48
        .dbyt col_list_4EB0              ; 4C4A
        .dbyt col_list_4EB0              ; 4C4C
        .dbyt col_list_4EB0              ; 4C4E
        .dbyt col_list_4EB0              ; 4C50
        .dbyt col_list_4EAA              ; 4C52
        .dbyt col_list_4EAA              ; 4C54
        .dbyt col_list_4EAA              ; 4C56
        .dbyt col_list_4EAA              ; 4C58
        .dbyt col_list_4EA2              ; 4C5A
        .dbyt col_list_4EA2              ; 4C5C
        .dbyt col_list_4E9C              ; 4C5E
        .dbyt col_list_4E9C              ; 4C60
        .dbyt col_list_4E9C              ; 4C62
        .dbyt col_list_4E9C              ; 4C64
        .dbyt col_list_4E9C              ; 4C66
        .dbyt col_list_4E9C              ; 4C68
        .dbyt col_list_4E9C              ; 4C6A
        .dbyt col_list_4E9C              ; 4C6C
        .dbyt col_list_4E9C              ; 4C6E
        .dbyt col_list_4E9C              ; 4C70
        .dbyt col_list_4E9C              ; 4C72
        .dbyt col_list_4E9C              ; 4C74
        .dbyt col_list_4E9C              ; 4C76
        .dbyt col_list_4E9C              ; 4C78
        .dbyt col_list_4E9C              ; 4C7A
        .dbyt col_list_4E9C              ; 4C7C
        .dbyt col_list_4E9C              ; 4C7E

; X 0300-037F, Y+height 0300-03FF
col_grid_4C80:
        .dbyt col_list_4EBE              ; 4C80
        .dbyt col_list_4EBE              ; 4C82
        .dbyt col_list_4EBE              ; 4C84
        .dbyt col_list_4EBE              ; 4C86
        .dbyt col_list_4EBE              ; 4C88
        .dbyt col_list_4EBE              ; 4C8A
        .dbyt col_list_4EBE              ; 4C8C
        .dbyt col_list_4EBE              ; 4C8E
        .dbyt col_list_4EBE              ; 4C90
        .dbyt col_list_4EBE              ; 4C92
        .dbyt col_list_4EBE              ; 4C94
        .dbyt col_list_4EBE              ; 4C96
        .dbyt col_list_4EBE              ; 4C98
        .dbyt col_list_4EBE              ; 4C9A
        .dbyt col_list_4EBE              ; 4C9C
        .dbyt col_list_4EBE              ; 4C9E
        .dbyt col_list_4EBE              ; 4CA0
        .dbyt col_list_4EBE              ; 4CA2
        .dbyt col_list_4EBE              ; 4CA4
        .dbyt col_list_4EBE              ; 4CA6
        .dbyt col_list_4EBE              ; 4CA8
        .dbyt col_list_4EBE              ; 4CAA
        .dbyt col_list_4EBE              ; 4CAC
        .dbyt col_list_4EBE              ; 4CAE
        .dbyt col_list_4EBE              ; 4CB0
        .dbyt col_list_4EBE              ; 4CB2
        .dbyt col_list_4EBE              ; 4CB4
        .dbyt col_list_4EBE              ; 4CB6
        .dbyt col_list_4EBE              ; 4CB8
        .dbyt col_list_4EBE              ; 4CBA
        .dbyt col_list_4EBE              ; 4CBC
        .dbyt col_list_4EBE              ; 4CBE

; X 0380-03FF, Y+height 0300-03FF
col_grid_4CC0:
        .dbyt col_list_4EBE              ; 4CC0
        .dbyt col_list_4EBE              ; 4CC2
        .dbyt col_list_4EBE              ; 4CC4
        .dbyt col_list_4EBE              ; 4CC6
        .dbyt col_list_4EBE              ; 4CC8
        .dbyt col_list_4EBE              ; 4CCA
        .dbyt col_list_4EBE              ; 4CCC
        .dbyt col_list_4EBE              ; 4CCE
        .dbyt col_list_4EBE              ; 4CD0
        .dbyt col_list_4EBE              ; 4CD2
        .dbyt col_list_4EBE              ; 4CD4
        .dbyt col_list_4EBE              ; 4CD6
        .dbyt col_list_4EBE              ; 4CD8
        .dbyt col_list_4EBE              ; 4CDA
        .dbyt col_list_4EBE              ; 4CDC
        .dbyt col_list_4EBE              ; 4CDE
        .dbyt col_list_4EBE              ; 4CE0
        .dbyt col_list_4EBE              ; 4CE2
        .dbyt col_list_4EBE              ; 4CE4
        .dbyt col_list_4EBE              ; 4CE6
        .dbyt col_list_4EBE              ; 4CE8
        .dbyt col_list_4EBE              ; 4CEA
        .dbyt col_list_4EBE              ; 4CEC
        .dbyt col_list_4EBE              ; 4CEE
        .dbyt col_list_4EBE              ; 4CF0
        .dbyt col_list_4EBE              ; 4CF2
        .dbyt col_list_4EBE              ; 4CF4
        .dbyt col_list_4EBE              ; 4CF6
        .dbyt col_list_4EBE              ; 4CF8
        .dbyt col_list_4EBE              ; 4CFA
        .dbyt col_list_4EBE              ; 4CFC
        .dbyt col_list_4EBE              ; 4CFE

; X 0400-047F, Y+height 0200-02FF
col_grid_4D00:
        .dbyt col_list_4ED6              ; 4D00
        .dbyt col_list_4ED0              ; 4D02
        .dbyt col_list_4ED0              ; 4D04
        .dbyt col_list_4ECC              ; 4D06
        .dbyt col_list_4ECC              ; 4D08
        .dbyt col_list_4ECC              ; 4D0A
        .dbyt col_list_4ECC              ; 4D0C
        .dbyt col_list_4ECC              ; 4D0E
        .dbyt col_list_4ECC              ; 4D10
        .dbyt col_list_4ECC              ; 4D12
        .dbyt col_list_4ECC              ; 4D14
        .dbyt col_list_4ECC              ; 4D16
        .dbyt col_list_4ECC              ; 4D18
        .dbyt col_list_4EC6              ; 4D1A
        .dbyt col_list_4EC6              ; 4D1C
        .dbyt col_list_4EC2              ; 4D1E
        .dbyt col_list_4EC2              ; 4D20
        .dbyt col_list_4EC2              ; 4D22
        .dbyt col_list_4EC2              ; 4D24
        .dbyt col_list_4EC2              ; 4D26
        .dbyt col_list_4EC2              ; 4D28
        .dbyt col_list_4EC2              ; 4D2A
        .dbyt col_list_4EC2              ; 4D2C
        .dbyt col_list_4EC2              ; 4D2E
        .dbyt col_list_4EC2              ; 4D30
        .dbyt col_list_4EC2              ; 4D32
        .dbyt col_list_4EC2              ; 4D34
        .dbyt col_list_4EC2              ; 4D36
        .dbyt col_list_4EC2              ; 4D38
        .dbyt col_list_4EC2              ; 4D3A
        .dbyt col_list_4EC2              ; 4D3C
        .dbyt col_list_4EC2              ; 4D3E

; X 0480-04FF, Y+height 0200-02FF
col_grid_4D40:
        .dbyt col_list_4EF8              ; 4D40
        .dbyt col_list_4EF2              ; 4D42
        .dbyt col_list_4EF2              ; 4D44
        .dbyt col_list_4EEE              ; 4D46
        .dbyt col_list_4EEE              ; 4D48
        .dbyt col_list_4EEE              ; 4D4A
        .dbyt col_list_4EEE              ; 4D4C
        .dbyt col_list_4EEE              ; 4D4E
        .dbyt col_list_4EEE              ; 4D50
        .dbyt col_list_4EE8              ; 4D52
        .dbyt col_list_4EE8              ; 4D54
        .dbyt col_list_4EE8              ; 4D56
        .dbyt col_list_4EE8              ; 4D58
        .dbyt col_list_4EE0              ; 4D5A
        .dbyt col_list_4EE0              ; 4D5C
        .dbyt col_list_4EDA              ; 4D5E
        .dbyt col_list_4EDA              ; 4D60
        .dbyt col_list_4EDA              ; 4D62
        .dbyt col_list_4EDA              ; 4D64
        .dbyt col_list_4EDA              ; 4D66
        .dbyt col_list_4EDA              ; 4D68
        .dbyt col_list_4EDA              ; 4D6A
        .dbyt col_list_4EDA              ; 4D6C
        .dbyt col_list_4EDA              ; 4D6E
        .dbyt col_list_4EDA              ; 4D70
        .dbyt col_list_4EDA              ; 4D72
        .dbyt col_list_4EDA              ; 4D74
        .dbyt col_list_4EDA              ; 4D76
        .dbyt col_list_4EDA              ; 4D78
        .dbyt col_list_4EDA              ; 4D7A
        .dbyt col_list_4EDA              ; 4D7C
        .dbyt col_list_4EDA              ; 4D7E
col_list_4D80:
        .dbyt col_box_4F12               ; 4D80
        .dbyt $FFFF                      ; 4D82
col_list_4D84:
        .dbyt col_box_4F07               ; 4D84
        .dbyt col_box_4F12               ; 4D86
        .dbyt $FFFF                      ; 4D88
col_list_4D8A:
        .dbyt col_box_4F07               ; 4D8A
        .dbyt $FFFF                      ; 4D8C
col_list_4D8E:
        .dbyt col_box_4EFC               ; 4D8E
        .dbyt col_box_4F07               ; 4D90
        .dbyt $FFFF                      ; 4D92
col_list_4D94:
        .dbyt col_box_4EFC               ; 4D94
        .dbyt $FFFF                      ; 4D96
col_list_4D98:
        .dbyt col_box_4F12               ; 4D98
        .dbyt $FFFF                      ; 4D9A
col_list_4D9C:
        .dbyt col_box_4F07               ; 4D9C
        .dbyt col_box_4F12               ; 4D9E
        .dbyt $FFFF                      ; 4DA0
col_list_4DA2:
        .dbyt col_box_4F07               ; 4DA2
        .dbyt $FFFF                      ; 4DA4
col_list_4DA6:
        .dbyt col_box_4EFC               ; 4DA6
        .dbyt col_box_4F07               ; 4DA8
        .dbyt $FFFF                      ; 4DAA
col_list_4DAC:
        .dbyt col_box_4EFC               ; 4DAC
        .dbyt $FFFF                      ; 4DAE
col_list_4DB0:
        .dbyt col_box_4F33               ; 4DB0
        .dbyt $FFFF                      ; 4DB2
col_list_4DB4:
        .dbyt col_box_4F28               ; 4DB4
        .dbyt col_box_4F33               ; 4DB6
        .dbyt $FFFF                      ; 4DB8
col_list_4DBA:
        .dbyt col_box_4F28               ; 4DBA
        .dbyt $FFFF                      ; 4DBC
col_list_4DBE:
        .dbyt col_box_4F1D               ; 4DBE
        .dbyt col_box_4F28               ; 4DC0
        .dbyt $FFFF                      ; 4DC2
col_list_4DC4:
        .dbyt col_box_4F1D               ; 4DC4
        .dbyt $FFFF                      ; 4DC6
col_list_4DC8:
        .dbyt col_box_4F33               ; 4DC8
        .dbyt col_box_4F49               ; 4DCA
        .dbyt $FFFF                      ; 4DCC
col_list_4DCE:
        .dbyt col_box_4F33               ; 4DCE
        .dbyt col_box_4F3E               ; 4DD0
        .dbyt col_box_4F49               ; 4DD2
        .dbyt $FFFF                      ; 4DD4
col_list_4DD6:
        .dbyt col_box_4F33               ; 4DD6
        .dbyt col_box_4F3E               ; 4DD8
        .dbyt $FFFF                      ; 4DDA
col_list_4DDC:
        .dbyt col_box_4F28               ; 4DDC
        .dbyt col_box_4F33               ; 4DDE
        .dbyt col_box_4F3E               ; 4DE0
        .dbyt $FFFF                      ; 4DE2
col_list_4DE4:
        .dbyt col_box_4F28               ; 4DE4
        .dbyt $FFFF                      ; 4DE6
col_list_4DE8:
        .dbyt col_box_4F1D               ; 4DE8
        .dbyt col_box_4F28               ; 4DEA
        .dbyt $FFFF                      ; 4DEC
col_list_4DEE:
        .dbyt col_box_4F1D               ; 4DEE
        .dbyt $FFFF                      ; 4DF0
col_list_4DF2:
        .dbyt col_box_4F54               ; 4DF2
        .dbyt $FFFF                      ; 4DF4
col_list_4DF6:
        .dbyt col_box_4F8B               ; 4DF6
        .dbyt $FFFF                      ; 4DF8
col_list_4DFA:
        .dbyt col_box_4F75               ; 4DFA
        .dbyt col_box_4F80               ; 4DFC
        .dbyt col_box_4F8B               ; 4DFE
        .dbyt $FFFF                      ; 4E00
col_list_4E02:
        .dbyt col_box_4F96               ; 4E02
        .dbyt col_box_4F75               ; 4E04
        .dbyt col_box_4F80               ; 4E06
        .dbyt $FFFF                      ; 4E08
col_list_4E0A:
        .dbyt col_box_4F75               ; 4E0A
        .dbyt col_box_4F80               ; 4E0C
        .dbyt $FFFF                      ; 4E0E
col_list_4E10:
        .dbyt col_box_4F6A               ; 4E10
        .dbyt col_box_4F75               ; 4E12
        .dbyt col_box_4F80               ; 4E14
        .dbyt $FFFF                      ; 4E16
col_list_4E18:
        .dbyt col_box_4F6A               ; 4E18
        .dbyt $FFFF                      ; 4E1A
col_list_4E1C:
        .dbyt col_box_4F5F               ; 4E1C
        .dbyt col_box_4F6A               ; 4E1E
        .dbyt $FFFF                      ; 4E20
col_list_4E22:
        .dbyt col_box_4F5F               ; 4E22
        .dbyt $FFFF                      ; 4E24
col_list_4E26:
        .dbyt col_box_4F8B               ; 4E26
        .dbyt $FFFF                      ; 4E28
col_list_4E2A:
        .dbyt col_box_4F80               ; 4E2A
        .dbyt col_box_4F8B               ; 4E2C
        .dbyt $FFFF                      ; 4E2E
col_list_4E30:
        .dbyt col_box_4F80               ; 4E30
        .dbyt $FFFF                      ; 4E32
col_list_4E34:
        .dbyt col_box_4F6A               ; 4E34
        .dbyt col_box_4F80               ; 4E36
        .dbyt $FFFF                      ; 4E38
col_list_4E3A:
        .dbyt col_box_4F6A               ; 4E3A
        .dbyt $FFFF                      ; 4E3C
col_list_4E3E:
        .dbyt col_box_4F5F               ; 4E3E
        .dbyt col_box_4F6A               ; 4E40
        .dbyt $FFFF                      ; 4E42
col_list_4E44:
        .dbyt col_box_4F5F               ; 4E44
        .dbyt $FFFF                      ; 4E46
col_list_4E48:
        .dbyt col_box_4FA1               ; 4E48
        .dbyt $FFFF                      ; 4E4A
col_list_4E4C:
        .dbyt col_box_4FE3               ; 4E4C
        .dbyt $FFFF                      ; 4E4E
col_list_4E50:
        .dbyt col_box_4FE3               ; 4E50
        .dbyt col_box_4FD8               ; 4E52
        .dbyt col_box_4FCD               ; 4E54
        .dbyt col_box_4FC2               ; 4E56
        .dbyt $FFFF                      ; 4E58
col_list_4E5A:
        .dbyt col_box_4FF9               ; 4E5A
        .dbyt col_box_4FE3               ; 4E5C
        .dbyt col_box_4FD8               ; 4E5E
        .dbyt col_box_4FCD               ; 4E60
        .dbyt col_box_4FC2               ; 4E62
        .dbyt $FFFF                      ; 4E64
col_list_4E66:
        .dbyt col_box_4FE3               ; 4E66
        .dbyt col_box_4FD8               ; 4E68
        .dbyt col_box_4FCD               ; 4E6A
        .dbyt col_box_4FC2               ; 4E6C
        .dbyt $FFFF                      ; 4E6E
col_list_4E70:
        .dbyt col_box_4FE3               ; 4E70
        .dbyt col_box_4FD8               ; 4E72
        .dbyt col_box_4FCD               ; 4E74
        .dbyt col_box_4FC2               ; 4E76
        .dbyt col_box_4FB7               ; 4E78
        .dbyt $FFFF                      ; 4E7A
col_list_4E7C:
        .dbyt col_box_4FD8               ; 4E7C
        .dbyt col_box_4FCD               ; 4E7E
        .dbyt col_box_4FC2               ; 4E80
        .dbyt col_box_4FB7               ; 4E82
        .dbyt $FFFF                      ; 4E84
col_list_4E86:
        .dbyt col_box_4FCD               ; 4E86
        .dbyt col_box_4FC2               ; 4E88
        .dbyt col_box_4FB7               ; 4E8A
        .dbyt $FFFF                      ; 4E8C
col_list_4E8E:
        .dbyt col_box_4FB7               ; 4E8E
        .dbyt $FFFF                      ; 4E90
col_list_4E92:
        .dbyt col_box_4FAC               ; 4E92
        .dbyt col_box_4FB7               ; 4E94
        .dbyt $FFFF                      ; 4E96
col_list_4E98:
        .dbyt col_box_4FAC               ; 4E98
        .dbyt $FFFF                      ; 4E9A
col_list_4E9C:
        .dbyt col_box_4FE3               ; 4E9C
        .dbyt col_box_4FEE               ; 4E9E
        .dbyt $FFFF                      ; 4EA0
col_list_4EA2:
        .dbyt col_box_4FB7               ; 4EA2
        .dbyt col_box_4FE3               ; 4EA4
        .dbyt col_box_4FEE               ; 4EA6
        .dbyt $FFFF                      ; 4EA8
col_list_4EAA:
        .dbyt col_box_4FB7               ; 4EAA
        .dbyt col_box_4FE3               ; 4EAC
        .dbyt $FFFF                      ; 4EAE
col_list_4EB0:
        .dbyt col_box_4FB7               ; 4EB0
        .dbyt $FFFF                      ; 4EB2
col_list_4EB4:
        .dbyt col_box_4FAC               ; 4EB4
        .dbyt col_box_4FB7               ; 4EB6
        .dbyt $FFFF                      ; 4EB8
col_list_4EBA:
        .dbyt col_box_4FAC               ; 4EBA
        .dbyt $FFFF                      ; 4EBC
col_list_4EBE:
        .dbyt col_box_5004               ; 4EBE
        .dbyt $FFFF                      ; 4EC0
col_list_4EC2:
        .dbyt col_box_5025               ; 4EC2
        .dbyt $FFFF                      ; 4EC4
col_list_4EC6:
        .dbyt col_box_5025               ; 4EC6
        .dbyt col_box_501A               ; 4EC8
        .dbyt $FFFF                      ; 4ECA
col_list_4ECC:
        .dbyt col_box_501A               ; 4ECC
        .dbyt $FFFF                      ; 4ECE
col_list_4ED0:
        .dbyt col_box_501A               ; 4ED0
        .dbyt col_box_500F               ; 4ED2
        .dbyt $FFFF                      ; 4ED4
col_list_4ED6:
        .dbyt col_box_500F               ; 4ED6
        .dbyt $FFFF                      ; 4ED8
col_list_4EDA:
        .dbyt col_box_5025               ; 4EDA
        .dbyt col_box_5030               ; 4EDC
        .dbyt $FFFF                      ; 4EDE
col_list_4EE0:
        .dbyt col_box_5030               ; 4EE0
        .dbyt col_box_5025               ; 4EE2
        .dbyt col_box_501A               ; 4EE4
        .dbyt $FFFF                      ; 4EE6
col_list_4EE8:
        .dbyt col_box_501A               ; 4EE8
        .dbyt col_box_5030               ; 4EEA
        .dbyt $FFFF                      ; 4EEC
col_list_4EEE:
        .dbyt col_box_501A               ; 4EEE
        .dbyt $FFFF                      ; 4EF0
col_list_4EF2:
        .dbyt col_box_501A               ; 4EF2
        .dbyt col_box_500F               ; 4EF4
        .dbyt $FFFF                      ; 4EF6
col_list_4EF8:
        .dbyt col_box_500F               ; 4EF8
        .dbyt $FFFF                      ; 4EFA
col_box_4EFC:
        .dbyt $0000,$0100,$01F0          ; 4EFC  X 0000 Y 0100 height 00F0
        .byte $00,$10,$FF,$80,$10        ; 4F02  256 x 16 x 255, upright, type 0
col_box_4F07:
        .dbyt $0000,$0100,$01F0          ; 4F07  X 0000 Y 0100 height 00F0
        .byte $00,$50,$10,$80,$01        ; 4F0D  256 x 80 x 16, upright, type 0
col_box_4F12:
        .dbyt $0000,$0140,$0230          ; 4F12  X 0000 Y 0140 height 00F0
        .byte $00,$10,$D0,$80,$04        ; 4F18  256 x 16 x 208, upright, type 0
col_box_4F1D:
        .dbyt $0100,$0100,$01F0          ; 4F1D  X 0100 Y 0100 height 00F0
        .byte $00,$10,$FF,$80,$10        ; 4F23  256 x 16 x 255, upright, type 0
col_box_4F28:
        .dbyt $0100,$0100,$01F0          ; 4F28  X 0100 Y 0100 height 00F0
        .byte $00,$50,$10,$80,$01        ; 4F2E  256 x 80 x 16, upright, type 0
col_box_4F33:
        .dbyt $00F0,$0140,$0230          ; 4F33  X 00F0 Y 0140 height 00F0
        .byte $F0,$20,$D0,$00,$0C        ; 4F39  240 x 32 x 208, slant X-Y, type 0
col_box_4F3E:
        .dbyt $01D0,$0140,$0230          ; 4F3E  X 01D0 Y 0140 height 00F0
        .byte $30,$20,$80,$00,$05        ; 4F44  48 x 32 x 128, slant X-Y, type 0
col_box_4F49:
        .dbyt $01E0,$0150,$02B0          ; 4F49  X 01E0 Y 0150 height 0160
        .byte $20,$10,$50,$80,$04        ; 4F4F  32 x 16 x 80, upright, type 0
col_box_4F54:
        .dbyt $0100,$0150,$0300          ; 4F54  X 0100 Y 0150 height 01B0
        .byte $00,$10,$FF,$80,$04        ; 4F5A  256 x 16 x 255, upright, type 0
col_box_4F5F:
        .dbyt $0200,$0100,$01F0          ; 4F5F  X 0200 Y 0100 height 00F0
        .byte $00,$10,$FF,$80,$10        ; 4F65  256 x 16 x 255, upright, type 0
col_box_4F6A:
        .dbyt $0200,$0100,$01F0          ; 4F6A  X 0200 Y 0100 height 00F0
        .byte $00,$50,$10,$80,$01        ; 4F70  256 x 80 x 16, upright, type 0
col_box_4F75:
        .dbyt $0200,$0140,$0230          ; 4F75  X 0200 Y 0140 height 00F0
        .byte $14,$20,$80,$81,$05        ; 4F7B  20 x 32 x 128, upright, type 1
col_box_4F80:
        .dbyt $0214,$0140,$0230          ; 4F80  X 0214 Y 0140 height 00F0
        .byte $EC,$20,$80,$80,$05        ; 4F86  236 x 32 x 128, upright, type 0
col_box_4F8B:
        .dbyt $0200,$0150,$02B0          ; 4F8B  X 0200 Y 0150 height 0160
        .byte $00,$10,$50,$80,$04        ; 4F91  256 x 16 x 80, upright, type 0
col_box_4F96:
        .dbyt $0200,$0130,$029F          ; 4F96  X 0200 Y 0130 height 016F
        .byte $14,$10,$01,$8F,$10        ; 4F9C  20 x 16 x 1, upright, type F
col_box_4FA1:
        .dbyt $0200,$0150,$0300          ; 4FA1  X 0200 Y 0150 height 01B0
        .byte $00,$10,$FF,$80,$04        ; 4FA7  256 x 16 x 255, upright, type 0
col_box_4FAC:
        .dbyt $0300,$0100,$01F0          ; 4FAC  X 0300 Y 0100 height 00F0
        .byte $00,$10,$FF,$80,$10        ; 4FB2  256 x 16 x 255, upright, type 0
col_box_4FB7:
        .dbyt $0300,$0100,$01F0          ; 4FB7  X 0300 Y 0100 height 00F0
        .byte $00,$90,$10,$80,$01        ; 4FBD  256 x 144 x 16, upright, type 0
col_box_4FC2:
        .dbyt $02F0,$0140,$0230          ; 4FC2  X 02F0 Y 0140 height 00F0
        .byte $24,$20,$80,$01,$05        ; 4FC8  36 x 32 x 128, slant X-Y, type 1
col_box_4FCD:
        .dbyt $0314,$0140,$0230          ; 4FCD  X 0314 Y 0140 height 00F0
        .byte $2C,$08,$80,$00,$0D        ; 4FD3  44 x 8 x 128, slant X-Y, type 0
col_box_4FD8:
        .dbyt $031C,$0148,$0238          ; 4FD8  X 031C Y 0148 height 00F0
        .byte $3C,$18,$80,$00,$0D        ; 4FDE  60 x 24 x 128, slant X-Y, type 0
col_box_4FE3:
        .dbyt $02F0,$0150,$0240          ; 4FE3  X 02F0 Y 0150 height 00F0
        .byte $D0,$40,$C0,$00,$0C        ; 4FE9  208 x 64 x 192, slant X-Y, type 0
col_box_4FEE:
        .dbyt $03D0,$0170,$0260          ; 4FEE  X 03D0 Y 0170 height 00F0
        .byte $30,$10,$FF,$80,$04        ; 4FF4  48 x 16 x 255, upright, type 0
col_box_4FF9:
        .dbyt $0300,$0130,$029F          ; 4FF9  X 0300 Y 0130 height 016F
        .byte $14,$10,$01,$8F,$10        ; 4FFF  20 x 16 x 1, upright, type F
col_box_5004:
        .dbyt $0300,$0150,$0300          ; 5004  X 0300 Y 0150 height 01B0
        .byte $00,$10,$FF,$80,$04        ; 500A  256 x 16 x 255, upright, type 0
col_box_500F:
        .dbyt $0400,$0100,$01F0          ; 500F  X 0400 Y 0100 height 00F0
        .byte $00,$10,$FF,$80,$10        ; 5015  256 x 16 x 255, upright, type 0
col_box_501A:
        .dbyt $0400,$0100,$01F0          ; 501A  X 0400 Y 0100 height 00F0
        .byte $00,$90,$10,$80,$01        ; 5020  256 x 144 x 16, upright, type 0
col_box_5025:
        .dbyt $0400,$0170,$0260          ; 5025  X 0400 Y 0170 height 00F0
        .byte $F0,$10,$FF,$80,$04        ; 502B  240 x 16 x 255, upright, type 0
col_box_5030:
        .dbyt $0500,$0150,$0240          ; 5030  X 0500 Y 0150 height 00F0
        .byte $10,$40,$FF,$40,$02        ; 5036  16 x 64 x 255, slant X+Y, type 0

; X 0500-057F, Y+height 0200-02FF
col_grid_503B:
        .dbyt col_list_5471              ; 503B
        .dbyt col_list_546B              ; 503D
        .dbyt col_list_546B              ; 503F
        .dbyt col_list_5467              ; 5041
        .dbyt col_list_5467              ; 5043
        .dbyt col_list_5467              ; 5045
        .dbyt col_list_5467              ; 5047
        .dbyt col_list_5467              ; 5049
        .dbyt col_list_5467              ; 504B
        .dbyt col_list_545D              ; 504D
        .dbyt col_list_545D              ; 504F
        .dbyt col_list_5455              ; 5051
        .dbyt col_list_5455              ; 5053
        .dbyt col_list_5455              ; 5055
        .dbyt col_list_5455              ; 5057
        .dbyt col_list_5455              ; 5059
        .dbyt col_list_5455              ; 505B
        .dbyt col_list_5455              ; 505D
        .dbyt col_list_5455              ; 505F
        .dbyt col_list_5455              ; 5061
        .dbyt col_list_5455              ; 5063
        .dbyt col_list_544B              ; 5065
        .dbyt col_list_544B              ; 5067
        .dbyt col_list_544B              ; 5069
        .dbyt col_list_544B              ; 506B
        .dbyt col_list_5441              ; 506D
        .dbyt col_list_5441              ; 506F
        .dbyt col_list_543B              ; 5071
        .dbyt col_list_543B              ; 5073
        .dbyt col_list_543B              ; 5075
        .dbyt col_list_543B              ; 5077
        .dbyt col_list_543B              ; 5079

; X 0580-05FF, Y+height 0200-02FF
col_grid_507B:
        .dbyt col_list_54C1              ; 507B
        .dbyt col_list_54B9              ; 507D
        .dbyt col_list_54B9              ; 507F
        .dbyt col_list_54B3              ; 5081
        .dbyt col_list_54B3              ; 5083
        .dbyt col_list_54AB              ; 5085
        .dbyt col_list_54AB              ; 5087
        .dbyt col_list_54A5              ; 5089
        .dbyt col_list_54A5              ; 508B
        .dbyt col_list_549D              ; 508D
        .dbyt col_list_549D              ; 508F
        .dbyt col_list_5497              ; 5091
        .dbyt col_list_5497              ; 5093
        .dbyt col_list_5497              ; 5095
        .dbyt col_list_5497              ; 5097
        .dbyt col_list_548F              ; 5099
        .dbyt col_list_548F              ; 509B
        .dbyt col_list_5489              ; 509D
        .dbyt col_list_5489              ; 509F
        .dbyt col_list_5489              ; 50A1
        .dbyt col_list_5489              ; 50A3
        .dbyt col_list_5481              ; 50A5
        .dbyt col_list_5481              ; 50A7
        .dbyt col_list_5481              ; 50A9
        .dbyt col_list_5481              ; 50AB
        .dbyt col_list_5479              ; 50AD
        .dbyt col_list_5479              ; 50AF
        .dbyt col_list_5475              ; 50B1
        .dbyt col_list_5475              ; 50B3
        .dbyt col_list_5475              ; 50B5
        .dbyt col_list_5475              ; 50B7
        .dbyt col_list_5475              ; 50B9

; X 0500-057F, Y+height 0300-03FF
col_grid_50BB:
        .dbyt col_list_54C5              ; 50BB
        .dbyt col_list_54C5              ; 50BD
        .dbyt col_list_54C5              ; 50BF
        .dbyt col_list_54C5              ; 50C1
        .dbyt col_list_54C5              ; 50C3
        .dbyt col_list_54C5              ; 50C5
        .dbyt col_list_54C5              ; 50C7
        .dbyt col_list_54C5              ; 50C9
        .dbyt col_list_54C5              ; 50CB
        .dbyt col_list_54C5              ; 50CD
        .dbyt col_list_54C5              ; 50CF
        .dbyt col_list_54C5              ; 50D1
        .dbyt col_list_54C5              ; 50D3
        .dbyt col_list_54C5              ; 50D5
        .dbyt col_list_54C5              ; 50D7
        .dbyt col_list_54C5              ; 50D9
        .dbyt col_list_54C5              ; 50DB
        .dbyt col_list_54C5              ; 50DD
        .dbyt col_list_54C5              ; 50DF
        .dbyt col_list_54C5              ; 50E1
        .dbyt col_list_54C5              ; 50E3
        .dbyt col_list_54C5              ; 50E5
        .dbyt col_list_54C5              ; 50E7
        .dbyt col_list_54C5              ; 50E9
        .dbyt col_list_54C5              ; 50EB
        .dbyt col_list_54C5              ; 50ED
        .dbyt col_list_54C5              ; 50EF
        .dbyt col_list_54C5              ; 50F1
        .dbyt col_list_54C5              ; 50F3
        .dbyt col_list_54C5              ; 50F5
        .dbyt col_list_54C5              ; 50F7
        .dbyt col_list_54C5              ; 50F9

; X 0580-05FF, Y+height 0300-03FF
col_grid_50FB:
        .dbyt col_list_54C5              ; 50FB
        .dbyt col_list_54C5              ; 50FD
        .dbyt col_list_54C5              ; 50FF
        .dbyt col_list_54C5              ; 5101
        .dbyt col_list_54C5              ; 5103
        .dbyt col_list_54C5              ; 5105
        .dbyt col_list_54C5              ; 5107
        .dbyt col_list_54C5              ; 5109
        .dbyt col_list_54C5              ; 510B
        .dbyt col_list_54C5              ; 510D
        .dbyt col_list_54C5              ; 510F
        .dbyt col_list_54C5              ; 5111
        .dbyt col_list_54C5              ; 5113
        .dbyt col_list_54C5              ; 5115
        .dbyt col_list_54C5              ; 5117
        .dbyt col_list_54C5              ; 5119
        .dbyt col_list_54C5              ; 511B
        .dbyt col_list_54C5              ; 511D
        .dbyt col_list_54C5              ; 511F
        .dbyt col_list_54C5              ; 5121
        .dbyt col_list_54C5              ; 5123
        .dbyt col_list_54C5              ; 5125
        .dbyt col_list_54C5              ; 5127
        .dbyt col_list_54C5              ; 5129
        .dbyt col_list_54C5              ; 512B
        .dbyt col_list_54C5              ; 512D
        .dbyt col_list_54C5              ; 512F
        .dbyt col_list_54C5              ; 5131
        .dbyt col_list_54C5              ; 5133
        .dbyt col_list_54C5              ; 5135
        .dbyt col_list_54C5              ; 5137
        .dbyt col_list_54C5              ; 5139

; X 0600-067F, Y+height 0200-02FF
col_grid_513B:
        .dbyt col_list_5523              ; 513B
        .dbyt col_list_5523              ; 513D
        .dbyt col_list_5523              ; 513F
        .dbyt col_list_5523              ; 5141
        .dbyt col_list_5523              ; 5143
        .dbyt col_list_551D              ; 5145
        .dbyt col_list_551D              ; 5147
        .dbyt col_list_5517              ; 5149
        .dbyt col_list_5517              ; 514B
        .dbyt col_list_5517              ; 514D
        .dbyt col_list_5517              ; 514F
        .dbyt col_list_5517              ; 5151
        .dbyt col_list_5517              ; 5153
        .dbyt col_list_5517              ; 5155
        .dbyt col_list_5517              ; 5157
        .dbyt col_list_550D              ; 5159
        .dbyt col_list_550D              ; 515B
        .dbyt col_list_5505              ; 515D
        .dbyt col_list_5505              ; 515F
        .dbyt col_list_5505              ; 5161
        .dbyt col_list_5505              ; 5163
        .dbyt col_list_54F9              ; 5165
        .dbyt col_list_54F9              ; 5167
        .dbyt col_list_54ED              ; 5169
        .dbyt col_list_54DF              ; 516B
        .dbyt col_list_54D3              ; 516D
        .dbyt col_list_54D3              ; 516F
        .dbyt col_list_54C9              ; 5171
        .dbyt col_list_54C9              ; 5173
        .dbyt col_list_54C9              ; 5175
        .dbyt col_list_54C9              ; 5177
        .dbyt col_list_54C9              ; 5179

; X 0680-06FF, Y+height 0200-02FF
col_grid_517B:
        .dbyt col_list_5567              ; 517B
        .dbyt col_list_5567              ; 517D
        .dbyt col_list_5567              ; 517F
        .dbyt col_list_5567              ; 5181
        .dbyt col_list_5567              ; 5183
        .dbyt col_list_5567              ; 5185
        .dbyt col_list_5567              ; 5187
        .dbyt col_list_5567              ; 5189
        .dbyt col_list_5567              ; 518B
        .dbyt col_list_5567              ; 518D
        .dbyt col_list_5567              ; 518F
        .dbyt col_list_5567              ; 5191
        .dbyt col_list_5567              ; 5193
        .dbyt col_list_5567              ; 5195
        .dbyt col_list_5567              ; 5197
        .dbyt col_list_5561              ; 5199
        .dbyt col_list_5561              ; 519B
        .dbyt col_list_5559              ; 519D
        .dbyt col_list_5559              ; 519F
        .dbyt col_list_554F              ; 51A1
        .dbyt col_list_554F              ; 51A3
        .dbyt col_list_5543              ; 51A5
        .dbyt col_list_5539              ; 51A7
        .dbyt col_list_5531              ; 51A9
        .dbyt col_list_5531              ; 51AB
        .dbyt col_list_552B              ; 51AD
        .dbyt col_list_552B              ; 51AF
        .dbyt col_list_552B              ; 51B1
        .dbyt col_list_552B              ; 51B3
        .dbyt col_list_552B              ; 51B5
        .dbyt col_list_552B              ; 51B7
        .dbyt col_list_5527              ; 51B9

; X 0600-067F, Y+height 0300-03FF
col_grid_51BB:
        .dbyt col_list_556B              ; 51BB
        .dbyt col_list_556B              ; 51BD
        .dbyt col_list_556B              ; 51BF
        .dbyt col_list_556B              ; 51C1
        .dbyt col_list_556B              ; 51C3
        .dbyt col_list_556B              ; 51C5
        .dbyt col_list_556B              ; 51C7
        .dbyt col_list_556B              ; 51C9
        .dbyt col_list_556B              ; 51CB
        .dbyt col_list_556B              ; 51CD
        .dbyt col_list_556B              ; 51CF
        .dbyt col_list_556B              ; 51D1
        .dbyt col_list_556B              ; 51D3
        .dbyt col_list_556B              ; 51D5
        .dbyt col_list_556B              ; 51D7
        .dbyt col_list_556B              ; 51D9
        .dbyt col_list_556B              ; 51DB
        .dbyt col_list_556B              ; 51DD
        .dbyt col_list_556B              ; 51DF
        .dbyt col_list_556B              ; 51E1
        .dbyt col_list_556B              ; 51E3
        .dbyt col_list_556B              ; 51E5
        .dbyt col_list_556B              ; 51E7
        .dbyt col_list_556B              ; 51E9
        .dbyt col_list_556B              ; 51EB
        .dbyt col_list_556B              ; 51ED
        .dbyt col_list_556B              ; 51EF
        .dbyt col_list_556B              ; 51F1
        .dbyt col_list_556B              ; 51F3
        .dbyt col_list_556B              ; 51F5
        .dbyt col_list_556B              ; 51F7
        .dbyt col_list_556B              ; 51F9

; X 0680-06FF, Y+height 0300-03FF
col_grid_51FB:
        .dbyt col_list_556B              ; 51FB
        .dbyt col_list_556B              ; 51FD
        .dbyt col_list_556B              ; 51FF
        .dbyt col_list_556B              ; 5201
        .dbyt col_list_556B              ; 5203
        .dbyt col_list_556B              ; 5205
        .dbyt col_list_556B              ; 5207
        .dbyt col_list_556B              ; 5209
        .dbyt col_list_556B              ; 520B
        .dbyt col_list_556B              ; 520D
        .dbyt col_list_556B              ; 520F
        .dbyt col_list_556B              ; 5211
        .dbyt col_list_556B              ; 5213
        .dbyt col_list_556B              ; 5215
        .dbyt col_list_556B              ; 5217
        .dbyt col_list_556B              ; 5219
        .dbyt col_list_556B              ; 521B
        .dbyt col_list_556B              ; 521D
        .dbyt col_list_556B              ; 521F
        .dbyt col_list_556B              ; 5221
        .dbyt col_list_556B              ; 5223
        .dbyt col_list_556B              ; 5225
        .dbyt col_list_556B              ; 5227
        .dbyt col_list_556B              ; 5229
        .dbyt col_list_556B              ; 522B
        .dbyt col_list_556B              ; 522D
        .dbyt col_list_556B              ; 522F
        .dbyt col_list_556B              ; 5231
        .dbyt col_list_556B              ; 5233
        .dbyt col_list_556B              ; 5235
        .dbyt col_list_556B              ; 5237
        .dbyt col_list_556B              ; 5239

; X 0700-077F, Y+height 0200-02FF
col_grid_523B:
        .dbyt col_list_55AB              ; 523B
        .dbyt col_list_55A5              ; 523D
        .dbyt col_list_55A5              ; 523F
        .dbyt col_list_55A5              ; 5241
        .dbyt col_list_55A5              ; 5243
        .dbyt col_list_55A5              ; 5245
        .dbyt col_list_55A5              ; 5247
        .dbyt col_list_55A5              ; 5249
        .dbyt col_list_55A5              ; 524B
        .dbyt col_list_55A5              ; 524D
        .dbyt col_list_55A5              ; 524F
        .dbyt col_list_55A5              ; 5251
        .dbyt col_list_55A5              ; 5253
        .dbyt col_list_559D              ; 5255
        .dbyt col_list_559D              ; 5257
        .dbyt col_list_559D              ; 5259
        .dbyt col_list_559D              ; 525B
        .dbyt col_list_5595              ; 525D
        .dbyt col_list_5595              ; 525F
        .dbyt col_list_558B              ; 5261
        .dbyt col_list_5583              ; 5263
        .dbyt col_list_5583              ; 5265
        .dbyt col_list_557D              ; 5267
        .dbyt col_list_557D              ; 5269
        .dbyt col_list_557D              ; 526B
        .dbyt col_list_557D              ; 526D
        .dbyt col_list_557D              ; 526F
        .dbyt col_list_557D              ; 5271
        .dbyt col_list_557D              ; 5273
        .dbyt col_list_5575              ; 5275
        .dbyt col_list_5575              ; 5277
        .dbyt col_list_556F              ; 5279

; X 0780-07FF, Y+height 0200-02FF
col_grid_527B:
        .dbyt col_list_55B1              ; 527B
        .dbyt col_list_55B1              ; 527D
        .dbyt col_list_55B1              ; 527F
        .dbyt col_list_55B1              ; 5281
        .dbyt col_list_55B1              ; 5283
        .dbyt col_list_55B1              ; 5285
        .dbyt col_list_55B1              ; 5287
        .dbyt col_list_55B1              ; 5289
        .dbyt col_list_55B1              ; 528B
        .dbyt col_list_55B1              ; 528D
        .dbyt col_list_55B1              ; 528F
        .dbyt col_list_55B1              ; 5291
        .dbyt col_list_55B1              ; 5293
        .dbyt col_list_55B1              ; 5295
        .dbyt col_list_55B1              ; 5297
        .dbyt col_list_55B1              ; 5299
        .dbyt col_list_55B1              ; 529B
        .dbyt col_list_55B1              ; 529D
        .dbyt col_list_55B1              ; 529F
        .dbyt col_list_55B1              ; 52A1
        .dbyt col_list_55B1              ; 52A3
        .dbyt col_list_55B1              ; 52A5
        .dbyt col_list_55B1              ; 52A7
        .dbyt col_list_55B1              ; 52A9
        .dbyt col_list_55B1              ; 52AB
        .dbyt col_list_55B1              ; 52AD
        .dbyt col_list_55B1              ; 52AF
        .dbyt col_list_55B1              ; 52B1
        .dbyt col_list_55B1              ; 52B3
        .dbyt col_list_55B1              ; 52B5
        .dbyt col_list_55B1              ; 52B7
        .dbyt col_list_55B1              ; 52B9

; X 0700-077F, Y+height 0300-03FF
col_grid_52BB:
        .dbyt col_list_55FB              ; 52BB
        .dbyt col_list_55F1              ; 52BD
        .dbyt col_list_55F1              ; 52BF
        .dbyt col_list_55EB              ; 52C1
        .dbyt col_list_55EB              ; 52C3
        .dbyt col_list_55E3              ; 52C5
        .dbyt col_list_55E3              ; 52C7
        .dbyt col_list_55E3              ; 52C9
        .dbyt col_list_55D9              ; 52CB
        .dbyt col_list_55D1              ; 52CD
        .dbyt col_list_55D1              ; 52CF
        .dbyt col_list_55C7              ; 52D1
        .dbyt col_list_55BF              ; 52D3
        .dbyt col_list_55BF              ; 52D5
        .dbyt col_list_55BF              ; 52D7
        .dbyt col_list_55B9              ; 52D9
        .dbyt col_list_55B9              ; 52DB
        .dbyt col_list_55B9              ; 52DD
        .dbyt col_list_55B9              ; 52DF
        .dbyt col_list_55B5              ; 52E1
        .dbyt col_list_55B5              ; 52E3
        .dbyt col_list_55B5              ; 52E5
        .dbyt col_list_55B5              ; 52E7
        .dbyt col_list_55B5              ; 52E9
        .dbyt col_list_55B5              ; 52EB
        .dbyt col_list_55B5              ; 52ED
        .dbyt col_list_55B5              ; 52EF
        .dbyt col_list_55B5              ; 52F1
        .dbyt col_list_55B5              ; 52F3
        .dbyt col_list_55B5              ; 52F5
        .dbyt col_list_55B5              ; 52F7
        .dbyt col_list_55B5              ; 52F9

; X 0780-07FF, Y+height 0300-03FF
col_grid_52FB:
        .dbyt col_list_5623              ; 52FB
        .dbyt col_list_561B              ; 52FD
        .dbyt col_list_561B              ; 52FF
        .dbyt col_list_561B              ; 5301
        .dbyt col_list_561B              ; 5303
        .dbyt col_list_561B              ; 5305
        .dbyt col_list_561B              ; 5307
        .dbyt col_list_561B              ; 5309
        .dbyt col_list_561B              ; 530B
        .dbyt col_list_561B              ; 530D
        .dbyt col_list_561B              ; 530F
        .dbyt col_list_561B              ; 5311
        .dbyt col_list_561B              ; 5313
        .dbyt col_list_5611              ; 5315
        .dbyt col_list_5611              ; 5317
        .dbyt col_list_5611              ; 5319
        .dbyt col_list_5611              ; 531B
        .dbyt col_list_5607              ; 531D
        .dbyt col_list_5607              ; 531F
        .dbyt col_list_5603              ; 5321
        .dbyt col_list_5603              ; 5323
        .dbyt col_list_5603              ; 5325
        .dbyt col_list_5603              ; 5327
        .dbyt col_list_5603              ; 5329
        .dbyt col_list_5603              ; 532B
        .dbyt col_list_5603              ; 532D
        .dbyt col_list_5603              ; 532F
        .dbyt col_list_5603              ; 5331
        .dbyt col_list_5603              ; 5333
        .dbyt col_list_5603              ; 5335
        .dbyt col_list_5603              ; 5337
        .dbyt col_list_5603              ; 5339

; X 0800-087F, Y+height 0200-02FF
col_grid_533B:
        .dbyt col_list_5657              ; 533B
        .dbyt col_list_5653              ; 533D
        .dbyt col_list_5653              ; 533F
        .dbyt col_list_5653              ; 5341
        .dbyt col_list_5653              ; 5343
        .dbyt col_list_5653              ; 5345
        .dbyt col_list_5653              ; 5347
        .dbyt col_list_5653              ; 5349
        .dbyt col_list_5653              ; 534B
        .dbyt col_list_5653              ; 534D
        .dbyt col_list_5653              ; 534F
        .dbyt col_list_5653              ; 5351
        .dbyt col_list_5653              ; 5353
        .dbyt col_list_5653              ; 5355
        .dbyt col_list_5653              ; 5357
        .dbyt col_list_5653              ; 5359
        .dbyt col_list_5653              ; 535B
        .dbyt col_list_5653              ; 535D
        .dbyt col_list_5653              ; 535F
        .dbyt col_list_5653              ; 5361
        .dbyt col_list_5653              ; 5363
        .dbyt col_list_5653              ; 5365
        .dbyt col_list_564D              ; 5367
        .dbyt col_list_564D              ; 5369
        .dbyt col_list_564D              ; 536B
        .dbyt col_list_564D              ; 536D
        .dbyt col_list_564D              ; 536F
        .dbyt col_list_5643              ; 5371
        .dbyt col_list_5643              ; 5373
        .dbyt col_list_5639              ; 5375
        .dbyt col_list_5639              ; 5377
        .dbyt col_list_562F              ; 5379

; X 0880-08FF, Y+height 0200-02FF
col_grid_537B:
        .dbyt col_list_568D              ; 537B
        .dbyt col_list_5687              ; 537D
        .dbyt col_list_5687              ; 537F
        .dbyt col_list_5687              ; 5381
        .dbyt col_list_5687              ; 5383
        .dbyt col_list_5687              ; 5385
        .dbyt col_list_5687              ; 5387
        .dbyt col_list_5687              ; 5389
        .dbyt col_list_5687              ; 538B
        .dbyt col_list_5687              ; 538D
        .dbyt col_list_5687              ; 538F
        .dbyt col_list_5687              ; 5391
        .dbyt col_list_5687              ; 5393
        .dbyt col_list_5687              ; 5395
        .dbyt col_list_5687              ; 5397
        .dbyt col_list_567F              ; 5399
        .dbyt col_list_567F              ; 539B
        .dbyt col_list_567F              ; 539D
        .dbyt col_list_567F              ; 539F
        .dbyt col_list_567F              ; 53A1
        .dbyt col_list_567F              ; 53A3
        .dbyt col_list_5677              ; 53A5
        .dbyt col_list_5677              ; 53A7
        .dbyt col_list_5677              ; 53A9
        .dbyt col_list_5677              ; 53AB
        .dbyt col_list_5677              ; 53AD
        .dbyt col_list_5677              ; 53AF
        .dbyt col_list_566D              ; 53B1
        .dbyt col_list_566D              ; 53B3
        .dbyt col_list_5665              ; 53B5
        .dbyt col_list_5665              ; 53B7
        .dbyt col_list_565D              ; 53B9

; X 0800-087F, Y+height 0300-03FF
col_grid_53BB:
        .dbyt col_list_56D7              ; 53BB
        .dbyt col_list_56D1              ; 53BD
        .dbyt col_list_56D1              ; 53BF
        .dbyt col_list_56C7              ; 53C1
        .dbyt col_list_56C7              ; 53C3
        .dbyt col_list_56C7              ; 53C5
        .dbyt col_list_56BB              ; 53C7
        .dbyt col_list_56B1              ; 53C9
        .dbyt col_list_56B1              ; 53CB
        .dbyt col_list_56B1              ; 53CD
        .dbyt col_list_56A9              ; 53CF
        .dbyt col_list_56A9              ; 53D1
        .dbyt col_list_56A9              ; 53D3
        .dbyt col_list_56A3              ; 53D5
        .dbyt col_list_56A3              ; 53D7
        .dbyt col_list_56A3              ; 53D9
        .dbyt col_list_56A3              ; 53DB
        .dbyt col_list_569B              ; 53DD
        .dbyt col_list_569B              ; 53DF
        .dbyt col_list_5695              ; 53E1
        .dbyt col_list_5695              ; 53E3
        .dbyt col_list_5695              ; 53E5
        .dbyt col_list_5695              ; 53E7
        .dbyt col_list_5695              ; 53E9
        .dbyt col_list_5695              ; 53EB
        .dbyt col_list_5695              ; 53ED
        .dbyt col_list_5695              ; 53EF
        .dbyt col_list_5695              ; 53F1
        .dbyt col_list_5695              ; 53F3
        .dbyt col_list_5695              ; 53F5
        .dbyt col_list_5695              ; 53F7
        .dbyt col_list_5695              ; 53F9

; X 0880-08FF, Y+height 0300-03FF
col_grid_53FB:
        .dbyt col_list_56EB              ; 53FB
        .dbyt col_list_56EB              ; 53FD
        .dbyt col_list_56EB              ; 53FF
        .dbyt col_list_56E5              ; 5401
        .dbyt col_list_56E5              ; 5403
        .dbyt col_list_56E1              ; 5405
        .dbyt col_list_56E1              ; 5407
        .dbyt col_list_56E1              ; 5409
        .dbyt col_list_56E1              ; 540B
        .dbyt col_list_56E1              ; 540D
        .dbyt col_list_56E1              ; 540F
        .dbyt col_list_56E1              ; 5411
        .dbyt col_list_56E1              ; 5413
        .dbyt col_list_56E1              ; 5415
        .dbyt col_list_56E1              ; 5417
        .dbyt col_list_56E1              ; 5419
        .dbyt col_list_56E1              ; 541B
        .dbyt col_list_56E1              ; 541D
        .dbyt col_list_56E1              ; 541F
        .dbyt col_list_56E1              ; 5421
        .dbyt col_list_56E1              ; 5423
        .dbyt col_list_56E1              ; 5425
        .dbyt col_list_56E1              ; 5427
        .dbyt col_list_56E1              ; 5429
        .dbyt col_list_56E1              ; 542B
        .dbyt col_list_56E1              ; 542D
        .dbyt col_list_56E1              ; 542F
        .dbyt col_list_56E1              ; 5431
        .dbyt col_list_56E1              ; 5433
        .dbyt col_list_56E1              ; 5435
        .dbyt col_list_56E1              ; 5437
        .dbyt col_list_56E1              ; 5439
col_list_543B:
        .dbyt col_box_5710               ; 543B
        .dbyt col_box_5731               ; 543D
        .dbyt $FFFF                      ; 543F
col_list_5441:
        .dbyt col_box_5710               ; 5441
        .dbyt col_box_571B               ; 5443
        .dbyt col_box_5726               ; 5445
        .dbyt col_box_5731               ; 5447
        .dbyt $FFFF                      ; 5449
col_list_544B:
        .dbyt col_box_5752               ; 544B
        .dbyt col_box_5710               ; 544D
        .dbyt col_box_571B               ; 544F
        .dbyt col_box_5726               ; 5451
        .dbyt $FFFF                      ; 5453
col_list_5455:
        .dbyt col_box_5710               ; 5455
        .dbyt col_box_571B               ; 5457
        .dbyt col_box_5726               ; 5459
        .dbyt $FFFF                      ; 545B
col_list_545D:
        .dbyt col_box_56FA               ; 545D
        .dbyt col_box_5710               ; 545F
        .dbyt col_box_571B               ; 5461
        .dbyt col_box_5726               ; 5463
        .dbyt $FFFF                      ; 5465
col_list_5467:
        .dbyt col_box_56FA               ; 5467
        .dbyt $FFFF                      ; 5469
col_list_546B:
        .dbyt col_box_56FA               ; 546B
        .dbyt col_box_56EF               ; 546D
        .dbyt $FFFF                      ; 546F
col_list_5471:
        .dbyt col_box_56EF               ; 5471
        .dbyt $FFFF                      ; 5473
col_list_5475:
        .dbyt col_box_5731               ; 5475
        .dbyt $FFFF                      ; 5477
col_list_5479:
        .dbyt col_box_5731               ; 5479
        .dbyt col_box_573C               ; 547B
        .dbyt col_box_5726               ; 547D
        .dbyt $FFFF                      ; 547F
col_list_5481:
        .dbyt col_box_5752               ; 5481
        .dbyt col_box_573C               ; 5483
        .dbyt col_box_5726               ; 5485
        .dbyt $FFFF                      ; 5487
col_list_5489:
        .dbyt col_box_573C               ; 5489
        .dbyt col_box_5726               ; 548B
        .dbyt $FFFF                      ; 548D
col_list_548F:
        .dbyt col_box_573C               ; 548F
        .dbyt col_box_5747               ; 5491
        .dbyt col_box_5726               ; 5493
        .dbyt $FFFF                      ; 5495
col_list_5497:
        .dbyt col_box_5747               ; 5497
        .dbyt col_box_5726               ; 5499
        .dbyt $FFFF                      ; 549B
col_list_549D:
        .dbyt col_box_5747               ; 549D
        .dbyt col_box_5726               ; 549F
        .dbyt col_box_56FA               ; 54A1
        .dbyt $FFFF                      ; 54A3
col_list_54A5:
        .dbyt col_box_5747               ; 54A5
        .dbyt col_box_56FA               ; 54A7
        .dbyt $FFFF                      ; 54A9
col_list_54AB:
        .dbyt col_box_5747               ; 54AB
        .dbyt col_box_56FA               ; 54AD
        .dbyt col_box_5705               ; 54AF
        .dbyt $FFFF                      ; 54B1
col_list_54B3:
        .dbyt col_box_56FA               ; 54B3
        .dbyt col_box_5705               ; 54B5
        .dbyt $FFFF                      ; 54B7
col_list_54B9:
        .dbyt col_box_56EF               ; 54B9
        .dbyt col_box_56FA               ; 54BB
        .dbyt col_box_5705               ; 54BD
        .dbyt $FFFF                      ; 54BF
col_list_54C1:
        .dbyt col_box_56EF               ; 54C1
        .dbyt $FFFF                      ; 54C3
col_list_54C5:
        .dbyt col_box_575D               ; 54C5
        .dbyt $FFFF                      ; 54C7
col_list_54C9:
        .dbyt col_box_57B5               ; 54C9
        .dbyt col_box_577E               ; 54CB
        .dbyt col_box_57CB               ; 54CD
        .dbyt col_box_5773               ; 54CF
        .dbyt $FFFF                      ; 54D1
col_list_54D3:
        .dbyt col_box_57B5               ; 54D3
        .dbyt col_box_577E               ; 54D5
        .dbyt col_box_573C               ; 54D7
        .dbyt col_box_57CB               ; 54D9
        .dbyt col_box_5773               ; 54DB
        .dbyt $FFFF                      ; 54DD
col_list_54DF:
        .dbyt col_box_57B5               ; 54DF
        .dbyt col_box_57C0               ; 54E1
        .dbyt col_box_577E               ; 54E3
        .dbyt col_box_573C               ; 54E5
        .dbyt col_box_57CB               ; 54E7
        .dbyt col_box_5773               ; 54E9
        .dbyt $FFFF                      ; 54EB
col_list_54ED:
        .dbyt col_box_57C0               ; 54ED
        .dbyt col_box_577E               ; 54EF
        .dbyt col_box_573C               ; 54F1
        .dbyt col_box_57CB               ; 54F3
        .dbyt col_box_5773               ; 54F5
        .dbyt $FFFF                      ; 54F7
col_list_54F9:
        .dbyt col_box_5768               ; 54F9
        .dbyt col_box_577E               ; 54FB
        .dbyt col_box_573C               ; 54FD
        .dbyt col_box_57CB               ; 54FF
        .dbyt col_box_5773               ; 5501
        .dbyt $FFFF                      ; 5503
col_list_5505:
        .dbyt col_box_5768               ; 5505
        .dbyt col_box_573C               ; 5507
        .dbyt col_box_5773               ; 5509
        .dbyt $FFFF                      ; 550B
col_list_550D:
        .dbyt col_box_5768               ; 550D
        .dbyt col_box_573C               ; 550F
        .dbyt col_box_5747               ; 5511
        .dbyt col_box_5773               ; 5513
        .dbyt $FFFF                      ; 5515
col_list_5517:
        .dbyt col_box_5768               ; 5517
        .dbyt col_box_5747               ; 5519
        .dbyt $FFFF                      ; 551B
col_list_551D:
        .dbyt col_box_5768               ; 551D
        .dbyt col_box_5747               ; 551F
        .dbyt $FFFF                      ; 5521
col_list_5523:
        .dbyt col_box_5768               ; 5523
        .dbyt $FFFF                      ; 5525
col_list_5527:
        .dbyt col_box_5789               ; 5527
        .dbyt $FFFF                      ; 5529
col_list_552B:
        .dbyt col_box_5789               ; 552B
        .dbyt col_box_57AA               ; 552D
        .dbyt $FFFF                      ; 552F
col_list_5531:
        .dbyt col_box_5789               ; 5531
        .dbyt col_box_5794               ; 5533
        .dbyt col_box_57AA               ; 5535
        .dbyt $FFFF                      ; 5537
col_list_5539:
        .dbyt col_box_5789               ; 5539
        .dbyt col_box_5768               ; 553B
        .dbyt col_box_5794               ; 553D
        .dbyt col_box_57AA               ; 553F
        .dbyt $FFFF                      ; 5541
col_list_5543:
        .dbyt col_box_5789               ; 5543
        .dbyt col_box_5768               ; 5545
        .dbyt col_box_5794               ; 5547
        .dbyt col_box_579F               ; 5549
        .dbyt col_box_57AA               ; 554B
        .dbyt $FFFF                      ; 554D
col_list_554F:
        .dbyt col_box_5768               ; 554F
        .dbyt col_box_5794               ; 5551
        .dbyt col_box_579F               ; 5553
        .dbyt col_box_57AA               ; 5555
        .dbyt $FFFF                      ; 5557
col_list_5559:
        .dbyt col_box_5768               ; 5559
        .dbyt col_box_5794               ; 555B
        .dbyt col_box_579F               ; 555D
        .dbyt $FFFF                      ; 555F
col_list_5561:
        .dbyt col_box_5768               ; 5561
        .dbyt col_box_579F               ; 5563
        .dbyt $FFFF                      ; 5565
col_list_5567:
        .dbyt col_box_5768               ; 5567
        .dbyt $FFFF                      ; 5569
col_list_556B:
        .dbyt col_box_57E1               ; 556B
        .dbyt $FFFF                      ; 556D
col_list_556F:
        .dbyt col_box_5802               ; 556F
        .dbyt col_box_5789               ; 5571
        .dbyt $FFFF                      ; 5573
col_list_5575:
        .dbyt col_box_5802               ; 5575
        .dbyt col_box_57AA               ; 5577
        .dbyt col_box_5789               ; 5579
        .dbyt $FFFF                      ; 557B
col_list_557D:
        .dbyt col_box_5802               ; 557D
        .dbyt col_box_57AA               ; 557F
        .dbyt $FFFF                      ; 5581
col_list_5583:
        .dbyt col_box_5802               ; 5583
        .dbyt col_box_57AA               ; 5585
        .dbyt col_box_579F               ; 5587
        .dbyt $FFFF                      ; 5589
col_list_558B:
        .dbyt col_box_5802               ; 558B
        .dbyt col_box_57AA               ; 558D
        .dbyt col_box_579F               ; 558F
        .dbyt col_box_57F7               ; 5591
        .dbyt $FFFF                      ; 5593
col_list_5595:
        .dbyt col_box_5802               ; 5595
        .dbyt col_box_579F               ; 5597
        .dbyt col_box_57F7               ; 5599
        .dbyt $FFFF                      ; 559B
col_list_559D:
        .dbyt col_box_5802               ; 559D
        .dbyt col_box_57F7               ; 559F
        .dbyt col_box_5768               ; 55A1
        .dbyt $FFFF                      ; 55A3
col_list_55A5:
        .dbyt col_box_5802               ; 55A5
        .dbyt col_box_5768               ; 55A7
        .dbyt $FFFF                      ; 55A9
col_list_55AB:
        .dbyt col_box_5768               ; 55AB
        .dbyt col_box_5802               ; 55AD
        .dbyt $FFFF                      ; 55AF
col_list_55B1:
        .dbyt col_box_580D               ; 55B1
        .dbyt $FFFF                      ; 55B3
col_list_55B5:
        .dbyt col_box_585A               ; 55B5
        .dbyt $FFFF                      ; 55B7
col_list_55B9:
        .dbyt col_box_585A               ; 55B9
        .dbyt col_box_5839               ; 55BB
        .dbyt $FFFF                      ; 55BD
col_list_55BF:
        .dbyt col_box_585A               ; 55BF
        .dbyt col_box_5839               ; 55C1
        .dbyt col_box_582E               ; 55C3
        .dbyt $FFFF                      ; 55C5
col_list_55C7:
        .dbyt col_box_585A               ; 55C7
        .dbyt col_box_5839               ; 55C9
        .dbyt col_box_582E               ; 55CB
        .dbyt col_box_5823               ; 55CD
        .dbyt $FFFF                      ; 55CF
col_list_55D1:
        .dbyt col_box_585A               ; 55D1
        .dbyt col_box_582E               ; 55D3
        .dbyt col_box_5823               ; 55D5
        .dbyt $FFFF                      ; 55D7
col_list_55D9:
        .dbyt col_box_585A               ; 55D9
        .dbyt col_box_582E               ; 55DB
        .dbyt col_box_5823               ; 55DD
        .dbyt col_box_5818               ; 55DF
        .dbyt $FFFF                      ; 55E1
col_list_55E3:
        .dbyt col_box_585A               ; 55E3
        .dbyt col_box_5823               ; 55E5
        .dbyt col_box_5818               ; 55E7
        .dbyt $FFFF                      ; 55E9
col_list_55EB:
        .dbyt col_box_585A               ; 55EB
        .dbyt col_box_5818               ; 55ED
        .dbyt $FFFF                      ; 55EF
col_list_55F1:
        .dbyt col_box_585A               ; 55F1
        .dbyt col_box_5818               ; 55F3
        .dbyt col_box_5802               ; 55F5
        .dbyt col_box_5789               ; 55F7
        .dbyt $FFFF                      ; 55F9
col_list_55FB:
        .dbyt col_box_5818               ; 55FB
        .dbyt col_box_5802               ; 55FD
        .dbyt col_box_5789               ; 55FF
        .dbyt $FFFF                      ; 5601
col_list_5603:
        .dbyt col_box_585A               ; 5603
        .dbyt $FFFF                      ; 5605
col_list_5607:
        .dbyt col_box_585A               ; 5607
        .dbyt col_box_5839               ; 5609
        .dbyt col_box_5844               ; 560B
        .dbyt col_box_584F               ; 560D
        .dbyt $FFFF                      ; 560F
col_list_5611:
        .dbyt col_box_5865               ; 5611
        .dbyt col_box_5839               ; 5613
        .dbyt col_box_5844               ; 5615
        .dbyt col_box_584F               ; 5617
        .dbyt $FFFF                      ; 5619
col_list_561B:
        .dbyt col_box_5839               ; 561B
        .dbyt col_box_5844               ; 561D
        .dbyt col_box_584F               ; 561F
        .dbyt $FFFF                      ; 5621
col_list_5623:
        .dbyt col_box_5818               ; 5623
        .dbyt col_box_5839               ; 5625
        .dbyt col_box_5844               ; 5627
        .dbyt col_box_584F               ; 5629
        .dbyt col_box_580D               ; 562B
        .dbyt $FFFF                      ; 562D
col_list_562F:
        .dbyt col_box_5886               ; 562F
        .dbyt col_box_58BD               ; 5631
        .dbyt col_box_587B               ; 5633
        .dbyt col_box_58B2               ; 5635
        .dbyt $FFFF                      ; 5637
col_list_5639:
        .dbyt col_box_5886               ; 5639
        .dbyt col_box_58BD               ; 563B
        .dbyt col_box_587B               ; 563D
        .dbyt col_box_58B2               ; 563F
        .dbyt $FFFF                      ; 5641
col_list_5643:
        .dbyt col_box_587B               ; 5643
        .dbyt col_box_5870               ; 5645
        .dbyt col_box_5886               ; 5647
        .dbyt col_box_58B2               ; 5649
        .dbyt $FFFF                      ; 564B
col_list_564D:
        .dbyt col_box_5870               ; 564D
        .dbyt col_box_58B2               ; 564F
        .dbyt $FFFF                      ; 5651
col_list_5653:
        .dbyt col_box_5870               ; 5653
        .dbyt $FFFF                      ; 5655
col_list_5657:
        .dbyt col_box_5870               ; 5657
        .dbyt col_box_58A7               ; 5659
        .dbyt $FFFF                      ; 565B
col_list_565D:
        .dbyt col_box_587B               ; 565D
        .dbyt col_box_5891               ; 565F
        .dbyt col_box_58B2               ; 5661
        .dbyt $FFFF                      ; 5663
col_list_5665:
        .dbyt col_box_587B               ; 5665
        .dbyt col_box_5891               ; 5667
        .dbyt col_box_58B2               ; 5669
        .dbyt $FFFF                      ; 566B
col_list_566D:
        .dbyt col_box_587B               ; 566D
        .dbyt col_box_5870               ; 566F
        .dbyt col_box_5891               ; 5671
        .dbyt col_box_58B2               ; 5673
        .dbyt $FFFF                      ; 5675
col_list_5677:
        .dbyt col_box_5870               ; 5677
        .dbyt col_box_5891               ; 5679
        .dbyt col_box_58B2               ; 567B
        .dbyt $FFFF                      ; 567D
col_list_567F:
        .dbyt col_box_5870               ; 567F
        .dbyt col_box_5891               ; 5681
        .dbyt col_box_589C               ; 5683
        .dbyt $FFFF                      ; 5685
col_list_5687:
        .dbyt col_box_5870               ; 5687
        .dbyt col_box_589C               ; 5689
        .dbyt $FFFF                      ; 568B
col_list_568D:
        .dbyt col_box_5870               ; 568D
        .dbyt col_box_589C               ; 568F
        .dbyt col_box_58A7               ; 5691
        .dbyt $FFFF                      ; 5693
col_list_5695:
        .dbyt col_box_58DE               ; 5695
        .dbyt col_box_58E9               ; 5697
        .dbyt $FFFF                      ; 5699
col_list_569B:
        .dbyt col_box_58DE               ; 569B
        .dbyt col_box_584F               ; 569D
        .dbyt col_box_58E9               ; 569F
        .dbyt $FFFF                      ; 56A1
col_list_56A3:
        .dbyt col_box_584F               ; 56A3
        .dbyt col_box_58E9               ; 56A5
        .dbyt $FFFF                      ; 56A7
col_list_56A9:
        .dbyt col_box_584F               ; 56A9
        .dbyt col_box_58D3               ; 56AB
        .dbyt col_box_58E9               ; 56AD
        .dbyt $FFFF                      ; 56AF
col_list_56B1:
        .dbyt col_box_584F               ; 56B1
        .dbyt col_box_58C8               ; 56B3
        .dbyt col_box_58D3               ; 56B5
        .dbyt col_box_58E9               ; 56B7
        .dbyt $FFFF                      ; 56B9
col_list_56BB:
        .dbyt col_box_584F               ; 56BB
        .dbyt col_box_58BD               ; 56BD
        .dbyt col_box_58C8               ; 56BF
        .dbyt col_box_58D3               ; 56C1
        .dbyt col_box_58E9               ; 56C3
        .dbyt $FFFF                      ; 56C5
col_list_56C7:
        .dbyt col_box_584F               ; 56C7
        .dbyt col_box_58BD               ; 56C9
        .dbyt col_box_58C8               ; 56CB
        .dbyt col_box_58E9               ; 56CD
        .dbyt $FFFF                      ; 56CF
col_list_56D1:
        .dbyt col_box_584F               ; 56D1
        .dbyt col_box_58BD               ; 56D3
        .dbyt $FFFF                      ; 56D5
col_list_56D7:
        .dbyt col_box_5886               ; 56D7
        .dbyt col_box_584F               ; 56D9
        .dbyt col_box_58BD               ; 56DB
        .dbyt col_box_587B               ; 56DD
        .dbyt $FFFF                      ; 56DF
col_list_56E1:
        .dbyt col_box_58E9               ; 56E1
        .dbyt $FFFF                      ; 56E3
col_list_56E5:
        .dbyt col_box_58E9               ; 56E5
        .dbyt col_box_5891               ; 56E7
        .dbyt $FFFF                      ; 56E9
col_list_56EB:
        .dbyt col_box_5891               ; 56EB
        .dbyt $FFFF                      ; 56ED
col_box_56EF:
        .dbyt $0500,$0100,$01F0          ; 56EF  X 0500 Y 0100 height 00F0
        .byte $00,$10,$FF,$80,$10        ; 56F5  256 x 16 x 255, upright, type 0
col_box_56FA:
        .dbyt $0500,$0100,$01F0          ; 56FA  X 0500 Y 0100 height 00F0
        .byte $EC,$60,$10,$80,$01        ; 5700  236 x 96 x 16, upright, type 0
col_box_5705:
        .dbyt $05E0,$0100,$01F0          ; 5705  X 05E0 Y 0100 height 00F0
        .byte $30,$24,$10,$40,$01        ; 570B  48 x 36 x 16, slant X+Y, type 0
col_box_5710:
        .dbyt $0500,$0150,$0240          ; 5710  X 0500 Y 0150 height 00F0
        .byte $28,$20,$C0,$80,$0C        ; 5716  40 x 32 x 192, upright, type 0
col_box_571B:
        .dbyt $0520,$0150,$0240          ; 571B  X 0520 Y 0150 height 00F0
        .byte $20,$20,$80,$80,$05        ; 5721  32 x 32 x 128, upright, type 0
col_box_5726:
        .dbyt $0540,$0150,$0240          ; 5726  X 0540 Y 0150 height 00F0
        .byte $80,$20,$80,$82,$05        ; 572C  128 x 32 x 128, upright, type 2
col_box_5731:
        .dbyt $0510,$0160,$02C0          ; 5731  X 0510 Y 0160 height 0160
        .byte $F0,$10,$FF,$80,$04        ; 5737  240 x 16 x 255, upright, type 0
col_box_573C:
        .dbyt $05C0,$0150,$0240          ; 573C  X 05C0 Y 0150 height 00F0
        .byte $50,$20,$80,$40,$05        ; 5742  80 x 32 x 128, slant X+Y, type 0
col_box_5747:
        .dbyt $05E0,$0130,$0220          ; 5747  X 05E0 Y 0130 height 00F0
        .byte $70,$30,$40,$40,$07        ; 574D  112 x 48 x 64, slant X+Y, type 0
col_box_5752:
        .dbyt $0540,$0140,$02AF          ; 5752  X 0540 Y 0140 height 016F
        .byte $80,$10,$01,$8F,$10        ; 5758  128 x 16 x 1, upright, type F
col_box_575D:
        .dbyt $0500,$0160,$0300          ; 575D  X 0500 Y 0160 height 01A0
        .byte $00,$10,$FF,$80,$04        ; 5763  256 x 16 x 255, upright, type 0
col_box_5768:
        .dbyt $0670,$0100,$0200          ; 5768  X 0670 Y 0100 height 0100
        .byte $F0,$60,$60,$40,$07        ; 576E  240 x 96 x 96, slant X+Y, type 0
col_box_5773:
        .dbyt $0610,$0150,$0270          ; 5773  X 0610 Y 0150 height 0120
        .byte $10,$08,$90,$41,$04        ; 5779  16 x 8 x 144, slant X+Y, type 1
col_box_577E:
        .dbyt $0620,$0150,$0270          ; 577E  X 0620 Y 0150 height 0120
        .byte $60,$FF,$FF,$40,$04        ; 5784  96 x 255 x 255, slant X+Y, type 0
col_box_5789:
        .dbyt $0680,$014C,$029C          ; 5789  X 0680 Y 014C height 0150
        .byte $84,$FF,$FF,$40,$04        ; 578F  132 x 255 x 255, slant X+Y, type 0
col_box_5794:
        .dbyt $069C,$0130,$0280          ; 5794  X 069C Y 0130 height 0150
        .byte $A4,$2C,$24,$40,$07        ; 579A  164 x 44 x 36, slant X+Y, type 0
col_box_579F:
        .dbyt $06E0,$0120,$0270          ; 579F  X 06E0 Y 0120 height 0150
        .byte $60,$10,$24,$40,$07        ; 57A5  96 x 16 x 36, slant X+Y, type 0
col_box_57AA:
        .dbyt $06EC,$0130,$0280          ; 57AA  X 06EC Y 0130 height 0150
        .byte $44,$20,$54,$40,$07        ; 57B0  68 x 32 x 84, slant X+Y, type 0
col_box_57B5:
        .dbyt $0608,$0158,$02B8          ; 57B5  X 0608 Y 0158 height 0160
        .byte $10,$FF,$48,$40,$02        ; 57BB  16 x 255 x 72, slant X+Y, type 0
col_box_57C0:
        .dbyt $0600,$0150,$02B8          ; 57C0  X 0600 Y 0150 height 0168
        .byte $10,$01,$08,$40,$01        ; 57C6  16 x 1 x 8, slant X+Y, type 0
col_box_57CB:
        .dbyt $0618,$0140,$0270          ; 57CB  X 0618 Y 0140 height 0130
        .byte $10,$10,$80,$40,$10        ; 57D1  16 x 16 x 128, slant X+Y, type 0
        .byte $06,$18,$01,$40,$02,$F8,$10,$20,$10,$40,$20 ; 57D6
col_box_57E1:
        .dbyt $0600,$014C,$0300          ; 57E1  X 0600 Y 014C height 01B4
        .byte $00,$10,$FF,$80,$04        ; 57E7  256 x 16 x 255, upright, type 0
col_box_57EC:
        .dbyt $0700,$00F0,$01E0          ; 57EC  X 0700 Y 00F0 height 00F0, in no list
        .byte $00,$10,$FF,$80,$10        ; 57F2  256 x 16 x 255, upright, type 0
col_box_57F7:
        .dbyt $0710,$0110,$0260          ; 57F7  X 0710 Y 0110 height 0150
        .byte $40,$10,$24,$40,$07        ; 57FD  64 x 16 x 36, slant X+Y, type 0
col_box_5802:
        .dbyt $0750,$0100,$01F0          ; 5802  X 0750 Y 0100 height 00F0
        .byte $B0,$60,$D0,$40,$07        ; 5808  176 x 96 x 208, slant X+Y, type 0
col_box_580D:
        .dbyt $0780,$0100,$01F0          ; 580D  X 0780 Y 0100 height 00F0
        .byte $FF,$60,$D0,$40,$05        ; 5813  255 x 96 x 208, slant X+Y, type 0
col_box_5818:
        .dbyt $0738,$0140,$02F0          ; 5818  X 0738 Y 0140 height 01B0
        .byte $58,$20,$40,$4A,$07        ; 581E  88 x 32 x 64, slant X+Y, type A
col_box_5823:
        .dbyt $0750,$0140,$02F0          ; 5823  X 0750 Y 0140 height 01B0
        .byte $30,$20,$58,$4A,$07        ; 5829  48 x 32 x 88, slant X+Y, type A
col_box_582E:
        .dbyt $0768,$0140,$02F0          ; 582E  X 0768 Y 0140 height 01B0
        .byte $28,$20,$70,$4A,$07        ; 5834  40 x 32 x 112, slant X+Y, type A
col_box_5839:
        .dbyt $0780,$0140,$02F0          ; 5839  X 0780 Y 0140 height 01B0
        .byte $25,$20,$90,$40,$07        ; 583F  37 x 32 x 144, slant X+Y, type 0
col_box_5844:
        .dbyt $07A5,$0140,$02F0          ; 5844  X 07A5 Y 0140 height 01B0
        .byte $13,$20,$90,$41,$05        ; 584A  19 x 32 x 144, slant X+Y, type 1
col_box_584F:
        .dbyt $07B8,$0140,$02F0          ; 584F  X 07B8 Y 0140 height 01B0
        .byte $B8,$20,$90,$40,$05        ; 5855  184 x 32 x 144, slant X+Y, type 0
col_box_585A:
        .dbyt $0700,$0150,$0300          ; 585A  X 0700 Y 0150 height 01B0
        .byte $00,$10,$FF,$80,$04        ; 5860  256 x 16 x 255, upright, type 0
col_box_5865:
        .dbyt $07A5,$0130,$036F          ; 5865  X 07A5 Y 0130 height 023F
        .byte $13,$10,$01,$8F,$10        ; 586B  19 x 16 x 1, upright, type F
col_box_5870:
        .dbyt $0800,$0100,$01F0          ; 5870  X 0800 Y 0100 height 00F0
        .byte $C0,$20,$D0,$40,$05        ; 5876  192 x 32 x 208, slant X+Y, type 0
col_box_587B:
        .dbyt $0830,$0120,$02D0          ; 587B  X 0830 Y 0120 height 01B0
        .byte $58,$10,$20,$49,$07        ; 5881  88 x 16 x 32, slant X+Y, type 9
col_box_5886:
        .dbyt $0800,$0120,$0210          ; 5886  X 0800 Y 0120 height 00F0
        .byte $80,$30,$D0,$40,$01        ; 588C  128 x 48 x 208, slant X+Y, type 0
col_box_5891:
        .dbyt $08C0,$00E0,$0280          ; 5891  X 08C0 Y 00E0 height 01A0
        .byte $50,$40,$A0,$48,$06        ; 5897  80 x 64 x 160, slant X+Y, type 8
col_box_589C:
        .dbyt $08D0,$00E0,$01D0          ; 589C  X 08D0 Y 00E0 height 00F0
        .byte $40,$40,$B0,$40,$06        ; 58A2  64 x 64 x 176, slant X+Y, type 0
col_box_58A7:
        .dbyt $0800,$00F0,$01E0          ; 58A7  X 0800 Y 00F0 height 00F0
        .byte $FF,$20,$10,$80,$01        ; 58AD  255 x 32 x 16, upright, type 0
col_box_58B2:
        .dbyt $0888,$0120,$02B0          ; 58B2  X 0888 Y 0120 height 0190
        .byte $30,$10,$41,$44,$00        ; 58B8  48 x 16 x 65, slant X+Y, type 4
col_box_58BD:
        .dbyt $0828,$0130,$02E0          ; 58BD  X 0828 Y 0130 height 01B0
        .byte $58,$20,$40,$4A,$07        ; 58C3  88 x 32 x 64, slant X+Y, type A
col_box_58C8:
        .dbyt $0840,$0130,$0310          ; 58C8  X 0840 Y 0130 height 01E0
        .byte $40,$20,$28,$4A,$07        ; 58CE  64 x 32 x 40, slant X+Y, type A
col_box_58D3:
        .dbyt $0858,$0130,$0328          ; 58D3  X 0858 Y 0130 height 01F8
        .byte $28,$20,$28,$4A,$07        ; 58D9  40 x 32 x 40, slant X+Y, type A
col_box_58DE:
        .dbyt $0800,$0150,$0300          ; 58DE  X 0800 Y 0150 height 01B0
        .byte $FF,$FF,$FF,$80,$04        ; 58E4  255 x 255 x 255, upright, type 0
col_box_58E9:
        .dbyt $0880,$0120,$0320          ; 58E9  X 0880 Y 0120 height 0200
        .byte $FF,$FF,$FF,$40,$06        ; 58EF  255 x 255 x 255, slant X+Y, type 0

; X 0800-087F, Y+height 0100-01FF
col_grid_58F4:
        .dbyt col_list_657E              ; 58F4
        .dbyt col_list_657E              ; 58F6
        .dbyt col_list_657E              ; 58F8
        .dbyt col_list_657E              ; 58FA
        .dbyt col_list_657E              ; 58FC
        .dbyt col_list_657E              ; 58FE
        .dbyt col_list_657E              ; 5900
        .dbyt col_list_657E              ; 5902
        .dbyt col_list_657E              ; 5904
        .dbyt col_list_657E              ; 5906
        .dbyt col_list_657E              ; 5908
        .dbyt col_list_657E              ; 590A
        .dbyt col_list_657E              ; 590C
        .dbyt col_list_657E              ; 590E
        .dbyt col_list_657E              ; 5910
        .dbyt col_list_657E              ; 5912
        .dbyt col_list_657E              ; 5914
        .dbyt col_list_657E              ; 5916
        .dbyt col_list_657E              ; 5918
        .dbyt col_list_657A              ; 591A
        .dbyt col_list_657A              ; 591C
        .dbyt col_list_657A              ; 591E
        .dbyt col_list_657A              ; 5920
        .dbyt col_list_657A              ; 5922
        .dbyt col_list_657A              ; 5924
        .dbyt col_list_657A              ; 5926
        .dbyt col_list_657A              ; 5928
        .dbyt col_list_657A              ; 592A
        .dbyt col_list_657A              ; 592C
        .dbyt col_list_657A              ; 592E
        .dbyt col_list_657A              ; 5930
        .dbyt col_list_6574              ; 5932

; X 0880-08FF, Y+height 0100-01FF
col_grid_5934:
        .dbyt col_list_6596              ; 5934
        .dbyt col_list_6596              ; 5936
        .dbyt col_list_6596              ; 5938
        .dbyt col_list_6596              ; 593A
        .dbyt col_list_6596              ; 593C
        .dbyt col_list_6596              ; 593E
        .dbyt col_list_6596              ; 5940
        .dbyt col_list_6596              ; 5942
        .dbyt col_list_6596              ; 5944
        .dbyt col_list_6596              ; 5946
        .dbyt col_list_6596              ; 5948
        .dbyt col_list_6596              ; 594A
        .dbyt col_list_6596              ; 594C
        .dbyt col_list_6596              ; 594E
        .dbyt col_list_6596              ; 5950
        .dbyt col_list_6596              ; 5952
        .dbyt col_list_6596              ; 5954
        .dbyt col_list_6596              ; 5956
        .dbyt col_list_6596              ; 5958
        .dbyt col_list_6592              ; 595A
        .dbyt col_list_6592              ; 595C
        .dbyt col_list_6592              ; 595E
        .dbyt col_list_6592              ; 5960
        .dbyt col_list_6592              ; 5962
        .dbyt col_list_6592              ; 5964
        .dbyt col_list_6592              ; 5966
        .dbyt col_list_6592              ; 5968
        .dbyt col_list_658C              ; 596A
        .dbyt col_list_658C              ; 596C
        .dbyt col_list_658C              ; 596E
        .dbyt col_list_658C              ; 5970
        .dbyt col_list_6584              ; 5972

; X 0900-097F, Y+height 0100-01FF
col_grid_5974:
        .dbyt col_list_65AA              ; 5974
        .dbyt col_list_65AA              ; 5976
        .dbyt col_list_65AA              ; 5978
        .dbyt col_list_65AA              ; 597A
        .dbyt col_list_65AA              ; 597C
        .dbyt col_list_65AA              ; 597E
        .dbyt col_list_65AA              ; 5980
        .dbyt col_list_65AA              ; 5982
        .dbyt col_list_65AA              ; 5984
        .dbyt col_list_65AA              ; 5986
        .dbyt col_list_65AA              ; 5988
        .dbyt col_list_65AA              ; 598A
        .dbyt col_list_65AA              ; 598C
        .dbyt col_list_65AA              ; 598E
        .dbyt col_list_65AA              ; 5990
        .dbyt col_list_65AA              ; 5992
        .dbyt col_list_65AA              ; 5994
        .dbyt col_list_65AA              ; 5996
        .dbyt col_list_65AA              ; 5998
        .dbyt col_list_65A6              ; 599A
        .dbyt col_list_65A6              ; 599C
        .dbyt col_list_65A6              ; 599E
        .dbyt col_list_65A6              ; 59A0
        .dbyt col_list_65A6              ; 59A2
        .dbyt col_list_65A6              ; 59A4
        .dbyt col_list_65A6              ; 59A6
        .dbyt col_list_65A6              ; 59A8
        .dbyt col_list_65A0              ; 59AA
        .dbyt col_list_65A0              ; 59AC
        .dbyt col_list_659C              ; 59AE
        .dbyt col_list_659C              ; 59B0
        .dbyt col_list_659C              ; 59B2

; X 0980-09FF, Y+height 0100-01FF
col_grid_59B4:
        .dbyt col_list_65BE              ; 59B4
        .dbyt col_list_65BE              ; 59B6
        .dbyt col_list_65BE              ; 59B8
        .dbyt col_list_65BE              ; 59BA
        .dbyt col_list_65BE              ; 59BC
        .dbyt col_list_65BE              ; 59BE
        .dbyt col_list_65BE              ; 59C0
        .dbyt col_list_65BE              ; 59C2
        .dbyt col_list_65BE              ; 59C4
        .dbyt col_list_65BE              ; 59C6
        .dbyt col_list_65BE              ; 59C8
        .dbyt col_list_65BE              ; 59CA
        .dbyt col_list_65BE              ; 59CC
        .dbyt col_list_65BE              ; 59CE
        .dbyt col_list_65BE              ; 59D0
        .dbyt col_list_65BE              ; 59D2
        .dbyt col_list_65BE              ; 59D4
        .dbyt col_list_65BE              ; 59D6
        .dbyt col_list_65BE              ; 59D8
        .dbyt col_list_65BA              ; 59DA
        .dbyt col_list_65BA              ; 59DC
        .dbyt col_list_65BA              ; 59DE
        .dbyt col_list_65BA              ; 59E0
        .dbyt col_list_65BA              ; 59E2
        .dbyt col_list_65BA              ; 59E4
        .dbyt col_list_65BA              ; 59E6
        .dbyt col_list_65BA              ; 59E8
        .dbyt col_list_65B4              ; 59EA
        .dbyt col_list_65B4              ; 59EC
        .dbyt col_list_65B0              ; 59EE
        .dbyt col_list_65B0              ; 59F0
        .dbyt col_list_65B0              ; 59F2

; X 0900-097F, Y+height 0200-02FF
col_grid_59F4:
        .dbyt col_list_65C4              ; 59F4
        .dbyt col_list_65C4              ; 59F6
        .dbyt col_list_65C4              ; 59F8
        .dbyt col_list_65C4              ; 59FA
        .dbyt col_list_65C4              ; 59FC
        .dbyt col_list_65C4              ; 59FE
        .dbyt col_list_65C4              ; 5A00
        .dbyt col_list_65C4              ; 5A02
        .dbyt col_list_65C4              ; 5A04
        .dbyt col_list_65C4              ; 5A06
        .dbyt col_list_65C4              ; 5A08
        .dbyt col_list_65C4              ; 5A0A
        .dbyt col_list_65C4              ; 5A0C
        .dbyt col_list_65C4              ; 5A0E
        .dbyt col_list_65C4              ; 5A10
        .dbyt col_list_65C4              ; 5A12
        .dbyt col_list_65C4              ; 5A14
        .dbyt col_list_65C4              ; 5A16
        .dbyt col_list_65C4              ; 5A18
        .dbyt col_list_65C4              ; 5A1A
        .dbyt col_list_65C4              ; 5A1C
        .dbyt col_list_65C4              ; 5A1E
        .dbyt col_list_65C4              ; 5A20
        .dbyt col_list_65C4              ; 5A22
        .dbyt col_list_65C4              ; 5A24
        .dbyt col_list_65C4              ; 5A26
        .dbyt col_list_65C4              ; 5A28
        .dbyt col_list_65C4              ; 5A2A
        .dbyt col_list_65C4              ; 5A2C
        .dbyt col_list_65C4              ; 5A2E
        .dbyt col_list_65C4              ; 5A30
        .dbyt col_list_65C4              ; 5A32

; X 0980-09FF, Y+height 0200-02FF
col_grid_5A34:
        .dbyt col_list_65C4              ; 5A34
        .dbyt col_list_65C4              ; 5A36
        .dbyt col_list_65C4              ; 5A38
        .dbyt col_list_65C4              ; 5A3A
        .dbyt col_list_65C4              ; 5A3C
        .dbyt col_list_65C4              ; 5A3E
        .dbyt col_list_65C4              ; 5A40
        .dbyt col_list_65C4              ; 5A42
        .dbyt col_list_65C4              ; 5A44
        .dbyt col_list_65C4              ; 5A46
        .dbyt col_list_65C4              ; 5A48
        .dbyt col_list_65C4              ; 5A4A
        .dbyt col_list_65C4              ; 5A4C
        .dbyt col_list_65C4              ; 5A4E
        .dbyt col_list_65C4              ; 5A50
        .dbyt col_list_65C4              ; 5A52
        .dbyt col_list_65C4              ; 5A54
        .dbyt col_list_65C4              ; 5A56
        .dbyt col_list_65C4              ; 5A58
        .dbyt col_list_65C4              ; 5A5A
        .dbyt col_list_65C4              ; 5A5C
        .dbyt col_list_65C4              ; 5A5E
        .dbyt col_list_65C4              ; 5A60
        .dbyt col_list_65C4              ; 5A62
        .dbyt col_list_65C4              ; 5A64
        .dbyt col_list_65C4              ; 5A66
        .dbyt col_list_65C4              ; 5A68
        .dbyt col_list_65C4              ; 5A6A
        .dbyt col_list_65C4              ; 5A6C
        .dbyt col_list_65C4              ; 5A6E
        .dbyt col_list_65C4              ; 5A70
        .dbyt col_list_65C4              ; 5A72

; X 0A00-0A7F, Y+height 0100-01FF
col_grid_5A74:
        .dbyt col_list_65D6              ; 5A74
        .dbyt col_list_65D6              ; 5A76
        .dbyt col_list_65D6              ; 5A78
        .dbyt col_list_65D6              ; 5A7A
        .dbyt col_list_65D6              ; 5A7C
        .dbyt col_list_65D6              ; 5A7E
        .dbyt col_list_65D6              ; 5A80
        .dbyt col_list_65D6              ; 5A82
        .dbyt col_list_65D6              ; 5A84
        .dbyt col_list_65D6              ; 5A86
        .dbyt col_list_65D6              ; 5A88
        .dbyt col_list_65D6              ; 5A8A
        .dbyt col_list_65D6              ; 5A8C
        .dbyt col_list_65D6              ; 5A8E
        .dbyt col_list_65D6              ; 5A90
        .dbyt col_list_65D6              ; 5A92
        .dbyt col_list_65D6              ; 5A94
        .dbyt col_list_65D6              ; 5A96
        .dbyt col_list_65D6              ; 5A98
        .dbyt col_list_65D2              ; 5A9A
        .dbyt col_list_65D2              ; 5A9C
        .dbyt col_list_65D2              ; 5A9E
        .dbyt col_list_65D2              ; 5AA0
        .dbyt col_list_65D2              ; 5AA2
        .dbyt col_list_65D2              ; 5AA4
        .dbyt col_list_65D2              ; 5AA6
        .dbyt col_list_65D2              ; 5AA8
        .dbyt col_list_65CC              ; 5AAA
        .dbyt col_list_65CC              ; 5AAC
        .dbyt col_list_65C8              ; 5AAE
        .dbyt col_list_65C8              ; 5AB0
        .dbyt col_list_65C8              ; 5AB2

; X 0A80-0AFF, Y+height 0100-01FF
col_grid_5AB4:
        .dbyt col_list_65EA              ; 5AB4
        .dbyt col_list_65EA              ; 5AB6
        .dbyt col_list_65EA              ; 5AB8
        .dbyt col_list_65EA              ; 5ABA
        .dbyt col_list_65EA              ; 5ABC
        .dbyt col_list_65EA              ; 5ABE
        .dbyt col_list_65EA              ; 5AC0
        .dbyt col_list_65EA              ; 5AC2
        .dbyt col_list_65EA              ; 5AC4
        .dbyt col_list_65EA              ; 5AC6
        .dbyt col_list_65EA              ; 5AC8
        .dbyt col_list_65EA              ; 5ACA
        .dbyt col_list_65EA              ; 5ACC
        .dbyt col_list_65EA              ; 5ACE
        .dbyt col_list_65EA              ; 5AD0
        .dbyt col_list_65EA              ; 5AD2
        .dbyt col_list_65EA              ; 5AD4
        .dbyt col_list_65EA              ; 5AD6
        .dbyt col_list_65EA              ; 5AD8
        .dbyt col_list_65E6              ; 5ADA
        .dbyt col_list_65E6              ; 5ADC
        .dbyt col_list_65E6              ; 5ADE
        .dbyt col_list_65E6              ; 5AE0
        .dbyt col_list_65E6              ; 5AE2
        .dbyt col_list_65E6              ; 5AE4
        .dbyt col_list_65E6              ; 5AE6
        .dbyt col_list_65E6              ; 5AE8
        .dbyt col_list_65E0              ; 5AEA
        .dbyt col_list_65E0              ; 5AEC
        .dbyt col_list_65DC              ; 5AEE
        .dbyt col_list_65DC              ; 5AF0
        .dbyt col_list_65DC              ; 5AF2

; X 0A00-0A7F, Y+height 0200-02FF
col_grid_5AF4:
        .dbyt col_list_65F0              ; 5AF4
        .dbyt col_list_65F0              ; 5AF6
        .dbyt col_list_65F0              ; 5AF8
        .dbyt col_list_65F0              ; 5AFA
        .dbyt col_list_65F0              ; 5AFC
        .dbyt col_list_65F0              ; 5AFE
        .dbyt col_list_65F0              ; 5B00
        .dbyt col_list_65F0              ; 5B02
        .dbyt col_list_65F0              ; 5B04
        .dbyt col_list_65F0              ; 5B06
        .dbyt col_list_65F0              ; 5B08
        .dbyt col_list_65F0              ; 5B0A
        .dbyt col_list_65F0              ; 5B0C
        .dbyt col_list_65F0              ; 5B0E
        .dbyt col_list_65F0              ; 5B10
        .dbyt col_list_65F0              ; 5B12
        .dbyt col_list_65F0              ; 5B14
        .dbyt col_list_65F0              ; 5B16
        .dbyt col_list_65F0              ; 5B18
        .dbyt col_list_65F0              ; 5B1A
        .dbyt col_list_65F0              ; 5B1C
        .dbyt col_list_65F0              ; 5B1E
        .dbyt col_list_65F0              ; 5B20
        .dbyt col_list_65F0              ; 5B22
        .dbyt col_list_65F0              ; 5B24
        .dbyt col_list_65F0              ; 5B26
        .dbyt col_list_65F0              ; 5B28
        .dbyt col_list_65F0              ; 5B2A
        .dbyt col_list_65F0              ; 5B2C
        .dbyt col_list_65F0              ; 5B2E
        .dbyt col_list_65F0              ; 5B30
        .dbyt col_list_65F0              ; 5B32

; X 0A80-0AFF, Y+height 0200-02FF
col_grid_5B34:
        .dbyt col_list_65F4              ; 5B34
        .dbyt col_list_65F4              ; 5B36
        .dbyt col_list_65F4              ; 5B38
        .dbyt col_list_65F4              ; 5B3A
        .dbyt col_list_65F4              ; 5B3C
        .dbyt col_list_65F4              ; 5B3E
        .dbyt col_list_65F4              ; 5B40
        .dbyt col_list_65F4              ; 5B42
        .dbyt col_list_65F4              ; 5B44
        .dbyt col_list_65F4              ; 5B46
        .dbyt col_list_65F4              ; 5B48
        .dbyt col_list_65F4              ; 5B4A
        .dbyt col_list_65F4              ; 5B4C
        .dbyt col_list_65F4              ; 5B4E
        .dbyt col_list_65F4              ; 5B50
        .dbyt col_list_65F4              ; 5B52
        .dbyt col_list_65F4              ; 5B54
        .dbyt col_list_65F4              ; 5B56
        .dbyt col_list_65F4              ; 5B58
        .dbyt col_list_65F4              ; 5B5A
        .dbyt col_list_65F4              ; 5B5C
        .dbyt col_list_65F4              ; 5B5E
        .dbyt col_list_65F4              ; 5B60
        .dbyt col_list_65F4              ; 5B62
        .dbyt col_list_65F4              ; 5B64
        .dbyt col_list_65F4              ; 5B66
        .dbyt col_list_65F4              ; 5B68
        .dbyt col_list_65F4              ; 5B6A
        .dbyt col_list_65F4              ; 5B6C
        .dbyt col_list_65F4              ; 5B6E
        .dbyt col_list_65F4              ; 5B70
        .dbyt col_list_65F4              ; 5B72

; X 0B00-0B7F, Y+height 0100-01FF
col_grid_5B74:
        .dbyt col_list_6626              ; 5B74
        .dbyt col_list_6626              ; 5B76
        .dbyt col_list_6626              ; 5B78
        .dbyt col_list_6626              ; 5B7A
        .dbyt col_list_6626              ; 5B7C
        .dbyt col_list_6626              ; 5B7E
        .dbyt col_list_6626              ; 5B80
        .dbyt col_list_6626              ; 5B82
        .dbyt col_list_6626              ; 5B84
        .dbyt col_list_6626              ; 5B86
        .dbyt col_list_6626              ; 5B88
        .dbyt col_list_6626              ; 5B8A
        .dbyt col_list_6626              ; 5B8C
        .dbyt col_list_6626              ; 5B8E
        .dbyt col_list_6626              ; 5B90
        .dbyt col_list_6626              ; 5B92
        .dbyt col_list_6626              ; 5B94
        .dbyt col_list_6626              ; 5B96
        .dbyt col_list_6626              ; 5B98
        .dbyt col_list_6622              ; 5B9A
        .dbyt col_list_6622              ; 5B9C
        .dbyt col_list_6622              ; 5B9E
        .dbyt col_list_6622              ; 5BA0
        .dbyt col_list_6622              ; 5BA2
        .dbyt col_list_6622              ; 5BA4
        .dbyt col_list_661A              ; 5BA6
        .dbyt col_list_661A              ; 5BA8
        .dbyt col_list_660C              ; 5BAA
        .dbyt col_list_660C              ; 5BAC
        .dbyt col_list_6600              ; 5BAE
        .dbyt col_list_6600              ; 5BB0
        .dbyt col_list_65F8              ; 5BB2

; X 0B80-0BFF, Y+height 0100-01FF
col_grid_5BB4:
        .dbyt col_list_6656              ; 5BB4
        .dbyt col_list_6656              ; 5BB6
        .dbyt col_list_6656              ; 5BB8
        .dbyt col_list_6656              ; 5BBA
        .dbyt col_list_6656              ; 5BBC
        .dbyt col_list_6656              ; 5BBE
        .dbyt col_list_6656              ; 5BC0
        .dbyt col_list_6656              ; 5BC2
        .dbyt col_list_6656              ; 5BC4
        .dbyt col_list_6656              ; 5BC6
        .dbyt col_list_6656              ; 5BC8
        .dbyt col_list_6656              ; 5BCA
        .dbyt col_list_6656              ; 5BCC
        .dbyt col_list_6656              ; 5BCE
        .dbyt col_list_6656              ; 5BD0
        .dbyt col_list_6656              ; 5BD2
        .dbyt col_list_6656              ; 5BD4
        .dbyt col_list_6656              ; 5BD6
        .dbyt col_list_6656              ; 5BD8
        .dbyt col_list_6650              ; 5BDA
        .dbyt col_list_6650              ; 5BDC
        .dbyt col_list_664A              ; 5BDE
        .dbyt col_list_664A              ; 5BE0
        .dbyt col_list_664A              ; 5BE2
        .dbyt col_list_664A              ; 5BE4
        .dbyt col_list_6644              ; 5BE6
        .dbyt col_list_6644              ; 5BE8
        .dbyt col_list_663A              ; 5BEA
        .dbyt col_list_663A              ; 5BEC
        .dbyt col_list_6632              ; 5BEE
        .dbyt col_list_6632              ; 5BF0
        .dbyt col_list_662C              ; 5BF2

; X 0B00-0B7F, Y+height 0200-02FF
col_grid_5BF4:
        .dbyt col_list_6662              ; 5BF4
        .dbyt col_list_665E              ; 5BF6
        .dbyt col_list_665E              ; 5BF8
        .dbyt col_list_665E              ; 5BFA
        .dbyt col_list_665E              ; 5BFC
        .dbyt col_list_665E              ; 5BFE
        .dbyt col_list_665E              ; 5C00
        .dbyt col_list_665E              ; 5C02
        .dbyt col_list_665E              ; 5C04
        .dbyt col_list_665E              ; 5C06
        .dbyt col_list_665E              ; 5C08
        .dbyt col_list_665E              ; 5C0A
        .dbyt col_list_665E              ; 5C0C
        .dbyt col_list_665E              ; 5C0E
        .dbyt col_list_665E              ; 5C10
        .dbyt col_list_665E              ; 5C12
        .dbyt col_list_665E              ; 5C14
        .dbyt col_list_665E              ; 5C16
        .dbyt col_list_665E              ; 5C18
        .dbyt col_list_665E              ; 5C1A
        .dbyt col_list_665E              ; 5C1C
        .dbyt col_list_665E              ; 5C1E
        .dbyt col_list_665E              ; 5C20
        .dbyt col_list_665E              ; 5C22
        .dbyt col_list_665E              ; 5C24
        .dbyt col_list_665E              ; 5C26
        .dbyt col_list_665E              ; 5C28
        .dbyt col_list_665E              ; 5C2A
        .dbyt col_list_665E              ; 5C2C
        .dbyt col_list_665E              ; 5C2E
        .dbyt col_list_665E              ; 5C30
        .dbyt col_list_665E              ; 5C32

; X 0B80-0BFF, Y+height 0200-02FF
col_grid_5C34:
        .dbyt col_list_666C              ; 5C34
        .dbyt col_list_666A              ; 5C36
        .dbyt col_list_666A              ; 5C38
        .dbyt col_list_666A              ; 5C3A
        .dbyt col_list_666A              ; 5C3C
        .dbyt col_list_666A              ; 5C3E
        .dbyt col_list_666A              ; 5C40
        .dbyt col_list_666A              ; 5C42
        .dbyt col_list_666A              ; 5C44
        .dbyt col_list_666A              ; 5C46
        .dbyt col_list_666A              ; 5C48
        .dbyt col_list_666A              ; 5C4A
        .dbyt col_list_666A              ; 5C4C
        .dbyt col_list_666A              ; 5C4E
        .dbyt col_list_666A              ; 5C50
        .dbyt col_list_666A              ; 5C52
        .dbyt col_list_666A              ; 5C54
        .dbyt col_list_666A              ; 5C56
        .dbyt col_list_666A              ; 5C58
        .dbyt col_list_666A              ; 5C5A
        .dbyt col_list_666A              ; 5C5C
        .dbyt col_list_666A              ; 5C5E
        .dbyt col_list_666A              ; 5C60
        .dbyt col_list_666A              ; 5C62
        .dbyt col_list_666A              ; 5C64
        .dbyt col_list_666A              ; 5C66
        .dbyt col_list_666A              ; 5C68
        .dbyt col_list_666A              ; 5C6A
        .dbyt col_list_666A              ; 5C6C
        .dbyt col_list_666A              ; 5C6E
        .dbyt col_list_666A              ; 5C70
        .dbyt col_list_666A              ; 5C72

; X 0C00-0C7F, Y+height 0100-01FF
col_grid_5C74:
        .dbyt col_list_66B0              ; 5C74
        .dbyt col_list_66B0              ; 5C76
        .dbyt col_list_66B0              ; 5C78
        .dbyt col_list_66B0              ; 5C7A
        .dbyt col_list_66B0              ; 5C7C
        .dbyt col_list_66B0              ; 5C7E
        .dbyt col_list_66B0              ; 5C80
        .dbyt col_list_66B0              ; 5C82
        .dbyt col_list_66B0              ; 5C84
        .dbyt col_list_66B0              ; 5C86
        .dbyt col_list_66B0              ; 5C88
        .dbyt col_list_66B0              ; 5C8A
        .dbyt col_list_66B0              ; 5C8C
        .dbyt col_list_66B0              ; 5C8E
        .dbyt col_list_66B0              ; 5C90
        .dbyt col_list_66B0              ; 5C92
        .dbyt col_list_66B0              ; 5C94
        .dbyt col_list_66B0              ; 5C96
        .dbyt col_list_66B0              ; 5C98
        .dbyt col_list_66AA              ; 5C9A
        .dbyt col_list_66AA              ; 5C9C
        .dbyt col_list_66A4              ; 5C9E
        .dbyt col_list_669A              ; 5CA0
        .dbyt col_list_669A              ; 5CA2
        .dbyt col_list_6692              ; 5CA4
        .dbyt col_list_6688              ; 5CA6
        .dbyt col_list_6680              ; 5CA8
        .dbyt col_list_6678              ; 5CAA
        .dbyt col_list_6678              ; 5CAC
        .dbyt col_list_6672              ; 5CAE
        .dbyt col_list_6672              ; 5CB0
        .dbyt col_list_6672              ; 5CB2

; X 0C80-0CFF, Y+height 0100-01FF
col_grid_5CB4:
        .dbyt col_list_66C8              ; 5CB4
        .dbyt col_list_66C8              ; 5CB6
        .dbyt col_list_66C8              ; 5CB8
        .dbyt col_list_66C8              ; 5CBA
        .dbyt col_list_66C8              ; 5CBC
        .dbyt col_list_66C8              ; 5CBE
        .dbyt col_list_66C8              ; 5CC0
        .dbyt col_list_66C8              ; 5CC2
        .dbyt col_list_66C8              ; 5CC4
        .dbyt col_list_66C8              ; 5CC6
        .dbyt col_list_66C8              ; 5CC8
        .dbyt col_list_66C8              ; 5CCA
        .dbyt col_list_66C8              ; 5CCC
        .dbyt col_list_66C8              ; 5CCE
        .dbyt col_list_66C8              ; 5CD0
        .dbyt col_list_66C8              ; 5CD2
        .dbyt col_list_66C8              ; 5CD4
        .dbyt col_list_66C8              ; 5CD6
        .dbyt col_list_66C8              ; 5CD8
        .dbyt col_list_66C8              ; 5CDA
        .dbyt col_list_66C8              ; 5CDC
        .dbyt col_list_66C8              ; 5CDE
        .dbyt col_list_66C2              ; 5CE0
        .dbyt col_list_66BC              ; 5CE2
        .dbyt col_list_66BC              ; 5CE4
        .dbyt col_list_66BC              ; 5CE6
        .dbyt col_list_66BC              ; 5CE8
        .dbyt col_list_66B8              ; 5CEA
        .dbyt col_list_66B8              ; 5CEC
        .dbyt col_list_66B8              ; 5CEE
        .dbyt col_list_66B8              ; 5CF0
        .dbyt col_list_66B8              ; 5CF2

; X 0C00-0C7F, Y+height 0200-02FF
col_grid_5CF4:
        .dbyt col_list_66CC              ; 5CF4
        .dbyt col_list_66CC              ; 5CF6
        .dbyt col_list_66CC              ; 5CF8
        .dbyt col_list_66CC              ; 5CFA
        .dbyt col_list_66CC              ; 5CFC
        .dbyt col_list_66CC              ; 5CFE
        .dbyt col_list_66CC              ; 5D00
        .dbyt col_list_66CC              ; 5D02
        .dbyt col_list_66CC              ; 5D04
        .dbyt col_list_66CC              ; 5D06
        .dbyt col_list_66CC              ; 5D08
        .dbyt col_list_66CC              ; 5D0A
        .dbyt col_list_66CC              ; 5D0C
        .dbyt col_list_66CC              ; 5D0E
        .dbyt col_list_66CC              ; 5D10
        .dbyt col_list_66CC              ; 5D12
        .dbyt col_list_66CC              ; 5D14
        .dbyt col_list_66CC              ; 5D16
        .dbyt col_list_66CC              ; 5D18
        .dbyt col_list_66CC              ; 5D1A
        .dbyt col_list_66CC              ; 5D1C
        .dbyt col_list_66CC              ; 5D1E
        .dbyt col_list_66CC              ; 5D20
        .dbyt col_list_66CC              ; 5D22
        .dbyt col_list_66CC              ; 5D24
        .dbyt col_list_66CC              ; 5D26
        .dbyt col_list_66CC              ; 5D28
        .dbyt col_list_66CC              ; 5D2A
        .dbyt col_list_66CC              ; 5D2C
        .dbyt col_list_66CC              ; 5D2E
        .dbyt col_list_66CC              ; 5D30
        .dbyt col_list_66CC              ; 5D32

; X 0C80-0CFF, Y+height 0200-02FF
col_grid_5D34:
        .dbyt col_list_66D2              ; 5D34
        .dbyt col_list_66D2              ; 5D36
        .dbyt col_list_66D2              ; 5D38
        .dbyt col_list_66D2              ; 5D3A
        .dbyt col_list_66D2              ; 5D3C
        .dbyt col_list_66D2              ; 5D3E
        .dbyt col_list_66D2              ; 5D40
        .dbyt col_list_66D2              ; 5D42
        .dbyt col_list_66D2              ; 5D44
        .dbyt col_list_66D2              ; 5D46
        .dbyt col_list_66D2              ; 5D48
        .dbyt col_list_66D2              ; 5D4A
        .dbyt col_list_66D2              ; 5D4C
        .dbyt col_list_66D2              ; 5D4E
        .dbyt col_list_66D2              ; 5D50
        .dbyt col_list_66D2              ; 5D52
        .dbyt col_list_66D2              ; 5D54
        .dbyt col_list_66D2              ; 5D56
        .dbyt col_list_66D2              ; 5D58
        .dbyt col_list_66D2              ; 5D5A
        .dbyt col_list_66D2              ; 5D5C
        .dbyt col_list_66D2              ; 5D5E
        .dbyt col_list_66D2              ; 5D60
        .dbyt col_list_66D2              ; 5D62
        .dbyt col_list_66D2              ; 5D64
        .dbyt col_list_66D2              ; 5D66
        .dbyt col_list_66D2              ; 5D68
        .dbyt col_list_66D2              ; 5D6A
        .dbyt col_list_66D2              ; 5D6C
        .dbyt col_list_66D2              ; 5D6E
        .dbyt col_list_66D2              ; 5D70
        .dbyt col_list_66D2              ; 5D72

; X 0D00-0D7F, Y+height 0200-02FF
col_grid_5D74:
        .dbyt col_list_66D6              ; 5D74
        .dbyt col_list_66D6              ; 5D76
        .dbyt col_list_66D6              ; 5D78
        .dbyt col_list_66D6              ; 5D7A
        .dbyt col_list_66D6              ; 5D7C
        .dbyt col_list_66D6              ; 5D7E
        .dbyt col_list_66D6              ; 5D80
        .dbyt col_list_66D6              ; 5D82
        .dbyt col_list_66D6              ; 5D84
        .dbyt col_list_66D6              ; 5D86
        .dbyt col_list_66D6              ; 5D88
        .dbyt col_list_66D6              ; 5D8A
        .dbyt col_list_66D6              ; 5D8C
        .dbyt col_list_66D6              ; 5D8E
        .dbyt col_list_66D6              ; 5D90
        .dbyt col_list_66D6              ; 5D92
        .dbyt col_list_66D6              ; 5D94
        .dbyt col_list_66D6              ; 5D96
        .dbyt col_list_66D6              ; 5D98
        .dbyt col_list_66D6              ; 5D9A
        .dbyt col_list_66D6              ; 5D9C
        .dbyt col_list_66D6              ; 5D9E
        .dbyt col_list_66D6              ; 5DA0
        .dbyt col_list_66D6              ; 5DA2
        .dbyt col_list_66D6              ; 5DA4
        .dbyt col_list_66D6              ; 5DA6
        .dbyt col_list_66D6              ; 5DA8
        .dbyt col_list_66D6              ; 5DAA
        .dbyt col_list_66D6              ; 5DAC
        .dbyt col_list_66D6              ; 5DAE
        .dbyt col_list_66D6              ; 5DB0
        .dbyt col_list_66D6              ; 5DB2

; X 0D80-0DFF, Y+height 0200-02FF
col_grid_5DB4:
        .dbyt col_list_66D6              ; 5DB4
        .dbyt col_list_66D6              ; 5DB6
        .dbyt col_list_66D6              ; 5DB8
        .dbyt col_list_66D6              ; 5DBA
        .dbyt col_list_66D6              ; 5DBC
        .dbyt col_list_66D6              ; 5DBE
        .dbyt col_list_66D6              ; 5DC0
        .dbyt col_list_66D6              ; 5DC2
        .dbyt col_list_66D6              ; 5DC4
        .dbyt col_list_66D6              ; 5DC6
        .dbyt col_list_66D6              ; 5DC8
        .dbyt col_list_66D6              ; 5DCA
        .dbyt col_list_66D6              ; 5DCC
        .dbyt col_list_66D6              ; 5DCE
        .dbyt col_list_66D6              ; 5DD0
        .dbyt col_list_66D6              ; 5DD2
        .dbyt col_list_66D6              ; 5DD4
        .dbyt col_list_66D6              ; 5DD6
        .dbyt col_list_66D6              ; 5DD8
        .dbyt col_list_66D6              ; 5DDA
        .dbyt col_list_66D6              ; 5DDC
        .dbyt col_list_66D6              ; 5DDE
        .dbyt col_list_66D6              ; 5DE0
        .dbyt col_list_66D6              ; 5DE2
        .dbyt col_list_66D6              ; 5DE4
        .dbyt col_list_66D6              ; 5DE6
        .dbyt col_list_66D6              ; 5DE8
        .dbyt col_list_66D6              ; 5DEA
        .dbyt col_list_66D6              ; 5DEC
        .dbyt col_list_66D6              ; 5DEE
        .dbyt col_list_66D6              ; 5DF0
        .dbyt col_list_66D6              ; 5DF2

; X 0D00-0D7F, Y+height 0100-01FF
col_grid_5DF4:
        .dbyt col_list_6706              ; 5DF4
        .dbyt col_list_6706              ; 5DF6
        .dbyt col_list_6706              ; 5DF8
        .dbyt col_list_6706              ; 5DFA
        .dbyt col_list_6706              ; 5DFC
        .dbyt col_list_6706              ; 5DFE
        .dbyt col_list_6706              ; 5E00
        .dbyt col_list_6706              ; 5E02
        .dbyt col_list_6706              ; 5E04
        .dbyt col_list_6706              ; 5E06
        .dbyt col_list_6706              ; 5E08
        .dbyt col_list_6706              ; 5E0A
        .dbyt col_list_6706              ; 5E0C
        .dbyt col_list_6706              ; 5E0E
        .dbyt col_list_6706              ; 5E10
        .dbyt col_list_6706              ; 5E12
        .dbyt col_list_6706              ; 5E14
        .dbyt col_list_6706              ; 5E16
        .dbyt col_list_6706              ; 5E18
        .dbyt col_list_6706              ; 5E1A
        .dbyt col_list_6700              ; 5E1C
        .dbyt col_list_66F8              ; 5E1E
        .dbyt col_list_66EC              ; 5E20
        .dbyt col_list_66EC              ; 5E22
        .dbyt col_list_66E4              ; 5E24
        .dbyt col_list_66E4              ; 5E26
        .dbyt col_list_66DE              ; 5E28
        .dbyt col_list_66DA              ; 5E2A
        .dbyt col_list_66DA              ; 5E2C
        .dbyt col_list_66DA              ; 5E2E
        .dbyt col_list_66DA              ; 5E30
        .dbyt col_list_66DA              ; 5E32

; X 0D80-0DFF, Y+height 0100-01FF
col_grid_5E34:
        .dbyt col_list_6726              ; 5E34
        .dbyt col_list_6726              ; 5E36
        .dbyt col_list_6726              ; 5E38
        .dbyt col_list_6726              ; 5E3A
        .dbyt col_list_6726              ; 5E3C
        .dbyt col_list_6726              ; 5E3E
        .dbyt col_list_6726              ; 5E40
        .dbyt col_list_6726              ; 5E42
        .dbyt col_list_6726              ; 5E44
        .dbyt col_list_6726              ; 5E46
        .dbyt col_list_6726              ; 5E48
        .dbyt col_list_6726              ; 5E4A
        .dbyt col_list_6726              ; 5E4C
        .dbyt col_list_6726              ; 5E4E
        .dbyt col_list_6726              ; 5E50
        .dbyt col_list_6726              ; 5E52
        .dbyt col_list_6726              ; 5E54
        .dbyt col_list_6726              ; 5E56
        .dbyt col_list_6726              ; 5E58
        .dbyt col_list_6722              ; 5E5A
        .dbyt col_list_6722              ; 5E5C
        .dbyt col_list_6722              ; 5E5E
        .dbyt col_list_671C              ; 5E60
        .dbyt col_list_671C              ; 5E62
        .dbyt col_list_6718              ; 5E64
        .dbyt col_list_6712              ; 5E66
        .dbyt col_list_6712              ; 5E68
        .dbyt col_list_670E              ; 5E6A
        .dbyt col_list_670E              ; 5E6C
        .dbyt col_list_670E              ; 5E6E
        .dbyt col_list_670E              ; 5E70
        .dbyt col_list_670E              ; 5E72

; X 0E00-0E7F, Y+height 0100-01FF
col_grid_5E74:
        .dbyt col_list_674C              ; 5E74
        .dbyt col_list_674C              ; 5E76
        .dbyt col_list_674C              ; 5E78
        .dbyt col_list_674C              ; 5E7A
        .dbyt col_list_674C              ; 5E7C
        .dbyt col_list_674C              ; 5E7E
        .dbyt col_list_674C              ; 5E80
        .dbyt col_list_674C              ; 5E82
        .dbyt col_list_674C              ; 5E84
        .dbyt col_list_674C              ; 5E86
        .dbyt col_list_674C              ; 5E88
        .dbyt col_list_674C              ; 5E8A
        .dbyt col_list_674C              ; 5E8C
        .dbyt col_list_674C              ; 5E8E
        .dbyt col_list_674C              ; 5E90
        .dbyt col_list_674C              ; 5E92
        .dbyt col_list_674C              ; 5E94
        .dbyt col_list_674C              ; 5E96
        .dbyt col_list_674C              ; 5E98
        .dbyt col_list_6746              ; 5E9A
        .dbyt col_list_6746              ; 5E9C
        .dbyt col_list_6742              ; 5E9E
        .dbyt col_list_6742              ; 5EA0
        .dbyt col_list_673A              ; 5EA2
        .dbyt col_list_673A              ; 5EA4
        .dbyt col_list_6732              ; 5EA6
        .dbyt col_list_6732              ; 5EA8
        .dbyt col_list_672C              ; 5EAA
        .dbyt col_list_672C              ; 5EAC
        .dbyt col_list_672C              ; 5EAE
        .dbyt col_list_672C              ; 5EB0
        .dbyt col_list_672C              ; 5EB2

; X 0E80-0EFF, Y+height 0100-01FF
col_grid_5EB4:
        .dbyt col_list_677A              ; 5EB4
        .dbyt col_list_677A              ; 5EB6
        .dbyt col_list_677A              ; 5EB8
        .dbyt col_list_677A              ; 5EBA
        .dbyt col_list_677A              ; 5EBC
        .dbyt col_list_677A              ; 5EBE
        .dbyt col_list_677A              ; 5EC0
        .dbyt col_list_677A              ; 5EC2
        .dbyt col_list_677A              ; 5EC4
        .dbyt col_list_677A              ; 5EC6
        .dbyt col_list_677A              ; 5EC8
        .dbyt col_list_677A              ; 5ECA
        .dbyt col_list_677A              ; 5ECC
        .dbyt col_list_677A              ; 5ECE
        .dbyt col_list_677A              ; 5ED0
        .dbyt col_list_677A              ; 5ED2
        .dbyt col_list_677A              ; 5ED4
        .dbyt col_list_677A              ; 5ED6
        .dbyt col_list_677A              ; 5ED8
        .dbyt col_list_6776              ; 5EDA
        .dbyt col_list_6776              ; 5EDC
        .dbyt col_list_6770              ; 5EDE
        .dbyt col_list_6770              ; 5EE0
        .dbyt col_list_6766              ; 5EE2
        .dbyt col_list_6766              ; 5EE4
        .dbyt col_list_675E              ; 5EE6
        .dbyt col_list_675E              ; 5EE8
        .dbyt col_list_6758              ; 5EEA
        .dbyt col_list_6758              ; 5EEC
        .dbyt col_list_6754              ; 5EEE
        .dbyt col_list_6754              ; 5EF0
        .dbyt col_list_6754              ; 5EF2

; X 0E00-0E7F, Y+height 0200-02FF
col_grid_5EF4:
        .dbyt col_list_6780              ; 5EF4
        .dbyt col_list_6780              ; 5EF6
        .dbyt col_list_6780              ; 5EF8
        .dbyt col_list_6780              ; 5EFA
        .dbyt col_list_6780              ; 5EFC
        .dbyt col_list_6780              ; 5EFE
        .dbyt col_list_6780              ; 5F00
        .dbyt col_list_6780              ; 5F02
        .dbyt col_list_6780              ; 5F04
        .dbyt col_list_6780              ; 5F06
        .dbyt col_list_6780              ; 5F08
        .dbyt col_list_6780              ; 5F0A
        .dbyt col_list_6780              ; 5F0C
        .dbyt col_list_6780              ; 5F0E
        .dbyt col_list_6780              ; 5F10
        .dbyt col_list_6780              ; 5F12
        .dbyt col_list_6780              ; 5F14
        .dbyt col_list_6780              ; 5F16
        .dbyt col_list_6780              ; 5F18
        .dbyt col_list_6780              ; 5F1A
        .dbyt col_list_6780              ; 5F1C
        .dbyt col_list_6780              ; 5F1E
        .dbyt col_list_6780              ; 5F20
        .dbyt col_list_6780              ; 5F22
        .dbyt col_list_6780              ; 5F24
        .dbyt col_list_6780              ; 5F26
        .dbyt col_list_6780              ; 5F28
        .dbyt col_list_6780              ; 5F2A
        .dbyt col_list_6780              ; 5F2C
        .dbyt col_list_6780              ; 5F2E
        .dbyt col_list_6780              ; 5F30
        .dbyt col_list_6780              ; 5F32

; X 0E80-0EFF, Y+height 0200-02FF
col_grid_5F34:
        .dbyt col_list_6786              ; 5F34
        .dbyt col_list_6786              ; 5F36
        .dbyt col_list_6786              ; 5F38
        .dbyt col_list_6786              ; 5F3A
        .dbyt col_list_6786              ; 5F3C
        .dbyt col_list_6786              ; 5F3E
        .dbyt col_list_6786              ; 5F40
        .dbyt col_list_6786              ; 5F42
        .dbyt col_list_6786              ; 5F44
        .dbyt col_list_6786              ; 5F46
        .dbyt col_list_6786              ; 5F48
        .dbyt col_list_6786              ; 5F4A
        .dbyt col_list_6786              ; 5F4C
        .dbyt col_list_6786              ; 5F4E
        .dbyt col_list_6786              ; 5F50
        .dbyt col_list_6786              ; 5F52
        .dbyt col_list_6786              ; 5F54
        .dbyt col_list_6786              ; 5F56
        .dbyt col_list_6786              ; 5F58
        .dbyt col_list_6786              ; 5F5A
        .dbyt col_list_6786              ; 5F5C
        .dbyt col_list_6786              ; 5F5E
        .dbyt col_list_6786              ; 5F60
        .dbyt col_list_6786              ; 5F62
        .dbyt col_list_6786              ; 5F64
        .dbyt col_list_6786              ; 5F66
        .dbyt col_list_6786              ; 5F68
        .dbyt col_list_6786              ; 5F6A
        .dbyt col_list_6786              ; 5F6C
        .dbyt col_list_6786              ; 5F6E
        .dbyt col_list_6786              ; 5F70
        .dbyt col_list_6786              ; 5F72

; X 0F00-0F7F, Y+height 0100-01FF
col_grid_5F74:
        .dbyt col_list_67A2              ; 5F74
        .dbyt col_list_67A2              ; 5F76
        .dbyt col_list_67A2              ; 5F78
        .dbyt col_list_67A2              ; 5F7A
        .dbyt col_list_67A2              ; 5F7C
        .dbyt col_list_67A2              ; 5F7E
        .dbyt col_list_67A2              ; 5F80
        .dbyt col_list_67A2              ; 5F82
        .dbyt col_list_67A2              ; 5F84
        .dbyt col_list_67A2              ; 5F86
        .dbyt col_list_67A2              ; 5F88
        .dbyt col_list_67A2              ; 5F8A
        .dbyt col_list_67A2              ; 5F8C
        .dbyt col_list_67A2              ; 5F8E
        .dbyt col_list_67A2              ; 5F90
        .dbyt col_list_67A2              ; 5F92
        .dbyt col_list_67A2              ; 5F94
        .dbyt col_list_67A2              ; 5F96
        .dbyt col_list_67A2              ; 5F98
        .dbyt col_list_679E              ; 5F9A
        .dbyt col_list_679E              ; 5F9C
        .dbyt col_list_679E              ; 5F9E
        .dbyt col_list_679E              ; 5FA0
        .dbyt col_list_6798              ; 5FA2
        .dbyt col_list_6798              ; 5FA4
        .dbyt col_list_6790              ; 5FA6
        .dbyt col_list_6790              ; 5FA8
        .dbyt col_list_678A              ; 5FAA
        .dbyt col_list_678A              ; 5FAC
        .dbyt col_list_678A              ; 5FAE
        .dbyt col_list_678A              ; 5FB0
        .dbyt col_list_678A              ; 5FB2

; X 0F80-0FFF, Y+height 0100-01FF
col_grid_5FB4:
        .dbyt col_list_67B6              ; 5FB4
        .dbyt col_list_67B6              ; 5FB6
        .dbyt col_list_67B6              ; 5FB8
        .dbyt col_list_67B6              ; 5FBA
        .dbyt col_list_67B6              ; 5FBC
        .dbyt col_list_67B6              ; 5FBE
        .dbyt col_list_67B6              ; 5FC0
        .dbyt col_list_67B6              ; 5FC2
        .dbyt col_list_67B6              ; 5FC4
        .dbyt col_list_67B6              ; 5FC6
        .dbyt col_list_67B6              ; 5FC8
        .dbyt col_list_67B6              ; 5FCA
        .dbyt col_list_67B6              ; 5FCC
        .dbyt col_list_67B6              ; 5FCE
        .dbyt col_list_67B6              ; 5FD0
        .dbyt col_list_67B6              ; 5FD2
        .dbyt col_list_67B6              ; 5FD4
        .dbyt col_list_67B6              ; 5FD6
        .dbyt col_list_67B6              ; 5FD8
        .dbyt col_list_67B2              ; 5FDA
        .dbyt col_list_67B2              ; 5FDC
        .dbyt col_list_67B2              ; 5FDE
        .dbyt col_list_67B2              ; 5FE0
        .dbyt col_list_67B2              ; 5FE2
        .dbyt col_list_67B2              ; 5FE4
        .dbyt col_list_67AC              ; 5FE6
        .dbyt col_list_67AC              ; 5FE8
        .dbyt col_list_67A8              ; 5FEA
        .dbyt col_list_67A8              ; 5FEC
        .dbyt col_list_67A8              ; 5FEE
        .dbyt col_list_67A8              ; 5FF0
        .dbyt col_list_67A8              ; 5FF2

; X 0F00-0F7F, Y+height 0200-02FF
col_grid_5FF4:
        .dbyt col_list_67BC              ; 5FF4
        .dbyt col_list_67BC              ; 5FF6
        .dbyt col_list_67BC              ; 5FF8
        .dbyt col_list_67BC              ; 5FFA
        .dbyt col_list_67BC              ; 5FFC
        .dbyt col_list_67BC              ; 5FFE
        .dbyt col_list_67BC              ; 6000
        .dbyt col_list_67BC              ; 6002
        .dbyt col_list_67BC              ; 6004
        .dbyt col_list_67BC              ; 6006
        .dbyt col_list_67BC              ; 6008
        .dbyt col_list_67BC              ; 600A
        .dbyt col_list_67BC              ; 600C
        .dbyt col_list_67BC              ; 600E
        .dbyt col_list_67BC              ; 6010
        .dbyt col_list_67BC              ; 6012
        .dbyt col_list_67BC              ; 6014
        .dbyt col_list_67BC              ; 6016
        .dbyt col_list_67BC              ; 6018
        .dbyt col_list_67BC              ; 601A
        .dbyt col_list_67BC              ; 601C
        .dbyt col_list_67BC              ; 601E
        .dbyt col_list_67BC              ; 6020
        .dbyt col_list_67BC              ; 6022
        .dbyt col_list_67BC              ; 6024
        .dbyt col_list_67BC              ; 6026
        .dbyt col_list_67BC              ; 6028
        .dbyt col_list_67BC              ; 602A
        .dbyt col_list_67BC              ; 602C
        .dbyt col_list_67BC              ; 602E
        .dbyt col_list_67BC              ; 6030
        .dbyt col_list_67BC              ; 6032

; X 0F80-0FFF, Y+height 0200-02FF
col_grid_6034:
        .dbyt col_list_67C2              ; 6034
        .dbyt col_list_67C2              ; 6036
        .dbyt col_list_67C2              ; 6038
        .dbyt col_list_67C2              ; 603A
        .dbyt col_list_67C2              ; 603C
        .dbyt col_list_67C2              ; 603E
        .dbyt col_list_67C2              ; 6040
        .dbyt col_list_67C2              ; 6042
        .dbyt col_list_67C2              ; 6044
        .dbyt col_list_67C2              ; 6046
        .dbyt col_list_67C2              ; 6048
        .dbyt col_list_67C2              ; 604A
        .dbyt col_list_67C2              ; 604C
        .dbyt col_list_67C2              ; 604E
        .dbyt col_list_67C2              ; 6050
        .dbyt col_list_67C2              ; 6052
        .dbyt col_list_67C2              ; 6054
        .dbyt col_list_67C2              ; 6056
        .dbyt col_list_67C2              ; 6058
        .dbyt col_list_67C2              ; 605A
        .dbyt col_list_67C2              ; 605C
        .dbyt col_list_67C2              ; 605E
        .dbyt col_list_67C2              ; 6060
        .dbyt col_list_67C2              ; 6062
        .dbyt col_list_67C2              ; 6064
        .dbyt col_list_67C2              ; 6066
        .dbyt col_list_67C2              ; 6068
        .dbyt col_list_67C2              ; 606A
        .dbyt col_list_67C2              ; 606C
        .dbyt col_list_67C2              ; 606E
        .dbyt col_list_67C2              ; 6070
        .dbyt col_list_67C2              ; 6072

; X 1000-107F, Y+height 0100-01FF
col_grid_6074:
        .dbyt col_list_67D0              ; 6074
        .dbyt col_list_67D0              ; 6076
        .dbyt col_list_67D0              ; 6078
        .dbyt col_list_67D0              ; 607A
        .dbyt col_list_67D0              ; 607C
        .dbyt col_list_67D0              ; 607E
        .dbyt col_list_67D0              ; 6080
        .dbyt col_list_67D0              ; 6082
        .dbyt col_list_67D0              ; 6084
        .dbyt col_list_67D0              ; 6086
        .dbyt col_list_67D0              ; 6088
        .dbyt col_list_67D0              ; 608A
        .dbyt col_list_67D0              ; 608C
        .dbyt col_list_67D0              ; 608E
        .dbyt col_list_67D0              ; 6090
        .dbyt col_list_67D0              ; 6092
        .dbyt col_list_67D0              ; 6094
        .dbyt col_list_67D0              ; 6096
        .dbyt col_list_67D0              ; 6098
        .dbyt col_list_67D0              ; 609A
        .dbyt col_list_67D0              ; 609C
        .dbyt col_list_67D0              ; 609E
        .dbyt col_list_67D0              ; 60A0
        .dbyt col_list_67D0              ; 60A2
        .dbyt col_list_67D0              ; 60A4
        .dbyt col_list_67CA              ; 60A6
        .dbyt col_list_67CA              ; 60A8
        .dbyt col_list_67C6              ; 60AA
        .dbyt col_list_67C6              ; 60AC
        .dbyt col_list_67C6              ; 60AE
        .dbyt col_list_67C6              ; 60B0
        .dbyt col_list_67C6              ; 60B2

; X 1080-10FF, Y+height 0100-01FF
col_grid_60B4:
        .dbyt col_list_67F8              ; 60B4
        .dbyt col_list_67F8              ; 60B6
        .dbyt col_list_67F8              ; 60B8
        .dbyt col_list_67F8              ; 60BA
        .dbyt col_list_67F8              ; 60BC
        .dbyt col_list_67F8              ; 60BE
        .dbyt col_list_67F8              ; 60C0
        .dbyt col_list_67F8              ; 60C2
        .dbyt col_list_67F8              ; 60C4
        .dbyt col_list_67F8              ; 60C6
        .dbyt col_list_67F8              ; 60C8
        .dbyt col_list_67F8              ; 60CA
        .dbyt col_list_67F8              ; 60CC
        .dbyt col_list_67F8              ; 60CE
        .dbyt col_list_67F8              ; 60D0
        .dbyt col_list_67F8              ; 60D2
        .dbyt col_list_67F8              ; 60D4
        .dbyt col_list_67F8              ; 60D6
        .dbyt col_list_67F8              ; 60D8
        .dbyt col_list_67F8              ; 60DA
        .dbyt col_list_67F8              ; 60DC
        .dbyt col_list_67F8              ; 60DE
        .dbyt col_list_67F8              ; 60E0
        .dbyt col_list_67F8              ; 60E2
        .dbyt col_list_67F8              ; 60E4
        .dbyt col_list_67F2              ; 60E6
        .dbyt col_list_67F2              ; 60E8
        .dbyt col_list_67EA              ; 60EA
        .dbyt col_list_67EA              ; 60EC
        .dbyt col_list_67E0              ; 60EE
        .dbyt col_list_67E0              ; 60F0
        .dbyt col_list_67D4              ; 60F2

; X 1000-107F, Y+height 0200-02FF
col_grid_60F4:
        .dbyt col_list_67FC              ; 60F4
        .dbyt col_list_67FC              ; 60F6
        .dbyt col_list_67FC              ; 60F8
        .dbyt col_list_67FC              ; 60FA
        .dbyt col_list_67FC              ; 60FC
        .dbyt col_list_67FC              ; 60FE
        .dbyt col_list_67FC              ; 6100
        .dbyt col_list_67FC              ; 6102
        .dbyt col_list_67FC              ; 6104
        .dbyt col_list_67FC              ; 6106
        .dbyt col_list_67FC              ; 6108
        .dbyt col_list_67FC              ; 610A
        .dbyt col_list_67FC              ; 610C
        .dbyt col_list_67FC              ; 610E
        .dbyt col_list_67FC              ; 6110
        .dbyt col_list_67FC              ; 6112
        .dbyt col_list_67FC              ; 6114
        .dbyt col_list_67FC              ; 6116
        .dbyt col_list_67FC              ; 6118
        .dbyt col_list_67FC              ; 611A
        .dbyt col_list_67FC              ; 611C
        .dbyt col_list_67FC              ; 611E
        .dbyt col_list_67FC              ; 6120
        .dbyt col_list_67FC              ; 6122
        .dbyt col_list_67FC              ; 6124
        .dbyt col_list_67FC              ; 6126
        .dbyt col_list_67FC              ; 6128
        .dbyt col_list_67FC              ; 612A
        .dbyt col_list_67FC              ; 612C
        .dbyt col_list_67FC              ; 612E
        .dbyt col_list_67FC              ; 6130
        .dbyt col_list_67FC              ; 6132

; X 1080-10FF, Y+height 0200-02FF
col_grid_6134:
        .dbyt col_list_680A              ; 6134
        .dbyt col_list_680A              ; 6136
        .dbyt col_list_680A              ; 6138
        .dbyt col_list_6800              ; 613A
        .dbyt col_list_6800              ; 613C
        .dbyt col_list_6800              ; 613E
        .dbyt col_list_6800              ; 6140
        .dbyt col_list_6800              ; 6142
        .dbyt col_list_6800              ; 6144
        .dbyt col_list_6800              ; 6146
        .dbyt col_list_6800              ; 6148
        .dbyt col_list_6800              ; 614A
        .dbyt col_list_6800              ; 614C
        .dbyt col_list_6800              ; 614E
        .dbyt col_list_6800              ; 6150
        .dbyt col_list_6800              ; 6152
        .dbyt col_list_6800              ; 6154
        .dbyt col_list_6800              ; 6156
        .dbyt col_list_6800              ; 6158
        .dbyt col_list_6800              ; 615A
        .dbyt col_list_6800              ; 615C
        .dbyt col_list_6800              ; 615E
        .dbyt col_list_6800              ; 6160
        .dbyt col_list_6800              ; 6162
        .dbyt col_list_6800              ; 6164
        .dbyt col_list_6800              ; 6166
        .dbyt col_list_6800              ; 6168
        .dbyt col_list_6800              ; 616A
        .dbyt col_list_6800              ; 616C
        .dbyt col_list_6800              ; 616E
        .dbyt col_list_6800              ; 6170
        .dbyt col_list_6800              ; 6172

; X 1100-117F, Y+height 0100-01FF
col_grid_6174:
        .dbyt col_list_6824              ; 6174
        .dbyt col_list_6824              ; 6176
        .dbyt col_list_6824              ; 6178
        .dbyt col_list_6824              ; 617A
        .dbyt col_list_6824              ; 617C
        .dbyt col_list_6824              ; 617E
        .dbyt col_list_6824              ; 6180
        .dbyt col_list_6824              ; 6182
        .dbyt col_list_6824              ; 6184
        .dbyt col_list_6824              ; 6186
        .dbyt col_list_6824              ; 6188
        .dbyt col_list_6824              ; 618A
        .dbyt col_list_6824              ; 618C
        .dbyt col_list_681C              ; 618E
        .dbyt col_list_681C              ; 6190
        .dbyt col_list_6816              ; 6192
        .dbyt col_list_6816              ; 6194
        .dbyt col_list_6816              ; 6196
        .dbyt col_list_6816              ; 6198
        .dbyt col_list_6816              ; 619A
        .dbyt col_list_6816              ; 619C
        .dbyt col_list_6816              ; 619E
        .dbyt col_list_6816              ; 61A0
        .dbyt col_list_6816              ; 61A2
        .dbyt col_list_6816              ; 61A4
        .dbyt col_list_6816              ; 61A6
        .dbyt col_list_6816              ; 61A8
        .dbyt col_list_6816              ; 61AA
        .dbyt col_list_6816              ; 61AC
        .dbyt col_list_6816              ; 61AE
        .dbyt col_list_6816              ; 61B0
        .dbyt col_list_6816              ; 61B2

; X 1180-11FF, Y+height 0100-01FF
col_grid_61B4:
        .dbyt col_list_6834              ; 61B4
        .dbyt col_list_6834              ; 61B6
        .dbyt col_list_6834              ; 61B8
        .dbyt col_list_6834              ; 61BA
        .dbyt col_list_6834              ; 61BC
        .dbyt col_list_6834              ; 61BE
        .dbyt col_list_6834              ; 61C0
        .dbyt col_list_6834              ; 61C2
        .dbyt col_list_6834              ; 61C4
        .dbyt col_list_6834              ; 61C6
        .dbyt col_list_6834              ; 61C8
        .dbyt col_list_6834              ; 61CA
        .dbyt col_list_6834              ; 61CC
        .dbyt col_list_682E              ; 61CE
        .dbyt col_list_682E              ; 61D0
        .dbyt col_list_682A              ; 61D2
        .dbyt col_list_682A              ; 61D4
        .dbyt col_list_682A              ; 61D6
        .dbyt col_list_682A              ; 61D8
        .dbyt col_list_682A              ; 61DA
        .dbyt col_list_682A              ; 61DC
        .dbyt col_list_682A              ; 61DE
        .dbyt col_list_682A              ; 61E0
        .dbyt col_list_682A              ; 61E2
        .dbyt col_list_682A              ; 61E4
        .dbyt col_list_682A              ; 61E6
        .dbyt col_list_682A              ; 61E8
        .dbyt col_list_682A              ; 61EA
        .dbyt col_list_682A              ; 61EC
        .dbyt col_list_682A              ; 61EE
        .dbyt col_list_682A              ; 61F0
        .dbyt col_list_682A              ; 61F2

; X 1100-117F, Y+height 0200-02FF
col_grid_61F4:
        .dbyt col_list_6846              ; 61F4
        .dbyt col_list_683E              ; 61F6
        .dbyt col_list_683E              ; 61F8
        .dbyt col_list_6838              ; 61FA
        .dbyt col_list_6838              ; 61FC
        .dbyt col_list_6838              ; 61FE
        .dbyt col_list_6838              ; 6200
        .dbyt col_list_6838              ; 6202
        .dbyt col_list_6838              ; 6204
        .dbyt col_list_6838              ; 6206
        .dbyt col_list_6838              ; 6208
        .dbyt col_list_6838              ; 620A
        .dbyt col_list_6838              ; 620C
        .dbyt col_list_6838              ; 620E
        .dbyt col_list_6838              ; 6210
        .dbyt col_list_6838              ; 6212
        .dbyt col_list_6838              ; 6214
        .dbyt col_list_6838              ; 6216
        .dbyt col_list_6838              ; 6218
        .dbyt col_list_6838              ; 621A
        .dbyt col_list_6838              ; 621C
        .dbyt col_list_6838              ; 621E
        .dbyt col_list_6838              ; 6220
        .dbyt col_list_6838              ; 6222
        .dbyt col_list_6838              ; 6224
        .dbyt col_list_6838              ; 6226
        .dbyt col_list_6838              ; 6228
        .dbyt col_list_6838              ; 622A
        .dbyt col_list_6838              ; 622C
        .dbyt col_list_6838              ; 622E
        .dbyt col_list_6838              ; 6230
        .dbyt col_list_6838              ; 6232

; X 1180-11FF, Y+height 0200-02FF
col_grid_6234:
        .dbyt col_list_684C              ; 6234
        .dbyt col_list_684C              ; 6236
        .dbyt col_list_684C              ; 6238
        .dbyt col_list_684C              ; 623A
        .dbyt col_list_684C              ; 623C
        .dbyt col_list_684C              ; 623E
        .dbyt col_list_684C              ; 6240
        .dbyt col_list_684C              ; 6242
        .dbyt col_list_684C              ; 6244
        .dbyt col_list_684C              ; 6246
        .dbyt col_list_684C              ; 6248
        .dbyt col_list_684C              ; 624A
        .dbyt col_list_684C              ; 624C
        .dbyt col_list_684C              ; 624E
        .dbyt col_list_684C              ; 6250
        .dbyt col_list_684C              ; 6252
        .dbyt col_list_684C              ; 6254
        .dbyt col_list_684C              ; 6256
        .dbyt col_list_684C              ; 6258
        .dbyt col_list_684C              ; 625A
        .dbyt col_list_684C              ; 625C
        .dbyt col_list_684C              ; 625E
        .dbyt col_list_684C              ; 6260
        .dbyt col_list_684C              ; 6262
        .dbyt col_list_684C              ; 6264
        .dbyt col_list_684C              ; 6266
        .dbyt col_list_684C              ; 6268
        .dbyt col_list_684C              ; 626A
        .dbyt col_list_684C              ; 626C
        .dbyt col_list_684C              ; 626E
        .dbyt col_list_684C              ; 6270
        .dbyt col_list_684C              ; 6272

; X 1200-127F, Y+height 0100-01FF
col_grid_6274:
        .dbyt col_list_685A              ; 6274
        .dbyt col_list_685A              ; 6276
        .dbyt col_list_685A              ; 6278
        .dbyt col_list_685A              ; 627A
        .dbyt col_list_685A              ; 627C
        .dbyt col_list_685A              ; 627E
        .dbyt col_list_685A              ; 6280
        .dbyt col_list_685A              ; 6282
        .dbyt col_list_685A              ; 6284
        .dbyt col_list_685A              ; 6286
        .dbyt col_list_685A              ; 6288
        .dbyt col_list_685A              ; 628A
        .dbyt col_list_685A              ; 628C
        .dbyt col_list_6854              ; 628E
        .dbyt col_list_6854              ; 6290
        .dbyt col_list_6850              ; 6292
        .dbyt col_list_6850              ; 6294
        .dbyt col_list_6850              ; 6296
        .dbyt col_list_6850              ; 6298
        .dbyt col_list_6850              ; 629A
        .dbyt col_list_6850              ; 629C
        .dbyt col_list_6850              ; 629E
        .dbyt col_list_6850              ; 62A0
        .dbyt col_list_6850              ; 62A2
        .dbyt col_list_6850              ; 62A4
        .dbyt col_list_6850              ; 62A6
        .dbyt col_list_6850              ; 62A8
        .dbyt col_list_6850              ; 62AA
        .dbyt col_list_6850              ; 62AC
        .dbyt col_list_6850              ; 62AE
        .dbyt col_list_6850              ; 62B0
        .dbyt col_list_6850              ; 62B2

; X 1280-12FF, Y+height 0100-01FF
col_grid_62B4:
        .dbyt col_list_6886              ; 62B4
        .dbyt col_list_6886              ; 62B6
        .dbyt col_list_6886              ; 62B8
        .dbyt col_list_6886              ; 62BA
        .dbyt col_list_6886              ; 62BC
        .dbyt col_list_6886              ; 62BE
        .dbyt col_list_6886              ; 62C0
        .dbyt col_list_6886              ; 62C2
        .dbyt col_list_6886              ; 62C4
        .dbyt col_list_6886              ; 62C6
        .dbyt col_list_6886              ; 62C8
        .dbyt col_list_6886              ; 62CA
        .dbyt col_list_6886              ; 62CC
        .dbyt col_list_687A              ; 62CE
        .dbyt col_list_687A              ; 62D0
        .dbyt col_list_6870              ; 62D2
        .dbyt col_list_6870              ; 62D4
        .dbyt col_list_6870              ; 62D6
        .dbyt col_list_6870              ; 62D8
        .dbyt col_list_6870              ; 62DA
        .dbyt col_list_6870              ; 62DC
        .dbyt col_list_6868              ; 62DE
        .dbyt col_list_6868              ; 62E0
        .dbyt col_list_6868              ; 62E2
        .dbyt col_list_6868              ; 62E4
        .dbyt col_list_6868              ; 62E6
        .dbyt col_list_6868              ; 62E8
        .dbyt col_list_6868              ; 62EA
        .dbyt col_list_6868              ; 62EC
        .dbyt col_list_6868              ; 62EE
        .dbyt col_list_6868              ; 62F0
        .dbyt col_list_685E              ; 62F2

; X 1200-127F, Y+height 0200-02FF
col_grid_62F4:
        .dbyt col_list_688A              ; 62F4
        .dbyt col_list_688A              ; 62F6
        .dbyt col_list_688A              ; 62F8
        .dbyt col_list_688A              ; 62FA
        .dbyt col_list_688A              ; 62FC
        .dbyt col_list_688A              ; 62FE
        .dbyt col_list_688A              ; 6300
        .dbyt col_list_688A              ; 6302
        .dbyt col_list_688A              ; 6304
        .dbyt col_list_688A              ; 6306
        .dbyt col_list_688A              ; 6308
        .dbyt col_list_688A              ; 630A
        .dbyt col_list_688A              ; 630C
        .dbyt col_list_688A              ; 630E
        .dbyt col_list_688A              ; 6310
        .dbyt col_list_688A              ; 6312
        .dbyt col_list_688A              ; 6314
        .dbyt col_list_688A              ; 6316
        .dbyt col_list_688A              ; 6318
        .dbyt col_list_688A              ; 631A
        .dbyt col_list_688A              ; 631C
        .dbyt col_list_688A              ; 631E
        .dbyt col_list_688A              ; 6320
        .dbyt col_list_688A              ; 6322
        .dbyt col_list_688A              ; 6324
        .dbyt col_list_688A              ; 6326
        .dbyt col_list_688A              ; 6328
        .dbyt col_list_688A              ; 632A
        .dbyt col_list_688A              ; 632C
        .dbyt col_list_688A              ; 632E
        .dbyt col_list_688A              ; 6330
        .dbyt col_list_688A              ; 6332

; X 1280-12FF, Y+height 0200-02FF
col_grid_6334:
        .dbyt col_list_68A4              ; 6334
        .dbyt col_list_68A4              ; 6336
        .dbyt col_list_68A4              ; 6338
        .dbyt col_list_689C              ; 633A
        .dbyt col_list_689C              ; 633C
        .dbyt col_list_6892              ; 633E
        .dbyt col_list_6892              ; 6340
        .dbyt col_list_688E              ; 6342
        .dbyt col_list_688E              ; 6344
        .dbyt col_list_688E              ; 6346
        .dbyt col_list_688E              ; 6348
        .dbyt col_list_688E              ; 634A
        .dbyt col_list_688E              ; 634C
        .dbyt col_list_688E              ; 634E
        .dbyt col_list_688E              ; 6350
        .dbyt col_list_688E              ; 6352
        .dbyt col_list_688E              ; 6354
        .dbyt col_list_688E              ; 6356
        .dbyt col_list_688E              ; 6358
        .dbyt col_list_688E              ; 635A
        .dbyt col_list_688E              ; 635C
        .dbyt col_list_688E              ; 635E
        .dbyt col_list_688E              ; 6360
        .dbyt col_list_688E              ; 6362
        .dbyt col_list_688E              ; 6364
        .dbyt col_list_688E              ; 6366
        .dbyt col_list_688E              ; 6368
        .dbyt col_list_688E              ; 636A
        .dbyt col_list_688E              ; 636C
        .dbyt col_list_688E              ; 636E
        .dbyt col_list_688E              ; 6370
        .dbyt col_list_688E              ; 6372

; X 1300-137F, Y+height 0100-01FF
col_grid_6374:
        .dbyt col_list_68AE              ; 6374
        .dbyt col_list_68AE              ; 6376
        .dbyt col_list_68AE              ; 6378
        .dbyt col_list_68AE              ; 637A
        .dbyt col_list_68AE              ; 637C
        .dbyt col_list_68AE              ; 637E
        .dbyt col_list_68AE              ; 6380
        .dbyt col_list_68AE              ; 6382
        .dbyt col_list_68AE              ; 6384
        .dbyt col_list_68AE              ; 6386
        .dbyt col_list_68AE              ; 6388
        .dbyt col_list_68AE              ; 638A
        .dbyt col_list_68AE              ; 638C
        .dbyt col_list_68AE              ; 638E
        .dbyt col_list_68AE              ; 6390
        .dbyt col_list_68AE              ; 6392
        .dbyt col_list_68AE              ; 6394
        .dbyt col_list_68AE              ; 6396
        .dbyt col_list_68AE              ; 6398
        .dbyt col_list_68AE              ; 639A
        .dbyt col_list_68AE              ; 639C
        .dbyt col_list_68AE              ; 639E
        .dbyt col_list_68AE              ; 63A0
        .dbyt col_list_68AE              ; 63A2
        .dbyt col_list_68AE              ; 63A4
        .dbyt col_list_68AE              ; 63A6
        .dbyt col_list_68AE              ; 63A8
        .dbyt col_list_68AE              ; 63AA
        .dbyt col_list_68AE              ; 63AC
        .dbyt col_list_68AE              ; 63AE
        .dbyt col_list_68AE              ; 63B0
        .dbyt col_list_68AE              ; 63B2

; X 1380-13FF, Y+height 0100-01FF
col_grid_63B4:
        .dbyt col_list_68AE              ; 63B4
        .dbyt col_list_68AE              ; 63B6
        .dbyt col_list_68AE              ; 63B8
        .dbyt col_list_68AE              ; 63BA
        .dbyt col_list_68AE              ; 63BC
        .dbyt col_list_68AE              ; 63BE
        .dbyt col_list_68AE              ; 63C0
        .dbyt col_list_68AE              ; 63C2
        .dbyt col_list_68AE              ; 63C4
        .dbyt col_list_68AE              ; 63C6
        .dbyt col_list_68AE              ; 63C8
        .dbyt col_list_68AE              ; 63CA
        .dbyt col_list_68AE              ; 63CC
        .dbyt col_list_68AE              ; 63CE
        .dbyt col_list_68AE              ; 63D0
        .dbyt col_list_68AE              ; 63D2
        .dbyt col_list_68AE              ; 63D4
        .dbyt col_list_68AE              ; 63D6
        .dbyt col_list_68AE              ; 63D8
        .dbyt col_list_68AE              ; 63DA
        .dbyt col_list_68AE              ; 63DC
        .dbyt col_list_68AE              ; 63DE
        .dbyt col_list_68AE              ; 63E0
        .dbyt col_list_68AE              ; 63E2
        .dbyt col_list_68AE              ; 63E4
        .dbyt col_list_68AE              ; 63E6
        .dbyt col_list_68AE              ; 63E8
        .dbyt col_list_68AE              ; 63EA
        .dbyt col_list_68AE              ; 63EC
        .dbyt col_list_68AE              ; 63EE
        .dbyt col_list_68AE              ; 63F0
        .dbyt col_list_68AE              ; 63F2

; X 1300-137F, Y+height 0200-02FF
col_grid_63F4:
        .dbyt col_list_68D4              ; 63F4
        .dbyt col_list_68D4              ; 63F6
        .dbyt col_list_68D4              ; 63F8
        .dbyt col_list_68D4              ; 63FA
        .dbyt col_list_68D4              ; 63FC
        .dbyt col_list_68CE              ; 63FE
        .dbyt col_list_68CE              ; 6400
        .dbyt col_list_68C6              ; 6402
        .dbyt col_list_68C6              ; 6404
        .dbyt col_list_68C0              ; 6406
        .dbyt col_list_68C0              ; 6408
        .dbyt col_list_68C0              ; 640A
        .dbyt col_list_68C0              ; 640C
        .dbyt col_list_68C0              ; 640E
        .dbyt col_list_68B8              ; 6410
        .dbyt col_list_68B8              ; 6412
        .dbyt col_list_68B2              ; 6414
        .dbyt col_list_68B2              ; 6416
        .dbyt col_list_68B2              ; 6418
        .dbyt col_list_68B2              ; 641A
        .dbyt col_list_68B2              ; 641C
        .dbyt col_list_68B2              ; 641E
        .dbyt col_list_68B2              ; 6420
        .dbyt col_list_68B2              ; 6422
        .dbyt col_list_68B2              ; 6424
        .dbyt col_list_68B2              ; 6426
        .dbyt col_list_68B2              ; 6428
        .dbyt col_list_68B2              ; 642A
        .dbyt col_list_68B2              ; 642C
        .dbyt col_list_68B2              ; 642E
        .dbyt col_list_68B2              ; 6430
        .dbyt col_list_68B2              ; 6432

; X 1380-13FF, Y+height 0200-02FF
col_grid_6434:
        .dbyt col_list_68FE              ; 6434
        .dbyt col_list_68FE              ; 6436
        .dbyt col_list_68FE              ; 6438
        .dbyt col_list_68FE              ; 643A
        .dbyt col_list_68FE              ; 643C
        .dbyt col_list_68FE              ; 643E
        .dbyt col_list_68FE              ; 6440
        .dbyt col_list_68F8              ; 6442
        .dbyt col_list_68F8              ; 6444
        .dbyt col_list_68F8              ; 6446
        .dbyt col_list_68F0              ; 6448
        .dbyt col_list_68E6              ; 644A
        .dbyt col_list_68E6              ; 644C
        .dbyt col_list_68DE              ; 644E
        .dbyt col_list_68DE              ; 6450
        .dbyt col_list_68DE              ; 6452
        .dbyt col_list_68D8              ; 6454
        .dbyt col_list_68D8              ; 6456
        .dbyt col_list_68D8              ; 6458
        .dbyt col_list_68D8              ; 645A
        .dbyt col_list_68D8              ; 645C
        .dbyt col_list_68D8              ; 645E
        .dbyt col_list_68D8              ; 6460
        .dbyt col_list_68D8              ; 6462
        .dbyt col_list_68D8              ; 6464
        .dbyt col_list_68D8              ; 6466
        .dbyt col_list_68D8              ; 6468
        .dbyt col_list_68D8              ; 646A
        .dbyt col_list_68D8              ; 646C
        .dbyt col_list_68D8              ; 646E
        .dbyt col_list_68D8              ; 6470
        .dbyt col_list_68D8              ; 6472

; X 1400-147F, Y+height 0100-01FF
col_grid_6474:
        .dbyt col_list_6902              ; 6474
        .dbyt col_list_6902              ; 6476
        .dbyt col_list_6902              ; 6478
        .dbyt col_list_6902              ; 647A
        .dbyt col_list_6902              ; 647C
        .dbyt col_list_6902              ; 647E
        .dbyt col_list_6902              ; 6480
        .dbyt col_list_6902              ; 6482
        .dbyt col_list_6902              ; 6484
        .dbyt col_list_6902              ; 6486
        .dbyt col_list_6902              ; 6488
        .dbyt col_list_6902              ; 648A
        .dbyt col_list_6902              ; 648C
        .dbyt col_list_6902              ; 648E
        .dbyt col_list_6902              ; 6490
        .dbyt col_list_6902              ; 6492
        .dbyt col_list_6902              ; 6494
        .dbyt col_list_6902              ; 6496
        .dbyt col_list_6902              ; 6498
        .dbyt col_list_6902              ; 649A
        .dbyt col_list_6902              ; 649C
        .dbyt col_list_6902              ; 649E
        .dbyt col_list_6902              ; 64A0
        .dbyt col_list_6902              ; 64A2
        .dbyt col_list_6902              ; 64A4
        .dbyt col_list_6902              ; 64A6
        .dbyt col_list_6902              ; 64A8
        .dbyt col_list_6902              ; 64AA
        .dbyt col_list_6902              ; 64AC
        .dbyt col_list_6902              ; 64AE
        .dbyt col_list_6902              ; 64B0
        .dbyt col_list_6902              ; 64B2

; X 1480-14FF, Y+height 0100-01FF
col_grid_64B4:
        .dbyt col_list_6902              ; 64B4
        .dbyt col_list_6902              ; 64B6
        .dbyt col_list_6902              ; 64B8
        .dbyt col_list_6902              ; 64BA
        .dbyt col_list_6902              ; 64BC
        .dbyt col_list_6902              ; 64BE
        .dbyt col_list_6902              ; 64C0
        .dbyt col_list_6902              ; 64C2
        .dbyt col_list_6902              ; 64C4
        .dbyt col_list_6902              ; 64C6
        .dbyt col_list_6902              ; 64C8
        .dbyt col_list_6902              ; 64CA
        .dbyt col_list_6902              ; 64CC
        .dbyt col_list_6902              ; 64CE
        .dbyt col_list_6902              ; 64D0
        .dbyt col_list_6902              ; 64D2
        .dbyt col_list_6902              ; 64D4
        .dbyt col_list_6902              ; 64D6
        .dbyt col_list_6902              ; 64D8
        .dbyt col_list_6902              ; 64DA
        .dbyt col_list_6902              ; 64DC
        .dbyt col_list_6902              ; 64DE
        .dbyt col_list_6902              ; 64E0
        .dbyt col_list_6902              ; 64E2
        .dbyt col_list_6902              ; 64E4
        .dbyt col_list_6902              ; 64E6
        .dbyt col_list_6902              ; 64E8
        .dbyt col_list_6902              ; 64EA
        .dbyt col_list_6902              ; 64EC
        .dbyt col_list_6902              ; 64EE
        .dbyt col_list_6902              ; 64F0
        .dbyt col_list_6902              ; 64F2

; X 1400-147F, Y+height 0200-02FF
col_grid_64F4:
        .dbyt col_list_6912              ; 64F4
        .dbyt col_list_6912              ; 64F6
        .dbyt col_list_6912              ; 64F8
        .dbyt col_list_6912              ; 64FA
        .dbyt col_list_6912              ; 64FC
        .dbyt col_list_6912              ; 64FE
        .dbyt col_list_6912              ; 6500
        .dbyt col_list_6912              ; 6502
        .dbyt col_list_6912              ; 6504
        .dbyt col_list_6912              ; 6506
        .dbyt col_list_6912              ; 6508
        .dbyt col_list_690C              ; 650A
        .dbyt col_list_690C              ; 650C
        .dbyt col_list_6908              ; 650E
        .dbyt col_list_6908              ; 6510
        .dbyt col_list_6908              ; 6512
        .dbyt col_list_6908              ; 6514
        .dbyt col_list_6908              ; 6516
        .dbyt col_list_6908              ; 6518
        .dbyt col_list_6908              ; 651A
        .dbyt col_list_6908              ; 651C
        .dbyt col_list_6908              ; 651E
        .dbyt col_list_6908              ; 6520
        .dbyt col_list_6908              ; 6522
        .dbyt col_list_6908              ; 6524
        .dbyt col_list_6908              ; 6526
        .dbyt col_list_6908              ; 6528
        .dbyt col_list_6908              ; 652A
        .dbyt col_list_6908              ; 652C
        .dbyt col_list_6908              ; 652E
        .dbyt col_list_6908              ; 6530
        .dbyt col_list_6908              ; 6532

; X 1480-14FF, Y+height 0200-02FF
col_grid_6534:
        .dbyt col_list_6916              ; 6534
        .dbyt col_list_6916              ; 6536
        .dbyt col_list_6916              ; 6538
        .dbyt col_list_6916              ; 653A
        .dbyt col_list_6916              ; 653C
        .dbyt col_list_6916              ; 653E
        .dbyt col_list_6916              ; 6540
        .dbyt col_list_6916              ; 6542
        .dbyt col_list_6916              ; 6544
        .dbyt col_list_6916              ; 6546
        .dbyt col_list_6916              ; 6548
        .dbyt col_list_6916              ; 654A
        .dbyt col_list_6916              ; 654C
        .dbyt col_list_6916              ; 654E
        .dbyt col_list_6916              ; 6550
        .dbyt col_list_6916              ; 6552
        .dbyt col_list_6916              ; 6554
        .dbyt col_list_6916              ; 6556
        .dbyt col_list_6916              ; 6558
        .dbyt col_list_6916              ; 655A
        .dbyt col_list_6916              ; 655C
        .dbyt col_list_6916              ; 655E
        .dbyt col_list_6916              ; 6560
        .dbyt col_list_6916              ; 6562
        .dbyt col_list_6916              ; 6564
        .dbyt col_list_6916              ; 6566
        .dbyt col_list_6916              ; 6568
        .dbyt col_list_6916              ; 656A
        .dbyt col_list_6916              ; 656C
        .dbyt col_list_6916              ; 656E
        .dbyt col_list_6916              ; 6570
        .dbyt col_list_6916              ; 6572
col_list_6574:
        .dbyt col_box_693B               ; 6574
        .dbyt col_box_6925               ; 6576
        .dbyt $FFFF                      ; 6578
col_list_657A:
        .dbyt col_box_6925               ; 657A
        .dbyt $FFFF                      ; 657C
col_list_657E:
        .dbyt col_box_6925               ; 657E
        .dbyt col_box_691A               ; 6580
        .dbyt $FFFF                      ; 6582
col_list_6584:
        .dbyt col_box_693B               ; 6584
        .dbyt col_box_6930               ; 6586
        .dbyt col_box_6925               ; 6588
        .dbyt $FFFF                      ; 658A
col_list_658C:
        .dbyt col_box_6930               ; 658C
        .dbyt col_box_6925               ; 658E
        .dbyt $FFFF                      ; 6590
col_list_6592:
        .dbyt col_box_6925               ; 6592
        .dbyt $FFFF                      ; 6594
col_list_6596:
        .dbyt col_box_6925               ; 6596
        .dbyt col_box_691A               ; 6598
        .dbyt $FFFF                      ; 659A
col_list_659C:
        .dbyt col_box_695C               ; 659C
        .dbyt $FFFF                      ; 659E
col_list_65A0:
        .dbyt col_box_695C               ; 65A0
        .dbyt col_box_6951               ; 65A2
        .dbyt $FFFF                      ; 65A4
col_list_65A6:
        .dbyt col_box_6951               ; 65A6
        .dbyt $FFFF                      ; 65A8
col_list_65AA:
        .dbyt col_box_6951               ; 65AA
        .dbyt col_box_6946               ; 65AC
        .dbyt $FFFF                      ; 65AE
col_list_65B0:
        .dbyt col_box_695C               ; 65B0
        .dbyt $FFFF                      ; 65B2
col_list_65B4:
        .dbyt col_box_695C               ; 65B4
        .dbyt col_box_6951               ; 65B6
        .dbyt $FFFF                      ; 65B8
col_list_65BA:
        .dbyt col_box_6951               ; 65BA
        .dbyt $FFFF                      ; 65BC
col_list_65BE:
        .dbyt col_box_6951               ; 65BE
        .dbyt col_box_6946               ; 65C0
        .dbyt $FFFF                      ; 65C2
col_list_65C4:
        .dbyt col_box_695C               ; 65C4
        .dbyt $FFFF                      ; 65C6
col_list_65C8:
        .dbyt col_box_697D               ; 65C8
        .dbyt $FFFF                      ; 65CA
col_list_65CC:
        .dbyt col_box_697D               ; 65CC
        .dbyt col_box_6972               ; 65CE
        .dbyt $FFFF                      ; 65D0
col_list_65D2:
        .dbyt col_box_6972               ; 65D2
        .dbyt $FFFF                      ; 65D4
col_list_65D6:
        .dbyt col_box_6972               ; 65D6
        .dbyt col_box_6967               ; 65D8
        .dbyt $FFFF                      ; 65DA
col_list_65DC:
        .dbyt col_box_697D               ; 65DC
        .dbyt $FFFF                      ; 65DE
col_list_65E0:
        .dbyt col_box_697D               ; 65E0
        .dbyt col_box_6972               ; 65E2
        .dbyt $FFFF                      ; 65E4
col_list_65E6:
        .dbyt col_box_6972               ; 65E6
        .dbyt $FFFF                      ; 65E8
col_list_65EA:
        .dbyt col_box_6972               ; 65EA
        .dbyt col_box_6967               ; 65EC
        .dbyt $FFFF                      ; 65EE
col_list_65F0:
        .dbyt col_box_697D               ; 65F0
        .dbyt $FFFF                      ; 65F2
col_list_65F4:
        .dbyt col_box_697D               ; 65F4
        .dbyt $FFFF                      ; 65F6
col_list_65F8:
        .dbyt col_box_69A9               ; 65F8
        .dbyt col_box_69BF               ; 65FA
        .dbyt col_box_69D5               ; 65FC
        .dbyt $FFFF                      ; 65FE
col_list_6600:
        .dbyt col_box_69A9               ; 6600
        .dbyt col_box_69BF               ; 6602
        .dbyt col_box_69D5               ; 6604
        .dbyt col_box_69B4               ; 6606
        .dbyt col_box_69CA               ; 6608
        .dbyt $FFFF                      ; 660A
col_list_660C:
        .dbyt col_box_69A9               ; 660C
        .dbyt col_box_69BF               ; 660E
        .dbyt col_box_69D5               ; 6610
        .dbyt col_box_69B4               ; 6612
        .dbyt col_box_69CA               ; 6614
        .dbyt col_box_6993               ; 6616
        .dbyt $FFFF                      ; 6618
col_list_661A:
        .dbyt col_box_69B4               ; 661A
        .dbyt col_box_69CA               ; 661C
        .dbyt col_box_6993               ; 661E
        .dbyt $FFFF                      ; 6620
col_list_6622:
        .dbyt col_box_6993               ; 6622
        .dbyt $FFFF                      ; 6624
col_list_6626:
        .dbyt col_box_6993               ; 6626
        .dbyt col_box_6988               ; 6628
        .dbyt $FFFF                      ; 662A
col_list_662C:
        .dbyt col_box_69A9               ; 662C
        .dbyt col_box_69D5               ; 662E
        .dbyt $FFFF                      ; 6630
col_list_6632:
        .dbyt col_box_69A9               ; 6632
        .dbyt col_box_69D5               ; 6634
        .dbyt col_box_69CA               ; 6636
        .dbyt $FFFF                      ; 6638
col_list_663A:
        .dbyt col_box_69A9               ; 663A
        .dbyt col_box_69D5               ; 663C
        .dbyt col_box_69CA               ; 663E
        .dbyt col_box_6993               ; 6640
        .dbyt $FFFF                      ; 6642
col_list_6644:
        .dbyt col_box_69CA               ; 6644
        .dbyt col_box_6993               ; 6646
        .dbyt $FFFF                      ; 6648
col_list_664A:
        .dbyt col_box_6993               ; 664A
        .dbyt col_box_699E               ; 664C
        .dbyt $FFFF                      ; 664E
col_list_6650:
        .dbyt col_box_6993               ; 6650
        .dbyt col_box_699E               ; 6652
        .dbyt $FFFF                      ; 6654
col_list_6656:
        .dbyt col_box_6993               ; 6656
        .dbyt col_box_699E               ; 6658
        .dbyt col_box_6988               ; 665A
        .dbyt $FFFF                      ; 665C
col_list_665E:
        .dbyt col_box_69A9               ; 665E
        .dbyt $FFFF                      ; 6660
col_list_6662:
        .dbyt col_box_69A9               ; 6662
        .dbyt col_box_69BF               ; 6664
        .dbyt col_box_69D5               ; 6666
        .dbyt $FFFF                      ; 6668
col_list_666A:
        .dbyt col_box_69A9               ; 666A
col_list_666C:
        .dbyt col_box_69A9               ; 666C
        .dbyt col_box_69D5               ; 666E
        .dbyt $FFFF                      ; 6670
col_list_6672:
        .dbyt col_box_6A22               ; 6672
        .dbyt col_box_6A01               ; 6674
        .dbyt $FFFF                      ; 6676
col_list_6678:
        .dbyt col_box_6A01               ; 6678
        .dbyt col_box_6A22               ; 667A
        .dbyt col_box_6A2D               ; 667C
        .dbyt $FFFF                      ; 667E
col_list_6680:
        .dbyt col_box_6A01               ; 6680
        .dbyt col_box_69F6               ; 6682
        .dbyt col_box_6A2D               ; 6684
        .dbyt $FFFF                      ; 6686
col_list_6688:
        .dbyt col_box_6A0C               ; 6688
        .dbyt col_box_6A01               ; 668A
        .dbyt col_box_69F6               ; 668C
        .dbyt col_box_6A2D               ; 668E
        .dbyt $FFFF                      ; 6690
col_list_6692:
        .dbyt col_box_6A0C               ; 6692
        .dbyt col_box_69F6               ; 6694
        .dbyt col_box_6A2D               ; 6696
        .dbyt $FFFF                      ; 6698
col_list_669A:
        .dbyt col_box_6A0C               ; 669A
        .dbyt col_box_69F6               ; 669C
        .dbyt col_box_6A2D               ; 669E
        .dbyt col_box_69EB               ; 66A0
        .dbyt $FFFF                      ; 66A2
col_list_66A4:
        .dbyt col_box_6A0C               ; 66A4
        .dbyt col_box_69EB               ; 66A6
        .dbyt $FFFF                      ; 66A8
col_list_66AA:
        .dbyt col_box_69EB               ; 66AA
        .dbyt col_box_6A17               ; 66AC
        .dbyt $FFFF                      ; 66AE
col_list_66B0:
        .dbyt col_box_69EB               ; 66B0
        .dbyt col_box_69E0               ; 66B2
        .dbyt col_box_6A17               ; 66B4
        .dbyt $FFFF                      ; 66B6
col_list_66B8:
        .dbyt col_box_6A01               ; 66B8
        .dbyt $FFFF                      ; 66BA
col_list_66BC:
        .dbyt col_box_6A01               ; 66BC
        .dbyt col_box_69F6               ; 66BE
        .dbyt $FFFF                      ; 66C0
col_list_66C2:
        .dbyt col_box_69F6               ; 66C2
        .dbyt col_box_6A17               ; 66C4
        .dbyt $FFFF                      ; 66C6
col_list_66C8:
        .dbyt col_box_6A17               ; 66C8
        .dbyt $FFFF                      ; 66CA
col_list_66CC:
        .dbyt col_box_6A22               ; 66CC
        .dbyt col_box_6A01               ; 66CE
        .dbyt $FFFF                      ; 66D0
col_list_66D2:
        .dbyt col_box_6A01               ; 66D2
        .dbyt $FFFF                      ; 66D4
col_list_66D6:
        .dbyt col_box_6A59               ; 66D6
        .dbyt $FFFF                      ; 66D8
col_list_66DA:
        .dbyt col_box_6A59               ; 66DA
        .dbyt $FFFF                      ; 66DC
col_list_66DE:
        .dbyt col_box_6A59               ; 66DE
        .dbyt col_box_6A43               ; 66E0
        .dbyt $FFFF                      ; 66E2
col_list_66E4:
        .dbyt col_box_6A64               ; 66E4
        .dbyt col_box_6A59               ; 66E6
        .dbyt col_box_6A43               ; 66E8
        .dbyt $FFFF                      ; 66EA
col_list_66EC:
        .dbyt col_box_6A64               ; 66EC
        .dbyt col_box_6A59               ; 66EE
        .dbyt col_box_6A6F               ; 66F0
        .dbyt col_box_6A43               ; 66F2
        .dbyt col_box_6A4E               ; 66F4
        .dbyt $FFFF                      ; 66F6
col_list_66F8:
        .dbyt col_box_6A64               ; 66F8
        .dbyt col_box_6A6F               ; 66FA
        .dbyt col_box_6A4E               ; 66FC
        .dbyt $FFFF                      ; 66FE
col_list_6700:
        .dbyt col_box_6A6F               ; 6700
        .dbyt col_box_6A4E               ; 6702
        .dbyt $FFFF                      ; 6704
col_list_6706:
        .dbyt col_box_6A6F               ; 6706
        .dbyt col_box_6A4E               ; 6708
        .dbyt col_box_6A38               ; 670A
        .dbyt $FFFF                      ; 670C
col_list_670E:
        .dbyt col_box_6A59               ; 670E
        .dbyt $FFFF                      ; 6710
col_list_6712:
        .dbyt col_box_6A59               ; 6712
        .dbyt col_box_6A43               ; 6714
        .dbyt $FFFF                      ; 6716
col_list_6718:
        .dbyt col_box_6A43               ; 6718
        .dbyt $FFFF                      ; 671A
col_list_671C:
        .dbyt col_box_6A43               ; 671C
        .dbyt col_box_6A4E               ; 671E
        .dbyt $FFFF                      ; 6720
col_list_6722:
        .dbyt col_box_6A4E               ; 6722
        .dbyt $FFFF                      ; 6724
col_list_6726:
        .dbyt col_box_6A4E               ; 6726
        .dbyt col_box_6A38               ; 6728
        .dbyt $FFFF                      ; 672A
col_list_672C:
        .dbyt col_box_6A9B               ; 672C
        .dbyt col_box_6AA6               ; 672E
        .dbyt $FFFF                      ; 6730
col_list_6732:
        .dbyt col_box_6A9B               ; 6732
        .dbyt col_box_6AA6               ; 6734
        .dbyt col_box_6A85               ; 6736
        .dbyt $FFFF                      ; 6738
col_list_673A:
        .dbyt col_box_6A9B               ; 673A
        .dbyt col_box_6AA6               ; 673C
        .dbyt col_box_6A85               ; 673E
        .dbyt $FFFF                      ; 6740
col_list_6742:
        .dbyt col_box_6A85               ; 6742
        .dbyt $FFFF                      ; 6744
col_list_6746:
        .dbyt col_box_6A85               ; 6746
        .dbyt col_box_6A90               ; 6748
        .dbyt $FFFF                      ; 674A
col_list_674C:
        .dbyt col_box_6A85               ; 674C
        .dbyt col_box_6A90               ; 674E
        .dbyt col_box_6A7A               ; 6750
        .dbyt $FFFF                      ; 6752
col_list_6754:
        .dbyt col_box_6AA6               ; 6754
        .dbyt $FFFF                      ; 6756
col_list_6758:
        .dbyt col_box_6AA6               ; 6758
        .dbyt col_box_6ABC               ; 675A
        .dbyt $FFFF                      ; 675C
col_list_675E:
        .dbyt col_box_6AA6               ; 675E
        .dbyt col_box_6ABC               ; 6760
        .dbyt col_box_6AB1               ; 6762
        .dbyt $FFFF                      ; 6764
col_list_6766:
        .dbyt col_box_6AA6               ; 6766
        .dbyt col_box_6ABC               ; 6768
        .dbyt col_box_6AB1               ; 676A
        .dbyt col_box_6A85               ; 676C
        .dbyt $FFFF                      ; 676E
col_list_6770:
        .dbyt col_box_6AB1               ; 6770
        .dbyt col_box_6A85               ; 6772
        .dbyt $FFFF                      ; 6774
col_list_6776:
        .dbyt col_box_6A85               ; 6776
        .dbyt $FFFF                      ; 6778
col_list_677A:
        .dbyt col_box_6A85               ; 677A
        .dbyt col_box_6A7A               ; 677C
        .dbyt $FFFF                      ; 677E
col_list_6780:
        .dbyt col_box_6A9B               ; 6780
        .dbyt col_box_6AA6               ; 6782
        .dbyt $FFFF                      ; 6784
col_list_6786:
        .dbyt col_box_6AA6               ; 6786
        .dbyt $FFFF                      ; 6788
col_list_678A:
        .dbyt col_box_6ADD               ; 678A
        .dbyt col_box_6AE8               ; 678C
        .dbyt $FFFF                      ; 678E
col_list_6790:
        .dbyt col_box_6ADD               ; 6790
        .dbyt col_box_6AE8               ; 6792
        .dbyt col_box_6AD2               ; 6794
        .dbyt $FFFF                      ; 6796
col_list_6798:
        .dbyt col_box_6ADD               ; 6798
        .dbyt col_box_6AD2               ; 679A
        .dbyt $FFFF                      ; 679C
col_list_679E:
        .dbyt col_box_6AD2               ; 679E
        .dbyt $FFFF                      ; 67A0
col_list_67A2:
        .dbyt col_box_6AD2               ; 67A2
        .dbyt col_box_6AC7               ; 67A4
        .dbyt $FFFF                      ; 67A6
col_list_67A8:
        .dbyt col_box_6AE8               ; 67A8
        .dbyt $FFFF                      ; 67AA
col_list_67AC:
        .dbyt col_box_6AE8               ; 67AC
        .dbyt col_box_6AD2               ; 67AE
        .dbyt $FFFF                      ; 67B0
col_list_67B2:
        .dbyt col_box_6AD2               ; 67B2
        .dbyt $FFFF                      ; 67B4
col_list_67B6:
        .dbyt col_box_6AD2               ; 67B6
        .dbyt col_box_6AC7               ; 67B8
        .dbyt $FFFF                      ; 67BA
col_list_67BC:
        .dbyt col_box_6ADD               ; 67BC
        .dbyt col_box_6AE8               ; 67BE
        .dbyt $FFFF                      ; 67C0
col_list_67C2:
        .dbyt col_box_6AE8               ; 67C2
        .dbyt $FFFF                      ; 67C4
col_list_67C6:
        .dbyt col_box_6AFE               ; 67C6
        .dbyt $FFFF                      ; 67C8
col_list_67CA:
        .dbyt col_box_6AFE               ; 67CA
        .dbyt col_box_6AF3               ; 67CC
        .dbyt $FFFF                      ; 67CE
col_list_67D0:
        .dbyt col_box_6AF3               ; 67D0
        .dbyt $FFFF                      ; 67D2
col_list_67D4:
        .dbyt col_box_6AF3               ; 67D4
        .dbyt col_box_6AFE               ; 67D6
        .dbyt col_box_6B09               ; 67D8
        .dbyt col_box_6B14               ; 67DA
        .dbyt col_box_6B1F               ; 67DC
        .dbyt $FFFF                      ; 67DE
col_list_67E0:
        .dbyt col_box_6AF3               ; 67E0
        .dbyt col_box_6AFE               ; 67E2
        .dbyt col_box_6B09               ; 67E4
        .dbyt col_box_6B14               ; 67E6
        .dbyt $FFFF                      ; 67E8
col_list_67EA:
        .dbyt col_box_6AF3               ; 67EA
        .dbyt col_box_6AFE               ; 67EC
        .dbyt col_box_6B09               ; 67EE
        .dbyt $FFFF                      ; 67F0
col_list_67F2:
        .dbyt col_box_6AF3               ; 67F2
        .dbyt col_box_6AFE               ; 67F4
        .dbyt $FFFF                      ; 67F6
col_list_67F8:
        .dbyt col_box_6AF3               ; 67F8
        .dbyt $FFFF                      ; 67FA
col_list_67FC:
        .dbyt col_box_6AFE               ; 67FC
        .dbyt $FFFF                      ; 67FE
col_list_6800:
        .dbyt col_box_6AFE               ; 6800
        .dbyt col_box_6B09               ; 6802
        .dbyt col_box_6B14               ; 6804
        .dbyt col_box_6B1F               ; 6806
        .dbyt $FFFF                      ; 6808
col_list_680A:
        .dbyt col_box_6AF3               ; 680A
        .dbyt col_box_6AFE               ; 680C
        .dbyt col_box_6B09               ; 680E
        .dbyt col_box_6B14               ; 6810
        .dbyt col_box_6B1F               ; 6812
        .dbyt $FFFF                      ; 6814
col_list_6816:
        .dbyt col_box_6B2A               ; 6816
        .dbyt col_box_6B40               ; 6818
        .dbyt $FFFF                      ; 681A
col_list_681C:
        .dbyt col_box_6B2A               ; 681C
        .dbyt col_box_6B40               ; 681E
        .dbyt col_box_6B35               ; 6820
        .dbyt $FFFF                      ; 6822
col_list_6824:
        .dbyt col_box_6B2A               ; 6824
        .dbyt col_box_6B35               ; 6826
        .dbyt $FFFF                      ; 6828
col_list_682A:
        .dbyt col_box_6B40               ; 682A
        .dbyt $FFFF                      ; 682C
col_list_682E:
        .dbyt col_box_6B40               ; 682E
        .dbyt col_box_6B35               ; 6830
        .dbyt $FFFF                      ; 6832
col_list_6834:
        .dbyt col_box_6B35               ; 6834
        .dbyt $FFFF                      ; 6836
col_list_6838:
        .dbyt col_box_6B4B               ; 6838
        .dbyt col_box_6B40               ; 683A
        .dbyt $FFFF                      ; 683C
col_list_683E:
        .dbyt col_box_6B4B               ; 683E
        .dbyt col_box_6B2A               ; 6840
        .dbyt col_box_6B40               ; 6842
        .dbyt $FFFF                      ; 6844
col_list_6846:
        .dbyt col_box_6B2A               ; 6846
        .dbyt col_box_6B40               ; 6848
        .dbyt $FFFF                      ; 684A
col_list_684C:
        .dbyt col_box_6B40               ; 684C
        .dbyt $FFFF                      ; 684E
col_list_6850:
        .dbyt col_box_6B61               ; 6850
        .dbyt $FFFF                      ; 6852
col_list_6854:
        .dbyt col_box_6B61               ; 6854
        .dbyt col_box_6B8D               ; 6856
        .dbyt $FFFF                      ; 6858
col_list_685A:
        .dbyt col_box_6B8D               ; 685A
        .dbyt $FFFF                      ; 685C
col_list_685E:
        .dbyt col_box_6B6C               ; 685E
        .dbyt col_box_6B77               ; 6860
        .dbyt col_box_6B82               ; 6862
        .dbyt col_box_6B98               ; 6864
        .dbyt $FFFF                      ; 6866
col_list_6868:
        .dbyt col_box_6B6C               ; 6868
        .dbyt col_box_6B77               ; 686A
        .dbyt col_box_6B82               ; 686C
        .dbyt $FFFF                      ; 686E
col_list_6870:
        .dbyt col_box_6B61               ; 6870
        .dbyt col_box_6B6C               ; 6872
        .dbyt col_box_6B77               ; 6874
        .dbyt col_box_6B82               ; 6876
        .dbyt $FFFF                      ; 6878
col_list_687A:
        .dbyt col_box_6B56               ; 687A
        .dbyt col_box_6B61               ; 687C
        .dbyt col_box_6B6C               ; 687E
        .dbyt col_box_6B77               ; 6880
        .dbyt col_box_6B82               ; 6882
        .dbyt $FFFF                      ; 6884
col_list_6886:
        .dbyt col_box_6B56               ; 6886
        .dbyt $FFFF                      ; 6888
col_list_688A:
        .dbyt col_box_6BA3               ; 688A
        .dbyt $FFFF                      ; 688C
col_list_688E:
        .dbyt col_box_6BA3               ; 688E
        .dbyt $FFFF                      ; 6890
col_list_6892:
        .dbyt col_box_6BA3               ; 6892
        .dbyt col_box_6B6C               ; 6894
        .dbyt col_box_6B82               ; 6896
        .dbyt col_box_6B77               ; 6898
        .dbyt $FFFF                      ; 689A
col_list_689C:
        .dbyt col_box_6B6C               ; 689C
        .dbyt col_box_6B82               ; 689E
        .dbyt col_box_6B77               ; 68A0
        .dbyt $FFFF                      ; 68A2
col_list_68A4:
        .dbyt col_box_6B6C               ; 68A4
        .dbyt col_box_6B82               ; 68A6
        .dbyt col_box_6B77               ; 68A8
        .dbyt col_box_6B98               ; 68AA
        .dbyt $FFFF                      ; 68AC
col_list_68AE:
        .dbyt col_box_6BAE               ; 68AE
        .dbyt $FFFF                      ; 68B0
col_list_68B2:
        .dbyt col_box_6BB9               ; 68B2
        .dbyt col_box_6BC4               ; 68B4
        .dbyt $FFFF                      ; 68B6
col_list_68B8:
        .dbyt col_box_6BB9               ; 68B8
        .dbyt col_box_6BC4               ; 68BA
        .dbyt col_box_6BDA               ; 68BC
        .dbyt $FFFF                      ; 68BE
col_list_68C0:
        .dbyt col_box_6BB9               ; 68C0
        .dbyt col_box_6BDA               ; 68C2
        .dbyt $FFFF                      ; 68C4
col_list_68C6:
        .dbyt col_box_6BAE               ; 68C6
        .dbyt col_box_6BB9               ; 68C8
        .dbyt col_box_6BDA               ; 68CA
        .dbyt $FFFF                      ; 68CC
col_list_68CE:
        .dbyt col_box_6BB9               ; 68CE
        .dbyt col_box_6BAE               ; 68D0
        .dbyt $FFFF                      ; 68D2
col_list_68D4:
        .dbyt col_box_6BAE               ; 68D4
        .dbyt $FFFF                      ; 68D6
col_list_68D8:
        .dbyt col_box_6BC4               ; 68D8
        .dbyt col_box_6BCF               ; 68DA
        .dbyt $FFFF                      ; 68DC
col_list_68DE:
        .dbyt col_box_6BC4               ; 68DE
        .dbyt col_box_6BCF               ; 68E0
        .dbyt col_box_6BDA               ; 68E2
        .dbyt $FFFF                      ; 68E4
col_list_68E6:
        .dbyt col_box_6BC4               ; 68E6
        .dbyt col_box_6BCF               ; 68E8
        .dbyt col_box_6BDA               ; 68EA
        .dbyt col_box_6BAE               ; 68EC
        .dbyt $FFFF                      ; 68EE
col_list_68F0:
        .dbyt col_box_6BC4               ; 68F0
        .dbyt col_box_6BDA               ; 68F2
        .dbyt col_box_6BAE               ; 68F4
        .dbyt $FFFF                      ; 68F6
col_list_68F8:
        .dbyt col_box_6BDA               ; 68F8
        .dbyt col_box_6BAE               ; 68FA
        .dbyt $FFFF                      ; 68FC
col_list_68FE:
        .dbyt col_box_6BAE               ; 68FE
        .dbyt $FFFF                      ; 6900
col_list_6902:
        .dbyt col_box_6BE5               ; 6902
        .dbyt col_box_6BF0               ; 6904
        .dbyt $FFFF                      ; 6906
col_list_6908:
        .dbyt col_box_6BF0               ; 6908
        .dbyt $FFFF                      ; 690A
col_list_690C:
        .dbyt col_box_6BF0               ; 690C
        .dbyt col_box_6BE5               ; 690E
        .dbyt $FFFF                      ; 6910
col_list_6912:
        .dbyt col_box_6BE5               ; 6912
        .dbyt $FFFF                      ; 6914
col_list_6916:
        .dbyt col_box_6BF0               ; 6916
        .dbyt $FFFF                      ; 6918
col_box_691A:
        .dbyt $0800,$0080,$0170          ; 691A  X 0800 Y 0080 height 00F0
        .byte $00,$10,$FF,$80,$10        ; 6920  256 x 16 x 255, upright, type 0
col_box_6925:
        .dbyt $0800,$0080,$0170          ; 6925  X 0800 Y 0080 height 00F0
        .byte $00,$FF,$10,$80,$01        ; 692B  256 x 255 x 16, upright, type 0
col_box_6930:
        .dbyt $08D0,$00E0,$01D0          ; 6930  X 08D0 Y 00E0 height 00F0
        .byte $40,$40,$FF,$40,$06        ; 6936  64 x 64 x 255, slant X+Y, type 0
col_box_693B:
        .dbyt $0800,$0100,$00F0          ; 693B  X 0800 Y 0100 height FFF0
        .byte $FF,$FF,$FF,$80,$04        ; 6941  255 x 255 x 255, upright, type 0
col_box_6946:
        .dbyt $0900,$0080,$0170          ; 6946  X 0900 Y 0080 height 00F0
        .byte $00,$10,$FF,$80,$10        ; 694C  256 x 16 x 255, upright, type 0
col_box_6951:
        .dbyt $0900,$0080,$0170          ; 6951  X 0900 Y 0080 height 00F0
        .byte $00,$FF,$10,$80,$01        ; 6957  256 x 255 x 16, upright, type 0
col_box_695C:
        .dbyt $0900,$00E0,$01D0          ; 695C  X 0900 Y 00E0 height 00F0
        .byte $00,$FF,$FF,$80,$04        ; 6962  256 x 255 x 255, upright, type 0
col_box_6967:
        .dbyt $0A00,$0080,$0170          ; 6967  X 0A00 Y 0080 height 00F0
        .byte $00,$10,$FF,$80,$10        ; 696D  256 x 16 x 255, upright, type 0
col_box_6972:
        .dbyt $0A00,$0080,$0170          ; 6972  X 0A00 Y 0080 height 00F0
        .byte $00,$FF,$10,$80,$01        ; 6978  256 x 255 x 16, upright, type 0
col_box_697D:
        .dbyt $0A00,$00E0,$01D0          ; 697D  X 0A00 Y 00E0 height 00F0
        .byte $00,$FF,$FF,$80,$04        ; 6983  256 x 255 x 255, upright, type 0
col_box_6988:
        .dbyt $0B00,$0080,$0170          ; 6988  X 0B00 Y 0080 height 00F0
        .byte $00,$10,$FF,$80,$10        ; 698E  256 x 16 x 255, upright, type 0
col_box_6993:
        .dbyt $0B00,$0080,$0170          ; 6993  X 0B00 Y 0080 height 00F0
        .byte $00,$FF,$10,$80,$01        ; 6999  256 x 255 x 16, upright, type 0
col_box_699E:
        .dbyt $0BCC,$0090,$0150          ; 699E  X 0BCC Y 0090 height 00C0
        .byte $18,$10,$41,$84,$00        ; 69A4  24 x 16 x 65, upright, type 4
col_box_69A9:
        .dbyt $0B00,$00E0,$01D0          ; 69A9  X 0B00 Y 00E0 height 00F0
        .byte $00,$FF,$FF,$80,$04        ; 69AF  256 x 255 x 255, upright, type 0
col_box_69B4:
        .dbyt $0B08,$00D0,$01C0          ; 69B4  X 0B08 Y 00D0 height 00F0
        .byte $30,$28,$20,$80,$0E        ; 69BA  48 x 40 x 32, upright, type 0
col_box_69BF:
        .dbyt $0B10,$00D0,$01C0          ; 69BF  X 0B10 Y 00D0 height 00F0
        .byte $20,$28,$30,$80,$0F        ; 69C5  32 x 40 x 48, upright, type 0
col_box_69CA:
        .dbyt $0B68,$00D0,$01C0          ; 69CA  X 0B68 Y 00D0 height 00F0
        .byte $30,$28,$20,$80,$0E        ; 69D0  48 x 40 x 32, upright, type 0
col_box_69D5:
        .dbyt $0B70,$00D0,$01C0          ; 69D5  X 0B70 Y 00D0 height 00F0
        .byte $20,$28,$30,$80,$0F        ; 69DB  32 x 40 x 48, upright, type 0
col_box_69E0:
        .dbyt $0C00,$0098,$0170          ; 69E0  X 0C00 Y 0098 height 00D8
        .byte $40,$10,$FF,$80,$10        ; 69E6  64 x 16 x 255, upright, type 0
col_box_69EB:
        .dbyt $0BC8,$0080,$0158          ; 69EB  X 0BC8 Y 0080 height 00D8
        .byte $38,$38,$28,$00,$01        ; 69F1  56 x 56 x 40, slant X-Y, type 0
col_box_69F6:
        .dbyt $0C48,$00B8,$0190          ; 69F6  X 0C48 Y 00B8 height 00D8
        .byte $A0,$28,$28,$00,$01        ; 69FC  160 x 40 x 40, slant X-Y, type 0
col_box_6A01:
        .dbyt $0C60,$00D0,$01A8          ; 6A01  X 0C60 Y 00D0 height 00D8
        .byte $B0,$FF,$FF,$80,$04        ; 6A07  176 x 255 x 255, upright, type 0
col_box_6A0C:
        .dbyt $0C30,$00B0,$0188          ; 6A0C  X 0C30 Y 00B0 height 00D8
        .byte $3C,$08,$38,$00,$12        ; 6A12  60 x 8 x 56, slant X-Y, type 0
col_box_6A17:
        .dbyt $0C00,$0058,$0100          ; 6A17  X 0C00 Y 0058 height 00A8
        .byte $00,$FF,$40,$85,$00        ; 6A1D  256 x 255 x 64, upright, type 5
col_box_6A22:
        .dbyt $0C00,$00E0,$01D0          ; 6A22  X 0C00 Y 00E0 height 00F0
        .byte $70,$FF,$FF,$80,$04        ; 6A28  112 x 255 x 255, upright, type 0
col_box_6A2D:
        .dbyt $0C00,$00B8,$0190          ; 6A2D  X 0C00 Y 00B8 height 00D8
        .byte $70,$38,$28,$80,$01        ; 6A33  112 x 56 x 40, upright, type 0
col_box_6A38:
        .dbyt $0D60,$0080,$0170          ; 6A38  X 0D60 Y 0080 height 00F0
        .byte $A0,$10,$FF,$80,$10        ; 6A3E  160 x 16 x 255, upright, type 0
col_box_6A43:
        .dbyt $0D14,$00B8,$0190          ; 6A43  X 0D14 Y 00B8 height 00D8
        .byte $FF,$FF,$28,$80,$01        ; 6A49  255 x 255 x 40, upright, type 0
col_box_6A4E:
        .dbyt $0D70,$0058,$0100          ; 6A4E  X 0D70 Y 0058 height 00A8
        .byte $FF,$60,$58,$80,$01        ; 6A54  255 x 96 x 88, upright, type 0
col_box_6A59:
        .dbyt $0D00,$00D0,$01A8          ; 6A59  X 0D00 Y 00D0 height 00D8
        .byte $00,$FF,$FF,$80,$04        ; 6A5F  256 x 255 x 255, upright, type 0
col_box_6A64:
        .dbyt $0D50,$00B0,$0188          ; 6A64  X 0D50 Y 00B0 height 00D8
        .byte $28,$08,$38,$80,$1C        ; 6A6A  40 x 8 x 56, upright, type 0
col_box_6A6F:
        .dbyt $0D00,$0058,$0100          ; 6A6F  X 0D00 Y 0058 height 00A8
        .byte $80,$88,$40,$85,$00        ; 6A75  128 x 136 x 64, upright, type 5
col_box_6A7A:
        .dbyt $0E00,$0080,$0170          ; 6A7A  X 0E00 Y 0080 height 00F0
        .byte $00,$10,$FF,$80,$10        ; 6A80  256 x 16 x 255, upright, type 0
col_box_6A85:
        .dbyt $0E00,$0080,$0170          ; 6A85  X 0E00 Y 0080 height 00F0
        .byte $00,$FF,$10,$80,$01        ; 6A8B  256 x 255 x 16, upright, type 0
col_box_6A90:
        .dbyt $0E1C,$0090,$0150          ; 6A90  X 0E1C Y 0090 height 00C0
        .byte $20,$10,$41,$84,$00        ; 6A96  32 x 16 x 65, upright, type 4
col_box_6A9B:
        .dbyt $0E00,$00D0,$01C0          ; 6A9B  X 0E00 Y 00D0 height 00F0
        .byte $58,$FF,$FF,$80,$04        ; 6AA1  88 x 255 x 255, upright, type 0
col_box_6AA6:
        .dbyt $0E48,$00C0,$01B0          ; 6AA6  X 0E48 Y 00C0 height 00F0
        .byte $FF,$FF,$FF,$80,$06        ; 6AAC  255 x 255 x 255, upright, type 0
col_box_6AB1:
        .dbyt $0E88,$00B0,$01A0          ; 6AB1  X 0E88 Y 00B0 height 00F0
        .byte $30,$28,$20,$80,$0E        ; 6AB7  48 x 40 x 32, upright, type 0
col_box_6ABC:
        .dbyt $0E90,$00B0,$01A0          ; 6ABC  X 0E90 Y 00B0 height 00F0
        .byte $20,$28,$30,$80,$0F        ; 6AC2  32 x 40 x 48, upright, type 0
col_box_6AC7:
        .dbyt $0F00,$0080,$0170          ; 6AC7  X 0F00 Y 0080 height 00F0
        .byte $00,$10,$FF,$80,$10        ; 6ACD  256 x 16 x 255, upright, type 0
col_box_6AD2:
        .dbyt $0F00,$0080,$0170          ; 6AD2  X 0F00 Y 0080 height 00F0
        .byte $00,$FF,$10,$80,$01        ; 6AD8  256 x 255 x 16, upright, type 0
col_box_6ADD:
        .dbyt $0EF0,$00C0,$01B0          ; 6ADD  X 0EF0 Y 00C0 height 00F0
        .byte $30,$FF,$FF,$00,$0C        ; 6AE3  48 x 255 x 255, slant X-Y, type 0
col_box_6AE8:
        .dbyt $0F20,$00D0,$01C0          ; 6AE8  X 0F20 Y 00D0 height 00F0
        .byte $FF,$FF,$FF,$80,$04        ; 6AEE  255 x 255 x 255, upright, type 0
col_box_6AF3:
        .dbyt $1000,$0070,$0100          ; 6AF3  X 1000 Y 0070 height 0090
        .byte $00,$FF,$70,$80,$01        ; 6AF9  256 x 255 x 112, upright, type 0
col_box_6AFE:
        .dbyt $0FF0,$00D0,$01C0          ; 6AFE  X 0FF0 Y 00D0 height 00F0
        .byte $A0,$20,$FF,$00,$0C        ; 6B04  160 x 32 x 255, slant X-Y, type 0
col_box_6B09:
        .dbyt $1090,$00E0,$01D0          ; 6B09  X 1090 Y 00E0 height 00F0
        .byte $20,$20,$FF,$00,$0C        ; 6B0F  32 x 32 x 255, slant X-Y, type 0
col_box_6B14:
        .dbyt $10B0,$00F0,$01E0          ; 6B14  X 10B0 Y 00F0 height 00F0
        .byte $20,$FF,$FF,$00,$0C        ; 6B1A  32 x 255 x 255, slant X-Y, type 0
col_box_6B1F:
        .dbyt $10D0,$0100,$01F0          ; 6B1F  X 10D0 Y 0100 height 00F0
        .byte $30,$FF,$FF,$80,$0C        ; 6B25  48 x 255 x 255, upright, type 0
col_box_6B2A:
        .dbyt $1010,$0070,$00C0          ; 6B2A  X 1010 Y 0070 height 0050
        .byte $E8,$FF,$B0,$00,$09        ; 6B30  232 x 255 x 176, slant X-Y, type 0
col_box_6B35:
        .dbyt $1128,$00B0,$0100          ; 6B35  X 1128 Y 00B0 height 0050
        .byte $FF,$40,$40,$00,$01        ; 6B3B  255 x 64 x 64, slant X-Y, type 0
col_box_6B40:
        .dbyt $1150,$00E0,$0160          ; 6B40  X 1150 Y 00E0 height 0080
        .byte $FF,$FF,$FF,$80,$06        ; 6B46  255 x 255 x 255, upright, type 0
col_box_6B4B:
        .dbyt $1100,$0110,$0200          ; 6B4B  X 1100 Y 0110 height 00F0
        .byte $80,$FF,$FF,$00,$0C        ; 6B51  128 x 255 x 255, slant X-Y, type 0
col_box_6B56:
        .dbyt $1240,$00B0,$0100          ; 6B56  X 1240 Y 00B0 height 0050
        .byte $90,$40,$40,$00,$01        ; 6B5C  144 x 64 x 64, slant X-Y, type 0
col_box_6B61:
        .dbyt $1200,$00E0,$0160          ; 6B61  X 1200 Y 00E0 height 0080
        .byte $88,$10,$30,$80,$04        ; 6B67  136 x 16 x 48, upright, type 0
col_box_6B6C:
        .dbyt $1288,$00E0,$0160          ; 6B6C  X 1288 Y 00E0 height 0080
        .byte $28,$30,$B0,$80,$05        ; 6B72  40 x 48 x 176, upright, type 0
col_box_6B77:
        .dbyt $12E0,$00E0,$0160          ; 6B77  X 12E0 Y 00E0 height 0080
        .byte $30,$30,$B0,$80,$05        ; 6B7D  48 x 48 x 176, upright, type 0
col_box_6B82:
        .dbyt $12B0,$00E0,$0160          ; 6B82  X 12B0 Y 00E0 height 0080
        .byte $30,$30,$B0,$83,$05        ; 6B88  48 x 48 x 176, upright, type 3
col_box_6B8D:
        .dbyt $1200,$00B0,$0100          ; 6B8D  X 1200 Y 00B0 height 0050
        .byte $80,$40,$40,$80,$01        ; 6B93  128 x 64 x 64, upright, type 0
col_box_6B98:
        .dbyt $12B0,$00D0,$01FF          ; 6B98  X 12B0 Y 00D0 height 012F
        .byte $30,$10,$01,$8F,$10        ; 6B9E  48 x 16 x 1, upright, type F
col_box_6BA3:
        .dbyt $1288,$0100,$0200          ; 6BA3  X 1288 Y 0100 height 0100
        .byte $FF,$FF,$FF,$80,$04        ; 6BA9  255 x 255 x 255, upright, type 0
col_box_6BAE:
        .dbyt $1300,$00E0,$0120          ; 6BAE  X 1300 Y 00E0 height 0040
        .byte $00,$FF,$F0,$80,$01        ; 6BB4  256 x 255 x 240, upright, type 0
col_box_6BB9:
        .dbyt $12F0,$0100,$0220          ; 6BB9  X 12F0 Y 0100 height 0120
        .byte $40,$FF,$FF,$00,$0C        ; 6BBF  64 x 255 x 255, slant X-Y, type 0
col_box_6BC4:
        .dbyt $1348,$0128,$0248          ; 6BC4  X 1348 Y 0128 height 0120
        .byte $58,$FF,$FF,$00,$0C        ; 6BCA  88 x 255 x 255, slant X-Y, type 0
col_box_6BCF:
        .dbyt $1398,$0130,$0250          ; 6BCF  X 1398 Y 0130 height 0120
        .byte $FF,$FF,$FF,$80,$04        ; 6BD5  255 x 255 x 255, upright, type 0
col_box_6BDA:
        .dbyt $1330,$0110,$0230          ; 6BDA  X 1330 Y 0110 height 0120
        .byte $50,$28,$30,$00,$0D        ; 6BE0  80 x 40 x 48, slant X-Y, type 0
col_box_6BE5:
        .dbyt $1380,$00E0,$0180          ; 6BE5  X 1380 Y 00E0 height 00A0
        .byte $90,$60,$90,$00,$01        ; 6BEB  144 x 96 x 144, slant X-Y, type 0
col_box_6BF0:
        .dbyt $1400,$0130,$0200          ; 6BF0  X 1400 Y 0130 height 00D0
        .byte $FF,$FF,$FF,$80,$04        ; 6BF6  255 x 255 x 255, upright, type 0

; X 1500-157F, Y+height 0100-01FF
col_grid_6BFB:
        .dbyt col_list_7093              ; 6BFB
        .dbyt col_list_7093              ; 6BFD
        .dbyt col_list_7093              ; 6BFF
        .dbyt col_list_708F              ; 6C01
        .dbyt col_list_708F              ; 6C03
        .dbyt col_list_708F              ; 6C05
        .dbyt col_list_708F              ; 6C07
        .dbyt col_list_708F              ; 6C09
        .dbyt col_list_708F              ; 6C0B
        .dbyt col_list_7089              ; 6C0D
        .dbyt col_list_7089              ; 6C0F
        .dbyt col_list_7081              ; 6C11
        .dbyt col_list_7081              ; 6C13
        .dbyt col_list_707B              ; 6C15
        .dbyt col_list_707B              ; 6C17
        .dbyt col_list_707B              ; 6C19
        .dbyt col_list_707B              ; 6C1B
        .dbyt col_list_707B              ; 6C1D
        .dbyt col_list_707B              ; 6C1F
        .dbyt col_list_707B              ; 6C21
        .dbyt col_list_707B              ; 6C23
        .dbyt col_list_707B              ; 6C25
        .dbyt col_list_707B              ; 6C27
        .dbyt col_list_707B              ; 6C29
        .dbyt col_list_707B              ; 6C2B
        .dbyt col_list_707B              ; 6C2D
        .dbyt col_list_707B              ; 6C2F
        .dbyt col_list_707B              ; 6C31
        .dbyt col_list_707B              ; 6C33
        .dbyt col_list_707B              ; 6C35
        .dbyt col_list_707B              ; 6C37
        .dbyt col_list_707B              ; 6C39

; X 1580-15FF, Y+height 0100-01FF
col_grid_6C3B:
        .dbyt col_list_70B7              ; 6C3B
        .dbyt col_list_70B7              ; 6C3D
        .dbyt col_list_70B7              ; 6C3F
        .dbyt col_list_70B3              ; 6C41
        .dbyt col_list_70B3              ; 6C43
        .dbyt col_list_70B3              ; 6C45
        .dbyt col_list_70B3              ; 6C47
        .dbyt col_list_70AB              ; 6C49
        .dbyt col_list_70AB              ; 6C4B
        .dbyt col_list_70AB              ; 6C4D
        .dbyt col_list_70AB              ; 6C4F
        .dbyt col_list_70A1              ; 6C51
        .dbyt col_list_70A1              ; 6C53
        .dbyt col_list_7099              ; 6C55
        .dbyt col_list_7099              ; 6C57
        .dbyt col_list_7099              ; 6C59
        .dbyt col_list_7099              ; 6C5B
        .dbyt col_list_7099              ; 6C5D
        .dbyt col_list_7099              ; 6C5F
        .dbyt col_list_7099              ; 6C61
        .dbyt col_list_7099              ; 6C63
        .dbyt col_list_7099              ; 6C65
        .dbyt col_list_7099              ; 6C67
        .dbyt col_list_7099              ; 6C69
        .dbyt col_list_7099              ; 6C6B
        .dbyt col_list_7099              ; 6C6D
        .dbyt col_list_7099              ; 6C6F
        .dbyt col_list_7099              ; 6C71
        .dbyt col_list_7099              ; 6C73
        .dbyt col_list_7099              ; 6C75
        .dbyt col_list_7099              ; 6C77
        .dbyt col_list_7099              ; 6C79

; X 1600-167F, Y+height 0100-01FF
col_grid_6C7B:
        .dbyt col_list_70CF              ; 6C7B
        .dbyt col_list_70CF              ; 6C7D
        .dbyt col_list_70CF              ; 6C7F
        .dbyt col_list_70CB              ; 6C81
        .dbyt col_list_70CB              ; 6C83
        .dbyt col_list_70CB              ; 6C85
        .dbyt col_list_70CB              ; 6C87
        .dbyt col_list_70C3              ; 6C89
        .dbyt col_list_70C3              ; 6C8B
        .dbyt col_list_70BD              ; 6C8D
        .dbyt col_list_70BD              ; 6C8F
        .dbyt col_list_70BD              ; 6C91
        .dbyt col_list_70BD              ; 6C93
        .dbyt col_list_70BD              ; 6C95
        .dbyt col_list_70BD              ; 6C97
        .dbyt col_list_70BD              ; 6C99
        .dbyt col_list_70BD              ; 6C9B
        .dbyt col_list_70BD              ; 6C9D
        .dbyt col_list_70BD              ; 6C9F
        .dbyt col_list_70BD              ; 6CA1
        .dbyt col_list_70BD              ; 6CA3
        .dbyt col_list_70BD              ; 6CA5
        .dbyt col_list_70BD              ; 6CA7
        .dbyt col_list_70BD              ; 6CA9
        .dbyt col_list_70BD              ; 6CAB
        .dbyt col_list_70BD              ; 6CAD
        .dbyt col_list_70BD              ; 6CAF
        .dbyt col_list_70BD              ; 6CB1
        .dbyt col_list_70BD              ; 6CB3
        .dbyt col_list_70BD              ; 6CB5
        .dbyt col_list_70BD              ; 6CB7
        .dbyt col_list_70BD              ; 6CB9

; X 1680-16FF, Y+height 0100-01FF
col_grid_6CBB:
        .dbyt col_list_70E7              ; 6CBB
        .dbyt col_list_70E7              ; 6CBD
        .dbyt col_list_70E7              ; 6CBF
        .dbyt col_list_70E3              ; 6CC1
        .dbyt col_list_70E3              ; 6CC3
        .dbyt col_list_70E3              ; 6CC5
        .dbyt col_list_70E3              ; 6CC7
        .dbyt col_list_70DB              ; 6CC9
        .dbyt col_list_70DB              ; 6CCB
        .dbyt col_list_70D5              ; 6CCD
        .dbyt col_list_70D5              ; 6CCF
        .dbyt col_list_70D5              ; 6CD1
        .dbyt col_list_70D5              ; 6CD3
        .dbyt col_list_70D5              ; 6CD5
        .dbyt col_list_70D5              ; 6CD7
        .dbyt col_list_70D5              ; 6CD9
        .dbyt col_list_70D5              ; 6CDB
        .dbyt col_list_70D5              ; 6CDD
        .dbyt col_list_70D5              ; 6CDF
        .dbyt col_list_70D5              ; 6CE1
        .dbyt col_list_70D5              ; 6CE3
        .dbyt col_list_70D5              ; 6CE5
        .dbyt col_list_70D5              ; 6CE7
        .dbyt col_list_70D5              ; 6CE9
        .dbyt col_list_70D5              ; 6CEB
        .dbyt col_list_70D5              ; 6CED
        .dbyt col_list_70D5              ; 6CEF
        .dbyt col_list_70D5              ; 6CF1
        .dbyt col_list_70D5              ; 6CF3
        .dbyt col_list_70D5              ; 6CF5
        .dbyt col_list_70D5              ; 6CF7
        .dbyt col_list_70D5              ; 6CF9

; X 1700-177F, Y+height 0100-01FF
col_grid_6CFB:
        .dbyt col_list_7105              ; 6CFB
        .dbyt col_list_7105              ; 6CFD
        .dbyt col_list_7105              ; 6CFF
        .dbyt col_list_70FF              ; 6D01
        .dbyt col_list_70F7              ; 6D03
        .dbyt col_list_70F7              ; 6D05
        .dbyt col_list_70F7              ; 6D07
        .dbyt col_list_70F1              ; 6D09
        .dbyt col_list_70F1              ; 6D0B
        .dbyt col_list_70ED              ; 6D0D
        .dbyt col_list_70ED              ; 6D0F
        .dbyt col_list_70ED              ; 6D11
        .dbyt col_list_70ED              ; 6D13
        .dbyt col_list_70ED              ; 6D15
        .dbyt col_list_70ED              ; 6D17
        .dbyt col_list_70ED              ; 6D19
        .dbyt col_list_70ED              ; 6D1B
        .dbyt col_list_70ED              ; 6D1D
        .dbyt col_list_70ED              ; 6D1F
        .dbyt col_list_70ED              ; 6D21
        .dbyt col_list_70ED              ; 6D23
        .dbyt col_list_70ED              ; 6D25
        .dbyt col_list_70ED              ; 6D27
        .dbyt col_list_70ED              ; 6D29
        .dbyt col_list_70ED              ; 6D2B
        .dbyt col_list_70ED              ; 6D2D
        .dbyt col_list_70ED              ; 6D2F
        .dbyt col_list_70ED              ; 6D31
        .dbyt col_list_70ED              ; 6D33
        .dbyt col_list_70ED              ; 6D35
        .dbyt col_list_70ED              ; 6D37
        .dbyt col_list_70ED              ; 6D39

; X 1780-17FF, Y+height 0100-01FF
col_grid_6D3B:
        .dbyt col_list_7121              ; 6D3B
        .dbyt col_list_7121              ; 6D3D
        .dbyt col_list_7121              ; 6D3F
        .dbyt col_list_711D              ; 6D41
        .dbyt col_list_7117              ; 6D43
        .dbyt col_list_7117              ; 6D45
        .dbyt col_list_7117              ; 6D47
        .dbyt col_list_7111              ; 6D49
        .dbyt col_list_7111              ; 6D4B
        .dbyt col_list_710D              ; 6D4D
        .dbyt col_list_710D              ; 6D4F
        .dbyt col_list_710D              ; 6D51
        .dbyt col_list_710D              ; 6D53
        .dbyt col_list_710D              ; 6D55
        .dbyt col_list_710D              ; 6D57
        .dbyt col_list_710D              ; 6D59
        .dbyt col_list_710D              ; 6D5B
        .dbyt col_list_710D              ; 6D5D
        .dbyt col_list_710D              ; 6D5F
        .dbyt col_list_710D              ; 6D61
        .dbyt col_list_710D              ; 6D63
        .dbyt col_list_710D              ; 6D65
        .dbyt col_list_710D              ; 6D67
        .dbyt col_list_710D              ; 6D69
        .dbyt col_list_710D              ; 6D6B
        .dbyt col_list_710D              ; 6D6D
        .dbyt col_list_710D              ; 6D6F
        .dbyt col_list_710D              ; 6D71
        .dbyt col_list_710D              ; 6D73
        .dbyt col_list_710D              ; 6D75
        .dbyt col_list_710D              ; 6D77
        .dbyt col_list_710D              ; 6D79

; X 1800-187F, Y+height 0100-01FF
col_grid_6D7B:
        .dbyt col_list_7135              ; 6D7B
        .dbyt col_list_7135              ; 6D7D
        .dbyt col_list_7135              ; 6D7F
        .dbyt col_list_7135              ; 6D81
        .dbyt col_list_7131              ; 6D83
        .dbyt col_list_7131              ; 6D85
        .dbyt col_list_7131              ; 6D87
        .dbyt col_list_712B              ; 6D89
        .dbyt col_list_712B              ; 6D8B
        .dbyt col_list_7127              ; 6D8D
        .dbyt col_list_7127              ; 6D8F
        .dbyt col_list_7127              ; 6D91
        .dbyt col_list_7127              ; 6D93
        .dbyt col_list_7127              ; 6D95
        .dbyt col_list_7127              ; 6D97
        .dbyt col_list_7127              ; 6D99
        .dbyt col_list_7127              ; 6D9B
        .dbyt col_list_7127              ; 6D9D
        .dbyt col_list_7127              ; 6D9F
        .dbyt col_list_7127              ; 6DA1
        .dbyt col_list_7127              ; 6DA3
        .dbyt col_list_7127              ; 6DA5
        .dbyt col_list_7127              ; 6DA7
        .dbyt col_list_7127              ; 6DA9
        .dbyt col_list_7127              ; 6DAB
        .dbyt col_list_7127              ; 6DAD
        .dbyt col_list_7127              ; 6DAF
        .dbyt col_list_7127              ; 6DB1
        .dbyt col_list_7127              ; 6DB3
        .dbyt col_list_7127              ; 6DB5
        .dbyt col_list_7127              ; 6DB7
        .dbyt col_list_7127              ; 6DB9

; X 1880-18FF, Y+height 0100-01FF
col_grid_6DBB:
        .dbyt col_list_7157              ; 6DBB
        .dbyt col_list_7157              ; 6DBD
        .dbyt col_list_7157              ; 6DBF
        .dbyt col_list_7157              ; 6DC1
        .dbyt col_list_7151              ; 6DC3
        .dbyt col_list_7151              ; 6DC5
        .dbyt col_list_714D              ; 6DC7
        .dbyt col_list_7147              ; 6DC9
        .dbyt col_list_7147              ; 6DCB
        .dbyt col_list_7147              ; 6DCD
        .dbyt col_list_7147              ; 6DCF
        .dbyt col_list_713F              ; 6DD1
        .dbyt col_list_713F              ; 6DD3
        .dbyt col_list_7139              ; 6DD5
        .dbyt col_list_7139              ; 6DD7
        .dbyt col_list_7139              ; 6DD9
        .dbyt col_list_7139              ; 6DDB
        .dbyt col_list_7139              ; 6DDD
        .dbyt col_list_7139              ; 6DDF
        .dbyt col_list_7139              ; 6DE1
        .dbyt col_list_7139              ; 6DE3
        .dbyt col_list_7139              ; 6DE5
        .dbyt col_list_7139              ; 6DE7
        .dbyt col_list_7139              ; 6DE9
        .dbyt col_list_7139              ; 6DEB
        .dbyt col_list_7139              ; 6DED
        .dbyt col_list_7139              ; 6DEF
        .dbyt col_list_7139              ; 6DF1
        .dbyt col_list_7139              ; 6DF3
        .dbyt col_list_7139              ; 6DF5
        .dbyt col_list_7139              ; 6DF7
        .dbyt col_list_7139              ; 6DF9

; X 1900-197F, Y+height 0100-01FF
col_grid_6DFB:
        .dbyt col_list_7169              ; 6DFB
        .dbyt col_list_7169              ; 6DFD
        .dbyt col_list_7169              ; 6DFF
        .dbyt col_list_7169              ; 6E01
        .dbyt col_list_7169              ; 6E03
        .dbyt col_list_7169              ; 6E05
        .dbyt col_list_7165              ; 6E07
        .dbyt col_list_7165              ; 6E09
        .dbyt col_list_7165              ; 6E0B
        .dbyt col_list_7165              ; 6E0D
        .dbyt col_list_7165              ; 6E0F
        .dbyt col_list_715F              ; 6E11
        .dbyt col_list_715F              ; 6E13
        .dbyt col_list_715B              ; 6E15
        .dbyt col_list_715B              ; 6E17
        .dbyt col_list_715B              ; 6E19
        .dbyt col_list_715B              ; 6E1B
        .dbyt col_list_715B              ; 6E1D
        .dbyt col_list_715B              ; 6E1F
        .dbyt col_list_715B              ; 6E21
        .dbyt col_list_715B              ; 6E23
        .dbyt col_list_715B              ; 6E25
        .dbyt col_list_715B              ; 6E27
        .dbyt col_list_715B              ; 6E29
        .dbyt col_list_715B              ; 6E2B
        .dbyt col_list_715B              ; 6E2D
        .dbyt col_list_715B              ; 6E2F
        .dbyt col_list_715B              ; 6E31
        .dbyt col_list_715B              ; 6E33
        .dbyt col_list_715B              ; 6E35
        .dbyt col_list_715B              ; 6E37
        .dbyt col_list_715B              ; 6E39

; X 1980-19FF, Y+height 0100-01FF
col_grid_6E3B:
        .dbyt col_list_717B              ; 6E3B
        .dbyt col_list_717B              ; 6E3D
        .dbyt col_list_717B              ; 6E3F
        .dbyt col_list_717B              ; 6E41
        .dbyt col_list_717B              ; 6E43
        .dbyt col_list_717B              ; 6E45
        .dbyt col_list_7177              ; 6E47
        .dbyt col_list_7177              ; 6E49
        .dbyt col_list_7177              ; 6E4B
        .dbyt col_list_7177              ; 6E4D
        .dbyt col_list_7177              ; 6E4F
        .dbyt col_list_7171              ; 6E51
        .dbyt col_list_7171              ; 6E53
        .dbyt col_list_716D              ; 6E55
        .dbyt col_list_716D              ; 6E57
        .dbyt col_list_716D              ; 6E59
        .dbyt col_list_716D              ; 6E5B
        .dbyt col_list_716D              ; 6E5D
        .dbyt col_list_716D              ; 6E5F
        .dbyt col_list_716D              ; 6E61
        .dbyt col_list_716D              ; 6E63
        .dbyt col_list_716D              ; 6E65
        .dbyt col_list_716D              ; 6E67
        .dbyt col_list_716D              ; 6E69
        .dbyt col_list_716D              ; 6E6B
        .dbyt col_list_716D              ; 6E6D
        .dbyt col_list_716D              ; 6E6F
        .dbyt col_list_716D              ; 6E71
        .dbyt col_list_716D              ; 6E73
        .dbyt col_list_716D              ; 6E75
        .dbyt col_list_716D              ; 6E77
        .dbyt col_list_716D              ; 6E79

; X 1A00-1A7F, Y+height 0100-01FF
col_grid_6E7B:
        .dbyt col_list_71A1              ; 6E7B
        .dbyt col_list_71A1              ; 6E7D
        .dbyt col_list_71A1              ; 6E7F
        .dbyt col_list_71A1              ; 6E81
        .dbyt col_list_71A1              ; 6E83
        .dbyt col_list_71A1              ; 6E85
        .dbyt col_list_719D              ; 6E87
        .dbyt col_list_719D              ; 6E89
        .dbyt col_list_719D              ; 6E8B
        .dbyt col_list_719D              ; 6E8D
        .dbyt col_list_719D              ; 6E8F
        .dbyt col_list_7197              ; 6E91
        .dbyt col_list_7197              ; 6E93
        .dbyt col_list_7197              ; 6E95
        .dbyt col_list_7197              ; 6E97
        .dbyt col_list_718F              ; 6E99
        .dbyt col_list_718F              ; 6E9B
        .dbyt col_list_718F              ; 6E9D
        .dbyt col_list_718F              ; 6E9F
        .dbyt col_list_718F              ; 6EA1
        .dbyt col_list_718F              ; 6EA3
        .dbyt col_list_7185              ; 6EA5
        .dbyt col_list_7185              ; 6EA7
        .dbyt col_list_717F              ; 6EA9
        .dbyt col_list_717F              ; 6EAB
        .dbyt col_list_717F              ; 6EAD
        .dbyt col_list_717F              ; 6EAF
        .dbyt col_list_717F              ; 6EB1
        .dbyt col_list_717F              ; 6EB3
        .dbyt col_list_717F              ; 6EB5
        .dbyt col_list_717F              ; 6EB7
        .dbyt col_list_717F              ; 6EB9

; X 1A80-1AFF, Y+height 0100-01FF
col_grid_6EBB:
        .dbyt col_list_71C9              ; 6EBB
        .dbyt col_list_71C9              ; 6EBD
        .dbyt col_list_71C9              ; 6EBF
        .dbyt col_list_71C9              ; 6EC1
        .dbyt col_list_71C9              ; 6EC3
        .dbyt col_list_71C9              ; 6EC5
        .dbyt col_list_71C5              ; 6EC7
        .dbyt col_list_71C5              ; 6EC9
        .dbyt col_list_71C5              ; 6ECB
        .dbyt col_list_71C5              ; 6ECD
        .dbyt col_list_71C5              ; 6ECF
        .dbyt col_list_71C5              ; 6ED1
        .dbyt col_list_71C5              ; 6ED3
        .dbyt col_list_71C5              ; 6ED5
        .dbyt col_list_71C5              ; 6ED7
        .dbyt col_list_71C5              ; 6ED9
        .dbyt col_list_71C5              ; 6EDB
        .dbyt col_list_71C5              ; 6EDD
        .dbyt col_list_71C5              ; 6EDF
        .dbyt col_list_71C5              ; 6EE1
        .dbyt col_list_71C5              ; 6EE3
        .dbyt col_list_71B9              ; 6EE5
        .dbyt col_list_71B9              ; 6EE7
        .dbyt col_list_71AD              ; 6EE9
        .dbyt col_list_71AD              ; 6EEB
        .dbyt col_list_71A5              ; 6EED
        .dbyt col_list_71A5              ; 6EEF
        .dbyt col_list_71A5              ; 6EF1
        .dbyt col_list_71A5              ; 6EF3
        .dbyt col_list_71A5              ; 6EF5
        .dbyt col_list_71A5              ; 6EF7
        .dbyt col_list_71A5              ; 6EF9

; X 1A00-1A7F, Y+height 0200-02FF
col_grid_6EFB:
        .dbyt col_list_71CF              ; 6EFB
        .dbyt col_list_71CF              ; 6EFD
        .dbyt col_list_71CF              ; 6EFF
        .dbyt col_list_71CF              ; 6F01
        .dbyt col_list_71CF              ; 6F03
        .dbyt col_list_71CF              ; 6F05
        .dbyt col_list_71CF              ; 6F07
        .dbyt col_list_71CF              ; 6F09
        .dbyt col_list_71CF              ; 6F0B
        .dbyt col_list_71CF              ; 6F0D
        .dbyt col_list_71CF              ; 6F0F
        .dbyt col_list_71CF              ; 6F11
        .dbyt col_list_71CF              ; 6F13
        .dbyt col_list_71CF              ; 6F15
        .dbyt col_list_71CF              ; 6F17
        .dbyt col_list_71CF              ; 6F19
        .dbyt col_list_71CF              ; 6F1B
        .dbyt col_list_71CF              ; 6F1D
        .dbyt col_list_71CF              ; 6F1F
        .dbyt col_list_71CF              ; 6F21
        .dbyt col_list_71CF              ; 6F23
        .dbyt col_list_71CF              ; 6F25
        .dbyt col_list_71CF              ; 6F27
        .dbyt col_list_71CF              ; 6F29
        .dbyt col_list_71CF              ; 6F2B
        .dbyt col_list_71CF              ; 6F2D
        .dbyt col_list_71CF              ; 6F2F
        .dbyt col_list_71CF              ; 6F31
        .dbyt col_list_71CF              ; 6F33
        .dbyt col_list_71CF              ; 6F35
        .dbyt col_list_71CF              ; 6F37
        .dbyt col_list_71CF              ; 6F39

; X 1A80-1AFF, Y+height 0200-02FF
col_grid_6F3B:
        .dbyt col_list_71CF              ; 6F3B
        .dbyt col_list_71CF              ; 6F3D
        .dbyt col_list_71CF              ; 6F3F
        .dbyt col_list_71CF              ; 6F41
        .dbyt col_list_71CF              ; 6F43
        .dbyt col_list_71CF              ; 6F45
        .dbyt col_list_71CF              ; 6F47
        .dbyt col_list_71CF              ; 6F49
        .dbyt col_list_71CF              ; 6F4B
        .dbyt col_list_71CF              ; 6F4D
        .dbyt col_list_71CF              ; 6F4F
        .dbyt col_list_71CF              ; 6F51
        .dbyt col_list_71CF              ; 6F53
        .dbyt col_list_71CF              ; 6F55
        .dbyt col_list_71CF              ; 6F57
        .dbyt col_list_71CF              ; 6F59
        .dbyt col_list_71CF              ; 6F5B
        .dbyt col_list_71CF              ; 6F5D
        .dbyt col_list_71CF              ; 6F5F
        .dbyt col_list_71CF              ; 6F61
        .dbyt col_list_71CF              ; 6F63
        .dbyt col_list_71CF              ; 6F65
        .dbyt col_list_71CF              ; 6F67
        .dbyt col_list_71CF              ; 6F69
        .dbyt col_list_71CF              ; 6F6B
        .dbyt col_list_71CF              ; 6F6D
        .dbyt col_list_71CF              ; 6F6F
        .dbyt col_list_71CF              ; 6F71
        .dbyt col_list_71CF              ; 6F73
        .dbyt col_list_71CF              ; 6F75
        .dbyt col_list_71CF              ; 6F77
        .dbyt col_list_71CF              ; 6F79

; X 1B00-1B7F, Y+height 0100-01FF
col_grid_6F7B:
        .dbyt col_list_7205              ; 6F7B
        .dbyt col_list_7205              ; 6F7D
        .dbyt col_list_7205              ; 6F7F
        .dbyt col_list_7205              ; 6F81
        .dbyt col_list_7205              ; 6F83
        .dbyt col_list_7205              ; 6F85
        .dbyt col_list_7201              ; 6F87
        .dbyt col_list_7201              ; 6F89
        .dbyt col_list_7201              ; 6F8B
        .dbyt col_list_7201              ; 6F8D
        .dbyt col_list_7201              ; 6F8F
        .dbyt col_list_7201              ; 6F91
        .dbyt col_list_7201              ; 6F93
        .dbyt col_list_7201              ; 6F95
        .dbyt col_list_7201              ; 6F97
        .dbyt col_list_7201              ; 6F99
        .dbyt col_list_7201              ; 6F9B
        .dbyt col_list_71FB              ; 6F9D
        .dbyt col_list_71FB              ; 6F9F
        .dbyt col_list_71FB              ; 6FA1
        .dbyt col_list_71FB              ; 6FA3
        .dbyt col_list_71F1              ; 6FA5
        .dbyt col_list_71F1              ; 6FA7
        .dbyt col_list_71E7              ; 6FA9
        .dbyt col_list_71E7              ; 6FAB
        .dbyt col_list_71DD              ; 6FAD
        .dbyt col_list_71DD              ; 6FAF
        .dbyt col_list_71DD              ; 6FB1
        .dbyt col_list_71D3              ; 6FB3
        .dbyt col_list_71D3              ; 6FB5
        .dbyt col_list_71D3              ; 6FB7
        .dbyt col_list_71D3              ; 6FB9

; X 1B80-1BFF, Y+height 0100-01FF
col_grid_6FBB:
        .dbyt col_list_7227              ; 6FBB
        .dbyt col_list_7227              ; 6FBD
        .dbyt col_list_7227              ; 6FBF
        .dbyt col_list_7227              ; 6FC1
        .dbyt col_list_7227              ; 6FC3
        .dbyt col_list_7227              ; 6FC5
        .dbyt col_list_7221              ; 6FC7
        .dbyt col_list_7221              ; 6FC9
        .dbyt col_list_7221              ; 6FCB
        .dbyt col_list_7221              ; 6FCD
        .dbyt col_list_7221              ; 6FCF
        .dbyt col_list_7219              ; 6FD1
        .dbyt col_list_7219              ; 6FD3
        .dbyt col_list_7219              ; 6FD5
        .dbyt col_list_7219              ; 6FD7
        .dbyt col_list_7219              ; 6FD9
        .dbyt col_list_7219              ; 6FDB
        .dbyt col_list_7219              ; 6FDD
        .dbyt col_list_7219              ; 6FDF
        .dbyt col_list_7213              ; 6FE1
        .dbyt col_list_7213              ; 6FE3
        .dbyt col_list_7213              ; 6FE5
        .dbyt col_list_7213              ; 6FE7
        .dbyt col_list_7213              ; 6FE9
        .dbyt col_list_7213              ; 6FEB
        .dbyt col_list_720B              ; 6FED
        .dbyt col_list_720B              ; 6FEF
        .dbyt col_list_720B              ; 6FF1
        .dbyt col_list_720B              ; 6FF3
        .dbyt col_list_720B              ; 6FF5
        .dbyt col_list_720B              ; 6FF7
        .dbyt col_list_720B              ; 6FF9

; X 1B00-1B7F, Y+height 0200-02FF
col_grid_6FFB:
        .dbyt col_list_7233              ; 6FFB
        .dbyt col_list_722D              ; 6FFD
        .dbyt col_list_722D              ; 6FFF
        .dbyt col_list_722D              ; 7001
        .dbyt col_list_722D              ; 7003
        .dbyt col_list_722D              ; 7005
        .dbyt col_list_722D              ; 7007
        .dbyt col_list_722D              ; 7009
        .dbyt col_list_722D              ; 700B
        .dbyt col_list_722D              ; 700D
        .dbyt col_list_722D              ; 700F
        .dbyt col_list_722D              ; 7011
        .dbyt col_list_722D              ; 7013
        .dbyt col_list_722D              ; 7015
        .dbyt col_list_722D              ; 7017
        .dbyt col_list_722D              ; 7019
        .dbyt col_list_722D              ; 701B
        .dbyt col_list_722D              ; 701D
        .dbyt col_list_722D              ; 701F
        .dbyt col_list_722D              ; 7021
        .dbyt col_list_722D              ; 7023
        .dbyt col_list_722D              ; 7025
        .dbyt col_list_722D              ; 7027
        .dbyt col_list_722D              ; 7029
        .dbyt col_list_722D              ; 702B
        .dbyt col_list_722D              ; 702D
        .dbyt col_list_722D              ; 702F
        .dbyt col_list_722D              ; 7031
        .dbyt col_list_722D              ; 7033
        .dbyt col_list_722D              ; 7035
        .dbyt col_list_722D              ; 7037
        .dbyt col_list_722D              ; 7039

; X 1B80-1BFF, Y+height 0200-02FF
col_grid_703B:
        .dbyt col_list_723F              ; 703B
        .dbyt col_list_723B              ; 703D
        .dbyt col_list_723B              ; 703F
        .dbyt col_list_723B              ; 7041
        .dbyt col_list_723B              ; 7043
        .dbyt col_list_723B              ; 7045
        .dbyt col_list_723B              ; 7047
        .dbyt col_list_723B              ; 7049
        .dbyt col_list_723B              ; 704B
        .dbyt col_list_723B              ; 704D
        .dbyt col_list_723B              ; 704F
        .dbyt col_list_723B              ; 7051
        .dbyt col_list_723B              ; 7053
        .dbyt col_list_723B              ; 7055
        .dbyt col_list_723B              ; 7057
        .dbyt col_list_723B              ; 7059
        .dbyt col_list_723B              ; 705B
        .dbyt col_list_723B              ; 705D
        .dbyt col_list_723B              ; 705F
        .dbyt col_list_723B              ; 7061
        .dbyt col_list_723B              ; 7063
        .dbyt col_list_723B              ; 7065
        .dbyt col_list_723B              ; 7067
        .dbyt col_list_723B              ; 7069
        .dbyt col_list_723B              ; 706B
        .dbyt col_list_723B              ; 706D
        .dbyt col_list_723B              ; 706F
        .dbyt col_list_723B              ; 7071
        .dbyt col_list_723B              ; 7073
        .dbyt col_list_723B              ; 7075
        .dbyt col_list_723B              ; 7077
        .dbyt col_list_723B              ; 7079
col_list_707B:
        .dbyt col_box_725B               ; 707B
        .dbyt col_box_7266               ; 707D
        .dbyt $FFFF                      ; 707F
col_list_7081:
        .dbyt col_box_7250               ; 7081
        .dbyt col_box_725B               ; 7083
        .dbyt col_box_7266               ; 7085
        .dbyt $FFFF                      ; 7087
col_list_7089:
        .dbyt col_box_725B               ; 7089
        .dbyt col_box_7250               ; 708B
        .dbyt $FFFF                      ; 708D
col_list_708F:
        .dbyt col_box_7250               ; 708F
        .dbyt $FFFF                      ; 7091
col_list_7093:
        .dbyt col_box_7250               ; 7093
        .dbyt col_box_7245               ; 7095
        .dbyt $FFFF                      ; 7097
col_list_7099:
        .dbyt col_box_7266               ; 7099
        .dbyt col_box_7271               ; 709B
        .dbyt col_box_7245               ; 709D
        .dbyt $FFFF                      ; 709F
col_list_70A1:
        .dbyt col_box_7266               ; 70A1
        .dbyt col_box_7271               ; 70A3
        .dbyt col_box_7250               ; 70A5
        .dbyt col_box_7245               ; 70A7
        .dbyt $FFFF                      ; 70A9
col_list_70AB:
        .dbyt col_box_7271               ; 70AB
        .dbyt col_box_7250               ; 70AD
        .dbyt col_box_7245               ; 70AF
        .dbyt $FFFF                      ; 70B1
col_list_70B3:
        .dbyt col_box_7250               ; 70B3
        .dbyt $FFFF                      ; 70B5
col_list_70B7:
        .dbyt col_box_7250               ; 70B7
        .dbyt col_box_7245               ; 70B9
        .dbyt $FFFF                      ; 70BB
col_list_70BD:
        .dbyt col_box_727C               ; 70BD
        .dbyt col_box_7292               ; 70BF
        .dbyt $FFFF                      ; 70C1
col_list_70C3:
        .dbyt col_box_727C               ; 70C3
        .dbyt col_box_7287               ; 70C5
        .dbyt col_box_7292               ; 70C7
        .dbyt $FFFF                      ; 70C9
col_list_70CB:
        .dbyt col_box_7287               ; 70CB
        .dbyt $FFFF                      ; 70CD
col_list_70CF:
        .dbyt col_box_727C               ; 70CF
        .dbyt col_box_7287               ; 70D1
        .dbyt $FFFF                      ; 70D3
col_list_70D5:
        .dbyt col_box_727C               ; 70D5
        .dbyt col_box_7292               ; 70D7
        .dbyt $FFFF                      ; 70D9
col_list_70DB:
        .dbyt col_box_727C               ; 70DB
        .dbyt col_box_7287               ; 70DD
        .dbyt col_box_7292               ; 70DF
        .dbyt $FFFF                      ; 70E1
col_list_70E3:
        .dbyt col_box_7287               ; 70E3
        .dbyt $FFFF                      ; 70E5
col_list_70E7:
        .dbyt col_box_727C               ; 70E7
        .dbyt col_box_7287               ; 70E9
        .dbyt $FFFF                      ; 70EB
col_list_70ED:
        .dbyt col_box_72B3               ; 70ED
        .dbyt $FFFF                      ; 70EF
col_list_70F1:
        .dbyt col_box_72B3               ; 70F1
        .dbyt col_box_72A8               ; 70F3
        .dbyt $FFFF                      ; 70F5
col_list_70F7:
        .dbyt col_box_72A8               ; 70F7
        .dbyt col_box_72BE               ; 70F9
        .dbyt col_box_729D               ; 70FB
        .dbyt $FFFF                      ; 70FD
col_list_70FF:
        .dbyt col_box_72BE               ; 70FF
        .dbyt col_box_72C9               ; 7101
        .dbyt $FFFF                      ; 7103
col_list_7105:
        .dbyt col_box_72BE               ; 7105
        .dbyt col_box_72C9               ; 7107
        .dbyt col_box_729D               ; 7109
        .dbyt $FFFF                      ; 710B
col_list_710D:
        .dbyt col_box_72B3               ; 710D
        .dbyt $FFFF                      ; 710F
col_list_7111:
        .dbyt col_box_72B3               ; 7111
        .dbyt col_box_72A8               ; 7113
        .dbyt $FFFF                      ; 7115
col_list_7117:
        .dbyt col_box_72A8               ; 7117
        .dbyt col_box_729D               ; 7119
        .dbyt $FFFF                      ; 711B
col_list_711D:
        .dbyt col_box_72C9               ; 711D
        .dbyt $FFFF                      ; 711F
col_list_7121:
        .dbyt col_box_72C9               ; 7121
        .dbyt col_box_729D               ; 7123
        .dbyt $FFFF                      ; 7125
col_list_7127:
        .dbyt col_box_72DF               ; 7127
        .dbyt $FFFF                      ; 7129
col_list_712B:
        .dbyt col_box_72EA               ; 712B
        .dbyt col_box_72DF               ; 712D
        .dbyt $FFFF                      ; 712F
col_list_7131:
        .dbyt col_box_72EA               ; 7131
        .dbyt $FFFF                      ; 7133
col_list_7135:
        .dbyt col_box_7300               ; 7135
        .dbyt $FFFF                      ; 7137
col_list_7139:
        .dbyt col_box_72D4               ; 7139
        .dbyt col_box_72DF               ; 713B
        .dbyt $FFFF                      ; 713D
col_list_713F:
        .dbyt col_box_72D4               ; 713F
        .dbyt col_box_72DF               ; 7141
        .dbyt col_box_72F5               ; 7143
        .dbyt $FFFF                      ; 7145
col_list_7147:
        .dbyt col_box_72DF               ; 7147
        .dbyt col_box_72F5               ; 7149
        .dbyt $FFFF                      ; 714B
col_list_714D:
        .dbyt col_box_72F5               ; 714D
        .dbyt $FFFF                      ; 714F
col_list_7151:
        .dbyt col_box_72F5               ; 7151
        .dbyt col_box_7300               ; 7153
        .dbyt $FFFF                      ; 7155
col_list_7157:
        .dbyt col_box_7300               ; 7157
        .dbyt $FFFF                      ; 7159
col_list_715B:
        .dbyt col_box_7316               ; 715B
        .dbyt $FFFF                      ; 715D
col_list_715F:
        .dbyt col_box_7316               ; 715F
        .dbyt col_box_730B               ; 7161
        .dbyt $FFFF                      ; 7163
col_list_7165:
        .dbyt col_box_730B               ; 7165
        .dbyt $FFFF                      ; 7167
col_list_7169:
        .dbyt col_box_7321               ; 7169
        .dbyt $FFFF                      ; 716B
col_list_716D:
        .dbyt col_box_734D               ; 716D
        .dbyt $FFFF                      ; 716F
col_list_7171:
        .dbyt col_box_734D               ; 7171
        .dbyt col_box_730B               ; 7173
        .dbyt $FFFF                      ; 7175
col_list_7177:
        .dbyt col_box_730B               ; 7177
        .dbyt $FFFF                      ; 7179
col_list_717B:
        .dbyt col_box_7321               ; 717B
        .dbyt $FFFF                      ; 717D
col_list_717F:
        .dbyt col_box_7342               ; 717F
        .dbyt col_box_734D               ; 7181
        .dbyt $FFFF                      ; 7183
col_list_7185:
        .dbyt col_box_7337               ; 7185
        .dbyt col_box_7342               ; 7187
        .dbyt col_box_734D               ; 7189
        .dbyt col_box_7358               ; 718B
        .dbyt $FFFF                      ; 718D
col_list_718F:
        .dbyt col_box_7337               ; 718F
        .dbyt col_box_734D               ; 7191
        .dbyt col_box_7358               ; 7193
        .dbyt $FFFF                      ; 7195
col_list_7197:
        .dbyt col_box_734D               ; 7197
        .dbyt col_box_7337               ; 7199
        .dbyt $FFFF                      ; 719B
col_list_719D:
        .dbyt col_box_7337               ; 719D
        .dbyt $FFFF                      ; 719F
col_list_71A1:
        .dbyt col_box_732C               ; 71A1
        .dbyt $FFFF                      ; 71A3
col_list_71A5:
        .dbyt col_box_7342               ; 71A5
        .dbyt col_box_7363               ; 71A7
        .dbyt col_box_7384               ; 71A9
        .dbyt $FFFF                      ; 71AB
col_list_71AD:
        .dbyt col_box_7342               ; 71AD
        .dbyt col_box_7363               ; 71AF
        .dbyt col_box_7384               ; 71B1
        .dbyt col_box_7379               ; 71B3
        .dbyt col_box_736E               ; 71B5
        .dbyt $FFFF                      ; 71B7
col_list_71B9:
        .dbyt col_box_7342               ; 71B9
        .dbyt col_box_7363               ; 71BB
        .dbyt col_box_7379               ; 71BD
        .dbyt col_box_736E               ; 71BF
        .dbyt col_box_7337               ; 71C1
        .dbyt $FFFF                      ; 71C3
col_list_71C5:
        .dbyt col_box_7337               ; 71C5
        .dbyt $FFFF                      ; 71C7
col_list_71C9:
        .dbyt col_box_7337               ; 71C9
        .dbyt col_box_732C               ; 71CB
        .dbyt $FFFF                      ; 71CD
col_list_71CF:
        .dbyt col_box_738F               ; 71CF
        .dbyt $FFFF                      ; 71D1
col_list_71D3:
        .dbyt col_box_73B0               ; 71D3
        .dbyt col_box_73C6               ; 71D5
        .dbyt col_box_7363               ; 71D7
        .dbyt col_box_7384               ; 71D9
        .dbyt $FFFF                      ; 71DB
col_list_71DD:
        .dbyt col_box_73B0               ; 71DD
        .dbyt col_box_73C6               ; 71DF
        .dbyt col_box_7363               ; 71E1
        .dbyt col_box_7384               ; 71E3
        .dbyt $FFFF                      ; 71E5
col_list_71E7:
        .dbyt col_box_73B0               ; 71E7
        .dbyt col_box_7363               ; 71E9
        .dbyt col_box_7384               ; 71EB
        .dbyt col_box_7379               ; 71ED
        .dbyt $FFFF                      ; 71EF
col_list_71F1:
        .dbyt col_box_73B0               ; 71F1
        .dbyt col_box_7363               ; 71F3
        .dbyt col_box_7379               ; 71F5
        .dbyt col_box_73A5               ; 71F7
        .dbyt $FFFF                      ; 71F9
col_list_71FB:
        .dbyt col_box_73B0               ; 71FB
        .dbyt col_box_73A5               ; 71FD
        .dbyt $FFFF                      ; 71FF
col_list_7201:
        .dbyt col_box_73A5               ; 7201
        .dbyt $FFFF                      ; 7203
col_list_7205:
        .dbyt col_box_73A5               ; 7205
        .dbyt col_box_739A               ; 7207
        .dbyt $FFFF                      ; 7209
col_list_720B:
        .dbyt col_box_73B0               ; 720B
        .dbyt col_box_73BB               ; 720D
        .dbyt col_box_73C6               ; 720F
        .dbyt $FFFF                      ; 7211
col_list_7213:
        .dbyt col_box_73B0               ; 7213
        .dbyt col_box_73BB               ; 7215
        .dbyt $FFFF                      ; 7217
col_list_7219:
        .dbyt col_box_73B0               ; 7219
        .dbyt col_box_73BB               ; 721B
        .dbyt col_box_73A5               ; 721D
        .dbyt $FFFF                      ; 721F
col_list_7221:
        .dbyt col_box_73A5               ; 7221
        .dbyt col_box_73BB               ; 7223
        .dbyt $FFFF                      ; 7225
col_list_7227:
        .dbyt col_box_73BB               ; 7227
        .dbyt col_box_739A               ; 7229
        .dbyt $FFFF                      ; 722B
col_list_722D:
        .dbyt col_box_73DC               ; 722D
        .dbyt col_box_73D1               ; 722F
        .dbyt $FFFF                      ; 7231
col_list_7233:
        .dbyt col_box_73DC               ; 7233
        .dbyt col_box_73D1               ; 7235
        .dbyt col_box_73C6               ; 7237
        .dbyt $FFFF                      ; 7239
col_list_723B:
        .dbyt col_box_73D1               ; 723B
        .dbyt $FFFF                      ; 723D
col_list_723F:
        .dbyt col_box_73D1               ; 723F
        .dbyt col_box_73C6               ; 7241
        .dbyt $FFFF                      ; 7243
col_box_7245:
        .dbyt $1500,$0000,$00F0          ; 7245  X 1500 Y 0000 height 00F0
        .byte $00,$10,$FF,$80,$10        ; 724B  256 x 16 x 255, upright, type 0
col_box_7250:
        .dbyt $1500,$0000,$00F0          ; 7250  X 1500 Y 0000 height 00F0
        .byte $00,$70,$10,$80,$01        ; 7256  256 x 112 x 16, upright, type 0
col_box_725B:
        .dbyt $14F0,$0050,$0140          ; 725B  X 14F0 Y 0050 height 00F0
        .byte $10,$20,$FF,$00,$08        ; 7261  16 x 32 x 255, slant X-Y, type 0
col_box_7266:
        .dbyt $1500,$0060,$0150          ; 7266  X 1500 Y 0060 height 00F0
        .byte $C0,$10,$FF,$80,$04        ; 726C  192 x 16 x 255, upright, type 0
col_box_7271:
        .dbyt $15D0,$0040,$0130          ; 7271  X 15D0 Y 0040 height 00F0
        .byte $FF,$30,$FF,$40,$06        ; 7277  255 x 48 x 255, slant X+Y, type 0
col_box_727C:
        .dbyt $1600,$0000,$00F0          ; 727C  X 1600 Y 0000 height 00F0
        .byte $00,$10,$FF,$80,$10        ; 7282  256 x 16 x 255, upright, type 0
col_box_7287:
        .dbyt $1600,$0000,$00F0          ; 7287  X 1600 Y 0000 height 00F0
        .byte $00,$50,$10,$80,$01        ; 728D  256 x 80 x 16, upright, type 0
col_box_7292:
        .dbyt $1600,$0040,$0130          ; 7292  X 1600 Y 0040 height 00F0
        .byte $00,$10,$FF,$80,$04        ; 7298  256 x 16 x 255, upright, type 0
col_box_729D:
        .dbyt $1700,$0000,$00F0          ; 729D  X 1700 Y 0000 height 00F0
        .byte $00,$10,$FF,$80,$10        ; 72A3  256 x 16 x 255, upright, type 0
col_box_72A8:
        .dbyt $1700,$0030,$0100          ; 72A8  X 1700 Y 0030 height 00D0
        .byte $00,$40,$30,$80,$01        ; 72AE  256 x 64 x 48, upright, type 0
col_box_72B3:
        .dbyt $1700,$0040,$0130          ; 72B3  X 1700 Y 0040 height 00F0
        .byte $00,$30,$FF,$8D,$0C        ; 72B9  256 x 48 x 255, upright, type D
col_box_72BE:
        .dbyt $16D0,$0000,$00D0          ; 72BE  X 16D0 Y 0000 height 00D0
        .byte $30,$30,$30,$00,$01        ; 72C4  48 x 48 x 48, slant X-Y, type 0
col_box_72C9:
        .dbyt $1700,$FFF0,$00D0          ; 72C9  X 1700 Y FFF0 height 00E0
        .byte $00,$30,$10,$86,$00        ; 72CF  256 x 48 x 16, upright, type 6
col_box_72D4:
        .dbyt $1800,$0060,$0150          ; 72D4  X 1800 Y 0060 height 00F0
        .byte $00,$10,$FF,$80,$04        ; 72DA  256 x 16 x 255, upright, type 0
col_box_72DF:
        .dbyt $1800,$0040,$0130          ; 72DF  X 1800 Y 0040 height 00F0
        .byte $E0,$30,$FF,$8D,$0C        ; 72E5  224 x 48 x 255, upright, type D
col_box_72EA:
        .dbyt $1800,$0030,$0100          ; 72EA  X 1800 Y 0030 height 00D0
        .byte $80,$40,$30,$80,$01        ; 72F0  128 x 64 x 48, upright, type 0
col_box_72F5:
        .dbyt $1840,$0030,$0100          ; 72F5  X 1840 Y 0030 height 00D0
        .byte $B0,$40,$30,$00,$01        ; 72FB  176 x 64 x 48, slant X-Y, type 0
col_box_7300:
        .dbyt $1800,$0010,$00F0          ; 7300  X 1800 Y 0010 height 00E0
        .byte $00,$30,$10,$86,$00        ; 7306  256 x 48 x 16, upright, type 6
col_box_730B:
        .dbyt $1900,$0040,$0100          ; 730B  X 1900 Y 0040 height 00C0
        .byte $00,$30,$40,$80,$01        ; 7311  256 x 48 x 64, upright, type 0
col_box_7316:
        .dbyt $1900,$0060,$0150          ; 7316  X 1900 Y 0060 height 00F0
        .byte $00,$10,$FF,$80,$04        ; 731C  256 x 16 x 255, upright, type 0
col_box_7321:
        .dbyt $1900,$0010,$00F0          ; 7321  X 1900 Y 0010 height 00E0
        .byte $00,$30,$10,$86,$00        ; 7327  256 x 48 x 16, upright, type 6
col_box_732C:
        .dbyt $1A00,$0010,$00F0          ; 732C  X 1A00 Y 0010 height 00E0
        .byte $00,$30,$10,$86,$00        ; 7332  256 x 48 x 16, upright, type 6
col_box_7337:
        .dbyt $1A00,$0040,$0100          ; 7337  X 1A00 Y 0040 height 00C0
        .byte $00,$80,$40,$80,$01        ; 733D  256 x 128 x 64, upright, type 0
col_box_7342:
        .dbyt $1A40,$00B0,$0190          ; 7342  X 1A40 Y 00B0 height 00E0
        .byte $80,$30,$FF,$80,$04        ; 7348  128 x 48 x 255, upright, type 0
col_box_734D:
        .dbyt $1910,$0060,$0150          ; 734D  X 1910 Y 0060 height 00F0
        .byte $F0,$60,$FF,$00,$0C        ; 7353  240 x 96 x 255, slant X-Y, type 0
col_box_7358:
        .dbyt $1A20,$0080,$0140          ; 7358  X 1A20 Y 0080 height 00C0
        .byte $20,$30,$41,$07,$00        ; 735E  32 x 48 x 65, slant X-Y, type 7
col_box_7363:
        .dbyt $1AF0,$00B0,$0190          ; 7363  X 1AF0 Y 00B0 height 00E0
        .byte $80,$10,$FF,$80,$14        ; 7369  128 x 16 x 255, upright, type 0
col_box_736E:
        .dbyt $1AC0,$00B0,$0180          ; 736E  X 1AC0 Y 00B0 height 00D0
        .byte $30,$10,$30,$80,$04        ; 7374  48 x 16 x 48, upright, type 0
col_box_7379:
        .dbyt $1AC0,$00B0,$0180          ; 7379  X 1AC0 Y 00B0 height 00D0
        .byte $A0,$30,$20,$80,$01        ; 737F  160 x 48 x 32, upright, type 0
col_box_7384:
        .dbyt $1AC0,$00D0,$0180          ; 7384  X 1AC0 Y 00D0 height 00B0
        .byte $B0,$10,$FF,$80,$04        ; 738A  176 x 16 x 255, upright, type 0
col_box_738F:
        .dbyt $1A00,$00D0,$01F0          ; 738F  X 1A00 Y 00D0 height 0120
        .byte $00,$10,$FF,$80,$04        ; 7395  256 x 16 x 255, upright, type 0
col_box_739A:
        .dbyt $1B00,$0010,$00F0          ; 739A  X 1B00 Y 0010 height 00E0
        .byte $C0,$30,$10,$86,$00        ; 73A0  192 x 48 x 16, upright, type 6
col_box_73A5:
        .dbyt $1B00,$0040,$0100          ; 73A5  X 1B00 Y 0040 height 00C0
        .byte $C0,$80,$40,$80,$05        ; 73AB  192 x 128 x 64, upright, type 0
col_box_73B0:
        .dbyt $1BC0,$0050,$0140          ; 73B0  X 1BC0 Y 0050 height 00F0
        .byte $10,$70,$FF,$40,$02        ; 73B6  16 x 112 x 255, slant X+Y, type 0
col_box_73BB:
        .dbyt $1BB0,$0010,$00F0          ; 73BB  X 1BB0 Y 0010 height 00E0
        .byte $50,$60,$FF,$80,$02        ; 73C1  80 x 96 x 255, upright, type 0
col_box_73C6:
        .dbyt $1B80,$0088,$01D8          ; 73C6  X 1B80 Y 0088 height 0150
        .byte $FF,$18,$10,$40,$01        ; 73CC  255 x 24 x 16, slant X+Y, type 0
col_box_73D1:
        .dbyt $1B40,$00A0,$01F0          ; 73D1  X 1B40 Y 00A0 height 0150
        .byte $FF,$20,$FF,$40,$06        ; 73D7  255 x 32 x 255, slant X+Y, type 0
col_box_73DC:
        .dbyt $1B00,$00B0,$0200          ; 73DC  X 1B00 Y 00B0 height 0150
        .byte $40,$10,$FF,$80,$04        ; 73E2  64 x 16 x 255, upright, type 0

; Leftover of an older build up to $77FF: not executed and not read
        .byte $E7,$F3,$6F,$E9,$73,$F3,$6F,$E9,$73,$FB,$6F,$E9,$01,$01,$77,$D5 ; 73E7
        .byte $78,$81,$74,$03,$00,$00,$77,$D5,$78,$49,$6F,$F1,$FF,$03,$00,$01 ; 73F7
        .byte $01,$FD,$74,$15,$6F,$E9,$74,$15,$6F,$E9,$74,$15,$6F,$E9,$00,$00 ; 7407
        .byte $77,$A1,$78,$49,$6F,$F1,$74,$29,$6F,$E9,$74,$29,$6F,$E9,$74,$29 ; 7417
        .byte $6F,$E9,$00,$00,$77,$D1,$78,$49,$6F,$F1,$74,$3D,$6F,$E9,$74,$3D ; 7427
        .byte $6F,$E9,$74,$3D,$6F,$E9,$00,$00,$77,$A5,$78,$49,$6F,$F1,$74,$51 ; 7437
        .byte $6F,$E9,$74,$51,$6F,$E9,$74,$51,$6F,$E9,$00,$00,$77,$D9,$78,$49 ; 7447
        .byte $6F,$F1,$6F,$E9,$6F,$E9,$74,$65,$6F,$E9,$6F,$E9,$6F,$E9,$00,$00 ; 7457
        .byte $77,$FD,$78,$49,$6F,$F1,$6F,$E9,$6F,$E9,$6F,$E9,$74,$79,$6F,$E9 ; 7467
        .byte $6F,$E9,$00,$00,$78,$11,$78,$49,$6F,$F1,$74,$8D,$6F,$E9,$74,$8D ; 7477
        .byte $74,$95,$6F,$E9,$6F,$E9,$00,$00,$77,$B5,$78,$49,$6F,$F1,$00,$00 ; 7487
        .byte $78,$11,$78,$49,$6F,$F1,$74,$A9,$6F,$E9,$74,$A9,$74,$B1,$6F,$E9 ; 7497
        .byte $6F,$E9,$01,$03,$77,$B5,$78,$71,$74,$B9,$00,$00,$78,$11,$78,$49 ; 74A7
        .byte $6F,$F1,$FF,$01,$00,$01,$01,$FD,$74,$CB,$6F,$E9,$74,$CB,$6F,$E9 ; 74B7
        .byte $6F,$E9,$6F,$E9,$00,$00,$77,$D1,$78,$49,$6F,$F1,$74,$DF,$6F,$E9 ; 74C7
        .byte $74,$DF,$6F,$E9,$6F,$E9,$6F,$E9,$00,$00,$77,$F1,$78,$49,$6F,$F1 ; 74D7
        .byte $74,$F3,$6F,$E9,$74,$FB,$6F,$E9,$6F,$E9,$6F,$E9,$01,$04,$77,$F5 ; 74E7
        .byte $78,$75,$75,$09,$01,$04,$77,$F5,$78,$75,$75,$03,$FF,$01,$00,$01 ; 74F7
        .byte $01,$FD,$FF,$01,$00,$01,$01,$FD,$75,$1B,$6F,$E9,$75,$1B,$6F,$E9 ; 7507
        .byte $6F,$E9,$6F,$E9,$00,$00,$77,$D5,$78,$49,$6F,$F1,$75,$2F,$6F,$E9 ; 7517
        .byte $75,$2F,$6F,$E9,$75,$2F,$6F,$E9,$00,$00,$77,$E9,$78,$49,$6F,$F1 ; 7527
        .byte $75,$43,$6F,$E9,$75,$43,$75,$4B,$75,$43,$6F,$E9,$00,$00,$77,$A1 ; 7537
        .byte $78,$49,$6F,$F1,$00,$00,$78,$09,$78,$49,$6F,$F1,$75,$5F,$6F,$E9 ; 7547
        .byte $75,$5F,$75,$67,$75,$5F,$6F,$E9,$00,$00,$77,$A1,$78,$49,$6F,$F1 ; 7557
        .byte $00,$00,$77,$F9,$78,$49,$6F,$F1,$75,$7B,$6F,$E9,$75,$7B,$6F,$E9 ; 7567
        .byte $75,$7B,$6F,$E9,$01,$05,$77,$C5,$78,$79,$75,$83,$03,$59,$01,$01 ; 7577
        .byte $FC,$00,$08,$59,$01,$01,$FC,$00,$09,$59,$01,$01,$FC,$00,$22,$59 ; 7587
        .byte $01,$01,$FC,$00,$23,$59,$01,$01,$FC,$00,$03,$5B,$01,$01,$FC,$00 ; 7597
        .byte $08,$5B,$01,$01,$FC,$00,$09,$5B,$01,$01,$FC,$00,$22,$5B,$01,$01 ; 75A7
        .byte $FC,$00,$23,$5B,$01,$01,$FC,$00,$FF,$01,$00,$01,$01,$FD,$75,$D1 ; 75B7
        .byte $6F,$E9,$75,$D1,$75,$D9,$75,$D1,$6F,$E9,$00,$00,$77,$A1,$78,$49 ; 75C7
        .byte $6F,$F1,$01,$01,$78,$01,$78,$8D,$75,$E1,$FF,$01,$00,$01,$01,$FD ; 75D7
        .byte $75,$F3,$6F,$E9,$75,$F3,$75,$FB,$75,$F3,$6F,$E9,$00,$00,$77,$E1 ; 75E7
        .byte $78,$49,$6F,$F1,$00,$00,$78,$15,$78,$49,$6F,$F1,$76,$0F,$6F,$E9 ; 75F7
        .byte $76,$0F,$76,$17,$76,$0F,$6F,$E9,$00,$00,$77,$E5,$78,$49,$6F,$F1 ; 7607
        .byte $00,$00,$78,$19,$78,$49,$6F,$F1,$76,$2B,$6F,$E9,$76,$2B,$76,$33 ; 7617
        .byte $76,$2B,$6F,$E9,$00,$00,$77,$C5,$78,$49,$6F,$F1,$00,$00,$78,$25 ; 7627
        .byte $78,$49,$6F,$F1,$76,$47,$6F,$E9,$76,$47,$76,$4F,$76,$47,$6F,$E9 ; 7637
        .byte $00,$00,$77,$D5,$78,$49,$6F,$F1,$00,$00,$78,$1D,$78,$49,$6F,$F1 ; 7647
        .byte $76,$63,$6F,$E9,$76,$63,$76,$4F,$76,$63,$6F,$E9,$00,$00,$77,$D5 ; 7657
        .byte $78,$49,$6F,$F1,$76,$77,$6F,$E9,$76,$77,$76,$4F,$76,$77,$6F,$E9 ; 7667
        .byte $00,$00,$77,$D5,$78,$49,$6F,$F1,$76,$8B,$6F,$E9,$76,$8B,$76,$4F ; 7677
        .byte $76,$8B,$6F,$E9,$00,$00,$77,$D5,$78,$49,$6F,$F1,$76,$9F,$6F,$E9 ; 7687
        .byte $76,$9F,$76,$4F,$76,$9F,$6F,$E9,$00,$00,$77,$D5,$78,$49,$6F,$F1 ; 7697
        .byte $76,$B3,$6F,$E9,$76,$B3,$76,$4F,$76,$B3,$6F,$E9,$00,$00,$77,$D5 ; 76A7
        .byte $78,$49,$6F,$F1,$76,$C7,$6F,$E9,$76,$C7,$76,$4F,$76,$C7,$6F,$E9 ; 76B7
        .byte $00,$00,$77,$D5,$78,$49,$6F,$F1,$76,$DB,$6F,$E9,$76,$DB,$76,$4F ; 76C7
        .byte $76,$DB,$6F,$E9,$00,$00,$77,$D5,$78,$49,$6F,$F1,$76,$EF,$6F,$E9 ; 76D7
        .byte $76,$EF,$76,$4F,$76,$EF,$6F,$E9,$00,$00,$77,$B9,$78,$49,$6F,$F1 ; 76E7
        .byte $77,$3B,$6F,$E9,$77,$3B,$6F,$E9,$77,$3B,$6F,$E9,$00,$00,$77,$95 ; 76F7
        .byte $78,$49,$6F,$F1,$6F,$E9,$6F,$E9,$6F,$E9,$6F,$E9,$6F,$E9,$6F,$E9 ; 7707
        .byte $6F,$E9,$6F,$E9,$6F,$E9,$6F,$E9,$6F,$E9,$6F,$E9,$6F,$E9,$6F,$E9 ; 7717
        .byte $6F,$E9,$6F,$E9,$6F,$E9,$6F,$E9,$77,$3B,$6F,$E9,$77,$3B,$6F,$E9 ; 7727
        .byte $77,$3B,$6F,$E9,$00,$00,$77,$BD,$78,$49,$6F,$F1,$77,$3B,$6F,$E9 ; 7737
        .byte $77,$3B,$6F,$E9,$77,$3B,$6F,$E9,$77,$3B,$6F,$E9,$77,$3B,$6F,$E9 ; 7747
        .byte $77,$3B,$6F,$E9,$77,$3B,$6F,$E9,$77,$3B,$6F,$E9,$77,$3B,$6F,$E9 ; 7757
        .byte $6F,$E9,$6F,$E9,$77,$73,$6F,$E9,$77,$73,$6F,$E9,$01,$04,$77,$BD ; 7767
        .byte $78,$49,$6F,$F1,$6F,$E9,$6F,$E9,$77,$87,$6F,$E9,$77,$87,$6F,$E9 ; 7777
        .byte $01,$04,$77,$BD,$78,$7D,$77,$8F,$FF,$03,$00,$03,$01,$FD,$00,$00 ; 7787
        .byte $00,$00,$08,$00,$20,$0C,$00,$10,$0C,$38,$00,$00,$0C,$38,$00,$00 ; 7797
        .byte $08,$38,$00,$10,$0C,$28,$00,$10,$10,$28,$00,$00,$08,$38,$00,$20 ; 77A7
        .byte $10,$10,$00,$10,$10,$20,$00,$00,$08,$38,$FC,$00,$0C,$38,$FC,$00 ; 77B7
        .byte $08,$38,$F8,$00,$28,$38,$F8,$10,$10,$18,$F8,$00,$08,$38,$F8,$00 ; 77C7
        .byte $10,$38,$FA,$08,$0A,$2A,$F8,$18,$0C,$20,$F8,$00,$10,$20,$F8,$00 ; 77D7
        .byte $10,$30,$F8,$08,$10,$18,$F0,$10,$10,$18,$F0,$00,$10,$38,$F0,$18 ; 77E7
        .byte $10,$20,$04,$10,$10,$30,$00,$00,$10 ; 77F7

; 6809 code 7800-7886, not run: b4_fade_update, b4_intro_palette, b4_intro_palette_2, b4_bg_anim_update, fade_update (code5/bank4.asm), fade_tick
; (code5/bank4.asm)
        .byte $7E,$78,$0C,$7E,$7B,$BE,$7E,$7B,$BE,$7E,$7D,$9D,$B6,$0B,$03,$85
        .byte $80,$2A,$1C,$B6,$0B,$11,$85,$01,$26,$15,$85,$80,$26,$0E,$7F,$0B
        .byte $12,$7F,$0B,$13,$B6,$0B,$11,$8A,$80,$B7,$0B,$11,$BD,$78,$30,$39
        .byte $7C,$0B,$12,$B6,$0B,$12,$81,$20,$26,$4C,$7F,$0B,$12,$7C,$0B,$13
        .byte $B6,$0B,$13,$81,$06,$25,$12,$B6,$0B,$11,$8A,$01,$B7,$0B,$11,$B6
        .byte $0B,$03,$8A,$40,$B7,$0B,$03,$20,$2D,$8E,$78,$92,$F6,$0B,$13,$58
        .byte $AE,$85,$10,$8E,$78,$87,$A6,$A0,$97,$00,$EC,$A1,$34,$20,$1F,$02
        .byte $86,$10,$97,$01,$EC,$81,$E7,$A9,$02,$00,$A7,$A0,$0A,$01,$26,$F4
        .byte $35,$20,$0A,$00,$26,$E4,$39

; number of rows, then their palette addresses ($1100 = background row 0, $10 per row)
fade_rows:
        .byte $05                        ; 7887
        .dbyt $1100,$1120,$1150,$1160,$1170 ; 7888

; colour sets for steps 0-5: 5 rows of 16 colours, 2 bytes per colour: green * 16 + red, blue. Step 0 is not used: the step is
; counted up before the first load
fade_sets:
        .dbyt fade_set_1                 ; 7892
        .dbyt fade_set_1                 ; 7894
        .dbyt fade_set_2                 ; 7896
        .dbyt fade_set_3                 ; 7898
        .dbyt fade_set_4                 ; 789A
        .dbyt fade_set_5                 ; 789C

; step 1 = 1/6 darker than the normal colours; per row the 16 colours of rows 0, 2, 5, 6, 7
fade_set_1:
        .byte $00,$00,$00,$00,$AC,$06,$8B,$04,$6A,$03,$58,$02,$47,$02,$36,$02 ; 789E
        .byte $25,$01,$14,$00,$13,$00,$02,$00,$01,$00,$BB,$0C,$55,$06,$88,$09 ; 78AE
        .byte $00,$00,$00,$00,$11,$00,$22,$01,$33,$02,$44,$03,$55,$04,$66,$05 ; 78BE
        .byte $77,$06,$88,$07,$BB,$0A,$99,$08,$BB,$0D,$DB,$0D,$09,$02,$4D,$06 ; 78CE
        .byte $00,$00,$06,$00,$07,$00,$08,$00,$09,$00,$0A,$00,$0B,$00,$8B,$04 ; 78DE
        .byte $6A,$03,$58,$02,$47,$02,$36,$02,$25,$01,$14,$00,$13,$00,$01,$00 ; 78EE
        .byte $00,$00,$00,$00,$DD,$0B,$DD,$01,$9C,$00,$6B,$02,$79,$03,$69,$03 ; 78FE
        .byte $57,$03,$46,$02,$35,$01,$24,$01,$13,$00,$01,$00,$DD,$07,$0D,$00 ; 790E
        .byte $00,$00,$00,$00,$DD,$0B,$DD,$01,$9C,$00,$6B,$02,$79,$03,$D6,$0C ; 791E
        .byte $57,$03,$46,$02,$35,$01,$24,$01,$13,$00,$01,$00,$DD,$07,$0D,$00 ; 792E
fade_set_2:
        .byte $00,$00,$00,$00,$8A,$03,$69,$02,$48,$01,$36,$00,$25,$00,$14,$00 ; 793E
        .byte $03,$00,$02,$00,$01,$00,$00,$00,$00,$00,$99,$0A,$33,$04,$66,$07 ; 794E
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$11,$00,$22,$01,$33,$02,$44,$03 ; 795E
        .byte $55,$04,$66,$05,$99,$08,$77,$06,$99,$0B,$B9,$0B,$07,$00,$2B,$04 ; 796E
        .byte $00,$00,$04,$00,$05,$00,$06,$00,$07,$00,$08,$00,$09,$00,$69,$02 ; 797E
        .byte $48,$01,$36,$00,$25,$00,$14,$00,$03,$00,$02,$00,$01,$00,$00,$00 ; 798E
        .byte $00,$00,$00,$00,$BB,$09,$BB,$00,$7A,$00,$49,$00,$57,$01,$47,$01 ; 799E
        .byte $35,$01,$24,$00,$13,$00,$02,$00,$01,$00,$00,$00,$BB,$05,$0B,$00 ; 79AE
        .byte $00,$00,$00,$00,$BB,$09,$BB,$00,$7A,$00,$49,$00,$57,$01,$B4,$0A ; 79BE
        .byte $35,$01,$24,$00,$13,$00,$02,$00,$01,$00,$00,$00,$BB,$05,$0B,$00 ; 79CE
fade_set_3:
        .byte $00,$00,$00,$00,$68,$01,$47,$00,$26,$00,$14,$00,$03,$00,$02,$00 ; 79DE
        .byte $01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$77,$08,$11,$02,$44,$05 ; 79EE
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$11,$00,$22,$01 ; 79FE
        .byte $33,$02,$44,$03,$77,$06,$55,$04,$77,$09,$97,$09,$05,$00,$09,$02 ; 7A0E
        .byte $00,$00,$02,$00,$03,$00,$04,$00,$05,$00,$06,$00,$07,$00,$47,$00 ; 7A1E
        .byte $26,$00,$14,$00,$03,$00,$02,$00,$01,$00,$00,$00,$00,$00,$00,$00 ; 7A2E
        .byte $00,$00,$00,$00,$99,$07,$99,$00,$58,$00,$27,$00,$35,$00,$25,$00 ; 7A3E
        .byte $13,$00,$02,$00,$01,$00,$00,$00,$00,$00,$00,$00,$99,$03,$09,$00 ; 7A4E
        .byte $00,$00,$00,$00,$99,$07,$99,$00,$58,$00,$27,$00,$35,$00,$92,$08 ; 7A5E
        .byte $13,$00,$02,$00,$01,$00,$00,$00,$00,$00,$00,$00,$99,$03,$09,$00 ; 7A6E
fade_set_4:
        .byte $00,$00,$00,$00,$46,$00,$25,$00,$04,$00,$02,$00,$01,$00,$00,$00 ; 7A7E
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$55,$06,$00,$00,$22,$03 ; 7A8E
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7A9E
        .byte $11,$00,$22,$01,$55,$04,$33,$02,$55,$07,$75,$07,$03,$00,$07,$00 ; 7AAE
        .byte $00,$00,$00,$00,$01,$00,$02,$00,$03,$00,$04,$00,$05,$00,$25,$00 ; 7ABE
        .byte $04,$00,$02,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7ACE
        .byte $00,$00,$00,$00,$77,$05,$77,$00,$36,$00,$05,$00,$13,$00,$03,$00 ; 7ADE
        .byte $01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$77,$01,$07,$00 ; 7AEE
        .byte $00,$00,$00,$00,$77,$05,$77,$00,$36,$00,$05,$00,$13,$00,$70,$06 ; 7AFE
        .byte $01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$77,$01,$07,$00 ; 7B0E
fade_set_5:
        .byte $00,$00,$00,$00,$24,$00,$03,$00,$02,$00,$00,$00,$00,$00,$00,$00 ; 7B1E
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$33,$04,$00,$00,$00,$01 ; 7B2E
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7B3E
        .byte $00,$00,$00,$00,$33,$02,$11,$00,$33,$05,$53,$05,$01,$00,$05,$00 ; 7B4E
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$01,$00,$02,$00,$03,$00,$03,$00 ; 7B5E
        .byte $02,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7B6E
        .byte $00,$00,$00,$00,$55,$03,$55,$00,$14,$00,$03,$00,$01,$00,$50,$04 ; 7B7E
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$55,$00,$05,$00 ; 7B8E
        .byte $00,$00,$00,$00,$55,$03,$55,$00,$14,$00,$03,$00,$01,$00,$50,$04 ; 7B9E
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$55,$00,$05,$00 ; 7BAE

; 6809 code 7BBE-7C04, not run: intro_palette_load (code5/bank4.asm)
        .byte $8E,$7C,$05,$F6,$0A,$F8,$58,$AE,$85,$10,$8E,$10,$10,$EC,$81,$E7
        .byte $A9,$02,$00,$58,$49,$58,$49,$58,$49,$58,$49,$A7,$A0,$10,$8C,$10
        .byte $20,$26,$EA,$8E,$7C,$11,$F6,$0A,$F8,$58,$AE,$85,$10,$8E,$10,$70
        .byte $EC,$81,$E7,$A9,$02,$00,$58,$49,$58,$49,$58,$49,$58,$49,$A7,$A0
        .byte $10,$8C,$10,$80,$26,$EA,$39

intro_pal_row1:
        .dbyt intro_pal_0                ; 7C05
        .dbyt intro_pal_1                ; 7C07
        .dbyt intro_pal_2                ; 7C09
        .dbyt intro_pal_3                ; 7C0B
        .dbyt intro_pal_4                ; 7C0D
        .dbyt intro_pal_5                ; 7C0F

; colours of row 7: the same six rows as above
intro_pal_row7:
        .dbyt intro_pal_0                ; 7C11
        .dbyt intro_pal_1                ; 7C13
        .dbyt intro_pal_2                ; 7C15
        .dbyt intro_pal_3                ; 7C17
        .dbyt intro_pal_4                ; 7C19
        .dbyt intro_pal_5                ; 7C1B

; 16 colours as words 0GRB, one row per step: dark brown in step 0 to the full yellow and white of the title in step 5
intro_pal_0:
        .dbyt $0341,$0442,$0443,$0000,$0000,$0000,$0000,$0000 ; 7C1D
        .dbyt $0000,$0000,$0010,$0010,$0110,$0130,$0240,$0000 ; 7C2D
intro_pal_1:
        .dbyt $0000,$0553,$0553,$0553,$0000,$0000,$0000,$0000 ; 7C3D
        .dbyt $0100,$0010,$0020,$0020,$0120,$0240,$0351,$0000 ; 7C4D
intro_pal_2:
        .dbyt $0000,$0775,$0775,$0775,$0000,$0000,$0000,$0010 ; 7C5D
        .dbyt $0010,$0020,$0130,$0130,$0230,$0351,$0462,$0000 ; 7C6D
intro_pal_3:
        .dbyt $0000,$0998,$0998,$0998,$0000,$0010,$0010,$0120 ; 7C7D
        .dbyt $0120,$0130,$0241,$0241,$0351,$0462,$0572,$0000 ; 7C8D
intro_pal_4:
        .dbyt $0000,$0BB7,$0BB9,$0CCA,$0010,$0120,$0120,$0130 ; 7C9D
        .dbyt $0241,$0251,$0362,$0362,$0583,$0794,$09B4,$0000 ; 7CAD
intro_pal_5:
        .dbyt $0000,$0EFA,$0FFD,$0FFF,$0130,$0241,$0352,$0362 ; 7CBD
        .dbyt $0473,$0584,$0694,$07A4,$08C5,$0AD6,$0CE8,$0000 ; 7CCD

; Six more rows in the same format, violet to pink; no reference in the program. Same order as intro_pal_0 to 5, so probably the
; first colours of row 7
intro_pal_unused:
        .dbyt $0000,$0212,$0222,$0222,$0000,$0000,$0000,$0000 ; 7CDD
        .dbyt $0000,$0102,$0102,$0213,$0213,$0000,$0112,$0000 ; 7CED
        .dbyt $0000,$0435,$0445,$0445,$0000,$0000,$0000,$0000 ; 7CFD
        .dbyt $0102,$0213,$0213,$0324,$0324,$0112,$0324,$0000 ; 7D0D
        .dbyt $0000,$0546,$0667,$0667,$0102,$0102,$0102,$0102 ; 7D1D
        .dbyt $0213,$0324,$0324,$0435,$0435,$0435,$0435,$0000 ; 7D2D
        .dbyt $0000,$0768,$099A,$099A,$0213,$0213,$0213,$0213 ; 7D3D
        .dbyt $0324,$0435,$0435,$0546,$0546,$0546,$0657,$0000 ; 7D4D
        .dbyt $0000,$098A,$0CCD,$0CCD,$0324,$0324,$0324,$0324 ; 7D5D
        .dbyt $0435,$0546,$0546,$0657,$0768,$0768,$0879,$0000 ; 7D6D
        .dbyt $0000,$0CBD,$0FEF,$0FFF,$0324,$0914,$0324,$0435 ; 7D7D
        .dbyt $0546,$0657,$0768,$0879,$098A,$0A9B,$0BAC,$0CBD ; 7D8D

; 6809 code 7D9D-7EA4, not run: bg_anim_update (code0/bank4.asm), bg_anim_init (code0/bank4.asm), bg_anim_visible (code0/bank4.asm), bg_anim_step
; (code0/bank4.asm), bg_anim_draw (code4/bank4.asm)
        .byte $BD,$7D,$AF,$B6,$0A,$BC,$2A,$09,$BD,$7D,$E3,$BD,$7E,$14,$BD,$7E
        .byte $3B,$39,$DC,$3C,$10,$83,$15,$00,$25,$2B,$B6,$0A,$BC,$2B,$26,$8E
        .byte $0A,$BD,$10,$8E,$7E,$A5,$86,$80,$A7,$84,$EC,$A1,$ED,$01,$EC,$A1
        .byte $ED,$03,$86,$20,$A7,$07,$30,$08,$8C,$0A,$CD,$26,$E9,$B6,$0A,$BC
        .byte $8A,$80,$B7,$0A,$BC,$39,$8E,$0A,$BD,$A6,$84,$84,$9F,$A7,$84,$EC
        .byte $01,$93,$3C,$10,$83,$01,$00,$22,$06,$A6,$84,$8A,$40,$A7,$84,$4F
        .byte $E6,$07,$E3,$01,$10,$93,$3C,$25,$06,$A6,$84,$8A,$20,$A7,$84,$30
        .byte $08,$8C,$0A,$CD,$26,$D3,$39,$8E,$0A,$BD,$A6,$84,$88,$60,$84,$60
        .byte $26,$14,$6C,$05,$A6,$05,$81,$05,$26,$0C,$6F,$05,$6C,$06,$A6,$06
        .byte $81,$04,$26,$02,$6F,$06,$30,$08,$8C,$0A,$CD,$26,$DD,$39,$32,$78
        .byte $96,$51,$84,$01,$26,$5F,$8E,$0A,$BD,$A6,$84,$85,$40,$27,$4F,$0F
        .byte $00,$10,$8E,$7E,$AD,$A6,$06,$48,$10,$AE,$A6,$10,$AF,$66,$10,$8E
        .byte $7E,$D9,$D6,$00,$58,$EC,$A5,$A7,$61,$E7,$63,$6F,$E4,$6F,$62,$EC
        .byte $01,$E3,$E4,$ED,$E4,$EC,$03,$E3,$62,$ED,$62,$9F,$01,$AE,$E4,$10
        .byte $AE,$62,$BD,$FE,$30,$ED,$64,$9E,$01,$10,$AE,$66,$EC,$A1,$10,$AF
        .byte $66,$10,$AE,$64,$ED,$A4,$0C,$00,$D6,$00,$C1,$06,$26,$C0,$30,$08
        .byte $8C,$0A,$CD,$26,$A4,$32,$68,$39

; X, Y of the two fires in the niches
bg_anim_pos:
        .dbyt $1600,$01B0                ; 7EA5  left niche
        .dbyt $16F0,$01B0                ; 7EA9  right niche

; tile list per step: to and fro
bg_anim_steps:
        .dbyt bg_anim_tiles_0            ; 7EAD
        .dbyt bg_anim_tiles_1            ; 7EAF
        .dbyt bg_anim_tiles_2            ; 7EB1
        .dbyt bg_anim_tiles_1            ; 7EB3

; tile words in video RAM format, 2 x 3 from the top left
bg_anim_tiles_0:
        .dbyt $1447,$1448,$144D,$144E,$1453,$1454 ; 7EB5
bg_anim_tiles_1:
        .dbyt $1449,$144A,$144F,$1450,$1455,$1456 ; 7EC1
bg_anim_tiles_2:
        .dbyt $144B,$144C,$1451,$1452,$1457,$1458 ; 7ECD

; X and Y offset of the 6 tiles, top row first (Y counts upwards)
bg_anim_offsets:
        .byte $00,$20                    ; 7ED9
        .byte $10,$20                    ; 7EDB
        .byte $00,$10                    ; 7EDD
        .byte $10,$10                    ; 7EDF
        .byte $00,$00                    ; 7EE1
        .byte $10,$00                    ; 7EE3

; Leftover data, no reference found: 6 byte boxes and a pointer table for $7E6F-$7FD5 that does not fit this build
        .byte $E5,$ED,$FA,$FC,$00,$0C,$08,$06,$F1,$F1,$F1,$1E,$1E,$1E,$7E,$6F ; 7EE5
        .byte $7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F ; 7EF5
        .byte $7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F ; 7F05
        .byte $7F,$25,$7F,$25,$7F,$25,$7F,$25,$7F,$25,$7E,$6F,$7E,$6F,$7E,$6F ; 7F15
        .byte $FA,$FA,$FE,$0C,$0C,$08,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F ; 7F25
        .byte $7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7F,$4B,$7E,$6F,$7E,$6F ; 7F35
        .byte $7E,$6F,$7E,$6F,$7E,$6F,$F4,$FC,$00,$18,$08,$08,$7E,$6F,$7F,$57 ; 7F45
        .byte $7E,$6F,$90,$F0,$B0,$18,$18,$10,$7E,$6F,$7E,$6F,$7F,$6B,$7F,$71 ; 7F55
        .byte $7F,$77,$7F,$7D,$7F,$83,$10,$F8,$DB,$14,$0C,$25,$14,$F0,$DB,$14 ; 7F65
        .byte $14,$25,$18,$E8,$DB,$14,$1C,$25,$1C,$E0,$DB,$14,$24,$25,$20,$D8 ; 7F75
        .byte $DB,$14,$2C,$25,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F ; 7F85
        .byte $7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F ; 7F95
        .byte $7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7F,$BD,$7E,$6F,$7E,$6F ; 7FA5
        .byte $7F,$B7,$F4,$FC,$00,$18,$08,$08,$F6,$FD,$00,$0F,$05,$16,$7F,$D5 ; 7FB5
        .byte $7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F ; 7FC5
        .byte $FC,$FC,$FC,$08,$08,$08,$DB,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7FD5
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7FE5
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7FF5
