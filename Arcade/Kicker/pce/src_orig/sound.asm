; sound - bank 14, switched to $C000 by the timer interrupt, starts at $C000
        .segment "SOUND"

sound_stop_all:
        cla                                  ; C000 62                   A6D0 CLRA
        stz  sB                              ; C001 64 11                A6D1 CLRB
        sta  snd_sfx_active                  ; C003 8D 38 28             A6D2 STD snd_sfx_active
        ldx  sB                              ; C006 A6 11
        stx  snd_sfx_active+1                ; C008 8E 39 28
        sta  snd_music_active                ; C00B 8D 3A 28             A6D5 STD snd_music_active
        ldx  sB                              ; C00E A6 11
        stx  snd_music_active+1              ; C010 8E 3B 28
        jsr  silence_sfx_channels            ; C013 20 A6 C3             A6D8 JSR silence_sfx_channels   ; silence both PSGs
        jsr  silence_music_channels          ; C016 20 B7 C3             A6DB JSR silence_music_channels
        jmp  sound_cmd_rts                   ; C019 4C DD C0             A6DE JMP sound_cmd_rts

; ---- sound_poll_command: take snd_cmd. 0 stop all; $01-$17 effect; $20-$3F music
; parameter; $40-$50 music; bit7 ignored
sound_poll_command:
        lda  snd_cmd_pending                 ; C01C AD 31 28             A6E1 LDA snd_cmd_pending
        bne  snd_C024                        ; C01F D0 03                A6E4 BEQ sound_cmd_rts
        jmp  sound_cmd_rts                   ; C021 4C DD C0
snd_C024:
        stz  snd_cmd_pending                 ; C024 9C 31 28             A6E6 CLR snd_cmd_pending
        lda  snd_cmd                         ; C027 AD 30 28             A6E9 LDA snd_cmd
        beq  sound_stop_all                  ; C02A F0 D4                A6EC BEQ sound_stop_all
        sta  snd_cmd_copy                    ; C02C 8D 46 28             A6EE STA snd_cmd_copy
        bit  #$80                            ; C02F 89 80                A6F1 BITA #$80
        beq  snd_C036                        ; C031 F0 03                A6F3 BNE sound_cmd_rts
        jmp  sound_cmd_rts                   ; C033 4C DD C0
snd_C036:
        bit  #$40                            ; C036 89 40                A6F5 BITA #$40
        bne  sound_start_music               ; C038 D0 73                A6F7 BNE sound_start_music
        bit  #$20                            ; C03A 89 20                A6F9 BITA #$20
        bne  sound_set_music_param           ; C03C D0 3A                A6FB BNE sound_set_music_param
        cmp  #$18                            ; C03E C9 18                A6FD CMPA #$18
        bcc  snd_C045                        ; C040 90 03                A6FF BCC sound_cmd_rts
        jmp  sound_cmd_rts                   ; C042 4C DD C0
snd_C045:
        lda  snd_sfx_active                  ; C045 AD 38 28             A701 LDA snd_sfx_active   ; effects $0C and $15 are not interrupted
        beq  sound_start_sfx                 ; C048 F0 11                A704 BEQ sound_start_sfx
        lda  snd_sfx_id                      ; C04A AD F6 28             A706 LDA snd_sfx_id
        cmp  #$0C                            ; C04D C9 0C                A709 CMPA #$0C
        bne  snd_C054                        ; C04F D0 03                A70B BEQ sound_cmd_rts
        jmp  sound_cmd_rts                   ; C051 4C DD C0
snd_C054:
        cmp  #$15                            ; C054 C9 15                A70D CMPA #$15
        bne  sound_start_sfx                 ; C056 D0 03                A70F BEQ sound_cmd_rts
        jmp  sound_cmd_rts                   ; C058 4C DD C0
sound_start_sfx:
        lda  snd_cmd_copy                    ; C05B AD 46 28             A711 LDA snd_cmd_copy
        sta  snd_sfx_id                      ; C05E 8D F6 28             A714 STA snd_sfx_id
        ldx  #<(snd_sfx_active-80)           ; C061 A2 E8                A717 LDU #snd_sfx_active
        stx  sRU                             ; C063 86 16
        ldx  #>(snd_sfx_active-80)           ; C065 A2 27
        stx  sRU+1                           ; C067 86 17
        lda  #$01                            ; C069 A9 01                A71A LDA #$01
        stz  sB                              ; C06B 64 11                A71C CLRB
        ldy  #80                             ; C06D A0 50                A71D STD ,U
        sta  (sRU),y                         ; C06F 91 16
        iny                                  ; C071 C8
        lda  sB                              ; C072 A5 11
        sta  (sRU),y                         ; C074 91 16
        bra  sound_cmd_rts                   ; C076 80 65                A71F BRA sound_cmd_rts
sound_set_music_param:
        sec                                  ; C078 38                   A721 SUBA #$20
        sbc  #$20                            ; C079 E9 20
        ldx  #<(trk_music0-80)               ; C07B A2 27                A723 LDX #trk_music0   ; byte +$A of the four music channel records
        stx  sRX                             ; C07D 86 12
        ldx  #>(trk_music0-80)               ; C07F A2 28
        stx  sRX+1                           ; C081 86 13
        ldy  #90                             ; C083 A0 5A                A726 STA <<$0A,X
        sta  (sRX),y                         ; C085 91 12
        ldx  #<(trk_music1-80)               ; C087 A2 3C                A728 LDX #trk_music1
        stx  sRX                             ; C089 86 12
        ldx  #>(trk_music1-80)               ; C08B A2 28
        stx  sRX+1                           ; C08D 86 13
        ldy  #90                             ; C08F A0 5A                A72B STA <<$0A,X
        sta  (sRX),y                         ; C091 91 12
        ldx  #<(trk_music2-80)               ; C093 A2 51                A72D LDX #trk_music2
        stx  sRX                             ; C095 86 12
        ldx  #>(trk_music2-80)               ; C097 A2 28
        stx  sRX+1                           ; C099 86 13
        ldy  #90                             ; C09B A0 5A                A730 STA <<$0A,X
        sta  (sRX),y                         ; C09D 91 12
        ldx  #<(trk_music3-80)               ; C09F A2 66                A732 LDX #trk_music3
        stx  sRX                             ; C0A1 86 12
        ldx  #>(trk_music3-80)               ; C0A3 A2 28
        stx  sRX+1                           ; C0A5 86 13
        ldy  #90                             ; C0A7 A0 5A                A735 STA <<$0A,X
        sta  (sRX),y                         ; C0A9 91 12
        bra  sound_cmd_rts                   ; C0AB 80 30                A737 BRA sound_cmd_rts
sound_start_music:
        lda  snd_music_active                ; C0AD AD 3A 28             A739 LDA snd_music_active
        beq  snd_C0B9                        ; C0B0 F0 07                A73C BEQ loc_A745
        lda  snd_music_id                    ; C0B2 AD F7 28             A73E LDA snd_music_id
        cmp  #$09                            ; C0B5 C9 09                A741 CMPA #$09   ; music $09 is not interrupted
        beq  sound_cmd_rts                   ; C0B7 F0 24                A743 BEQ sound_cmd_rts
snd_C0B9:
        cmp  #$51                            ; C0B9 C9 51                A745 CMPA #$51
        bcs  sound_cmd_rts                   ; C0BB B0 20                A747 BCC sound_cmd_rts
        lda  snd_cmd_copy                    ; C0BD AD 46 28             A749 LDA snd_cmd_copy
        sec                                  ; C0C0 38                   A74C SUBA #$40
        sbc  #$40                            ; C0C1 E9 40
        sta  snd_music_id                    ; C0C3 8D F7 28             A74E STA snd_music_id
        ldx  #<(snd_music_active-80)         ; C0C6 A2 EA                A751 LDU #snd_music_active
        stx  sRU                             ; C0C8 86 16
        ldx  #>(snd_music_active-80)         ; C0CA A2 27
        stx  sRU+1                           ; C0CC 86 17
        lda  #$02                            ; C0CE A9 02                A754 LDA #$02
        stz  sB                              ; C0D0 64 11                A756 CLRB
        ldy  #80                             ; C0D2 A0 50                A757 STD ,U
        sta  (sRU),y                         ; C0D4 91 16
        iny                                  ; C0D6 C8
        lda  sB                              ; C0D7 A5 11
        sta  (sRU),y                         ; C0D9 91 16
        bra  sound_cmd_rts                   ; C0DB 80 00                A759 BRA sound_cmd_rts
sound_cmd_rts:
        rts                                  ; C0DD 60                   A75B RTS
nmi_body:
        jsr  sound_poll_command              ; C0DE 20 1C C0             A765 JSR sound_poll_command   ; take a pending command
        ldx  snd_sfx_active+1                ; C0E1 AE 39 28             A768 LDD snd_sfx_active   ; A = snd_sfx_active, B = sfx_ready
        stx  sB                              ; C0E4 86 11
        lda  snd_sfx_active                  ; C0E6 AD 38 28
        ldx  sB                              ; C0E9 A6 11                A76B TSTB
        bne  snd_C0F0                        ; C0EB D0 03                A76C LBEQ sfx_init_track
        jmp  sfx_init_track                  ; C0ED 4C 9A C1
snd_C0F0:
        ora  #0                              ; C0F0 09 00                A770 TSTA
        beq  nmi_music_slot                  ; C0F2 F0 2C                A771 BEQ nmi_music_slot
        stz  snd_music_mode                  ; C0F4 9C FA 28             A773 CLR snd_music_mode   ; effect track: plain mode (no durations or envelope)
        lda  #$01                            ; C0F7 A9 01                A776 LDA #$01
        sta  snd_voice                       ; C0F9 8D 44 28             A778 STA snd_voice
        ldx  #<(trk_sfx-80)                  ; C0FC A2 FC                A77B LDX #trk_sfx
        stx  sRX                             ; C0FE 86 12
        ldx  #>(trk_sfx-80)                  ; C100 A2 27
        stx  sRX+1                           ; C102 86 13
        jsr  track_tick_if_live              ; C104 20 99 C3             A77E JSR track_tick_if_live
        ora  #0                              ; C107 09 00                A781 TSTA   ; non-zero = the track has ended
        beq  nmi_music_slot                  ; C109 F0 15                A782 BEQ nmi_music_slot
        cla                                  ; C10B 62                   A784 CLRA
        stz  sB                              ; C10C 64 11                A785 CLRB
        sta  snd_sfx_active                  ; C10E 8D 38 28             A786 STD snd_sfx_active
        ldx  sB                              ; C111 A6 11
        stx  snd_sfx_active+1                ; C113 8E 39 28
        bra  nmi_music_slot                  ; C116 80 08                A789 BRA nmi_music_slot
sfx_silence_voice:
        jsr  silence_sfx_channels            ; C118 20 A6 C3             A78B JSR silence_sfx_channels   ; no effect wanted: mute its channels once
        lda  #$01                            ; C11B A9 01                A78E LDA #$01
        sta  sfx_ready                       ; C11D 8D 39 28             A790 STA sfx_ready
nmi_music_slot:
        ldx  snd_music_active+1              ; C120 AE 3B 28             A793 LDD snd_music_active   ; A = snd_music_active, B = music_ready
        stx  sB                              ; C123 86 11
        lda  snd_music_active                ; C125 AD 3A 28
        ldx  sB                              ; C128 A6 11                A796 TSTB
        bne  snd_C12F                        ; C12A D0 03                A797 LBEQ music_init_tracks
        jmp  music_init_tracks               ; C12C 4C 43 C2
snd_C12F:
        ora  #0                              ; C12F 09 00                A79B TSTA
        bne  snd_C136                        ; C131 D0 03                A79C BEQ nmi_exit
        jmp  nmi_exit                        ; C133 4C 9E E2
