; data_sound - bank 14, switched to $C000 by the timer interrupt, starts at $C9CC
        .segment "SOUND"

; ---- SOUND DATA. Played by the NMI driver ($A75C, per-channel step $AA70).
;
; Request byte (snd_cmd): $00 silence all; $01-$17 start effect n (ignored while effect $0C
; or $15 is playing); $20-$3F set music tick length to value-$20; $40-$4F start song value-$40
; (ignored while song 9 is playing); $80-$FF and $18-$1F do nothing.
;
; Effects use one driver channel (SN76489 #2 tone 1 with #1 tone 3 or noise). Songs use four:
; a = #2 tone 2, b = #2 tone 3, c = #1 tone 1, d = #1 tone 2.
;
; STREAM FORMAT (byte = ddd nnnnn)
; ddd>0, nnnnn=1..30  note nnnnn. Songs: length 1<<(ddd-1) ticks. Effects: always 1 tick.
; ddd>0, nnnnn=0      rest ($00: silent, 256 ticks in a song)
; $01-$0F, $11-$1E    set start volume (6,X), 15 = loudest; takes no time
; $10 v               v<>0: write v to SN #1 (noise control) and route the effect to noise;
; v=0: leave noise mode
; $1F n   pitch table n: period table pitch_table_ptrs[n] = period_table + 4n (transpose)
; $3F n   tick length = n NMIs
; $5F n   volume n (start and current)
; $7F n   envelope: 1 hold, 2 fade every tick, other fade every second tick (songs only)
; $9F n   detune added to the period
; $BF $00 hi lo   jump
; $BF n hi lo     n = 1..: jump back n times, then continue (block plays n+1 times)
; $BF $20 hi lo   call (one level, return address kept in $13,X)
; $BF $30         return
; $DF n   second voice pitch table n for effects (0 = same as first)
; $FF     end: silence and switch the channel off
; Note period = word at pitch table + 2*(nnnnn-1).
;
; sfx_stream_table: effect number * 2 -> stream ($A800)
sfx_stream_table:
        .dbyt sfx_00                         ; C9CC
        .dbyt sfx_01                         ; C9CE
        .dbyt sfx_02                         ; C9D0
        .dbyt sfx_03                         ; C9D2
        .dbyt sfx_04                         ; C9D4
        .dbyt sfx_05                         ; C9D6
        .dbyt sfx_06                         ; C9D8
        .dbyt sfx_07                         ; C9DA
        .dbyt sfx_08                         ; C9DC
        .dbyt sfx_09                         ; C9DE
        .dbyt sfx_0a                         ; C9E0
        .dbyt sfx_0b                         ; C9E2
        .dbyt sfx_0c                         ; C9E4
        .dbyt sfx_0d                         ; C9E6
        .dbyt sfx_0e                         ; C9E8
        .dbyt sfx_0f                         ; C9EA
        .dbyt sfx_10                         ; C9EC
        .dbyt sfx_0c                         ; C9EE
        .dbyt sfx_12                         ; C9F0
        .dbyt sfx_13                         ; C9F2
        .dbyt sfx_14                         ; C9F4
        .dbyt sfx_15                         ; C9F6
        .dbyt sfx_16                         ; C9F8
        .dbyt sfx_17                         ; C9FA

; music_stream_table: 16 songs x 4 channel pointers (a, b, c, d) ($A82E)
music_stream_table:
        .dbyt song_0a                        ; C9FC
        .dbyt song_0b                        ; C9FE
        .dbyt song_0c                        ; CA00
        .dbyt song_0d                        ; CA02
        .dbyt song_1a                        ; CA04
        .dbyt song_1b                        ; CA06
        .dbyt song_1c                        ; CA08
        .dbyt song_1d                        ; CA0A
        .dbyt song_2a                        ; CA0C
        .dbyt song_2b                        ; CA0E
        .dbyt song_2c                        ; CA10
        .dbyt song_2d                        ; CA12
        .dbyt song_3a                        ; CA14
        .dbyt song_3b                        ; CA16
        .dbyt song_3c                        ; CA18
        .dbyt song_3d                        ; CA1A
        .dbyt song_4a                        ; CA1C
        .dbyt song_4b                        ; CA1E
        .dbyt song_4c                        ; CA20
        .dbyt song_4d                        ; CA22
        .dbyt song_5a                        ; CA24
        .dbyt song_5b                        ; CA26
        .dbyt song_5c                        ; CA28
        .dbyt song_5d                        ; CA2A
        .dbyt song_6a                        ; CA2C
        .dbyt song_6b                        ; CA2E
        .dbyt song_6c                        ; CA30
        .dbyt song_6d                        ; CA32
        .dbyt song_7a                        ; CA34
        .dbyt song_7b                        ; CA36
        .dbyt song_7c                        ; CA38
        .dbyt song_7d                        ; CA3A
        .dbyt song_8a                        ; CA3C
        .dbyt song_8b                        ; CA3E
        .dbyt song_8c                        ; CA40
        .dbyt song_8d                        ; CA42
        .dbyt song_9a                        ; CA44
        .dbyt song_9b                        ; CA46
        .dbyt song_9c                        ; CA48
        .dbyt song_9d                        ; CA4A
        .dbyt song_aa                        ; CA4C
        .dbyt song_ab                        ; CA4E
        .dbyt song_ac                        ; CA50
        .dbyt song_ad                        ; CA52
        .dbyt song_ba                        ; CA54
        .dbyt song_bb                        ; CA56
        .dbyt song_bc                        ; CA58
        .dbyt song_bd                        ; CA5A
        .dbyt song_ca                        ; CA5C
        .dbyt song_cb                        ; CA5E
        .dbyt song_cc                        ; CA60
        .dbyt song_cd                        ; CA62
        .dbyt song_da                        ; CA64
        .dbyt song_db                        ; CA66
        .dbyt song_dc                        ; CA68
        .dbyt song_dd                        ; CA6A
        .dbyt song_ea                        ; CA6C
        .dbyt song_eb                        ; CA6E
        .dbyt song_ec                        ; CA70
        .dbyt song_ed                        ; CA72
        .dbyt song_fa                        ; CA74
        .dbyt song_fb                        ; CA76
        .dbyt song_fc                        ; CA78
        .dbyt song_fd                        ; CA7A

; Effect 0 entry: never played, because request 0 means silence
sfx_00:
        .byte $FF                            ; CA7C

; unused: no pointer to this byte
snd_unused_e5cf:
        .byte $FF                            ; CA7D
sfx_01:
        .byte $1F,$0E                        ; CA7E
        .byte $DF,$14                        ; CA80
        .byte $9F,$02                        ; CA82
        .byte $3F,$0C                        ; CA84
        .byte $07,$21,$22,$23,$24,$25,$26,$27,$0E,$21,$22,$23,$24,$25,$26,$27 ; CA86
        .byte $0B,$21,$22,$23,$24,$25,$26,$27,$09,$21,$22,$23,$24,$25,$26,$27 ; CA96
        .byte $05,$21,$22,$23,$24,$25,$26,$27,$FF ; CAA6
sfx_02:
        .byte $1F,$0E                        ; CAAF
        .byte $3F,$02                        ; CAB1
        .byte $0C,$29,$2D,$31,$29,$2D,$31,$29,$2D,$31,$29,$2D,$31,$29,$2D,$31 ; CAB3
        .byte $29,$2D,$31,$29,$2D,$31,$29,$2D,$31 ; CAC3
        .byte $1F,$14                        ; CACC
        .byte $29,$0D,$2D,$31,$29,$2D,$31,$29,$2D,$31,$29,$2D,$31,$0C,$29,$2D ; CACE
        .byte $31,$29,$2D,$31,$29,$2D,$31,$29,$2D,$31,$0B,$29,$2D,$31,$29,$2D ; CADE
        .byte $31,$29,$2D,$31,$29,$2D,$31,$0A,$29,$2D,$31,$29,$2D,$31,$29,$2D ; CAEE
        .byte $31,$29,$2D,$31,$09,$29,$2D,$31,$29,$2D,$31,$29,$2D,$31,$29,$2D ; CAFE
        .byte $31,$08,$29,$2D,$31,$29,$2D,$31,$29,$2D,$31,$29,$2D,$31,$07,$29 ; CB0E
        .byte $2D,$31,$29,$2D,$31,$29,$2D,$31,$29,$2D,$31,$06,$29,$2D,$31,$29 ; CB1E
        .byte $2D,$31,$29,$2D,$31,$29,$2D,$31,$05,$29,$2D,$31,$29,$2D,$31,$29 ; CB2E
        .byte $2D,$31,$29,$2D,$31,$04,$29,$2D,$31,$29,$2D,$31,$29,$2D,$31,$29 ; CB3E
        .byte $2D,$31,$03,$29,$2D,$31,$29,$2D,$31,$29,$2D,$31,$29,$2D,$31,$02 ; CB4E
        .byte $29,$2D,$31,$29,$2D,$31,$29,$2D,$31,$29,$2D,$31,$01,$29,$2D,$31 ; CB5E
        .byte $29,$2D,$31,$29,$2D,$31,$29,$2D,$31,$FF ; CB6E
sfx_03:
        .byte $1F,$0E                        ; CB78
        .byte $DF,$14                        ; CB7A
        .byte $9F,$02                        ; CB7C
sfx_03_rep:
        .byte $3F,$05                        ; CB7E
        .byte $0A,$21,$2D,$23,$2C,$25,$2A,$26,$0A,$21,$2D,$23,$2C,$25,$2A,$26 ; CB80
        .byte $0B,$21,$2D,$23,$2C,$25,$2A,$26,$08,$21,$2D,$23,$2C,$25,$2A,$26 ; CB90
        .byte $BF,$03                        ; CBA0
        .dbyt sfx_03_rep                     ; CBA2
        .byte $FF                            ; CBA4
sfx_04:
        .byte $1F,$0E                        ; CBA5
        .byte $3F,$02                        ; CBA7
        .byte $0E,$25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$25,$34,$2B ; CBA9
        .byte $25,$34,$2B,$25,$34,$2B,$25,$34,$2B ; CBB9
        .byte $1F,$14                        ; CBC2
        .byte $0F,$25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$0E,$25,$34 ; CBC4
        .byte $2B,$25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$0D,$25,$34,$2B,$25,$34 ; CBD4
        .byte $2B,$25,$34,$2B,$25,$34,$2B,$0C,$25,$34,$2B,$25,$34,$2B,$25,$34 ; CBE4
        .byte $2B,$25,$34,$2B,$0B,$25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$25,$34 ; CBF4
        .byte $2B,$0A,$25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$09,$25 ; CC04
        .byte $34,$2B,$25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$08,$25,$34,$2B,$25 ; CC14
        .byte $34,$2B,$25,$34,$2B,$25,$34,$2B,$07,$25,$34,$2B,$25,$34,$2B,$25 ; CC24
        .byte $34,$2B,$25,$34,$2B,$06,$25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$25 ; CC34
        .byte $34,$2B,$05,$25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$04 ; CC44
        .byte $25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$03,$25,$34,$2B ; CC54
        .byte $25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$FF ; CC64
sfx_05:
        .byte $1F,$0E                        ; CC6E
        .byte $20                            ; CC70
        .byte $3F,$05                        ; CC71
        .byte $0A,$23                        ; CC73
        .byte $1F,$08                        ; CC75
        .byte $23,$27,$20,$21,$07,$23        ; CC77
        .byte $1F,$02                        ; CC7D
        .byte $23,$27,$20,$21,$07,$23        ; CC7F
        .byte $1F,$01                        ; CC85
        .byte $23,$27,$20,$0C,$21            ; CC87
        .byte $1F,$0F                        ; CC8C
        .byte $22,$23,$27,$20,$21,$0F,$23    ; CC8E
        .byte $1F,$08                        ; CC95
        .byte $23,$27,$20,$21,$FF            ; CC97
sfx_06:
        .byte $1F,$0E                        ; CC9C
        .byte $DF,$14                        ; CC9E
        .byte $9F,$09                        ; CCA0
        .byte $3F,$0B                        ; CCA2
        .byte $0A,$23,$25,$26,$0B,$2A,$2C,$2D,$0E,$23,$25,$26,$0C,$2A,$2C,$2D ; CCA4
        .byte $0D,$23,$25,$26,$0B,$2A,$2C,$2D,$0A,$23,$25,$26,$08,$2A,$2C,$2D ; CCB4
        .byte $FF                            ; CCC4
sfx_07:
        .byte $1F,$0E                        ; CCC5
        .byte $DF,$08                        ; CCC7
        .byte $9F,$04                        ; CCC9
        .byte $3F,$05                        ; CCCB
        .byte $0D,$2F,$2E,$2D,$2C,$2B,$2A,$29,$0B,$21,$22,$23,$24,$25,$26,$27 ; CCCD
        .byte $0C,$2F,$2E,$2D,$2C,$2B,$2A,$29,$08,$21,$22,$23,$24,$25,$26,$27 ; CCDD
        .byte $06,$2F,$2E,$2D,$2C,$2B,$2A,$29,$09,$2F,$2E,$2D,$2C,$2B,$2A,$29 ; CCED
        .byte $07,$21,$22,$23,$24,$25,$26,$27,$08,$2F,$2E,$2D,$2C,$2B,$2A,$29 ; CCFD
        .byte $04,$21,$22,$23,$24,$25,$26,$27,$02,$2F,$2E,$2D,$2C,$2B,$2A,$29 ; CD0D
        .byte $FF                            ; CD1D
sfx_08:
        .byte $1F,$07                        ; CD1E
        .byte $3F,$01                        ; CD20
        .byte $09,$39,$29,$38,$28,$37,$27,$36,$26,$35,$25,$0A,$39,$29,$38,$28 ; CD22
        .byte $37,$27,$36,$26,$35,$25,$06,$39,$29,$38,$28,$37,$27,$36,$26,$35 ; CD32
        .byte $25,$09,$39,$29,$38,$28,$37,$27,$36,$26,$35,$25,$0C,$39,$29,$38 ; CD42
        .byte $28,$37,$27,$36,$26,$35,$25,$0E,$39,$29,$38,$28,$37,$27,$36,$26 ; CD52
        .byte $35,$25,$0C,$39,$29,$38,$28,$37,$27,$36,$26,$35,$25,$0E,$39,$29 ; CD62
        .byte $38,$28,$37,$27,$36,$26,$35,$25,$06,$39,$29,$38,$28,$37,$27,$36 ; CD72
        .byte $26,$35,$25,$04,$39,$29,$38,$28,$37,$27,$36,$26,$35,$25,$FF ; CD82
sfx_09:
        .byte $1F,$21                        ; CD91
        .byte $10,$E7                        ; CD93
        .byte $3F,$14                        ; CD95
        .byte $0E,$21,$0A,$21,$0C,$21,$0E,$21,$0F,$21,$0F,$21,$0E,$21,$0D,$21 ; CD97
        .byte $0C,$21,$0B,$21,$0A,$21,$09,$21,$08,$21,$07,$21,$06,$21,$05,$21 ; CDA7
        .byte $FF                            ; CDB7
sfx_0a:
        .byte $1F,$23                        ; CDB8
        .byte $10,$E7                        ; CDBA
        .byte $3F,$05                        ; CDBC
        .byte $0F,$21,$23,$25,$20,$20,$2A,$2C,$0E,$2D,$20,$2C,$2A,$28,$26,$25 ; CDBE
        .byte $0D,$23,$21,$FF                ; CDCE
sfx_0b:
        .byte $1F,$10                        ; CDD2
        .byte $DF,$08                        ; CDD4
        .byte $9F,$03                        ; CDD6
        .byte $3F,$05                        ; CDD8
        .byte $0D,$23,$25,$26,$28,$2A,$2C,$2D,$09,$23,$25,$26,$28,$2A,$2C,$2D ; CDDA
        .byte $0E,$23,$25,$26,$28,$2A,$2C,$2D,$FF ; CDEA
sfx_0c:
        .byte $1F,$0E                        ; CDF3
        .byte $3F,$05                        ; CDF5
        .byte $0E,$3E,$3A,$36,$32,$2E,$2A,$26 ; CDF7
        .byte $1F,$08                        ; CDFF
        .byte $0D,$3E,$3A,$36,$32,$2E,$2A,$26 ; CE01
        .byte $1F,$0E                        ; CE09
        .byte $0C,$3E,$3A,$36,$32,$2E,$2A,$26 ; CE0B
        .byte $1F,$08                        ; CE13
        .byte $0B,$3E,$3A,$36,$32,$2E,$2A,$26 ; CE15
        .byte $1F,$0E                        ; CE1D
        .byte $0A,$3E,$3A,$36,$32,$2E,$2A,$26 ; CE1F
        .byte $1F,$08                        ; CE27
        .byte $09,$3E,$3A,$36,$32,$2E,$2A,$26 ; CE29
        .byte $1F,$0E                        ; CE31
        .byte $08,$3E,$3A,$36,$32,$2E,$2A,$26 ; CE33
        .byte $1F,$08                        ; CE3B
        .byte $07,$3E,$3A,$36,$32,$2E,$2A,$26 ; CE3D
        .byte $1F,$0E                        ; CE45
        .byte $06,$3E,$3A,$36,$32,$2E,$2A,$26 ; CE47
        .byte $1F,$08                        ; CE4F
        .byte $05,$3E,$3A,$36,$32,$2E,$2A,$26 ; CE51
        .byte $1F,$0E                        ; CE59
        .byte $04,$3E,$3A,$36,$32,$2E,$2A,$26 ; CE5B
        .byte $1F,$08                        ; CE63
        .byte $03,$3E,$3A,$36,$32,$2E,$2A,$26 ; CE65
        .byte $1F,$0E                        ; CE6D
        .byte $02,$3E,$3A,$36,$32,$2E,$2A,$26 ; CE6F
        .byte $1F,$08                        ; CE77
        .byte $01,$3E,$3A,$36,$32,$2E,$2A,$26,$FF ; CE79

; phrase called with $BF $20
snd_phrase_e9d4:
        .byte $0C,$39,$29,$38,$28,$37,$27,$36,$26,$35,$25,$09,$39,$29,$38,$28 ; CE82
        .byte $37,$27,$36,$26,$35,$25,$0C,$39,$29,$38,$28,$37,$27,$36,$26,$35 ; CE92
        .byte $25,$09,$39,$29,$38,$28,$37,$27,$36,$26,$35,$25,$06,$39,$29,$38 ; CEA2
        .byte $28,$37,$27,$36,$26,$35,$25,$04,$39,$29,$38,$28,$37,$27,$36,$26 ; CEB2
        .byte $35,$25,$03,$39,$29,$38,$28,$37,$27,$36,$26,$35,$25,$01,$39,$29 ; CEC2
        .byte $38,$28,$37,$27,$36,$26,$35,$25 ; CED2
        .byte $BF,$30                        ; CEDA
sfx_0d:
        .byte $1F,$0E                        ; CEDC
        .byte $3F,$01                        ; CEDE
        .byte $BF,$20                        ; CEE0
        .dbyt snd_phrase_e9d4                ; CEE2
        .byte $1F,$08                        ; CEE4
        .byte $3F,$02                        ; CEE6
        .byte $BF,$20                        ; CEE8
        .dbyt snd_phrase_e9d4                ; CEEA
        .byte $FF                            ; CEEC
sfx_0e:
        .byte $1F,$13                        ; CEED
        .byte $9F,$04                        ; CEEF
        .byte $0A                            ; CEF1
        .byte $3F,$02                        ; CEF2
        .byte $39,$36,$33,$30,$2D,$2A,$27,$24,$21 ; CEF4
        .byte $1F,$0D                        ; CEFD
        .byte $39,$36,$33,$30,$2D,$2A,$27,$24,$21 ; CEFF
        .byte $1F,$07                        ; CF08
        .byte $39,$36,$33,$30,$2D,$2A,$27,$24,$21 ; CF0A
        .byte $1F,$01                        ; CF13
        .byte $39,$36,$33,$30,$2D,$2A,$27,$24,$21 ; CF15
        .byte $1F,$0D                        ; CF1E
        .byte $21,$23,$25,$27,$29,$2B,$2D,$2F,$31,$33,$35,$37,$39 ; CF20
        .byte $1F,$13                        ; CF2D
        .byte $21,$23,$25,$27,$29,$2B,$2D,$2F,$31,$33,$35,$37,$39 ; CF2F
        .byte $1F,$13                        ; CF3C
        .byte $21,$22,$23,$24,$25,$26,$27,$28,$29,$2A,$2B,$2C,$2D,$2E,$2F,$30 ; CF3E
        .byte $31,$32,$33,$34,$35,$36,$37,$38,$39,$FF ; CF4E
sfx_0f:
        .byte $1F,$27                        ; CF58
        .byte $10,$E7                        ; CF5A
        .byte $3F,$05                        ; CF5C
        .byte $0A,$21,$23,$0B,$26,$28,$0C,$2C,$0E,$2D,$2D,$2C,$2A,$28,$26,$25 ; CF5E
        .byte $0D,$23,$21,$FF                ; CF6E
sfx_10:
        .byte $1F,$14                        ; CF72
        .byte $DF,$1A                        ; CF74
        .byte $9F,$07                        ; CF76
        .byte $3F,$01                        ; CF78
        .byte $0D,$29,$38,$28,$27,$36,$26,$35,$25,$34,$24,$0A,$29,$38,$28,$27 ; CF7A
        .byte $36,$26,$35,$25,$34,$24,$0D,$29,$38,$28,$27,$36,$26,$35,$25,$34 ; CF8A
        .byte $24,$08,$29,$38,$28,$27,$36,$26,$35,$25,$34,$24,$07,$31,$22,$32 ; CF9A
        .byte $23,$33,$24,$34,$25,$35,$26,$06,$31,$22,$32,$23,$33,$24,$34,$25 ; CFAA
        .byte $35,$26,$05,$31,$22,$32,$23,$33,$24,$34,$25,$35,$26,$04,$31,$22 ; CFBA
        .byte $32,$23,$33,$24,$34,$25,$35,$26 ; CFCA
        .byte $3F,$09                        ; CFD2
        .byte $20,$20                        ; CFD4
        .byte $3F,$01                        ; CFD6
        .byte $0C,$31,$22,$32,$23,$33,$24,$34,$25,$35,$26,$08,$31,$22,$32,$23 ; CFD8
        .byte $33,$24,$34,$25,$35,$26,$FF    ; CFE8
sfx_12:
        .byte $1F,$23                        ; CFEF
        .byte $10,$E7                        ; CFF1
        .byte $9F,$04                        ; CFF3
        .byte $3F,$05                        ; CFF5
        .byte $0F,$21,$23                    ; CFF7
        .byte $1F,$02                        ; CFFA
        .byte $28                            ; CFFC
        .byte $10,$00                        ; CFFD
        .byte $0E,$2B,$20,$20                ; CFFF
        .byte $3F,$03                        ; D003
        .byte $26,$20,$0D,$23,$21,$22,$23,$24,$25,$26,$FF ; D005
sfx_13:
        .byte $FF                            ; D010
sfx_14:
        .byte $1F,$2D                        ; D011
        .byte $10,$E7                        ; D013
        .byte $3F,$01                        ; D015
        .byte $0F,$21,$20,$22,$20,$24,$20,$26,$20,$2B,$20,$28,$20,$26,$20,$28 ; D017
        .byte $20,$29                        ; D027
        .byte $1F,$01                        ; D029
        .byte $10,$00                        ; D02B
        .byte $3F,$08                        ; D02D
        .byte $0F,$21,$0F,$25,$0E,$29,$0D,$2D,$0A,$22,$0B,$26,$0A,$2A,$09,$2E ; D02F
        .byte $08,$23,$07,$27,$06,$2B,$05,$2F,$04,$24,$03,$28,$02,$2C,$01,$30 ; D03F
        .byte $FF                            ; D04F
sfx_15:
        .byte $1F,$1F                        ; D050
        .byte $DF,$00                        ; D052
        .byte $9F,$01                        ; D054
        .byte $3F,$08                        ; D056
        .byte $0D,$23,$25,$26,$28,$2A,$2C,$2D ; D058
        .byte $1F,$14                        ; D060
        .byte $DF,$1A                        ; D062
        .byte $28,$2A,$2C,$2D,$0D,$23,$25,$26,$28,$2A,$2C,$2D,$0A,$23,$25,$26 ; D064
        .byte $28,$2A,$2C,$2D,$0C,$23,$25,$26,$28,$2A,$2C,$2D,$0A,$23,$25,$26 ; D074
        .byte $28,$2A,$2C,$2D,$08,$23,$25,$26,$28,$2A,$2C,$2D,$FF ; D084
sfx_16:
        .byte $1F,$29                        ; D091
        .byte $10,$E7                        ; D093
        .byte $3F,$03                        ; D095
        .byte $0E,$39,$38,$37,$36,$35,$34,$33,$0E,$32,$31,$30,$2F,$2E,$2D,$2C ; D097
        .byte $0D,$2B,$2A,$29,$28,$27,$26,$25,$0A,$24,$23,$22,$21,$21,$21,$21 ; D0A7
        .byte $FF                            ; D0B7
sfx_17:
        .byte $1F,$29                        ; D0B8
        .byte $10,$E7                        ; D0BA
        .byte $3F,$1A                        ; D0BC
        .byte $0F,$2D,$0D,$2C,$0E,$2B,$0F,$2A,$0F,$29,$0F,$28,$0E,$27,$0D,$26 ; D0BE
        .byte $0C,$25,$0B,$24,$0A,$23,$09,$22,$08,$21,$07,$22,$06,$23,$05,$24 ; D0CE
        .byte $04,$25,$03,$26,$02,$27,$01,$28,$FF ; D0DE
song_0a:
        .byte $FF                            ; D0E7
song_0b:
        .byte $FF                            ; D0E8
song_0c:
        .byte $FF                            ; D0E9
song_0d:
        .byte $FF                            ; D0EA
song_1a:
        .byte $1F,$0E                        ; D0EB
        .byte $3F,$0A                        ; D0ED
        .byte $07                            ; D0EF
song_1a_loop:
        .byte $7F,$01                        ; D0F0
        .byte $AA                            ; D0F2
        .byte $7F,$00                        ; D0F3
        .byte $6A,$65,$68,$6A,$8D,$8A,$88,$8A,$AF,$6F,$71,$6F,$6D,$8A,$8D,$8A ; D0F5
        .byte $88                            ; D105
        .byte $7F,$01                        ; D106
        .byte $AF                            ; D108
        .byte $7F,$00                        ; D109
        .byte $8F,$6D,$6F,$91,$4F,$20,$51,$20,$4F,$8D,$88,$8A,$65,$65,$88,$85 ; D10B
        .byte $8A,$65,$65,$88,$85            ; D11B
        .byte $7F,$01                        ; D120
        .byte $AD                            ; D122
        .byte $7F,$00                        ; D123
        .byte $8D,$6A,$6D,$AF,$8D,$8F        ; D125
        .byte $7F,$01                        ; D12B
        .byte $B4,$B1,$AF,$AD                ; D12D
        .byte $7F,$00                        ; D131
        .byte $74,$71,$74,$71,$6F,$71,$6F,$6D,$6A,$6D,$6A,$68,$85,$88,$8A,$6D ; D133
        .byte $6D,$8A,$88                    ; D143
        .byte $7F,$01                        ; D146
        .byte $AA                            ; D148
        .byte $7F,$00                        ; D149
        .byte $AA                            ; D14B
        .byte $BF,$00                        ; D14C
        .dbyt song_1a_loop                   ; D14E
song_1b:
        .byte $1F,$0E                        ; D150
        .byte $3F,$0A                        ; D152
        .byte $08,$20                        ; D154
        .byte $9F,$01                        ; D156
song_1b_loop:
        .byte $AA                            ; D158
        .byte $1F,$06                        ; D159
        .byte $3E,$3D,$20,$3C                ; D15B
        .byte $1F,$0E                        ; D15F
        .byte $65,$68,$6A,$8D,$8A            ; D161
        .byte $1F,$06                        ; D166
        .byte $3E,$3D,$20,$3C,$60            ; D168
        .byte $1F,$0E                        ; D16D
        .byte $8A,$AF                        ; D16F
        .byte $1F,$06                        ; D171
        .byte $3E,$3D,$20,$3C                ; D173
        .byte $1F,$0E                        ; D177
        .byte $71,$6F,$6D,$8A,$8D            ; D179
        .byte $1F,$06                        ; D17E
        .byte $3E,$3D,$20,$3C,$60            ; D180
        .byte $1F,$0E                        ; D185
        .byte $88,$AF                        ; D187
        .byte $1F,$06                        ; D189
        .byte $3E,$3D,$20,$3C,$60            ; D18B
        .byte $1F,$0E                        ; D190
        .byte $6D,$6F,$91,$4F,$20,$51,$20,$4F ; D192
        .byte $1F,$06                        ; D19A
        .byte $3E,$3D,$20,$3C,$60            ; D19C
        .byte $1F,$0E                        ; D1A1
        .byte $88                            ; D1A3
song_1b_rep:
        .byte $8A,$65,$65                    ; D1A4
        .byte $1F,$06                        ; D1A7
        .byte $3E,$3D,$20,$3C,$60            ; D1A9
        .byte $1F,$0E                        ; D1AE
        .byte $85                            ; D1B0
        .byte $BF,$01                        ; D1B1
        .dbyt song_1b_rep                    ; D1B3
        .byte $AD                            ; D1B5
        .byte $1F,$06                        ; D1B6
        .byte $3E,$3D,$20,$3C,$60            ; D1B8
        .byte $1F,$0E                        ; D1BD
        .byte $6A,$6D,$AF                    ; D1BF
        .byte $1F,$06                        ; D1C2
        .byte $3E,$3D,$20,$3C,$60            ; D1C4
        .byte $1F,$0E                        ; D1C9
        .byte $8F                            ; D1CB
        .byte $7F,$01                        ; D1CC
        .byte $B4                            ; D1CE
        .byte $1F,$06                        ; D1CF
        .byte $3E,$3D,$20,$3C,$60,$80        ; D1D1
        .byte $1F,$0E                        ; D1D7
        .byte $AF                            ; D1D9
        .byte $1F,$06                        ; D1DA
        .byte $3E,$3D,$20,$3C,$3B,$3A,$40    ; D1DC
        .byte $7F,$00                        ; D1E3
        .byte $80                            ; D1E5
        .byte $1F,$0E                        ; D1E6
        .byte $74,$71,$74,$71                ; D1E8
        .byte $1F,$06                        ; D1EC
        .byte $3E,$3D,$20,$3C                ; D1EE
        .byte $1F,$0E                        ; D1F2
        .byte $71,$6F,$6D,$6A,$6D,$6A,$68    ; D1F4
        .byte $1F,$06                        ; D1FB
        .byte $3E,$3D,$20,$3C,$60            ; D1FD
        .byte $1F,$0E                        ; D202
        .byte $88,$8A,$6D,$6D                ; D204
        .byte $1F,$06                        ; D208
        .byte $3E,$3D,$20,$3C,$60            ; D20A
        .byte $1F,$0E                        ; D20F
        .byte $88                            ; D211
        .byte $7F,$01                        ; D212
        .byte $AA                            ; D214
        .byte $1F,$06                        ; D215
        .byte $3E,$3D,$20,$3C                ; D217
        .byte $1F,$0E                        ; D21B
        .byte $60                            ; D21D
        .byte $7F,$00                        ; D21E
        .byte $8A                            ; D220
        .byte $BF,$00                        ; D221
        .dbyt song_1b_loop                   ; D223
song_1c:
        .byte $1F,$02                        ; D225
        .byte $3F,$0A                        ; D227
        .byte $08                            ; D229
        .byte $7F,$02                        ; D22A
song_1c_loop:
        .byte $AA,$85,$88,$8A,$8A,$85,$88,$AA,$85,$88,$8A,$8D,$8C,$88 ; D22C
        .byte $BF,$00                        ; D23A
        .dbyt song_1c_loop                   ; D23C
song_1d:
        .byte $1F,$04                        ; D23E
        .byte $3F,$0A                        ; D240
        .byte $09                            ; D242
song_1d_loop:
        .byte $47,$26,$20,$60,$80,$3E,$3D,$20,$3C,$3B,$20,$40,$80 ; D243
        .byte $BF,$00                        ; D250
        .dbyt song_1d_loop                   ; D252
song_2a:
        .byte $FF                            ; D254
song_2b:
        .byte $FF                            ; D255
song_2c:
        .byte $FF                            ; D256
song_2d:
        .byte $FF                            ; D257
song_3a:
        .byte $FF                            ; D258
song_3b:
        .byte $FF                            ; D259
song_3c:
        .byte $FF                            ; D25A
song_3d:
        .byte $FF                            ; D25B
song_4b:
        .byte $9F,$01                        ; D25C
song_4a:
        .byte $1F,$08                        ; D25E
        .byte $09                            ; D260
        .byte $3F,$0E                        ; D261
        .byte $91,$94,$96,$94,$76,$78,$76,$74,$91,$94 ; D263
        .byte $7F,$01                        ; D26D
        .byte $91                            ; D26F
        .byte $7F,$00                        ; D270
        .byte $91,$8C,$8F                    ; D272
        .byte $7F,$01                        ; D275
        .byte $D1                            ; D277
        .byte $7F,$00                        ; D278
        .byte $91,$FF                        ; D27A
song_4c:
        .byte $1F,$08                        ; D27C
        .byte $08                            ; D27E
        .byte $3F,$0E                        ; D27F
        .byte $8C,$8F,$91,$8F,$71,$73,$71,$6F,$8C,$8F ; D281
        .byte $7F,$01                        ; D28B
        .byte $8C                            ; D28D
        .byte $7F,$00                        ; D28E
        .byte $8C,$87,$8A                    ; D290
        .byte $7F,$01                        ; D293
        .byte $CC                            ; D295
        .byte $7F,$00                        ; D296
        .byte $8C,$FF                        ; D298
song_4d:
        .byte $1F,$02                        ; D29A
        .byte $0A                            ; D29C
        .byte $3F,$0E                        ; D29D
        .byte $91,$91,$94,$94,$91,$91,$8C,$8F,$B1,$8C,$8F,$D1,$80,$FF ; D29F
song_5a:
        .byte $FF                            ; D2AD
song_5b:
        .byte $FF                            ; D2AE
song_5c:
        .byte $FF                            ; D2AF
song_5d:
        .byte $FF                            ; D2B0
song_6b:
        .byte $9F,$01                        ; D2B1
song_6a:
        .byte $1F,$0E                        ; D2B3
        .byte $3F,$0A                        ; D2B5
        .byte $09                            ; D2B7
        .byte $7F,$01                        ; D2B8
        .byte $99                            ; D2BA
        .byte $7F,$00                        ; D2BB
        .byte $99,$96,$96,$94,$94,$91,$94,$6F,$71,$74,$71,$8F,$8D,$8A,$8D,$AD ; D2BD
        .byte $FF                            ; D2CD
song_6c:
        .byte $1F,$08                        ; D2CE
        .byte $9F,$00                        ; D2D0
        .byte $3F,$0A                        ; D2D2
        .byte $0B                            ; D2D4
song_6c_rep:
        .byte $8D,$8D,$8A,$8A,$88,$88,$85,$85,$83,$83,$85,$83,$81,$83,$A1,$FF ; D2D5
song_6d:
        .byte $1F,$02                        ; D2E5
        .byte $3F,$0A                        ; D2E7
        .byte $09                            ; D2E9
        .byte $BF,$01                        ; D2EA
        .dbyt song_6c_rep                    ; D2EC
        .byte $FF                            ; D2EE
song_7a:
        .byte $FF                            ; D2EF
song_7b:
        .byte $FF                            ; D2F0
song_7c:
        .byte $FF                            ; D2F1
song_7d:
        .byte $FF                            ; D2F2
song_8a:
        .byte $1F,$0E                        ; D2F3
        .byte $3F,$0C                        ; D2F5
        .byte $08,$78,$7B,$78,$7B,$96,$94,$96 ; D2F7
        .byte $7F,$01                        ; D2FF
        .byte $54,$34,$56                    ; D301
        .byte $7F,$00                        ; D304
        .byte $36,$54,$91,$8F,$6C,$6F,$71,$6F,$91,$74,$60 ; D306
        .byte $7F,$01                        ; D311
        .byte $B4                            ; D313
        .byte $7F,$00                        ; D314
        .byte $94,$FF                        ; D316
song_8b:
        .byte $1F,$0E                        ; D318
        .byte $3F,$0C                        ; D31A
        .byte $08,$73,$76,$73,$76,$91,$8F,$91 ; D31C
        .byte $7F,$01                        ; D324
        .byte $4F,$2F,$51                    ; D326
        .byte $7F,$00                        ; D329
        .byte $31,$4F,$8C,$8A,$67,$6A,$6C,$6A,$8C,$6F,$60 ; D32B
        .byte $7F,$01                        ; D336
        .byte $AF                            ; D338
        .byte $7F,$00                        ; D339
        .byte $8F,$FF                        ; D33B
song_8c:
        .byte $1F,$08                        ; D33D
        .byte $3F,$0C                        ; D33F
        .byte $09                            ; D341
song_8c_rep:
        .byte $7F,$02                        ; D342
        .byte $8C,$8C,$8A,$8A,$88,$88,$85,$83,$6C,$6F,$71,$6F,$91,$94 ; D344
        .byte $7F,$01                        ; D352
        .byte $B4                            ; D354
        .byte $7F,$00                        ; D355
        .byte $94,$FF                        ; D357
song_8d:
        .byte $1F,$02                        ; D359
        .byte $3F,$0C                        ; D35B
        .byte $07                            ; D35D
        .byte $BF,$01                        ; D35E
        .dbyt song_8c_rep                    ; D360
song_9a:
        .byte $1F,$0E                        ; D362
        .byte $0A                            ; D364
        .byte $3F,$0D                        ; D365
        .byte $BF,$20                        ; D367
        .dbyt snd_phrase_eeee                ; D369
        .byte $BF,$00                        ; D36B
        .dbyt song_aa                        ; D36D
song_9b:
        .byte $1F,$0E                        ; D36F
        .byte $0A                            ; D371
        .byte $3F,$0D                        ; D372
        .byte $9F,$01                        ; D374
        .byte $BF,$20                        ; D376
        .dbyt snd_phrase_eeee                ; D378
        .byte $BF,$00                        ; D37A
        .dbyt song_ab                        ; D37C
song_9c:
        .byte $1F,$0E                        ; D37E
        .byte $3F,$0D                        ; D380
        .byte $0A                            ; D382
        .byte $9F,$01                        ; D383
        .byte $BF,$20                        ; D385
        .dbyt snd_phrase_eeee                ; D387
        .byte $9F,$00                        ; D389
        .byte $BF,$00                        ; D38B
        .dbyt song_ac                        ; D38D
song_9d:
        .byte $1F,$02                        ; D38F
        .byte $09                            ; D391
        .byte $3F,$0D                        ; D392
        .byte $BF,$20                        ; D394
        .dbyt snd_phrase_eeee                ; D396
        .byte $BF,$00                        ; D398
        .dbyt song_ad                        ; D39A

; phrase called with $BF $20
snd_phrase_eeee:
        .byte $6F,$72,$74,$76                ; D39C
        .byte $7F,$01                        ; D3A0
        .byte $06,$5B,$07,$5B,$08,$5B,$0A,$5B,$9B,$06,$59,$07,$59,$08,$59,$0A ; D3A2
        .byte $59,$99,$05,$56,$06,$56,$07,$56,$08,$56,$09,$76,$0A,$76,$0B ; D3B2
        .byte $7F,$00                        ; D3C1
        .byte $96,$74,$72                    ; D3C3
        .byte $3F,$0F                        ; D3C6
        .byte $74,$79,$74,$72,$8F,$8D        ; D3C8
        .byte $7F,$01                        ; D3CE
        .byte $06,$4F,$07,$4F,$08,$4F,$0A,$4F,$AF,$8F ; D3D0
        .byte $7F,$00                        ; D3DA
        .byte $8F,$80                        ; D3DC
        .byte $BF,$30                        ; D3DE
song_ab:
        .byte $9F,$01                        ; D3E0
        .byte $20                            ; D3E2
song_aa:
        .byte $1F,$09                        ; D3E3
        .byte $3F,$0B                        ; D3E5
        .byte $08,$E0,$E0                    ; D3E7
song_aa_loop:
        .byte $80,$9B,$9B,$9B,$7B,$7E,$7B,$79,$96,$99,$7B,$7E,$7B,$79,$96,$99 ; D3EA
        .byte $7B,$7E,$7B,$79,$96,$99,$80,$94,$96,$99 ; D3FA
        .byte $7F,$01                        ; D404
        .byte $94                            ; D406
        .byte $7F,$00                        ; D407
        .byte $74,$76,$94,$92,$6F,$72,$60,$72,$8F,$8D,$8F,$8F,$8A,$8D ; D409
        .byte $7F,$01                        ; D417
        .byte $B4                            ; D419
        .byte $7F,$00                        ; D41A
        .byte $94,$6F,$72                    ; D41C
        .byte $7F,$01                        ; D41F
        .byte $94                            ; D421
        .byte $7F,$00                        ; D422
        .byte $94,$92,$94                    ; D424
        .byte $7F,$01                        ; D427
        .byte $B6                            ; D429
        .byte $7F,$00                        ; D42A
        .byte $96,$74,$76                    ; D42C
        .byte $7F,$01                        ; D42F
        .byte $B9,$99                        ; D431
        .byte $7F,$00                        ; D433
        .byte $99,$7B,$79,$76,$74,$72,$74,$72,$6F,$6D,$6F,$72,$6D,$8F,$92,$94 ; D435
        .byte $7F,$01                        ; D445
        .byte $52                            ; D447
        .byte $7F,$00                        ; D448
        .byte $32                            ; D44A
        .byte $7F,$01                        ; D44B
        .byte $54                            ; D44D
        .byte $7F,$00                        ; D44E
        .byte $34,$52,$8D,$92                ; D450
        .byte $7F,$01                        ; D454
        .byte $AF                            ; D456
        .byte $7F,$00                        ; D457
        .byte $AF,$80,$9B,$9B,$9B,$7B,$7E,$7B,$79,$96,$99,$7B,$7E,$7B,$79,$96 ; D459
        .byte $99,$7B,$7E,$7B,$79,$96,$99,$80,$94,$96,$99,$94,$76,$79,$94,$92 ; D469
        .byte $94,$52,$20,$54,$20,$52,$8F,$8D,$8F,$92,$94,$92 ; D479
        .byte $7F,$01                        ; D485
        .byte $B6                            ; D487
        .byte $7F,$00                        ; D488
        .byte $96,$99                        ; D48A
        .byte $7F,$01                        ; D48C
        .byte $9B                            ; D48E
        .byte $7F,$00                        ; D48F
        .byte $9B,$99,$96                    ; D491
        .byte $7F,$01                        ; D494
        .byte $B4                            ; D496
        .byte $7F,$00                        ; D497
        .byte $94,$99                        ; D499
        .byte $7F,$01                        ; D49B
        .byte $B6,$96                        ; D49D
        .byte $7F,$00                        ; D49F
        .byte $96,$B2,$94,$96                ; D4A1
        .byte $7F,$01                        ; D4A5
        .byte $99                            ; D4A7
        .byte $7F,$00                        ; D4A8
        .byte $99,$96,$99,$7B,$79,$7B,$79,$9B,$9E ; D4AA
        .byte $7F,$01                        ; D4B3
        .byte $BB                            ; D4B5
        .byte $7F,$00                        ; D4B6
        .byte $BB                            ; D4B8
        .byte $BF,$00                        ; D4B9
        .dbyt song_aa_loop                   ; D4BB
song_ac:
        .byte $1F,$07                        ; D4BD
        .byte $09                            ; D4BF
        .byte $3F,$0B                        ; D4C0
        .byte $20                            ; D4C2
        .byte $7F,$02                        ; D4C3
        .byte $87,$67,$67,$82,$85,$87,$67,$67,$82,$85,$87,$67,$67,$82,$85,$87 ; D4C5
        .byte $67,$67,$82,$85                ; D4D5
song_ac_rep:
        .byte $87,$67,$67,$82,$85,$87,$67,$67,$82,$85 ; D4D9
        .byte $BF,$01                        ; D4E3
        .dbyt song_ac_rep                    ; D4E5
        .byte $8C,$6C,$6C,$8A,$8C,$6E,$6E,$8C,$8A,$85,$8C,$8A,$87,$85,$67,$67 ; D4E7
        .byte $8A,$87,$85,$8C,$6C,$6C,$8A,$8C,$8E,$8C,$8A,$85,$87,$67,$67,$82 ; D4F7
        .byte $85,$87,$87,$82,$85            ; D507
        .byte $1F,$06                        ; D50C
        .byte $A0,$09,$3E,$3D,$20,$3C,$60,$80,$A0,$3E,$3D,$20,$3C,$60,$80,$A0 ; D50E
        .byte $3E,$3D,$20,$3C,$60,$A0,$3E,$3D,$20,$3C,$60,$3E,$3D,$20,$3C,$60 ; D51E
        .byte $09,$80                        ; D52E
        .byte $1F,$07                        ; D530
song_ac_rep2:
        .byte $87,$67,$67,$82,$85            ; D532
        .byte $BF,$03                        ; D537
        .dbyt song_ac_rep2                   ; D539
        .byte $8C,$6C,$6C,$8A,$8C,$6E,$6E,$8C,$8A,$85,$8C,$8A,$87,$85,$67,$67 ; D53B
        .byte $8A,$87,$85,$87,$67,$67,$8A,$8C,$85,$87,$8A,$85,$67,$65,$67,$65 ; D54B
        .byte $87,$8A                        ; D55B
        .byte $7F,$01                        ; D55D
        .byte $A7                            ; D55F
        .byte $7F,$00                        ; D560
        .byte $A7,$8C,$6C,$6C,$8A,$8C,$8E,$91,$8E,$91,$93,$8E,$93,$8E ; D562
        .byte $7F,$01                        ; D570
        .byte $B3                            ; D572
        .byte $7F,$00                        ; D573
        .byte $B3                            ; D575
        .byte $7F,$02                        ; D576
        .byte $BF,$00                        ; D578
        .dbyt song_ac_rep                    ; D57A
song_ad:
        .byte $1F,$01                        ; D57C
        .byte $07                            ; D57E
        .byte $3F,$0B                        ; D57F
        .byte $87,$67,$67,$82,$85,$87,$67,$67,$82,$85,$87,$67,$67,$82,$85,$87 ; D581
        .byte $67,$67,$82,$85                ; D591
song_ad_rep:
        .byte $87,$67,$67,$82,$85,$87,$67,$67,$82,$85 ; D595
        .byte $BF,$01                        ; D59F
        .dbyt song_ad_rep                    ; D5A1
        .byte $8C,$6C,$6C,$8A,$8C,$6E,$6E,$8C,$8A,$85,$8C,$8A,$87,$85,$67,$67 ; D5A3
        .byte $8A,$87,$85,$8C,$6C,$6C,$8A,$8C,$8E,$8C,$8A,$85,$87,$67,$67,$82 ; D5B3
        .byte $85,$87,$87,$82,$85            ; D5C3
        .byte $1F,$04                        ; D5C8
        .byte $A0,$09,$3E,$3D,$20,$3C,$60,$80,$A0,$3E,$3D,$20,$3C,$60,$80,$A0 ; D5CA
        .byte $3E,$3D,$20,$3C,$60,$A0,$3E,$3D,$20,$3C,$60,$3E,$3D,$20,$3C,$60 ; D5DA
        .byte $07,$80                        ; D5EA
        .byte $1F,$01                        ; D5EC
song_ad_rep2:
        .byte $87,$67,$67,$82,$85            ; D5EE
        .byte $BF,$03                        ; D5F3
        .dbyt song_ad_rep2                   ; D5F5
        .byte $8C,$6C,$6C,$8A,$8C,$6E,$6E,$8C,$8A,$85,$8C,$8A,$87,$85,$67,$67 ; D5F7
        .byte $8A,$87,$85,$87,$67,$67,$8A,$8C,$85,$87,$8A,$85,$67,$65,$67,$65 ; D607
        .byte $87,$8A                        ; D617
        .byte $7F,$01                        ; D619
        .byte $A7                            ; D61B
        .byte $7F,$00                        ; D61C
        .byte $A7,$8C,$6C,$6C,$8A,$8C,$8E,$91,$8E,$91,$93,$8E,$93,$8E ; D61E
        .byte $7F,$01                        ; D62C
        .byte $B3                            ; D62E
        .byte $7F,$00                        ; D62F
        .byte $B3                            ; D631
        .byte $7F,$02                        ; D632
        .byte $BF,$00                        ; D634
        .dbyt song_ad_rep                    ; D636
song_ba:
        .byte $FF                            ; D638
song_bb:
        .byte $FF                            ; D639
song_bc:
        .byte $FF                            ; D63A
song_bd:
        .byte $FF                            ; D63B
song_cb:
        .byte $9F,$01                        ; D63C
song_ca:
        .byte $1F,$09                        ; D63E
        .byte $3F,$0B                        ; D640
        .byte $08                            ; D642
song_ca_loop:
        .byte $9B,$7E,$7B,$99,$96,$7B,$79,$96,$94,$92,$74,$76,$99,$94,$92 ; D643
        .byte $7F,$01                        ; D652
        .byte $8F                            ; D654
        .byte $7F,$00                        ; D655
        .byte $6F,$72,$8F,$8D,$6A,$6D,$6A,$6D,$8F,$6A,$6D,$6A,$6D,$8F,$6A,$6D ; D657
        .byte $8F                            ; D667
        .byte $7F,$01                        ; D668
        .byte $92                            ; D66A
        .byte $7F,$00                        ; D66B
        .byte $72,$76,$94,$92,$8F,$92,$8F,$8D ; D66D
        .byte $7F,$01                        ; D675
        .byte $AA,$8D,$8F,$B2,$8F            ; D677
        .byte $7F,$00                        ; D67C
        .byte $8D                            ; D67E
        .byte $7F,$01                        ; D67F
        .byte $B2                            ; D681
        .byte $7F,$00                        ; D682
        .byte $92,$94                        ; D684
        .byte $7F,$01                        ; D686
        .byte $B6                            ; D688
        .byte $7F,$00                        ; D689
        .byte $B6,$79,$76,$74,$72,$6F,$72,$6F,$6D,$6F,$72,$60,$72,$8F,$8D ; D68B
        .byte $7F,$01                        ; D69A
        .byte $AF,$8A,$8D,$AF                ; D69C
        .byte $7F,$00                        ; D6A0
        .byte $AF                            ; D6A2
        .byte $BF,$00                        ; D6A3
        .dbyt song_ca_loop                   ; D6A5
song_cc:
        .byte $1F,$07                        ; D6A7
        .byte $09                            ; D6A9
        .byte $3F,$0B                        ; D6AA
song_cc_loop:
        .byte $7F,$02                        ; D6AC
        .byte $87,$67,$67,$82,$85,$87,$67,$67,$82,$85,$87,$67,$67,$82,$85 ; D6AE
        .byte $7F,$00                        ; D6BD
        .byte $87,$8A,$87,$85                ; D6BF
        .byte $BF,$00                        ; D6C3
        .dbyt song_cc_loop                   ; D6C5
song_cd:
        .byte $1F,$01                        ; D6C7
        .byte $06                            ; D6C9
        .byte $3F,$0B                        ; D6CA
        .byte $BF,$00                        ; D6CC
        .dbyt song_cc_loop                   ; D6CE
song_db:
        .byte $9F,$01                        ; D6D0
        .byte $20                            ; D6D2
song_da:
        .byte $1F,$0E                        ; D6D3
        .byte $3F,$0A                        ; D6D5
        .byte $09                            ; D6D7
song_da_loop:
        .byte $8C,$8C,$8F,$8F,$91,$91,$94,$94 ; D6D8
        .byte $7F,$01                        ; D6E0
        .byte $96                            ; D6E2
        .byte $7F,$00                        ; D6E3
        .byte $76,$78,$96,$94                ; D6E5
        .byte $7F,$01                        ; D6E9
        .byte $91                            ; D6EB
        .byte $7F,$00                        ; D6EC
        .byte $71,$74,$91,$8F,$6C,$6C,$8C,$8F,$8F,$91,$71,$71,$94,$94,$76,$78 ; D6EE
        .byte $76,$74,$71,$74,$71,$6F,$6C,$6F,$6C,$6A,$6C,$6F,$6C,$6A ; D6FE
        .byte $7F,$01                        ; D70C
        .byte $88                            ; D70E
        .byte $7F,$00                        ; D70F
        .byte $68,$68,$8A,$AF                ; D711
        .byte $7F,$01                        ; D715
        .byte $AC                            ; D717
        .byte $7F,$00                        ; D718
        .byte $8C                            ; D71A
        .byte $7F,$01                        ; D71B
        .byte $8A                            ; D71D
        .byte $7F,$00                        ; D71E
        .byte $6A,$6C,$8A,$88                ; D720
        .byte $7F,$01                        ; D724
        .byte $8A                            ; D726
        .byte $7F,$00                        ; D727
        .byte $6A,$6C,$8A,$88                ; D729
        .byte $7F,$01                        ; D72D
        .byte $88                            ; D72F
        .byte $7F,$00                        ; D730
        .byte $68,$68,$8A,$B1                ; D732
        .byte $7F,$01                        ; D736
        .byte $AC                            ; D738
        .byte $7F,$00                        ; D739
        .byte $8C,$6A,$8A,$6C,$8F,$91,$6F,$8F,$71,$94,$96 ; D73B
        .byte $BF,$00                        ; D746
        .dbyt song_da_loop                   ; D748
song_dc:
        .byte $1F,$0E                        ; D74A
        .byte $08                            ; D74C
        .byte $3F,$0A                        ; D74D
song_dc_loop:
        .byte $87,$87,$8A,$8A,$8C,$8C,$8F,$8F ; D74F
        .byte $7F,$01                        ; D757
        .byte $91                            ; D759
        .byte $7F,$00                        ; D75A
        .byte $71,$73,$91,$8F                ; D75C
        .byte $7F,$01                        ; D760
        .byte $8C                            ; D762
        .byte $7F,$00                        ; D763
        .byte $6C,$6F,$8C,$8A,$67,$67,$87,$8A,$8A,$6C,$6C,$8C,$8F,$8F,$71,$73 ; D765
        .byte $71,$6F,$6C,$6F,$6C,$6A,$67,$6A,$67,$65,$67,$6A,$67,$65 ; D775
        .byte $7F,$01                        ; D783
        .byte $83                            ; D785
        .byte $7F,$00                        ; D786
        .byte $63,$63,$85,$AA                ; D788
        .byte $7F,$01                        ; D78C
        .byte $A7                            ; D78E
        .byte $7F,$00                        ; D78F
        .byte $87                            ; D791
        .byte $7F,$01                        ; D792
        .byte $85                            ; D794
        .byte $7F,$00                        ; D795
        .byte $65,$67,$85,$83                ; D797
        .byte $7F,$01                        ; D79B
        .byte $85                            ; D79D
        .byte $7F,$00                        ; D79E
        .byte $65,$67,$85,$83                ; D7A0
        .byte $7F,$01                        ; D7A4
        .byte $83                            ; D7A6
        .byte $7F,$00                        ; D7A7
        .byte $63,$63,$87,$AC                ; D7A9
        .byte $7F,$01                        ; D7AD
        .byte $A7                            ; D7AF
        .byte $7F,$00                        ; D7B0
        .byte $87,$65,$85,$67,$8A,$8C,$6A,$8A,$6C,$8F,$91 ; D7B2
        .byte $BF,$00                        ; D7BD
        .dbyt song_dc_loop                   ; D7BF
song_dd:
        .byte $1F,$03                        ; D7C1
        .byte $0C                            ; D7C3
        .byte $3F,$0A                        ; D7C4
        .byte $7F,$02                        ; D7C6
song_dd_loop:
        .byte $92,$99,$92,$99,$92,$99,$92,$99,$8B,$92,$8B,$92,$8B,$92,$8B,$92 ; D7C8
        .byte $92,$99,$92,$99,$92,$99,$92,$99,$8B,$92,$8B,$92,$8D,$96,$8D,$96 ; D7D8
        .byte $8F,$96,$8A,$96,$8F,$96,$6F,$6E,$6D,$6C,$8B,$92,$86,$92,$8B,$92 ; D7E8
        .byte $86,$92,$8F,$96,$8A,$96,$8F,$96,$6F,$6E,$6D,$6C,$8B,$72,$72,$8B ; D7F8
        .byte $72,$72,$8D,$74,$74,$8D,$74,$74 ; D808
        .byte $BF,$00                        ; D810
        .dbyt song_dd_loop                   ; D812
song_ea:
        .byte $1F,$0E                        ; D814
        .byte $3F,$06                        ; D816
        .byte $20,$07                        ; D818
song_ea_rep:
        .byte $9B,$9D,$99,$9B,$96,$79,$79,$96,$B4,$96,$99,$94,$96,$99,$94,$96 ; D81A
        .byte $BF,$01                        ; D82A
        .dbyt song_ea_rep                    ; D82C
        .byte $91,$94,$91,$94,$B6,$B4,$B6,$B8,$B6,$B4,$B1,$B4,$AF,$B4,$AD,$B4 ; D82E
        .byte $B6,$B4                        ; D83E
        .byte $7F,$01                        ; D840
        .byte $D1                            ; D842
        .byte $7F,$00                        ; D843
        .byte $B1,$8F,$91                    ; D845
        .byte $7F,$01                        ; D848
        .byte $B4                            ; D84A
        .byte $7F,$00                        ; D84B
        .byte $B4,$B1,$B4                    ; D84D
        .byte $7F,$01                        ; D850
        .byte $B6                            ; D852
        .byte $7F,$00                        ; D853
        .byte $B6,$B6,$94,$96                ; D855
        .byte $7F,$01                        ; D859
        .byte $D9,$B9                        ; D85B
        .byte $7F,$00                        ; D85D
        .byte $B9,$BB,$79,$40,$7B,$40,$79,$B6,$B4,$B1,$B4,$B6,$B9,$94,$96,$99 ; D85F
        .byte $96,$B6,$B6                    ; D86F
        .byte $7F,$01                        ; D872
        .byte $D6,$B6                        ; D874
        .byte $7F,$00                        ; D876
        .byte $B6                            ; D878
        .byte $BF,$00                        ; D879
        .dbyt song_ea_rep                    ; D87B
song_eb:
        .byte $1F,$0E                        ; D87D
        .byte $3F,$06                        ; D87F
        .byte $07,$20                        ; D881
        .byte $9F,$01                        ; D883
song_eb_rep:
        .byte $9B,$9D,$99,$9B                ; D885
        .byte $1F,$04                        ; D889
        .byte $3E,$3D,$20,$3C,$60            ; D88B
        .byte $1F,$0E                        ; D890
        .byte $79,$79,$96,$B4,$96,$99,$94    ; D892
        .byte $1F,$06                        ; D899
        .byte $3E,$3D,$20,$3C,$60            ; D89B
        .byte $1F,$0E                        ; D8A0
        .byte $99,$94,$96                    ; D8A2
        .byte $BF,$01                        ; D8A5
        .dbyt song_eb_rep                    ; D8A7
        .byte $91,$94,$91,$94                ; D8A9
        .byte $1F,$04                        ; D8AD
        .byte $3E,$3D,$20,$3C,$60,$80        ; D8AF
        .byte $1F,$0E                        ; D8B5
        .byte $B4,$B6,$B8                    ; D8B7
        .byte $1F,$06                        ; D8BA
        .byte $3E,$3D,$20,$3C,$60,$80        ; D8BC
        .byte $1F,$0E                        ; D8C2
        .byte $B4,$B1,$B4                    ; D8C4
        .byte $1F,$04                        ; D8C7
        .byte $3E,$3D,$20,$3C,$60,$80        ; D8C9
        .byte $1F,$0E                        ; D8CF
        .byte $B4,$AD,$B4                    ; D8D1
        .byte $1F,$06                        ; D8D4
        .byte $3E,$3D,$20,$3C,$60,$80        ; D8D6
        .byte $1F,$0E                        ; D8DC
        .byte $B4                            ; D8DE
        .byte $7F,$01                        ; D8DF
        .byte $D1                            ; D8E1
        .byte $1F,$04                        ; D8E2
        .byte $3E,$3D,$20,$3C                ; D8E4
        .byte $1F,$0E                        ; D8E8
        .byte $71,$91,$8F,$91                ; D8EA
        .byte $7F,$01                        ; D8EE
        .byte $B4                            ; D8F0
        .byte $7F,$00                        ; D8F1
        .byte $B4                            ; D8F3
        .byte $1F,$04                        ; D8F4
        .byte $3E,$3D,$20,$3C                ; D8F6
        .byte $1F,$0E                        ; D8FA
        .byte $91                            ; D8FC
        .byte $7F,$00                        ; D8FD
        .byte $71,$B4                        ; D8FF
        .byte $7F,$01                        ; D901
        .byte $D6                            ; D903
        .byte $1F,$04                        ; D904
        .byte $3E,$3D,$20,$3C                ; D906
        .byte $1F,$0E                        ; D90A
        .byte $96                            ; D90C
        .byte $7F,$00                        ; D90D
        .byte $76,$94,$96                    ; D90F
        .byte $7F,$01                        ; D912
        .byte $D9                            ; D914
        .byte $1F,$04                        ; D915
        .byte $3E,$3D,$20,$3C                ; D917
        .byte $1F,$0E                        ; D91B
        .byte $99,$B9                        ; D91D
        .byte $7F,$00                        ; D91F
        .byte $79,$BB,$79,$40,$7B,$40,$79    ; D921
        .byte $1F,$04                        ; D928
        .byte $3E,$3D,$20,$3C,$60,$80        ; D92A
        .byte $1F,$0E                        ; D930
        .byte $B4,$B1,$B4                    ; D932
        .byte $1F,$06                        ; D935
        .byte $3E,$3D,$20,$3C,$60,$80        ; D937
        .byte $1F,$0E                        ; D93D
        .byte $B9,$94,$96,$99,$96            ; D93F
        .byte $1F,$04                        ; D944
        .byte $3E,$3D,$20,$3C,$60            ; D946
        .byte $1F,$0E                        ; D94B
        .byte $80,$B6                        ; D94D
        .byte $7F,$01                        ; D94F
        .byte $D6                            ; D951
        .byte $7F,$00                        ; D952
        .byte $1F,$06                        ; D954
        .byte $3E,$3D,$20,$3C,$60            ; D956
        .byte $1F,$0E                        ; D95B
        .byte $80,$A0                        ; D95D
        .byte $BF,$00                        ; D95F
        .dbyt song_eb_rep                    ; D961
song_ec:
        .byte $1F,$02                        ; D963
        .byte $3F,$06                        ; D965
        .byte $09                            ; D967
song_ec_rep:
        .byte $B6,$B4,$B3,$B1,$94,$91,$96,$91,$94,$91,$96,$91 ; D968
        .byte $BF,$01                        ; D974
        .dbyt song_ec_rep                    ; D976
song_ec_rep2:
        .byte $B1,$B1,$AA,$AF                ; D978
        .byte $BF,$07                        ; D97C
        .dbyt song_ec_rep2                   ; D97E
        .byte $96,$98,$96,$94,$B6,$91,$94,$96,$91,$94,$96 ; D980
        .byte $7F,$01                        ; D98B
        .byte $B9                            ; D98D
        .byte $7F,$00                        ; D98E
        .byte $B9,$BB,$B9,$B6,$B4,$96,$91,$94,$95 ; D990
        .byte $7F,$01                        ; D999
        .byte $B6                            ; D99B
        .byte $7F,$00                        ; D99C
        .byte $B6                            ; D99E
        .byte $BF,$00                        ; D99F
        .dbyt song_ec_rep                    ; D9A1
song_ed:
        .byte $1F,$04                        ; D9A3
        .byte $3F,$06                        ; D9A5
        .byte $08                            ; D9A7
song_ed_loop:
        .byte $47,$46,$45,$46,$80,$A0,$5E,$5D,$40,$5C,$5B,$5A,$60,$A0 ; D9A8
        .byte $BF,$00                        ; D9B6
        .dbyt song_ed_loop                   ; D9B8
song_fa:
        .byte $1F,$09                        ; D9BA
        .byte $3F,$0A                        ; D9BC
        .byte $07                            ; D9BE
song_fa_loop:
        .byte $7F,$01                        ; D9BF
        .byte $B7                            ; D9C1
        .byte $7F,$00                        ; D9C2
        .byte $97,$99                        ; D9C4
        .byte $7F,$01                        ; D9C6
        .byte $BB                            ; D9C8
        .byte $7F,$00                        ; D9C9
        .byte $9B,$99,$9B,$7B,$7E,$9B,$99,$76,$79,$7B,$79,$96,$94 ; D9CB
        .byte $7F,$01                        ; D9D8
        .byte $B6                            ; D9DA
        .byte $7F,$00                        ; D9DB
        .byte $96,$94,$71,$74,$76,$74,$91,$8F,$91,$71,$6F,$91,$94,$96,$76,$74 ; D9DD
        .byte $96,$99,$7B,$7B,$7B,$7B,$99,$99,$96,$96,$99,$99,$9B,$7B,$79,$9B ; D9ED
        .byte $9E                            ; D9FD
        .byte $7F,$01                        ; D9FE
        .byte $BB                            ; DA00
        .byte $7F,$00                        ; DA01
        .byte $99,$96,$94,$74,$71,$8F,$91,$94,$91,$94,$96,$79,$76,$79,$7D,$9B ; DA03
        .byte $99,$96,$94,$92,$91            ; DA13
song_fa_rep:
        .byte $7F,$01                        ; DA18
        .byte $B2                            ; DA1A
        .byte $7F,$00                        ; DA1B
        .byte $92,$8F                        ; DA1D
        .byte $7F,$01                        ; DA1F
        .byte $B4                            ; DA21
        .byte $7F,$00                        ; DA22
        .byte $94,$91,$96,$76,$74,$96,$99,$9B,$99,$96,$94 ; DA24
        .byte $7F,$01                        ; DA2F
        .byte $B2                            ; DA31
        .byte $7F,$00                        ; DA32
        .byte $92,$8F,$92,$94,$96,$99        ; DA34
        .byte $7F,$01                        ; DA3A
        .byte $9B                            ; DA3C
        .byte $7F,$00                        ; DA3D
        .byte $7B,$79,$76,$79,$7B,$7E        ; DA3F
        .byte $7F,$01                        ; DA45
        .byte $BB                            ; DA47
        .byte $7F,$00                        ; DA48
        .byte $9B,$80                        ; DA4A
        .byte $BF,$01                        ; DA4C
        .dbyt song_fa_rep                    ; DA4E
        .byte $BF,$00                        ; DA50
        .dbyt song_fa_loop                   ; DA52
song_fb:
        .byte $1F,$09                        ; DA54
        .byte $3F,$0A                        ; DA56
        .byte $05                            ; DA58
        .byte $9F,$01                        ; DA59
        .byte $20                            ; DA5B
        .byte $7F,$01                        ; DA5C
song_fb_loop:
        .byte $B7,$07,$3A,$39,$20,$38,$05,$60 ; DA5E
        .byte $7F,$00                        ; DA66
        .byte $99                            ; DA68
        .byte $7F,$01                        ; DA69
        .byte $BB,$07,$3A,$39,$20,$38,$05,$60 ; DA6B
        .byte $7F,$00                        ; DA73
        .byte $97,$9B,$7B,$7E,$07,$3A,$39,$20,$38,$05,$60,$99,$76,$79,$7B,$79 ; DA75
        .byte $07,$3A,$39,$20,$38,$05,$60,$94 ; DA85
        .byte $7F,$01                        ; DA8D
        .byte $B6,$07,$3A,$39,$20,$38,$05,$60 ; DA8F
        .byte $7F,$00                        ; DA97
        .byte $94,$71,$74,$76,$74,$07,$3A,$39,$20,$38,$05,$60,$8F,$91,$71,$6F ; DA99
        .byte $07,$3A,$39,$20,$38,$05,$60,$94,$96,$76,$74,$07,$3A,$39,$20,$38 ; DAA9
        .byte $05,$60,$99,$7B,$7B,$7B,$7B,$07,$3A,$39,$20,$38,$05,$60,$99,$96 ; DAB9
        .byte $96,$07,$3A,$39,$20,$38,$05,$60,$99,$9B,$7B,$79,$07,$3A,$39,$20 ; DAC9
        .byte $38,$05,$60,$9E                ; DAD9
        .byte $7F,$01                        ; DADD
        .byte $BB,$07,$3A,$39,$20,$38,$05,$60 ; DADF
        .byte $7F,$00                        ; DAE7
        .byte $96,$94,$74,$71,$07,$3A,$39,$20,$38,$05,$60,$91,$94,$91,$07,$3A ; DAE9
        .byte $39,$20,$38,$60,$3A,$39,$20,$38,$05,$60,$79,$76,$79,$7D,$07,$3A ; DAF9
        .byte $39,$20,$38,$05,$60,$99,$96,$94,$07,$3A,$39,$20,$38,$60,$3A,$39 ; DB09
        .byte $20,$38,$05,$60                ; DB19
        .byte $7F,$01                        ; DB1D
song_fb_rep:
        .byte $B2,$07,$3A,$39,$20,$38,$05,$60 ; DB1F
        .byte $7F,$00                        ; DB27
        .byte $8F                            ; DB29
        .byte $7F,$01                        ; DB2A
        .byte $B4,$07,$3A,$39,$20,$38,$05,$60 ; DB2C
        .byte $7F,$00                        ; DB34
        .byte $91,$96,$76,$74,$07,$3A,$39,$20,$38,$60,$3A,$39,$20,$38,$05,$60 ; DB36
        .byte $9B,$99,$07,$3A,$39,$20,$38,$05,$60,$94 ; DB46
        .byte $7F,$01                        ; DB50
        .byte $B2,$07,$3A,$39,$20,$38,$05,$60 ; DB52
        .byte $7F,$00                        ; DB5A
        .byte $8F,$92,$94,$07,$3A,$39,$20,$38,$05,$60,$99 ; DB5C
        .byte $7F,$01                        ; DB67
        .byte $9B                            ; DB69
        .byte $7F,$00                        ; DB6A
        .byte $7B,$79,$07,$3A,$39,$20,$38,$05,$60,$7B,$7E ; DB6C
        .byte $7F,$01                        ; DB77
        .byte $BB,$07,$3A,$39,$20,$38,$60,$3A,$39,$20,$38,$05,$60 ; DB79
        .byte $BF,$01                        ; DB86
        .dbyt song_fb_rep                    ; DB88
        .byte $BF,$00                        ; DB8A
        .dbyt song_fb_loop                   ; DB8C
song_fc:
        .byte $1F,$08                        ; DB8E
        .byte $3F,$0A                        ; DB90
        .byte $07                            ; DB92
        .byte $7F,$02                        ; DB93
song_fc_rep:
        .byte $8D,$99,$09,$37,$36,$20,$35,$60,$07,$99,$8D,$99,$09,$37,$36,$20 ; DB95
        .byte $35,$60,$07,$99,$8D,$99,$09,$37,$36,$20,$35,$60,$07,$99,$8D,$99 ; DBA5
        .byte $09,$37,$36,$20,$35,$60,$07,$99,$8C,$98,$09,$37,$36,$20,$35,$60 ; DBB5
        .byte $07,$98,$8C,$98,$09,$37,$36,$20,$35,$60,$07,$98,$8C,$98,$09,$37 ; DBC5
        .byte $36,$20,$35,$60,$37,$36,$20,$35,$60,$07,$8C,$98,$09,$37,$36,$20 ; DBD5
        .byte $35,$60,$37,$36,$20,$35,$60,$07 ; DBE5
        .byte $BF,$01                        ; DBED
        .dbyt song_fc_rep                    ; DBEF
song_fc_rep2:
        .byte $8A,$8A,$09,$37,$36,$20,$35,$60,$07,$8A,$8C,$8C,$09,$37,$36,$20 ; DBF1
        .byte $35,$60,$07,$8C,$8D,$8D,$09,$37,$36,$20,$35,$60,$37,$36,$20,$35 ; DC01
        .byte $60,$07,$98,$99,$09,$37,$36,$20,$35,$60,$07,$8D,$8A,$8A,$09,$37 ; DC11
        .byte $36,$20,$35,$60,$07,$8A,$8C,$8C,$09,$37,$36,$20,$35,$60,$07,$8C ; DC21
        .byte $8D,$8D,$09,$37,$36,$20,$35,$60,$07,$8D,$B9,$09,$37,$36,$20,$35 ; DC31
        .byte $60,$37,$36,$20,$35,$60,$07    ; DC41
        .byte $BF,$01                        ; DC48
        .dbyt song_fc_rep2                   ; DC4A
        .byte $BF,$00                        ; DC4C
        .dbyt song_fc_rep                    ; DC4E
song_fd:
        .byte $1F,$02                        ; DC50
        .byte $3F,$0A                        ; DC52
        .byte $09,$20                        ; DC54
        .byte $7F,$02                        ; DC56
song_fd_rep:
        .byte $8D,$99,$8D,$99,$8D,$99,$8D,$99,$8D,$99,$8D,$99,$8D,$99,$8D,$99 ; DC58
        .byte $8C,$98,$8C,$98,$8C,$98,$8C,$98,$8C,$98,$8C,$98,$8C,$98,$8C,$98 ; DC68
        .byte $BF,$01                        ; DC78
        .dbyt song_fd_rep                    ; DC7A
song_fd_rep2:
        .byte $8A,$8A,$96,$8A,$8C,$8C,$98,$8C,$8D,$8D,$99,$8D,$98,$99,$94,$8D ; DC7C
        .byte $8A,$8A,$96,$8A,$8C,$8C,$98,$8C,$8D,$8D,$99,$8D,$B9,$A0 ; DC8C
        .byte $BF,$01                        ; DC9A
        .dbyt song_fd_rep2                   ; DC9C
        .byte $BF,$00                        ; DC9E
        .dbyt song_fd_rep                    ; DCA0

; level 0..15 -> attenuation latch byte for channel 0 volume ($9F..$90); channel bits are ORed in
volume_to_atten:
        .byte $9F,$9E,$9D,$9C,$9B,$9A,$99,$98,$97,$96,$95,$94,$93,$92,$91,$90 ; DCA2
snd_cmd_table:
        .dbyt sndcmd_set_pitch_table         ; DCB2
        .dbyt sndcmd_set_tempo               ; DCB4
        .dbyt sndcmd_set_volume              ; DCB6
        .dbyt sndcmd_set_envelope            ; DCB8
        .dbyt sndcmd_set_detune              ; DCBA
        .dbyt sndcmd_flow                    ; DCBC
        .dbyt sndcmd_set_pitch_table2        ; DCBE
        .dbyt sndcmd_end                     ; DCC0

; 50 pointers, entry n = period_table + 4*n, i.e. each step transposes by two entries.
; Only the first 50 point inside period_table; the highest index found in the streams is 45.
pitch_table_ptrs:
        .dbyt period_table                   ; DCC2
        .dbyt pitch_01                       ; DCC4
        .dbyt pitch_02                       ; DCC6
        .dbyt pitch_03                       ; DCC8
        .dbyt pitch_04                       ; DCCA
        .dbyt pitch_05                       ; DCCC
        .dbyt pitch_06                       ; DCCE
        .dbyt pitch_07                       ; DCD0
        .dbyt pitch_08                       ; DCD2
        .dbyt pitch_09                       ; DCD4
        .dbyt pitch_10                       ; DCD6
        .dbyt pitch_11                       ; DCD8
        .dbyt pitch_12                       ; DCDA
        .dbyt pitch_13                       ; DCDC
        .dbyt pitch_14                       ; DCDE
        .dbyt pitch_15                       ; DCE0
        .dbyt pitch_16                       ; DCE2
        .dbyt pitch_17                       ; DCE4
        .dbyt pitch_18                       ; DCE6
        .dbyt pitch_19                       ; DCE8
        .dbyt pitch_20                       ; DCEA
        .dbyt pitch_21                       ; DCEC
        .dbyt pitch_22                       ; DCEE
        .dbyt pitch_23                       ; DCF0
        .dbyt pitch_24                       ; DCF2
        .dbyt pitch_25                       ; DCF4
        .dbyt pitch_26                       ; DCF6
        .dbyt pitch_27                       ; DCF8
        .dbyt pitch_28                       ; DCFA
        .dbyt pitch_29                       ; DCFC
        .dbyt pitch_30                       ; DCFE
        .dbyt pitch_31                       ; DD00
        .dbyt pitch_32                       ; DD02
        .dbyt pitch_33                       ; DD04
        .dbyt pitch_34                       ; DD06
        .dbyt pitch_35                       ; DD08
        .dbyt pitch_36                       ; DD0A
        .dbyt pitch_37                       ; DD0C
        .dbyt pitch_38                       ; DD0E
        .dbyt pitch_39                       ; DD10
        .dbyt pitch_40                       ; DD12
        .dbyt pitch_41                       ; DD14
        .dbyt pitch_42                       ; DD16
        .dbyt pitch_43                       ; DD18
        .dbyt pitch_44                       ; DD1A
        .dbyt pitch_45                       ; DD1C
        .dbyt pitch_46                       ; DD1E
        .dbyt pitch_47                       ; DD20
        .dbyt pitch_48                       ; DD22
        .dbyt pitch_49                       ; DD24
        .dbyt $ADB8,$ADBC,$ADC0,$ADC4,$ADC8,$ADCC,$ADCC,$ADD0 ; DD26
        .dbyt $ADD4,$ADD8,$ADDC,$ADE0,$ADE4,$ADE8,$ADEC,$ADF0 ; DD36
        .dbyt $ADF4,$ADF8,$ADFC,$AE00,$AE04,$AE08,$AE0C,$AE10 ; DD46
        .dbyt $AE14,$AE18,$AE1C,$AE20,$AE24,$AE28,$AE2C,$AE30 ; DD56
        .dbyt $AE34,$AE38,$AE3C,$AE40,$AE44,$AE48,$AE4C,$AE50 ; DD66
        .dbyt $AE54,$AE58,$AE5C,$AE60,$AE64,$AE68,$AE6C,$AE70 ; DD76
        .dbyt $AE74,$AE78                    ; DD86

; 100 tone periods (big endian). Semitone steps at first; $AD7E onward is a second run.
period_table:
        .dbyt $0434,$03F4                    ; DD8A
pitch_01:
        .dbyt $03BC,$0386                    ; DD8E
pitch_02:
        .dbyt $0353,$0324                    ; DD92
pitch_03:
        .dbyt $02F6,$02CC                    ; DD96
pitch_04:
        .dbyt $02A4,$027E                    ; DD9A
pitch_05:
        .dbyt $025A,$0238                    ; DD9E
pitch_06:
        .dbyt $0218,$01FA                    ; DDA2
pitch_07:
        .dbyt $01DE,$01C3                    ; DDA6
pitch_08:
        .dbyt $01AA,$0192                    ; DDAA
pitch_09:
        .dbyt $017B,$0166                    ; DDAE
pitch_10:
        .dbyt $0152,$013F                    ; DDB2
pitch_11:
        .dbyt $012D,$011C                    ; DDB6
pitch_12:
        .dbyt $010C,$00FD                    ; DDBA
pitch_13:
        .dbyt $00EF,$00E1                    ; DDBE
pitch_14:
        .dbyt $00D5,$00C9                    ; DDC2
pitch_15:
        .dbyt $00BE,$00B3                    ; DDC6
pitch_16:
        .dbyt $00A9,$009F                    ; DDCA
pitch_17:
        .dbyt $0097,$008E                    ; DDCE
pitch_18:
        .dbyt $0086,$007F                    ; DDD2
pitch_19:
        .dbyt $0078,$0071                    ; DDD6
pitch_20:
        .dbyt $006A,$0064                    ; DDDA
pitch_21:
        .dbyt $005F,$005A                    ; DDDE
pitch_22:
        .dbyt $0055,$0050                    ; DDE2
pitch_23:
        .dbyt $004B,$0047                    ; DDE6
pitch_24:
        .dbyt $0043,$003F                    ; DDEA
pitch_25:
        .dbyt $003C,$0038                    ; DDEE
pitch_26:
        .dbyt $0035,$0032                    ; DDF2
pitch_27:
        .dbyt $002F,$002D                    ; DDF6
pitch_28:
        .dbyt $002A,$0028                    ; DDFA
pitch_29:
        .dbyt $0026,$0024                    ; DDFE
pitch_30:
        .dbyt $0022,$001F                    ; DE02
pitch_31:
        .dbyt $001D,$001C                    ; DE06
pitch_32:
        .dbyt $001A,$0019                    ; DE0A
pitch_33:
        .dbyt $0017,$0016                    ; DE0E
pitch_34:
        .dbyt $0015,$0013                    ; DE12
pitch_35:
        .dbyt $0012,$001A                    ; DE16
pitch_36:
        .dbyt $0019,$0017                    ; DE1A
pitch_37:
        .dbyt $0016,$0015                    ; DE1E
pitch_38:
        .dbyt $0013,$0012                    ; DE22
pitch_39:
        .dbyt $0011,$0010                    ; DE26
pitch_40:
        .dbyt $000F,$000E                    ; DE2A
pitch_41:
        .dbyt $000E,$000D                    ; DE2E
pitch_42:
        .dbyt $000C,$000B                    ; DE32
pitch_43:
        .dbyt $000B,$000A                    ; DE36
pitch_44:
        .dbyt $0009,$0008                    ; DE3A
pitch_45:
        .dbyt $0007,$0006                    ; DE3E
pitch_46:
        .dbyt $0005,$0004                    ; DE42
pitch_47:
        .dbyt $0003,$0002                    ; DE46
pitch_48:
        .dbyt $0001,$0001                    ; DE4A
pitch_49:
        .dbyt $0001,$0001                    ; DE4E

; initial track records, $15 bytes each. Only the first 22 bytes are copied for the effect.
trk_sfx_init:
        .byte $01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; DE52
        .byte $01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; DE67

; four initial music records are copied ($54 bytes); the remaining 42 bytes are not referenced
trk_music_init:
        .byte $01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; DE7C
        .byte $01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; DE91
        .byte $01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; DEA6
        .byte $01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; DEBB
        .byte $01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; DED0
        .byte $01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; DEE5
