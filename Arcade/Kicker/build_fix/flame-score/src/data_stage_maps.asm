* data_stage_maps - starts at $C62B

* Entry n+1 = end address of stage n's map (entry n = its start); draw_map_column and task_draw_stage read the end
* entry and copy bytes backwards with ,-U.
stage_map_end_tbl
        FDB    stage0_map               ; C62B
        FDB    stage1_map               ; C62D
        FDB    stage2_map               ; C62F
        FDB    stage3_map               ; C631
        FDB    stage4_map               ; C633
        FDB    stage_overlay_tbl        ; C635

* ---- stage maps: 5 stages x 42 columns x 27 tile codes (1134 bytes per stage) ----
* A column is 27 consecutive bytes and fills 27 consecutive video RAM bytes (tilemap columns 5-31).
* Column j (0..41) starts at map + 27*j and uses overlay list j of the stage (stage_overlay_tbl).
* Colour comes from stage_tile_attr_tbl.
stage0_map
        FCB    $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; C637
        FCB    $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; C652
        FCB    $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; C66D
        FCB    $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; C688
        FCB    $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$F3,$D3,$C3,$FF,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF ; C6A3
        FCB    $FF,$FF,$FF,$A3,$C0,$FF,$FF,$FF,$FF,$FF,$80,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF,$A3,$FF,$FF,$FF,$F3,$D3,$C3,$FF ; C6BE
        FCB    $FF,$FF,$FF,$A3,$B0,$A0,$A0,$A0,$A0,$A0,$90,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$95,$85,$FF,$FF,$FF,$F2,$E3,$C2,$FF ; C6D9
        FCB    $FF,$FF,$FF,$A3,$B0,$A0,$A0,$A0,$A0,$A0,$90,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; C6F4
        FCB    $FF,$FF,$FF,$A3,$C0,$FF,$FF,$FF,$FF,$FF,$80,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; C70F
        FCB    $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; C72A
        FCB    $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; C745
        FCB    $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$95,$85,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; C760
        FCB    $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; C77B
        FCB    $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$F3,$D3,$C3,$FF,$A3,$B1,$A1,$91,$81,$FF,$FF,$FF ; C796
        FCB    $FF,$FF,$FF,$A3,$B3,$93,$93,$83,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF,$A3,$B2,$A2,$92,$82,$FF,$FF,$FF ; C7B1
        FCB    $FF,$FF,$FF,$A3,$B4,$A4,$94,$84,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF,$A3,$FF,$FF,$D0,$FF,$FF,$FF,$FF ; C7CC
        FCB    $FF,$FF,$FF,$A3,$B3,$93,$93,$83,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$F3,$D3,$C3,$FF,$A3,$F1,$E1,$D1,$C1,$FF,$FF,$FF ; C7E7
        FCB    $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF,$A3,$FF,$E2,$D2,$FF,$FF,$FF,$FF ; C802
        FCB    $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$E0,$F4,$E4,$E4,$E4,$D4,$C4 ; C81D
        FCB    $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$C0,$FF,$FF,$FF,$FF,$FF,$80,$A3,$F0,$F5,$E5,$D5,$C5,$B5,$A5 ; C838
        FCB    $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$B0,$A0,$A0,$A0,$A0,$A0,$90,$A3,$F0,$F6,$E6,$D6,$C6,$B6,$A6 ; C853
        FCB    $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$B0,$A0,$A0,$A0,$A0,$A0,$90,$A3,$F0,$F6,$E7,$D7,$C7,$B7,$A6 ; C86E
        FCB    $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$C0,$FF,$FF,$FF,$FF,$FF,$80,$A3,$F0,$F5,$E8,$D8,$C5,$B5,$A5 ; C889
        FCB    $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$E0,$F4,$E4,$E4,$E4,$D4,$C4 ; C8A4
        FCB    $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$E2,$D2,$FF,$FF,$FF,$FF ; C8BF
        FCB    $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$B3,$93,$93,$83,$FF,$FF,$FF,$A3,$F1,$E1,$D1,$C1,$FF,$FF,$FF ; C8DA
        FCB    $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$B4,$A4,$94,$84,$FF,$FF,$FF,$A3,$FF,$FF,$D0,$FF,$FF,$FF,$FF ; C8F5
        FCB    $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$B3,$93,$93,$83,$FF,$FF,$FF,$A3,$B2,$A2,$92,$82,$FF,$FF,$FF ; C910
        FCB    $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$B1,$A1,$91,$81,$FF,$FF,$FF ; C92B
        FCB    $FF,$FF,$FF,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; C946
        FCB    $FF,$FF,$FF,$A3,$FF,$FF,$FF,$F3,$D3,$C3,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; C961
        FCB    $FF,$FF,$FF,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; C97C
        FCB    $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; C997
        FCB    $FF,$FF,$FF,$A3,$C0,$FF,$FF,$FF,$FF,$FF,$80,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; C9B2
        FCB    $FF,$FF,$FF,$A3,$B0,$A0,$A0,$A0,$A0,$A0,$90,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; C9CD
        FCB    $FF,$FF,$FF,$A3,$B0,$A0,$A0,$A0,$A0,$A0,$90,$A3,$FF,$FF,$FF,$F3,$D3,$C3,$FF,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF ; C9E8
        FCB    $FF,$FF,$FF,$A3,$C0,$FF,$FF,$FF,$FF,$FF,$80,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF,$A3,$FF,$FF,$FF,$F3,$D3,$C3,$FF ; CA03
        FCB    $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF ; CA1E
        FCB    $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$F3,$D3,$C3,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; CA39
        FCB    $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; CA54
        FCB    $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; CA6F
        FCB    $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; CA8A
