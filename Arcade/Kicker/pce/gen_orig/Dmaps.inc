stage_map_end_tbl:
        .dbyt stage0_map
        .dbyt stage1_map
        .dbyt stage2_map
        .dbyt stage3_map
        .dbyt stage4_map
        .dbyt stage_overlay_tbl
stage0_map:
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$F3,$D3,$C3,$FF,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF
        .byte $FF,$FF,$FF,$A3,$C0,$FF,$FF,$FF,$FF,$FF,$80,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF,$A3,$FF,$FF,$FF,$F3,$D3,$C3,$FF
        .byte $FF,$FF,$FF,$A3,$B0,$A0,$A0,$A0,$A0,$A0,$90,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$95,$85,$FF,$FF,$FF,$F2,$E3,$C2,$FF
        .byte $FF,$FF,$FF,$A3,$B0,$A0,$A0,$A0,$A0,$A0,$90,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$A3,$C0,$FF,$FF,$FF,$FF,$FF,$80,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$95,$85,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$F3,$D3,$C3,$FF,$A3,$B1,$A1,$91,$81,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$A3,$B3,$93,$93,$83,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF,$A3,$B2,$A2,$92,$82,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$A3,$B4,$A4,$94,$84,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF,$A3,$FF,$FF,$D0,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$A3,$B3,$93,$93,$83,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$F3,$D3,$C3,$FF,$A3,$F1,$E1,$D1,$C1,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF,$A3,$FF,$E2,$D2,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$E0,$F4,$E4,$E4,$E4,$D4,$C4
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$C0,$FF,$FF,$FF,$FF,$FF,$80,$A3,$F0,$F5,$E5,$D5,$C5,$B5,$A5
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$B0,$A0,$A0,$A0,$A0,$A0,$90,$A3,$F0,$F6,$E6,$D6,$C6,$B6,$A6
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$B0,$A0,$A0,$A0,$A0,$A0,$90,$A3,$F0,$F6,$E7,$D7,$C7,$B7,$A6
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$C0,$FF,$FF,$FF,$FF,$FF,$80,$A3,$F0,$F5,$E8,$D8,$C5,$B5,$A5
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$E0,$F4,$E4,$E4,$E4,$D4,$C4
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$E2,$D2,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$B3,$93,$93,$83,$FF,$FF,$FF,$A3,$F1,$E1,$D1,$C1,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$B4,$A4,$94,$84,$FF,$FF,$FF,$A3,$FF,$FF,$D0,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$B3,$93,$93,$83,$FF,$FF,$FF,$A3,$B2,$A2,$92,$82,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$B1,$A1,$91,$81,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$F3,$D3,$C3,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$A3,$C0,$FF,$FF,$FF,$FF,$FF,$80,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$A3,$B0,$A0,$A0,$A0,$A0,$A0,$90,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$A3,$B0,$A0,$A0,$A0,$A0,$A0,$90,$A3,$FF,$FF,$FF,$F3,$D3,$C3,$FF,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF
        .byte $FF,$FF,$FF,$A3,$C0,$FF,$FF,$FF,$FF,$FF,$80,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF,$A3,$FF,$FF,$FF,$F3,$D3,$C3,$FF
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$F3,$D3,$C3,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$F2,$E3,$C2,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$A3,$FF,$FF,$FF,$FF,$FF,$FF,$FF
stage1_map:
        .byte $69,$69,$69,$59,$0B,$1A,$0A,$6F,$0C,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77
        .byte $69,$69,$69,$59,$6F,$1B,$6F,$6F,$1C,$0C,$77,$60,$50,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77
        .byte $69,$69,$69,$59,$0B,$1A,$0A,$6F,$1C,$0C,$77,$61,$51,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77
        .byte $69,$69,$69,$59,$6F,$1B,$6F,$6F,$0C,$77,$77,$62,$52,$40,$77,$77,$77,$77,$77,$60,$50,$77,$77,$77,$77,$77,$77
        .byte $69,$69,$69,$59,$79,$4F,$79,$79,$79,$3A,$2A,$32,$22,$41,$30,$20,$77,$77,$77,$61,$51,$77,$77,$77,$77,$77,$77
        .byte $69,$69,$69,$59,$66,$7A,$7A,$53,$7A,$3B,$2B,$32,$22,$22,$31,$5F,$77,$77,$77,$62,$52,$40,$77,$77,$77,$77,$77
        .byte $69,$69,$69,$59,$18,$18,$18,$18,$4B,$4A,$2B,$32,$22,$22,$22,$13,$5A,$5A,$5A,$32,$22,$41,$30,$20,$77,$77,$77
        .byte $69,$69,$69,$59,$46,$46,$46,$46,$28,$4A,$2B,$32,$22,$22,$22,$13,$2F,$1E,$0E,$32,$22,$22,$31,$21,$11,$01,$77
        .byte $69,$69,$69,$59,$18,$18,$18,$18,$4B,$4A,$2B,$32,$22,$22,$22,$13,$3F,$1F,$0F,$32,$22,$22,$22,$22,$12,$02,$77
        .byte $69,$69,$69,$59,$66,$43,$43,$53,$43,$3B,$2B,$32,$22,$22,$22,$13,$2F,$1E,$0E,$32,$22,$22,$22,$22,$13,$03,$77
        .byte $69,$69,$69,$59,$5A,$5A,$5A,$5A,$5A,$6A,$2B,$32,$22,$22,$22,$13,$2F,$1E,$0E,$32,$22,$22,$22,$22,$13,$77,$77
        .byte $69,$69,$69,$59,$66,$43,$43,$53,$43,$3B,$2B,$32,$22,$22,$22,$13,$2F,$1E,$0E,$32,$22,$22,$22,$22,$13,$03,$77
        .byte $69,$69,$69,$59,$5C,$5E,$4E,$4C,$3C,$4A,$2B,$32,$22,$22,$22,$13,$3D,$3D,$3D,$32,$22,$22,$22,$22,$13,$77,$77
        .byte $69,$69,$69,$59,$5D,$4D,$FF,$FF,$2C,$15,$05,$32,$22,$22,$22,$13,$2F,$1E,$0E,$32,$22,$22,$22,$22,$13,$03,$77
        .byte $69,$69,$69,$59,$5D,$4D,$FF,$FF,$5B,$7B,$6B,$32,$22,$22,$22,$13,$3F,$1F,$0F,$32,$22,$22,$22,$22,$13,$77,$77
        .byte $69,$69,$69,$59,$06,$2D,$FF,$FF,$5B,$7C,$6C,$32,$22,$22,$22,$13,$2F,$1E,$0E,$32,$22,$22,$22,$22,$13,$3E,$2E
        .byte $69,$69,$69,$59,$06,$2D,$FF,$FF,$5B,$7D,$6D,$32,$22,$22,$22,$13,$2F,$1E,$0E,$32,$22,$22,$22,$22,$13,$3E,$2E
        .byte $69,$69,$69,$59,$5D,$4D,$FF,$FF,$5B,$7E,$6E,$32,$22,$22,$22,$13,$3F,$1F,$0F,$32,$22,$22,$22,$22,$13,$77,$77
        .byte $69,$69,$69,$59,$5D,$4D,$FF,$FF,$2C,$15,$05,$32,$22,$22,$22,$13,$2F,$1E,$0E,$32,$22,$22,$22,$22,$13,$03,$77
        .byte $69,$69,$69,$59,$5C,$5E,$4E,$4C,$3C,$4A,$2B,$32,$22,$22,$22,$13,$3D,$3D,$3D,$32,$22,$22,$22,$22,$13,$77,$77
        .byte $69,$69,$69,$59,$66,$43,$43,$53,$43,$3B,$2B,$32,$22,$22,$22,$13,$2F,$1E,$0E,$32,$22,$22,$22,$22,$13,$03,$77
        .byte $69,$69,$69,$59,$5A,$5A,$5A,$5A,$5A,$6A,$2B,$32,$22,$22,$22,$13,$2F,$1E,$0E,$32,$22,$22,$22,$22,$13,$77,$77
        .byte $69,$69,$69,$59,$66,$43,$43,$53,$43,$3B,$2B,$32,$22,$22,$22,$13,$2F,$1E,$0E,$32,$22,$22,$22,$22,$13,$03,$77
        .byte $69,$69,$69,$59,$18,$18,$18,$18,$4B,$4A,$2B,$32,$22,$22,$22,$13,$3F,$1F,$0F,$32,$22,$22,$22,$22,$38,$02,$77
        .byte $69,$69,$69,$59,$46,$46,$46,$46,$28,$4A,$2B,$32,$22,$22,$22,$13,$2F,$1E,$0E,$32,$22,$22,$58,$48,$11,$01,$77
        .byte $69,$69,$69,$59,$18,$18,$18,$18,$4B,$4A,$2B,$32,$22,$22,$22,$13,$5A,$5A,$5A,$32,$22,$68,$30,$20,$77,$77,$77
        .byte $69,$69,$69,$59,$66,$7A,$7A,$53,$7A,$3B,$2B,$32,$22,$22,$58,$7F,$77,$77,$77,$62,$78,$40,$77,$77,$77,$77,$77
        .byte $69,$69,$69,$59,$79,$4F,$79,$79,$79,$3A,$2A,$32,$22,$68,$30,$20,$77,$77,$77,$61,$51,$77,$77,$77,$77,$77,$77
        .byte $69,$69,$69,$59,$6F,$1B,$6F,$6F,$0C,$77,$77,$62,$78,$40,$77,$77,$77,$77,$77,$60,$50,$77,$77,$77,$77,$77,$77
        .byte $69,$69,$69,$59,$0B,$1A,$0A,$6F,$1C,$0C,$77,$61,$51,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77
        .byte $69,$69,$69,$59,$6F,$1B,$6F,$6F,$1C,$0C,$77,$60,$50,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77
        .byte $69,$69,$69,$59,$0B,$1A,$0A,$6F,$0C,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77
        .byte $69,$69,$69,$59,$6F,$1B,$6F,$6F,$0C,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77
        .byte $69,$69,$69,$59,$0B,$1A,$0A,$6F,$1C,$0C,$77,$60,$50,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77
        .byte $69,$69,$69,$59,$6F,$1B,$6F,$6F,$1C,$0C,$77,$61,$51,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77
        .byte $69,$69,$69,$59,$0B,$1A,$0A,$6F,$0C,$77,$77,$62,$52,$40,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77
        .byte $69,$69,$69,$59,$42,$42,$42,$42,$42,$42,$42,$32,$22,$41,$30,$20,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77
        .byte $69,$69,$69,$59,$66,$43,$43,$43,$43,$53,$43,$32,$22,$22,$31,$21,$11,$01,$77,$77,$77,$77,$77,$77,$77,$77,$77
        .byte $69,$69,$69,$59,$66,$43,$43,$43,$43,$53,$43,$32,$22,$22,$22,$22,$12,$02,$77,$77,$77,$77,$77,$77,$77,$77,$77
        .byte $69,$69,$69,$59,$66,$43,$43,$43,$43,$53,$70,$32,$22,$22,$22,$22,$13,$03,$77,$77,$77,$77,$77,$77,$77,$77,$77
        .byte $69,$69,$69,$59,$66,$64,$64,$64,$64,$33,$71,$32,$22,$22,$22,$22,$13,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77
        .byte $69,$69,$69,$59,$66,$43,$43,$43,$43,$53,$70,$32,$22,$22,$22,$22,$13,$03,$77,$77,$77,$77,$77,$77,$77,$77,$77