snd_C136:
        lda  #$02                            ; C136 A9 02                A79E LDA #$02   ; envelope / duration mode for music
        sta  snd_music_mode                  ; C138 8D FA 28             A7A0 STA snd_music_mode
        sta  snd_voice                       ; C13B 8D 44 28             A7A3 STA snd_voice
        ldx  #<(trk_music0-80)               ; C13E A2 27                A7A6 LDX #trk_music0
        stx  sRX                             ; C140 86 12
        ldx  #>(trk_music0-80)               ; C142 A2 28
        stx  sRX+1                           ; C144 86 13
        jsr  track_tick_if_live              ; C146 20 99 C3             A7A9 JSR track_tick_if_live
        lda  #$03                            ; C149 A9 03                A7AC LDA #$03
        sta  snd_voice                       ; C14B 8D 44 28             A7AE STA snd_voice
        ldx  #<(trk_music1-80)               ; C14E A2 3C                A7B1 LDX #trk_music1
        stx  sRX                             ; C150 86 12
        ldx  #>(trk_music1-80)               ; C152 A2 28
        stx  sRX+1                           ; C154 86 13
        jsr  track_tick_if_live              ; C156 20 99 C3             A7B4 JSR track_tick_if_live
        lda  #$04                            ; C159 A9 04                A7B7 LDA #$04
        sta  snd_voice                       ; C15B 8D 44 28             A7B9 STA snd_voice
        ldx  #<(trk_music2-80)               ; C15E A2 51                A7BC LDX #trk_music2
        stx  sRX                             ; C160 86 12
        ldx  #>(trk_music2-80)               ; C162 A2 28
        stx  sRX+1                           ; C164 86 13
        jsr  track_tick_if_live              ; C166 20 99 C3             A7BF JSR track_tick_if_live
        lda  #$05                            ; C169 A9 05                A7C2 LDA #$05
        sta  snd_voice                       ; C16B 8D 44 28             A7C4 STA snd_voice
        ldx  #<(trk_music3-80)               ; C16E A2 66                A7C7 LDX #trk_music3
        stx  sRX                             ; C170 86 12
        ldx  #>(trk_music3-80)               ; C172 A2 28
        stx  sRX+1                           ; C174 86 13
        jsr  track_tick_if_live              ; C176 20 99 C3             A7CA JSR track_tick_if_live
        ora  #0                              ; C179 09 00                A7CD TSTA   ; only the result of the 4th track is tested
        bne  snd_C180                        ; C17B D0 03                A7CE BEQ nmi_exit
        jmp  nmi_exit                        ; C17D 4C 9E E2
snd_C180:
        cla                                  ; C180 62                   A7D0 CLRA
        stz  sB                              ; C181 64 11                A7D1 CLRB
        clc                                  ; C183 18
        sta  snd_music_active                ; C184 8D 3A 28             A7D2 STD snd_music_active
        ldx  sB                              ; C187 A6 11
        stx  snd_music_active+1              ; C189 8E 3B 28
        jmp  nmi_exit                        ; C18C 4C 9E E2             A7D5 BRA nmi_exit
music_silence_voices:
        jsr  silence_music_channels          ; C18F 20 B7 C3             A7D7 JSR silence_music_channels
        lda  #$01                            ; C192 A9 01                A7DA LDA #$01
        sta  music_ready                     ; C194 8D 3B 28             A7DC STA music_ready
        jmp  nmi_exit                        ; C197 4C 9E E2
sfx_init_track:
        ora  #0                              ; C19A 09 00                A7E9 TSTA
        bne  snd_C1A1                        ; C19C D0 03                A7EA BEQ sfx_silence_voice
        jmp  sfx_silence_voice               ; C19E 4C 18 C1
snd_C1A1:
        ldx  #<(trk_sfx_init-80)             ; C1A1 A2 02                A7EC LDY #trk_sfx_init   ; copy the initial record (11 words)
        stx  sRY                             ; C1A3 86 14
        ldx  #>(trk_sfx_init-80)             ; C1A5 A2 DE
        stx  sRY+1                           ; C1A7 86 15
        ldx  #<(trk_sfx-80)                  ; C1A9 A2 FC                A7F0 LDX #trk_sfx
        stx  sRX                             ; C1AB 86 12
        ldx  #>(trk_sfx-80)                  ; C1AD A2 27
        stx  sRX+1                           ; C1AF 86 13
        ldx  #$0B                            ; C1B1 A2 0B                A7F3 LDB #$0B
        stx  sB                              ; C1B3 86 11
sfx_init_copy:
        ldy  #81                             ; C1B5 A0 51                A7F5 LDU ,Y++
        lda  (sRY),y                         ; C1B7 B1 14
        sec                                  ; C1B9 38
        sbc  #80                             ; C1BA E9 50
        sta  sT                              ; C1BC 85 1A
        dey                                  ; C1BE 88
        lda  (sRY),y                         ; C1BF B1 14
        sbc  #0                              ; C1C1 E9 00
        sta  sRU+1                           ; C1C3 85 17
        lda  sT                              ; C1C5 A5 1A
        sta  sRU                             ; C1C7 85 16
        tax                                  ; C1C9 AA
        clc                                  ; C1CA 18
        lda  sRY                             ; C1CB A5 14
        adc  #2                              ; C1CD 69 02
        sta  sRY                             ; C1CF 85 14
        bcc  snd_C1D5                        ; C1D1 90 02
        inc  sRY+1                           ; C1D3 E6 15
snd_C1D5:
        txa                                  ; C1D5 8A
        ldy  #81                             ; C1D6 A0 51                A7F7 STU ,X++
        clc                                  ; C1D8 18
        lda  sRU                             ; C1D9 A5 16
        adc  #80                             ; C1DB 69 50
        sta  (sRX),y                         ; C1DD 91 12
        dey                                  ; C1DF 88
        lda  sRU+1                           ; C1E0 A5 17
        adc  #0                              ; C1E2 69 00
        sta  (sRX),y                         ; C1E4 91 12
        tax                                  ; C1E6 AA
        clc                                  ; C1E7 18
        lda  sRX                             ; C1E8 A5 12
        adc  #2                              ; C1EA 69 02
        sta  sRX                             ; C1EC 85 12
        bcc  snd_C1F2                        ; C1EE 90 02
        inc  sRX+1                           ; C1F0 E6 13
snd_C1F2:
        txa                                  ; C1F2 8A
        dec  sB                              ; C1F3 C6 11                A7F9 DECB
        bne  sfx_init_copy                   ; C1F5 D0 BE                A7FA BNE sfx_init_copy
        lda  snd_sfx_id                      ; C1F7 AD F6 28             A7FC LDA snd_sfx_id   ; stream pointer = sfx_stream_table[snd_sfx_id]
        asl  a                               ; C1FA 0A                   A7FF LSLA
        ldx  #<(sfx_stream_table-80)         ; C1FB A2 7C                A800 LDU #sfx_stream_table
        stx  sRU                             ; C1FD 86 16
        ldx  #>(sfx_stream_table-80)         ; C1FF A2 C9
        stx  sRU+1                           ; C201 86 17
        ldx  #<(trk_sfx_ptr-80)              ; C203 A2 FE                A803 LDY #trk_sfx_ptr
        stx  sRY                             ; C205 86 14
        ldx  #>(trk_sfx_ptr-80)              ; C207 A2 27
        stx  sRY+1                           ; C209 86 15
        clx                                  ; C20B 82                   A807 LEAU A,U
        ora  #0                              ; C20C 09 00
        bpl  snd_C211                        ; C20E 10 01
        dex                                  ; C210 CA
snd_C211:
        clc                                  ; C211 18
        adc  sRU                             ; C212 65 16
        sta  sRU                             ; C214 85 16
        txa                                  ; C216 8A
        adc  sRU+1                           ; C217 65 17
        sta  sRU+1                           ; C219 85 17
        ldy  #81                             ; C21B A0 51                A809 LDX ,U
        lda  (sRU),y                         ; C21D B1 16
        sec                                  ; C21F 38
        sbc  #80                             ; C220 E9 50
        sta  sRX                             ; C222 85 12
        dey                                  ; C224 88
        lda  (sRU),y                         ; C225 B1 16
        sbc  #0                              ; C227 E9 00
        sta  sRX+1                           ; C229 85 13
        ldy  #81                             ; C22B A0 51                A80B STX ,Y
        clc                                  ; C22D 18
        lda  sRX                             ; C22E A5 12
        adc  #80                             ; C230 69 50
        sta  (sRY),y                         ; C232 91 14
        dey                                  ; C234 88
        lda  sRX+1                           ; C235 A5 13
        adc  #0                              ; C237 69 00
        sta  (sRY),y                         ; C239 91 14
        lda  #$01                            ; C23B A9 01                A80D LDA #$01
        sta  sfx_ready                       ; C23D 8D 39 28             A80F STA sfx_ready
        jmp  nmi_music_slot                  ; C240 4C 20 C1             A812 JMP nmi_music_slot
music_init_tracks:
        ora  #0                              ; C243 09 00                A815 TSTA
        bne  snd_C24A                        ; C245 D0 03                A816 BEQ music_silence_voices
        jmp  music_silence_voices            ; C247 4C 8F C1
snd_C24A:
        ldx  #<(trk_music_init-80)           ; C24A A2 2C                A818 LDY #trk_music_init   ; copy four initial records ($2A words)
        stx  sRY                             ; C24C 86 14
        ldx  #>(trk_music_init-80)           ; C24E A2 DE
        stx  sRY+1                           ; C250 86 15
        ldx  #<(trk_music0-80)               ; C252 A2 27                A81C LDX #trk_music0
        stx  sRX                             ; C254 86 12
        ldx  #>(trk_music0-80)               ; C256 A2 28
        stx  sRX+1                           ; C258 86 13
        ldx  #$2A                            ; C25A A2 2A                A81F LDB #$2A
        stx  sB                              ; C25C 86 11
music_init_copy:
        ldy  #81                             ; C25E A0 51                A821 LDU ,Y++
        lda  (sRY),y                         ; C260 B1 14
        sec                                  ; C262 38
        sbc  #80                             ; C263 E9 50
        sta  sT                              ; C265 85 1A
        dey                                  ; C267 88
        lda  (sRY),y                         ; C268 B1 14
        sbc  #0                              ; C26A E9 00
        sta  sRU+1                           ; C26C 85 17
        lda  sT                              ; C26E A5 1A
        sta  sRU                             ; C270 85 16
        tax                                  ; C272 AA
        clc                                  ; C273 18
        lda  sRY                             ; C274 A5 14
        adc  #2                              ; C276 69 02
        sta  sRY                             ; C278 85 14
        bcc  snd_C27E                        ; C27A 90 02
        inc  sRY+1                           ; C27C E6 15
snd_C27E:
        txa                                  ; C27E 8A
        ldy  #81                             ; C27F A0 51                A823 STU ,X++
        clc                                  ; C281 18
        lda  sRU                             ; C282 A5 16
        adc  #80                             ; C284 69 50
        sta  (sRX),y                         ; C286 91 12
        dey                                  ; C288 88
        lda  sRU+1                           ; C289 A5 17
        adc  #0                              ; C28B 69 00
        sta  (sRX),y                         ; C28D 91 12
        tax                                  ; C28F AA
        clc                                  ; C290 18
        lda  sRX                             ; C291 A5 12
        adc  #2                              ; C293 69 02
        sta  sRX                             ; C295 85 12
        bcc  snd_C29B                        ; C297 90 02
        inc  sRX+1                           ; C299 E6 13
