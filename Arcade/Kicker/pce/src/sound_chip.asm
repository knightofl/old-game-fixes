; sound_chip - bank 0, always at $E000, starts at $E8B2
        .segment "KERNEL"

sn1_write:
        ldy  #4                              ; E8B2 A0 04
        bra  sn_write                        ; E8B4 80 02
sn2_write:
        ldy  #0                              ; E8B6 A0 00
sn_write:
        sty  sn_chip                         ; E8B8 8C 47 22
        tax                                  ; E8BB AA
        bpl  loc_E8EE                        ; E8BC 10 30
        and  #$60                            ; E8BE 29 60
        lsr  a                               ; E8C0 4A
        lsr  a                               ; E8C1 4A
        lsr  a                               ; E8C2 4A
        lsr  a                               ; E8C3 4A
        lsr  a                               ; E8C4 4A
        ora  sn_chip                         ; E8C5 0D 47 22
        tay                                  ; E8C8 A8
        txa                                  ; E8C9 8A
        bit  #$10                            ; E8CA 89 10
        bne  loc_E8E0                        ; E8CC D0 12
        cpx  #$E0                            ; E8CE E0 E0
        bcs  loc_E8E7                        ; E8D0 B0 15
        and  #$0F                            ; E8D2 29 0F
        sta  sn_lo,y                         ; E8D4 99 26 22
        tya                                  ; E8D7 98
        ldy  sn_chip                         ; E8D8 AC 47 22
        sta  sn_lat,y                        ; E8DB 99 3E 22
        txa                                  ; E8DE 8A
        rts                                  ; E8DF 60
loc_E8E0:
        and  #$0F                            ; E8E0 29 0F
        sta  sn_att,y                        ; E8E2 99 36 22
        txa                                  ; E8E5 8A
        rts                                  ; E8E6 60
loc_E8E7:
        and  #$0F                            ; E8E7 29 0F
        sta  sn_noise                        ; E8E9 8D 46 22
        txa                                  ; E8EC 8A
        rts                                  ; E8ED 60
loc_E8EE:
        lda  sn_lat,y                        ; E8EE B9 3E 22
        tay                                  ; E8F1 A8
        txa                                  ; E8F2 8A
        and  #$3F                            ; E8F3 29 3F
        sta  sn_hi,y                         ; E8F5 99 2E 22
        txa                                  ; E8F8 8A
        rts                                  ; E8F9 60
psg_init:
        lda  #$FF                            ; E8FA A9 FF
        sta  a:PSG_MAIN                      ; E8FC 8D 01 08
        stz  a:PSG_LFO                       ; E8FF 9C 09 08
        ldx  #5                              ; E902 A2 05
loc_E904:
        stx  a:PSG_SEL                       ; E904 8E 00 08
        stz  a:PSG_NOISE                     ; E907 9C 07 08
        lda  #$40                            ; E90A A9 40                reset the wave pointer, then 32 samples of a square wave
        sta  a:PSG_CTL                       ; E90C 8D 04 08
        stz  a:PSG_CTL                       ; E90F 9C 04 08
        lda  #$1F                            ; E912 A9 1F
        ldy  #16                             ; E914 A0 10
loc_E916:
        sta  a:PSG_WAVE                      ; E916 8D 06 08
        dey                                  ; E919 88
        bne  loc_E916                        ; E91A D0 FA
        cla                                  ; E91C 62
        ldy  #16                             ; E91D A0 10
loc_E91F:
        sta  a:PSG_WAVE                      ; E91F 8D 06 08
        dey                                  ; E922 88
        bne  loc_E91F                        ; E923 D0 FA
        lda  #$FF                            ; E925 A9 FF
        sta  a:PSG_PAN                       ; E927 8D 05 08
        dex                                  ; E92A CA
        bpl  loc_E904                        ; E92B 10 D7
        lda  #15                             ; E92D A9 0F
        ldx  #7                              ; E92F A2 07
loc_E931:
        sta  sn_att,x                        ; E931 9D 36 22
        dex                                  ; E934 CA
        bpl  loc_E931                        ; E935 10 FA
psg_quiet:
        ldx  #5                              ; E937 A2 05
loc_E939:
        stx  a:PSG_SEL                       ; E939 8E 00 08
        lda  #$80                            ; E93C A9 80
        sta  a:PSG_CTL                       ; E93E 8D 04 08
        dex                                  ; E941 CA
        bpl  loc_E939                        ; E942 10 F5
        rts                                  ; E944 60