stage1_map
        FCB    $69,$69,$69,$59,$0B,$1A,$0A,$6F,$0C,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; CAA5
        FCB    $69,$69,$69,$59,$6F,$1B,$6F,$6F,$1C,$0C,$77,$60,$50,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; CAC0
        FCB    $69,$69,$69,$59,$0B,$1A,$0A,$6F,$1C,$0C,$77,$61,$51,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; CADB
        FCB    $69,$69,$69,$59,$6F,$1B,$6F,$6F,$0C,$77,$77,$62,$52,$40,$77,$77,$77,$77,$77,$60,$50,$77,$77,$77,$77,$77,$77 ; CAF6
        FCB    $69,$69,$69,$59,$79,$4F,$79,$79,$79,$3A,$2A,$32,$22,$41,$30,$20,$77,$77,$77,$61,$51,$77,$77,$77,$77,$77,$77 ; CB11
        FCB    $69,$69,$69,$59,$66,$7A,$7A,$53,$7A,$3B,$2B,$32,$22,$22,$31,$5F,$77,$77,$77,$62,$52,$40,$77,$77,$77,$77,$77 ; CB2C
        FCB    $69,$69,$69,$59,$18,$18,$18,$18,$4B,$4A,$2B,$32,$22,$22,$22,$13,$5A,$5A,$5A,$32,$22,$41,$30,$20,$77,$77,$77 ; CB47
        FCB    $69,$69,$69,$59,$46,$46,$46,$46,$28,$4A,$2B,$32,$22,$22,$22,$13,$2F,$1E,$0E,$32,$22,$22,$31,$21,$11,$01,$77 ; CB62
        FCB    $69,$69,$69,$59,$18,$18,$18,$18,$4B,$4A,$2B,$32,$22,$22,$22,$13,$3F,$1F,$0F,$32,$22,$22,$22,$22,$12,$02,$77 ; CB7D
        FCB    $69,$69,$69,$59,$66,$43,$43,$53,$43,$3B,$2B,$32,$22,$22,$22,$13,$2F,$1E,$0E,$32,$22,$22,$22,$22,$13,$03,$77 ; CB98
        FCB    $69,$69,$69,$59,$5A,$5A,$5A,$5A,$5A,$6A,$2B,$32,$22,$22,$22,$13,$2F,$1E,$0E,$32,$22,$22,$22,$22,$13,$77,$77 ; CBB3
        FCB    $69,$69,$69,$59,$66,$43,$43,$53,$43,$3B,$2B,$32,$22,$22,$22,$13,$2F,$1E,$0E,$32,$22,$22,$22,$22,$13,$03,$77 ; CBCE
        FCB    $69,$69,$69,$59,$5C,$5E,$4E,$4C,$3C,$4A,$2B,$32,$22,$22,$22,$13,$3D,$3D,$3D,$32,$22,$22,$22,$22,$13,$77,$77 ; CBE9
        FCB    $69,$69,$69,$59,$5D,$4D,$FF,$FF,$2C,$15,$05,$32,$22,$22,$22,$13,$2F,$1E,$0E,$32,$22,$22,$22,$22,$13,$03,$77 ; CC04
        FCB    $69,$69,$69,$59,$5D,$4D,$FF,$FF,$5B,$7B,$6B,$32,$22,$22,$22,$13,$3F,$1F,$0F,$32,$22,$22,$22,$22,$13,$77,$77 ; CC1F
        FCB    $69,$69,$69,$59,$06,$2D,$FF,$FF,$5B,$7C,$6C,$32,$22,$22,$22,$13,$2F,$1E,$0E,$32,$22,$22,$22,$22,$13,$3E,$2E ; CC3A
        FCB    $69,$69,$69,$59,$06,$2D,$FF,$FF,$5B,$7D,$6D,$32,$22,$22,$22,$13,$2F,$1E,$0E,$32,$22,$22,$22,$22,$13,$3E,$2E ; CC55
        FCB    $69,$69,$69,$59,$5D,$4D,$FF,$FF,$5B,$7E,$6E,$32,$22,$22,$22,$13,$3F,$1F,$0F,$32,$22,$22,$22,$22,$13,$77,$77 ; CC70
        FCB    $69,$69,$69,$59,$5D,$4D,$FF,$FF,$2C,$15,$05,$32,$22,$22,$22,$13,$2F,$1E,$0E,$32,$22,$22,$22,$22,$13,$03,$77 ; CC8B
        FCB    $69,$69,$69,$59,$5C,$5E,$4E,$4C,$3C,$4A,$2B,$32,$22,$22,$22,$13,$3D,$3D,$3D,$32,$22,$22,$22,$22,$13,$77,$77 ; CCA6
        FCB    $69,$69,$69,$59,$66,$43,$43,$53,$43,$3B,$2B,$32,$22,$22,$22,$13,$2F,$1E,$0E,$32,$22,$22,$22,$22,$13,$03,$77 ; CCC1
        FCB    $69,$69,$69,$59,$5A,$5A,$5A,$5A,$5A,$6A,$2B,$32,$22,$22,$22,$13,$2F,$1E,$0E,$32,$22,$22,$22,$22,$13,$77,$77 ; CCDC
        FCB    $69,$69,$69,$59,$66,$43,$43,$53,$43,$3B,$2B,$32,$22,$22,$22,$13,$2F,$1E,$0E,$32,$22,$22,$22,$22,$13,$03,$77 ; CCF7
        FCB    $69,$69,$69,$59,$18,$18,$18,$18,$4B,$4A,$2B,$32,$22,$22,$22,$13,$3F,$1F,$0F,$32,$22,$22,$22,$22,$38,$02,$77 ; CD12
        FCB    $69,$69,$69,$59,$46,$46,$46,$46,$28,$4A,$2B,$32,$22,$22,$22,$13,$2F,$1E,$0E,$32,$22,$22,$58,$48,$11,$01,$77 ; CD2D
        FCB    $69,$69,$69,$59,$18,$18,$18,$18,$4B,$4A,$2B,$32,$22,$22,$22,$13,$5A,$5A,$5A,$32,$22,$68,$30,$20,$77,$77,$77 ; CD48
        FCB    $69,$69,$69,$59,$66,$7A,$7A,$53,$7A,$3B,$2B,$32,$22,$22,$58,$7F,$77,$77,$77,$62,$78,$40,$77,$77,$77,$77,$77 ; CD63
        FCB    $69,$69,$69,$59,$79,$4F,$79,$79,$79,$3A,$2A,$32,$22,$68,$30,$20,$77,$77,$77,$61,$51,$77,$77,$77,$77,$77,$77 ; CD7E
        FCB    $69,$69,$69,$59,$6F,$1B,$6F,$6F,$0C,$77,$77,$62,$78,$40,$77,$77,$77,$77,$77,$60,$50,$77,$77,$77,$77,$77,$77 ; CD99
        FCB    $69,$69,$69,$59,$0B,$1A,$0A,$6F,$1C,$0C,$77,$61,$51,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; CDB4
        FCB    $69,$69,$69,$59,$6F,$1B,$6F,$6F,$1C,$0C,$77,$60,$50,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; CDCF
        FCB    $69,$69,$69,$59,$0B,$1A,$0A,$6F,$0C,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; CDEA
        FCB    $69,$69,$69,$59,$6F,$1B,$6F,$6F,$0C,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; CE05
        FCB    $69,$69,$69,$59,$0B,$1A,$0A,$6F,$1C,$0C,$77,$60,$50,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; CE20
        FCB    $69,$69,$69,$59,$6F,$1B,$6F,$6F,$1C,$0C,$77,$61,$51,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; CE3B
        FCB    $69,$69,$69,$59,$0B,$1A,$0A,$6F,$0C,$77,$77,$62,$52,$40,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; CE56
        FCB    $69,$69,$69,$59,$42,$42,$42,$42,$42,$42,$42,$32,$22,$41,$30,$20,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; CE71
        FCB    $69,$69,$69,$59,$66,$43,$43,$43,$43,$53,$43,$32,$22,$22,$31,$21,$11,$01,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; CE8C
        FCB    $69,$69,$69,$59,$66,$43,$43,$43,$43,$53,$43,$32,$22,$22,$22,$22,$12,$02,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; CEA7
        FCB    $69,$69,$69,$59,$66,$43,$43,$43,$43,$53,$70,$32,$22,$22,$22,$22,$13,$03,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; CEC2
        FCB    $69,$69,$69,$59,$66,$64,$64,$64,$64,$33,$71,$32,$22,$22,$22,$22,$13,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; CEDD
        FCB    $69,$69,$69,$59,$66,$43,$43,$43,$43,$53,$70,$32,$22,$22,$22,$22,$13,$03,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; CEF8