snd_C29B:
        txa                                  ; C29B 8A
        dec  sB                              ; C29C C6 11                A825 DECB
        bne  music_init_copy                 ; C29E D0 BE                A826 BNE music_init_copy
        lda  snd_music_id                    ; C2A0 AD F7 28             A828 LDA snd_music_id   ; music_stream_table entry = four stream pointers
        asl  a                               ; C2A3 0A                   A82B LSLA
        asl  a                               ; C2A4 0A                   A82C LSLA
        asl  a                               ; C2A5 0A                   A82D LSLA
        ldx  #<(music_stream_table-80)       ; C2A6 A2 AC                A82E LDU #music_stream_table
        stx  sRU                             ; C2A8 86 16
        ldx  #>(music_stream_table-80)       ; C2AA A2 C9
        stx  sRU+1                           ; C2AC 86 17
        ldx  #<(trk_music0_ptr-80)           ; C2AE A2 29                A831 LDY #trk_music0_ptr
        stx  sRY                             ; C2B0 86 14
        ldx  #>(trk_music0_ptr-80)           ; C2B2 A2 28
        stx  sRY+1                           ; C2B4 86 15
        clx                                  ; C2B6 82                   A835 LEAU A,U
        ora  #0                              ; C2B7 09 00
        bpl  snd_C2BC                        ; C2B9 10 01
        dex                                  ; C2BB CA
snd_C2BC:
        clc                                  ; C2BC 18
        adc  sRU                             ; C2BD 65 16
        sta  sRU                             ; C2BF 85 16
        txa                                  ; C2C1 8A
        adc  sRU+1                           ; C2C2 65 17
        sta  sRU+1                           ; C2C4 85 17
        ldy  #81                             ; C2C6 A0 51                A837 LDX ,U++
        lda  (sRU),y                         ; C2C8 B1 16
        sec                                  ; C2CA 38
        sbc  #80                             ; C2CB E9 50
        sta  sT                              ; C2CD 85 1A
        dey                                  ; C2CF 88
        lda  (sRU),y                         ; C2D0 B1 16
        sbc  #0                              ; C2D2 E9 00
        sta  sRX+1                           ; C2D4 85 13
        lda  sT                              ; C2D6 A5 1A
        sta  sRX                             ; C2D8 85 12
        tax                                  ; C2DA AA
        clc                                  ; C2DB 18
        lda  sRU                             ; C2DC A5 16
        adc  #2                              ; C2DE 69 02
        sta  sRU                             ; C2E0 85 16
        bcc  snd_C2E6                        ; C2E2 90 02
        inc  sRU+1                           ; C2E4 E6 17
snd_C2E6:
        txa                                  ; C2E6 8A
        ldy  #81                             ; C2E7 A0 51                A839 STX ,Y
        clc                                  ; C2E9 18
        lda  sRX                             ; C2EA A5 12
        adc  #80                             ; C2EC 69 50
        sta  (sRY),y                         ; C2EE 91 14
        dey                                  ; C2F0 88
        lda  sRX+1                           ; C2F1 A5 13
        adc  #0                              ; C2F3 69 00
        sta  (sRY),y                         ; C2F5 91 14
        ldx  #<(trk_music1_ptr-80)           ; C2F7 A2 3E                A83B LDY #trk_music1_ptr
        stx  sRY                             ; C2F9 86 14
        ldx  #>(trk_music1_ptr-80)           ; C2FB A2 28
        stx  sRY+1                           ; C2FD 86 15
        ldy  #81                             ; C2FF A0 51                A83F LDX ,U++
        lda  (sRU),y                         ; C301 B1 16
        sec                                  ; C303 38
        sbc  #80                             ; C304 E9 50
        sta  sT                              ; C306 85 1A
        dey                                  ; C308 88
        lda  (sRU),y                         ; C309 B1 16
        sbc  #0                              ; C30B E9 00
        sta  sRX+1                           ; C30D 85 13
        lda  sT                              ; C30F A5 1A
        sta  sRX                             ; C311 85 12
        tax                                  ; C313 AA
        clc                                  ; C314 18
        lda  sRU                             ; C315 A5 16
        adc  #2                              ; C317 69 02
        sta  sRU                             ; C319 85 16
        bcc  snd_C31F                        ; C31B 90 02
        inc  sRU+1                           ; C31D E6 17
snd_C31F:
        txa                                  ; C31F 8A
        ldy  #81                             ; C320 A0 51                A841 STX ,Y
        clc                                  ; C322 18
        lda  sRX                             ; C323 A5 12
        adc  #80                             ; C325 69 50
        sta  (sRY),y                         ; C327 91 14
        dey                                  ; C329 88
        lda  sRX+1                           ; C32A A5 13
        adc  #0                              ; C32C 69 00
        sta  (sRY),y                         ; C32E 91 14
        ldx  #<(trk_music2_ptr-80)           ; C330 A2 53                A843 LDY #trk_music2_ptr
        stx  sRY                             ; C332 86 14
        ldx  #>(trk_music2_ptr-80)           ; C334 A2 28
        stx  sRY+1                           ; C336 86 15
        ldy  #81                             ; C338 A0 51                A847 LDX ,U++
        lda  (sRU),y                         ; C33A B1 16
        sec                                  ; C33C 38
        sbc  #80                             ; C33D E9 50
        sta  sT                              ; C33F 85 1A
        dey                                  ; C341 88
        lda  (sRU),y                         ; C342 B1 16
        sbc  #0                              ; C344 E9 00
        sta  sRX+1                           ; C346 85 13
        lda  sT                              ; C348 A5 1A
        sta  sRX                             ; C34A 85 12
        tax                                  ; C34C AA
        clc                                  ; C34D 18
        lda  sRU                             ; C34E A5 16
        adc  #2                              ; C350 69 02
        sta  sRU                             ; C352 85 16
        bcc  snd_C358                        ; C354 90 02
        inc  sRU+1                           ; C356 E6 17
snd_C358:
        txa                                  ; C358 8A
        ldy  #81                             ; C359 A0 51                A849 STX ,Y
        clc                                  ; C35B 18
        lda  sRX                             ; C35C A5 12
        adc  #80                             ; C35E 69 50
        sta  (sRY),y                         ; C360 91 14
        dey                                  ; C362 88
        lda  sRX+1                           ; C363 A5 13
        adc  #0                              ; C365 69 00
        sta  (sRY),y                         ; C367 91 14
        ldx  #<(trk_music3_ptr-80)           ; C369 A2 68                A84B LDY #trk_music3_ptr
        stx  sRY                             ; C36B 86 14
        ldx  #>(trk_music3_ptr-80)           ; C36D A2 28
        stx  sRY+1                           ; C36F 86 15
        ldy  #81                             ; C371 A0 51                A84F LDX ,U
        lda  (sRU),y                         ; C373 B1 16
        sec                                  ; C375 38
        sbc  #80                             ; C376 E9 50
        sta  sRX                             ; C378 85 12
        dey                                  ; C37A 88
        lda  (sRU),y                         ; C37B B1 16
        sbc  #0                              ; C37D E9 00
        sta  sRX+1                           ; C37F 85 13
        ldy  #81                             ; C381 A0 51                A851 STX ,Y
        clc                                  ; C383 18
        lda  sRX                             ; C384 A5 12
        adc  #80                             ; C386 69 50
        sta  (sRY),y                         ; C388 91 14
        dey                                  ; C38A 88
        lda  sRX+1                           ; C38B A5 13
        adc  #0                              ; C38D 69 00
        sta  (sRY),y                         ; C38F 91 14
        lda  #$01                            ; C391 A9 01                A853 LDA #$01
        sta  music_ready                     ; C393 8D 3B 28             A855 STA music_ready
        jmp  nmi_exit                        ; C396 4C 9E E2             A858 JMP nmi_exit

; ---- X = track record. Returns A = $FF if the track has ended, else runs one tick and returns 0.
track_tick_if_live:
        ldy  #80                             ; C399 A0 50                A85B LDA ,X
        lda  (sRX),y                         ; C39B B1 12
        cmp  #$FF                            ; C39D C9 FF                A85D CMPA #$FF
        beq  track_ended                     ; C39F F0 04                A85F BEQ track_ended
        jsr  track_tick                      ; C3A1 20 0B C6             A861 JSR track_tick
        cla                                  ; C3A4 62                   A864 CLRA
track_ended:
        rts                                  ; C3A5 60                   A865 RTS

; ---- mute the effect voice: SN2 tone 0, SN1 tone 2 and SN1 noise. Returns A = 0.
; The MUL pairs here and below only waste time between PSG writes.
silence_sfx_channels:
        lda  #$9F                            ; C3A6 A9 9F                A866 LDA #$9F   ; SN2 tone 0 off
        jsr  sn2_write                       ; C3A8 20 B6 E8             A868 STA IO_SN2_DATA
        ; A86B STA IO_SN2_STROBE  (no code needed here)
        ; A86E MUL  (no code needed here)
        ; A86F MUL  (no code needed here)
        lda  #$DF                            ; C3AB A9 DF                A870 LDA #$DF   ; SN1 tone 2 off
        jsr  sn1_write                       ; C3AD 20 B2 E8             A872 STA IO_SN1_DATA
        ; A875 STA IO_SN1_STROBE  (no code needed here)
        ; A878 MUL  (no code needed here)
        ; A879 MUL  (no code needed here)
        lda  #$FF                            ; C3B0 A9 FF                A87A LDA #$FF   ; SN1 noise off
        jsr  sn1_write                       ; C3B2 20 B2 E8             A87C STA IO_SN1_DATA
        ; A87F STA IO_SN1_STROBE  (no code needed here)
        cla                                  ; C3B5 62                   A882 CLRA
        rts                                  ; C3B6 60                   A883 RTS

; ---- mute the four music voices: SN2 tone 1, 2 (and SN2 noise) and SN1 tone 0, 1. Returns A = 0.
silence_music_channels:
        lda  #$BF                            ; C3B7 A9 BF                A884 LDA #$BF
        jsr  sn2_write                       ; C3B9 20 B6 E8             A886 STA IO_SN2_DATA
        ; A889 STA IO_SN2_STROBE  (no code needed here)
        ; A88C MUL  (no code needed here)
        ; A88D MUL  (no code needed here)
        lda  #$DF                            ; C3BC A9 DF                A88E LDA #$DF
        jsr  sn2_write                       ; C3BE 20 B6 E8             A890 STA IO_SN2_DATA
        ; A893 STA IO_SN2_STROBE  (no code needed here)
        ; A896 MUL  (no code needed here)
        ; A897 MUL  (no code needed here)
        lda  #$FF                            ; C3C1 A9 FF                A898 LDA #$FF
        jsr  sn2_write                       ; C3C3 20 B6 E8             A89A STA IO_SN2_DATA
        ; A89D STA IO_SN2_STROBE  (no code needed here)
        ; A8A0 MUL  (no code needed here)
        ; A8A1 MUL  (no code needed here)
        lda  #$9F                            ; C3C6 A9 9F                A8A2 LDA #$9F
        jsr  sn1_write                       ; C3C8 20 B2 E8             A8A4 STA IO_SN1_DATA
        ; A8A7 STA IO_SN1_STROBE  (no code needed here)
        ; A8AA MUL  (no code needed here)
        ; A8AB MUL  (no code needed here)
        lda  #$BF                            ; C3CB A9 BF                A8AC LDA #$BF
        jsr  sn1_write                       ; C3CD 20 B2 E8             A8AE STA IO_SN1_DATA
        ; A8B1 STA IO_SN1_STROBE  (no code needed here)
        cla                                  ; C3D0 62                   A8B4 CLRA
        rts                                  ; C3D1 60                   A8B5 RTS

