sfx_stream_table:
        .dbyt sfx_00
        .dbyt sfx_01
        .dbyt sfx_02
        .dbyt sfx_03
        .dbyt sfx_04
        .dbyt sfx_05
        .dbyt sfx_06
        .dbyt sfx_07
        .dbyt sfx_08
        .dbyt sfx_09
        .dbyt sfx_0a
        .dbyt sfx_0b
        .dbyt sfx_0c
        .dbyt sfx_0d
        .dbyt sfx_0e
        .dbyt sfx_0f
        .dbyt sfx_10
        .dbyt sfx_0c
        .dbyt sfx_12
        .dbyt sfx_13
        .dbyt sfx_14
        .dbyt sfx_15
        .dbyt sfx_16
        .dbyt sfx_17
music_stream_table:
        .dbyt song_0a
        .dbyt song_0b
        .dbyt song_0c
        .dbyt song_0d
        .dbyt song_1a
        .dbyt song_1b
        .dbyt song_1c
        .dbyt song_1d
        .dbyt song_2a
        .dbyt song_2b
        .dbyt song_2c
        .dbyt song_2d
        .dbyt song_3a
        .dbyt song_3b
        .dbyt song_3c
        .dbyt song_3d
        .dbyt song_4a
        .dbyt song_4b
        .dbyt song_4c
        .dbyt song_4d
        .dbyt song_5a
        .dbyt song_5b
        .dbyt song_5c
        .dbyt song_5d
        .dbyt song_6a
        .dbyt song_6b
        .dbyt song_6c
        .dbyt song_6d
        .dbyt song_7a
        .dbyt song_7b
        .dbyt song_7c
        .dbyt song_7d
        .dbyt song_8a
        .dbyt song_8b
        .dbyt song_8c
        .dbyt song_8d
        .dbyt song_9a
        .dbyt song_9b
        .dbyt song_9c
        .dbyt song_9d
        .dbyt song_aa
        .dbyt song_ab
        .dbyt song_ac
        .dbyt song_ad
        .dbyt song_ba
        .dbyt song_bb
        .dbyt song_bc
        .dbyt song_bd
        .dbyt song_ca
        .dbyt song_cb
        .dbyt song_cc
        .dbyt song_cd
        .dbyt song_da
        .dbyt song_db
        .dbyt song_dc
        .dbyt song_dd
        .dbyt song_ea
        .dbyt song_eb
        .dbyt song_ec
        .dbyt song_ed
        .dbyt song_fa
        .dbyt song_fb
        .dbyt song_fc
        .dbyt song_fd
sfx_00:
        .byte $FF
snd_unused_e5cf:
        .byte $FF
sfx_01:
        .byte $1F,$0E
        .byte $DF,$14
        .byte $9F,$02
        .byte $3F,$0C
        .byte $07,$21,$22,$23,$24,$25,$26,$27,$0E,$21,$22,$23,$24,$25,$26,$27
        .byte $0B,$21,$22,$23,$24,$25,$26,$27,$09,$21,$22,$23,$24,$25,$26,$27
        .byte $05,$21,$22,$23,$24,$25,$26,$27,$FF
sfx_02:
        .byte $1F,$0E
        .byte $3F,$02
        .byte $0C,$29,$2D,$31,$29,$2D,$31,$29,$2D,$31,$29,$2D,$31,$29,$2D,$31
        .byte $29,$2D,$31,$29,$2D,$31,$29,$2D,$31
        .byte $1F,$14
        .byte $29,$0D,$2D,$31,$29,$2D,$31,$29,$2D,$31,$29,$2D,$31,$0C,$29,$2D
        .byte $31,$29,$2D,$31,$29,$2D,$31,$29,$2D,$31,$0B,$29,$2D,$31,$29,$2D
        .byte $31,$29,$2D,$31,$29,$2D,$31,$0A,$29,$2D,$31,$29,$2D,$31,$29,$2D
        .byte $31,$29,$2D,$31,$09,$29,$2D,$31,$29,$2D,$31,$29,$2D,$31,$29,$2D
        .byte $31,$08,$29,$2D,$31,$29,$2D,$31,$29,$2D,$31,$29,$2D,$31,$07,$29
        .byte $2D,$31,$29,$2D,$31,$29,$2D,$31,$29,$2D,$31,$06,$29,$2D,$31,$29
        .byte $2D,$31,$29,$2D,$31,$29,$2D,$31,$05,$29,$2D,$31,$29,$2D,$31,$29
        .byte $2D,$31,$29,$2D,$31,$04,$29,$2D,$31,$29,$2D,$31,$29,$2D,$31,$29
        .byte $2D,$31,$03,$29,$2D,$31,$29,$2D,$31,$29,$2D,$31,$29,$2D,$31,$02
        .byte $29,$2D,$31,$29,$2D,$31,$29,$2D,$31,$29,$2D,$31,$01,$29,$2D,$31
        .byte $29,$2D,$31,$29,$2D,$31,$29,$2D,$31,$FF
sfx_03:
        .byte $1F,$0E
        .byte $DF,$14
        .byte $9F,$02
sfx_03_rep:
        .byte $3F,$05
        .byte $0A,$21,$2D,$23,$2C,$25,$2A,$26,$0A,$21,$2D,$23,$2C,$25,$2A,$26
        .byte $0B,$21,$2D,$23,$2C,$25,$2A,$26,$08,$21,$2D,$23,$2C,$25,$2A,$26
        .byte $BF,$03
        .dbyt sfx_03_rep
        .byte $FF
sfx_04:
        .byte $1F,$0E
        .byte $3F,$02
        .byte $0E,$25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$25,$34,$2B
        .byte $25,$34,$2B,$25,$34,$2B,$25,$34,$2B
        .byte $1F,$14
        .byte $0F,$25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$0E,$25,$34
        .byte $2B,$25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$0D,$25,$34,$2B,$25,$34
        .byte $2B,$25,$34,$2B,$25,$34,$2B,$0C,$25,$34,$2B,$25,$34,$2B,$25,$34
        .byte $2B,$25,$34,$2B,$0B,$25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$25,$34
        .byte $2B,$0A,$25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$09,$25
        .byte $34,$2B,$25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$08,$25,$34,$2B,$25
        .byte $34,$2B,$25,$34,$2B,$25,$34,$2B,$07,$25,$34,$2B,$25,$34,$2B,$25
        .byte $34,$2B,$25,$34,$2B,$06,$25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$25
        .byte $34,$2B,$05,$25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$04
        .byte $25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$03,$25,$34,$2B
        .byte $25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$FF
sfx_05:
        .byte $1F,$0E
        .byte $20
        .byte $3F,$05
        .byte $0A,$23
        .byte $1F,$08
        .byte $23,$27,$20,$21,$07,$23
        .byte $1F,$02
        .byte $23,$27,$20,$21,$07,$23
        .byte $1F,$01
        .byte $23,$27,$20,$0C,$21
        .byte $1F,$0F
        .byte $22,$23,$27,$20,$21,$0F,$23
        .byte $1F,$08
        .byte $23,$27,$20,$21,$FF
sfx_06:
        .byte $1F,$0E
        .byte $DF,$14
        .byte $9F,$09
        .byte $3F,$0B
        .byte $0A,$23,$25,$26,$0B,$2A,$2C,$2D,$0E,$23,$25,$26,$0C,$2A,$2C,$2D
        .byte $0D,$23,$25,$26,$0B,$2A,$2C,$2D,$0A,$23,$25,$26,$08,$2A,$2C,$2D
        .byte $FF
