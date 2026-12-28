; data_stage_maps - bank 15, switched to $C000 while a stage is drawn, starts at $C000
        .segment "MAPS"

; Entry n+1 = end address of stage n's map (entry n = its start); draw_map_column and task_draw_stage read the end
; entry and copy bytes backwards with ,-U.
stage_map_end_tbl:
        .dbyt stage0_map                     ; C000
        .dbyt stage1_map                     ; C002
        .dbyt stage2_map                     ; C004
        .dbyt stage3_map                     ; C006
        .dbyt stage4_map                     ; C008
        .dbyt stage_overlay_tbl              ; C00A

; ---- stage maps: 5 stages x 42 columns x 27 tile codes (1134 bytes per stage) ----
; A column is 27 consecutive bytes and fills 27 consecutive video RAM bytes (tilemap columns 5-31).
; Column j (0..41) starts at map + 27*j and uses overlay list j of the stage (stage_overlay_tbl).
; Colour comes from stage_tile_attr_tbl.
stage0_map:
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; C00C
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; C027
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; C042
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; C05D
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$F3,$D3,$C3,$FF,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF ; C078
        .byte $FF,$FF,$FF,$A3,$C0,$FF,$FF,$FF,$FF,$FF,$80,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF,$A3,$FF,$FF,$FF,$F3,$D3,$C3,$FF ; C093
        .byte $FF,$FF,$FF,$A3,$B0,$A0,$A0,$A0,$A0,$A0,$90,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$95,$85,$FF,$FF,$FF,$F2,$E3,$C2,$FF ; C0AE
        .byte $FF,$FF,$FF,$A3,$B0,$A0,$A0,$A0,$A0,$A0,$90,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; C0C9
        .byte $FF,$FF,$FF,$A3,$C0,$FF,$FF,$FF,$FF,$FF,$80,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; C0E4
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; C0FF
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; C11A
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$95,$85,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; C135
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; C150
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$F3,$D3,$C3,$FF,$A3,$B1,$A1,$91,$81,$FF,$FF,$FF ; C16B
        .byte $FF,$FF,$FF,$A3,$B3,$93,$93,$83,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF,$A3,$B2,$A2,$92,$82,$FF,$FF,$FF ; C186
        .byte $FF,$FF,$FF,$A3,$B4,$A4,$94,$84,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF,$A3,$FF,$FF,$D0,$FF,$FF,$FF,$FF ; C1A1
        .byte $FF,$FF,$FF,$A3,$B3,$93,$93,$83,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$F3,$D3,$C3,$FF,$A3,$F1,$E1,$D1,$C1,$FF,$FF,$FF ; C1BC
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF,$A3,$FF,$E2,$D2,$FF,$FF,$FF,$FF ; C1D7
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$E0,$F4,$E4,$E4,$E4,$D4,$C4 ; C1F2
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$C0,$FF,$FF,$FF,$FF,$FF,$80,$A3,$F0,$F5,$E5,$D5,$C5,$B5,$A5 ; C20D
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$B0,$A0,$A0,$A0,$A0,$A0,$90,$A3,$F0,$F6,$E6,$D6,$C6,$B6,$A6 ; C228
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$B0,$A0,$A0,$A0,$A0,$A0,$90,$A3,$F0,$F6,$E7,$D7,$C7,$B7,$A6 ; C243
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$C0,$FF,$FF,$FF,$FF,$FF,$80,$A3,$F0,$F5,$E8,$D8,$C5,$B5,$A5 ; C25E
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$E0,$F4,$E4,$E4,$E4,$D4,$C4 ; C279
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$E2,$D2,$FF,$FF,$FF,$FF ; C294
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$B3,$93,$93,$83,$FF,$FF,$FF,$A3,$F1,$E1,$D1,$C1,$FF,$FF,$FF ; C2AF
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$B4,$A4,$94,$84,$FF,$FF,$FF,$A3,$FF,$FF,$D0,$FF,$FF,$FF,$FF ; C2CA
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$B3,$93,$93,$83,$FF,$FF,$FF,$A3,$B2,$A2,$92,$82,$FF,$FF,$FF ; C2E5
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$B1,$A1,$91,$81,$FF,$FF,$FF ; C300
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; C31B
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$F3,$D3,$C3,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; C336
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; C351
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; C36C
        .byte $FF,$FF,$FF,$A3,$C0,$FF,$FF,$FF,$FF,$FF,$80,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; C387
        .byte $FF,$FF,$FF,$A3,$B0,$A0,$A0,$A0,$A0,$A0,$90,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; C3A2
        .byte $FF,$FF,$FF,$A3,$B0,$A0,$A0,$A0,$A0,$A0,$90,$A3,$FF,$FF,$FF,$F3,$D3,$C3,$FF,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF ; C3BD
        .byte $FF,$FF,$FF,$A3,$C0,$FF,$FF,$FF,$FF,$FF,$80,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF,$A3,$FF,$FF,$FF,$F3,$D3,$C3,$FF ; C3D8
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF ; C3F3
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$F3,$D3,$C3,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; C40E
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; C429
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; C444
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; C45F
stage1_map:
        .byte $69,$69,$69,$59,$0B,$1A,$0A,$6F,$0C,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; C47A
        .byte $69,$69,$69,$59,$6F,$1B,$6F,$6F,$1C,$0C,$77,$60,$50,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; C495
        .byte $69,$69,$69,$59,$0B,$1A,$0A,$6F,$1C,$0C,$77,$61,$51,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; C4B0
        .byte $69,$69,$69,$59,$6F,$1B,$6F,$6F,$0C,$77,$77,$62,$52,$40,$77,$77,$77,$77,$77,$60,$50,$77,$77,$77,$77,$77,$77 ; C4CB
        .byte $69,$69,$69,$59,$79,$4F,$79,$79,$79,$3A,$2A,$32,$22,$41,$30,$20,$77,$77,$77,$61,$51,$77,$77,$77,$77,$77,$77 ; C4E6
        .byte $69,$69,$69,$59,$66,$7A,$7A,$53,$7A,$3B,$2B,$32,$22,$22,$31,$5F,$77,$77,$77,$62,$52,$40,$77,$77,$77,$77,$77 ; C501
        .byte $69,$69,$69,$59,$18,$18,$18,$18,$4B,$4A,$2B,$32,$22,$22,$22,$13,$5A,$5A,$5A,$32,$22,$41,$30,$20,$77,$77,$77 ; C51C
        .byte $69,$69,$69,$59,$46,$46,$46,$46,$28,$4A,$2B,$32,$22,$22,$22,$13,$2F,$1E,$0E,$32,$22,$22,$31,$21,$11,$01,$77 ; C537
        .byte $69,$69,$69,$59,$18,$18,$18,$18,$4B,$4A,$2B,$32,$22,$22,$22,$13,$3F,$1F,$0F,$32,$22,$22,$22,$22,$12,$02,$77 ; C552
        .byte $69,$69,$69,$59,$66,$43,$43,$53,$43,$3B,$2B,$32,$22,$22,$22,$13,$2F,$1E,$0E,$32,$22,$22,$22,$22,$13,$03,$77 ; C56D
        .byte $69,$69,$69,$59,$5A,$5A,$5A,$5A,$5A,$6A,$2B,$32,$22,$22,$22,$13,$2F,$1E,$0E,$32,$22,$22,$22,$22,$13,$77,$77 ; C588
        .byte $69,$69,$69,$59,$66,$43,$43,$53,$43,$3B,$2B,$32,$22,$22,$22,$13,$2F,$1E,$0E,$32,$22,$22,$22,$22,$13,$03,$77 ; C5A3
        .byte $69,$69,$69,$59,$5C,$5E,$4E,$4C,$3C,$4A,$2B,$32,$22,$22,$22,$13,$3D,$3D,$3D,$32,$22,$22,$22,$22,$13,$77,$77 ; C5BE
        .byte $69,$69,$69,$59,$5D,$4D,$FF,$FF,$2C,$15,$05,$32,$22,$22,$22,$13,$2F,$1E,$0E,$32,$22,$22,$22,$22,$13,$03,$77 ; C5D9
        .byte $69,$69,$69,$59,$5D,$4D,$FF,$FF,$5B,$7B,$6B,$32,$22,$22,$22,$13,$3F,$1F,$0F,$32,$22,$22,$22,$22,$13,$77,$77 ; C5F4
        .byte $69,$69,$69,$59,$06,$2D,$FF,$FF,$5B,$7C,$6C,$32,$22,$22,$22,$13,$2F,$1E,$0E,$32,$22,$22,$22,$22,$13,$3E,$2E ; C60F
        .byte $69,$69,$69,$59,$06,$2D,$FF,$FF,$5B,$7D,$6D,$32,$22,$22,$22,$13,$2F,$1E,$0E,$32,$22,$22,$22,$22,$13,$3E,$2E ; C62A
        .byte $69,$69,$69,$59,$5D,$4D,$FF,$FF,$5B,$7E,$6E,$32,$22,$22,$22,$13,$3F,$1F,$0F,$32,$22,$22,$22,$22,$13,$77,$77 ; C645
        .byte $69,$69,$69,$59,$5D,$4D,$FF,$FF,$2C,$15,$05,$32,$22,$22,$22,$13,$2F,$1E,$0E,$32,$22,$22,$22,$22,$13,$03,$77 ; C660
        .byte $69,$69,$69,$59,$5C,$5E,$4E,$4C,$3C,$4A,$2B,$32,$22,$22,$22,$13,$3D,$3D,$3D,$32,$22,$22,$22,$22,$13,$77,$77 ; C67B
        .byte $69,$69,$69,$59,$66,$43,$43,$53,$43,$3B,$2B,$32,$22,$22,$22,$13,$2F,$1E,$0E,$32,$22,$22,$22,$22,$13,$03,$77 ; C696
        .byte $69,$69,$69,$59,$5A,$5A,$5A,$5A,$5A,$6A,$2B,$32,$22,$22,$22,$13,$2F,$1E,$0E,$32,$22,$22,$22,$22,$13,$77,$77 ; C6B1
        .byte $69,$69,$69,$59,$66,$43,$43,$53,$43,$3B,$2B,$32,$22,$22,$22,$13,$2F,$1E,$0E,$32,$22,$22,$22,$22,$13,$03,$77 ; C6CC
        .byte $69,$69,$69,$59,$18,$18,$18,$18,$4B,$4A,$2B,$32,$22,$22,$22,$13,$3F,$1F,$0F,$32,$22,$22,$22,$22,$38,$02,$77 ; C6E7
        .byte $69,$69,$69,$59,$46,$46,$46,$46,$28,$4A,$2B,$32,$22,$22,$22,$13,$2F,$1E,$0E,$32,$22,$22,$58,$48,$11,$01,$77 ; C702
        .byte $69,$69,$69,$59,$18,$18,$18,$18,$4B,$4A,$2B,$32,$22,$22,$22,$13,$5A,$5A,$5A,$32,$22,$68,$30,$20,$77,$77,$77 ; C71D
        .byte $69,$69,$69,$59,$66,$7A,$7A,$53,$7A,$3B,$2B,$32,$22,$22,$58,$7F,$77,$77,$77,$62,$78,$40,$77,$77,$77,$77,$77 ; C738
        .byte $69,$69,$69,$59,$79,$4F,$79,$79,$79,$3A,$2A,$32,$22,$68,$30,$20,$77,$77,$77,$61,$51,$77,$77,$77,$77,$77,$77 ; C753
        .byte $69,$69,$69,$59,$6F,$1B,$6F,$6F,$0C,$77,$77,$62,$78,$40,$77,$77,$77,$77,$77,$60,$50,$77,$77,$77,$77,$77,$77 ; C76E
        .byte $69,$69,$69,$59,$0B,$1A,$0A,$6F,$1C,$0C,$77,$61,$51,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; C789
        .byte $69,$69,$69,$59,$6F,$1B,$6F,$6F,$1C,$0C,$77,$60,$50,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; C7A4
        .byte $69,$69,$69,$59,$0B,$1A,$0A,$6F,$0C,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; C7BF
        .byte $69,$69,$69,$59,$6F,$1B,$6F,$6F,$0C,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; C7DA
        .byte $69,$69,$69,$59,$0B,$1A,$0A,$6F,$1C,$0C,$77,$60,$50,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; C7F5
        .byte $69,$69,$69,$59,$6F,$1B,$6F,$6F,$1C,$0C,$77,$61,$51,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; C810
        .byte $69,$69,$69,$59,$0B,$1A,$0A,$6F,$0C,$77,$77,$62,$52,$40,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; C82B
        .byte $69,$69,$69,$59,$42,$42,$42,$42,$42,$42,$42,$32,$22,$41,$30,$20,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; C846
        .byte $69,$69,$69,$59,$66,$43,$43,$43,$43,$53,$43,$32,$22,$22,$31,$21,$11,$01,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; C861
        .byte $69,$69,$69,$59,$66,$43,$43,$43,$43,$53,$43,$32,$22,$22,$22,$22,$12,$02,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; C87C
        .byte $69,$69,$69,$59,$66,$43,$43,$43,$43,$53,$70,$32,$22,$22,$22,$22,$13,$03,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; C897
        .byte $69,$69,$69,$59,$66,$64,$64,$64,$64,$33,$71,$32,$22,$22,$22,$22,$13,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; C8B2
        .byte $69,$69,$69,$59,$66,$43,$43,$43,$43,$53,$70,$32,$22,$22,$22,$22,$13,$03,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; C8CD