; ---- write 16 bit period D to the tone channel of snd_voice (latch byte, then high bits).
; Voices 2,3 = SN2 channels 1,2; voices 4,5 = SN1 channels 0,1; voice 1 handled at A925.
psg_write_period:
        sta  snd_period                      ; C3D2 8D 32 28             A8B6 STD snd_period
        ldx  sB                              ; C3D5 A6 11
        stx  snd_period+1                    ; C3D7 8E 33 28
        lda  snd_voice                       ; C3DA AD 44 28             A8B9 LDA snd_voice   ; voice number -> channel bits of the latch byte
        cmp  #$01                            ; C3DD C9 01                A8BC CMPA #$01
        beq  sfx_write_period                ; C3DF F0 6C                A8BE BEQ sfx_write_period
        cmp  #$04                            ; C3E1 C9 04                A8C0 CMPA #$04   ; voices 4,5 fold back to 1,2
        bcc  period_channel_bits             ; C3E3 90 02                A8C2 BCS period_channel_bits
        sbc  #$03                            ; C3E5 E9 03                A8C4 SBCA #$03
period_channel_bits:
        dec  a                               ; C3E7 3A                   A8C6 DECA
        lsr  a                               ; C3E8 4A                   A8C7 LSRA
        ror  a                               ; C3E9 6A                   A8C8 RORA
        ror  a                               ; C3EA 6A                   A8C9 RORA
        sec                                  ; C3EB 38                   A8CA ORCC #$01
        ror  a                               ; C3EC 6A                   A8CC RORA
        tax                                  ; C3ED AA                   A8CD ANDB #$0F
        lda  sB                              ; C3EE A5 11
        and  #$0F                            ; C3F0 29 0F
        sta  sB                              ; C3F2 85 11
        sax                                  ; C3F4 22
        ldx  sB                              ; C3F5 A6 11                A8CF STB snd_period_lo
        stx  snd_period_lo                   ; C3F7 8E 34 28
        ora  snd_period_lo                   ; C3FA 0D 34 28             A8D2 ORA snd_period_lo
        ; A8D5 NOP  (no code needed here)
        ldx  snd_voice                       ; C3FD AE 44 28             A8D6 LDB snd_voice
        stx  sB                              ; C400 86 11
        ldx  sB                              ; C402 A6 11                A8D9 CMPB #$04
        cpx  #$04                            ; C404 E0 04
        bcs  period_low_to_sn1               ; C406 B0 05                A8DB BCC period_low_to_sn1
        jsr  sn2_write                       ; C408 20 B6 E8             A8DD STA IO_SN2_DATA
        ; A8E0 STA IO_SN2_STROBE  (no code needed here)
        ; A8E3 NOP  (no code needed here)
        ; A8E4 NOP  (no code needed here)
        ; A8E5 NOP  (no code needed here)
        ; A8E6 NOP  (no code needed here)
        bra  period_high_byte                ; C40B 80 03                A8E7 BRA period_high_byte
period_low_to_sn1:
        jsr  sn1_write                       ; C40D 20 B2 E8             A8E9 STA IO_SN1_DATA
        ; A8EC STA IO_SN1_STROBE  (no code needed here)
        ; A8EF NOP  (no code needed here)
        ; A8F0 NOP  (no code needed here)
        ; A8F1 NOP  (no code needed here)
        ; A8F2 NOP  (no code needed here)
period_high_byte:
        ldx  snd_period+1                    ; C410 AE 33 28             A8F3 LDD snd_period   ; second byte = period bits 4..9
        stx  sB                              ; C413 86 11
        lda  snd_period                      ; C415 AD 32 28
        asl  sB                              ; C418 06 11                A8F6 LSLB
        rol  a                               ; C41A 2A                   A8F7 ROLA
        asl  sB                              ; C41B 06 11                A8F8 LSLB
        rol  a                               ; C41D 2A                   A8F9 ROLA
        asl  sB                              ; C41E 06 11                A8FA LSLB
        rol  a                               ; C420 2A                   A8FB ROLA
        asl  sB                              ; C421 06 11                A8FC LSLB
        rol  a                               ; C423 2A                   A8FD ROLA
        sta  snd_period                      ; C424 8D 32 28             A8FE STD snd_period
        ldx  sB                              ; C427 A6 11
        stx  snd_period+1                    ; C429 8E 33 28
        and  #$3F                            ; C42C 29 3F                A901 ANDA #$3F
        ldx  snd_voice                       ; C42E AE 44 28             A903 LDB snd_voice
        stx  sB                              ; C431 86 11
        ldx  sB                              ; C433 A6 11                A906 CMPB #$04
        cpx  #$04                            ; C435 E0 04
        bcs  period_high_to_sn1              ; C437 B0 04                A908 BCC period_high_to_sn1
        jsr  sn2_write                       ; C439 20 B6 E8             A90A STA IO_SN2_DATA
        ; A90D STA IO_SN2_STROBE  (no code needed here)
        ; A910 NOP  (no code needed here)
        ; A911 NOP  (no code needed here)
        ; A912 NOP  (no code needed here)
        ; A913 NOP  (no code needed here)
        rts                                  ; C43C 60                   A914 RTS
period_high_to_sn1:
        jsr  sn1_write                       ; C43D 20 B2 E8             A915 STA IO_SN1_DATA
        ; A918 STA IO_SN1_STROBE  (no code needed here)
        ; A91B NOP  (no code needed here)
        ; A91C NOP  (no code needed here)
        ; A91D NOP  (no code needed here)
        ; A91E NOP  (no code needed here)
        rts                                  ; C440 60                   A91F RTS
sfx_detune_period2:
        tax                                  ; C441 AA                   A920 ADDB snd_period2_b
        lda  sB                              ; C442 A5 11
        clc                                  ; C444 18
        adc  snd_period2_b                   ; C445 6D 36 28
        sta  sB                              ; C448 85 11
        sax                                  ; C44A 22
        bra  sfx_period2_store               ; C44B 80 68                A923 BRA sfx_period2_store

; ---- effect voice pitch: SN2 tone 0 plus SN1 tone 2 as a second oscillator.
; With the noise flag set only SN1 tone 2 is written (it then clocks the noise generator).
sfx_write_period:
        lda  trk_sfx_noise                   ; C44D AD 59 28             A925 LDA trk_sfx_noise   ; test for a noise effect
        beq  snd_C455                        ; C450 F0 03                A928 LBNE sfx_write_noise_clock
        jmp  sfx_write_noise_clock           ; C452 4C 26 C5
snd_C455:
        lda  #$80                            ; C455 A9 80                A92C LDA #$80
        tax                                  ; C457 AA                   A92E ANDB #$0F
        lda  sB                              ; C458 A5 11
        and  #$0F                            ; C45A 29 0F
        sta  sB                              ; C45C 85 11
        sax                                  ; C45E 22
        ldx  sB                              ; C45F A6 11                A930 STB snd_period_lo
        stx  snd_period_lo                   ; C461 8E 34 28
        ora  snd_period_lo                   ; C464 0D 34 28             A933 ORA snd_period_lo
        jsr  sn2_write                       ; C467 20 B6 E8             A936 STA IO_SN2_DATA
        ; A939 STA IO_SN2_STROBE  (no code needed here)
        ; A93C NOP  (no code needed here)
        ; A93D NOP  (no code needed here)
        ; A93E NOP  (no code needed here)
        ; A93F NOP  (no code needed here)
        ldy  #91                             ; C46A A0 5B                A940 LDA <<$0B,X   ; test for a separate pitch table of the second oscillator
        lda  (sRX),y                         ; C46C B1 12
        beq  sfx_period2_same                ; C46E F0 5F                A942 BEQ sfx_period2_same
        ldx  snd_byte                        ; C470 AE F8 28             A944 LDB snd_byte
        stx  sB                              ; C473 86 11
        lda  sB                              ; C475 A5 11                A947 ANDB #$1F
        and  #$1F                            ; C477 29 1F
        sta  sB                              ; C479 85 11
        dec  sB                              ; C47B C6 11                A949 DECB
        asl  sB                              ; C47D 06 11                A94A LSLB
        ldy  #92                             ; C47F A0 5C                A94B LDU <<$0B,X
        lda  (sRX),y                         ; C481 B1 12
        sec                                  ; C483 38
        sbc  #80                             ; C484 E9 50
        sta  sRU                             ; C486 85 16
        dey                                  ; C488 88
        lda  (sRX),y                         ; C489 B1 12
        sbc  #0                              ; C48B E9 00
        sta  sRU+1                           ; C48D 85 17
        tax                                  ; C48F AA                   A94D LDD B,U
        lda  sB                              ; C490 A5 11
        clc                                  ; C492 18
        adc  #81                             ; C493 69 51
        tay                                  ; C495 A8
        txa                                  ; C496 8A
        lda  (sRU),y                         ; C497 B1 16
        sta  sB                              ; C499 85 11
        dey                                  ; C49B 88
        lda  (sRU),y                         ; C49C B1 16
        sta  snd_period2                     ; C49E 8D 35 28             A94F STD snd_period2
        ldx  sB                              ; C4A1 A6 11
        stx  snd_period2+1                   ; C4A3 8E 36 28
        ldy  #89                             ; C4A6 A0 59                A952 LDB <<9,X   ; add the track detune to the low byte (no carry)
        tax                                  ; C4A8 AA
        lda  (sRX),y                         ; C4A9 B1 12
        sta  sB                              ; C4AB 85 11
        sax                                  ; C4AD 22
        bne  sfx_detune_period2              ; C4AE D0 91                A954 BNE sfx_detune_period2
        ldx  snd_period2_b                   ; C4B0 AE 36 28             A956 LDB snd_period2_b
        stx  sB                              ; C4B3 86 11
sfx_period2_store:
        sta  snd_period2                     ; C4B5 8D 35 28             A959 STD snd_period2
        ldx  sB                              ; C4B8 A6 11
        stx  snd_period2+1                   ; C4BA 8E 36 28
        lda  sB                              ; C4BD A5 11                A95C ANDB #$0F
        and  #$0F                            ; C4BF 29 0F
        sta  sB                              ; C4C1 85 11
        ldx  sB                              ; C4C3 A6 11                A95E STB snd_period2_lo
        stx  snd_period2_lo                  ; C4C5 8E 37 28
        lda  #$C0                            ; C4C8 A9 C0                A961 LDA #$C0
        ora  snd_period2_lo                  ; C4CA 0D 37 28             A963 ORA snd_period2_lo
        bra  sfx_period2_write_low           ; C4CD 80 05                A966 BRA sfx_period2_write_low
sfx_period2_same:
        lda  #$C0                            ; C4CF A9 C0                A968 LDA #$C0   ; no second table: same period value on SN1 tone 2 (one octave lower, slower chip clock)
        ora  snd_period_lo                   ; C4D1 0D 34 28             A96A ORA snd_period_lo