sfx_07:
        .byte $1F,$0E
        .byte $DF,$08
        .byte $9F,$04
        .byte $3F,$05
        .byte $0D,$2F,$2E,$2D,$2C,$2B,$2A,$29,$0B,$21,$22,$23,$24,$25,$26,$27
        .byte $0C,$2F,$2E,$2D,$2C,$2B,$2A,$29,$08,$21,$22,$23,$24,$25,$26,$27
        .byte $06,$2F,$2E,$2D,$2C,$2B,$2A,$29,$09,$2F,$2E,$2D,$2C,$2B,$2A,$29
        .byte $07,$21,$22,$23,$24,$25,$26,$27,$08,$2F,$2E,$2D,$2C,$2B,$2A,$29
        .byte $04,$21,$22,$23,$24,$25,$26,$27,$02,$2F,$2E,$2D,$2C,$2B,$2A,$29
        .byte $FF
sfx_08:
        .byte $1F,$07
        .byte $3F,$01
        .byte $09,$39,$29,$38,$28,$37,$27,$36,$26,$35,$25,$0A,$39,$29,$38,$28
        .byte $37,$27,$36,$26,$35,$25,$06,$39,$29,$38,$28,$37,$27,$36,$26,$35
        .byte $25,$09,$39,$29,$38,$28,$37,$27,$36,$26,$35,$25,$0C,$39,$29,$38
        .byte $28,$37,$27,$36,$26,$35,$25,$0E,$39,$29,$38,$28,$37,$27,$36,$26
        .byte $35,$25,$0C,$39,$29,$38,$28,$37,$27,$36,$26,$35,$25,$0E,$39,$29
        .byte $38,$28,$37,$27,$36,$26,$35,$25,$06,$39,$29,$38,$28,$37,$27,$36
        .byte $26,$35,$25,$04,$39,$29,$38,$28,$37,$27,$36,$26,$35,$25,$FF
sfx_09:
        .byte $1F,$21
        .byte $10,$E7
        .byte $3F,$14
        .byte $0E,$21,$0A,$21,$0C,$21,$0E,$21,$0F,$21,$0F,$21,$0E,$21,$0D,$21
        .byte $0C,$21,$0B,$21,$0A,$21,$09,$21,$08,$21,$07,$21,$06,$21,$05,$21
        .byte $FF
sfx_0a:
        .byte $1F,$23
        .byte $10,$E7
        .byte $3F,$05
        .byte $0F,$21,$23,$25,$20,$20,$2A,$2C,$0E,$2D,$20,$2C,$2A,$28,$26,$25
        .byte $0D,$23,$21,$FF
sfx_0b:
        .byte $1F,$10
        .byte $DF,$08
        .byte $9F,$03
        .byte $3F,$05
        .byte $0D,$23,$25,$26,$28,$2A,$2C,$2D,$09,$23,$25,$26,$28,$2A,$2C,$2D
        .byte $0E,$23,$25,$26,$28,$2A,$2C,$2D,$FF
sfx_0c:
        .byte $1F,$0E
        .byte $3F,$05
        .byte $0E,$3E,$3A,$36,$32,$2E,$2A,$26
        .byte $1F,$08
        .byte $0D,$3E,$3A,$36,$32,$2E,$2A,$26
        .byte $1F,$0E
        .byte $0C,$3E,$3A,$36,$32,$2E,$2A,$26
        .byte $1F,$08
        .byte $0B,$3E,$3A,$36,$32,$2E,$2A,$26
        .byte $1F,$0E
        .byte $0A,$3E,$3A,$36,$32,$2E,$2A,$26
        .byte $1F,$08
        .byte $09,$3E,$3A,$36,$32,$2E,$2A,$26
        .byte $1F,$0E
        .byte $08,$3E,$3A,$36,$32,$2E,$2A,$26
        .byte $1F,$08
        .byte $07,$3E,$3A,$36,$32,$2E,$2A,$26
        .byte $1F,$0E
        .byte $06,$3E,$3A,$36,$32,$2E,$2A,$26
        .byte $1F,$08
        .byte $05,$3E,$3A,$36,$32,$2E,$2A,$26
        .byte $1F,$0E
        .byte $04,$3E,$3A,$36,$32,$2E,$2A,$26
        .byte $1F,$08
        .byte $03,$3E,$3A,$36,$32,$2E,$2A,$26
        .byte $1F,$0E
        .byte $02,$3E,$3A,$36,$32,$2E,$2A,$26
        .byte $1F,$08
        .byte $01,$3E,$3A,$36,$32,$2E,$2A,$26,$FF
snd_phrase_e9d4:
        .byte $0C,$39,$29,$38,$28,$37,$27,$36,$26,$35,$25,$09,$39,$29,$38,$28
        .byte $37,$27,$36,$26,$35,$25,$0C,$39,$29,$38,$28,$37,$27,$36,$26,$35
        .byte $25,$09,$39,$29,$38,$28,$37,$27,$36,$26,$35,$25,$06,$39,$29,$38
        .byte $28,$37,$27,$36,$26,$35,$25,$04,$39,$29,$38,$28,$37,$27,$36,$26
        .byte $35,$25,$03,$39,$29,$38,$28,$37,$27,$36,$26,$35,$25,$01,$39,$29
        .byte $38,$28,$37,$27,$36,$26,$35,$25
        .byte $BF,$30
sfx_0d:
        .byte $1F,$0E
        .byte $3F,$01
        .byte $BF,$20
        .dbyt snd_phrase_e9d4
        .byte $1F,$08
        .byte $3F,$02
        .byte $BF,$20
        .dbyt snd_phrase_e9d4
        .byte $FF
sfx_0e:
        .byte $1F,$13
        .byte $9F,$04
        .byte $0A
        .byte $3F,$02
        .byte $39,$36,$33,$30,$2D,$2A,$27,$24,$21
        .byte $1F,$0D
        .byte $39,$36,$33,$30,$2D,$2A,$27,$24,$21
        .byte $1F,$07
        .byte $39,$36,$33,$30,$2D,$2A,$27,$24,$21
        .byte $1F,$01
        .byte $39,$36,$33,$30,$2D,$2A,$27,$24,$21
        .byte $1F,$0D
        .byte $21,$23,$25,$27,$29,$2B,$2D,$2F,$31,$33,$35,$37,$39
        .byte $1F,$13
        .byte $21,$23,$25,$27,$29,$2B,$2D,$2F,$31,$33,$35,$37,$39
        .byte $1F,$13
        .byte $21,$22,$23,$24,$25,$26,$27,$28,$29,$2A,$2B,$2C,$2D,$2E,$2F,$30
        .byte $31,$32,$33,$34,$35,$36,$37,$38,$39,$FF
sfx_0f:
        .byte $1F,$27
        .byte $10,$E7
        .byte $3F,$05
        .byte $0A,$21,$23,$0B,$26,$28,$0C,$2C,$0E,$2D,$2D,$2C,$2A,$28,$26,$25
        .byte $0D,$23,$21,$FF