stage2_map:
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$03,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$03,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77
        .byte $39,$39,$29,$72,$18,$18,$18,$18,$08,$56,$23,$32,$22,$22,$13,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77
        .byte $39,$39,$29,$72,$46,$46,$46,$46,$28,$56,$23,$32,$22,$22,$13,$03,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77
        .byte $39,$39,$29,$72,$18,$18,$18,$18,$08,$56,$23,$32,$22,$22,$13,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$03,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$03,$77,$77,$77,$60,$50,$77,$77,$77,$77,$77,$77
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$77,$77,$77,$77,$61,$51,$77,$77,$77,$77,$77,$77
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$03,$77,$77,$77,$62,$52,$40,$77,$77,$77,$77,$77
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$42,$42,$42,$42,$32,$22,$41,$30,$20,$77,$77,$77
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$43,$43,$53,$43,$32,$22,$22,$31,$21,$11,$01,$77
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$98,$88,$88,$88,$32,$22,$22,$22,$22,$12,$02,$77
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$A7,$A8,$A8,$A8,$32,$22,$22,$22,$22,$13,$77,$77
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$98,$88,$88,$88,$32,$22,$22,$22,$22,$13,$03,$77
        .byte $39,$39,$29,$72,$66,$36,$36,$36,$36,$36,$26,$73,$22,$22,$16,$64,$64,$33,$71,$32,$22,$22,$22,$22,$13,$77,$77
        .byte $39,$39,$29,$72,$27,$27,$27,$27,$27,$27,$27,$17,$07,$23,$53,$43,$43,$53,$70,$32,$22,$22,$22,$22,$13,$03,$77
        .byte $39,$39,$29,$72,$F8,$67,$75,$55,$35,$24,$77,$77,$37,$23,$53,$43,$43,$15,$05,$32,$22,$22,$22,$22,$13,$77,$77
        .byte $39,$39,$29,$72,$69,$F7,$57,$65,$45,$25,$04,$77,$47,$23,$53,$43,$43,$7C,$6C,$32,$22,$22,$22,$22,$13,$77,$77
        .byte $39,$39,$29,$72,$69,$69,$69,$74,$54,$34,$14,$77,$47,$23,$53,$43,$43,$7D,$6D,$32,$22,$22,$22,$22,$13,$10,$00
        .byte $39,$39,$29,$72,$69,$F7,$57,$65,$45,$25,$04,$77,$47,$23,$53,$43,$43,$7E,$6E,$32,$22,$22,$22,$22,$13,$77,$77
        .byte $39,$39,$29,$72,$F8,$67,$75,$55,$35,$24,$77,$77,$37,$23,$53,$43,$43,$15,$05,$32,$22,$22,$22,$22,$13,$77,$77
        .byte $39,$39,$29,$72,$27,$27,$27,$27,$27,$27,$27,$17,$07,$23,$53,$43,$43,$53,$70,$32,$22,$22,$22,$22,$13,$03,$77
        .byte $39,$39,$29,$72,$66,$36,$36,$36,$36,$36,$26,$49,$19,$19,$09,$64,$64,$33,$71,$32,$22,$22,$22,$22,$13,$77,$77
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$98,$88,$88,$88,$32,$22,$22,$22,$22,$13,$03,$77
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$A7,$A8,$A8,$A8,$32,$22,$22,$22,$22,$13,$77,$77
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$98,$88,$88,$88,$32,$22,$22,$22,$22,$38,$02,$77
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$43,$43,$53,$43,$32,$22,$22,$58,$48,$11,$01,$77
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$42,$42,$42,$42,$32,$22,$68,$30,$20,$77,$77,$77
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$03,$77,$77,$77,$62,$78,$40,$77,$77,$77,$77,$77
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$77,$77,$77,$77,$61,$51,$77,$77,$77,$77,$77,$77
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$03,$77,$77,$77,$60,$50,$77,$77,$77,$77,$77,$77
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$03,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77
        .byte $39,$39,$29,$72,$18,$18,$18,$18,$08,$56,$23,$32,$22,$22,$13,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77
        .byte $39,$39,$29,$72,$46,$46,$46,$46,$28,$56,$23,$32,$22,$22,$13,$03,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77
        .byte $39,$39,$29,$72,$18,$18,$18,$18,$08,$56,$23,$32,$22,$22,$13,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$03,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$03,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77
        .byte $39,$39,$29,$72,$66,$56,$56,$56,$56,$56,$23,$32,$22,$22,$13,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77