sfx_period2_write_low:
        jsr  sn1_write                       ; C4D4 20 B2 E8             A96D STA IO_SN1_DATA
        ; A970 STA IO_SN1_STROBE  (no code needed here)
        ; A973 NOP  (no code needed here)
        ; A974 NOP  (no code needed here)
        ; A975 NOP  (no code needed here)
        ; A976 NOP  (no code needed here)
        ldx  snd_period+1                    ; C4D7 AE 33 28             A977 LDD snd_period
        stx  sB                              ; C4DA 86 11
        lda  snd_period                      ; C4DC AD 32 28
        asl  sB                              ; C4DF 06 11                A97A LSLB
        rol  a                               ; C4E1 2A                   A97B ROLA
        asl  sB                              ; C4E2 06 11                A97C LSLB
        rol  a                               ; C4E4 2A                   A97D ROLA
        asl  sB                              ; C4E5 06 11                A97E LSLB
        rol  a                               ; C4E7 2A                   A97F ROLA
        asl  sB                              ; C4E8 06 11                A980 LSLB
        rol  a                               ; C4EA 2A                   A981 ROLA
        sta  snd_period                      ; C4EB 8D 32 28             A982 STD snd_period
        ldx  sB                              ; C4EE A6 11
        stx  snd_period+1                    ; C4F0 8E 33 28
        and  #$3F                            ; C4F3 29 3F                A985 ANDA #$3F
        jsr  sn2_write                       ; C4F5 20 B6 E8             A987 STA IO_SN2_DATA
        ; A98A STA IO_SN2_STROBE  (no code needed here)
        ; A98D NOP  (no code needed here)
        ; A98E NOP  (no code needed here)
        ; A98F NOP  (no code needed here)
        ; A990 NOP  (no code needed here)
        sta  sB                              ; C4F8 85 11                A991 TFR A,B
        ldy  #91                             ; C4FA A0 5B                A993 LDA <<$0B,X
        lda  (sRX),y                         ; C4FC B1 12
        beq  sfx_period2_high_same           ; C4FE F0 20                A995 BEQ sfx_period2_high_same
        ldx  snd_period2+1                   ; C500 AE 36 28             A997 LDD snd_period2
        stx  sB                              ; C503 86 11
        lda  snd_period2                     ; C505 AD 35 28
        asl  sB                              ; C508 06 11                A99A LSLB
        rol  a                               ; C50A 2A                   A99B ROLA
        asl  sB                              ; C50B 06 11                A99C LSLB
        rol  a                               ; C50D 2A                   A99D ROLA
        asl  sB                              ; C50E 06 11                A99E LSLB
        rol  a                               ; C510 2A                   A99F ROLA
        asl  sB                              ; C511 06 11                A9A0 LSLB
        rol  a                               ; C513 2A                   A9A1 ROLA
        sta  snd_period2                     ; C514 8D 35 28             A9A2 STD snd_period2
        ldx  sB                              ; C517 A6 11
        stx  snd_period2+1                   ; C519 8E 36 28
        and  #$3F                            ; C51C 29 3F                A9A5 ANDA #$3F
        bra  sfx_period2_high_write          ; C51E 80 02                A9A7 BRA sfx_period2_high_write
sfx_period2_high_same:
        lda  sB                              ; C520 A5 11                A9A9 TFR B,A
sfx_period2_high_write:
        jsr  sn1_write                       ; C522 20 B2 E8             A9AB STA IO_SN1_DATA
        ; A9AE STA IO_SN1_STROBE  (no code needed here)
        ; A9B1 NOP  (no code needed here)
        ; A9B2 NOP  (no code needed here)
        ; A9B3 NOP  (no code needed here)
        ; A9B4 NOP  (no code needed here)
        rts                                  ; C525 60                   A9B5 RTS
sfx_write_noise_clock:
        lda  #$C0                            ; C526 A9 C0                A9B6 LDA #$C0
        tax                                  ; C528 AA                   A9B8 ANDB #$0F
        lda  sB                              ; C529 A5 11
        and  #$0F                            ; C52B 29 0F
        sta  sB                              ; C52D 85 11
        sax                                  ; C52F 22
        ldx  sB                              ; C530 A6 11                A9BA STB snd_period_lo
        stx  snd_period_lo                   ; C532 8E 34 28
        ora  snd_period_lo                   ; C535 0D 34 28             A9BD ORA snd_period_lo
        jsr  sn1_write                       ; C538 20 B2 E8             A9C0 STA IO_SN1_DATA
        ; A9C3 STA IO_SN1_STROBE  (no code needed here)
        ; A9C6 MUL  (no code needed here)
        ; A9C7 MUL  (no code needed here)
        ; A9C8 MUL  (no code needed here)
        ; A9C9 MUL  (no code needed here)
        ldx  snd_period+1                    ; C53B AE 33 28             A9CA LDD snd_period
        stx  sB                              ; C53E 86 11
        lda  snd_period                      ; C540 AD 32 28
        asl  sB                              ; C543 06 11                A9CD LSLB
        rol  a                               ; C545 2A                   A9CE ROLA
        asl  sB                              ; C546 06 11                A9CF LSLB
        rol  a                               ; C548 2A                   A9D0 ROLA
        asl  sB                              ; C549 06 11                A9D1 LSLB
        rol  a                               ; C54B 2A                   A9D2 ROLA
        asl  sB                              ; C54C 06 11                A9D3 LSLB
        rol  a                               ; C54E 2A                   A9D4 ROLA
        sta  snd_period                      ; C54F 8D 32 28             A9D5 STD snd_period
        ldx  sB                              ; C552 A6 11
        stx  snd_period+1                    ; C554 8E 33 28
        and  #$3F                            ; C557 29 3F                A9D8 ANDA #$3F
        jsr  sn1_write                       ; C559 20 B2 E8             A9DA STA IO_SN1_DATA
        ; A9DD STA IO_SN1_STROBE  (no code needed here)
        rts                                  ; C55C 60                   A9E0 RTS

; ---- effect voice volume when it is a noise effect: SN1 noise attenuation. B = level 0..15.
psg_volume_noise:
        lda  #$F0                            ; C55D A9 F0                A9E1 LDA #$F0
        ldx  #<(volume_to_atten-80)          ; C55F A2 52                A9E3 LDU #volume_to_atten
        stx  sRU                             ; C561 86 16
        ldx  #>(volume_to_atten-80)          ; C563 A2 DC
        stx  sRU+1                           ; C565 86 17
        tax                                  ; C567 AA                   A9E6 ANDB #$0F
        lda  sB                              ; C568 A5 11
        and  #$0F                            ; C56A 29 0F
        sta  sB                              ; C56C 85 11
        sax                                  ; C56E 22
        tax                                  ; C56F AA                   A9E8 LDB B,U
        lda  sB                              ; C570 A5 11
        clc                                  ; C572 18
        adc  #80                             ; C573 69 50
        tay                                  ; C575 A8
        txa                                  ; C576 8A
        tax                                  ; C577 AA
        lda  (sRU),y                         ; C578 B1 16
        sta  sB                              ; C57A 85 11
        sax                                  ; C57C 22
        ldx  sB                              ; C57D A6 11                A9EA STB snd_att_nibble
        stx  snd_att_nibble                  ; C57F 8E 47 28
        ora  snd_att_nibble                  ; C582 0D 47 28             A9ED ORA snd_att_nibble
        jsr  sn1_write                       ; C585 20 B2 E8             A9F0 STA IO_SN1_DATA
        ; A9F3 STA IO_SN1_STROBE  (no code needed here)
        rts                                  ; C588 60                   A9F6 RTS

; ---- effect voice volume: SN2 tone 0 and SN1 tone 2 (or noise, see A9E1). B = level 0..15.
psg_volume_sfx:
        lda  trk_sfx_noise                   ; C589 AD 59 28             A9F7 LDA trk_sfx_noise
        bne  psg_volume_noise                ; C58C D0 CF                A9FA BNE psg_volume_noise
        lda  #$90                            ; C58E A9 90                A9FC LDA #$90
        ldx  #<(volume_to_atten-80)          ; C590 A2 52                A9FE LDU #volume_to_atten
        stx  sRU                             ; C592 86 16
        ldx  #>(volume_to_atten-80)          ; C594 A2 DC
        stx  sRU+1                           ; C596 86 17
        tax                                  ; C598 AA                   AA01 ANDB #$0F
        lda  sB                              ; C599 A5 11
        and  #$0F                            ; C59B 29 0F
        sta  sB                              ; C59D 85 11
        sax                                  ; C59F 22
        tax                                  ; C5A0 AA                   AA03 LDB B,U
        lda  sB                              ; C5A1 A5 11
        clc                                  ; C5A3 18
        adc  #80                             ; C5A4 69 50
        tay                                  ; C5A6 A8
        txa                                  ; C5A7 8A
        tax                                  ; C5A8 AA
        lda  (sRU),y                         ; C5A9 B1 16
        sta  sB                              ; C5AB 85 11
        sax                                  ; C5AD 22
        ldx  sB                              ; C5AE A6 11                AA05 STB snd_att_nibble
        stx  snd_att_nibble                  ; C5B0 8E 47 28
        ora  snd_att_nibble                  ; C5B3 0D 47 28             AA08 ORA snd_att_nibble
        jsr  sn2_write                       ; C5B6 20 B6 E8             AA0B STA IO_SN2_DATA
        ; AA0E STA IO_SN2_STROBE  (no code needed here)
        ; AA11 NOP  (no code needed here)
        ; AA12 NOP  (no code needed here)
        ; AA13 NOP  (no code needed here)
        ; AA14 NOP  (no code needed here)
        lda  #$D0                            ; C5B9 A9 D0                AA15 LDA #$D0
        ora  snd_att_nibble                  ; C5BB 0D 47 28             AA17 ORA snd_att_nibble
        jsr  sn1_write                       ; C5BE 20 B2 E8             AA1A STA IO_SN1_DATA
        ; AA1D STA IO_SN1_STROBE  (no code needed here)
        ; AA20 NOP  (no code needed here)
        ; AA21 NOP  (no code needed here)
        ; AA22 NOP  (no code needed here)
        ; AA23 NOP  (no code needed here)
        rts                                  ; C5C1 60                   AA24 RTS

; ---- set the volume of snd_voice. B = level, 0 = silent, 15 = loudest.
psg_set_volume:
        lda  snd_voice                       ; C5C2 AD 44 28             AA25 LDA snd_voice
        dec  a                               ; C5C5 3A                   AA28 DECA
        beq  psg_volume_sfx                  ; C5C6 F0 C1                AA29 BEQ psg_volume_sfx
        cmp  #$03                            ; C5C8 C9 03                AA2B CMPA #$03
        bcc  volume_channel_bits             ; C5CA 90 02                AA2D BCS volume_channel_bits   ; voices 4,5 fold back to SN1 channels 0,1
        sbc  #$03                            ; C5CC E9 03                AA2F SBCA #$03
volume_channel_bits:
        lsr  a                               ; C5CE 4A                   AA31 LSRA
        ror  a                               ; C5CF 6A                   AA32 RORA
        ror  a                               ; C5D0 6A                   AA33 RORA
        ror  a                               ; C5D1 6A                   AA34 RORA
        ldx  #<(volume_to_atten-80)          ; C5D2 A2 52                AA35 LDU #volume_to_atten   ; level -> attenuation
        stx  sRU                             ; C5D4 86 16
        ldx  #>(volume_to_atten-80)          ; C5D6 A2 DC
        stx  sRU+1                           ; C5D8 86 17
        tax                                  ; C5DA AA                   AA38 ANDB #$0F
        lda  sB                              ; C5DB A5 11
        and  #$0F                            ; C5DD 29 0F
        sta  sB                              ; C5DF 85 11
        sax                                  ; C5E1 22
        tax                                  ; C5E2 AA                   AA3A LDB B,U
        lda  sB                              ; C5E3 A5 11
        clc                                  ; C5E5 18
        adc  #80                             ; C5E6 69 50
        tay                                  ; C5E8 A8
        txa                                  ; C5E9 8A
        tax                                  ; C5EA AA
        lda  (sRU),y                         ; C5EB B1 16
        sta  sB                              ; C5ED 85 11
        sax                                  ; C5EF 22
        ldx  sB                              ; C5F0 A6 11                AA3C STB snd_att_nibble
        stx  snd_att_nibble                  ; C5F2 8E 47 28
        ora  snd_att_nibble                  ; C5F5 0D 47 28             AA3F ORA snd_att_nibble
        ; AA42 NOP  (no code needed here)
        ldx  snd_voice                       ; C5F8 AE 44 28             AA43 LDB snd_voice
        stx  sB                              ; C5FB 86 11
        ldx  sB                              ; C5FD A6 11                AA46 CMPB #$04
        cpx  #$04                            ; C5FF E0 04
        bcs  volume_to_sn1                   ; C601 B0 04                AA48 BCC volume_to_sn1
        jsr  sn2_write                       ; C603 20 B6 E8             AA4A STA IO_SN2_DATA
        ; AA4D STA IO_SN2_STROBE  (no code needed here)
        ; AA50 NOP  (no code needed here)
        ; AA51 NOP  (no code needed here)
        ; AA52 NOP  (no code needed here)
        ; AA53 NOP  (no code needed here)
        rts                                  ; C606 60                   AA54 RTS