stage2_map
        FCB    $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$03,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; CF13
        FCB    $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; CF2E
        FCB    $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$03,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; CF49
        FCB    $39,$39,$29,$72,$18,$18,$18,$18,$08,$56,$23,$32,$22,$22,$13,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; CF64
        FCB    $39,$39,$29,$72,$46,$46,$46,$46,$28,$56,$23,$32,$22,$22,$13,$03,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; CF7F
        FCB    $39,$39,$29,$72,$18,$18,$18,$18,$08,$56,$23,$32,$22,$22,$13,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; CF9A
        FCB    $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$03,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; CFB5
        FCB    $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; CFD0
        FCB    $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$03,$77,$77,$77,$60,$50,$77,$77,$77,$77,$77,$77 ; CFEB
        FCB    $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$77,$77,$77,$77,$61,$51,$77,$77,$77,$77,$77,$77 ; D006
        FCB    $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$03,$77,$77,$77,$62,$52,$40,$77,$77,$77,$77,$77 ; D021
        FCB    $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$42,$42,$42,$42,$32,$22,$41,$30,$20,$77,$77,$77 ; D03C
        FCB    $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$43,$43,$53,$43,$32,$22,$22,$31,$21,$11,$01,$77 ; D057
        FCB    $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$98,$88,$88,$88,$32,$22,$22,$22,$22,$12,$02,$77 ; D072
        FCB    $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$A7,$A8,$A8,$A8,$32,$22,$22,$22,$22,$13,$77,$77 ; D08D
        FCB    $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$98,$88,$88,$88,$32,$22,$22,$22,$22,$13,$03,$77 ; D0A8
        FCB    $39,$39,$29,$72,$66,$36,$36,$36,$36,$36,$26,$73,$22,$22,$16,$64,$64,$33,$71,$32,$22,$22,$22,$22,$13,$77,$77 ; D0C3
        FCB    $39,$39,$29,$72,$27,$27,$27,$27,$27,$27,$27,$17,$07,$23,$53,$43,$43,$53,$70,$32,$22,$22,$22,$22,$13,$03,$77 ; D0DE
        FCB    $39,$39,$29,$72,$F8,$67,$75,$55,$35,$24,$77,$77,$37,$23,$53,$43,$43,$15,$05,$32,$22,$22,$22,$22,$13,$77,$77 ; D0F9
        FCB    $39,$39,$29,$72,$69,$F7,$57,$65,$45,$25,$04,$77,$47,$23,$53,$43,$43,$7C,$6C,$32,$22,$22,$22,$22,$13,$77,$77 ; D114
        FCB    $39,$39,$29,$72,$69,$69,$69,$74,$54,$34,$14,$77,$47,$23,$53,$43,$43,$7D,$6D,$32,$22,$22,$22,$22,$13,$10,$00 ; D12F
        FCB    $39,$39,$29,$72,$69,$F7,$57,$65,$45,$25,$04,$77,$47,$23,$53,$43,$43,$7E,$6E,$32,$22,$22,$22,$22,$13,$77,$77 ; D14A
        FCB    $39,$39,$29,$72,$F8,$67,$75,$55,$35,$24,$77,$77,$37,$23,$53,$43,$43,$15,$05,$32,$22,$22,$22,$22,$13,$77,$77 ; D165
        FCB    $39,$39,$29,$72,$27,$27,$27,$27,$27,$27,$27,$17,$07,$23,$53,$43,$43,$53,$70,$32,$22,$22,$22,$22,$13,$03,$77 ; D180
        FCB    $39,$39,$29,$72,$66,$36,$36,$36,$36,$36,$26,$49,$19,$19,$09,$64,$64,$33,$71,$32,$22,$22,$22,$22,$13,$77,$77 ; D19B
        FCB    $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$98,$88,$88,$88,$32,$22,$22,$22,$22,$13,$03,$77 ; D1B6
        FCB    $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$A7,$A8,$A8,$A8,$32,$22,$22,$22,$22,$13,$77,$77 ; D1D1
        FCB    $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$98,$88,$88,$88,$32,$22,$22,$22,$22,$38,$02,$77 ; D1EC
        FCB    $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$43,$43,$53,$43,$32,$22,$22,$58,$48,$11,$01,$77 ; D207
        FCB    $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$42,$42,$42,$42,$32,$22,$68,$30,$20,$77,$77,$77 ; D222
        FCB    $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$03,$77,$77,$77,$62,$78,$40,$77,$77,$77,$77,$77 ; D23D
        FCB    $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$77,$77,$77,$77,$61,$51,$77,$77,$77,$77,$77,$77 ; D258
        FCB    $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$03,$77,$77,$77,$60,$50,$77,$77,$77,$77,$77,$77 ; D273
        FCB    $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; D28E
        FCB    $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$03,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; D2A9
        FCB    $39,$39,$29,$72,$18,$18,$18,$18,$08,$56,$23,$32,$22,$22,$13,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; D2C4
        FCB    $39,$39,$29,$72,$46,$46,$46,$46,$28,$56,$23,$32,$22,$22,$13,$03,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; D2DF
        FCB    $39,$39,$29,$72,$18,$18,$18,$18,$08,$56,$23,$32,$22,$22,$13,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; D2FA
        FCB    $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$03,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; D315
        FCB    $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; D330
        FCB    $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$03,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; D34B
        FCB    $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77 ; D366