sfx_10:
        .byte $1F,$14
        .byte $DF,$1A
        .byte $9F,$07
        .byte $3F,$01
        .byte $0D,$29,$38,$28,$27,$36,$26,$35,$25,$34,$24,$0A,$29,$38,$28,$27
        .byte $36,$26,$35,$25,$34,$24,$0D,$29,$38,$28,$27,$36,$26,$35,$25,$34
        .byte $24,$08,$29,$38,$28,$27,$36,$26,$35,$25,$34,$24,$07,$31,$22,$32
        .byte $23,$33,$24,$34,$25,$35,$26,$06,$31,$22,$32,$23,$33,$24,$34,$25
        .byte $35,$26,$05,$31,$22,$32,$23,$33,$24,$34,$25,$35,$26,$04,$31,$22
        .byte $32,$23,$33,$24,$34,$25,$35,$26
        .byte $3F,$09
        .byte $20,$20
        .byte $3F,$01
        .byte $0C,$31,$22,$32,$23,$33,$24,$34,$25,$35,$26,$08,$31,$22,$32,$23
        .byte $33,$24,$34,$25,$35,$26,$FF
sfx_12:
        .byte $1F,$23
        .byte $10,$E7
        .byte $9F,$04
        .byte $3F,$05
        .byte $0F,$21,$23
        .byte $1F,$02
        .byte $28
        .byte $10,$00
        .byte $0E,$2B,$20,$20
        .byte $3F,$03
        .byte $26,$20,$0D,$23,$21,$22,$23,$24,$25,$26,$FF
sfx_13:
        .byte $FF
sfx_14:
        .byte $1F,$2D
        .byte $10,$E7
        .byte $3F,$01
        .byte $0F,$21,$20,$22,$20,$24,$20,$26,$20,$2B,$20,$28,$20,$26,$20,$28
        .byte $20,$29
        .byte $1F,$01
        .byte $10,$00
        .byte $3F,$08
        .byte $0F,$21,$0F,$25,$0E,$29,$0D,$2D,$0A,$22,$0B,$26,$0A,$2A,$09,$2E
        .byte $08,$23,$07,$27,$06,$2B,$05,$2F,$04,$24,$03,$28,$02,$2C,$01,$30
        .byte $FF
sfx_15:
        .byte $1F,$1F
        .byte $DF,$00
        .byte $9F,$01
        .byte $3F,$08
        .byte $0D,$23,$25,$26,$28,$2A,$2C,$2D
        .byte $1F,$14
        .byte $DF,$1A
        .byte $28,$2A,$2C,$2D,$0D,$23,$25,$26,$28,$2A,$2C,$2D,$0A,$23,$25,$26
        .byte $28,$2A,$2C,$2D,$0C,$23,$25,$26,$28,$2A,$2C,$2D,$0A,$23,$25,$26
        .byte $28,$2A,$2C,$2D,$08,$23,$25,$26,$28,$2A,$2C,$2D,$FF
sfx_16:
        .byte $1F,$29
        .byte $10,$E7
        .byte $3F,$03
        .byte $0E,$39,$38,$37,$36,$35,$34,$33,$0E,$32,$31,$30,$2F,$2E,$2D,$2C
        .byte $0D,$2B,$2A,$29,$28,$27,$26,$25,$0A,$24,$23,$22,$21,$21,$21,$21
        .byte $FF
sfx_17:
        .byte $1F,$29
        .byte $10,$E7
        .byte $3F,$1A
        .byte $0F,$2D,$0D,$2C,$0E,$2B,$0F,$2A,$0F,$29,$0F,$28,$0E,$27,$0D,$26
        .byte $0C,$25,$0B,$24,$0A,$23,$09,$22,$08,$21,$07,$22,$06,$23,$05,$24
        .byte $04,$25,$03,$26,$02,$27,$01,$28,$FF
song_0a:
        .byte $FF
song_0b:
        .byte $FF
song_0c:
        .byte $FF
song_0d:
        .byte $FF
song_1a:
        .byte $1F,$0E
        .byte $3F,$0A
        .byte $07
song_1a_loop:
        .byte $7F,$01
        .byte $AA
        .byte $7F,$00
        .byte $6A,$65,$68,$6A,$8D,$8A,$88,$8A,$AF,$6F,$71,$6F,$6D,$8A,$8D,$8A
        .byte $88
        .byte $7F,$01
        .byte $AF
        .byte $7F,$00
        .byte $8F,$6D,$6F,$91,$4F,$20,$51,$20,$4F,$8D,$88,$8A,$65,$65,$88,$85
        .byte $8A,$65,$65,$88,$85
        .byte $7F,$01
        .byte $AD
        .byte $7F,$00
        .byte $8D,$6A,$6D,$AF,$8D,$8F
        .byte $7F,$01
        .byte $B4,$B1,$AF,$AD
        .byte $7F,$00
        .byte $74,$71,$74,$71,$6F,$71,$6F,$6D,$6A,$6D,$6A,$68,$85,$88,$8A,$6D
        .byte $6D,$8A,$88
        .byte $7F,$01
        .byte $AA
        .byte $7F,$00
        .byte $AA
        .byte $BF,$00
        .dbyt song_1a_loop
song_1b:
        .byte $1F,$0E
        .byte $3F,$0A
        .byte $08,$20
        .byte $9F,$01
song_1b_loop:
        .byte $AA
        .byte $1F,$06
        .byte $3E,$3D,$20,$3C
        .byte $1F,$0E
        .byte $65,$68,$6A,$8D,$8A
        .byte $1F,$06
        .byte $3E,$3D,$20,$3C,$60
        .byte $1F,$0E
        .byte $8A,$AF
        .byte $1F,$06
        .byte $3E,$3D,$20,$3C
        .byte $1F,$0E
        .byte $71,$6F,$6D,$8A,$8D
        .byte $1F,$06
        .byte $3E,$3D,$20,$3C,$60
        .byte $1F,$0E
        .byte $88,$AF
        .byte $1F,$06
        .byte $3E,$3D,$20,$3C,$60
        .byte $1F,$0E
        .byte $6D,$6F,$91,$4F,$20,$51,$20,$4F
        .byte $1F,$06
        .byte $3E,$3D,$20,$3C,$60
        .byte $1F,$0E
        .byte $88
song_1b_rep:
        .byte $8A,$65,$65
        .byte $1F,$06
        .byte $3E,$3D,$20,$3C,$60
        .byte $1F,$0E
        .byte $85
        .byte $BF,$01
        .dbyt song_1b_rep
        .byte $AD
        .byte $1F,$06
        .byte $3E,$3D,$20,$3C,$60
        .byte $1F,$0E
        .byte $6A,$6D,$AF
        .byte $1F,$06
        .byte $3E,$3D,$20,$3C,$60
        .byte $1F,$0E
        .byte $8F
        .byte $7F,$01
        .byte $B4
        .byte $1F,$06
        .byte $3E,$3D,$20,$3C,$60,$80
        .byte $1F,$0E
        .byte $AF
        .byte $1F,$06
        .byte $3E,$3D,$20,$3C,$3B,$3A,$40
        .byte $7F,$00
        .byte $80
        .byte $1F,$0E
        .byte $74,$71,$74,$71
        .byte $1F,$06
        .byte $3E,$3D,$20,$3C
        .byte $1F,$0E
        .byte $71,$6F,$6D,$6A,$6D,$6A,$68
        .byte $1F,$06
        .byte $3E,$3D,$20,$3C,$60
        .byte $1F,$0E
        .byte $88,$8A,$6D,$6D
        .byte $1F,$06
        .byte $3E,$3D,$20,$3C,$60
        .byte $1F,$0E
        .byte $88
        .byte $7F,$01
        .byte $AA
        .byte $1F,$06
        .byte $3E,$3D,$20,$3C
        .byte $1F,$0E
        .byte $60
        .byte $7F,$00
        .byte $8A
        .byte $BF,$00
        .dbyt song_1b_loop
song_1c:
        .byte $1F,$02
        .byte $3F,$0A
        .byte $08
        .byte $7F,$02