stage3_map:
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$BA,$AA,$9B,$8A,$B3,$B3,$B3,$B3,$B3,$B3,$B3
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$BB,$9A,$9B,$8B,$B3,$B3,$B3,$B3,$B3,$B3,$B3
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$8F,$9A,$9B,$8A,$B3,$B3,$B3,$B3,$B3,$B3,$B3
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$9A,$9B,$8B,$B3,$B3,$B3,$B3,$B3,$B3,$B3
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$BC,$AC,$9B,$8A,$B3,$B3,$B3,$B3,$B3,$B3,$B3
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$BC,$AC,$9B,$8B,$B3,$99,$B3,$B3,$B3,$B3,$B3
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$8F,$9A,$9B,$DC,$CC,$AC,$89,$B3,$B3,$B3,$B3
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$BB,$9A,$9B,$8B,$B3,$9A,$89,$B3,$B3,$B3,$B3
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$FD,$ED,$CF,$BF,$AF,$AF,$AF,$9F,$BA,$AA,$9B,$8A,$B3,$9C,$8C,$B3,$B3,$B3,$B3
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$FE,$EE,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$A9,$9B,$8B,$B3,$B3,$B3,$B3,$B3,$B3,$B3
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$FE,$EE,$CF,$BF,$AF,$AF,$AF,$9F,$8F,$98,$9B,$8A,$B3,$B3,$B3,$B3,$B3,$B3,$B3
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$FD,$ED,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$A8,$9B,$8B,$B3,$B3,$B3,$B3,$B3,$B3,$B3
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$AB,$9B,$8A,$B3,$B3,$B3,$B3,$B3,$B3,$B3
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$AB,$9B,$8B,$B3,$B3,$B3,$B3,$B3,$B3,$B3
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$8F,$B3,$9A,$CB,$B3,$B3,$B3,$B3,$B3,$B3,$B3
        .byte $DE,$DE,$CE,$BE,$9D,$9D,$9D,$8D,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$B3,$9C,$8C,$B3,$B3,$B3,$B3,$B3,$B3,$B3
        .byte $DE,$DE,$CE,$BE,$9E,$AE,$9E,$8E,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$B3,$B3,$B3,$B3,$B3,$B3,$B3,$B3,$B3,$B3
        .byte $DE,$DE,$CE,$BE,$9D,$9D,$9D,$8D,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$B3,$B3,$B3,$B3,$B3,$B3,$B3,$B3,$B3,$B3
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$8F,$B3,$B3,$B3,$B3,$B3,$B3,$B3,$B3,$B3,$B3
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$B3,$9C,$8C,$B3,$B3,$B3,$B3,$B3,$B3,$B3
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$AB,$9B,$CB,$B3,$B3,$B3,$B3,$B3,$B3,$B3
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$AB,$9B,$8B,$B3,$B3,$B3,$B3,$B3,$B3,$B3
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$8F,$A8,$9B,$8A,$B3,$B3,$B3,$B3,$B3,$B3,$B3
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$98,$9B,$8B,$B3,$B3,$B3,$B3,$B3,$B3,$B3
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$98,$9B,$8A,$B3,$B3,$B3,$B3,$B3,$B3,$B3
        .byte $DE,$DE,$CE,$BE,$9D,$9D,$9D,$8D,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$98,$9B,$8B,$B3,$9C,$8C,$B3,$B3,$B3,$B3
        .byte $DE,$DE,$CE,$BE,$9E,$AE,$9E,$8E,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$8F,$A9,$9B,$8A,$B3,$9A,$89,$B3,$B3,$B3,$B3
        .byte $DE,$DE,$CE,$BE,$9D,$9D,$9D,$8D,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$BA,$AA,$9B,$DC,$CC,$AC,$89,$B3,$B3,$B3,$B3
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$BB,$9A,$9B,$8A,$B3,$99,$B3,$B3,$B3,$B3,$B3
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$BC,$AC,$9B,$8B,$B3,$B3,$B3,$B3,$B3,$B3,$B3
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$8F,$9A,$9B,$8A,$B3,$B3,$B3,$B3,$B3,$B3,$B3
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$FD,$ED,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$9A,$9B,$8B,$B3,$99,$B3,$B3,$B3,$B3,$B3
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$FE,$EE,$CF,$BF,$AF,$AF,$AF,$9F,$BC,$AC,$9B,$DC,$CC,$AC,$89,$B3,$B3,$B3,$B3
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$FE,$EE,$CF,$BF,$AF,$AF,$AF,$9F,$BD,$AD,$9B,$8B,$B3,$9A,$89,$B3,$B3,$B3,$B3
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$FD,$ED,$CF,$BF,$AF,$AF,$AF,$9F,$8F,$CD,$9B,$8A,$B3,$9C,$8C,$B3,$B3,$B3,$B3
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$9A,$9B,$8B,$B3,$B3,$B3,$B3,$B3,$B3,$B3
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$D9,$9A,$9B,$8A,$B3,$B3,$B3,$B3,$B3,$B3,$B3
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$DA,$CA,$9B,$8B,$B3,$B3,$B3,$B3,$B3,$B3,$B3
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$8F,$9A,$9B,$8A,$B3,$B3,$B3,$B3,$B3,$B3,$B3
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$9A,$9B,$8B,$B3,$B3,$B3,$B3,$B3,$B3,$B3
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$9C,$9B,$8A,$B3,$B3,$B3,$B3,$B3,$B3,$B3
        .byte $DE,$DE,$CE,$BE,$EF,$DF,$DF,$DF,$DF,$DF,$CF,$BF,$AF,$AF,$AF,$9F,$B3,$B3,$9C,$8B,$B3,$B3,$B3,$B3,$B3,$B3,$B3