volume_to_sn1:
        jsr  sn1_write                       ; C607 20 B2 E8             AA55 STA IO_SN1_DATA
        ; AA58 STA IO_SN1_STROBE  (no code needed here)
        ; AA5B NOP  (no code needed here)
        ; AA5C NOP  (no code needed here)
        ; AA5D NOP  (no code needed here)
        ; AA5E NOP  (no code needed here)
psg_write_return:
        rts                                  ; C60A 60                   AA5F RTS

; ---- one NMI tick of the track record at X.
; Stream byte: bits 7..5 = length code (note lasts 2^(code-1) units), bits 4..0 = pitch 1..30,
; 0 = rest, $1F = command selected by the top 3 bits (table AB04).
; Exceptions: $10 = noise control, other values below $1F = set volume.
; The effect track ignores the length code and reads one item per tempo period.
track_tick:
        ldy  #81                             ; C60B A0 51                AA70 DEC <<1,X   ; tempo prescaler
        lda  (sRX),y                         ; C60D B1 12
        dec  a                               ; C60F 3A
        sta  (sRX),y                         ; C610 91 12
        bne  psg_write_return                ; C612 D0 F6                AA72 BNE psg_write_return
        ldy  #90                             ; C614 A0 5A                AA74 LDA <<$0A,X
        lda  (sRX),y                         ; C616 B1 12
        ldy  #81                             ; C618 A0 51                AA76 STA <<1,X
        sta  (sRX),y                         ; C61A 91 12
        lda  snd_music_mode                  ; C61C AD FA 28             AA78 LDA snd_music_mode   ; envelope only for music
        beq  track_fetch                     ; C61F F0 39                AA7B BEQ track_fetch
        ldy  #88                             ; C621 A0 58                AA7D LDA <<8,X   ; mode 1 = no decay, 2 = decay every unit, other = every second unit
        lda  (sRX),y                         ; C623 B1 12
        cmp  #$01                            ; C625 C9 01                AA7F CMPA #$01
        beq  track_count_note                ; C627 F0 28                AA81 BEQ track_count_note
        cmp  #$02                            ; C629 C9 02                AA83 CMPA #$02
        beq  envelope_decay                  ; C62B F0 0A                AA85 BEQ envelope_decay
        lda  #$01                            ; C62D A9 01                AA87 LDA #$01
        ldy  #80                             ; C62F A0 50                AA89 BITA ,X
        tax                                  ; C631 AA
        and  (sRX),y                         ; C632 31 12
        sax                                  ; C634 22
        bne  track_count_note                ; C635 D0 1A                AA8B BNE track_count_note
envelope_decay:
        ldy  #87                             ; C637 A0 57                AA8D DEC <<7,X
        lda  (sRX),y                         ; C639 B1 12
        dec  a                               ; C63B 3A
        sta  (sRX),y                         ; C63C 91 12
        bpl  envelope_apply                  ; C63E 10 08                AA8F BPL envelope_apply
        stz  sB                              ; C640 64 11                AA91 LDB #$00
        ldy  #87                             ; C642 A0 57                AA93 STB <<7,X
        lda  sB                              ; C644 A5 11
        sta  (sRX),y                         ; C646 91 12
envelope_apply:
        ldy  #87                             ; C648 A0 57                AA95 LDB <<7,X
        lda  (sRX),y                         ; C64A B1 12
        sta  sB                              ; C64C 85 11
        jsr  psg_set_volume                  ; C64E 20 C2 C5             AA97 JSR psg_set_volume
track_count_note:
        ldy  #80                             ; C651 A0 50                AA9A DEC ,X   ; return while the note is still sounding
        lda  (sRX),y                         ; C653 B1 12
        dec  a                               ; C655 3A
        sta  (sRX),y                         ; C656 91 12
        bne  psg_write_return                ; C658 D0 B0                AA9C BNE psg_write_return
track_fetch:
        ldy  #83                             ; C65A A0 53                AA9E LDA [<2,X]
        lda  (sRX),y                         ; C65C B1 12
        sta  sP                              ; C65E 85 18
        dey                                  ; C660 88
        lda  (sRX),y                         ; C661 B1 12
        sta  sP+1                            ; C663 85 19
        lda  (sP)                            ; C665 B2 18
        sta  snd_byte                        ; C667 8D F8 28             AAA1 STA snd_byte
        and  #$1F                            ; C66A 29 1F                AAA4 ANDA #$1F
        bne  snd_C671                        ; C66C D0 03                AAA6 LBEQ track_rest   ; rest
        jmp  track_rest                      ; C66E 4C F1 C8
snd_C671:
        cmp  #$1F                            ; C671 C9 1F                AAAA CMPA #$1F
        beq  track_command                   ; C673 F0 5D                AAAC BEQ track_command   ; command byte
        lda  snd_byte                        ; C675 AD F8 28             AAAE LDA snd_byte
        cmp  #$10                            ; C678 C9 10                AAB1 CMPA #$10   ; noise control
        beq  cmd_noise_control               ; C67A F0 0E                AAB3 BEQ cmd_noise_control
        cmp  #$1F                            ; C67C C9 1F                AAB5 CMPA #$1F   ; length code 0: volume
        bcc  cmd_volume_byte                 ; C67E 90 03                AAB7 BCS cmd_volume_byte
        jmp  track_note                      ; C680 4C 17 C9             AAB9 JMP track_note
cmd_volume_byte:
        ldy  #86                             ; C683 A0 56                AABC STA <<6,X
        sta  (sRX),y                         ; C685 91 12
        jmp  track_next_item                 ; C687 4C 48 C7             AABE BRA track_next_item
cmd_noise_control:
        ldy  #93                             ; C68A A0 5D                AAC0 STA <<$0D,X   ; next byte = SN noise register value, or 0 to switch noise off
        sta  (sRX),y                         ; C68C 91 12
        ldx  #<($0001)                       ; C68E A2 01                AAC2 LDD #$0001
        stx  sB                              ; C690 86 11
        lda  #>($0001)                       ; C692 A9 00
        ldy  #83                             ; C694 A0 53                AAC5 ADDD <<2,X
        tax                                  ; C696 AA
        clc                                  ; C697 18
        lda  sB                              ; C698 A5 11
        adc  (sRX),y                         ; C69A 71 12
        sta  sB                              ; C69C 85 11
        txa                                  ; C69E 8A
        dey                                  ; C69F 88
        adc  (sRX),y                         ; C6A0 71 12
        ldy  #82                             ; C6A2 A0 52                AAC7 STD <<2,X
        sta  (sRX),y                         ; C6A4 91 12
        iny                                  ; C6A6 C8
        lda  sB                              ; C6A7 A5 11
        sta  (sRX),y                         ; C6A9 91 12
        ldy  #83                             ; C6AB A0 53                AAC9 LDA [<2,X]
        lda  (sRX),y                         ; C6AD B1 12
        sta  sP                              ; C6AF 85 18
        dey                                  ; C6B1 88
        lda  (sRX),y                         ; C6B2 B1 12
        sta  sP+1                            ; C6B4 85 19
        lda  (sP)                            ; C6B6 B2 18
        beq  cmd_noise_off                   ; C6B8 F0 0B                AACC BEQ cmd_noise_off
        jsr  sn1_write                       ; C6BA 20 B2 E8             AACE STA IO_SN1_DATA
        ; AAD1 STA IO_SN1_STROBE  (no code needed here)
        ; AAD4 MUL  (no code needed here)
        ; AAD5 MUL  (no code needed here)
        ; AAD6 MUL  (no code needed here)
        lda  #$DF                            ; C6BD A9 DF                AAD7 LDA #$DF   ; SN1 tone 2 is muted while it clocks the noise
        jsr  sn1_write                       ; C6BF 20 B2 E8             AAD9 STA IO_SN1_DATA
        ; AADC STA IO_SN1_STROBE  (no code needed here)
        jmp  track_next_item                 ; C6C2 4C 48 C7             AADF BRA track_next_item
cmd_noise_off:
        lda  #$00                            ; C6C5 A9 00                AAE1 LDA #$00
        ldy  #93                             ; C6C7 A0 5D                AAE3 STA <<$0D,X
        sta  (sRX),y                         ; C6C9 91 12
        lda  #$FF                            ; C6CB A9 FF                AAE5 LDA #$FF
        jsr  sn1_write                       ; C6CD 20 B2 E8             AAE7 STA IO_SN1_DATA
        ; AAEA STA IO_SN1_STROBE  (no code needed here)
        bra  track_next_item                 ; C6D0 80 76                AAED BRA track_next_item
track_command:
        ldx  #<($0001)                       ; C6D2 A2 01                AAEF LDD #$0001   ; command index = top three bits
        stx  sB                              ; C6D4 86 11
        lda  #>($0001)                       ; C6D6 A9 00
        ldy  #83                             ; C6D8 A0 53                AAF2 ADDD <<2,X
        tax                                  ; C6DA AA
        clc                                  ; C6DB 18
        lda  sB                              ; C6DC A5 11
        adc  (sRX),y                         ; C6DE 71 12
        sta  sB                              ; C6E0 85 11
        txa                                  ; C6E2 8A
        dey                                  ; C6E3 88
        adc  (sRX),y                         ; C6E4 71 12
        ldy  #82                             ; C6E6 A0 52                AAF4 STD <<2,X
        sta  (sRX),y                         ; C6E8 91 12
        iny                                  ; C6EA C8
        lda  sB                              ; C6EB A5 11
        sta  (sRX),y                         ; C6ED 91 12
        ldx  snd_byte                        ; C6EF AE F8 28             AAF6 LDB snd_byte
        stx  sB                              ; C6F2 86 11
        lda  sB                              ; C6F4 A5 11                AAF9 ANDB #$E0
        and  #$E0                            ; C6F6 29 E0
        sta  sB                              ; C6F8 85 11
        lsr  sB                              ; C6FA 46 11                AAFB LSRB
        lsr  sB                              ; C6FC 46 11                AAFC LSRB
        lsr  sB                              ; C6FE 46 11                AAFD LSRB
        lsr  sB                              ; C700 46 11                AAFE LSRB
        ldx  #<(snd_cmd_table-80)            ; C702 A2 62                AAFF LDU #snd_cmd_table
        stx  sRU                             ; C704 86 16
        ldx  #>(snd_cmd_table-80)            ; C706 A2 DC
        stx  sRU+1                           ; C708 86 17
        lda  sB                              ; C70A A5 11                AB02 JMP [B,U]
        clc                                  ; C70C 18
        adc  #80                             ; C70D 69 50
        tay                                  ; C70F A8
        lda  (sRU),y                         ; C710 B1 16
        sta  sJ+1                            ; C712 85 1D
        iny                                  ; C714 C8
        lda  (sRU),y                         ; C715 B1 16
        sta  sJ                              ; C717 85 1C
        jmp  (sJ+$2000)                      ; C719 6C 1C 20