stage3_map
        FCB    $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$BA,$AA,$9B,$8A,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; D381
        FCB    $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$BB,$9A,$9B,$8B,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; D39C
        FCB    $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$8F,$9A,$9B,$8A,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; D3B7
        FCB    $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$9A,$9B,$8B,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; D3D2
        FCB    $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$BC,$AC,$9B,$8A,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; D3ED
        FCB    $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$BC,$AC,$9B,$8B,$B3,$99,$B3,$B3,$B3,$B3,$B3 ; D408
        FCB    $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$8F,$9A,$9B,$DC,$CC,$AC,$89,$B3,$B3,$B3,$B3 ; D423
        FCB    $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$BB,$9A,$9B,$8B,$B3,$9A,$89,$B3,$B3,$B3,$B3 ; D43E
        FCB    $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$FD,$ED,$CF,$BF,$AF,$AF,$AF,$9F,$BA,$AA,$9B,$8A,$B3,$9C,$8C,$B3,$B3,$B3,$B3 ; D459
        FCB    $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$FE,$EE,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$A9,$9B,$8B,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; D474
        FCB    $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$FE,$EE,$CF,$BF,$AF,$AF,$AF,$9F,$8F,$98,$9B,$8A,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; D48F
        FCB    $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$FD,$ED,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$A8,$9B,$8B,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; D4AA
        FCB    $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$AB,$9B,$8A,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; D4C5
        FCB    $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$AB,$9B,$8B,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; D4E0
        FCB    $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$8F,$B3,$9A,$CB,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; D4FB
        FCB    $DE,$DE,$CE,$BE,$9D,$9D,$9D,$8D,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$B3,$9C,$8C,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; D516
        FCB    $DE,$DE,$CE,$BE,$9E,$AE,$9E,$8E,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$B3,$B3,$B3,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; D531
        FCB    $DE,$DE,$CE,$BE,$9D,$9D,$9D,$8D,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$B3,$B3,$B3,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; D54C
        FCB    $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$8F,$B3,$B3,$B3,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; D567
        FCB    $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$B3,$9C,$8C,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; D582
        FCB    $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$AB,$9B,$CB,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; D59D
        FCB    $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$AB,$9B,$8B,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; D5B8
        FCB    $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$8F,$A8,$9B,$8A,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; D5D3
        FCB    $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$98,$9B,$8B,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; D5EE
        FCB    $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$98,$9B,$8A,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; D609
        FCB    $DE,$DE,$CE,$BE,$9D,$9D,$9D,$8D,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$98,$9B,$8B,$B3,$9C,$8C,$B3,$B3,$B3,$B3 ; D624
        FCB    $DE,$DE,$CE,$BE,$9E,$AE,$9E,$8E,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$8F,$A9,$9B,$8A,$B3,$9A,$89,$B3,$B3,$B3,$B3 ; D63F
        FCB    $DE,$DE,$CE,$BE,$9D,$9D,$9D,$8D,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$BA,$AA,$9B,$DC,$CC,$AC,$89,$B3,$B3,$B3,$B3 ; D65A
        FCB    $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$BB,$9A,$9B,$8A,$B3,$99,$B3,$B3,$B3,$B3,$B3 ; D675
        FCB    $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$BC,$AC,$9B,$8B,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; D690
        FCB    $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$8F,$9A,$9B,$8A,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; D6AB
        FCB    $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$FD,$ED,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$9A,$9B,$8B,$B3,$99,$B3,$B3,$B3,$B3,$B3 ; D6C6
        FCB    $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$FE,$EE,$CF,$BF,$AF,$AF,$AF,$9F,$BC,$AC,$9B,$DC,$CC,$AC,$89,$B3,$B3,$B3,$B3 ; D6E1
        FCB    $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$FE,$EE,$CF,$BF,$AF,$AF,$AF,$9F,$BD,$AD,$9B,$8B,$B3,$9A,$89,$B3,$B3,$B3,$B3 ; D6FC
        FCB    $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$FD,$ED,$CF,$BF,$AF,$AF,$AF,$9F,$8F,$CD,$9B,$8A,$B3,$9C,$8C,$B3,$B3,$B3,$B3 ; D717
        FCB    $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$9A,$9B,$8B,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; D732
        FCB    $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$D9,$9A,$9B,$8A,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; D74D
        FCB    $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$DA,$CA,$9B,$8B,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; D768
        FCB    $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$8F,$9A,$9B,$8A,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; D783
        FCB    $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$9A,$9B,$8B,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; D79E
        FCB    $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$9C,$9B,$8A,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; D7B9
        FCB    $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$B3,$9C,$8B,$B3,$B3,$B3,$B3,$B3,$B3,$B3 ; D7D4