song_1c_loop:
        .byte $AA,$85,$88,$8A,$8A,$85,$88,$AA,$85,$88,$8A,$8D,$8C,$88
        .byte $BF,$00
        .dbyt song_1c_loop
song_1d:
        .byte $1F,$04
        .byte $3F,$0A
        .byte $09
song_1d_loop:
        .byte $47,$26,$20,$60,$80,$3E,$3D,$20,$3C,$3B,$20,$40,$80
        .byte $BF,$00
        .dbyt song_1d_loop
song_2a:
        .byte $FF
song_2b:
        .byte $FF
song_2c:
        .byte $FF
song_2d:
        .byte $FF
song_3a:
        .byte $FF
song_3b:
        .byte $FF
song_3c:
        .byte $FF
song_3d:
        .byte $FF
song_4b:
        .byte $9F,$01
song_4a:
        .byte $1F,$08
        .byte $09
        .byte $3F,$0E
        .byte $91,$94,$96,$94,$76,$78,$76,$74,$91,$94
        .byte $7F,$01
        .byte $91
        .byte $7F,$00
        .byte $91,$8C,$8F
        .byte $7F,$01
        .byte $D1
        .byte $7F,$00
        .byte $91,$FF
song_4c:
        .byte $1F,$08
        .byte $08
        .byte $3F,$0E
        .byte $8C,$8F,$91,$8F,$71,$73,$71,$6F,$8C,$8F
        .byte $7F,$01
        .byte $8C
        .byte $7F,$00
        .byte $8C,$87,$8A
        .byte $7F,$01
        .byte $CC
        .byte $7F,$00
        .byte $8C,$FF
song_4d:
        .byte $1F,$02
        .byte $0A
        .byte $3F,$0E
        .byte $91,$91,$94,$94,$91,$91,$8C,$8F,$B1,$8C,$8F,$D1,$80,$FF
song_5a:
        .byte $FF
song_5b:
        .byte $FF
song_5c:
        .byte $FF
song_5d:
        .byte $FF
song_6b:
        .byte $9F,$01
song_6a:
        .byte $1F,$0E
        .byte $3F,$0A
        .byte $09
        .byte $7F,$01
        .byte $99
        .byte $7F,$00
        .byte $99,$96,$96,$94,$94,$91,$94,$6F,$71,$74,$71,$8F,$8D,$8A,$8D,$AD
        .byte $FF
song_6c:
        .byte $1F,$08
        .byte $9F,$00
        .byte $3F,$0A
        .byte $0B
song_6c_rep:
        .byte $8D,$8D,$8A,$8A,$88,$88,$85,$85,$83,$83,$85,$83,$81,$83,$A1,$FF
song_6d:
        .byte $1F,$02
        .byte $3F,$0A
        .byte $09
        .byte $BF,$01
        .dbyt song_6c_rep
        .byte $FF
song_7a:
        .byte $FF
song_7b:
        .byte $FF
song_7c:
        .byte $FF
song_7d:
        .byte $FF
song_8a:
        .byte $1F,$0E
        .byte $3F,$0C
        .byte $08,$78,$7B,$78,$7B,$96,$94,$96
        .byte $7F,$01
        .byte $54,$34,$56
        .byte $7F,$00
        .byte $36,$54,$91,$8F,$6C,$6F,$71,$6F,$91,$74,$60
        .byte $7F,$01
        .byte $B4
        .byte $7F,$00
        .byte $94,$FF
song_8b:
        .byte $1F,$0E
        .byte $3F,$0C
        .byte $08,$73,$76,$73,$76,$91,$8F,$91
        .byte $7F,$01
        .byte $4F,$2F,$51
        .byte $7F,$00
        .byte $31,$4F,$8C,$8A,$67,$6A,$6C,$6A,$8C,$6F,$60
        .byte $7F,$01
        .byte $AF
        .byte $7F,$00
        .byte $8F,$FF
song_8c:
        .byte $1F,$08
        .byte $3F,$0C
        .byte $09
song_8c_rep:
        .byte $7F,$02
        .byte $8C,$8C,$8A,$8A,$88,$88,$85,$83,$6C,$6F,$71,$6F,$91,$94
        .byte $7F,$01
        .byte $B4
        .byte $7F,$00
        .byte $94,$FF
song_8d:
        .byte $1F,$02
        .byte $3F,$0C
        .byte $07
        .byte $BF,$01
        .dbyt song_8c_rep
song_9a:
        .byte $1F,$0E
        .byte $0A
        .byte $3F,$0D
        .byte $BF,$20
        .dbyt snd_phrase_eeee
        .byte $BF,$00
        .dbyt song_aa
song_9b:
        .byte $1F,$0E
        .byte $0A
        .byte $3F,$0D
        .byte $9F,$01
        .byte $BF,$20
        .dbyt snd_phrase_eeee
        .byte $BF,$00
        .dbyt song_ab
song_9c:
        .byte $1F,$0E
        .byte $3F,$0D
        .byte $0A
        .byte $9F,$01
        .byte $BF,$20
        .dbyt snd_phrase_eeee
        .byte $9F,$00
        .byte $BF,$00
        .dbyt song_ac
song_9d:
        .byte $1F,$02
        .byte $09
        .byte $3F,$0D
        .byte $BF,$20
        .dbyt snd_phrase_eeee
        .byte $BF,$00
        .dbyt song_ad
snd_phrase_eeee:
        .byte $6F,$72,$74,$76
        .byte $7F,$01
        .byte $06,$5B,$07,$5B,$08,$5B,$0A,$5B,$9B,$06,$59,$07,$59,$08,$59,$0A
        .byte $59,$99,$05,$56,$06,$56,$07,$56,$08,$56,$09,$76,$0A,$76,$0B
        .byte $7F,$00
        .byte $96,$74,$72
        .byte $3F,$0F
        .byte $74,$79,$74,$72,$8F,$8D
        .byte $7F,$01
        .byte $06,$4F,$07,$4F,$08,$4F,$0A,$4F,$AF,$8F
        .byte $7F,$00
        .byte $8F,$80
        .byte $BF,$30
song_ab:
        .byte $9F,$01
        .byte $20
song_aa:
        .byte $1F,$09
        .byte $3F,$0B
        .byte $08,$E0,$E0
song_aa_loop:
        .byte $80,$9B,$9B,$9B,$7B,$7E,$7B,$79,$96,$99,$7B,$7E,$7B,$79,$96,$99
        .byte $7B,$7E,$7B,$79,$96,$99,$80,$94,$96,$99
        .byte $7F,$01
        .byte $94
        .byte $7F,$00
        .byte $74,$76,$94,$92,$6F,$72,$60,$72,$8F,$8D,$8F,$8F,$8A,$8D
        .byte $7F,$01
        .byte $B4
        .byte $7F,$00
        .byte $94,$6F,$72
        .byte $7F,$01
        .byte $94
        .byte $7F,$00
        .byte $94,$92,$94
        .byte $7F,$01
        .byte $B6
        .byte $7F,$00
        .byte $96,$74,$76
        .byte $7F,$01
        .byte $B9,$99
        .byte $7F,$00
        .byte $99,$7B,$79,$76,$74,$72,$74,$72,$6F,$6D,$6F,$72,$6D,$8F,$92,$94
        .byte $7F,$01
        .byte $52
        .byte $7F,$00
        .byte $32
        .byte $7F,$01
        .byte $54
        .byte $7F,$00
        .byte $34,$52,$8D,$92
        .byte $7F,$01
        .byte $AF
        .byte $7F,$00
        .byte $AF,$80,$9B,$9B,$9B,$7B,$7E,$7B,$79,$96,$99,$7B,$7E,$7B,$79,$96
        .byte $99,$7B,$7E,$7B,$79,$96,$99,$80,$94,$96,$99,$94,$76,$79,$94,$92
        .byte $94,$52,$20,$54,$20,$52,$8F,$8D,$8F,$92,$94,$92
        .byte $7F,$01
        .byte $B6
        .byte $7F,$00
        .byte $96,$99
        .byte $7F,$01
        .byte $9B
        .byte $7F,$00
        .byte $9B,$99,$96
        .byte $7F,$01
        .byte $B4
        .byte $7F,$00
        .byte $94,$99
        .byte $7F,$01
        .byte $B6,$96
        .byte $7F,$00
        .byte $96,$B2,$94,$96
        .byte $7F,$01
        .byte $99
        .byte $7F,$00
        .byte $99,$96,$99,$7B,$79,$7B,$79,$9B,$9E
        .byte $7F,$01
        .byte $BB
        .byte $7F,$00
        .byte $BB
        .byte $BF,$00
        .dbyt song_aa_loop