stage4_map:
        .byte $B0,$E0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F0,$B0,$D0,$C0,$B0,$A0,$90,$80,$D6,$A0,$B0,$E2,$D5,$E2,$B0
        .byte $B0,$C0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$F0,$B0,$D0,$E0,$B0,$A0,$90,$80,$D6,$A0,$B0,$E2,$D5,$E2,$B0
        .byte $B0,$E0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F0,$B0,$D0,$C0,$B0,$A0,$90,$80,$D6,$A0,$B0,$E2,$D5,$E2,$B0
        .byte $B0,$C0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$F0,$B0,$D0,$E0,$B0,$A0,$90,$80,$D6,$A0,$B0,$E2,$B5,$93,$85
        .byte $B0,$E0,$90,$80,$F0,$B0,$D0,$C0,$A7,$97,$87,$D0,$F0,$B0,$D0,$C0,$B0,$A0,$90,$80,$E6,$95,$85,$93,$A5,$B0,$E2
        .byte $B0,$C0,$90,$80,$F0,$B0,$C7,$B7,$F7,$E7,$B0,$D0,$F0,$B0,$F2,$E0,$B0,$A0,$90,$80,$F0,$E2,$B0,$E0,$A0,$B0,$E2
        .byte $B0,$E0,$90,$80,$F0,$B0,$C7,$B7,$F7,$E7,$B0,$D0,$F0,$B0,$E2,$C0,$B0,$A0,$90,$80,$F0,$E2,$B0,$C0,$A0,$B0,$E2
        .byte $B0,$C0,$90,$80,$F0,$B0,$D0,$C4,$A7,$97,$87,$D0,$F0,$B0,$E2,$E0,$B0,$A0,$90,$80,$F0,$E2,$B0,$E0,$A0,$B0,$E2
        .byte $B0,$E0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F0,$B0,$E2,$C0,$B0,$A0,$90,$80,$F0,$E2,$B0,$C0,$A0,$B0,$E2
        .byte $B0,$C0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$F0,$B0,$E2,$E0,$B0,$A0,$90,$80,$F0,$E2,$B0,$E0,$A0,$B0,$E2
        .byte $B0,$E0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F0,$B0,$E2,$C0,$B0,$A0,$90,$80,$F0,$E2,$B0,$C0,$A0,$B0,$E2
        .byte $B0,$C0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$F0,$B0,$F2,$E0,$B0,$A0,$90,$80,$F0,$E2,$B0,$E0,$A0,$B0,$E2
        .byte $B0,$E0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F0,$B0,$D0,$C0,$B0,$A0,$90,$80,$F0,$E2,$B0,$C0,$A0,$A3,$93
        .byte $B0,$C0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$F0,$B0,$D0,$E0,$B0,$A0,$90,$80,$F1,$93,$E1,$C1,$A1,$C2,$B3
        .byte $B0,$E0,$90,$80,$F0,$B0,$D0,$C4,$B0,$B0,$90,$80,$F0,$B0,$D0,$C0,$B0,$A0,$90,$88,$92,$81,$B2,$D3,$D2,$B3,$B3
        .byte $B0,$C0,$90,$80,$C6,$B6,$A6,$96,$B0,$B0,$90,$80,$F0,$B0,$D0,$E0,$B0,$A0,$90,$88,$B2,$82,$D2,$B3,$B3,$B3,$B3
        .byte $B0,$E0,$90,$80,$F9,$F9,$F9,$86,$B0,$B0,$90,$80,$F0,$B0,$D0,$C0,$B0,$A0,$91,$88,$81,$B2,$C3,$B3,$B3,$B3,$B3
        .byte $B0,$C0,$90,$80,$C6,$B6,$A6,$96,$B0,$B0,$90,$80,$F1,$E1,$D1,$C1,$B1,$A1,$82,$81,$81,$B2,$F3,$B3,$B3,$B3,$B3
        .byte $B0,$E0,$90,$80,$F0,$B0,$D0,$C4,$B0,$B0,$90,$88,$81,$81,$81,$B2,$B2,$92,$81,$81,$81,$B2,$F4,$E3,$B3,$B3,$B3
        .byte $B0,$C0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$88,$81,$81,$81,$B2,$A2,$81,$81,$81,$81,$B2,$F5,$E4,$B3,$B3,$B3
        .byte $B0,$E0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$88,$81,$81,$B2,$81,$B2,$82,$81,$81,$81,$B2,$F6,$E5,$B3,$B3,$B3
        .byte $B0,$C0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F1,$E1,$D1,$C1,$B1,$A1,$92,$81,$81,$B2,$F5,$E4,$B3,$B3,$B3
        .byte $B0,$E0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$F0,$B0,$D0,$E0,$B0,$A0,$91,$88,$81,$B2,$F4,$E3,$B3,$B3,$B3
        .byte $B0,$C0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F0,$B0,$D0,$C4,$B0,$A0,$90,$88,$81,$B2,$F3,$B3,$B3,$B3,$B3
        .byte $B0,$E0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$C6,$B6,$A6,$96,$B0,$A0,$90,$88,$81,$B2,$D2,$B3,$B3,$B3,$B3
        .byte $B0,$C0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F9,$F9,$F9,$86,$B0,$A0,$90,$88,$A4,$B4,$94,$B3,$B3,$B3,$B3
        .byte $B0,$E0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$C6,$B6,$A6,$96,$B0,$A0,$90,$88,$A4,$94,$B3,$B3,$B3,$B3,$B3
        .byte $B0,$C0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F0,$B0,$D0,$C4,$B0,$A0,$90,$88,$B2,$B2,$C3,$B3,$B3,$B3,$B3
        .byte $B0,$E0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$F0,$B0,$D0,$C0,$B0,$A0,$90,$88,$81,$B2,$A4,$94,$B3,$B3,$B3
        .byte $B0,$C0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F0,$B0,$F2,$E0,$B0,$A0,$90,$88,$81,$81,$B2,$B2,$C3,$B3,$B3
        .byte $B0,$E0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$F0,$B0,$E2,$C0,$B0,$A0,$90,$88,$81,$81,$81,$B2,$84,$B3,$B3
        .byte $B0,$C0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F0,$B0,$E2,$E0,$B0,$A0,$90,$88,$81,$81,$B2,$B2,$D3,$D2,$B3
        .byte $B0,$E0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$F0,$B0,$E2,$C0,$B0,$A0,$90,$80,$F1,$E1,$D1,$C1,$B1,$A1,$C2
        .byte $B0,$C0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F0,$B0,$E2,$E0,$B0,$A0,$90,$80,$F0,$B0,$D0,$C4,$B0,$A0,$A3
        .byte $B0,$E0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$F0,$B0,$E2,$C0,$B0,$A0,$90,$80,$E6,$95,$85,$93,$A5,$A0,$B0
        .byte $B0,$C0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F0,$B0,$E2,$E0,$B0,$A0,$90,$80,$D6,$A0,$B0,$E2,$B5,$93,$85
        .byte $B0,$E0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$F0,$B0,$E2,$C0,$B0,$A0,$90,$80,$D6,$A0,$B0,$F2,$D5,$E2,$B0
        .byte $B0,$C0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F0,$B0,$F2,$E0,$B0,$A0,$90,$80,$D6,$A0,$B0,$D0,$D5,$E2,$B0
        .byte $B0,$E0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$F0,$B0,$D0,$C0,$B0,$A0,$90,$80,$D6,$A0,$B0,$F2,$D5,$F2,$B0
        .byte $B0,$C0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F0,$B0,$D0,$E0,$B0,$A0,$90,$80,$D6,$A0,$B0,$F2,$D5,$D0,$B0
        .byte $B0,$E0,$90,$80,$F0,$B0,$D0,$E0,$B0,$B0,$90,$80,$F0,$B0,$D0,$C0,$B0,$A0,$90,$80,$D6,$A0,$B0,$D0,$D5,$D0,$B0
        .byte $B0,$C0,$90,$80,$F0,$B0,$D0,$C0,$B0,$B0,$90,$80,$F0,$B0,$D0,$E0,$B0,$A0,$90,$80,$D6,$A0,$B0,$D0,$D5,$D0,$B0
