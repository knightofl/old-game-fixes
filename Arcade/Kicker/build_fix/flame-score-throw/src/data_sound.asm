* data_sound - starts at $E51E

* ---- SOUND DATA. Played by the NMI driver ($A75C, per-channel step $AA70).
*
* Request byte (snd_cmd): $00 silence all; $01-$17 start effect n (ignored while effect $0C
* or $15 is playing); $20-$3F set music tick length to value-$20; $40-$4F start song value-$40
* (ignored while song 9 is playing); $80-$FF and $18-$1F do nothing.
*
* Effects use one driver channel (SN76489 #2 tone 1 with #1 tone 3 or noise). Songs use four:
* a = #2 tone 2, b = #2 tone 3, c = #1 tone 1, d = #1 tone 2.
*
* STREAM FORMAT (byte = ddd nnnnn)
* ddd>0, nnnnn=1..30  note nnnnn. Songs: length 1<<(ddd-1) ticks. Effects: always 1 tick.
* ddd>0, nnnnn=0      rest ($00: silent, 256 ticks in a song)
* $01-$0F, $11-$1E    set start volume (6,X), 15 = loudest; takes no time
* $10 v               v<>0: write v to SN #1 (noise control) and route the effect to noise;
* v=0: leave noise mode
* $1F n   pitch table n: period table pitch_table_ptrs[n] = period_table + 4n (transpose)
* $3F n   tick length = n NMIs
* $5F n   volume n (start and current)
* $7F n   envelope: 1 hold, 2 fade every tick, other fade every second tick (songs only)
* $9F n   detune added to the period
* $BF $00 hi lo   jump
* $BF n hi lo     n = 1..: jump back n times, then continue (block plays n+1 times)
* $BF $20 hi lo   call (one level, return address kept in $13,X)
* $BF $30         return
* $DF n   second voice pitch table n for effects (0 = same as first)
* $FF     end: silence and switch the channel off
* Note period = word at pitch table + 2*(nnnnn-1).
*
* sfx_stream_table: effect number * 2 -> stream ($A800)
sfx_stream_table
        FDB    sfx_00                   ; E51E
        FDB    sfx_01                   ; E520
        FDB    sfx_02                   ; E522
        FDB    sfx_03                   ; E524
        FDB    sfx_04                   ; E526
        FDB    sfx_05                   ; E528
        FDB    sfx_06                   ; E52A
        FDB    sfx_07                   ; E52C
        FDB    sfx_08                   ; E52E
        FDB    sfx_09                   ; E530
        FDB    sfx_0a                   ; E532
        FDB    sfx_0b                   ; E534
        FDB    sfx_0c                   ; E536
        FDB    sfx_0d                   ; E538
        FDB    sfx_0e                   ; E53A
        FDB    sfx_0f                   ; E53C
        FDB    sfx_10                   ; E53E
        FDB    sfx_0c                   ; E540
        FDB    sfx_12                   ; E542
        FDB    sfx_13                   ; E544
        FDB    sfx_14                   ; E546
        FDB    sfx_15                   ; E548
        FDB    sfx_16                   ; E54A
        FDB    sfx_17                   ; E54C

* music_stream_table: 16 songs x 4 channel pointers (a, b, c, d) ($A82E)
music_stream_table
        FDB    song_0a                  ; E54E  song 0 (empty)
        FDB    song_0b                  ; E550
        FDB    song_0c                  ; E552
        FDB    song_0d                  ; E554
        FDB    song_1a                  ; E556  song 1
        FDB    song_1b                  ; E558
        FDB    song_1c                  ; E55A
        FDB    song_1d                  ; E55C
        FDB    song_2a                  ; E55E  song 2 (empty)
        FDB    song_2b                  ; E560
        FDB    song_2c                  ; E562
        FDB    song_2d                  ; E564
        FDB    song_3a                  ; E566  song 3 (empty)
        FDB    song_3b                  ; E568
        FDB    song_3c                  ; E56A
        FDB    song_3d                  ; E56C
        FDB    song_4a                  ; E56E  song 4
        FDB    song_4b                  ; E570
        FDB    song_4c                  ; E572
        FDB    song_4d                  ; E574
        FDB    song_5a                  ; E576  song 5 (empty)
        FDB    song_5b                  ; E578
        FDB    song_5c                  ; E57A
        FDB    song_5d                  ; E57C
        FDB    song_6a                  ; E57E  song 6
        FDB    song_6b                  ; E580
        FDB    song_6c                  ; E582
        FDB    song_6d                  ; E584
        FDB    song_7a                  ; E586  song 7 (empty)
        FDB    song_7b                  ; E588
        FDB    song_7c                  ; E58A
        FDB    song_7d                  ; E58C
        FDB    song_8a                  ; E58E  song 8
        FDB    song_8b                  ; E590
        FDB    song_8c                  ; E592
        FDB    song_8d                  ; E594
        FDB    song_9a                  ; E596  song 9
        FDB    song_9b                  ; E598
        FDB    song_9c                  ; E59A
        FDB    song_9d                  ; E59C
        FDB    song_aa                  ; E59E  song 10
        FDB    song_ab                  ; E5A0
        FDB    song_ac                  ; E5A2
        FDB    song_ad                  ; E5A4
        FDB    song_ba                  ; E5A6  song 11 (empty)
        FDB    song_bb                  ; E5A8
        FDB    song_bc                  ; E5AA
        FDB    song_bd                  ; E5AC
        FDB    song_ca                  ; E5AE  song 12
        FDB    song_cb                  ; E5B0
        FDB    song_cc                  ; E5B2
        FDB    song_cd                  ; E5B4
        FDB    song_da                  ; E5B6  song 13
        FDB    song_db                  ; E5B8
        FDB    song_dc                  ; E5BA
        FDB    song_dd                  ; E5BC
        FDB    song_ea                  ; E5BE  song 14
        FDB    song_eb                  ; E5C0
        FDB    song_ec                  ; E5C2
        FDB    song_ed                  ; E5C4
        FDB    song_fa                  ; E5C6  song 15
        FDB    song_fb                  ; E5C8
        FDB    song_fc                  ; E5CA
        FDB    song_fd                  ; E5CC

* Effect 0 entry: never played, because request 0 means silence
sfx_00  FCB    $FF                      ; E5CE

* unused: no pointer to this byte
snd_unused_e5cf
        FCB    $FF                      ; E5CF
sfx_01  FCB    $1F,$0E                  ; E5D0
        FCB    $DF,$14                  ; E5D2
        FCB    $9F,$02                  ; E5D4
        FCB    $3F,$0C                  ; E5D6
        FCB    $07,$21,$22,$23,$24,$25,$26,$27,$0E,$21,$22,$23,$24,$25,$26,$27 ; E5D8
        FCB    $0B,$21,$22,$23,$24,$25,$26,$27,$09,$21,$22,$23,$24,$25,$26,$27 ; E5E8
        FCB    $05,$21,$22,$23,$24,$25,$26,$27,$FF ; E5F8
sfx_02  FCB    $1F,$0E                  ; E601
        FCB    $3F,$02                  ; E603
        FCB    $0C,$29,$2D,$31,$29,$2D,$31,$29,$2D,$31,$29,$2D,$31,$29,$2D,$31 ; E605
        FCB    $29,$2D,$31,$29,$2D,$31,$29,$2D,$31 ; E615
        FCB    $1F,$14                  ; E61E
        FCB    $29,$0D,$2D,$31,$29,$2D,$31,$29,$2D,$31,$29,$2D,$31,$0C,$29,$2D ; E620
        FCB    $31,$29,$2D,$31,$29,$2D,$31,$29,$2D,$31,$0B,$29,$2D,$31,$29,$2D ; E630
        FCB    $31,$29,$2D,$31,$29,$2D,$31,$0A,$29,$2D,$31,$29,$2D,$31,$29,$2D ; E640
        FCB    $31,$29,$2D,$31,$09,$29,$2D,$31,$29,$2D,$31,$29,$2D,$31,$29,$2D ; E650
        FCB    $31,$08,$29,$2D,$31,$29,$2D,$31,$29,$2D,$31,$29,$2D,$31,$07,$29 ; E660
        FCB    $2D,$31,$29,$2D,$31,$29,$2D,$31,$29,$2D,$31,$06,$29,$2D,$31,$29 ; E670
        FCB    $2D,$31,$29,$2D,$31,$29,$2D,$31,$05,$29,$2D,$31,$29,$2D,$31,$29 ; E680
        FCB    $2D,$31,$29,$2D,$31,$04,$29,$2D,$31,$29,$2D,$31,$29,$2D,$31,$29 ; E690
        FCB    $2D,$31,$03,$29,$2D,$31,$29,$2D,$31,$29,$2D,$31,$29,$2D,$31,$02 ; E6A0
        FCB    $29,$2D,$31,$29,$2D,$31,$29,$2D,$31,$29,$2D,$31,$01,$29,$2D,$31 ; E6B0
        FCB    $29,$2D,$31,$29,$2D,$31,$29,$2D,$31,$FF ; E6C0
sfx_03  FCB    $1F,$0E                  ; E6CA
        FCB    $DF,$14                  ; E6CC
        FCB    $9F,$02                  ; E6CE
sfx_03_rep
        FCB    $3F,$05                  ; E6D0
        FCB    $0A,$21,$2D,$23,$2C,$25,$2A,$26,$0A,$21,$2D,$23,$2C,$25,$2A,$26 ; E6D2
        FCB    $0B,$21,$2D,$23,$2C,$25,$2A,$26,$08,$21,$2D,$23,$2C,$25,$2A,$26 ; E6E2
        FCB    $BF,$03                  ; E6F2
        FDB    sfx_03_rep               ; E6F4
        FCB    $FF                      ; E6F6
sfx_04  FCB    $1F,$0E                  ; E6F7
        FCB    $3F,$02                  ; E6F9
        FCB    $0E,$25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$25,$34,$2B ; E6FB
        FCB    $25,$34,$2B,$25,$34,$2B,$25,$34,$2B ; E70B
        FCB    $1F,$14                  ; E714
        FCB    $0F,$25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$0E,$25,$34 ; E716
        FCB    $2B,$25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$0D,$25,$34,$2B,$25,$34 ; E726
        FCB    $2B,$25,$34,$2B,$25,$34,$2B,$0C,$25,$34,$2B,$25,$34,$2B,$25,$34 ; E736
        FCB    $2B,$25,$34,$2B,$0B,$25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$25,$34 ; E746
        FCB    $2B,$0A,$25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$09,$25 ; E756
        FCB    $34,$2B,$25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$08,$25,$34,$2B,$25 ; E766
        FCB    $34,$2B,$25,$34,$2B,$25,$34,$2B,$07,$25,$34,$2B,$25,$34,$2B,$25 ; E776
        FCB    $34,$2B,$25,$34,$2B,$06,$25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$25 ; E786
        FCB    $34,$2B,$05,$25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$04 ; E796
        FCB    $25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$03,$25,$34,$2B ; E7A6
        FCB    $25,$34,$2B,$25,$34,$2B,$25,$34,$2B,$FF ; E7B6
sfx_05  FCB    $1F,$0E                  ; E7C0
        FCB    $20                      ; E7C2
        FCB    $3F,$05                  ; E7C3
        FCB    $0A,$23                  ; E7C5
        FCB    $1F,$08                  ; E7C7
        FCB    $23,$27,$20,$21,$07,$23  ; E7C9
        FCB    $1F,$02                  ; E7CF
        FCB    $23,$27,$20,$21,$07,$23  ; E7D1
        FCB    $1F,$01                  ; E7D7
        FCB    $23,$27,$20,$0C,$21      ; E7D9
        FCB    $1F,$0F                  ; E7DE
        FCB    $22,$23,$27,$20,$21,$0F,$23 ; E7E0
        FCB    $1F,$08                  ; E7E7
        FCB    $23,$27,$20,$21,$FF      ; E7E9
sfx_06  FCB    $1F,$0E                  ; E7EE
        FCB    $DF,$14                  ; E7F0
        FCB    $9F,$09                  ; E7F2
        FCB    $3F,$0B                  ; E7F4
        FCB    $0A,$23,$25,$26,$0B,$2A,$2C,$2D,$0E,$23,$25,$26,$0C,$2A,$2C,$2D ; E7F6
        FCB    $0D,$23,$25,$26,$0B,$2A,$2C,$2D,$0A,$23,$25,$26,$08,$2A,$2C,$2D ; E806
        FCB    $FF                      ; E816
sfx_07  FCB    $1F,$0E                  ; E817
        FCB    $DF,$08                  ; E819
        FCB    $9F,$04                  ; E81B
        FCB    $3F,$05                  ; E81D
        FCB    $0D,$2F,$2E,$2D,$2C,$2B,$2A,$29,$0B,$21,$22,$23,$24,$25,$26,$27 ; E81F
        FCB    $0C,$2F,$2E,$2D,$2C,$2B,$2A,$29,$08,$21,$22,$23,$24,$25,$26,$27 ; E82F
        FCB    $06,$2F,$2E,$2D,$2C,$2B,$2A,$29,$09,$2F,$2E,$2D,$2C,$2B,$2A,$29 ; E83F
        FCB    $07,$21,$22,$23,$24,$25,$26,$27,$08,$2F,$2E,$2D,$2C,$2B,$2A,$29 ; E84F
        FCB    $04,$21,$22,$23,$24,$25,$26,$27,$02,$2F,$2E,$2D,$2C,$2B,$2A,$29 ; E85F
        FCB    $FF                      ; E86F
sfx_08  FCB    $1F,$07                  ; E870
        FCB    $3F,$01                  ; E872
        FCB    $09,$39,$29,$38,$28,$37,$27,$36,$26,$35,$25,$0A,$39,$29,$38,$28 ; E874
        FCB    $37,$27,$36,$26,$35,$25,$06,$39,$29,$38,$28,$37,$27,$36,$26,$35 ; E884
        FCB    $25,$09,$39,$29,$38,$28,$37,$27,$36,$26,$35,$25,$0C,$39,$29,$38 ; E894
        FCB    $28,$37,$27,$36,$26,$35,$25,$0E,$39,$29,$38,$28,$37,$27,$36,$26 ; E8A4
        FCB    $35,$25,$0C,$39,$29,$38,$28,$37,$27,$36,$26,$35,$25,$0E,$39,$29 ; E8B4
        FCB    $38,$28,$37,$27,$36,$26,$35,$25,$06,$39,$29,$38,$28,$37,$27,$36 ; E8C4
        FCB    $26,$35,$25,$04,$39,$29,$38,$28,$37,$27,$36,$26,$35,$25,$FF ; E8D4
sfx_09  FCB    $1F,$21                  ; E8E3
        FCB    $10,$E7                  ; E8E5
        FCB    $3F,$14                  ; E8E7
        FCB    $0E,$21,$0A,$21,$0C,$21,$0E,$21,$0F,$21,$0F,$21,$0E,$21,$0D,$21 ; E8E9
        FCB    $0C,$21,$0B,$21,$0A,$21,$09,$21,$08,$21,$07,$21,$06,$21,$05,$21 ; E8F9
        FCB    $FF                      ; E909
sfx_0a  FCB    $1F,$23                  ; E90A
        FCB    $10,$E7                  ; E90C
        FCB    $3F,$05                  ; E90E
        FCB    $0F,$21,$23,$25,$20,$20,$2A,$2C,$0E,$2D,$20,$2C,$2A,$28,$26,$25 ; E910
        FCB    $0D,$23,$21,$FF          ; E920
sfx_0b  FCB    $1F,$10                  ; E924
        FCB    $DF,$08                  ; E926
        FCB    $9F,$03                  ; E928
        FCB    $3F,$05                  ; E92A
        FCB    $0D,$23,$25,$26,$28,$2A,$2C,$2D,$09,$23,$25,$26,$28,$2A,$2C,$2D ; E92C
        FCB    $0E,$23,$25,$26,$28,$2A,$2C,$2D,$FF ; E93C
sfx_0c  FCB    $1F,$0E                  ; E945  shared by effects $0C and $11
        FCB    $3F,$05                  ; E947
        FCB    $0E,$3E,$3A,$36,$32,$2E,$2A,$26 ; E949
        FCB    $1F,$08                  ; E951
        FCB    $0D,$3E,$3A,$36,$32,$2E,$2A,$26 ; E953
        FCB    $1F,$0E                  ; E95B
        FCB    $0C,$3E,$3A,$36,$32,$2E,$2A,$26 ; E95D
        FCB    $1F,$08                  ; E965
        FCB    $0B,$3E,$3A,$36,$32,$2E,$2A,$26 ; E967
        FCB    $1F,$0E                  ; E96F
        FCB    $0A,$3E,$3A,$36,$32,$2E,$2A,$26 ; E971
        FCB    $1F,$08                  ; E979
        FCB    $09,$3E,$3A,$36,$32,$2E,$2A,$26 ; E97B
        FCB    $1F,$0E                  ; E983
        FCB    $08,$3E,$3A,$36,$32,$2E,$2A,$26 ; E985
        FCB    $1F,$08                  ; E98D
        FCB    $07,$3E,$3A,$36,$32,$2E,$2A,$26 ; E98F
        FCB    $1F,$0E                  ; E997
        FCB    $06,$3E,$3A,$36,$32,$2E,$2A,$26 ; E999
        FCB    $1F,$08                  ; E9A1
        FCB    $05,$3E,$3A,$36,$32,$2E,$2A,$26 ; E9A3
        FCB    $1F,$0E                  ; E9AB
        FCB    $04,$3E,$3A,$36,$32,$2E,$2A,$26 ; E9AD
        FCB    $1F,$08                  ; E9B5
        FCB    $03,$3E,$3A,$36,$32,$2E,$2A,$26 ; E9B7
        FCB    $1F,$0E                  ; E9BF
        FCB    $02,$3E,$3A,$36,$32,$2E,$2A,$26 ; E9C1
        FCB    $1F,$08                  ; E9C9
        FCB    $01,$3E,$3A,$36,$32,$2E,$2A,$26,$FF ; E9CB

* phrase called with $BF $20
snd_phrase_e9d4
        FCB    $0C,$39,$29,$38,$28,$37,$27,$36,$26,$35,$25,$09,$39,$29,$38,$28 ; E9D4
        FCB    $37,$27,$36,$26,$35,$25,$0C,$39,$29,$38,$28,$37,$27,$36,$26,$35 ; E9E4
        FCB    $25,$09,$39,$29,$38,$28,$37,$27,$36,$26,$35,$25,$06,$39,$29,$38 ; E9F4
        FCB    $28,$37,$27,$36,$26,$35,$25,$04,$39,$29,$38,$28,$37,$27,$36,$26 ; EA04
        FCB    $35,$25,$03,$39,$29,$38,$28,$37,$27,$36,$26,$35,$25,$01,$39,$29 ; EA14
        FCB    $38,$28,$37,$27,$36,$26,$35,$25 ; EA24
        FCB    $BF,$30                  ; EA2C
sfx_0d  FCB    $1F,$0E                  ; EA2E
        FCB    $3F,$01                  ; EA30
        FCB    $BF,$20                  ; EA32
        FDB    snd_phrase_e9d4          ; EA34
        FCB    $1F,$08                  ; EA36
        FCB    $3F,$02                  ; EA38
        FCB    $BF,$20                  ; EA3A
        FDB    snd_phrase_e9d4          ; EA3C
        FCB    $FF                      ; EA3E
sfx_0e  FCB    $1F,$13                  ; EA3F
        FCB    $9F,$04                  ; EA41
        FCB    $0A                      ; EA43
        FCB    $3F,$02                  ; EA44
        FCB    $39,$36,$33,$30,$2D,$2A,$27,$24,$21 ; EA46
        FCB    $1F,$0D                  ; EA4F
        FCB    $39,$36,$33,$30,$2D,$2A,$27,$24,$21 ; EA51
        FCB    $1F,$07                  ; EA5A
        FCB    $39,$36,$33,$30,$2D,$2A,$27,$24,$21 ; EA5C
        FCB    $1F,$01                  ; EA65
        FCB    $39,$36,$33,$30,$2D,$2A,$27,$24,$21 ; EA67
        FCB    $1F,$0D                  ; EA70
        FCB    $21,$23,$25,$27,$29,$2B,$2D,$2F,$31,$33,$35,$37,$39 ; EA72
        FCB    $1F,$13                  ; EA7F
        FCB    $21,$23,$25,$27,$29,$2B,$2D,$2F,$31,$33,$35,$37,$39 ; EA81
        FCB    $1F,$13                  ; EA8E
        FCB    $21,$22,$23,$24,$25,$26,$27,$28,$29,$2A,$2B,$2C,$2D,$2E,$2F,$30 ; EA90
        FCB    $31,$32,$33,$34,$35,$36,$37,$38,$39,$FF ; EAA0
sfx_0f  FCB    $1F,$27                  ; EAAA
        FCB    $10,$E7                  ; EAAC
        FCB    $3F,$05                  ; EAAE
        FCB    $0A,$21,$23,$0B,$26,$28,$0C,$2C,$0E,$2D,$2D,$2C,$2A,$28,$26,$25 ; EAB0
        FCB    $0D,$23,$21,$FF          ; EAC0
sfx_10  FCB    $1F,$14                  ; EAC4
        FCB    $DF,$1A                  ; EAC6
        FCB    $9F,$07                  ; EAC8
        FCB    $3F,$01                  ; EACA
        FCB    $0D,$29,$38,$28,$27,$36,$26,$35,$25,$34,$24,$0A,$29,$38,$28,$27 ; EACC
        FCB    $36,$26,$35,$25,$34,$24,$0D,$29,$38,$28,$27,$36,$26,$35,$25,$34 ; EADC
        FCB    $24,$08,$29,$38,$28,$27,$36,$26,$35,$25,$34,$24,$07,$31,$22,$32 ; EAEC
        FCB    $23,$33,$24,$34,$25,$35,$26,$06,$31,$22,$32,$23,$33,$24,$34,$25 ; EAFC
        FCB    $35,$26,$05,$31,$22,$32,$23,$33,$24,$34,$25,$35,$26,$04,$31,$22 ; EB0C
        FCB    $32,$23,$33,$24,$34,$25,$35,$26 ; EB1C
        FCB    $3F,$09                  ; EB24
        FCB    $20,$20                  ; EB26
        FCB    $3F,$01                  ; EB28
        FCB    $0C,$31,$22,$32,$23,$33,$24,$34,$25,$35,$26,$08,$31,$22,$32,$23 ; EB2A
        FCB    $33,$24,$34,$25,$35,$26,$FF ; EB3A
sfx_12  FCB    $1F,$23                  ; EB41
        FCB    $10,$E7                  ; EB43
        FCB    $9F,$04                  ; EB45
        FCB    $3F,$05                  ; EB47
        FCB    $0F,$21,$23              ; EB49
        FCB    $1F,$02                  ; EB4C
        FCB    $28                      ; EB4E
        FCB    $10,$00                  ; EB4F
        FCB    $0E,$2B,$20,$20          ; EB51
        FCB    $3F,$03                  ; EB55
        FCB    $26,$20,$0D,$23,$21,$22,$23,$24,$25,$26,$FF ; EB57
sfx_13  FCB    $FF                      ; EB62
sfx_14  FCB    $1F,$2D                  ; EB63
        FCB    $10,$E7                  ; EB65
        FCB    $3F,$01                  ; EB67
        FCB    $0F,$21,$20,$22,$20,$24,$20,$26,$20,$2B,$20,$28,$20,$26,$20,$28 ; EB69
        FCB    $20,$29                  ; EB79
        FCB    $1F,$01                  ; EB7B
        FCB    $10,$00                  ; EB7D
        FCB    $3F,$08                  ; EB7F
        FCB    $0F,$21,$0F,$25,$0E,$29,$0D,$2D,$0A,$22,$0B,$26,$0A,$2A,$09,$2E ; EB81
        FCB    $08,$23,$07,$27,$06,$2B,$05,$2F,$04,$24,$03,$28,$02,$2C,$01,$30 ; EB91
        FCB    $FF                      ; EBA1
sfx_15  FCB    $1F,$1F                  ; EBA2
        FCB    $DF,$00                  ; EBA4
        FCB    $9F,$01                  ; EBA6
        FCB    $3F,$08                  ; EBA8
        FCB    $0D,$23,$25,$26,$28,$2A,$2C,$2D ; EBAA
        FCB    $1F,$14                  ; EBB2
        FCB    $DF,$1A                  ; EBB4
        FCB    $28,$2A,$2C,$2D,$0D,$23,$25,$26,$28,$2A,$2C,$2D,$0A,$23,$25,$26 ; EBB6
        FCB    $28,$2A,$2C,$2D,$0C,$23,$25,$26,$28,$2A,$2C,$2D,$0A,$23,$25,$26 ; EBC6
        FCB    $28,$2A,$2C,$2D,$08,$23,$25,$26,$28,$2A,$2C,$2D,$FF ; EBD6
sfx_16  FCB    $1F,$29                  ; EBE3
        FCB    $10,$E7                  ; EBE5
        FCB    $3F,$03                  ; EBE7
        FCB    $0E,$39,$38,$37,$36,$35,$34,$33,$0E,$32,$31,$30,$2F,$2E,$2D,$2C ; EBE9
        FCB    $0D,$2B,$2A,$29,$28,$27,$26,$25,$0A,$24,$23,$22,$21,$21,$21,$21 ; EBF9
        FCB    $FF                      ; EC09
sfx_17  FCB    $1F,$29                  ; EC0A
        FCB    $10,$E7                  ; EC0C
        FCB    $3F,$1A                  ; EC0E
        FCB    $0F,$2D,$0D,$2C,$0E,$2B,$0F,$2A,$0F,$29,$0F,$28,$0E,$27,$0D,$26 ; EC10
        FCB    $0C,$25,$0B,$24,$0A,$23,$09,$22,$08,$21,$07,$22,$06,$23,$05,$24 ; EC20
        FCB    $04,$25,$03,$26,$02,$27,$01,$28,$FF ; EC30
song_0a FCB    $FF                      ; EC39
song_0b FCB    $FF                      ; EC3A
song_0c FCB    $FF                      ; EC3B
song_0d FCB    $FF                      ; EC3C
song_1a FCB    $1F,$0E                  ; EC3D
        FCB    $3F,$0A                  ; EC3F
        FCB    $07                      ; EC41
song_1a_loop
        FCB    $7F,$01                  ; EC42
        FCB    $AA                      ; EC44
        FCB    $7F,$00                  ; EC45
        FCB    $6A,$65,$68,$6A,$8D,$8A,$88,$8A,$AF,$6F,$71,$6F,$6D,$8A,$8D,$8A ; EC47
        FCB    $88                      ; EC57
        FCB    $7F,$01                  ; EC58
        FCB    $AF                      ; EC5A
        FCB    $7F,$00                  ; EC5B
        FCB    $8F,$6D,$6F,$91,$4F,$20,$51,$20,$4F,$8D,$88,$8A,$65,$65,$88,$85 ; EC5D
        FCB    $8A,$65,$65,$88,$85      ; EC6D
        FCB    $7F,$01                  ; EC72
        FCB    $AD                      ; EC74
        FCB    $7F,$00                  ; EC75
        FCB    $8D,$6A,$6D,$AF,$8D,$8F  ; EC77
        FCB    $7F,$01                  ; EC7D
        FCB    $B4,$B1,$AF,$AD          ; EC7F
        FCB    $7F,$00                  ; EC83
        FCB    $74,$71,$74,$71,$6F,$71,$6F,$6D,$6A,$6D,$6A,$68,$85,$88,$8A,$6D ; EC85
        FCB    $6D,$8A,$88              ; EC95
        FCB    $7F,$01                  ; EC98
        FCB    $AA                      ; EC9A
        FCB    $7F,$00                  ; EC9B
        FCB    $AA                      ; EC9D
        FCB    $BF,$00                  ; EC9E
        FDB    song_1a_loop             ; ECA0
song_1b FCB    $1F,$0E                  ; ECA2
        FCB    $3F,$0A                  ; ECA4
        FCB    $08,$20                  ; ECA6
        FCB    $9F,$01                  ; ECA8
song_1b_loop
        FCB    $AA                      ; ECAA
        FCB    $1F,$06                  ; ECAB
        FCB    $3E,$3D,$20,$3C          ; ECAD
        FCB    $1F,$0E                  ; ECB1
        FCB    $65,$68,$6A,$8D,$8A      ; ECB3
        FCB    $1F,$06                  ; ECB8
        FCB    $3E,$3D,$20,$3C,$60      ; ECBA
        FCB    $1F,$0E                  ; ECBF
        FCB    $8A,$AF                  ; ECC1
        FCB    $1F,$06                  ; ECC3
        FCB    $3E,$3D,$20,$3C          ; ECC5
        FCB    $1F,$0E                  ; ECC9
        FCB    $71,$6F,$6D,$8A,$8D      ; ECCB
        FCB    $1F,$06                  ; ECD0
        FCB    $3E,$3D,$20,$3C,$60      ; ECD2
        FCB    $1F,$0E                  ; ECD7
        FCB    $88,$AF                  ; ECD9
        FCB    $1F,$06                  ; ECDB
        FCB    $3E,$3D,$20,$3C,$60      ; ECDD
        FCB    $1F,$0E                  ; ECE2
        FCB    $6D,$6F,$91,$4F,$20,$51,$20,$4F ; ECE4
        FCB    $1F,$06                  ; ECEC
        FCB    $3E,$3D,$20,$3C,$60      ; ECEE
        FCB    $1F,$0E                  ; ECF3
        FCB    $88                      ; ECF5
song_1b_rep
        FCB    $8A,$65,$65              ; ECF6
        FCB    $1F,$06                  ; ECF9
        FCB    $3E,$3D,$20,$3C,$60      ; ECFB
        FCB    $1F,$0E                  ; ED00
        FCB    $85                      ; ED02
        FCB    $BF,$01                  ; ED03
        FDB    song_1b_rep              ; ED05
        FCB    $AD                      ; ED07
        FCB    $1F,$06                  ; ED08
        FCB    $3E,$3D,$20,$3C,$60      ; ED0A
        FCB    $1F,$0E                  ; ED0F
        FCB    $6A,$6D,$AF              ; ED11
        FCB    $1F,$06                  ; ED14
        FCB    $3E,$3D,$20,$3C,$60      ; ED16
        FCB    $1F,$0E                  ; ED1B
        FCB    $8F                      ; ED1D
        FCB    $7F,$01                  ; ED1E
        FCB    $B4                      ; ED20
        FCB    $1F,$06                  ; ED21
        FCB    $3E,$3D,$20,$3C,$60,$80  ; ED23
        FCB    $1F,$0E                  ; ED29
        FCB    $AF                      ; ED2B
        FCB    $1F,$06                  ; ED2C
        FCB    $3E,$3D,$20,$3C,$3B,$3A,$40 ; ED2E
        FCB    $7F,$00                  ; ED35
        FCB    $80                      ; ED37
        FCB    $1F,$0E                  ; ED38
        FCB    $74,$71,$74,$71          ; ED3A
        FCB    $1F,$06                  ; ED3E
        FCB    $3E,$3D,$20,$3C          ; ED40
        FCB    $1F,$0E                  ; ED44
        FCB    $71,$6F,$6D,$6A,$6D,$6A,$68 ; ED46
        FCB    $1F,$06                  ; ED4D
        FCB    $3E,$3D,$20,$3C,$60      ; ED4F
        FCB    $1F,$0E                  ; ED54
        FCB    $88,$8A,$6D,$6D          ; ED56
        FCB    $1F,$06                  ; ED5A
        FCB    $3E,$3D,$20,$3C,$60      ; ED5C
        FCB    $1F,$0E                  ; ED61
        FCB    $88                      ; ED63
        FCB    $7F,$01                  ; ED64
        FCB    $AA                      ; ED66
        FCB    $1F,$06                  ; ED67
        FCB    $3E,$3D,$20,$3C          ; ED69
        FCB    $1F,$0E                  ; ED6D
        FCB    $60                      ; ED6F
        FCB    $7F,$00                  ; ED70
        FCB    $8A                      ; ED72
        FCB    $BF,$00                  ; ED73
        FDB    song_1b_loop             ; ED75
song_1c FCB    $1F,$02                  ; ED77
        FCB    $3F,$0A                  ; ED79
        FCB    $08                      ; ED7B
        FCB    $7F,$02                  ; ED7C
song_1c_loop
        FCB    $AA,$85,$88,$8A,$8A,$85,$88,$AA,$85,$88,$8A,$8D,$8C,$88 ; ED7E
        FCB    $BF,$00                  ; ED8C
        FDB    song_1c_loop             ; ED8E
song_1d FCB    $1F,$04                  ; ED90
        FCB    $3F,$0A                  ; ED92
        FCB    $09                      ; ED94
song_1d_loop
        FCB    $47,$26,$20,$60,$80,$3E,$3D,$20,$3C,$3B,$20,$40,$80 ; ED95
        FCB    $BF,$00                  ; EDA2
        FDB    song_1d_loop             ; EDA4
song_2a FCB    $FF                      ; EDA6
song_2b FCB    $FF                      ; EDA7
song_2c FCB    $FF                      ; EDA8
song_2d FCB    $FF                      ; EDA9
song_3a FCB    $FF                      ; EDAA
song_3b FCB    $FF                      ; EDAB
song_3c FCB    $FF                      ; EDAC
song_3d FCB    $FF                      ; EDAD
song_4b FCB    $9F,$01                  ; EDAE
song_4a FCB    $1F,$08                  ; EDB0
        FCB    $09                      ; EDB2
        FCB    $3F,$0E                  ; EDB3
        FCB    $91,$94,$96,$94,$76,$78,$76,$74,$91,$94 ; EDB5
        FCB    $7F,$01                  ; EDBF
        FCB    $91                      ; EDC1
        FCB    $7F,$00                  ; EDC2
        FCB    $91,$8C,$8F              ; EDC4
        FCB    $7F,$01                  ; EDC7
        FCB    $D1                      ; EDC9
        FCB    $7F,$00                  ; EDCA
        FCB    $91,$FF                  ; EDCC
song_4c FCB    $1F,$08                  ; EDCE
        FCB    $08                      ; EDD0
        FCB    $3F,$0E                  ; EDD1
        FCB    $8C,$8F,$91,$8F,$71,$73,$71,$6F,$8C,$8F ; EDD3
        FCB    $7F,$01                  ; EDDD
        FCB    $8C                      ; EDDF
        FCB    $7F,$00                  ; EDE0
        FCB    $8C,$87,$8A              ; EDE2
        FCB    $7F,$01                  ; EDE5
        FCB    $CC                      ; EDE7
        FCB    $7F,$00                  ; EDE8
        FCB    $8C,$FF                  ; EDEA
song_4d FCB    $1F,$02                  ; EDEC
        FCB    $0A                      ; EDEE
        FCB    $3F,$0E                  ; EDEF
        FCB    $91,$91,$94,$94,$91,$91,$8C,$8F,$B1,$8C,$8F,$D1,$80,$FF ; EDF1
song_5a FCB    $FF                      ; EDFF
song_5b FCB    $FF                      ; EE00
song_5c FCB    $FF                      ; EE01
song_5d FCB    $FF                      ; EE02
song_6b FCB    $9F,$01                  ; EE03
song_6a FCB    $1F,$0E                  ; EE05
        FCB    $3F,$0A                  ; EE07
        FCB    $09                      ; EE09
        FCB    $7F,$01                  ; EE0A
        FCB    $99                      ; EE0C
        FCB    $7F,$00                  ; EE0D
        FCB    $99,$96,$96,$94,$94,$91,$94,$6F,$71,$74,$71,$8F,$8D,$8A,$8D,$AD ; EE0F
        FCB    $FF                      ; EE1F
song_6c FCB    $1F,$08                  ; EE20
        FCB    $9F,$00                  ; EE22
        FCB    $3F,$0A                  ; EE24
        FCB    $0B                      ; EE26
song_6c_rep
        FCB    $8D,$8D,$8A,$8A,$88,$88,$85,$85,$83,$83,$85,$83,$81,$83,$A1,$FF ; EE27
song_6d FCB    $1F,$02                  ; EE37
        FCB    $3F,$0A                  ; EE39
        FCB    $09                      ; EE3B
        FCB    $BF,$01                  ; EE3C
        FDB    song_6c_rep              ; EE3E
        FCB    $FF                      ; EE40
song_7a FCB    $FF                      ; EE41
song_7b FCB    $FF                      ; EE42
song_7c FCB    $FF                      ; EE43
song_7d FCB    $FF                      ; EE44
song_8a FCB    $1F,$0E                  ; EE45
        FCB    $3F,$0C                  ; EE47
        FCB    $08,$78,$7B,$78,$7B,$96,$94,$96 ; EE49
        FCB    $7F,$01                  ; EE51
        FCB    $54,$34,$56              ; EE53
        FCB    $7F,$00                  ; EE56
        FCB    $36,$54,$91,$8F,$6C,$6F,$71,$6F,$91,$74,$60 ; EE58
        FCB    $7F,$01                  ; EE63
        FCB    $B4                      ; EE65
        FCB    $7F,$00                  ; EE66
        FCB    $94,$FF                  ; EE68
song_8b FCB    $1F,$0E                  ; EE6A
        FCB    $3F,$0C                  ; EE6C
        FCB    $08,$73,$76,$73,$76,$91,$8F,$91 ; EE6E
        FCB    $7F,$01                  ; EE76
        FCB    $4F,$2F,$51              ; EE78
        FCB    $7F,$00                  ; EE7B
        FCB    $31,$4F,$8C,$8A,$67,$6A,$6C,$6A,$8C,$6F,$60 ; EE7D
        FCB    $7F,$01                  ; EE88
        FCB    $AF                      ; EE8A
        FCB    $7F,$00                  ; EE8B
        FCB    $8F,$FF                  ; EE8D
song_8c FCB    $1F,$08                  ; EE8F
        FCB    $3F,$0C                  ; EE91
        FCB    $09                      ; EE93
song_8c_rep
        FCB    $7F,$02                  ; EE94
        FCB    $8C,$8C,$8A,$8A,$88,$88,$85,$83,$6C,$6F,$71,$6F,$91,$94 ; EE96
        FCB    $7F,$01                  ; EEA4
        FCB    $B4                      ; EEA6
        FCB    $7F,$00                  ; EEA7
        FCB    $94,$FF                  ; EEA9
song_8d FCB    $1F,$02                  ; EEAB
        FCB    $3F,$0C                  ; EEAD
        FCB    $07                      ; EEAF
        FCB    $BF,$01                  ; EEB0
        FDB    song_8c_rep              ; EEB2
song_9a FCB    $1F,$0E                  ; EEB4
        FCB    $0A                      ; EEB6
        FCB    $3F,$0D                  ; EEB7
        FCB    $BF,$20                  ; EEB9
        FDB    snd_phrase_eeee          ; EEBB
        FCB    $BF,$00                  ; EEBD
        FDB    song_aa                  ; EEBF
song_9b FCB    $1F,$0E                  ; EEC1
        FCB    $0A                      ; EEC3
        FCB    $3F,$0D                  ; EEC4
        FCB    $9F,$01                  ; EEC6
        FCB    $BF,$20                  ; EEC8
        FDB    snd_phrase_eeee          ; EECA
        FCB    $BF,$00                  ; EECC
        FDB    song_ab                  ; EECE
song_9c FCB    $1F,$0E                  ; EED0
        FCB    $3F,$0D                  ; EED2
        FCB    $0A                      ; EED4
        FCB    $9F,$01                  ; EED5
        FCB    $BF,$20                  ; EED7
        FDB    snd_phrase_eeee          ; EED9
        FCB    $9F,$00                  ; EEDB
        FCB    $BF,$00                  ; EEDD
        FDB    song_ac                  ; EEDF
song_9d FCB    $1F,$02                  ; EEE1
        FCB    $09                      ; EEE3
        FCB    $3F,$0D                  ; EEE4
        FCB    $BF,$20                  ; EEE6
        FDB    snd_phrase_eeee          ; EEE8
        FCB    $BF,$00                  ; EEEA
        FDB    song_ad                  ; EEEC

* phrase called with $BF $20
snd_phrase_eeee
        FCB    $6F,$72,$74,$76          ; EEEE
        FCB    $7F,$01                  ; EEF2
        FCB    $06,$5B,$07,$5B,$08,$5B,$0A,$5B,$9B,$06,$59,$07,$59,$08,$59,$0A ; EEF4
        FCB    $59,$99,$05,$56,$06,$56,$07,$56,$08,$56,$09,$76,$0A,$76,$0B ; EF04
        FCB    $7F,$00                  ; EF13
        FCB    $96,$74,$72              ; EF15
        FCB    $3F,$0F                  ; EF18
        FCB    $74,$79,$74,$72,$8F,$8D  ; EF1A
        FCB    $7F,$01                  ; EF20
        FCB    $06,$4F,$07,$4F,$08,$4F,$0A,$4F,$AF,$8F ; EF22
        FCB    $7F,$00                  ; EF2C
        FCB    $8F,$80                  ; EF2E
        FCB    $BF,$30                  ; EF30
song_ab FCB    $9F,$01                  ; EF32
        FCB    $20                      ; EF34
song_aa FCB    $1F,$09                  ; EF35
        FCB    $3F,$0B                  ; EF37
        FCB    $08,$E0,$E0              ; EF39
song_aa_loop
        FCB    $80,$9B,$9B,$9B,$7B,$7E,$7B,$79,$96,$99,$7B,$7E,$7B,$79,$96,$99 ; EF3C
        FCB    $7B,$7E,$7B,$79,$96,$99,$80,$94,$96,$99 ; EF4C
        FCB    $7F,$01                  ; EF56
        FCB    $94                      ; EF58
        FCB    $7F,$00                  ; EF59
        FCB    $74,$76,$94,$92,$6F,$72,$60,$72,$8F,$8D,$8F,$8F,$8A,$8D ; EF5B
        FCB    $7F,$01                  ; EF69
        FCB    $B4                      ; EF6B
        FCB    $7F,$00                  ; EF6C
        FCB    $94,$6F,$72              ; EF6E
        FCB    $7F,$01                  ; EF71
        FCB    $94                      ; EF73
        FCB    $7F,$00                  ; EF74
        FCB    $94,$92,$94              ; EF76
        FCB    $7F,$01                  ; EF79
        FCB    $B6                      ; EF7B
        FCB    $7F,$00                  ; EF7C
        FCB    $96,$74,$76              ; EF7E
        FCB    $7F,$01                  ; EF81
        FCB    $B9,$99                  ; EF83
        FCB    $7F,$00                  ; EF85
        FCB    $99,$7B,$79,$76,$74,$72,$74,$72,$6F,$6D,$6F,$72,$6D,$8F,$92,$94 ; EF87
        FCB    $7F,$01                  ; EF97
        FCB    $52                      ; EF99
        FCB    $7F,$00                  ; EF9A
        FCB    $32                      ; EF9C
        FCB    $7F,$01                  ; EF9D
        FCB    $54                      ; EF9F
        FCB    $7F,$00                  ; EFA0
        FCB    $34,$52,$8D,$92          ; EFA2
        FCB    $7F,$01                  ; EFA6
        FCB    $AF                      ; EFA8
        FCB    $7F,$00                  ; EFA9
        FCB    $AF,$80,$9B,$9B,$9B,$7B,$7E,$7B,$79,$96,$99,$7B,$7E,$7B,$79,$96 ; EFAB
        FCB    $99,$7B,$7E,$7B,$79,$96,$99,$80,$94,$96,$99,$94,$76,$79,$94,$92 ; EFBB
        FCB    $94,$52,$20,$54,$20,$52,$8F,$8D,$8F,$92,$94,$92 ; EFCB
        FCB    $7F,$01                  ; EFD7
        FCB    $B6                      ; EFD9
        FCB    $7F,$00                  ; EFDA
        FCB    $96,$99                  ; EFDC
        FCB    $7F,$01                  ; EFDE
        FCB    $9B                      ; EFE0
        FCB    $7F,$00                  ; EFE1
        FCB    $9B,$99,$96              ; EFE3
        FCB    $7F,$01                  ; EFE6
        FCB    $B4                      ; EFE8
        FCB    $7F,$00                  ; EFE9
        FCB    $94,$99                  ; EFEB
        FCB    $7F,$01                  ; EFED
        FCB    $B6,$96                  ; EFEF
        FCB    $7F,$00                  ; EFF1
        FCB    $96,$B2,$94,$96          ; EFF3
        FCB    $7F,$01                  ; EFF7
        FCB    $99                      ; EFF9
        FCB    $7F,$00                  ; EFFA
        FCB    $99,$96,$99,$7B,$79,$7B,$79,$9B,$9E ; EFFC
        FCB    $7F,$01                  ; F005
        FCB    $BB                      ; F007
        FCB    $7F,$00                  ; F008
        FCB    $BB                      ; F00A
        FCB    $BF,$00                  ; F00B
        FDB    song_aa_loop             ; F00D
song_ac FCB    $1F,$07                  ; F00F
        FCB    $09                      ; F011
        FCB    $3F,$0B                  ; F012
        FCB    $20                      ; F014
        FCB    $7F,$02                  ; F015
        FCB    $87,$67,$67,$82,$85,$87,$67,$67,$82,$85,$87,$67,$67,$82,$85,$87 ; F017
        FCB    $67,$67,$82,$85          ; F027
song_ac_rep
        FCB    $87,$67,$67,$82,$85,$87,$67,$67,$82,$85 ; F02B
        FCB    $BF,$01                  ; F035
        FDB    song_ac_rep              ; F037
        FCB    $8C,$6C,$6C,$8A,$8C,$6E,$6E,$8C,$8A,$85,$8C,$8A,$87,$85,$67,$67 ; F039
        FCB    $8A,$87,$85,$8C,$6C,$6C,$8A,$8C,$8E,$8C,$8A,$85,$87,$67,$67,$82 ; F049
        FCB    $85,$87,$87,$82,$85      ; F059
        FCB    $1F,$06                  ; F05E
        FCB    $A0,$09,$3E,$3D,$20,$3C,$60,$80,$A0,$3E,$3D,$20,$3C,$60,$80,$A0 ; F060
        FCB    $3E,$3D,$20,$3C,$60,$A0,$3E,$3D,$20,$3C,$60,$3E,$3D,$20,$3C,$60 ; F070
        FCB    $09,$80                  ; F080
        FCB    $1F,$07                  ; F082
song_ac_rep2
        FCB    $87,$67,$67,$82,$85      ; F084
        FCB    $BF,$03                  ; F089
        FDB    song_ac_rep2             ; F08B
        FCB    $8C,$6C,$6C,$8A,$8C,$6E,$6E,$8C,$8A,$85,$8C,$8A,$87,$85,$67,$67 ; F08D
        FCB    $8A,$87,$85,$87,$67,$67,$8A,$8C,$85,$87,$8A,$85,$67,$65,$67,$65 ; F09D
        FCB    $87,$8A                  ; F0AD
        FCB    $7F,$01                  ; F0AF
        FCB    $A7                      ; F0B1
        FCB    $7F,$00                  ; F0B2
        FCB    $A7,$8C,$6C,$6C,$8A,$8C,$8E,$91,$8E,$91,$93,$8E,$93,$8E ; F0B4
        FCB    $7F,$01                  ; F0C2
        FCB    $B3                      ; F0C4
        FCB    $7F,$00                  ; F0C5
        FCB    $B3                      ; F0C7
        FCB    $7F,$02                  ; F0C8
        FCB    $BF,$00                  ; F0CA
        FDB    song_ac_rep              ; F0CC
song_ad FCB    $1F,$01                  ; F0CE
        FCB    $07                      ; F0D0
        FCB    $3F,$0B                  ; F0D1
        FCB    $87,$67,$67,$82,$85,$87,$67,$67,$82,$85,$87,$67,$67,$82,$85,$87 ; F0D3
        FCB    $67,$67,$82,$85          ; F0E3
song_ad_rep
        FCB    $87,$67,$67,$82,$85,$87,$67,$67,$82,$85 ; F0E7
        FCB    $BF,$01                  ; F0F1
        FDB    song_ad_rep              ; F0F3
        FCB    $8C,$6C,$6C,$8A,$8C,$6E,$6E,$8C,$8A,$85,$8C,$8A,$87,$85,$67,$67 ; F0F5
        FCB    $8A,$87,$85,$8C,$6C,$6C,$8A,$8C,$8E,$8C,$8A,$85,$87,$67,$67,$82 ; F105
        FCB    $85,$87,$87,$82,$85      ; F115
        FCB    $1F,$04                  ; F11A
        FCB    $A0,$09,$3E,$3D,$20,$3C,$60,$80,$A0,$3E,$3D,$20,$3C,$60,$80,$A0 ; F11C
        FCB    $3E,$3D,$20,$3C,$60,$A0,$3E,$3D,$20,$3C,$60,$3E,$3D,$20,$3C,$60 ; F12C
        FCB    $07,$80                  ; F13C
        FCB    $1F,$01                  ; F13E
song_ad_rep2
        FCB    $87,$67,$67,$82,$85      ; F140
        FCB    $BF,$03                  ; F145
        FDB    song_ad_rep2             ; F147
        FCB    $8C,$6C,$6C,$8A,$8C,$6E,$6E,$8C,$8A,$85,$8C,$8A,$87,$85,$67,$67 ; F149
        FCB    $8A,$87,$85,$87,$67,$67,$8A,$8C,$85,$87,$8A,$85,$67,$65,$67,$65 ; F159
        FCB    $87,$8A                  ; F169
        FCB    $7F,$01                  ; F16B
        FCB    $A7                      ; F16D
        FCB    $7F,$00                  ; F16E
        FCB    $A7,$8C,$6C,$6C,$8A,$8C,$8E,$91,$8E,$91,$93,$8E,$93,$8E ; F170
        FCB    $7F,$01                  ; F17E
        FCB    $B3                      ; F180
        FCB    $7F,$00                  ; F181
        FCB    $B3                      ; F183
        FCB    $7F,$02                  ; F184
        FCB    $BF,$00                  ; F186
        FDB    song_ad_rep              ; F188
song_ba FCB    $FF                      ; F18A
song_bb FCB    $FF                      ; F18B
song_bc FCB    $FF                      ; F18C
song_bd FCB    $FF                      ; F18D
song_cb FCB    $9F,$01                  ; F18E
song_ca FCB    $1F,$09                  ; F190
        FCB    $3F,$0B                  ; F192
        FCB    $08                      ; F194
song_ca_loop
        FCB    $9B,$7E,$7B,$99,$96,$7B,$79,$96,$94,$92,$74,$76,$99,$94,$92 ; F195
        FCB    $7F,$01                  ; F1A4
        FCB    $8F                      ; F1A6
        FCB    $7F,$00                  ; F1A7
        FCB    $6F,$72,$8F,$8D,$6A,$6D,$6A,$6D,$8F,$6A,$6D,$6A,$6D,$8F,$6A,$6D ; F1A9
        FCB    $8F                      ; F1B9
        FCB    $7F,$01                  ; F1BA
        FCB    $92                      ; F1BC
        FCB    $7F,$00                  ; F1BD
        FCB    $72,$76,$94,$92,$8F,$92,$8F,$8D ; F1BF
        FCB    $7F,$01                  ; F1C7
        FCB    $AA,$8D,$8F,$B2,$8F      ; F1C9
        FCB    $7F,$00                  ; F1CE
        FCB    $8D                      ; F1D0
        FCB    $7F,$01                  ; F1D1
        FCB    $B2                      ; F1D3
        FCB    $7F,$00                  ; F1D4
        FCB    $92,$94                  ; F1D6
        FCB    $7F,$01                  ; F1D8
        FCB    $B6                      ; F1DA
        FCB    $7F,$00                  ; F1DB
        FCB    $B6,$79,$76,$74,$72,$6F,$72,$6F,$6D,$6F,$72,$60,$72,$8F,$8D ; F1DD
        FCB    $7F,$01                  ; F1EC
        FCB    $AF,$8A,$8D,$AF          ; F1EE
        FCB    $7F,$00                  ; F1F2
        FCB    $AF                      ; F1F4
        FCB    $BF,$00                  ; F1F5
        FDB    song_ca_loop             ; F1F7
song_cc FCB    $1F,$07                  ; F1F9
        FCB    $09                      ; F1FB
        FCB    $3F,$0B                  ; F1FC
song_cc_loop
        FCB    $7F,$02                  ; F1FE
        FCB    $87,$67,$67,$82,$85,$87,$67,$67,$82,$85,$87,$67,$67,$82,$85 ; F200
        FCB    $7F,$00                  ; F20F
        FCB    $87,$8A,$87,$85          ; F211
        FCB    $BF,$00                  ; F215
        FDB    song_cc_loop             ; F217
song_cd FCB    $1F,$01                  ; F219
        FCB    $06                      ; F21B
        FCB    $3F,$0B                  ; F21C
        FCB    $BF,$00                  ; F21E
        FDB    song_cc_loop             ; F220
song_db FCB    $9F,$01                  ; F222
        FCB    $20                      ; F224
song_da FCB    $1F,$0E                  ; F225
        FCB    $3F,$0A                  ; F227
        FCB    $09                      ; F229
song_da_loop
        FCB    $8C,$8C,$8F,$8F,$91,$91,$94,$94 ; F22A
        FCB    $7F,$01                  ; F232
        FCB    $96                      ; F234
        FCB    $7F,$00                  ; F235
        FCB    $76,$78,$96,$94          ; F237
        FCB    $7F,$01                  ; F23B
        FCB    $91                      ; F23D
        FCB    $7F,$00                  ; F23E
        FCB    $71,$74,$91,$8F,$6C,$6C,$8C,$8F,$8F,$91,$71,$71,$94,$94,$76,$78 ; F240
        FCB    $76,$74,$71,$74,$71,$6F,$6C,$6F,$6C,$6A,$6C,$6F,$6C,$6A ; F250
        FCB    $7F,$01                  ; F25E
        FCB    $88                      ; F260
        FCB    $7F,$00                  ; F261
        FCB    $68,$68,$8A,$AF          ; F263
        FCB    $7F,$01                  ; F267
        FCB    $AC                      ; F269
        FCB    $7F,$00                  ; F26A
        FCB    $8C                      ; F26C
        FCB    $7F,$01                  ; F26D
        FCB    $8A                      ; F26F
        FCB    $7F,$00                  ; F270
        FCB    $6A,$6C,$8A,$88          ; F272
        FCB    $7F,$01                  ; F276
        FCB    $8A                      ; F278
        FCB    $7F,$00                  ; F279
        FCB    $6A,$6C,$8A,$88          ; F27B
        FCB    $7F,$01                  ; F27F
        FCB    $88                      ; F281
        FCB    $7F,$00                  ; F282
        FCB    $68,$68,$8A,$B1          ; F284
        FCB    $7F,$01                  ; F288
        FCB    $AC                      ; F28A
        FCB    $7F,$00                  ; F28B
        FCB    $8C,$6A,$8A,$6C,$8F,$91,$6F,$8F,$71,$94,$96 ; F28D
        FCB    $BF,$00                  ; F298
        FDB    song_da_loop             ; F29A
song_dc FCB    $1F,$0E                  ; F29C
        FCB    $08                      ; F29E
        FCB    $3F,$0A                  ; F29F
song_dc_loop
        FCB    $87,$87,$8A,$8A,$8C,$8C,$8F,$8F ; F2A1
        FCB    $7F,$01                  ; F2A9
        FCB    $91                      ; F2AB
        FCB    $7F,$00                  ; F2AC
        FCB    $71,$73,$91,$8F          ; F2AE
        FCB    $7F,$01                  ; F2B2
        FCB    $8C                      ; F2B4
        FCB    $7F,$00                  ; F2B5
        FCB    $6C,$6F,$8C,$8A,$67,$67,$87,$8A,$8A,$6C,$6C,$8C,$8F,$8F,$71,$73 ; F2B7
        FCB    $71,$6F,$6C,$6F,$6C,$6A,$67,$6A,$67,$65,$67,$6A,$67,$65 ; F2C7
        FCB    $7F,$01                  ; F2D5
        FCB    $83                      ; F2D7
        FCB    $7F,$00                  ; F2D8
        FCB    $63,$63,$85,$AA          ; F2DA
        FCB    $7F,$01                  ; F2DE
        FCB    $A7                      ; F2E0
        FCB    $7F,$00                  ; F2E1
        FCB    $87                      ; F2E3
        FCB    $7F,$01                  ; F2E4
        FCB    $85                      ; F2E6
        FCB    $7F,$00                  ; F2E7
        FCB    $65,$67,$85,$83          ; F2E9
        FCB    $7F,$01                  ; F2ED
        FCB    $85                      ; F2EF
        FCB    $7F,$00                  ; F2F0
        FCB    $65,$67,$85,$83          ; F2F2
        FCB    $7F,$01                  ; F2F6
        FCB    $83                      ; F2F8
        FCB    $7F,$00                  ; F2F9
        FCB    $63,$63,$87,$AC          ; F2FB
        FCB    $7F,$01                  ; F2FF
        FCB    $A7                      ; F301
        FCB    $7F,$00                  ; F302
        FCB    $87,$65,$85,$67,$8A,$8C,$6A,$8A,$6C,$8F,$91 ; F304
        FCB    $BF,$00                  ; F30F
        FDB    song_dc_loop             ; F311
song_dd FCB    $1F,$03                  ; F313
        FCB    $0C                      ; F315
        FCB    $3F,$0A                  ; F316
        FCB    $7F,$02                  ; F318
song_dd_loop
        FCB    $92,$99,$92,$99,$92,$99,$92,$99,$8B,$92,$8B,$92,$8B,$92,$8B,$92 ; F31A
        FCB    $92,$99,$92,$99,$92,$99,$92,$99,$8B,$92,$8B,$92,$8D,$96,$8D,$96 ; F32A
        FCB    $8F,$96,$8A,$96,$8F,$96,$6F,$6E,$6D,$6C,$8B,$92,$86,$92,$8B,$92 ; F33A
        FCB    $86,$92,$8F,$96,$8A,$96,$8F,$96,$6F,$6E,$6D,$6C,$8B,$72,$72,$8B ; F34A
        FCB    $72,$72,$8D,$74,$74,$8D,$74,$74 ; F35A
        FCB    $BF,$00                  ; F362
        FDB    song_dd_loop             ; F364
song_ea FCB    $1F,$0E                  ; F366
        FCB    $3F,$06                  ; F368
        FCB    $20,$07                  ; F36A
song_ea_rep
        FCB    $9B,$9D,$99,$9B,$96,$79,$79,$96,$B4,$96,$99,$94,$96,$99,$94,$96 ; F36C
        FCB    $BF,$01                  ; F37C
        FDB    song_ea_rep              ; F37E
        FCB    $91,$94,$91,$94,$B6,$B4,$B6,$B8,$B6,$B4,$B1,$B4,$AF,$B4,$AD,$B4 ; F380
        FCB    $B6,$B4                  ; F390
        FCB    $7F,$01                  ; F392
        FCB    $D1                      ; F394
        FCB    $7F,$00                  ; F395
        FCB    $B1,$8F,$91              ; F397
        FCB    $7F,$01                  ; F39A
        FCB    $B4                      ; F39C
        FCB    $7F,$00                  ; F39D
        FCB    $B4,$B1,$B4              ; F39F
        FCB    $7F,$01                  ; F3A2
        FCB    $B6                      ; F3A4
        FCB    $7F,$00                  ; F3A5
        FCB    $B6,$B6,$94,$96          ; F3A7
        FCB    $7F,$01                  ; F3AB
        FCB    $D9,$B9                  ; F3AD
        FCB    $7F,$00                  ; F3AF
        FCB    $B9,$BB,$79,$40,$7B,$40,$79,$B6,$B4,$B1,$B4,$B6,$B9,$94,$96,$99 ; F3B1
        FCB    $96,$B6,$B6              ; F3C1
        FCB    $7F,$01                  ; F3C4
        FCB    $D6,$B6                  ; F3C6
        FCB    $7F,$00                  ; F3C8
        FCB    $B6                      ; F3CA
        FCB    $BF,$00                  ; F3CB
        FDB    song_ea_rep              ; F3CD
song_eb FCB    $1F,$0E                  ; F3CF
        FCB    $3F,$06                  ; F3D1
        FCB    $07,$20                  ; F3D3
        FCB    $9F,$01                  ; F3D5
song_eb_rep
        FCB    $9B,$9D,$99,$9B          ; F3D7
        FCB    $1F,$04                  ; F3DB
        FCB    $3E,$3D,$20,$3C,$60      ; F3DD
        FCB    $1F,$0E                  ; F3E2
        FCB    $79,$79,$96,$B4,$96,$99,$94 ; F3E4
        FCB    $1F,$06                  ; F3EB
        FCB    $3E,$3D,$20,$3C,$60      ; F3ED
        FCB    $1F,$0E                  ; F3F2
        FCB    $99,$94,$96              ; F3F4
        FCB    $BF,$01                  ; F3F7
        FDB    song_eb_rep              ; F3F9
        FCB    $91,$94,$91,$94          ; F3FB
        FCB    $1F,$04                  ; F3FF
        FCB    $3E,$3D,$20,$3C,$60,$80  ; F401
        FCB    $1F,$0E                  ; F407
        FCB    $B4,$B6,$B8              ; F409
        FCB    $1F,$06                  ; F40C
        FCB    $3E,$3D,$20,$3C,$60,$80  ; F40E
        FCB    $1F,$0E                  ; F414
        FCB    $B4,$B1,$B4              ; F416
        FCB    $1F,$04                  ; F419
        FCB    $3E,$3D,$20,$3C,$60,$80  ; F41B
        FCB    $1F,$0E                  ; F421
        FCB    $B4,$AD,$B4              ; F423
        FCB    $1F,$06                  ; F426
        FCB    $3E,$3D,$20,$3C,$60,$80  ; F428
        FCB    $1F,$0E                  ; F42E
        FCB    $B4                      ; F430
        FCB    $7F,$01                  ; F431
        FCB    $D1                      ; F433
        FCB    $1F,$04                  ; F434
        FCB    $3E,$3D,$20,$3C          ; F436
        FCB    $1F,$0E                  ; F43A
        FCB    $71,$91,$8F,$91          ; F43C
        FCB    $7F,$01                  ; F440
        FCB    $B4                      ; F442
        FCB    $7F,$00                  ; F443
        FCB    $B4                      ; F445
        FCB    $1F,$04                  ; F446
        FCB    $3E,$3D,$20,$3C          ; F448
        FCB    $1F,$0E                  ; F44C
        FCB    $91                      ; F44E
        FCB    $7F,$00                  ; F44F
        FCB    $71,$B4                  ; F451
        FCB    $7F,$01                  ; F453
        FCB    $D6                      ; F455
        FCB    $1F,$04                  ; F456
        FCB    $3E,$3D,$20,$3C          ; F458
        FCB    $1F,$0E                  ; F45C
        FCB    $96                      ; F45E
        FCB    $7F,$00                  ; F45F
        FCB    $76,$94,$96              ; F461
        FCB    $7F,$01                  ; F464
        FCB    $D9                      ; F466
        FCB    $1F,$04                  ; F467
        FCB    $3E,$3D,$20,$3C          ; F469
        FCB    $1F,$0E                  ; F46D
        FCB    $99,$B9                  ; F46F
        FCB    $7F,$00                  ; F471
        FCB    $79,$BB,$79,$40,$7B,$40,$79 ; F473
        FCB    $1F,$04                  ; F47A
        FCB    $3E,$3D,$20,$3C,$60,$80  ; F47C
        FCB    $1F,$0E                  ; F482
        FCB    $B4,$B1,$B4              ; F484
        FCB    $1F,$06                  ; F487
        FCB    $3E,$3D,$20,$3C,$60,$80  ; F489
        FCB    $1F,$0E                  ; F48F
        FCB    $B9,$94,$96,$99,$96      ; F491
        FCB    $1F,$04                  ; F496
        FCB    $3E,$3D,$20,$3C,$60      ; F498
        FCB    $1F,$0E                  ; F49D
        FCB    $80,$B6                  ; F49F
        FCB    $7F,$01                  ; F4A1
        FCB    $D6                      ; F4A3
        FCB    $7F,$00                  ; F4A4
        FCB    $1F,$06                  ; F4A6
        FCB    $3E,$3D,$20,$3C,$60      ; F4A8
        FCB    $1F,$0E                  ; F4AD
        FCB    $80,$A0                  ; F4AF
        FCB    $BF,$00                  ; F4B1
        FDB    song_eb_rep              ; F4B3
song_ec FCB    $1F,$02                  ; F4B5
        FCB    $3F,$06                  ; F4B7
        FCB    $09                      ; F4B9
song_ec_rep
        FCB    $B6,$B4,$B3,$B1,$94,$91,$96,$91,$94,$91,$96,$91 ; F4BA
        FCB    $BF,$01                  ; F4C6
        FDB    song_ec_rep              ; F4C8
song_ec_rep2
        FCB    $B1,$B1,$AA,$AF          ; F4CA
        FCB    $BF,$07                  ; F4CE
        FDB    song_ec_rep2             ; F4D0
        FCB    $96,$98,$96,$94,$B6,$91,$94,$96,$91,$94,$96 ; F4D2
        FCB    $7F,$01                  ; F4DD
        FCB    $B9                      ; F4DF
        FCB    $7F,$00                  ; F4E0
        FCB    $B9,$BB,$B9,$B6,$B4,$96,$91,$94,$95 ; F4E2
        FCB    $7F,$01                  ; F4EB
        FCB    $B6                      ; F4ED
        FCB    $7F,$00                  ; F4EE
        FCB    $B6                      ; F4F0
        FCB    $BF,$00                  ; F4F1
        FDB    song_ec_rep              ; F4F3
song_ed FCB    $1F,$04                  ; F4F5
        FCB    $3F,$06                  ; F4F7
        FCB    $08                      ; F4F9
song_ed_loop
        FCB    $47,$46,$45,$46,$80,$A0,$5E,$5D,$40,$5C,$5B,$5A,$60,$A0 ; F4FA
        FCB    $BF,$00                  ; F508
        FDB    song_ed_loop             ; F50A
song_fa FCB    $1F,$09                  ; F50C
        FCB    $3F,$0A                  ; F50E
        FCB    $07                      ; F510
song_fa_loop
        FCB    $7F,$01                  ; F511
        FCB    $B7                      ; F513
        FCB    $7F,$00                  ; F514
        FCB    $97,$99                  ; F516
        FCB    $7F,$01                  ; F518
        FCB    $BB                      ; F51A
        FCB    $7F,$00                  ; F51B
        FCB    $9B,$99,$9B,$7B,$7E,$9B,$99,$76,$79,$7B,$79,$96,$94 ; F51D
        FCB    $7F,$01                  ; F52A
        FCB    $B6                      ; F52C
        FCB    $7F,$00                  ; F52D
        FCB    $96,$94,$71,$74,$76,$74,$91,$8F,$91,$71,$6F,$91,$94,$96,$76,$74 ; F52F
        FCB    $96,$99,$7B,$7B,$7B,$7B,$99,$99,$96,$96,$99,$99,$9B,$7B,$79,$9B ; F53F
        FCB    $9E                      ; F54F
        FCB    $7F,$01                  ; F550
        FCB    $BB                      ; F552
        FCB    $7F,$00                  ; F553
        FCB    $99,$96,$94,$74,$71,$8F,$91,$94,$91,$94,$96,$79,$76,$79,$7D,$9B ; F555
        FCB    $99,$96,$94,$92,$91      ; F565
song_fa_rep
        FCB    $7F,$01                  ; F56A
        FCB    $B2                      ; F56C
        FCB    $7F,$00                  ; F56D
        FCB    $92,$8F                  ; F56F
        FCB    $7F,$01                  ; F571
        FCB    $B4                      ; F573
        FCB    $7F,$00                  ; F574
        FCB    $94,$91,$96,$76,$74,$96,$99,$9B,$99,$96,$94 ; F576
        FCB    $7F,$01                  ; F581
        FCB    $B2                      ; F583
        FCB    $7F,$00                  ; F584
        FCB    $92,$8F,$92,$94,$96,$99  ; F586
        FCB    $7F,$01                  ; F58C
        FCB    $9B                      ; F58E
        FCB    $7F,$00                  ; F58F
        FCB    $7B,$79,$76,$79,$7B,$7E  ; F591
        FCB    $7F,$01                  ; F597
        FCB    $BB                      ; F599
        FCB    $7F,$00                  ; F59A
        FCB    $9B,$80                  ; F59C
        FCB    $BF,$01                  ; F59E
        FDB    song_fa_rep              ; F5A0
        FCB    $BF,$00                  ; F5A2
        FDB    song_fa_loop             ; F5A4
song_fb FCB    $1F,$09                  ; F5A6
        FCB    $3F,$0A                  ; F5A8
        FCB    $05                      ; F5AA
        FCB    $9F,$01                  ; F5AB
        FCB    $20                      ; F5AD
        FCB    $7F,$01                  ; F5AE
song_fb_loop
        FCB    $B7,$07,$3A,$39,$20,$38,$05,$60 ; F5B0
        FCB    $7F,$00                  ; F5B8
        FCB    $99                      ; F5BA
        FCB    $7F,$01                  ; F5BB
        FCB    $BB,$07,$3A,$39,$20,$38,$05,$60 ; F5BD
        FCB    $7F,$00                  ; F5C5
        FCB    $97,$9B,$7B,$7E,$07,$3A,$39,$20,$38,$05,$60,$99,$76,$79,$7B,$79 ; F5C7
        FCB    $07,$3A,$39,$20,$38,$05,$60,$94 ; F5D7
        FCB    $7F,$01                  ; F5DF
        FCB    $B6,$07,$3A,$39,$20,$38,$05,$60 ; F5E1
        FCB    $7F,$00                  ; F5E9
        FCB    $94,$71,$74,$76,$74,$07,$3A,$39,$20,$38,$05,$60,$8F,$91,$71,$6F ; F5EB
        FCB    $07,$3A,$39,$20,$38,$05,$60,$94,$96,$76,$74,$07,$3A,$39,$20,$38 ; F5FB
        FCB    $05,$60,$99,$7B,$7B,$7B,$7B,$07,$3A,$39,$20,$38,$05,$60,$99,$96 ; F60B
        FCB    $96,$07,$3A,$39,$20,$38,$05,$60,$99,$9B,$7B,$79,$07,$3A,$39,$20 ; F61B
        FCB    $38,$05,$60,$9E          ; F62B
        FCB    $7F,$01                  ; F62F
        FCB    $BB,$07,$3A,$39,$20,$38,$05,$60 ; F631
        FCB    $7F,$00                  ; F639
        FCB    $96,$94,$74,$71,$07,$3A,$39,$20,$38,$05,$60,$91,$94,$91,$07,$3A ; F63B
        FCB    $39,$20,$38,$60,$3A,$39,$20,$38,$05,$60,$79,$76,$79,$7D,$07,$3A ; F64B
        FCB    $39,$20,$38,$05,$60,$99,$96,$94,$07,$3A,$39,$20,$38,$60,$3A,$39 ; F65B
        FCB    $20,$38,$05,$60          ; F66B
        FCB    $7F,$01                  ; F66F
song_fb_rep
        FCB    $B2,$07,$3A,$39,$20,$38,$05,$60 ; F671
        FCB    $7F,$00                  ; F679
        FCB    $8F                      ; F67B
        FCB    $7F,$01                  ; F67C
        FCB    $B4,$07,$3A,$39,$20,$38,$05,$60 ; F67E
        FCB    $7F,$00                  ; F686
        FCB    $91,$96,$76,$74,$07,$3A,$39,$20,$38,$60,$3A,$39,$20,$38,$05,$60 ; F688
        FCB    $9B,$99,$07,$3A,$39,$20,$38,$05,$60,$94 ; F698
        FCB    $7F,$01                  ; F6A2
        FCB    $B2,$07,$3A,$39,$20,$38,$05,$60 ; F6A4
        FCB    $7F,$00                  ; F6AC
        FCB    $8F,$92,$94,$07,$3A,$39,$20,$38,$05,$60,$99 ; F6AE
        FCB    $7F,$01                  ; F6B9
        FCB    $9B                      ; F6BB
        FCB    $7F,$00                  ; F6BC
        FCB    $7B,$79,$07,$3A,$39,$20,$38,$05,$60,$7B,$7E ; F6BE
        FCB    $7F,$01                  ; F6C9
        FCB    $BB,$07,$3A,$39,$20,$38,$60,$3A,$39,$20,$38,$05,$60 ; F6CB
        FCB    $BF,$01                  ; F6D8
        FDB    song_fb_rep              ; F6DA
        FCB    $BF,$00                  ; F6DC
        FDB    song_fb_loop             ; F6DE
song_fc FCB    $1F,$08                  ; F6E0
        FCB    $3F,$0A                  ; F6E2
        FCB    $07                      ; F6E4
        FCB    $7F,$02                  ; F6E5
song_fc_rep
        FCB    $8D,$99,$09,$37,$36,$20,$35,$60,$07,$99,$8D,$99,$09,$37,$36,$20 ; F6E7
        FCB    $35,$60,$07,$99,$8D,$99,$09,$37,$36,$20,$35,$60,$07,$99,$8D,$99 ; F6F7
        FCB    $09,$37,$36,$20,$35,$60,$07,$99,$8C,$98,$09,$37,$36,$20,$35,$60 ; F707
        FCB    $07,$98,$8C,$98,$09,$37,$36,$20,$35,$60,$07,$98,$8C,$98,$09,$37 ; F717
        FCB    $36,$20,$35,$60,$37,$36,$20,$35,$60,$07,$8C,$98,$09,$37,$36,$20 ; F727
        FCB    $35,$60,$37,$36,$20,$35,$60,$07 ; F737
        FCB    $BF,$01                  ; F73F
        FDB    song_fc_rep              ; F741
song_fc_rep2
        FCB    $8A,$8A,$09,$37,$36,$20,$35,$60,$07,$8A,$8C,$8C,$09,$37,$36,$20 ; F743
        FCB    $35,$60,$07,$8C,$8D,$8D,$09,$37,$36,$20,$35,$60,$37,$36,$20,$35 ; F753
        FCB    $60,$07,$98,$99,$09,$37,$36,$20,$35,$60,$07,$8D,$8A,$8A,$09,$37 ; F763
        FCB    $36,$20,$35,$60,$07,$8A,$8C,$8C,$09,$37,$36,$20,$35,$60,$07,$8C ; F773
        FCB    $8D,$8D,$09,$37,$36,$20,$35,$60,$07,$8D,$B9,$09,$37,$36,$20,$35 ; F783
        FCB    $60,$37,$36,$20,$35,$60,$07 ; F793
        FCB    $BF,$01                  ; F79A
        FDB    song_fc_rep2             ; F79C
        FCB    $BF,$00                  ; F79E
        FDB    song_fc_rep              ; F7A0
song_fd FCB    $1F,$02                  ; F7A2
        FCB    $3F,$0A                  ; F7A4
        FCB    $09,$20                  ; F7A6
        FCB    $7F,$02                  ; F7A8
song_fd_rep
        FCB    $8D,$99,$8D,$99,$8D,$99,$8D,$99,$8D,$99,$8D,$99,$8D,$99,$8D,$99 ; F7AA
        FCB    $8C,$98,$8C,$98,$8C,$98,$8C,$98,$8C,$98,$8C,$98,$8C,$98,$8C,$98 ; F7BA
        FCB    $BF,$01                  ; F7CA
        FDB    song_fd_rep              ; F7CC
song_fd_rep2
        FCB    $8A,$8A,$96,$8A,$8C,$8C,$98,$8C,$8D,$8D,$99,$8D,$98,$99,$94,$8D ; F7CE
        FCB    $8A,$8A,$96,$8A,$8C,$8C,$98,$8C,$8D,$8D,$99,$8D,$B9,$A0 ; F7DE
        FCB    $BF,$01                  ; F7EC
        FDB    song_fd_rep2             ; F7EE
        FCB    $BF,$00                  ; F7F0
        FDB    song_fd_rep              ; F7F2

* ---- Sound request strings: request bytes queued in order by snd_request ($AE6E);
* bit 7 marks the last one and is stripped. Request values: see sfx_stream_table.
sreq_stop
        FCB    $80                      ; F7F4  silence all
sreq_sfx_05
        FCB    $85                      ; F7F5  effect $05
sreq_sfx_12
        FCB    $92                      ; F7F6  effect $12
sreq_sfx_07
        FCB    $87                      ; F7F7  effect $07
sreq_stop_sfx_01
        FCB    $00,$81                  ; F7F8  silence all, effect $01
sreq_sfx_03
        FCB    $83                      ; F7FA  effect $03
sreq_stop_sfx_02
        FCB    $00,$82                  ; F7FB  silence all, effect $02
sreq_sfx_0a
        FCB    $8A                      ; F7FD  effect $0A
sreq_sfx_06
        FCB    $86                      ; F7FE  effect $06
sreq_sfx_09
        FCB    $89                      ; F7FF  effect $09
sreq_sfx_10
        FCB    $90                      ; F800  effect $10
sreq_sfx_0b
        FCB    $8B                      ; F801  effect $0B
sreq_sfx_07_b
        FCB    $87                      ; F802  effect $07
sreq_sfx_0e
        FCB    $8E                      ; F803  effect $0E
sreq_sfx_15
        FCB    $95                      ; F804  effect $15
sreq_sfx_16
        FCB    $96                      ; F805  effect $16
sreq_sfx_08
        FCB    $88                      ; F806  effect $08
sreq_sfx_0d
        FCB    $8D                      ; F807  effect $0D
sreq_sfx_04
        FCB    $84                      ; F808  effect $04
sreq_sfx_0c
        FCB    $8C                      ; F809  effect $0C
sreq_sfx_14
        FCB    $94                      ; F80A  effect $14
sreq_sfx_0f
        FCB    $8F                      ; F80B  effect $0F
sreq_sfx_17
        FCB    $97                      ; F80C  effect $17
sreq_stop_song_6
        FCB    $00,$C6                  ; F80D  silence all, song 6
sreq_stop_song_8
        FCB    $00,$C8                  ; F80F  silence all, song 8
sreq_song_4
        FCB    $C4                      ; F811  song 4
sreq_song_d
        FCB    $CD                      ; F812  song 13
sreq_song_9
        FCB    $C9                      ; F813  song 9
sreq_song_a
        FCB    $CA                      ; F814  song 10
sreq_song_f
        FCB    $CF                      ; F815  song 15
sreq_song_e
        FCB    $CE                      ; F816  song 14
sreq_song_c
        FCB    $CC                      ; F817  song 12
sreq_song_1
        FCB    $C1                      ; F818  song 1
sreq_song_a_tick7
        FCB    $4A,$A7                  ; F819  song 10, tick length 7
sreq_song_f_tick7
        FCB    $4F,$A7                  ; F81B  song 15, tick length 7
sreq_song_e_tick4
        FCB    $4E,$A4                  ; F81D  song 14, tick length 4
sreq_song_c_tick7
        FCB    $4C,$A7                  ; F81F  song 12, tick length 7
sreq_song_1_tick6
        FCB    $41,$A6                  ; F821  song 1, tick length 6