song_ac:
        .byte $1F,$07
        .byte $09
        .byte $3F,$0B
        .byte $20
        .byte $7F,$02
        .byte $87,$67,$67,$82,$85,$87,$67,$67,$82,$85,$87,$67,$67,$82,$85,$87
        .byte $67,$67,$82,$85
song_ac_rep:
        .byte $87,$67,$67,$82,$85,$87,$67,$67,$82,$85
        .byte $BF,$01
        .dbyt song_ac_rep
        .byte $8C,$6C,$6C,$8A,$8C,$6E,$6E,$8C,$8A,$85,$8C,$8A,$87,$85,$67,$67
        .byte $8A,$87,$85,$8C,$6C,$6C,$8A,$8C,$8E,$8C,$8A,$85,$87,$67,$67,$82
        .byte $85,$87,$87,$82,$85
        .byte $1F,$06
        .byte $A0,$09,$3E,$3D,$20,$3C,$60,$80,$A0,$3E,$3D,$20,$3C,$60,$80,$A0
        .byte $3E,$3D,$20,$3C,$60,$A0,$3E,$3D,$20,$3C,$60,$3E,$3D,$20,$3C,$60
        .byte $09,$80
        .byte $1F,$07
song_ac_rep2:
        .byte $87,$67,$67,$82,$85
        .byte $BF,$03
        .dbyt song_ac_rep2
        .byte $8C,$6C,$6C,$8A,$8C,$6E,$6E,$8C,$8A,$85,$8C,$8A,$87,$85,$67,$67
        .byte $8A,$87,$85,$87,$67,$67,$8A,$8C,$85,$87,$8A,$85,$67,$65,$67,$65
        .byte $87,$8A
        .byte $7F,$01
        .byte $A7
        .byte $7F,$00
        .byte $A7,$8C,$6C,$6C,$8A,$8C,$8E,$91,$8E,$91,$93,$8E,$93,$8E
        .byte $7F,$01
        .byte $B3
        .byte $7F,$00
        .byte $B3
        .byte $7F,$02
        .byte $BF,$00
        .dbyt song_ac_rep
song_ad:
        .byte $1F,$01
        .byte $07
        .byte $3F,$0B
        .byte $87,$67,$67,$82,$85,$87,$67,$67,$82,$85,$87,$67,$67,$82,$85,$87
        .byte $67,$67,$82,$85
song_ad_rep:
        .byte $87,$67,$67,$82,$85,$87,$67,$67,$82,$85
        .byte $BF,$01
        .dbyt song_ad_rep
        .byte $8C,$6C,$6C,$8A,$8C,$6E,$6E,$8C,$8A,$85,$8C,$8A,$87,$85,$67,$67
        .byte $8A,$87,$85,$8C,$6C,$6C,$8A,$8C,$8E,$8C,$8A,$85,$87,$67,$67,$82
        .byte $85,$87,$87,$82,$85
        .byte $1F,$04
        .byte $A0,$09,$3E,$3D,$20,$3C,$60,$80,$A0,$3E,$3D,$20,$3C,$60,$80,$A0
        .byte $3E,$3D,$20,$3C,$60,$A0,$3E,$3D,$20,$3C,$60,$3E,$3D,$20,$3C,$60
        .byte $07,$80
        .byte $1F,$01
song_ad_rep2:
        .byte $87,$67,$67,$82,$85
        .byte $BF,$03
        .dbyt song_ad_rep2
        .byte $8C,$6C,$6C,$8A,$8C,$6E,$6E,$8C,$8A,$85,$8C,$8A,$87,$85,$67,$67
        .byte $8A,$87,$85,$87,$67,$67,$8A,$8C,$85,$87,$8A,$85,$67,$65,$67,$65
        .byte $87,$8A
        .byte $7F,$01
        .byte $A7
        .byte $7F,$00
        .byte $A7,$8C,$6C,$6C,$8A,$8C,$8E,$91,$8E,$91,$93,$8E,$93,$8E
        .byte $7F,$01
        .byte $B3
        .byte $7F,$00
        .byte $B3
        .byte $7F,$02
        .byte $BF,$00
        .dbyt song_ad_rep
song_ba:
        .byte $FF
song_bb:
        .byte $FF
song_bc:
        .byte $FF
song_bd:
        .byte $FF
song_cb:
        .byte $9F,$01
song_ca:
        .byte $1F,$09
        .byte $3F,$0B
        .byte $08
song_ca_loop:
        .byte $9B,$7E,$7B,$99,$96,$7B,$79,$96,$94,$92,$74,$76,$99,$94,$92
        .byte $7F,$01
        .byte $8F
        .byte $7F,$00
        .byte $6F,$72,$8F,$8D,$6A,$6D,$6A,$6D,$8F,$6A,$6D,$6A,$6D,$8F,$6A,$6D
        .byte $8F
        .byte $7F,$01
        .byte $92
        .byte $7F,$00
        .byte $72,$76,$94,$92,$8F,$92,$8F,$8D
        .byte $7F,$01
        .byte $AA,$8D,$8F,$B2,$8F
        .byte $7F,$00
        .byte $8D
        .byte $7F,$01
        .byte $B2
        .byte $7F,$00
        .byte $92,$94
        .byte $7F,$01
        .byte $B6
        .byte $7F,$00
        .byte $B6,$79,$76,$74,$72,$6F,$72,$6F,$6D,$6F,$72,$60,$72,$8F,$8D
        .byte $7F,$01
        .byte $AF,$8A,$8D,$AF
        .byte $7F,$00
        .byte $AF
        .byte $BF,$00
        .dbyt song_ca_loop
song_cc:
        .byte $1F,$07
        .byte $09
        .byte $3F,$0B
song_cc_loop:
        .byte $7F,$02
        .byte $87,$67,$67,$82,$85,$87,$67,$67,$82,$85,$87,$67,$67,$82,$85
        .byte $7F,$00
        .byte $87,$8A,$87,$85
        .byte $BF,$00
        .dbyt song_cc_loop
song_cd:
        .byte $1F,$01
        .byte $06
        .byte $3F,$0B
        .byte $BF,$00
        .dbyt song_cc_loop
song_db:
        .byte $9F,$01
        .byte $20
song_da:
        .byte $1F,$0E
        .byte $3F,$0A
        .byte $09