stage2_map:
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$03,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; C8E8
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; C903
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$03,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; C91E
        .byte $39,$39,$29,$72,$18,$18,$18,$18,$08,$56,$23,$32,$22,$22,$13,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; C939
        .byte $39,$39,$29,$72,$46,$46,$46,$46,$28,$56,$23,$32,$22,$22,$13,$03,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; C954
        .byte $39,$39,$29,$72,$18,$18,$18,$18,$08,$56,$23,$32,$22,$22,$13,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; C96F
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$03,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; C98A
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; C9A5
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$03,$77,$77,$77,$60,$50,$77,$77,$77,$77,$77,$77 ; C9C0
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$77,$77,$77,$77,$61,$51,$77,$77,$77,$77,$77,$77 ; C9DB
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$03,$77,$77,$77,$62,$52,$40,$77,$77,$77,$77,$77 ; C9F6
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$42,$42,$42,$42,$32,$22,$41,$30,$20,$77,$77,$77 ; CA11
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$43,$43,$53,$43,$32,$22,$22,$31,$21,$11,$01,$77 ; CA2C
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$98,$88,$88,$88,$32,$22,$22,$22,$22,$12,$02,$77 ; CA47
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$A7,$A8,$A8,$A8,$32,$22,$22,$22,$22,$13,$77,$77 ; CA62
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$98,$88,$88,$88,$32,$22,$22,$22,$22,$13,$03,$77 ; CA7D
        .byte $39,$39,$29,$72,$66,$36,$36,$36,$36,$36,$26,$73,$22,$22,$16,$64,$64,$33,$71,$32,$22,$22,$22,$22,$13,$77,$77 ; CA98
        .byte $39,$39,$29,$72,$27,$27,$27,$27,$27,$27,$27,$17,$07,$23,$53,$43,$43,$53,$70,$32,$22,$22,$22,$22,$13,$03,$77 ; CAB3
        .byte $39,$39,$29,$72,$F8,$67,$75,$55,$35,$24,$77,$77,$37,$23,$53,$43,$43,$15,$05,$32,$22,$22,$22,$22,$13,$77,$77 ; CACE
        .byte $39,$39,$29,$72,$69,$F7,$57,$65,$45,$25,$04,$77,$47,$23,$53,$43,$43,$7C,$6C,$32,$22,$22,$22,$22,$13,$77,$77 ; CAE9
        .byte $39,$39,$29,$72,$69,$69,$69,$74,$54,$34,$14,$77,$47,$23,$53,$43,$43,$7D,$6D,$32,$22,$22,$22,$22,$13,$10,$00 ; CB04
        .byte $39,$39,$29,$72,$69,$F7,$57,$65,$45,$25,$04,$77,$47,$23,$53,$43,$43,$7E,$6E,$32,$22,$22,$22,$22,$13,$77,$77 ; CB1F
        .byte $39,$39,$29,$72,$F8,$67,$75,$55,$35,$24,$77,$77,$37,$23,$53,$43,$43,$15,$05,$32,$22,$22,$22,$22,$13,$77,$77 ; CB3A
        .byte $39,$39,$29,$72,$27,$27,$27,$27,$27,$27,$27,$17,$07,$23,$53,$43,$43,$53,$70,$32,$22,$22,$22,$22,$13,$03,$77 ; CB55
        .byte $39,$39,$29,$72,$66,$36,$36,$36,$36,$36,$26,$49,$19,$19,$09,$64,$64,$33,$71,$32,$22,$22,$22,$22,$13,$77,$77 ; CB70
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$98,$88,$88,$88,$32,$22,$22,$22,$22,$13,$03,$77 ; CB8B
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$A7,$A8,$A8,$A8,$32,$22,$22,$22,$22,$13,$77,$77 ; CBA6
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$98,$88,$88,$88,$32,$22,$22,$22,$22,$38,$02,$77 ; CBC1
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$43,$43,$53,$43,$32,$22,$22,$58,$48,$11,$01,$77 ; CBDC
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$42,$42,$42,$42,$32,$22,$68,$30,$20,$77,$77,$77 ; CBF7
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$03,$77,$77,$77,$62,$78,$40,$77,$77,$77,$77,$77 ; CC12
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$77,$77,$77,$77,$61,$51,$77,$77,$77,$77,$77,$77 ; CC2D
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$03,$77,$77,$77,$60,$50,$77,$77,$77,$77,$77,$77 ; CC48
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; CC63
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$03,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; CC7E
        .byte $39,$39,$29,$72,$18,$18,$18,$18,$08,$56,$23,$32,$22,$22,$13,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; CC99
        .byte $39,$39,$29,$72,$46,$46,$46,$46,$28,$56,$23,$32,$22,$22,$13,$03,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; CCB4
        .byte $39,$39,$29,$72,$18,$18,$18,$18,$08,$56,$23,$32,$22,$22,$13,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; CCCF
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$03,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; CCEA
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; CD05
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$03,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; CD20
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; CD3B
stage3_map:
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$BA,$AA,$9B,$8A,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; CD56
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$BB,$9A,$9B,$8B,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; CD71
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$8F,$9A,$9B,$8A,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; CD8C
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$9A,$9B,$8B,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; CDA7
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$BC,$AC,$9B,$8A,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; CDC2
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$BC,$AC,$9B,$8B,$B3,$99,$B3,$B3,$B3,$B3,$B3 ; CDDD
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$8F,$9A,$9B,$DC,$CC,$AC,$89,$B3,$B3,$B3,$B3 ; CDF8
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$BB,$9A,$9B,$8B,$B3,$9A,$89,$B3,$B3,$B3,$B3 ; CE13
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$FD,$ED,$CF,$BF,$AF,$AF,$AF,$9F,$BA,$AA,$9B,$8A,$B3,$9C,$8C,$B3,$B3,$B3,$B3 ; CE2E
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$FE,$EE,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$A9,$9B,$8B,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; CE49
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$FE,$EE,$CF,$BF,$AF,$AF,$AF,$9F,$8F,$98,$9B,$8A,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; CE64
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$FD,$ED,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$A8,$9B,$8B,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; CE7F
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$AB,$9B,$8A,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; CE9A
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$AB,$9B,$8B,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; CEB5
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$8F,$B3,$9A,$CB,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; CED0
        .byte $DE,$DE,$CE,$BE,$9D,$9D,$9D,$8D,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$B3,$9C,$8C,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; CEEB
        .byte $DE,$DE,$CE,$BE,$9E,$AE,$9E,$8E,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$B3,$B3,$B3,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; CF06
        .byte $DE,$DE,$CE,$BE,$9D,$9D,$9D,$8D,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$B3,$B3,$B3,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; CF21
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$8F,$B3,$B3,$B3,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; CF3C
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$B3,$9C,$8C,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; CF57
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$AB,$9B,$CB,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; CF72
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$AB,$9B,$8B,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; CF8D
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$8F,$A8,$9B,$8A,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; CFA8
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$98,$9B,$8B,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; CFC3
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$98,$9B,$8A,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; CFDE
        .byte $DE,$DE,$CE,$BE,$9D,$9D,$9D,$8D,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$98,$9B,$8B,$B3,$9C,$8C,$B3,$B3,$B3,$B3 ; CFF9
        .byte $DE,$DE,$CE,$BE,$9E,$AE,$9E,$8E,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$8F,$A9,$9B,$8A,$B3,$9A,$89,$B3,$B3,$B3,$B3 ; D014
        .byte $DE,$DE,$CE,$BE,$9D,$9D,$9D,$8D,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$BA,$AA,$9B,$DC,$CC,$AC,$89,$B3,$B3,$B3,$B3 ; D02F
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$BB,$9A,$9B,$8A,$B3,$99,$B3,$B3,$B3,$B3,$B3 ; D04A
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$BC,$AC,$9B,$8B,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; D065
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$8F,$9A,$9B,$8A,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; D080
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$FD,$ED,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$9A,$9B,$8B,$B3,$99,$B3,$B3,$B3,$B3,$B3 ; D09B
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$FE,$EE,$CF,$BF,$AF,$AF,$AF,$9F,$BC,$AC,$9B,$DC,$CC,$AC,$89,$B3,$B3,$B3,$B3 ; D0B6
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$FE,$EE,$CF,$BF,$AF,$AF,$AF,$9F,$BD,$AD,$9B,$8B,$B3,$9A,$89,$B3,$B3,$B3,$B3 ; D0D1
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$FD,$ED,$CF,$BF,$AF,$AF,$AF,$9F,$8F,$CD,$9B,$8A,$B3,$9C,$8C,$B3,$B3,$B3,$B3 ; D0EC
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$9A,$9B,$8B,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; D107
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$D9,$9A,$9B,$8A,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; D122
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$DA,$CA,$9B,$8B,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; D13D
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$8F,$9A,$9B,$8A,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; D158
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$9A,$9B,$8B,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; D173
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$9C,$9B,$8A,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; D18E
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$B3,$9C,$8B,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; D1A9
stage4_map:
        .byte $B0,$E0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F0,$B0,$D0,$C0,$B0,$A0,$90,$80,$D6,$A0,$B0,$E2,$D5,$E2,$B0 ; D1C4
        .byte $B0,$C0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$F0,$B0,$D0,$E0,$B0,$A0,$90,$80,$D6,$A0,$B0,$E2,$D5,$E2,$B0 ; D1DF
        .byte $B0,$E0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F0,$B0,$D0,$C0,$B0,$A0,$90,$80,$D6,$A0,$B0,$E2,$D5,$E2,$B0 ; D1FA
        .byte $B0,$C0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$F0,$B0,$D0,$E0,$B0,$A0,$90,$80,$D6,$A0,$B0,$E2,$B5,$93,$85 ; D215
        .byte $B0,$E0,$90,$80,$F0,$B0,$D0,$C0,$A7,$97,$87,$D0,$F0,$B0,$D0,$C0,$B0,$A0,$90,$80,$E6,$95,$85,$93,$A5,$B0,$E2 ; D230
        .byte $B0,$C0,$90,$80,$F0,$B0,$C7,$B7,$F7,$E7,$B0,$D0,$F0,$B0,$F2,$E0,$B0,$A0,$90,$80,$F0,$E2,$B0,$E0,$A0,$B0,$E2 ; D24B
        .byte $B0,$E0,$90,$80,$F0,$B0,$C7,$B7,$F7,$E7,$B0,$D0,$F0,$B0,$E2,$C0,$B0,$A0,$90,$80,$F0,$E2,$B0,$C0,$A0,$B0,$E2 ; D266
        .byte $B0,$C0,$90,$80,$F0,$B0,$D0,$C4,$A7,$97,$87,$D0,$F0,$B0,$E2,$E0,$B0,$A0,$90,$80,$F0,$E2,$B0,$E0,$A0,$B0,$E2 ; D281
        .byte $B0,$E0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F0,$B0,$E2,$C0,$B0,$A0,$90,$80,$F0,$E2,$B0,$C0,$A0,$B0,$E2 ; D29C
        .byte $B0,$C0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$F0,$B0,$E2,$E0,$B0,$A0,$90,$80,$F0,$E2,$B0,$E0,$A0,$B0,$E2 ; D2B7
        .byte $B0,$E0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F0,$B0,$E2,$C0,$B0,$A0,$90,$80,$F0,$E2,$B0,$C0,$A0,$B0,$E2 ; D2D2
        .byte $B0,$C0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$F0,$B0,$F2,$E0,$B0,$A0,$90,$80,$F0,$E2,$B0,$E0,$A0,$B0,$E2 ; D2ED
        .byte $B0,$E0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F0,$B0,$D0,$C0,$B0,$A0,$90,$80,$F0,$E2,$B0,$C0,$A0,$A3,$93 ; D308
        .byte $B0,$C0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$F0,$B0,$D0,$E0,$B0,$A0,$90,$80,$F1,$93,$E1,$C1,$A1,$C2,$B3 ; D323
        .byte $B0,$E0,$90,$80,$F0,$B0,$D0,$C4,$B0,$B0,$90,$80,$F0,$B0,$D0,$C0,$B0,$A0,$90,$88,$92,$81,$B2,$D3,$D2,$B3,$B3 ; D33E
        .byte $B0,$C0,$90,$80,$C6,$B6,$A6,$96,$B0,$B0,$90,$80,$F0,$B0,$D0,$E0,$B0,$A0,$90,$88,$B2,$82,$D2,$B3,$B3,$B3,$B3 ; D359
        .byte $B0,$E0,$90,$80,$F9,$F9,$F9,$86,$B0,$B0,$90,$80,$F0,$B0,$D0,$C0,$B0,$A0,$91,$88,$81,$B2,$C3,$B3,$B3,$B3,$B3 ; D374
        .byte $B0,$C0,$90,$80,$C6,$B6,$A6,$96,$B0,$B0,$90,$80,$F1,$E1,$D1,$C1,$B1,$A1,$82,$81,$81,$B2,$F3,$B3,$B3,$B3,$B3 ; D38F
        .byte $B0,$E0,$90,$80,$F0,$B0,$D0,$C4,$B0,$B0,$90,$88,$81,$81,$81,$B2,$B2,$92,$81,$81,$81,$B2,$F4,$E3,$B3,$B3,$B3 ; D3AA
        .byte $B0,$C0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$88,$81,$81,$81,$B2,$A2,$81,$81,$81,$81,$B2,$F5,$E4,$B3,$B3,$B3 ; D3C5
        .byte $B0,$E0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$88,$81,$81,$B2,$81,$B2,$82,$81,$81,$81,$B2,$F6,$E5,$B3,$B3,$B3 ; D3E0
        .byte $B0,$C0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F1,$E1,$D1,$C1,$B1,$A1,$92,$81,$81,$B2,$F5,$E4,$B3,$B3,$B3 ; D3FB
        .byte $B0,$E0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$F0,$B0,$D0,$E0,$B0,$A0,$91,$88,$81,$B2,$F4,$E3,$B3,$B3,$B3 ; D416
        .byte $B0,$C0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F0,$B0,$D0,$C4,$B0,$A0,$90,$88,$81,$B2,$F3,$B3,$B3,$B3,$B3 ; D431
        .byte $B0,$E0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$C6,$B6,$A6,$96,$B0,$A0,$90,$88,$81,$B2,$D2,$B3,$B3,$B3,$B3 ; D44C
        .byte $B0,$C0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F9,$F9,$F9,$86,$B0,$A0,$90,$88,$A4,$B4,$94,$B3,$B3,$B3,$B3 ; D467
        .byte $B0,$E0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$C6,$B6,$A6,$96,$B0,$A0,$90,$88,$A4,$94,$B3,$B3,$B3,$B3,$B3 ; D482
        .byte $B0,$C0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F0,$B0,$D0,$C4,$B0,$A0,$90,$88,$B2,$B2,$C3,$B3,$B3,$B3,$B3 ; D49D
        .byte $B0,$E0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$F0,$B0,$D0,$C0,$B0,$A0,$90,$88,$81,$B2,$A4,$94,$B3,$B3,$B3 ; D4B8
        .byte $B0,$C0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F0,$B0,$F2,$E0,$B0,$A0,$90,$88,$81,$81,$B2,$B2,$C3,$B3,$B3 ; D4D3
        .byte $B0,$E0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$F0,$B0,$E2,$C0,$B0,$A0,$90,$88,$81,$81,$81,$B2,$84,$B3,$B3 ; D4EE
        .byte $B0,$C0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F0,$B0,$E2,$E0,$B0,$A0,$90,$88,$81,$81,$B2,$B2,$D3,$D2,$B3 ; D509
        .byte $B0,$E0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$F0,$B0,$E2,$C0,$B0,$A0,$90,$80,$F1,$E1,$D1,$C1,$B1,$A1,$C2 ; D524
        .byte $B0,$C0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F0,$B0,$E2,$E0,$B0,$A0,$90,$80,$F0,$B0,$D0,$C4,$B0,$A0,$A3 ; D53F
        .byte $B0,$E0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$F0,$B0,$E2,$C0,$B0,$A0,$90,$80,$E6,$95,$85,$93,$A5,$A0,$B0 ; D55A
        .byte $B0,$C0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F0,$B0,$E2,$E0,$B0,$A0,$90,$80,$D6,$A0,$B0,$E2,$B5,$93,$85 ; D575
        .byte $B0,$E0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$F0,$B0,$E2,$C0,$B0,$A0,$90,$80,$D6,$A0,$B0,$F2,$D5,$E2,$B0 ; D590
        .byte $B0,$C0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F0,$B0,$F2,$E0,$B0,$A0,$90,$80,$D6,$A0,$B0,$D0,$D5,$E2,$B0 ; D5AB
        .byte $B0,$E0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$F0,$B0,$D0,$C0,$B0,$A0,$90,$80,$D6,$A0,$B0,$F2,$D5,$F2,$B0 ; D5C6
        .byte $B0,$C0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F0,$B0,$D0,$E0,$B0,$A0,$90,$80,$D6,$A0,$B0,$F2,$D5,$D0,$B0 ; D5E1
        .byte $B0,$E0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$F0,$B0,$D0,$C0,$B0,$A0,$90,$80,$D6,$A0,$B0,$D0,$D5,$D0,$B0 ; D5FC
        .byte $B0,$C0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F0,$B0,$D0,$E0,$B0,$A0,$90,$80,$D6,$A0,$B0,$D0,$D5,$D0,$B0 ; D617