; ---- sT = PSG period of the tone register Y at the slow clock
sn_period:
        lda  sn_hi,y                         ; E945 B9 2E 22
        lsr  a                               ; E948 4A
        lsr  a                               ; E949 4A
        lsr  a                               ; E94A 4A
        lsr  a                               ; E94B 4A
        clc                                  ; E94C 18
        adc  #>per_lo                        ; E94D 69 EA
        sta  sP+1                            ; E94F 85 19
        adc  #4                              ; E951 69 04
        sta  sJ+1                            ; E953 85 1D
        lda  sn_hi,y                         ; E955 B9 2E 22
        asl  a                               ; E958 0A
        asl  a                               ; E959 0A
        asl  a                               ; E95A 0A
        asl  a                               ; E95B 0A
        ora  sn_lo,y                         ; E95C 19 26 22
        sta  sP                              ; E95F 85 18
        sta  sJ                              ; E961 85 1C
        lda  (sP)                            ; E963 B2 18
        sta  sT                              ; E965 85 1A
        lda  (sJ)                            ; E967 B2 1C
        sta  sT+1                            ; E969 85 1B
        rts                                  ; E96B 60
psg_update:
        ldx  #5                              ; E96C A2 05
loc_E96E:
        stx  a:PSG_SEL                       ; E96E 8E 00 08
        ldy  psg_src,x                       ; E971 BC DF E9
        cpx  #5                              ; E974 E0 05
        bne  loc_E98E                        ; E976 D0 16
        lda  sn_att+7                        ; E978 AD 3D 22
        cmp  #15                             ; E97B C9 0F
        bcs  loc_E98B                        ; E97D B0 0C
        jsr  sn_noise_rate                   ; E97F 20 B9 E9             noise replaces the second oscillator of the effect voice
        ora  #$80                            ; E982 09 80
        sta  a:PSG_NOISE                     ; E984 8D 07 08
        ldy  #7                              ; E987 A0 07
        bra  loc_E9AB                        ; E989 80 20
loc_E98B:
        stz  a:PSG_NOISE                     ; E98B 9C 07 08
loc_E98E:
        jsr  sn_period                       ; E98E 20 45 E9
        cpy  #4                              ; E991 C0 04
        bcs  loc_E9A1                        ; E993 B0 0C
        lsr  sT+1                            ; E995 46 1B
        ror  sT                              ; E997 66 1A
        bcc  loc_E9A1                        ; E999 90 06
        inc  sT                              ; E99B E6 1A
        bne  loc_E9A1                        ; E99D D0 02
        inc  sT+1                            ; E99F E6 1B
loc_E9A1:
        lda  sT                              ; E9A1 A5 1A
        sta  a:PSG_FLO                       ; E9A3 8D 02 08
        lda  sT+1                            ; E9A6 A5 1B
        sta  a:PSG_FHI                       ; E9A8 8D 03 08
loc_E9AB:
        lda  sn_att,y                        ; E9AB B9 36 22
        tay                                  ; E9AE A8
        lda  psg_vol,y                       ; E9AF B9 E8 E9
        sta  a:PSG_CTL                       ; E9B2 8D 04 08
        dex                                  ; E9B5 CA
        bpl  loc_E96E                        ; E9B6 10 B6
        rts                                  ; E9B8 60
; ---- A = PSG noise setting for the noise register: rate 3 follows tone 2 of the chip
sn_noise_rate:
        lda  sn_noise                        ; E9B9 AD 46 22
        and  #3                              ; E9BC 29 03
        tay                                  ; E9BE A8
        cmp  #3                              ; E9BF C9 03
        beq  loc_E9C7                        ; E9C1 F0 04
        lda  noise_fix,y                     ; E9C3 B9 E5 E9
        rts                                  ; E9C6 60
loc_E9C7:
        ldy  #6                              ; E9C7 A0 06
        jsr  sn_period                       ; E9C9 20 45 E9
        lsr  sT+1                            ; E9CC 46 1B
        ror  sT                              ; E9CE 66 1A
        lda  sT+1                            ; E9D0 A5 1B
        bne  loc_E9DD                        ; E9D2 D0 09
        lda  sT                              ; E9D4 A5 1A
        cmp  #31                             ; E9D6 C9 1F
        bcs  loc_E9DD                        ; E9D8 B0 03
        eor  #31                             ; E9DA 49 1F
        rts                                  ; E9DC 60
loc_E9DD:
        cla                                  ; E9DD 62
        rts                                  ; E9DE 60
psg_src:
        .byte 1, 2, 4, 5, 0, 6               ; E9DF
noise_fix:
        .byte 12, 0, 0                       ; E9E5
psg_vol:
        .byte $9F,$9E,$9C,$9B,$9A,$98,$97,$96,$94,$93,$92,$90,$8F,$8E,$8C ; E9E8
        .byte $80                            ; E9F7
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; E9F8
per_lo:
        .incbin "perlo.bin"   ; EA00, 1024 bytes
per_hi:
        .incbin "perhi.bin"   ; EE00, 1024 bytes