stage_overlay_tbl:
        .dbyt stage0_column_tbl
        .dbyt stage1_column_tbl
        .dbyt stage2_column_tbl
        .dbyt stage3_column_tbl
        .dbyt stage4_column_tbl
stage4_column_tbl:
        .dbyt stage4_overlay_0
        .dbyt stage4_overlay_0
        .dbyt stage4_overlay_0
        .dbyt stage4_overlay_1
        .dbyt stage4_overlay_2
        .dbyt stage4_overlay_3
        .dbyt stage4_overlay_4
        .dbyt stage4_overlay_5
        .dbyt stage4_overlay_6
        .dbyt stage4_overlay_6
        .dbyt stage4_overlay_6
        .dbyt stage4_overlay_6
        .dbyt stage4_overlay_6
        .dbyt stage4_overlay_6
        .dbyt stage4_overlay_6
        .dbyt stage4_overlay_6
        .dbyt stage4_overlay_6
        .dbyt stage4_overlay_7
        .dbyt stage4_overlay_8
        .dbyt stage4_overlay_9
        .dbyt stage4_overlay_9
        .dbyt stage4_overlay_10
        .dbyt stage4_overlay_11
        .dbyt stage4_overlay_12
        .dbyt stage4_overlay_13
        .dbyt stage4_overlay_14
        .dbyt stage4_overlay_15
        .dbyt stage4_overlay_16
        .dbyt stage4_overlay_16
        .dbyt stage4_overlay_17
        .dbyt stage4_overlay_18
        .dbyt stage4_overlay_19
        .dbyt stage4_overlay_20
        .dbyt stage4_overlay_21
        .dbyt stage4_overlay_22
        .dbyt stage4_overlay_23
        .dbyt stage4_overlay_24
        .dbyt stage4_overlay_24
        .dbyt stage4_overlay_25
        .dbyt stage4_overlay_26
        .dbyt stage4_overlay_26
        .dbyt stage4_overlay_26