; Per stage (index stage_x2): pointer to that stage's 42-entry column table (69E6, 7299).
stage_overlay_tbl:
        .dbyt stage0_column_tbl              ; D632
        .dbyt stage1_column_tbl              ; D634
        .dbyt stage2_column_tbl              ; D636
        .dbyt stage3_column_tbl              ; D638
        .dbyt stage4_column_tbl              ; D63A

; ---- column overlay lists, applied by patch_cell_attrs ----
; Each list is a run of row offsets (0-26) within a column. The colour byte of those cells is written
; with bit5 (flip Y) toggled. The list ends at the first byte with bit7 set: $FF = no further cell,
; otherwise the low 7 bits are a last offset.
stage4_column_tbl:
        .dbyt stage4_overlay_0               ; D63C
        .dbyt stage4_overlay_0               ; D63E
        .dbyt stage4_overlay_0               ; D640
        .dbyt stage4_overlay_1               ; D642
        .dbyt stage4_overlay_2               ; D644
        .dbyt stage4_overlay_3               ; D646
        .dbyt stage4_overlay_4               ; D648
        .dbyt stage4_overlay_5               ; D64A
        .dbyt stage4_overlay_6               ; D64C
        .dbyt stage4_overlay_6               ; D64E
        .dbyt stage4_overlay_6               ; D650
        .dbyt stage4_overlay_6               ; D652
        .dbyt stage4_overlay_6               ; D654
        .dbyt stage4_overlay_6               ; D656
        .dbyt stage4_overlay_6               ; D658
        .dbyt stage4_overlay_6               ; D65A
        .dbyt stage4_overlay_6               ; D65C
        .dbyt stage4_overlay_7               ; D65E
        .dbyt stage4_overlay_8               ; D660
        .dbyt stage4_overlay_9               ; D662
        .dbyt stage4_overlay_9               ; D664
        .dbyt stage4_overlay_10              ; D666
        .dbyt stage4_overlay_11              ; D668
        .dbyt stage4_overlay_12              ; D66A
        .dbyt stage4_overlay_13              ; D66C
        .dbyt stage4_overlay_14              ; D66E
        .dbyt stage4_overlay_15              ; D670
        .dbyt stage4_overlay_16              ; D672
        .dbyt stage4_overlay_16              ; D674
        .dbyt stage4_overlay_17              ; D676
        .dbyt stage4_overlay_18              ; D678
        .dbyt stage4_overlay_19              ; D67A
        .dbyt stage4_overlay_20              ; D67C
        .dbyt stage4_overlay_21              ; D67E
        .dbyt stage4_overlay_22              ; D680
        .dbyt stage4_overlay_23              ; D682
        .dbyt stage4_overlay_24              ; D684
        .dbyt stage4_overlay_24              ; D686
        .dbyt stage4_overlay_25              ; D688
        .dbyt stage4_overlay_26              ; D68A
        .dbyt stage4_overlay_26              ; D68C
        .dbyt stage4_overlay_26              ; D68E