song_da_loop:
        .byte $8C,$8C,$8F,$8F,$91,$91,$94,$94
        .byte $7F,$01
        .byte $96
        .byte $7F,$00
        .byte $76,$78,$96,$94
        .byte $7F,$01
        .byte $91
        .byte $7F,$00
        .byte $71,$74,$91,$8F,$6C,$6C,$8C,$8F,$8F,$91,$71,$71,$94,$94,$76,$78
        .byte $76,$74,$71,$74,$71,$6F,$6C,$6F,$6C,$6A,$6C,$6F,$6C,$6A
        .byte $7F,$01
        .byte $88
        .byte $7F,$00
        .byte $68,$68,$8A,$AF
        .byte $7F,$01
        .byte $AC
        .byte $7F,$00
        .byte $8C
        .byte $7F,$01
        .byte $8A
        .byte $7F,$00
        .byte $6A,$6C,$8A,$88
        .byte $7F,$01
        .byte $8A
        .byte $7F,$00
        .byte $6A,$6C,$8A,$88
        .byte $7F,$01
        .byte $88
        .byte $7F,$00
        .byte $68,$68,$8A,$B1
        .byte $7F,$01
        .byte $AC
        .byte $7F,$00
        .byte $8C,$6A,$8A,$6C,$8F,$91,$6F,$8F,$71,$94,$96
        .byte $BF,$00
        .dbyt song_da_loop
song_dc:
        .byte $1F,$0E
        .byte $08
        .byte $3F,$0A
song_dc_loop:
        .byte $87,$87,$8A,$8A,$8C,$8C,$8F,$8F
        .byte $7F,$01
        .byte $91
        .byte $7F,$00
        .byte $71,$73,$91,$8F
        .byte $7F,$01
        .byte $8C
        .byte $7F,$00
        .byte $6C,$6F,$8C,$8A,$67,$67,$87,$8A,$8A,$6C,$6C,$8C,$8F,$8F,$71,$73
        .byte $71,$6F,$6C,$6F,$6C,$6A,$67,$6A,$67,$65,$67,$6A,$67,$65
        .byte $7F,$01
        .byte $83
        .byte $7F,$00
        .byte $63,$63,$85,$AA
        .byte $7F,$01
        .byte $A7
        .byte $7F,$00
        .byte $87
        .byte $7F,$01
        .byte $85
        .byte $7F,$00
        .byte $65,$67,$85,$83
        .byte $7F,$01
        .byte $85
        .byte $7F,$00
        .byte $65,$67,$85,$83
        .byte $7F,$01
        .byte $83
        .byte $7F,$00
        .byte $63,$63,$87,$AC
        .byte $7F,$01
        .byte $A7
        .byte $7F,$00
        .byte $87,$65,$85,$67,$8A,$8C,$6A,$8A,$6C,$8F,$91
        .byte $BF,$00
        .dbyt song_dc_loop
song_dd:
        .byte $1F,$03
        .byte $0C
        .byte $3F,$0A
        .byte $7F,$02
song_dd_loop:
        .byte $92,$99,$92,$99,$92,$99,$92,$99,$8B,$92,$8B,$92,$8B,$92,$8B,$92
        .byte $92,$99,$92,$99,$92,$99,$92,$99,$8B,$92,$8B,$92,$8D,$96,$8D,$96
        .byte $8F,$96,$8A,$96,$8F,$96,$6F,$6E,$6D,$6C,$8B,$92,$86,$92,$8B,$92
        .byte $86,$92,$8F,$96,$8A,$96,$8F,$96,$6F,$6E,$6D,$6C,$8B,$72,$72,$8B
        .byte $72,$72,$8D,$74,$74,$8D,$74,$74
        .byte $BF,$00
        .dbyt song_dd_loop
song_ea:
        .byte $1F,$0E
        .byte $3F,$06
        .byte $20,$07
song_ea_rep:
        .byte $9B,$9D,$99,$9B,$96,$79,$79,$96,$B4,$96,$99,$94,$96,$99,$94,$96
        .byte $BF,$01
        .dbyt song_ea_rep
        .byte $91,$94,$91,$94,$B6,$B4,$B6,$B8,$B6,$B4,$B1,$B4,$AF,$B4,$AD,$B4
        .byte $B6,$B4
        .byte $7F,$01
        .byte $D1
        .byte $7F,$00
        .byte $B1,$8F,$91
        .byte $7F,$01
        .byte $B4
        .byte $7F,$00
        .byte $B4,$B1,$B4
        .byte $7F,$01
        .byte $B6
        .byte $7F,$00
        .byte $B6,$B6,$94,$96
        .byte $7F,$01
        .byte $D9,$B9
        .byte $7F,$00
        .byte $B9,$BB,$79,$40,$7B,$40,$79,$B6,$B4,$B1,$B4,$B6,$B9,$94,$96,$99
        .byte $96,$B6,$B6
        .byte $7F,$01
        .byte $D6,$B6
        .byte $7F,$00
        .byte $B6
        .byte $BF,$00
        .dbyt song_ea_rep
song_eb:
        .byte $1F,$0E
        .byte $3F,$06
        .byte $07,$20
        .byte $9F,$01
song_eb_rep:
        .byte $9B,$9D,$99,$9B
        .byte $1F,$04
        .byte $3E,$3D,$20,$3C,$60
        .byte $1F,$0E
        .byte $79,$79,$96,$B4,$96,$99,$94
        .byte $1F,$06
        .byte $3E,$3D,$20,$3C,$60
        .byte $1F,$0E
        .byte $99,$94,$96
        .byte $BF,$01
        .dbyt song_eb_rep
        .byte $91,$94,$91,$94
        .byte $1F,$04
        .byte $3E,$3D,$20,$3C,$60,$80
        .byte $1F,$0E
        .byte $B4,$B6,$B8
        .byte $1F,$06
        .byte $3E,$3D,$20,$3C,$60,$80
        .byte $1F,$0E
        .byte $B4,$B1,$B4
        .byte $1F,$04
        .byte $3E,$3D,$20,$3C,$60,$80
        .byte $1F,$0E
        .byte $B4,$AD,$B4
        .byte $1F,$06
        .byte $3E,$3D,$20,$3C,$60,$80
        .byte $1F,$0E
        .byte $B4
        .byte $7F,$01
        .byte $D1
        .byte $1F,$04
        .byte $3E,$3D,$20,$3C
        .byte $1F,$0E
        .byte $71,$91,$8F,$91
        .byte $7F,$01
        .byte $B4
        .byte $7F,$00
        .byte $B4
        .byte $1F,$04
        .byte $3E,$3D,$20,$3C
        .byte $1F,$0E
        .byte $91
        .byte $7F,$00
        .byte $71,$B4
        .byte $7F,$01
        .byte $D6
        .byte $1F,$04
        .byte $3E,$3D,$20,$3C
        .byte $1F,$0E
        .byte $96
        .byte $7F,$00
        .byte $76,$94,$96
        .byte $7F,$01
        .byte $D9
        .byte $1F,$04
        .byte $3E,$3D,$20,$3C
        .byte $1F,$0E
        .byte $99,$B9
        .byte $7F,$00
        .byte $79,$BB,$79,$40,$7B,$40,$79
        .byte $1F,$04
        .byte $3E,$3D,$20,$3C,$60,$80
        .byte $1F,$0E
        .byte $B4,$B1,$B4
        .byte $1F,$06
        .byte $3E,$3D,$20,$3C,$60,$80
        .byte $1F,$0E
        .byte $B9,$94,$96,$99,$96
        .byte $1F,$04
        .byte $3E,$3D,$20,$3C,$60
        .byte $1F,$0E
        .byte $80,$B6
        .byte $7F,$01
        .byte $D6
        .byte $7F,$00
        .byte $1F,$06
        .byte $3E,$3D,$20,$3C,$60
        .byte $1F,$0E
        .byte $80,$A0
        .byte $BF,$00
        .dbyt song_eb_rep