stage4_overlay_0:
        .byte $FF
stage4_overlay_1:
        .byte $02,$80
stage4_overlay_2:
        .byte $06,$05,$04,$82
stage4_overlay_3:
        .byte $8C
stage4_overlay_4:
        .byte $14,$93
stage4_overlay_5:
        .byte $12,$11,$90
stage4_overlay_6:
        .byte $FF
stage4_overlay_7:
        .byte $16,$15,$14,$13,$88
stage4_overlay_8:
        .byte $89
stage4_overlay_9:
        .byte $FF
stage4_overlay_10:
        .byte $0E,$0D,$0C,$0B,$0A,$09,$04,$83
stage4_overlay_11:
        .byte $08,$04,$83
stage4_overlay_12:
        .byte $84
stage4_overlay_13:
        .byte $84
stage4_overlay_14:
        .byte $06,$84
stage4_overlay_15:
        .byte $0E,$0D,$0C,$8B
stage4_overlay_16:
        .byte $FF
stage4_overlay_17:
        .byte $8C
stage4_overlay_18:
        .byte $FF
stage4_overlay_19:
        .byte $02,$81
stage4_overlay_20:
        .byte $06,$05,$04,$03,$02,$01,$80
stage4_overlay_21:
        .byte $80
stage4_overlay_22:
        .byte $83
stage4_overlay_23:
        .byte $81
stage4_overlay_24:
        .byte $FF
stage4_overlay_25:
        .byte $83
stage4_overlay_26:
        .byte $FF
stage3_column_tbl:
        .dbyt stage3_overlay_0
        .dbyt stage3_overlay_0
        .dbyt stage3_overlay_0
        .dbyt stage3_overlay_0
        .dbyt stage3_overlay_1
        .dbyt stage3_overlay_1
        .dbyt stage3_overlay_2
        .dbyt stage3_overlay_3
        .dbyt stage3_overlay_4
        .dbyt stage3_overlay_5
        .dbyt stage3_overlay_6
        .dbyt stage3_overlay_7
        .dbyt stage3_overlay_8
        .dbyt stage3_overlay_8
        .dbyt stage3_overlay_8
        .dbyt stage3_overlay_8
        .dbyt stage3_overlay_8
        .dbyt stage3_overlay_9
        .dbyt stage3_overlay_10
        .dbyt stage3_overlay_11
        .dbyt stage3_overlay_12
        .dbyt stage3_overlay_13
        .dbyt stage3_overlay_13
        .dbyt stage3_overlay_13
        .dbyt stage3_overlay_13
        .dbyt stage3_overlay_14
        .dbyt stage3_overlay_15
        .dbyt stage3_overlay_16
        .dbyt stage3_overlay_17
        .dbyt stage3_overlay_18
        .dbyt stage3_overlay_18
        .dbyt stage3_overlay_18
        .dbyt stage3_overlay_18
        .dbyt stage3_overlay_19
        .dbyt stage3_overlay_20
        .dbyt stage3_overlay_21
        .dbyt stage3_overlay_21
        .dbyt stage3_overlay_21
        .dbyt stage3_overlay_21
        .dbyt stage3_overlay_21
        .dbyt stage3_overlay_21
        .dbyt stage3_overlay_21
stage3_overlay_0:
        .byte $FF
stage3_overlay_1:
        .byte $0A,$89
stage3_overlay_2:
        .byte $FF
stage3_overlay_3:
        .byte $0A,$84