stage4_overlay_0:
        .byte $FF                            ; D690
stage4_overlay_1:
        .byte $02,$80                        ; D691
stage4_overlay_2:
        .byte $06,$05,$04,$82                ; D693
stage4_overlay_3:
        .byte $8C                            ; D697
stage4_overlay_4:
        .byte $14,$93                        ; D698
stage4_overlay_5:
        .byte $12,$11,$90                    ; D69A
stage4_overlay_6:
        .byte $FF                            ; D69D
stage4_overlay_7:
        .byte $16,$15,$14,$13,$88            ; D69E
stage4_overlay_8:
        .byte $89                            ; D6A3
stage4_overlay_9:
        .byte $FF                            ; D6A4
stage4_overlay_10:
        .byte $0E,$0D,$0C,$0B,$0A,$09,$04,$83 ; D6A5
stage4_overlay_11:
        .byte $08,$04,$83                    ; D6AD
stage4_overlay_12:
        .byte $84                            ; D6B0
stage4_overlay_13:
        .byte $84                            ; D6B1
stage4_overlay_14:
        .byte $06,$84                        ; D6B2
stage4_overlay_15:
        .byte $0E,$0D,$0C,$8B                ; D6B4
stage4_overlay_16:
        .byte $FF                            ; D6B8
stage4_overlay_17:
        .byte $8C                            ; D6B9