; ---- command $1F nn: track pitch table = pitch_table_ptrs[nn] (transposition)
sndcmd_set_pitch_table:
        ldy  #83                             ; C71C A0 53                AB14 LDA [<2,X]
        lda  (sRX),y                         ; C71E B1 12
        sta  sP                              ; C720 85 18
        dey                                  ; C722 88
        lda  (sRX),y                         ; C723 B1 12
        sta  sP+1                            ; C725 85 19
        lda  (sP)                            ; C727 B2 18
        asl  a                               ; C729 0A                   AB17 LSLA
        ldx  #<(pitch_table_ptrs-80)         ; C72A A2 72                AB18 LDU #pitch_table_ptrs
        stx  sRU                             ; C72C 86 16
        ldx  #>(pitch_table_ptrs-80)         ; C72E A2 DC
        stx  sRU+1                           ; C730 86 17
        tax                                  ; C732 AA                   AB1B LDD A,U
        clc                                  ; C733 18
        adc  #81                             ; C734 69 51
        tay                                  ; C736 A8
        txa                                  ; C737 8A
        lda  (sRU),y                         ; C738 B1 16
        sta  sB                              ; C73A 85 11
        dey                                  ; C73C 88
        lda  (sRU),y                         ; C73D B1 16
        ldy  #84                             ; C73F A0 54                AB1D STD <<4,X
        sta  (sRX),y                         ; C741 91 12
        iny                                  ; C743 C8
        lda  sB                              ; C744 A5 11
        sta  (sRX),y                         ; C746 91 12
track_next_item:
        ldx  #<($0001)                       ; C748 A2 01                AB1F LDD #$0001
        stx  sB                              ; C74A 86 11
        lda  #>($0001)                       ; C74C A9 00
        ldy  #83                             ; C74E A0 53                AB22 ADDD <<2,X
        tax                                  ; C750 AA
        clc                                  ; C751 18
        lda  sB                              ; C752 A5 11
        adc  (sRX),y                         ; C754 71 12
        sta  sB                              ; C756 85 11
        txa                                  ; C758 8A
        dey                                  ; C759 88
        adc  (sRX),y                         ; C75A 71 12
        ldy  #82                             ; C75C A0 52                AB24 STD <<2,X
        sta  (sRX),y                         ; C75E 91 12
        iny                                  ; C760 C8
        lda  sB                              ; C761 A5 11
        sta  (sRX),y                         ; C763 91 12
        jmp  track_fetch                     ; C765 4C 5A C6             AB26 JMP track_fetch

; ---- command $3F nn: NMIs per time unit; also mutes SN2 tone 0 (noise track) or SN1 noise
sndcmd_set_tempo:
        ldy  #83                             ; C768 A0 53                AB29 LDA [<2,X]
        lda  (sRX),y                         ; C76A B1 12
        sta  sP                              ; C76C 85 18
        dey                                  ; C76E 88
        lda  (sRX),y                         ; C76F B1 12
        sta  sP+1                            ; C771 85 19
        lda  (sP)                            ; C773 B2 18
        ldy  #90                             ; C775 A0 5A                AB2C STA <<$0A,X
        sta  (sRX),y                         ; C777 91 12
        ldy  #81                             ; C779 A0 51                AB2E STA <<1,X
        sta  (sRX),y                         ; C77B 91 12
        ldy  #93                             ; C77D A0 5D                AB30 LDA <<$0D,X
        lda  (sRX),y                         ; C77F B1 12
        beq  tempo_mute_noise                ; C781 F0 07                AB32 BEQ tempo_mute_noise
        lda  #$9F                            ; C783 A9 9F                AB34 LDA #$9F
        jsr  sn2_write                       ; C785 20 B6 E8             AB36 STA IO_SN2_DATA
        ; AB39 STA IO_SN2_STROBE  (no code needed here)
        bra  track_next_item                 ; C788 80 BE                AB3C BRA track_next_item
tempo_mute_noise:
        lda  #$FF                            ; C78A A9 FF                AB3E LDA #$FF
        jsr  sn1_write                       ; C78C 20 B2 E8             AB40 STA IO_SN1_DATA
        ; AB43 STA IO_SN1_STROBE  (no code needed here)
        bra  track_next_item                 ; C78F 80 B7                AB46 BRA track_next_item

; ---- command $7F nn: envelope mode
sndcmd_set_envelope:
        ldy  #83                             ; C791 A0 53                AB48 LDA [<2,X]
        lda  (sRX),y                         ; C793 B1 12
        sta  sP                              ; C795 85 18
        dey                                  ; C797 88
        lda  (sRX),y                         ; C798 B1 12
        sta  sP+1                            ; C79A 85 19
        lda  (sP)                            ; C79C B2 18
        ldy  #88                             ; C79E A0 58                AB4B STA <<8,X
        sta  (sRX),y                         ; C7A0 91 12
        bra  track_next_item                 ; C7A2 80 A4                AB4D BRA track_next_item

; ---- command $9F nn: detune added to the low byte of each period
sndcmd_set_detune:
        ldy  #83                             ; C7A4 A0 53                AB4F LDA [<2,X]
        lda  (sRX),y                         ; C7A6 B1 12
        sta  sP                              ; C7A8 85 18
        dey                                  ; C7AA 88
        lda  (sRX),y                         ; C7AB B1 12
        sta  sP+1                            ; C7AD 85 19
        lda  (sP)                            ; C7AF B2 18
        ldy  #89                             ; C7B1 A0 59                AB52 STA <<9,X
        sta  (sRX),y                         ; C7B3 91 12
        bra  track_next_item                 ; C7B5 80 91                AB54 BRA track_next_item

; ---- command $5F nn: volume (level 0..15)
sndcmd_set_volume:
        ldy  #83                             ; C7B7 A0 53                AB56 LDA [<2,X]
        lda  (sRX),y                         ; C7B9 B1 12
        sta  sP                              ; C7BB 85 18
        dey                                  ; C7BD 88
        lda  (sRX),y                         ; C7BE B1 12
        sta  sP+1                            ; C7C0 85 19
        lda  (sP)                            ; C7C2 B2 18
        ldy  #86                             ; C7C4 A0 56                AB59 STA <<6,X
        sta  (sRX),y                         ; C7C6 91 12
        ldy  #87                             ; C7C8 A0 57                AB5B STA <<7,X
        sta  (sRX),y                         ; C7CA 91 12
        jmp  track_next_item                 ; C7CC 4C 48 C7             AB5D BRA track_next_item

; ---- jump to a new stream pointer. No reference found (not in snd_cmd_table): apparently dead.
sndcmd_goto_unused:
        ldy  #83                             ; C7CF A0 53                AB5F LDD [<2,X]
        lda  (sRX),y                         ; C7D1 B1 12
        sta  sP                              ; C7D3 85 18
        dey                                  ; C7D5 88
        lda  (sRX),y                         ; C7D6 B1 12
        sta  sP+1                            ; C7D8 85 19
        ldy  #1                              ; C7DA A0 01
        lda  (sP),y                          ; C7DC B1 18
        sta  sB                              ; C7DE 85 11
        lda  (sP)                            ; C7E0 B2 18
        ldy  #82                             ; C7E2 A0 52                AB62 STD <<2,X
        sta  (sRX),y                         ; C7E4 91 12
        iny                                  ; C7E6 C8
        lda  sB                              ; C7E7 A5 11
        sta  (sRX),y                         ; C7E9 91 12
        jmp  track_fetch                     ; C7EB 4C 5A C6             AB64 JMP track_fetch

; ---- command $BF op: op $20 aaaa = call, $30 = return (one level),
; other op = repeat count, followed by target: jump back that many times; 0 = jump forever.
sndcmd_flow:
        ldy  #83                             ; C7EE A0 53                AB67 LDU <<2,X
        lda  (sRX),y                         ; C7F0 B1 12
        sec                                  ; C7F2 38
        sbc  #80                             ; C7F3 E9 50
        sta  sRU                             ; C7F5 85 16
        dey                                  ; C7F7 88
        lda  (sRX),y                         ; C7F8 B1 12
        sbc  #0                              ; C7FA E9 00
        sta  sRU+1                           ; C7FC 85 17
        ldy  #80                             ; C7FE A0 50                AB69 LDA ,U
        lda  (sRU),y                         ; C800 B1 16
        cmp  #$20                            ; C802 C9 20                AB6B CMPA #$20
        beq  flow_call                       ; C804 F0 5C                AB6D BEQ flow_call   ; call
        cmp  #$30                            ; C806 C9 30                AB6F CMPA #$30
        bne  snd_C80D                        ; C808 D0 03                AB71 BEQ flow_return   ; return
        jmp  flow_return                     ; C80A 4C 9A C8
snd_C80D:
        ldy  #97                             ; C80D A0 61                AB73 LDA <$11,X   ; test for a repeat already running
        lda  (sRX),y                         ; C80F B1 12
        bne  flow_loop_again                 ; C811 D0 10                AB76 BNE flow_loop_again
        ldy  #98                             ; C813 A0 62                AB78 LDA <$12,X
        lda  (sRX),y                         ; C815 B1 12
        bne  flow_loop_done                  ; C817 D0 24                AB7B BNE flow_loop_done
        ldy  #80                             ; C819 A0 50                AB7D LDA ,U   ; count 0: endless loop
        lda  (sRU),y                         ; C81B B1 16
        beq  flow_jump                       ; C81D F0 09                AB7F BEQ flow_jump
        ldy  #98                             ; C81F A0 62                AB81 STA <$12,X
        sta  (sRX),y                         ; C821 91 12
flow_loop_again:
        dec  a                               ; C823 3A                   AB84 DECA
        ldy  #97                             ; C824 A0 61                AB85 STA <$11,X
        sta  (sRX),y                         ; C826 91 12
flow_jump:
        ldy  #82                             ; C828 A0 52                AB88 LDD <<1,U
        lda  (sRU),y                         ; C82A B1 16
        sta  sB                              ; C82C 85 11
        dey                                  ; C82E 88
        lda  (sRU),y                         ; C82F B1 16
        ldy  #82                             ; C831 A0 52                AB8A STD <<2,X
        sta  (sRX),y                         ; C833 91 12
        iny                                  ; C835 C8
        lda  sB                              ; C836 A5 11
        sta  (sRX),y                         ; C838 91 12
        jmp  track_fetch                     ; C83A 4C 5A C6             AB8C JMP track_fetch
flow_loop_done:
        ldy  #98                             ; C83D A0 62                AB8F CLR <$12,X
        cla                                  ; C83F 62
        sta  (sRX),y                         ; C840 91 12
        tax                                  ; C842 AA                   AB92 LEAU <<3,U
        clc                                  ; C843 18
        lda  sRU                             ; C844 A5 16
        adc  #3                              ; C846 69 03
        sta  sRU                             ; C848 85 16
        bcc  snd_C84E                        ; C84A 90 02
        inc  sRU+1                           ; C84C E6 17
snd_C84E:
        txa                                  ; C84E 8A
        ldy  #83                             ; C84F A0 53                AB94 STU <<2,X
        clc                                  ; C851 18
        lda  sRU                             ; C852 A5 16
        adc  #80                             ; C854 69 50
        sta  (sRX),y                         ; C856 91 12
        dey                                  ; C858 88
        lda  sRU+1                           ; C859 A5 17
        adc  #0                              ; C85B 69 00
        sta  (sRX),y                         ; C85D 91 12
        jmp  track_fetch                     ; C85F 4C 5A C6             AB96 JMP track_fetch
flow_call:
        inc  sRU                             ; C862 E6 16                AB99 LEAU <<1,U
        bne  snd_C868                        ; C864 D0 02
        inc  sRU+1                           ; C866 E6 17
snd_C868:
        ldy  #81                             ; C868 A0 51                AB9B LDD ,U++
        lda  (sRU),y                         ; C86A B1 16
        sta  sB                              ; C86C 85 11
        dey                                  ; C86E 88
        lda  (sRU),y                         ; C86F B1 16
        tax                                  ; C871 AA
        clc                                  ; C872 18
        lda  sRU                             ; C873 A5 16
        adc  #2                              ; C875 69 02
        sta  sRU                             ; C877 85 16
        bcc  snd_C87D                        ; C879 90 02
        inc  sRU+1                           ; C87B E6 17