stage3_overlay_4:
        .byte $0A,$89
stage3_overlay_5:
        .byte $89
stage3_overlay_6:
        .byte $FF
stage3_overlay_7:
        .byte $12,$11,$89
stage3_overlay_8:
        .byte $FF
stage3_overlay_9:
        .byte $16,$15,$14,$93
stage3_overlay_10:
        .byte $FF
stage3_overlay_11:
        .byte $08,$87
stage3_overlay_12:
        .byte $87
stage3_overlay_13:
        .byte $FF
stage3_overlay_14:
        .byte $05,$84
stage3_overlay_15:
        .byte $FF
stage3_overlay_16:
        .byte $16,$15,$14,$13,$07,$06,$05,$84
stage3_overlay_17:
        .byte $85
stage3_overlay_18:
        .byte $FF
stage3_overlay_19:
        .byte $84
stage3_overlay_20:
        .byte $12,$91
stage3_overlay_21:
        .byte $FF
stage2_column_tbl:
        .dbyt stage2_overlay_0
        .dbyt stage2_overlay_1
        .dbyt stage2_overlay_2
        .dbyt stage2_overlay_3
        .dbyt stage2_overlay_4
        .dbyt stage2_overlay_5
        .dbyt stage2_overlay_6
        .dbyt stage2_overlay_7
        .dbyt stage2_overlay_8
        .dbyt stage2_overlay_9
        .dbyt stage2_overlay_10
        .dbyt stage2_overlay_11
        .dbyt stage2_overlay_11
        .dbyt stage2_overlay_11
        .dbyt stage2_overlay_11
        .dbyt stage2_overlay_12
        .dbyt stage2_overlay_13
        .dbyt stage2_overlay_14
        .dbyt stage2_overlay_15
        .dbyt stage2_overlay_15
        .dbyt stage2_overlay_15
        .dbyt stage2_overlay_16
        .dbyt stage2_overlay_17
        .dbyt stage2_overlay_18
        .dbyt stage2_overlay_19
        .dbyt stage2_overlay_20
        .dbyt stage2_overlay_21
        .dbyt stage2_overlay_22
        .dbyt stage2_overlay_23
        .dbyt stage2_overlay_24
        .dbyt stage2_overlay_25
        .dbyt stage2_overlay_26
        .dbyt stage2_overlay_26
        .dbyt stage2_overlay_27
        .dbyt stage2_overlay_27
        .dbyt stage2_overlay_27
        .dbyt stage2_overlay_27
        .dbyt stage2_overlay_28
        .dbyt stage2_overlay_29
        .dbyt stage2_overlay_29
        .dbyt stage2_overlay_29
        .dbyt stage2_overlay_29
stage2_overlay_0:
        .byte $8B
stage2_overlay_1:
        .byte $FF
stage2_overlay_2:
        .byte $8B
stage2_overlay_3:
        .byte $FF
stage2_overlay_4:
        .byte $8B
stage2_overlay_5:
        .byte $16,$15,$14,$13,$92
stage2_overlay_6:
        .byte $8B
stage2_overlay_7:
        .byte $FF
stage2_overlay_8:
        .byte $8B
stage2_overlay_9:
        .byte $FF
stage2_overlay_10:
        .byte $8B
stage2_overlay_11:
        .byte $FF
stage2_overlay_12:
        .byte $0B,$0A,$09,$88
stage2_overlay_13:
        .byte $FF
stage2_overlay_14:
        .byte $88
stage2_overlay_15:
        .byte $FF
stage2_overlay_16:
        .byte $16,$15,$14,$13,$12,$11,$90
stage2_overlay_17:
        .byte $16,$15,$14,$13,$12,$11,$0E,$09,$88
stage2_overlay_18:
        .byte $16,$15,$14,$13,$12,$11,$10,$0F,$0E,$81
stage2_overlay_19:
        .byte $16,$15,$14,$13,$12,$11,$90
stage2_overlay_20:
        .byte $81
stage2_overlay_21:
        .byte $FF
stage2_overlay_22:
        .byte $0B,$0A,$09,$08,$81
stage2_overlay_23:
        .byte $02,$81
stage2_overlay_24:
        .byte $0B,$0A,$09,$08,$04,$83
stage2_overlay_25:
        .byte $07,$85
stage2_overlay_26:
        .byte $07,$86
stage2_overlay_27:
        .byte $FF
stage2_overlay_28:
        .byte $16,$15,$14,$13,$92
stage2_overlay_29:
        .byte $FF
stage1_column_tbl:
        .dbyt stage1_overlay_0
        .dbyt stage1_overlay_1
        .dbyt stage1_overlay_2
        .dbyt stage1_overlay_3
        .dbyt stage1_overlay_3
        .dbyt stage1_overlay_3
        .dbyt stage1_overlay_3
        .dbyt stage1_overlay_3
        .dbyt stage1_overlay_4
        .dbyt stage1_overlay_5
        .dbyt stage1_overlay_6
        .dbyt stage1_overlay_7
        .dbyt stage1_overlay_8
        .dbyt stage1_overlay_8
        .dbyt stage1_overlay_8
        .dbyt stage1_overlay_9
        .dbyt stage1_overlay_10
        .dbyt stage1_overlay_11
        .dbyt stage1_overlay_12
        .dbyt stage1_overlay_13
        .dbyt stage1_overlay_14
        .dbyt stage1_overlay_15
        .dbyt stage1_overlay_16
        .dbyt stage1_overlay_16
        .dbyt stage1_overlay_17
        .dbyt stage1_overlay_18
        .dbyt stage1_overlay_19
        .dbyt stage1_overlay_20
        .dbyt stage1_overlay_21
        .dbyt stage1_overlay_22
        .dbyt stage1_overlay_23
        .dbyt stage1_overlay_24
        .dbyt stage1_overlay_25
        .dbyt stage1_overlay_tail_decc
        .dbyt stage1_overlay_26
        .dbyt stage1_overlay_27
        .dbyt stage1_overlay_27
        .dbyt stage1_overlay_27
        .dbyt stage1_overlay_27
        .dbyt stage1_overlay_27
        .dbyt stage1_overlay_27
        .dbyt stage1_overlay_28