stage4_overlay_18:
        .byte $FF                            ; D6BA
stage4_overlay_19:
        .byte $02,$81                        ; D6BB
stage4_overlay_20:
        .byte $06,$05,$04,$03,$02,$01,$80    ; D6BD
stage4_overlay_21:
        .byte $80                            ; D6C4
stage4_overlay_22:
        .byte $83                            ; D6C5
stage4_overlay_23:
        .byte $81                            ; D6C6
stage4_overlay_24:
        .byte $FF                            ; D6C7
stage4_overlay_25:
        .byte $83                            ; D6C8
stage4_overlay_26:
        .byte $FF                            ; D6C9
stage3_column_tbl:
        .dbyt stage3_overlay_0               ; D6CA
        .dbyt stage3_overlay_0               ; D6CC
        .dbyt stage3_overlay_0               ; D6CE
        .dbyt stage3_overlay_0               ; D6D0
        .dbyt stage3_overlay_1               ; D6D2
        .dbyt stage3_overlay_1               ; D6D4
        .dbyt stage3_overlay_2               ; D6D6
        .dbyt stage3_overlay_3               ; D6D8
        .dbyt stage3_overlay_4               ; D6DA
        .dbyt stage3_overlay_5               ; D6DC
        .dbyt stage3_overlay_6               ; D6DE
        .dbyt stage3_overlay_7               ; D6E0
        .dbyt stage3_overlay_8               ; D6E2
        .dbyt stage3_overlay_8               ; D6E4
        .dbyt stage3_overlay_8               ; D6E6
        .dbyt stage3_overlay_8               ; D6E8
        .dbyt stage3_overlay_8               ; D6EA
        .dbyt stage3_overlay_9               ; D6EC
        .dbyt stage3_overlay_10              ; D6EE
        .dbyt stage3_overlay_11              ; D6F0
        .dbyt stage3_overlay_12              ; D6F2
        .dbyt stage3_overlay_13              ; D6F4
        .dbyt stage3_overlay_13              ; D6F6
        .dbyt stage3_overlay_13              ; D6F8
        .dbyt stage3_overlay_13              ; D6FA
        .dbyt stage3_overlay_14              ; D6FC
        .dbyt stage3_overlay_15              ; D6FE
        .dbyt stage3_overlay_16              ; D700
        .dbyt stage3_overlay_17              ; D702
        .dbyt stage3_overlay_18              ; D704
        .dbyt stage3_overlay_18              ; D706
        .dbyt stage3_overlay_18              ; D708
        .dbyt stage3_overlay_18              ; D70A
        .dbyt stage3_overlay_19              ; D70C
        .dbyt stage3_overlay_20              ; D70E
        .dbyt stage3_overlay_21              ; D710
        .dbyt stage3_overlay_21              ; D712
        .dbyt stage3_overlay_21              ; D714
        .dbyt stage3_overlay_21              ; D716
        .dbyt stage3_overlay_21              ; D718
        .dbyt stage3_overlay_21              ; D71A
        .dbyt stage3_overlay_21              ; D71C