song_ec:
        .byte $1F,$02
        .byte $3F,$06
        .byte $09
song_ec_rep:
        .byte $B6,$B4,$B3,$B1,$94,$91,$96,$91,$94,$91,$96,$91
        .byte $BF,$01
        .dbyt song_ec_rep
song_ec_rep2:
        .byte $B1,$B1,$AA,$AF
        .byte $BF,$07
        .dbyt song_ec_rep2
        .byte $96,$98,$96,$94,$B6,$91,$94,$96,$91,$94,$96
        .byte $7F,$01
        .byte $B9
        .byte $7F,$00
        .byte $B9,$BB,$B9,$B6,$B4,$96,$91,$94,$95
        .byte $7F,$01
        .byte $B6
        .byte $7F,$00
        .byte $B6
        .byte $BF,$00
        .dbyt song_ec_rep
song_ed:
        .byte $1F,$04
        .byte $3F,$06
        .byte $08
song_ed_loop:
        .byte $47,$46,$45,$46,$80,$A0,$5E,$5D,$40,$5C,$5B,$5A,$60,$A0
        .byte $BF,$00
        .dbyt song_ed_loop
song_fa:
        .byte $1F,$09
        .byte $3F,$0A
        .byte $07
song_fa_loop:
        .byte $7F,$01
        .byte $B7
        .byte $7F,$00
        .byte $97,$99
        .byte $7F,$01
        .byte $BB
        .byte $7F,$00
        .byte $9B,$99,$9B,$7B,$7E,$9B,$99,$76,$79,$7B,$79,$96,$94
        .byte $7F,$01
        .byte $B6
        .byte $7F,$00
        .byte $96,$94,$71,$74,$76,$74,$91,$8F,$91,$71,$6F,$91,$94,$96,$76,$74
        .byte $96,$99,$7B,$7B,$7B,$7B,$99,$99,$96,$96,$99,$99,$9B,$7B,$79,$9B
        .byte $9E
        .byte $7F,$01
        .byte $BB
        .byte $7F,$00
        .byte $99,$96,$94,$74,$71,$8F,$91,$94,$91,$94,$96,$79,$76,$79,$7D,$9B
        .byte $99,$96,$94,$92,$91
song_fa_rep:
        .byte $7F,$01
        .byte $B2
        .byte $7F,$00
        .byte $92,$8F
        .byte $7F,$01
        .byte $B4
        .byte $7F,$00
        .byte $94,$91,$96,$76,$74,$96,$99,$9B,$99,$96,$94
        .byte $7F,$01
        .byte $B2
        .byte $7F,$00
        .byte $92,$8F,$92,$94,$96,$99
        .byte $7F,$01
        .byte $9B
        .byte $7F,$00
        .byte $7B,$79,$76,$79,$7B,$7E
        .byte $7F,$01
        .byte $BB
        .byte $7F,$00
        .byte $9B,$80
        .byte $BF,$01
        .dbyt song_fa_rep
        .byte $BF,$00
        .dbyt song_fa_loop
song_fb:
        .byte $1F,$09
        .byte $3F,$0A
        .byte $05
        .byte $9F,$01
        .byte $20
        .byte $7F,$01
song_fb_loop:
        .byte $B7,$07,$3A,$39,$20,$38,$05,$60
        .byte $7F,$00
        .byte $99
        .byte $7F,$01
        .byte $BB,$07,$3A,$39,$20,$38,$05,$60
        .byte $7F,$00
        .byte $97,$9B,$7B,$7E,$07,$3A,$39,$20,$38,$05,$60,$99,$76,$79,$7B,$79
        .byte $07,$3A,$39,$20,$38,$05,$60,$94
        .byte $7F,$01
        .byte $B6,$07,$3A,$39,$20,$38,$05,$60
        .byte $7F,$00
        .byte $94,$71,$74,$76,$74,$07,$3A,$39,$20,$38,$05,$60,$8F,$91,$71,$6F
        .byte $07,$3A,$39,$20,$38,$05,$60,$94,$96,$76,$74,$07,$3A,$39,$20,$38
        .byte $05,$60,$99,$7B,$7B,$7B,$7B,$07,$3A,$39,$20,$38,$05,$60,$99,$96
        .byte $96,$07,$3A,$39,$20,$38,$05,$60,$99,$9B,$7B,$79,$07,$3A,$39,$20
        .byte $38,$05,$60,$9E
        .byte $7F,$01
        .byte $BB,$07,$3A,$39,$20,$38,$05,$60
        .byte $7F,$00
        .byte $96,$94,$74,$71,$07,$3A,$39,$20,$38,$05,$60,$91,$94,$91,$07,$3A
        .byte $39,$20,$38,$60,$3A,$39,$20,$38,$05,$60,$79,$76,$79,$7D,$07,$3A
        .byte $39,$20,$38,$05,$60,$99,$96,$94,$07,$3A,$39,$20,$38,$60,$3A,$39
        .byte $20,$38,$05,$60
        .byte $7F,$01
song_fb_rep:
        .byte $B2,$07,$3A,$39,$20,$38,$05,$60
        .byte $7F,$00
        .byte $8F
        .byte $7F,$01
        .byte $B4,$07,$3A,$39,$20,$38,$05,$60
        .byte $7F,$00
        .byte $91,$96,$76,$74,$07,$3A,$39,$20,$38,$60,$3A,$39,$20,$38,$05,$60
        .byte $9B,$99,$07,$3A,$39,$20,$38,$05,$60,$94
        .byte $7F,$01
        .byte $B2,$07,$3A,$39,$20,$38,$05,$60
        .byte $7F,$00
        .byte $8F,$92,$94,$07,$3A,$39,$20,$38,$05,$60,$99
        .byte $7F,$01
        .byte $9B
        .byte $7F,$00
        .byte $7B,$79,$07,$3A,$39,$20,$38,$05,$60,$7B,$7E
        .byte $7F,$01
        .byte $BB,$07,$3A,$39,$20,$38,$60,$3A,$39,$20,$38,$05,$60
        .byte $BF,$01
        .dbyt song_fb_rep
        .byte $BF,$00
        .dbyt song_fb_loop
song_fc:
        .byte $1F,$08
        .byte $3F,$0A
        .byte $07
        .byte $7F,$02
song_fc_rep:
        .byte $8D,$99,$09,$37,$36,$20,$35,$60,$07,$99,$8D,$99,$09,$37,$36,$20
        .byte $35,$60,$07,$99,$8D,$99,$09,$37,$36,$20,$35,$60,$07,$99,$8D,$99
        .byte $09,$37,$36,$20,$35,$60,$07,$99,$8C,$98,$09,$37,$36,$20,$35,$60
        .byte $07,$98,$8C,$98,$09,$37,$36,$20,$35,$60,$07,$98,$8C,$98,$09,$37
        .byte $36,$20,$35,$60,$37,$36,$20,$35,$60,$07,$8C,$98,$09,$37,$36,$20
        .byte $35,$60,$37,$36,$20,$35,$60,$07
        .byte $BF,$01
        .dbyt song_fc_rep