stage4_map
        FCB    $B0,$E0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F0,$B0,$D0,$C0,$B0,$A0,$90,$80,$D6,$A0,$B0,$E2,$D5,$E2,$B0 ; D7EF
        FCB    $B0,$C0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$F0,$B0,$D0,$E0,$B0,$A0,$90,$80,$D6,$A0,$B0,$E2,$D5,$E2,$B0 ; D80A
        FCB    $B0,$E0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F0,$B0,$D0,$C0,$B0,$A0,$90,$80,$D6,$A0,$B0,$E2,$D5,$E2,$B0 ; D825
        FCB    $B0,$C0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$F0,$B0,$D0,$E0,$B0,$A0,$90,$80,$D6,$A0,$B0,$E2,$B5,$93,$85 ; D840
        FCB    $B0,$E0,$90,$80,$F0,$B0,$D0,$C0,$A7,$97,$87,$D0,$F0,$B0,$D0,$C0,$B0,$A0,$90,$80,$E6,$95,$85,$93,$A5,$B0,$E2 ; D85B
        FCB    $B0,$C0,$90,$80,$F0,$B0,$C7,$B7,$F7,$E7,$B0,$D0,$F0,$B0,$F2,$E0,$B0,$A0,$90,$80,$F0,$E2,$B0,$E0,$A0,$B0,$E2 ; D876
        FCB    $B0,$E0,$90,$80,$F0,$B0,$C7,$B7,$F7,$E7,$B0,$D0,$F0,$B0,$E2,$C0,$B0,$A0,$90,$80,$F0,$E2,$B0,$C0,$A0,$B0,$E2 ; D891
        FCB    $B0,$C0,$90,$80,$F0,$B0,$D0,$C4,$A7,$97,$87,$D0,$F0,$B0,$E2,$E0,$B0,$A0,$90,$80,$F0,$E2,$B0,$E0,$A0,$B0,$E2 ; D8AC
        FCB    $B0,$E0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F0,$B0,$E2,$C0,$B0,$A0,$90,$80,$F0,$E2,$B0,$C0,$A0,$B0,$E2 ; D8C7
        FCB    $B0,$C0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$F0,$B0,$E2,$E0,$B0,$A0,$90,$80,$F0,$E2,$B0,$E0,$A0,$B0,$E2 ; D8E2
        FCB    $B0,$E0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F0,$B0,$E2,$C0,$B0,$A0,$90,$80,$F0,$E2,$B0,$C0,$A0,$B0,$E2 ; D8FD
        FCB    $B0,$C0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$F0,$B0,$F2,$E0,$B0,$A0,$90,$80,$F0,$E2,$B0,$E0,$A0,$B0,$E2 ; D918
        FCB    $B0,$E0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F0,$B0,$D0,$C0,$B0,$A0,$90,$80,$F0,$E2,$B0,$C0,$A0,$A3,$93 ; D933
        FCB    $B0,$C0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$F0,$B0,$D0,$E0,$B0,$A0,$90,$80,$F1,$93,$E1,$C1,$A1,$C2,$B3 ; D94E
        FCB    $B0,$E0,$90,$80,$F0,$B0,$D0,$C4,$B0,$B0,$90,$80,$F0,$B0,$D0,$C0,$B0,$A0,$90,$88,$92,$81,$B2,$D3,$D2,$B3,$B3 ; D969
        FCB    $B0,$C0,$90,$80,$C6,$B6,$A6,$96,$B0,$B0,$90,$80,$F0,$B0,$D0,$E0,$B0,$A0,$90,$88,$B2,$82,$D2,$B3,$B3,$B3,$B3 ; D984
        FCB    $B0,$E0,$90,$80,$F9,$F9,$F9,$86,$B0,$B0,$90,$80,$F0,$B0,$D0,$C0,$B0,$A0,$91,$88,$81,$B2,$C3,$B3,$B3,$B3,$B3 ; D99F
        FCB    $B0,$C0,$90,$80,$C6,$B6,$A6,$96,$B0,$B0,$90,$80,$F1,$E1,$D1,$C1,$B1,$A1,$82,$81,$81,$B2,$F3,$B3,$B3,$B3,$B3 ; D9BA
        FCB    $B0,$E0,$90,$80,$F0,$B0,$D0,$C4,$B0,$B0,$90,$88,$81,$81,$81,$B2,$B2,$92,$81,$81,$81,$B2,$F4,$E3,$B3,$B3,$B3 ; D9D5
        FCB    $B0,$C0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$88,$81,$81,$81,$B2,$A2,$81,$81,$81,$81,$B2,$F5,$E4,$B3,$B3,$B3 ; D9F0
        FCB    $B0,$E0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$88,$81,$81,$B2,$81,$B2,$82,$81,$81,$81,$B2,$F6,$E5,$B3,$B3,$B3 ; DA0B
        FCB    $B0,$C0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F1,$E1,$D1,$C1,$B1,$A1,$92,$81,$81,$B2,$F5,$E4,$B3,$B3,$B3 ; DA26
        FCB    $B0,$E0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$F0,$B0,$D0,$E0,$B0,$A0,$91,$88,$81,$B2,$F4,$E3,$B3,$B3,$B3 ; DA41
        FCB    $B0,$C0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F0,$B0,$D0,$C4,$B0,$A0,$90,$88,$81,$B2,$F3,$B3,$B3,$B3,$B3 ; DA5C
        FCB    $B0,$E0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$C6,$B6,$A6,$96,$B0,$A0,$90,$88,$81,$B2,$D2,$B3,$B3,$B3,$B3 ; DA77
        FCB    $B0,$C0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F9,$F9,$F9,$86,$B0,$A0,$90,$88,$A4,$B4,$94,$B3,$B3,$B3,$B3 ; DA92
        FCB    $B0,$E0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$C6,$B6,$A6,$96,$B0,$A0,$90,$88,$A4,$94,$B3,$B3,$B3,$B3,$B3 ; DAAD
        FCB    $B0,$C0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F0,$B0,$D0,$C4,$B0,$A0,$90,$88,$B2,$B2,$C3,$B3,$B3,$B3,$B3 ; DAC8
        FCB    $B0,$E0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$F0,$B0,$D0,$C0,$B0,$A0,$90,$88,$81,$B2,$A4,$94,$B3,$B3,$B3 ; DAE3
        FCB    $B0,$C0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F0,$B0,$F2,$E0,$B0,$A0,$90,$88,$81,$81,$B2,$B2,$C3,$B3,$B3 ; DAFE
        FCB    $B0,$E0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$F0,$B0,$E2,$C0,$B0,$A0,$90,$88,$81,$81,$81,$B2,$84,$B3,$B3 ; DB19
        FCB    $B0,$C0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F0,$B0,$E2,$E0,$B0,$A0,$90,$88,$81,$81,$B2,$B2,$D3,$D2,$B3 ; DB34
        FCB    $B0,$E0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$F0,$B0,$E2,$C0,$B0,$A0,$90,$80,$F1,$E1,$D1,$C1,$B1,$A1,$C2 ; DB4F
        FCB    $B0,$C0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F0,$B0,$E2,$E0,$B0,$A0,$90,$80,$F0,$B0,$D0,$C4,$B0,$A0,$A3 ; DB6A
        FCB    $B0,$E0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$F0,$B0,$E2,$C0,$B0,$A0,$90,$80,$E6,$95,$85,$93,$A5,$A0,$B0 ; DB85
        FCB    $B0,$C0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F0,$B0,$E2,$E0,$B0,$A0,$90,$80,$D6,$A0,$B0,$E2,$B5,$93,$85 ; DBA0
        FCB    $B0,$E0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$F0,$B0,$E2,$C0,$B0,$A0,$90,$80,$D6,$A0,$B0,$F2,$D5,$E2,$B0 ; DBBB
        FCB    $B0,$C0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F0,$B0,$F2,$E0,$B0,$A0,$90,$80,$D6,$A0,$B0,$D0,$D5,$E2,$B0 ; DBD6
        FCB    $B0,$E0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$F0,$B0,$D0,$C0,$B0,$A0,$90,$80,$D6,$A0,$B0,$F2,$D5,$F2,$B0 ; DBF1
        FCB    $B0,$C0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F0,$B0,$D0,$E0,$B0,$A0,$90,$80,$D6,$A0,$B0,$F2,$D5,$D0,$B0 ; DC0C
        FCB    $B0,$E0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$F0,$B0,$D0,$C0,$B0,$A0,$90,$80,$D6,$A0,$B0,$D0,$D5,$D0,$B0 ; DC27
        FCB    $B0,$C0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F0,$B0,$D0,$E0,$B0,$A0,$90,$80,$D6,$A0,$B0,$D0,$D5,$D0,$B0 ; DC42

* Per stage (index stage_x2): pointer to that stage's 42-entry column table (69E6, 7299).
stage_overlay_tbl
        FDB    stage0_column_tbl        ; DC5D
        FDB    stage1_column_tbl        ; DC5F
        FDB    stage2_column_tbl        ; DC61
        FDB    stage3_column_tbl        ; DC63
        FDB    stage4_column_tbl        ; DC65

* ---- column overlay lists, applied by patch_cell_attrs ----
* Each list is a run of row offsets (0-26) within a column. The colour byte of those cells is written
* with bit5 (flip Y) toggled. The list ends at the first byte with bit7 set: $FF = no further cell,
* otherwise the low 7 bits are a last offset.
stage4_column_tbl
        FDB    stage4_overlay_0         ; DC67
        FDB    stage4_overlay_0         ; DC69
        FDB    stage4_overlay_0         ; DC6B
        FDB    stage4_overlay_1         ; DC6D
        FDB    stage4_overlay_2         ; DC6F
        FDB    stage4_overlay_3         ; DC71
        FDB    stage4_overlay_4         ; DC73
        FDB    stage4_overlay_5         ; DC75
        FDB    stage4_overlay_6         ; DC77
        FDB    stage4_overlay_6         ; DC79
        FDB    stage4_overlay_6         ; DC7B
        FDB    stage4_overlay_6         ; DC7D
        FDB    stage4_overlay_6         ; DC7F
        FDB    stage4_overlay_6         ; DC81
        FDB    stage4_overlay_6         ; DC83
        FDB    stage4_overlay_6         ; DC85
        FDB    stage4_overlay_6         ; DC87
        FDB    stage4_overlay_7         ; DC89
        FDB    stage4_overlay_8         ; DC8B
        FDB    stage4_overlay_9         ; DC8D
        FDB    stage4_overlay_9         ; DC8F
        FDB    stage4_overlay_10        ; DC91
        FDB    stage4_overlay_11        ; DC93
        FDB    stage4_overlay_12        ; DC95
        FDB    stage4_overlay_13        ; DC97
        FDB    stage4_overlay_14        ; DC99
        FDB    stage4_overlay_15        ; DC9B
        FDB    stage4_overlay_16        ; DC9D
        FDB    stage4_overlay_16        ; DC9F
        FDB    stage4_overlay_17        ; DCA1
        FDB    stage4_overlay_18        ; DCA3
        FDB    stage4_overlay_19        ; DCA5
        FDB    stage4_overlay_20        ; DCA7
        FDB    stage4_overlay_21        ; DCA9
        FDB    stage4_overlay_22        ; DCAB
        FDB    stage4_overlay_23        ; DCAD
        FDB    stage4_overlay_24        ; DCAF
        FDB    stage4_overlay_24        ; DCB1
        FDB    stage4_overlay_25        ; DCB3
        FDB    stage4_overlay_26        ; DCB5
        FDB    stage4_overlay_26        ; DCB7
        FDB    stage4_overlay_26        ; DCB9