stage3_overlay_0:
        .byte $FF                            ; D71E
stage3_overlay_1:
        .byte $0A,$89                        ; D71F
stage3_overlay_2:
        .byte $FF                            ; D721
stage3_overlay_3:
        .byte $0A,$84                        ; D722
stage3_overlay_4:
        .byte $0A,$89                        ; D724
stage3_overlay_5:
        .byte $89                            ; D726
stage3_overlay_6:
        .byte $FF                            ; D727
stage3_overlay_7:
        .byte $12,$11,$89                    ; D728
stage3_overlay_8:
        .byte $FF                            ; D72B
stage3_overlay_9:
        .byte $16,$15,$14,$93                ; D72C
stage3_overlay_10:
        .byte $FF                            ; D730
stage3_overlay_11:
        .byte $08,$87                        ; D731
stage3_overlay_12:
        .byte $87                            ; D733
stage3_overlay_13:
        .byte $FF                            ; D734
stage3_overlay_14:
        .byte $05,$84                        ; D735
stage3_overlay_15:
        .byte $FF                            ; D737
stage3_overlay_16:
        .byte $16,$15,$14,$13,$07,$06,$05,$84 ; D738
stage3_overlay_17:
        .byte $85                            ; D740
stage3_overlay_18:
        .byte $FF                            ; D741
stage3_overlay_19:
        .byte $84                            ; D742
stage3_overlay_20:
        .byte $12,$91                        ; D743
stage3_overlay_21:
        .byte $FF                            ; D745