song_fc_rep2:
        .byte $8A,$8A,$09,$37,$36,$20,$35,$60,$07,$8A,$8C,$8C,$09,$37,$36,$20
        .byte $35,$60,$07,$8C,$8D,$8D,$09,$37,$36,$20,$35,$60,$37,$36,$20,$35
        .byte $60,$07,$98,$99,$09,$37,$36,$20,$35,$60,$07,$8D,$8A,$8A,$09,$37
        .byte $36,$20,$35,$60,$07,$8A,$8C,$8C,$09,$37,$36,$20,$35,$60,$07,$8C
        .byte $8D,$8D,$09,$37,$36,$20,$35,$60,$07,$8D,$B9,$09,$37,$36,$20,$35
        .byte $60,$37,$36,$20,$35,$60,$07
        .byte $BF,$01
        .dbyt song_fc_rep2
        .byte $BF,$00
        .dbyt song_fc_rep
song_fd:
        .byte $1F,$02
        .byte $3F,$0A
        .byte $09,$20
        .byte $7F,$02
song_fd_rep:
        .byte $8D,$99,$8D,$99,$8D,$99,$8D,$99,$8D,$99,$8D,$99,$8D,$99,$8D,$99
        .byte $8C,$98,$8C,$98,$8C,$98,$8C,$98,$8C,$98,$8C,$98,$8C,$98,$8C,$98
        .byte $BF,$01
        .dbyt song_fd_rep
song_fd_rep2:
        .byte $8A,$8A,$96,$8A,$8C,$8C,$98,$8C,$8D,$8D,$99,$8D,$98,$99,$94,$8D
        .byte $8A,$8A,$96,$8A,$8C,$8C,$98,$8C,$8D,$8D,$99,$8D,$B9,$A0
        .byte $BF,$01
        .dbyt song_fd_rep2
        .byte $BF,$00
        .dbyt song_fd_rep
volume_to_atten:
        .byte $9F,$9E,$9D,$9C,$9B,$9A,$99,$98,$97,$96,$95,$94,$93,$92,$91,$90
snd_cmd_table:
        .dbyt sndcmd_set_pitch_table
        .dbyt sndcmd_set_tempo
        .dbyt sndcmd_set_volume
        .dbyt sndcmd_set_envelope
        .dbyt sndcmd_set_detune
        .dbyt sndcmd_flow
        .dbyt sndcmd_set_pitch_table2
        .dbyt sndcmd_end
pitch_table_ptrs:
        .dbyt period_table
        .dbyt pitch_01
        .dbyt pitch_02
        .dbyt pitch_03
        .dbyt pitch_04
        .dbyt pitch_05
        .dbyt pitch_06
        .dbyt pitch_07
        .dbyt pitch_08
        .dbyt pitch_09
        .dbyt pitch_10
        .dbyt pitch_11
        .dbyt pitch_12
        .dbyt pitch_13
        .dbyt pitch_14
        .dbyt pitch_15
        .dbyt pitch_16
        .dbyt pitch_17
        .dbyt pitch_18
        .dbyt pitch_19
        .dbyt pitch_20
        .dbyt pitch_21
        .dbyt pitch_22
        .dbyt pitch_23
        .dbyt pitch_24
        .dbyt pitch_25
        .dbyt pitch_26
        .dbyt pitch_27
        .dbyt pitch_28
        .dbyt pitch_29
        .dbyt pitch_30
        .dbyt pitch_31
        .dbyt pitch_32
        .dbyt pitch_33
        .dbyt pitch_34
        .dbyt pitch_35
        .dbyt pitch_36
        .dbyt pitch_37
        .dbyt pitch_38
        .dbyt pitch_39
        .dbyt pitch_40
        .dbyt pitch_41
        .dbyt pitch_42
        .dbyt pitch_43
        .dbyt pitch_44
        .dbyt pitch_45
        .dbyt pitch_46
        .dbyt pitch_47
        .dbyt pitch_48
        .dbyt pitch_49
        .dbyt $ADB8,$ADBC,$ADC0,$ADC4,$ADC8,$ADCC,$ADCC,$ADD0
        .dbyt $ADD4,$ADD8,$ADDC,$ADE0,$ADE4,$ADE8,$ADEC,$ADF0
        .dbyt $ADF4,$ADF8,$ADFC,$AE00,$AE04,$AE08,$AE0C,$AE10
        .dbyt $AE14,$AE18,$AE1C,$AE20,$AE24,$AE28,$AE2C,$AE30
        .dbyt $AE34,$AE38,$AE3C,$AE40,$AE44,$AE48,$AE4C,$AE50
        .dbyt $AE54,$AE58,$AE5C,$AE60,$AE64,$AE68,$AE6C,$AE70
        .dbyt $AE74,$AE78
period_table:
        .dbyt $0434,$03F4
pitch_01:
        .dbyt $03BC,$0386
pitch_02:
        .dbyt $0353,$0324
pitch_03:
        .dbyt $02F6,$02CC
pitch_04:
        .dbyt $02A4,$027E
pitch_05:
        .dbyt $025A,$0238
pitch_06:
        .dbyt $0218,$01FA
pitch_07:
        .dbyt $01DE,$01C3
pitch_08:
        .dbyt $01AA,$0192
pitch_09:
        .dbyt $017B,$0166
pitch_10:
        .dbyt $0152,$013F
pitch_11:
        .dbyt $012D,$011C
pitch_12:
        .dbyt $010C,$00FD
pitch_13:
        .dbyt $00EF,$00E1
pitch_14:
        .dbyt $00D5,$00C9
pitch_15:
        .dbyt $00BE,$00B3
pitch_16:
        .dbyt $00A9,$009F
pitch_17:
        .dbyt $0097,$008E
pitch_18:
        .dbyt $0086,$007F
pitch_19:
        .dbyt $0078,$0071
pitch_20:
        .dbyt $006A,$0064
pitch_21:
        .dbyt $005F,$005A
pitch_22:
        .dbyt $0055,$0050
pitch_23:
        .dbyt $004B,$0047
pitch_24:
        .dbyt $0043,$003F
pitch_25:
        .dbyt $003C,$0038
pitch_26:
        .dbyt $0035,$0032
pitch_27:
        .dbyt $002F,$002D
pitch_28:
        .dbyt $002A,$0028
pitch_29:
        .dbyt $0026,$0024
pitch_30:
        .dbyt $0022,$001F
pitch_31:
        .dbyt $001D,$001C
pitch_32:
        .dbyt $001A,$0019
pitch_33:
        .dbyt $0017,$0016
pitch_34:
        .dbyt $0015,$0013
pitch_35:
        .dbyt $0012,$001A
pitch_36:
        .dbyt $0019,$0017
pitch_37:
        .dbyt $0016,$0015
pitch_38:
        .dbyt $0013,$0012
pitch_39:
        .dbyt $0011,$0010
pitch_40:
        .dbyt $000F,$000E
pitch_41:
        .dbyt $000E,$000D
pitch_42:
        .dbyt $000C,$000B
pitch_43:
        .dbyt $000B,$000A
pitch_44:
        .dbyt $0009,$0008
pitch_45:
        .dbyt $0007,$0006
pitch_46:
        .dbyt $0005,$0004
pitch_47:
        .dbyt $0003,$0002
pitch_48:
        .dbyt $0001,$0001
pitch_49:
        .dbyt $0001,$0001
trk_sfx_init:
        .byte $01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
        .byte $01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
trk_music_init:
        .byte $01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
        .byte $01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
        .byte $01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
        .byte $01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
        .byte $01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
        .byte $01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