stage1_overlay_0:
        .byte $92
stage1_overlay_1:
        .byte $FF
stage1_overlay_2:
        .byte $12,$91
stage1_overlay_3:
        .byte $FF
stage1_overlay_4:
        .byte $16,$15,$14,$13,$92
stage1_overlay_5:
        .byte $11,$0A,$09,$88
stage1_overlay_6:
        .byte $FF
stage1_overlay_7:
        .byte $0A,$09,$88
stage1_overlay_8:
        .byte $FF
stage1_overlay_9:
        .byte $0A,$09,$88
stage1_overlay_10:
        .byte $16,$15,$01,$80
stage1_overlay_11:
        .byte $FF
stage1_overlay_12:
        .byte $12,$11,$10,$0A,$09,$08,$81
stage1_overlay_13:
        .byte $16,$15,$14,$13,$12,$90
stage1_overlay_14:
        .byte $11,$10,$81
stage1_overlay_15:
        .byte $10,$0A,$09,$88
stage1_overlay_16:
        .byte $10,$81
stage1_overlay_17:
        .byte $10,$0A,$09,$08,$02,$81
stage1_overlay_18:
        .byte $16,$15,$14,$13,$12,$0A,$09,$08,$04,$83
stage1_overlay_19:
        .byte $15,$14,$13,$12,$11,$10,$07,$85
stage1_overlay_20:
        .byte $16,$15,$14,$13,$12,$11,$10,$0C,$0B,$07,$86
stage1_overlay_21:
        .byte $12,$0F,$0D,$07,$86
stage1_overlay_22:
        .byte $0F,$8E
stage1_overlay_23:
        .byte $12,$11,$0F,$8E
stage1_overlay_24:
        .byte $FF
stage1_overlay_25:
        .byte $12
stage1_overlay_tail_decc:
        .byte $FF
stage1_overlay_26:
        .byte $12,$91
stage1_overlay_27:
        .byte $FF
stage1_overlay_28:
        .byte $90
stage0_column_tbl:
        .dbyt stage0_overlay_0
        .dbyt stage0_overlay_0
        .dbyt stage0_overlay_0
        .dbyt stage0_overlay_0
        .dbyt stage0_overlay_0
        .dbyt stage0_overlay_1
        .dbyt stage0_overlay_2
        .dbyt stage0_overlay_3
        .dbyt stage0_overlay_4
        .dbyt stage0_overlay_5
        .dbyt stage0_overlay_5
        .dbyt stage0_overlay_6
        .dbyt stage0_overlay_7
        .dbyt stage0_overlay_7
        .dbyt stage0_overlay_8
        .dbyt stage0_overlay_9
        .dbyt stage0_overlay_10
        .dbyt stage0_overlay_11
        .dbyt stage0_overlay_12
        .dbyt stage0_overlay_12
        .dbyt stage0_overlay_12
        .dbyt stage0_overlay_13
        .dbyt stage0_overlay_14
        .dbyt stage0_overlay_15
        .dbyt stage0_overlay_16
        .dbyt stage0_overlay_17
        .dbyt stage0_overlay_18
        .dbyt stage0_overlay_19
        .dbyt stage0_overlay_20
        .dbyt stage0_overlay_21
        .dbyt stage0_overlay_21
        .dbyt stage0_overlay_22
        .dbyt stage0_overlay_23
        .dbyt stage0_overlay_23
        .dbyt stage0_overlay_23
        .dbyt stage0_overlay_24
        .dbyt stage0_overlay_25
        .dbyt stage0_overlay_26
        .dbyt stage0_overlay_27
        .dbyt stage0_overlay_28
        .dbyt stage0_overlay_29
        .dbyt stage0_overlay_29
stage0_overlay_0:
        .byte $FF
stage0_overlay_1:
        .byte $0B,$0A,$89
stage0_overlay_2:
        .byte $03,$02,$81
stage0_overlay_3:
        .byte $16,$15,$14,$13,$12,$11,$90
stage0_overlay_4:
        .byte $16,$90
stage0_overlay_5:
        .byte $FF
stage0_overlay_6:
        .byte $08,$87
stage0_overlay_7:
        .byte $FF
stage0_overlay_8:
        .byte $0B,$0A,$89
stage0_overlay_9:
        .byte $FF
stage0_overlay_10:
        .byte $16,$15,$14,$93
stage0_overlay_11:
        .byte $0B,$0A,$89
stage0_overlay_12:
        .byte $FF
stage0_overlay_13:
        .byte $0E,$0D,$0C,$0B,$0A,$09,$08,$05,$80
stage0_overlay_14:
        .byte $0E,$08,$05,$02,$01,$80
stage0_overlay_15:
        .byte $06,$05,$04,$03,$02,$01,$80
stage0_overlay_16:
        .byte $05,$84
stage0_overlay_17:
        .byte $06,$05,$04,$83
stage0_overlay_18:
        .byte $84
stage0_overlay_19:
        .byte $0E,$0D,$0C,$0B,$06,$05,$04,$83
stage0_overlay_20:
        .byte $06,$05,$04,$83
stage0_overlay_21:
        .byte $FF
stage0_overlay_22:
        .byte $13,$12,$91
stage0_overlay_23:
        .byte $FF
stage0_overlay_24:
        .byte $16,$15,$14,$13,$12,$11,$90
stage0_overlay_25:
        .byte $16,$10,$0B,$0A,$89
stage0_overlay_26:
        .byte $03,$02,$81
stage0_overlay_27:
        .byte $FF
stage0_overlay_28:
        .byte $0B,$0A,$89
stage0_overlay_29:
        .byte $FF