stage2_column_tbl:
        .dbyt stage2_overlay_0               ; D746
        .dbyt stage2_overlay_1               ; D748
        .dbyt stage2_overlay_2               ; D74A
        .dbyt stage2_overlay_3               ; D74C
        .dbyt stage2_overlay_4               ; D74E
        .dbyt stage2_overlay_5               ; D750
        .dbyt stage2_overlay_6               ; D752
        .dbyt stage2_overlay_7               ; D754
        .dbyt stage2_overlay_8               ; D756
        .dbyt stage2_overlay_9               ; D758
        .dbyt stage2_overlay_10              ; D75A
        .dbyt stage2_overlay_11              ; D75C
        .dbyt stage2_overlay_11              ; D75E
        .dbyt stage2_overlay_11              ; D760
        .dbyt stage2_overlay_11              ; D762
        .dbyt stage2_overlay_12              ; D764
        .dbyt stage2_overlay_13              ; D766
        .dbyt stage2_overlay_14              ; D768
        .dbyt stage2_overlay_15              ; D76A
        .dbyt stage2_overlay_15              ; D76C
        .dbyt stage2_overlay_15              ; D76E
        .dbyt stage2_overlay_16              ; D770
        .dbyt stage2_overlay_17              ; D772
        .dbyt stage2_overlay_18              ; D774
        .dbyt stage2_overlay_19              ; D776
        .dbyt stage2_overlay_20              ; D778
        .dbyt stage2_overlay_21              ; D77A
        .dbyt stage2_overlay_22              ; D77C
        .dbyt stage2_overlay_23              ; D77E
        .dbyt stage2_overlay_24              ; D780
        .dbyt stage2_overlay_25              ; D782
        .dbyt stage2_overlay_26              ; D784
        .dbyt stage2_overlay_26              ; D786
        .dbyt stage2_overlay_27              ; D788
        .dbyt stage2_overlay_27              ; D78A
        .dbyt stage2_overlay_27              ; D78C
        .dbyt stage2_overlay_27              ; D78E
        .dbyt stage2_overlay_28              ; D790
        .dbyt stage2_overlay_29              ; D792
        .dbyt stage2_overlay_29              ; D794
        .dbyt stage2_overlay_29              ; D796
        .dbyt stage2_overlay_29              ; D798
stage2_overlay_0:
        .byte $8B                            ; D79A
stage2_overlay_1:
        .byte $FF                            ; D79B
stage2_overlay_2:
        .byte $8B                            ; D79C
stage2_overlay_3:
        .byte $FF                            ; D79D
stage2_overlay_4:
        .byte $8B                            ; D79E
stage2_overlay_5:
        .byte $16,$15,$14,$13,$92            ; D79F
stage2_overlay_6:
        .byte $8B                            ; D7A4
stage2_overlay_7:
        .byte $FF                            ; D7A5
stage2_overlay_8:
        .byte $8B                            ; D7A6
stage2_overlay_9:
        .byte $FF                            ; D7A7
stage2_overlay_10:
        .byte $8B                            ; D7A8
stage2_overlay_11:
        .byte $FF                            ; D7A9
stage2_overlay_12:
        .byte $0B,$0A,$09,$88                ; D7AA
stage2_overlay_13:
        .byte $FF                            ; D7AE
stage2_overlay_14:
        .byte $88                            ; D7AF
stage2_overlay_15:
        .byte $FF                            ; D7B0
stage2_overlay_16:
        .byte $16,$15,$14,$13,$12,$11,$90    ; D7B1
stage2_overlay_17:
        .byte $16,$15,$14,$13,$12,$11,$0E,$09,$88 ; D7B8
stage2_overlay_18:
        .byte $16,$15,$14,$13,$12,$11,$10,$0F,$0E,$81 ; D7C1
stage2_overlay_19:
        .byte $16,$15,$14,$13,$12,$11,$90    ; D7CB
stage2_overlay_20:
        .byte $81                            ; D7D2
stage2_overlay_21:
        .byte $FF                            ; D7D3
stage2_overlay_22:
        .byte $0B,$0A,$09,$08,$81            ; D7D4
stage2_overlay_23:
        .byte $02,$81                        ; D7D9
stage2_overlay_24:
        .byte $0B,$0A,$09,$08,$04,$83        ; D7DB
stage2_overlay_25:
        .byte $07,$85                        ; D7E1
stage2_overlay_26:
        .byte $07,$86                        ; D7E3
stage2_overlay_27:
        .byte $FF                            ; D7E5
stage2_overlay_28:
        .byte $16,$15,$14,$13,$92            ; D7E6
stage2_overlay_29:
        .byte $FF                            ; D7EB
stage1_column_tbl:
        .dbyt stage1_overlay_0               ; D7EC
        .dbyt stage1_overlay_1               ; D7EE
        .dbyt stage1_overlay_2               ; D7F0
        .dbyt stage1_overlay_3               ; D7F2
        .dbyt stage1_overlay_3               ; D7F4
        .dbyt stage1_overlay_3               ; D7F6
        .dbyt stage1_overlay_3               ; D7F8
        .dbyt stage1_overlay_3               ; D7FA
        .dbyt stage1_overlay_4               ; D7FC
        .dbyt stage1_overlay_5               ; D7FE
        .dbyt stage1_overlay_6               ; D800
        .dbyt stage1_overlay_7               ; D802
        .dbyt stage1_overlay_8               ; D804
        .dbyt stage1_overlay_8               ; D806
        .dbyt stage1_overlay_8               ; D808
        .dbyt stage1_overlay_9               ; D80A
        .dbyt stage1_overlay_10              ; D80C
        .dbyt stage1_overlay_11              ; D80E
        .dbyt stage1_overlay_12              ; D810
        .dbyt stage1_overlay_13              ; D812
        .dbyt stage1_overlay_14              ; D814
        .dbyt stage1_overlay_15              ; D816
        .dbyt stage1_overlay_16              ; D818
        .dbyt stage1_overlay_16              ; D81A
        .dbyt stage1_overlay_17              ; D81C
        .dbyt stage1_overlay_18              ; D81E
        .dbyt stage1_overlay_19              ; D820
        .dbyt stage1_overlay_20              ; D822
        .dbyt stage1_overlay_21              ; D824
        .dbyt stage1_overlay_22              ; D826
        .dbyt stage1_overlay_23              ; D828
        .dbyt stage1_overlay_24              ; D82A
        .dbyt stage1_overlay_25              ; D82C
        .dbyt stage1_overlay_tail_decc       ; D82E
        .dbyt stage1_overlay_26              ; D830
        .dbyt stage1_overlay_27              ; D832
        .dbyt stage1_overlay_27              ; D834
        .dbyt stage1_overlay_27              ; D836
        .dbyt stage1_overlay_27              ; D838
        .dbyt stage1_overlay_27              ; D83A
        .dbyt stage1_overlay_27              ; D83C
        .dbyt stage1_overlay_28              ; D83E
stage1_overlay_0:
        .byte $92                            ; D840
stage1_overlay_1:
        .byte $FF                            ; D841
stage1_overlay_2:
        .byte $12,$91                        ; D842
stage1_overlay_3:
        .byte $FF                            ; D844
stage1_overlay_4:
        .byte $16,$15,$14,$13,$92            ; D845
stage1_overlay_5:
        .byte $11,$0A,$09,$88                ; D84A
stage1_overlay_6:
        .byte $FF                            ; D84E