stage4_overlay_0
        FCB    $FF                      ; DCBB
stage4_overlay_1
        FCB    $02,$80                  ; DCBC
stage4_overlay_2
        FCB    $06,$05,$04,$82          ; DCBE
stage4_overlay_3
        FCB    $8C                      ; DCC2
stage4_overlay_4
        FCB    $14,$93                  ; DCC3
stage4_overlay_5
        FCB    $12,$11,$90              ; DCC5
stage4_overlay_6
        FCB    $FF                      ; DCC8
stage4_overlay_7
        FCB    $16,$15,$14,$13,$88      ; DCC9
stage4_overlay_8
        FCB    $89                      ; DCCE
stage4_overlay_9
        FCB    $FF                      ; DCCF
stage4_overlay_10
        FCB    $0E,$0D,$0C,$0B,$0A,$09,$04,$83 ; DCD0
stage4_overlay_11
        FCB    $08,$04,$83              ; DCD8
stage4_overlay_12
        FCB    $84                      ; DCDB
stage4_overlay_13
        FCB    $84                      ; DCDC
stage4_overlay_14
        FCB    $06,$84                  ; DCDD
stage4_overlay_15
        FCB    $0E,$0D,$0C,$8B          ; DCDF
stage4_overlay_16
        FCB    $FF                      ; DCE3
stage4_overlay_17
        FCB    $8C                      ; DCE4
stage4_overlay_18
        FCB    $FF                      ; DCE5
stage4_overlay_19
        FCB    $02,$81                  ; DCE6
stage4_overlay_20
        FCB    $06,$05,$04,$03,$02,$01,$80 ; DCE8
stage4_overlay_21
        FCB    $80                      ; DCEF
stage4_overlay_22
        FCB    $83                      ; DCF0
stage4_overlay_23
        FCB    $81                      ; DCF1
stage4_overlay_24
        FCB    $FF                      ; DCF2
stage4_overlay_25
        FCB    $83                      ; DCF3
stage4_overlay_26
        FCB    $FF                      ; DCF4
stage3_column_tbl
        FDB    stage3_overlay_0         ; DCF5
        FDB    stage3_overlay_0         ; DCF7
        FDB    stage3_overlay_0         ; DCF9
        FDB    stage3_overlay_0         ; DCFB
        FDB    stage3_overlay_1         ; DCFD
        FDB    stage3_overlay_1         ; DCFF
        FDB    stage3_overlay_2         ; DD01
        FDB    stage3_overlay_3         ; DD03
        FDB    stage3_overlay_4         ; DD05
        FDB    stage3_overlay_5         ; DD07
        FDB    stage3_overlay_6         ; DD09
        FDB    stage3_overlay_7         ; DD0B
        FDB    stage3_overlay_8         ; DD0D
        FDB    stage3_overlay_8         ; DD0F
        FDB    stage3_overlay_8         ; DD11
        FDB    stage3_overlay_8         ; DD13
        FDB    stage3_overlay_8         ; DD15
        FDB    stage3_overlay_9         ; DD17
        FDB    stage3_overlay_10        ; DD19
        FDB    stage3_overlay_11        ; DD1B
        FDB    stage3_overlay_12        ; DD1D
        FDB    stage3_overlay_13        ; DD1F
        FDB    stage3_overlay_13        ; DD21
        FDB    stage3_overlay_13        ; DD23
        FDB    stage3_overlay_13        ; DD25
        FDB    stage3_overlay_14        ; DD27
        FDB    stage3_overlay_15        ; DD29
        FDB    stage3_overlay_16        ; DD2B
        FDB    stage3_overlay_17        ; DD2D
        FDB    stage3_overlay_18        ; DD2F
        FDB    stage3_overlay_18        ; DD31
        FDB    stage3_overlay_18        ; DD33
        FDB    stage3_overlay_18        ; DD35
        FDB    stage3_overlay_19        ; DD37
        FDB    stage3_overlay_20        ; DD39
        FDB    stage3_overlay_21        ; DD3B
        FDB    stage3_overlay_21        ; DD3D
        FDB    stage3_overlay_21        ; DD3F
        FDB    stage3_overlay_21        ; DD41
        FDB    stage3_overlay_21        ; DD43
        FDB    stage3_overlay_21        ; DD45
        FDB    stage3_overlay_21        ; DD47
stage3_overlay_0
        FCB    $FF                      ; DD49
stage3_overlay_1
        FCB    $0A,$89                  ; DD4A
stage3_overlay_2
        FCB    $FF                      ; DD4C
stage3_overlay_3
        FCB    $0A,$84                  ; DD4D
stage3_overlay_4
        FCB    $0A,$89                  ; DD4F
stage3_overlay_5
        FCB    $89                      ; DD51
stage3_overlay_6
        FCB    $FF                      ; DD52
stage3_overlay_7
        FCB    $12,$11,$89              ; DD53
stage3_overlay_8
        FCB    $FF                      ; DD56
stage3_overlay_9
        FCB    $16,$15,$14,$93          ; DD57
stage3_overlay_10
        FCB    $FF                      ; DD5B
stage3_overlay_11
        FCB    $08,$87                  ; DD5C
stage3_overlay_12
        FCB    $87                      ; DD5E
stage3_overlay_13
        FCB    $FF                      ; DD5F
stage3_overlay_14
        FCB    $05,$84                  ; DD60
stage3_overlay_15
        FCB    $FF                      ; DD62
stage3_overlay_16
        FCB    $16,$15,$14,$13,$07,$06,$05,$84 ; DD63
stage3_overlay_17
        FCB    $85                      ; DD6B
stage3_overlay_18
        FCB    $FF                      ; DD6C
stage3_overlay_19
        FCB    $84                      ; DD6D
stage3_overlay_20
        FCB    $12,$91                  ; DD6E
stage3_overlay_21
        FCB    $FF                      ; DD70