snd_C87D:
        txa                                  ; C87D 8A
        ldy  #82                             ; C87E A0 52                AB9D STD <<2,X
        sta  (sRX),y                         ; C880 91 12
        iny                                  ; C882 C8
        lda  sB                              ; C883 A5 11
        sta  (sRX),y                         ; C885 91 12
        ldy  #100                            ; C887 A0 64                AB9F STU <$13,X
        clc                                  ; C889 18
        lda  sRU                             ; C88A A5 16
        adc  #80                             ; C88C 69 50
        sta  (sRX),y                         ; C88E 91 12
        dey                                  ; C890 88
        lda  sRU+1                           ; C891 A5 17
        adc  #0                              ; C893 69 00
        sta  (sRX),y                         ; C895 91 12
        jmp  track_fetch                     ; C897 4C 5A C6             ABA2 JMP track_fetch
flow_return:
        ldy  #100                            ; C89A A0 64                ABA5 LDD <$13,X
        lda  (sRX),y                         ; C89C B1 12
        sta  sB                              ; C89E 85 11
        dey                                  ; C8A0 88
        lda  (sRX),y                         ; C8A1 B1 12
        ldy  #82                             ; C8A3 A0 52                ABA8 STD <<2,X
        sta  (sRX),y                         ; C8A5 91 12
        iny                                  ; C8A7 C8
        lda  sB                              ; C8A8 A5 11
        sta  (sRX),y                         ; C8AA 91 12
        jmp  track_fetch                     ; C8AC 4C 5A C6             ABAA JMP track_fetch

; ---- command $DF nn: second pitch table of the effect voice (0 = none)
sndcmd_set_pitch_table2:
        ldy  #83                             ; C8AF A0 53                ABAD LDA [<2,X]
        lda  (sRX),y                         ; C8B1 B1 12
        sta  sP                              ; C8B3 85 18
        dey                                  ; C8B5 88
        lda  (sRX),y                         ; C8B6 B1 12
        sta  sP+1                            ; C8B8 85 19
        lda  (sP)                            ; C8BA B2 18
        bne  pitch_table2_lookup             ; C8BC D0 05                ABB0 BNE pitch_table2_lookup
        cla                                  ; C8BE 62                   ABB2 CLRA
        stz  sB                              ; C8BF 64 11                ABB3 CLRB
        bra  pitch_table2_store              ; C8C1 80 16                ABB4 BRA pitch_table2_store
pitch_table2_lookup:
        asl  a                               ; C8C3 0A                   ABB6 LSLA
        ldx  #<(pitch_table_ptrs-80)         ; C8C4 A2 72                ABB7 LDU #pitch_table_ptrs
        stx  sRU                             ; C8C6 86 16
        ldx  #>(pitch_table_ptrs-80)         ; C8C8 A2 DC
        stx  sRU+1                           ; C8CA 86 17
        tax                                  ; C8CC AA                   ABBA LDD A,U
        clc                                  ; C8CD 18
        adc  #81                             ; C8CE 69 51
        tay                                  ; C8D0 A8
        txa                                  ; C8D1 8A
        lda  (sRU),y                         ; C8D2 B1 16
        sta  sB                              ; C8D4 85 11
        dey                                  ; C8D6 88
        lda  (sRU),y                         ; C8D7 B1 16
pitch_table2_store:
        ldy  #91                             ; C8D9 A0 5B                ABBC STD <<$0B,X
        sta  (sRX),y                         ; C8DB 91 12
        iny                                  ; C8DD C8
        lda  sB                              ; C8DE A5 11
        sta  (sRX),y                         ; C8E0 91 12
        jmp  track_next_item                 ; C8E2 4C 48 C7             ABBE JMP track_next_item

; ---- command $FF: end of stream; mute and mark the track ended
sndcmd_end:
        stz  sB                              ; C8E5 64 11                ABC1 CLRB
        jsr  psg_set_volume                  ; C8E7 20 C2 C5             ABC2 JSR psg_set_volume
        lda  #$FF                            ; C8EA A9 FF                ABC5 LDA #$FF   ; $FF in the tick counter = ended
        ldy  #80                             ; C8EC A0 50                ABC7 STA ,X
        sta  (sRX),y                         ; C8EE 91 12
        rts                                  ; C8F0 60                   ABC9 RTS
track_rest:
        jsr  set_note_length                 ; C8F1 20 A7 C9             ABCA JSR set_note_length
        stz  sB                              ; C8F4 64 11                ABCD CLRB
        jsr  psg_set_volume                  ; C8F6 20 C2 C5             ABCE JSR psg_set_volume
        ldx  #<($0001)                       ; C8F9 A2 01                ABD1 LDD #$0001
        stx  sB                              ; C8FB 86 11
        lda  #>($0001)                       ; C8FD A9 00
        ldy  #83                             ; C8FF A0 53                ABD4 ADDD <<2,X
        tax                                  ; C901 AA
        clc                                  ; C902 18
        lda  sB                              ; C903 A5 11
        adc  (sRX),y                         ; C905 71 12
        sta  sB                              ; C907 85 11
        txa                                  ; C909 8A
        dey                                  ; C90A 88
        adc  (sRX),y                         ; C90B 71 12
        ldy  #82                             ; C90D A0 52                ABD6 STD <<2,X
        sta  (sRX),y                         ; C90F 91 12
        iny                                  ; C911 C8
        lda  sB                              ; C912 A5 11
        sta  (sRX),y                         ; C914 91 12
        rts                                  ; C916 60                   ABD8 RTS
track_note:
        lda  snd_music_mode                  ; C917 AD FA 28             ABD9 LDA snd_music_mode
        beq  note_lookup_period              ; C91A F0 03                ABDC BEQ note_lookup_period
        jsr  set_note_length                 ; C91C 20 A7 C9             ABDE BSR set_note_length   ; music notes take a duration from the length code
note_lookup_period:
        ldx  snd_byte                        ; C91F AE F8 28             ABE0 LDB snd_byte
        stx  sB                              ; C922 86 11
        lda  sB                              ; C924 A5 11                ABE3 ANDB #$1F
        and  #$1F                            ; C926 29 1F
        sta  sB                              ; C928 85 11
        dec  sB                              ; C92A C6 11                ABE5 DECB
        asl  sB                              ; C92C 06 11                ABE6 LSLB
        ldy  #85                             ; C92E A0 55                ABE7 LDU <<4,X
        lda  (sRX),y                         ; C930 B1 12
        sec                                  ; C932 38
        sbc  #80                             ; C933 E9 50
        sta  sRU                             ; C935 85 16
        dey                                  ; C937 88
        lda  (sRX),y                         ; C938 B1 12
        sbc  #0                              ; C93A E9 00
        sta  sRU+1                           ; C93C 85 17
        jsr  pitch_null                      ; C93E 20 22 E6             ABE9 LDD B,U   ; period from the track pitch table
        tax                                  ; C941 AA
        lda  sB                              ; C942 A5 11
        clc                                  ; C944 18
        adc  #81                             ; C945 69 51
        tay                                  ; C947 A8
        txa                                  ; C948 8A
        lda  (sRU),y                         ; C949 B1 16
        sta  sB                              ; C94B 85 11
        dey                                  ; C94D 88
        lda  (sRU),y                         ; C94E B1 16
        sta  snd_period                      ; C950 8D 32 28             ABEB STD snd_period
        ldx  sB                              ; C953 A6 11
        stx  snd_period+1                    ; C955 8E 33 28
        lda  snd_music_mode                  ; C958 AD FA 28             ABEE LDA snd_music_mode
        beq  note_write_period               ; C95B F0 0D                ABF1 BEQ note_write_period
        ldy  #89                             ; C95D A0 59                ABF3 LDB <<9,X   ; music: detune
        lda  (sRX),y                         ; C95F B1 12
        sta  sB                              ; C961 85 11
        bne  note_add_detune                 ; C963 D0 38                ABF5 BNE note_add_detune
        ldx  snd_period_b                    ; C965 AE 33 28             ABF7 LDB snd_period_b
        stx  sB                              ; C968 86 11
note_write_period:
        lda  snd_period                      ; C96A AD 32 28             ABFA LDA snd_period
        jsr  psg_write_period                ; C96D 20 D2 C3             ABFD JSR psg_write_period
        ldy  #86                             ; C970 A0 56                AC00 LDB <<6,X   ; restart the envelope
        lda  (sRX),y                         ; C972 B1 12
        sta  sB                              ; C974 85 11
        ldy  #87                             ; C976 A0 57                AC02 STB <<7,X
        lda  sB                              ; C978 A5 11
        sta  (sRX),y                         ; C97A 91 12
        jsr  psg_set_volume                  ; C97C 20 C2 C5             AC04 JSR psg_set_volume
        ldx  #<($0001)                       ; C97F A2 01                AC07 LDD #$0001
        stx  sB                              ; C981 86 11
        lda  #>($0001)                       ; C983 A9 00
        ldy  #83                             ; C985 A0 53                AC0A ADDD <<2,X
        tax                                  ; C987 AA
        clc                                  ; C988 18
        lda  sB                              ; C989 A5 11
        adc  (sRX),y                         ; C98B 71 12
        sta  sB                              ; C98D 85 11
        txa                                  ; C98F 8A
        dey                                  ; C990 88
        adc  (sRX),y                         ; C991 71 12
        ldy  #82                             ; C993 A0 52                AC0C STD <<2,X
        sta  (sRX),y                         ; C995 91 12
        iny                                  ; C997 C8
        lda  sB                              ; C998 A5 11
        sta  (sRX),y                         ; C99A 91 12
        rts                                  ; C99C 60                   AC0E RTS
note_add_detune:
        lda  sB                              ; C99D A5 11                AC0F ADDB snd_period_b
        clc                                  ; C99F 18
        adc  snd_period_b                    ; C9A0 6D 33 28
        sta  sB                              ; C9A3 85 11
        bra  note_write_period               ; C9A5 80 C3                AC12 BRA note_write_period

; ---- ticks = 2^(code-1) from bits 7..5 of snd_byte (code 0 would give 0, i.e. 256 ticks)
set_note_length:
        ldx  #<($01E0)                       ; C9A7 A2 E0                AC14 LDD #$01E0
        stx  sB                              ; C9A9 86 11
        lda  #>($01E0)                       ; C9AB A9 01
        tax                                  ; C9AD AA                   AC17 ANDB snd_byte
        lda  sB                              ; C9AE A5 11
        and  snd_byte                        ; C9B0 2D F8 28
        sta  sB                              ; C9B3 85 11
        sax                                  ; C9B5 22
        lsr  sB                              ; C9B6 46 11                AC1A LSRB
        lsr  sB                              ; C9B8 46 11                AC1B LSRB
        lsr  sB                              ; C9BA 46 11                AC1C LSRB
        lsr  sB                              ; C9BC 46 11                AC1D LSRB
        lsr  sB                              ; C9BE 46 11                AC1E LSRB
        bra  note_length_count               ; C9C0 80 01                AC1F BRA note_length_count
note_length_shift:
        asl  a                               ; C9C2 0A                   AC21 LSLA
note_length_count:
        dec  sB                              ; C9C3 C6 11                AC22 DECB
        bne  note_length_shift               ; C9C5 D0 FB                AC23 BNE note_length_shift
        ldy  #80                             ; C9C7 A0 50                AC25 STA ,X
        sta  (sRX),y                         ; C9C9 91 12
        rts                                  ; C9CB 60                   AC27 RTS