stage1_overlay_7:
        .byte $0A,$09,$88                    ; D84F
stage1_overlay_8:
        .byte $FF                            ; D852
stage1_overlay_9:
        .byte $0A,$09,$88                    ; D853
stage1_overlay_10:
        .byte $16,$15,$01,$80                ; D856
stage1_overlay_11:
        .byte $FF                            ; D85A
stage1_overlay_12:
        .byte $12,$11,$10,$0A,$09,$08,$81    ; D85B
stage1_overlay_13:
        .byte $16,$15,$14,$13,$12,$90        ; D862
stage1_overlay_14:
        .byte $11,$10,$81                    ; D868
stage1_overlay_15:
        .byte $10,$0A,$09,$88                ; D86B
stage1_overlay_16:
        .byte $10,$81                        ; D86F
stage1_overlay_17:
        .byte $10,$0A,$09,$08,$02,$81        ; D871
stage1_overlay_18:
        .byte $16,$15,$14,$13,$12,$0A,$09,$08,$04,$83 ; D877
stage1_overlay_19:
        .byte $15,$14,$13,$12,$11,$10,$07,$85 ; D881
stage1_overlay_20:
        .byte $16,$15,$14,$13,$12,$11,$10,$0C,$0B,$07,$86 ; D889
stage1_overlay_21:
        .byte $12,$0F,$0D,$07,$86            ; D894
stage1_overlay_22:
        .byte $0F,$8E                        ; D899
stage1_overlay_23:
        .byte $12,$11,$0F,$8E                ; D89B
stage1_overlay_24:
        .byte $FF                            ; D89F
stage1_overlay_25:
        .byte $12                            ; D8A0
stage1_overlay_tail_decc:
        .byte $FF                            ; D8A1
stage1_overlay_26:
        .byte $12,$91                        ; D8A2
stage1_overlay_27:
        .byte $FF                            ; D8A4
stage1_overlay_28:
        .byte $90                            ; D8A5
stage0_column_tbl:
        .dbyt stage0_overlay_0               ; D8A6
        .dbyt stage0_overlay_0               ; D8A8
        .dbyt stage0_overlay_0               ; D8AA
        .dbyt stage0_overlay_0               ; D8AC
        .dbyt stage0_overlay_0               ; D8AE
        .dbyt stage0_overlay_1               ; D8B0
        .dbyt stage0_overlay_2               ; D8B2
        .dbyt stage0_overlay_3               ; D8B4
        .dbyt stage0_overlay_4               ; D8B6
        .dbyt stage0_overlay_5               ; D8B8
        .dbyt stage0_overlay_5               ; D8BA
        .dbyt stage0_overlay_6               ; D8BC
        .dbyt stage0_overlay_7               ; D8BE
        .dbyt stage0_overlay_7               ; D8C0
        .dbyt stage0_overlay_8               ; D8C2
        .dbyt stage0_overlay_9               ; D8C4
        .dbyt stage0_overlay_10              ; D8C6
        .dbyt stage0_overlay_11              ; D8C8
        .dbyt stage0_overlay_12              ; D8CA
        .dbyt stage0_overlay_12              ; D8CC
        .dbyt stage0_overlay_12              ; D8CE
        .dbyt stage0_overlay_13              ; D8D0
        .dbyt stage0_overlay_14              ; D8D2
        .dbyt stage0_overlay_15              ; D8D4
        .dbyt stage0_overlay_16              ; D8D6
        .dbyt stage0_overlay_17              ; D8D8
        .dbyt stage0_overlay_18              ; D8DA
        .dbyt stage0_overlay_19              ; D8DC
        .dbyt stage0_overlay_20              ; D8DE
        .dbyt stage0_overlay_21              ; D8E0
        .dbyt stage0_overlay_21              ; D8E2
        .dbyt stage0_overlay_22              ; D8E4
        .dbyt stage0_overlay_23              ; D8E6
        .dbyt stage0_overlay_23              ; D8E8
        .dbyt stage0_overlay_23              ; D8EA
        .dbyt stage0_overlay_24              ; D8EC
        .dbyt stage0_overlay_25              ; D8EE
        .dbyt stage0_overlay_26              ; D8F0
        .dbyt stage0_overlay_27              ; D8F2
        .dbyt stage0_overlay_28              ; D8F4
        .dbyt stage0_overlay_29              ; D8F6
        .dbyt stage0_overlay_29              ; D8F8
stage0_overlay_0:
        .byte $FF                            ; D8FA
stage0_overlay_1:
        .byte $0B,$0A,$89                    ; D8FB
stage0_overlay_2:
        .byte $03,$02,$81                    ; D8FE
stage0_overlay_3:
        .byte $16,$15,$14,$13,$12,$11,$90    ; D901
stage0_overlay_4:
        .byte $16,$90                        ; D908
stage0_overlay_5:
        .byte $FF                            ; D90A
stage0_overlay_6:
        .byte $08,$87                        ; D90B
stage0_overlay_7:
        .byte $FF                            ; D90D
stage0_overlay_8:
        .byte $0B,$0A,$89                    ; D90E
stage0_overlay_9:
        .byte $FF                            ; D911
stage0_overlay_10:
        .byte $16,$15,$14,$93                ; D912
stage0_overlay_11:
        .byte $0B,$0A,$89                    ; D916
stage0_overlay_12:
        .byte $FF                            ; D919
stage0_overlay_13:
        .byte $0E,$0D,$0C,$0B,$0A,$09,$08,$05,$80 ; D91A
stage0_overlay_14:
        .byte $0E,$08,$05,$02,$01,$80        ; D923
stage0_overlay_15:
        .byte $06,$05,$04,$03,$02,$01,$80    ; D929
stage0_overlay_16:
        .byte $05,$84                        ; D930
stage0_overlay_17:
        .byte $06,$05,$04,$83                ; D932
stage0_overlay_18:
        .byte $84                            ; D936
stage0_overlay_19:
        .byte $0E,$0D,$0C,$0B,$06,$05,$04,$83 ; D937
stage0_overlay_20:
        .byte $06,$05,$04,$83                ; D93F
stage0_overlay_21:
        .byte $FF                            ; D943
stage0_overlay_22:
        .byte $13,$12,$91                    ; D944
stage0_overlay_23:
        .byte $FF                            ; D947
stage0_overlay_24:
        .byte $16,$15,$14,$13,$12,$11,$90    ; D948
stage0_overlay_25:
        .byte $16,$10,$0B,$0A,$89            ; D94F
stage0_overlay_26:
        .byte $03,$02,$81                    ; D954
stage0_overlay_27:
        .byte $FF                            ; D957
stage0_overlay_28:
        .byte $0B,$0A,$89                    ; D958
stage0_overlay_29:
        .byte $FF                            ; D95B