stage2_column_tbl
        FDB    stage2_overlay_0         ; DD71
        FDB    stage2_overlay_1         ; DD73
        FDB    stage2_overlay_2         ; DD75
        FDB    stage2_overlay_3         ; DD77
        FDB    stage2_overlay_4         ; DD79
        FDB    stage2_overlay_5         ; DD7B
        FDB    stage2_overlay_6         ; DD7D
        FDB    stage2_overlay_7         ; DD7F
        FDB    stage2_overlay_8         ; DD81
        FDB    stage2_overlay_9         ; DD83
        FDB    stage2_overlay_10        ; DD85
        FDB    stage2_overlay_11        ; DD87
        FDB    stage2_overlay_11        ; DD89
        FDB    stage2_overlay_11        ; DD8B
        FDB    stage2_overlay_11        ; DD8D
        FDB    stage2_overlay_12        ; DD8F
        FDB    stage2_overlay_13        ; DD91
        FDB    stage2_overlay_14        ; DD93
        FDB    stage2_overlay_15        ; DD95
        FDB    stage2_overlay_15        ; DD97
        FDB    stage2_overlay_15        ; DD99
        FDB    stage2_overlay_16        ; DD9B
        FDB    stage2_overlay_17        ; DD9D
        FDB    stage2_overlay_18        ; DD9F
        FDB    stage2_overlay_19        ; DDA1
        FDB    stage2_overlay_20        ; DDA3
        FDB    stage2_overlay_21        ; DDA5
        FDB    stage2_overlay_22        ; DDA7
        FDB    stage2_overlay_23        ; DDA9
        FDB    stage2_overlay_24        ; DDAB
        FDB    stage2_overlay_25        ; DDAD
        FDB    stage2_overlay_26        ; DDAF
        FDB    stage2_overlay_26        ; DDB1
        FDB    stage2_overlay_27        ; DDB3
        FDB    stage2_overlay_27        ; DDB5
        FDB    stage2_overlay_27        ; DDB7
        FDB    stage2_overlay_27        ; DDB9
        FDB    stage2_overlay_28        ; DDBB
        FDB    stage2_overlay_29        ; DDBD
        FDB    stage2_overlay_29        ; DDBF
        FDB    stage2_overlay_29        ; DDC1
        FDB    stage2_overlay_29        ; DDC3
stage2_overlay_0
        FCB    $8B                      ; DDC5
stage2_overlay_1
        FCB    $FF                      ; DDC6
stage2_overlay_2
        FCB    $8B                      ; DDC7
stage2_overlay_3
        FCB    $FF                      ; DDC8
stage2_overlay_4
        FCB    $8B                      ; DDC9
stage2_overlay_5
        FCB    $16,$15,$14,$13,$92      ; DDCA
stage2_overlay_6
        FCB    $8B                      ; DDCF
stage2_overlay_7
        FCB    $FF                      ; DDD0
stage2_overlay_8
        FCB    $8B                      ; DDD1
stage2_overlay_9
        FCB    $FF                      ; DDD2
stage2_overlay_10
        FCB    $8B                      ; DDD3
stage2_overlay_11
        FCB    $FF                      ; DDD4
stage2_overlay_12
        FCB    $0B,$0A,$09,$88          ; DDD5
stage2_overlay_13
        FCB    $FF                      ; DDD9
stage2_overlay_14
        FCB    $88                      ; DDDA
stage2_overlay_15
        FCB    $FF                      ; DDDB
stage2_overlay_16
        FCB    $16,$15,$14,$13,$12,$11,$90 ; DDDC
stage2_overlay_17
        FCB    $16,$15,$14,$13,$12,$11,$0E,$09,$88 ; DDE3
stage2_overlay_18
        FCB    $16,$15,$14,$13,$12,$11,$10,$0F,$0E,$81 ; DDEC
stage2_overlay_19
        FCB    $16,$15,$14,$13,$12,$11,$90 ; DDF6
stage2_overlay_20
        FCB    $81                      ; DDFD
stage2_overlay_21
        FCB    $FF                      ; DDFE
stage2_overlay_22
        FCB    $0B,$0A,$09,$08,$81      ; DDFF
stage2_overlay_23
        FCB    $02,$81                  ; DE04
stage2_overlay_24
        FCB    $0B,$0A,$09,$08,$04,$83  ; DE06
stage2_overlay_25
        FCB    $07,$85                  ; DE0C
stage2_overlay_26
        FCB    $07,$86                  ; DE0E
stage2_overlay_27
        FCB    $FF                      ; DE10
stage2_overlay_28
        FCB    $16,$15,$14,$13,$92      ; DE11
stage2_overlay_29
        FCB    $FF                      ; DE16
stage1_column_tbl
        FDB    stage1_overlay_0         ; DE17
        FDB    stage1_overlay_1         ; DE19
        FDB    stage1_overlay_2         ; DE1B
        FDB    stage1_overlay_3         ; DE1D
        FDB    stage1_overlay_3         ; DE1F
        FDB    stage1_overlay_3         ; DE21
        FDB    stage1_overlay_3         ; DE23
        FDB    stage1_overlay_3         ; DE25
        FDB    stage1_overlay_4         ; DE27
        FDB    stage1_overlay_5         ; DE29
        FDB    stage1_overlay_6         ; DE2B
        FDB    stage1_overlay_7         ; DE2D
        FDB    stage1_overlay_8         ; DE2F
        FDB    stage1_overlay_8         ; DE31
        FDB    stage1_overlay_8         ; DE33
        FDB    stage1_overlay_9         ; DE35
        FDB    stage1_overlay_10        ; DE37
        FDB    stage1_overlay_11        ; DE39
        FDB    stage1_overlay_12        ; DE3B
        FDB    stage1_overlay_13        ; DE3D
        FDB    stage1_overlay_14        ; DE3F
        FDB    stage1_overlay_15        ; DE41
        FDB    stage1_overlay_16        ; DE43
        FDB    stage1_overlay_16        ; DE45
        FDB    stage1_overlay_17        ; DE47
        FDB    stage1_overlay_18        ; DE49
        FDB    stage1_overlay_19        ; DE4B
        FDB    stage1_overlay_20        ; DE4D
        FDB    stage1_overlay_21        ; DE4F
        FDB    stage1_overlay_22        ; DE51
        FDB    stage1_overlay_23        ; DE53
        FDB    stage1_overlay_24        ; DE55
        FDB    stage1_overlay_25        ; DE57
        FDB    stage1_overlay_tail_decc ; DE59
        FDB    stage1_overlay_26        ; DE5B
        FDB    stage1_overlay_27        ; DE5D
        FDB    stage1_overlay_27        ; DE5F
        FDB    stage1_overlay_27        ; DE61
        FDB    stage1_overlay_27        ; DE63
        FDB    stage1_overlay_27        ; DE65
        FDB    stage1_overlay_27        ; DE67
        FDB    stage1_overlay_28        ; DE69
stage1_overlay_0
        FCB    $92                      ; DE6B
stage1_overlay_1
        FCB    $FF                      ; DE6C
stage1_overlay_2
        FCB    $12,$91                  ; DE6D
stage1_overlay_3
        FCB    $FF                      ; DE6F
stage1_overlay_4
        FCB    $16,$15,$14,$13,$92      ; DE70
stage1_overlay_5
        FCB    $11,$0A,$09,$88          ; DE75
stage1_overlay_6
        FCB    $FF                      ; DE79
stage1_overlay_7
        FCB    $0A,$09,$88              ; DE7A
stage1_overlay_8
        FCB    $FF                      ; DE7D
stage1_overlay_9
        FCB    $0A,$09,$88              ; DE7E
stage1_overlay_10
        FCB    $16,$15,$01,$80          ; DE81
stage1_overlay_11
        FCB    $FF                      ; DE85
stage1_overlay_12
        FCB    $12,$11,$10,$0A,$09,$08,$81 ; DE86
stage1_overlay_13
        FCB    $16,$15,$14,$13,$12,$90  ; DE8D
stage1_overlay_14
        FCB    $11,$10,$81              ; DE93
stage1_overlay_15
        FCB    $10,$0A,$09,$88          ; DE96
stage1_overlay_16
        FCB    $10,$81                  ; DE9A
stage1_overlay_17
        FCB    $10,$0A,$09,$08,$02,$81  ; DE9C
stage1_overlay_18
        FCB    $16,$15,$14,$13,$12,$0A,$09,$08,$04,$83 ; DEA2
stage1_overlay_19
        FCB    $15,$14,$13,$12,$11,$10,$07,$85 ; DEAC
stage1_overlay_20
        FCB    $16,$15,$14,$13,$12,$11,$10,$0C,$0B,$07,$86 ; DEB4
stage1_overlay_21
        FCB    $12,$0F,$0D,$07,$86      ; DEBF
stage1_overlay_22
        FCB    $0F,$8E                  ; DEC4
stage1_overlay_23
        FCB    $12,$11,$0F,$8E          ; DEC6
stage1_overlay_24
        FCB    $FF                      ; DECA
stage1_overlay_25
        FCB    $12                      ; DECB
stage1_overlay_tail_decc
        FCB    $FF                      ; DECC  a column pointer shares the tail of the preceding list
stage1_overlay_26
        FCB    $12,$91                  ; DECD
stage1_overlay_27
        FCB    $FF                      ; DECF
stage1_overlay_28
        FCB    $90                      ; DED0
stage0_column_tbl
        FDB    stage0_overlay_0         ; DED1
        FDB    stage0_overlay_0         ; DED3
        FDB    stage0_overlay_0         ; DED5
        FDB    stage0_overlay_0         ; DED7
        FDB    stage0_overlay_0         ; DED9
        FDB    stage0_overlay_1         ; DEDB
        FDB    stage0_overlay_2         ; DEDD
        FDB    stage0_overlay_3         ; DEDF
        FDB    stage0_overlay_4         ; DEE1
        FDB    stage0_overlay_5         ; DEE3
        FDB    stage0_overlay_5         ; DEE5
        FDB    stage0_overlay_6         ; DEE7
        FDB    stage0_overlay_7         ; DEE9
        FDB    stage0_overlay_7         ; DEEB
        FDB    stage0_overlay_8         ; DEED
        FDB    stage0_overlay_9         ; DEEF
        FDB    stage0_overlay_10        ; DEF1
        FDB    stage0_overlay_11        ; DEF3
        FDB    stage0_overlay_12        ; DEF5
        FDB    stage0_overlay_12        ; DEF7
        FDB    stage0_overlay_12        ; DEF9
        FDB    stage0_overlay_13        ; DEFB
        FDB    stage0_overlay_14        ; DEFD
        FDB    stage0_overlay_15        ; DEFF
        FDB    stage0_overlay_16        ; DF01
        FDB    stage0_overlay_17        ; DF03
        FDB    stage0_overlay_18        ; DF05
        FDB    stage0_overlay_19        ; DF07
        FDB    stage0_overlay_20        ; DF09
        FDB    stage0_overlay_21        ; DF0B
        FDB    stage0_overlay_21        ; DF0D
        FDB    stage0_overlay_22        ; DF0F
        FDB    stage0_overlay_23        ; DF11
        FDB    stage0_overlay_23        ; DF13
        FDB    stage0_overlay_23        ; DF15
        FDB    stage0_overlay_24        ; DF17
        FDB    stage0_overlay_25        ; DF19
        FDB    stage0_overlay_26        ; DF1B
        FDB    stage0_overlay_27        ; DF1D
        FDB    stage0_overlay_28        ; DF1F
        FDB    stage0_overlay_29        ; DF21
        FDB    stage0_overlay_29        ; DF23
stage0_overlay_0
        FCB    $FF                      ; DF25
stage0_overlay_1
        FCB    $0B,$0A,$89              ; DF26
stage0_overlay_2
        FCB    $03,$02,$81              ; DF29
stage0_overlay_3
        FCB    $16,$15,$14,$13,$12,$11,$90 ; DF2C
stage0_overlay_4
        FCB    $16,$90                  ; DF33
stage0_overlay_5
        FCB    $FF                      ; DF35
stage0_overlay_6
        FCB    $08,$87                  ; DF36
stage0_overlay_7
        FCB    $FF                      ; DF38
stage0_overlay_8
        FCB    $0B,$0A,$89              ; DF39
stage0_overlay_9
        FCB    $FF                      ; DF3C
stage0_overlay_10
        FCB    $16,$15,$14,$93          ; DF3D
stage0_overlay_11
        FCB    $0B,$0A,$89              ; DF41
stage0_overlay_12
        FCB    $FF                      ; DF44
stage0_overlay_13
        FCB    $0E,$0D,$0C,$0B,$0A,$09,$08,$05,$80 ; DF45
stage0_overlay_14
        FCB    $0E,$08,$05,$02,$01,$80  ; DF4E
stage0_overlay_15
        FCB    $06,$05,$04,$03,$02,$01,$80 ; DF54
stage0_overlay_16
        FCB    $05,$84                  ; DF5B
stage0_overlay_17
        FCB    $06,$05,$04,$83          ; DF5D
stage0_overlay_18
        FCB    $84                      ; DF61
stage0_overlay_19
        FCB    $0E,$0D,$0C,$0B,$06,$05,$04,$83 ; DF62
stage0_overlay_20
        FCB    $06,$05,$04,$83          ; DF6A
stage0_overlay_21
        FCB    $FF                      ; DF6E
stage0_overlay_22
        FCB    $13,$12,$91              ; DF6F
stage0_overlay_23
        FCB    $FF                      ; DF72
stage0_overlay_24
        FCB    $16,$15,$14,$13,$12,$11,$90 ; DF73
stage0_overlay_25
        FCB    $16,$10,$0B,$0A,$89      ; DF7A
stage0_overlay_26
        FCB    $03,$02,$81              ; DF7F
stage0_overlay_27
        FCB    $FF                      ; DF82
stage0_overlay_28
        FCB    $0B,$0A,$89              ; DF83
stage0_overlay_29
        FCB    $FF                      ; DF86
