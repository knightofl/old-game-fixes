; requests - bank 0, always at $E000, starts at $F794
        .segment "KERNEL"

; ---- queue the command string at U only if sound is wanted now:
; service switch on, or demo sounds on (demo_sound_flag), or a credited game running.
snd_request_if_allowed:
        lda  dsw3                            ; F794 AD 2F 2A             AE60 LDA <dsw3
        bit  #$04                            ; F797 89 04                AE62 BITA #$04   ; DSW3 bit 2 = service mode
        bne  snd_request                     ; F799 D0 0A                AE64 BNE snd_request
        ldx  demo_sound_flag                 ; F79B AE 42 2A             AE66 TST <demo_sound_flag   ; demo sounds DIP
        bne  snd_request                     ; F79E D0 05                AE68 BNE snd_request
        ldx  game_active                     ; F7A0 AE 1E 2A             AE6A TST <game_active
        beq  snd_request_skip                ; F7A3 F0 72                AE6C BEQ snd_request_skip

; ---- append command string at U to snd_queue; the last byte has bit 7 set.
snd_request:
        lda  sndq_wr+1                       ; F7A5 AD 17 2A             AE6E LDY <sndq_wr
        sec                                  ; F7A8 38
        sbc  #80                             ; F7A9 E9 50
        sta  rRY                             ; F7AB 85 03
        lda  sndq_wr                         ; F7AD AD 16 2A
        sbc  #0                              ; F7B0 E9 00
        sta  rRY+1                           ; F7B2 85 04
snd_request_copy:
        ldy  #80                             ; F7B4 A0 50                AE71 LDA ,U+
        lda  (rRU),y                         ; F7B6 B1 05
        inc  rRU                             ; F7B8 E6 05
        bne  loc_F7BE                        ; F7BA D0 02
        inc  rRU+1                           ; F7BC E6 06
loc_F7BE:
        bit  #$80                            ; F7BE 89 80                AE73 BITA #$80
        bne  snd_request_last                ; F7C0 D0 22                AE75 BNE snd_request_last
        ldy  #80                             ; F7C2 A0 50                AE77 STA ,Y+
        sta  (rRY),y                         ; F7C4 91 03
        inc  rRY                             ; F7C6 E6 03
        bne  loc_F7CC                        ; F7C8 D0 02
        inc  rRY+1                           ; F7CA E6 04
loc_F7CC:
        ldx  rRY+1                           ; F7CC A6 04                AE79 CMPY #$2BBF
        cpx  #>($2BBF-80)                    ; F7CE E0 2B
        bne  loc_F7D6                        ; F7D0 D0 04
        ldx  rRY                             ; F7D2 A6 03
        cpx  #<($2BBF-80)                    ; F7D4 E0 6F
loc_F7D6:
        bcc  snd_request_copy                ; F7D6 90 DC                AE7D BLS snd_request_copy
        beq  snd_request_copy                ; F7D8 F0 DA
        ldx  #<(snd_queue-80)                ; F7DA A2 30                AE7F LDY #snd_queue
        stx  rRY                             ; F7DC 86 03
        ldx  #>(snd_queue-80)                ; F7DE A2 2B
        stx  rRY+1                           ; F7E0 86 04
        bra  snd_request_copy                ; F7E2 80 D0                AE83 BRA snd_request_copy
snd_request_last:
        and  #$7F                            ; F7E4 29 7F                AE85 ANDA #$7F
        ldy  #80                             ; F7E6 A0 50                AE87 STA ,Y+
        sta  (rRY),y                         ; F7E8 91 03
        inc  rRY                             ; F7EA E6 03
        bne  loc_F7F0                        ; F7EC D0 02
        inc  rRY+1                           ; F7EE E6 04
loc_F7F0:
        ldx  rRY+1                           ; F7F0 A6 04                AE89 CMPY #$2BBF
        cpx  #>($2BBF-80)                    ; F7F2 E0 2B
        bne  loc_F7FA                        ; F7F4 D0 04
        ldx  rRY                             ; F7F6 A6 03
        cpx  #<($2BBF-80)                    ; F7F8 E0 6F
loc_F7FA:
        bcc  snd_request_done                ; F7FA 90 0A                AE8D BLS snd_request_done
        beq  snd_request_done                ; F7FC F0 08
        ldx  #<(snd_queue-80)                ; F7FE A2 30                AE8F LDY #snd_queue
        stx  rRY                             ; F800 86 03
        ldx  #>(snd_queue-80)                ; F802 A2 2B
        stx  rRY+1                           ; F804 86 04
snd_request_done:
        tax                                  ; F806 AA                   AE93 STY <sndq_wr
        clc                                  ; F807 18
        lda  rRY                             ; F808 A5 03
        adc  #80                             ; F80A 69 50
        sta  sndq_wr+1                       ; F80C 8D 17 2A
        lda  rRY+1                           ; F80F A5 04
        adc  #0                              ; F811 69 00
        sta  sndq_wr                         ; F813 8D 16 2A
        sax                                  ; F816 22
snd_request_skip:
        rts                                  ; F817 60                   AE96 RTS

; ---- once per IRQ: hand one queued command to the NMI driver
snd_queue_to_nmi:
        jsr  snd_queue_pop                   ; F818 20 2F F8             AE97 BSR snd_queue_pop
        bcs  snd_queue_to_nmi_end            ; F81B B0 11                AE99 BCS snd_queue_to_nmi_end
        ldx  rB                              ; F81D A6 00                AE9B STB snd_cmd
        stx  snd_cmd                         ; F81F 8E 30 28
        stz  snd_cmd_pending                 ; F822 9C 31 28             AE9E CLR snd_cmd_pending
        ldx  #$01                            ; F825 A2 01                AEA1 LDB #$01
        stx  rB                              ; F827 86 00
        ldx  rB                              ; F829 A6 00                AEA3 STB snd_cmd_pending
        stx  snd_cmd_pending                 ; F82B 8E 31 28
snd_queue_to_nmi_end:
        rts                                  ; F82E 60                   AEA6 RTS

; ---- B = next queued command; carry set if the queue is empty
snd_queue_pop:
        tax                                  ; F82F AA                   AEA7 LDX <sndq_rd
        lda  sndq_rd+1                       ; F830 AD 19 2A
        sec                                  ; F833 38
        sbc  #80                             ; F834 E9 50
        sta  rRX                             ; F836 85 01
        lda  sndq_rd                         ; F838 AD 18 2A
        sbc  #0                              ; F83B E9 00
        sta  rRX+1                           ; F83D 85 02
        sax                                  ; F83F 22
        pha                                  ; F840 48                   AEA9 CMPX <sndq_wr
        clc                                  ; F841 18
        lda  rRX                             ; F842 A5 01
        adc  #80                             ; F844 69 50
        sta  rT                              ; F846 85 09
        lda  rRX+1                           ; F848 A5 02
        adc  #0                              ; F84A 69 00
        cmp  sndq_wr                         ; F84C CD 16 2A
        bne  loc_F856                        ; F84F D0 05
        lda  rT                              ; F851 A5 09
        cmp  sndq_wr+1                       ; F853 CD 17 2A
loc_F856:
        php                                  ; F856 08
        plx                                  ; F857 FA
        pla                                  ; F858 68
        phx                                  ; F859 DA
        plp                                  ; F85A 28
        beq  snd_queue_empty                 ; F85B F0 34                AEAB BEQ snd_queue_empty
        ldy  #80                             ; F85D A0 50                AEAD LDB ,X+
        lda  (rRX),y                         ; F85F B1 01
        sta  rB                              ; F861 85 00
        inc  rRX                             ; F863 E6 01
        bne  loc_F869                        ; F865 D0 02
        inc  rRX+1                           ; F867 E6 02
loc_F869:
        ldx  rRX+1                           ; F869 A6 02                AEAF CMPX #$2BBF
        cpx  #>($2BBF-80)                    ; F86B E0 2B
        bne  loc_F873                        ; F86D D0 04
        ldx  rRX                             ; F86F A6 01
        cpx  #<($2BBF-80)                    ; F871 E0 6F
loc_F873:
        bcc  snd_queue_pop_store             ; F873 90 0A                AEB2 BLS snd_queue_pop_store
        beq  snd_queue_pop_store             ; F875 F0 08
        ldx  #<(snd_queue-80)                ; F877 A2 30                AEB4 LDX #snd_queue
        stx  rRX                             ; F879 86 01
        ldx  #>(snd_queue-80)                ; F87B A2 2B
        stx  rRX+1                           ; F87D 86 02
snd_queue_pop_store:
        clc                                  ; F87F 18                   AEB7 STX <sndq_rd
        lda  rRX                             ; F880 A5 01
        adc  #80                             ; F882 69 50
        sta  sndq_rd+1                       ; F884 8D 19 2A
        lda  rRX+1                           ; F887 A5 02
        adc  #0                              ; F889 69 00
        sta  sndq_rd                         ; F88B 8D 18 2A
        cla                                  ; F88E 62                   AEB9 CLRA
        clc                                  ; F88F 18
        rts                                  ; F890 60                   AEBA RTS
snd_queue_empty:
        eor  #$FF                            ; F891 49 FF                AEBB COMA
        sec                                  ; F893 38
        rts                                  ; F894 60                   AEBC RTS

; ---- request stubs, 6 bytes each (LDU string, JMP). The sound check steps through AEC3..AF9B.
; Command codes: 0 = stop all, $01-$17 effect, $20+n tempo of the music, $40+n music n.
snd_stop_all:
        ldx  #<(sreq_stop-80)                ; F895 A2 58                AEBD LDU #sreq_stop
        stx  rRU                             ; F897 86 05
        ldx  #>(sreq_stop-80)                ; F899 A2 D9
        stx  rRU+1                           ; F89B 86 06
        jmp  snd_request_if_allowed          ; F89D 4C 94 F7             AEC0 JMP snd_request_if_allowed

; The stubs from here to $AF9B must stay contiguous and 6 bytes each: the sound check page
; ($B77F-$B791) steps through them with LEAU 6,U. (Found by the relocation test.)
snd_sfx_05:
        ldx  #<(sreq_sfx_05-80)              ; F8A0 A2 59                AEC3 LDU #sreq_sfx_05
        stx  rRU                             ; F8A2 86 05
        ldx  #>(sreq_sfx_05-80)              ; F8A4 A2 D9
        stx  rRU+1                           ; F8A6 86 06
        jmp  snd_request_if_allowed          ; F8A8 4C 94 F7             AEC6 JMP snd_request_if_allowed
snd_sfx_12:
        ldx  #<(sreq_sfx_12-80)              ; F8AB A2 5A                AEC9 LDU #sreq_sfx_12
        stx  rRU                             ; F8AD 86 05
        ldx  #>(sreq_sfx_12-80)              ; F8AF A2 D9
        stx  rRU+1                           ; F8B1 86 06
        jmp  snd_request_if_allowed          ; F8B3 4C 94 F7             AECC JMP snd_request_if_allowed
snd_sfx_07:
        ldx  #<(sreq_sfx_07-80)              ; F8B6 A2 5B                AECF LDU #sreq_sfx_07
        stx  rRU                             ; F8B8 86 05
        ldx  #>(sreq_sfx_07-80)              ; F8BA A2 D9
        stx  rRU+1                           ; F8BC 86 06
        jmp  snd_request_if_allowed          ; F8BE 4C 94 F7             AED2 JMP snd_request_if_allowed
snd_stop_sfx_01:
        ldx  #<(sreq_stop_sfx_01-80)         ; F8C1 A2 5C                AED5 LDU #sreq_stop_sfx_01
        stx  rRU                             ; F8C3 86 05
        ldx  #>(sreq_stop_sfx_01-80)         ; F8C5 A2 D9
        stx  rRU+1                           ; F8C7 86 06
        jmp  snd_request                     ; F8C9 4C A5 F7             AED8 JMP snd_request   ; unconditional: ignores the demo sound setting
snd_sfx_03:
        ldx  #<(sreq_sfx_03-80)              ; F8CC A2 5E                AEDB LDU #sreq_sfx_03
        stx  rRU                             ; F8CE 86 05
        ldx  #>(sreq_sfx_03-80)              ; F8D0 A2 D9
        stx  rRU+1                           ; F8D2 86 06
        jmp  snd_request_if_allowed          ; F8D4 4C 94 F7             AEDE JMP snd_request_if_allowed
snd_stop_sfx_02:
        ldx  #<(sreq_stop_sfx_02-80)         ; F8D7 A2 5F                AEE1 LDU #sreq_stop_sfx_02
        stx  rRU                             ; F8D9 86 05
        ldx  #>(sreq_stop_sfx_02-80)         ; F8DB A2 D9
        stx  rRU+1                           ; F8DD 86 06
        jmp  snd_request_if_allowed          ; F8DF 4C 94 F7             AEE4 JMP snd_request_if_allowed
snd_sfx_0a:
        ldx  #<(sreq_sfx_0a-80)              ; F8E2 A2 61                AEE7 LDU #sreq_sfx_0a
        stx  rRU                             ; F8E4 86 05
        ldx  #>(sreq_sfx_0a-80)              ; F8E6 A2 D9
        stx  rRU+1                           ; F8E8 86 06
        jmp  snd_request_if_allowed          ; F8EA 4C 94 F7             AEEA JMP snd_request_if_allowed
snd_sfx_06:
        ldx  #<(sreq_sfx_06-80)              ; F8ED A2 62                AEED LDU #sreq_sfx_06
        stx  rRU                             ; F8EF 86 05
        ldx  #>(sreq_sfx_06-80)              ; F8F1 A2 D9
        stx  rRU+1                           ; F8F3 86 06
        jmp  snd_request_if_allowed          ; F8F5 4C 94 F7             AEF0 JMP snd_request_if_allowed
snd_sfx_09:
        ldx  #<(sreq_sfx_09-80)              ; F8F8 A2 63                AEF3 LDU #sreq_sfx_09
        stx  rRU                             ; F8FA 86 05
        ldx  #>(sreq_sfx_09-80)              ; F8FC A2 D9
        stx  rRU+1                           ; F8FE 86 06
        jmp  snd_request_if_allowed          ; F900 4C 94 F7             AEF6 JMP snd_request_if_allowed
snd_sfx_10:
        ldx  #<(sreq_sfx_10-80)              ; F903 A2 64                AEF9 LDU #sreq_sfx_10
        stx  rRU                             ; F905 86 05
        ldx  #>(sreq_sfx_10-80)              ; F907 A2 D9
        stx  rRU+1                           ; F909 86 06
        jmp  snd_request_if_allowed          ; F90B 4C 94 F7             AEFC JMP snd_request_if_allowed
snd_sfx_0b:
        ldx  #<(sreq_sfx_0b-80)              ; F90E A2 65                AEFF LDU #sreq_sfx_0b
        stx  rRU                             ; F910 86 05
        ldx  #>(sreq_sfx_0b-80)              ; F912 A2 D9
        stx  rRU+1                           ; F914 86 06
        jmp  snd_request_if_allowed          ; F916 4C 94 F7             AF02 JMP snd_request_if_allowed
snd_sfx_07_b:
        ldx  #<(sreq_sfx_07_b-80)            ; F919 A2 66                AF05 LDU #sreq_sfx_07_b
        stx  rRU                             ; F91B 86 05
        ldx  #>(sreq_sfx_07_b-80)            ; F91D A2 D9
        stx  rRU+1                           ; F91F 86 06
        jmp  snd_request_if_allowed          ; F921 4C 94 F7             AF08 JMP snd_request_if_allowed
snd_sfx_0e:
        ldx  #<(sreq_sfx_0e-80)              ; F924 A2 67                AF0B LDU #sreq_sfx_0e
        stx  rRU                             ; F926 86 05
        ldx  #>(sreq_sfx_0e-80)              ; F928 A2 D9
        stx  rRU+1                           ; F92A 86 06
        jmp  snd_request_if_allowed          ; F92C 4C 94 F7             AF0E JMP snd_request_if_allowed
snd_sfx_0d:
        ldx  #<(sreq_sfx_0d-80)              ; F92F A2 6B                AF11 LDU #sreq_sfx_0d
        stx  rRU                             ; F931 86 05
        ldx  #>(sreq_sfx_0d-80)              ; F933 A2 D9
        stx  rRU+1                           ; F935 86 06
        jmp  snd_request_if_allowed          ; F937 4C 94 F7             AF14 JMP snd_request_if_allowed
snd_sfx_15:
        ldx  #<(sreq_sfx_15-80)              ; F93A A2 68                AF17 LDU #sreq_sfx_15
        stx  rRU                             ; F93C 86 05
        ldx  #>(sreq_sfx_15-80)              ; F93E A2 D9
        stx  rRU+1                           ; F940 86 06
        jmp  snd_request_if_allowed          ; F942 4C 94 F7             AF1A JMP snd_request_if_allowed
snd_sfx_16:
        ldx  #<(sreq_sfx_16-80)              ; F945 A2 69                AF1D LDU #sreq_sfx_16
        stx  rRU                             ; F947 86 05
        ldx  #>(sreq_sfx_16-80)              ; F949 A2 D9
        stx  rRU+1                           ; F94B 86 06
        jmp  snd_request_if_allowed          ; F94D 4C 94 F7             AF20 JMP snd_request_if_allowed
snd_sfx_08:
        ldx  #<(sreq_sfx_08-80)              ; F950 A2 6A                AF23 LDU #sreq_sfx_08
        stx  rRU                             ; F952 86 05
        ldx  #>(sreq_sfx_08-80)              ; F954 A2 D9
        stx  rRU+1                           ; F956 86 06
        jmp  snd_request_if_allowed          ; F958 4C 94 F7             AF26 JMP snd_request_if_allowed
snd_sfx_04:
        ldx  #<(sreq_sfx_04-80)              ; F95B A2 6C                AF29 LDU #sreq_sfx_04
        stx  rRU                             ; F95D 86 05
        ldx  #>(sreq_sfx_04-80)              ; F95F A2 D9
        stx  rRU+1                           ; F961 86 06
        jmp  snd_request_if_allowed          ; F963 4C 94 F7             AF2C JMP snd_request_if_allowed
snd_sfx_0c:
        ldx  #<(sreq_sfx_0c-80)              ; F966 A2 6D                AF2F LDU #sreq_sfx_0c
        stx  rRU                             ; F968 86 05
        ldx  #>(sreq_sfx_0c-80)              ; F96A A2 D9
        stx  rRU+1                           ; F96C 86 06
        jmp  snd_request_if_allowed          ; F96E 4C 94 F7             AF32 JMP snd_request_if_allowed
snd_sfx_14:
        ldx  #<(sreq_sfx_14-80)              ; F971 A2 6E                AF35 LDU #sreq_sfx_14
        stx  rRU                             ; F973 86 05
        ldx  #>(sreq_sfx_14-80)              ; F975 A2 D9
        stx  rRU+1                           ; F977 86 06
        jmp  snd_request_if_allowed          ; F979 4C 94 F7             AF38 JMP snd_request_if_allowed
snd_sfx_0f:
        ldx  #<(sreq_sfx_0f-80)              ; F97C A2 6F                AF3B LDU #sreq_sfx_0f
        stx  rRU                             ; F97E 86 05
        ldx  #>(sreq_sfx_0f-80)              ; F980 A2 D9
        stx  rRU+1                           ; F982 86 06
        jmp  snd_request_if_allowed          ; F984 4C 94 F7             AF3E JMP snd_request_if_allowed
snd_sfx_17:
        ldx  #<(sreq_sfx_17-80)              ; F987 A2 70                AF41 LDU #sreq_sfx_17
        stx  rRU                             ; F989 86 05
        ldx  #>(sreq_sfx_17-80)              ; F98B A2 D9
        stx  rRU+1                           ; F98D 86 06
        jmp  snd_request_if_allowed          ; F98F 4C 94 F7             AF44 JMP snd_request_if_allowed
snd_music_09:
        ldx  #<(sreq_song_9-80)              ; F992 A2 77                AF47 LDU #sreq_song_9
        stx  rRU                             ; F994 86 05
        ldx  #>(sreq_song_9-80)              ; F996 A2 D9
        stx  rRU+1                           ; F998 86 06
        jmp  snd_request_if_allowed          ; F99A 4C 94 F7             AF4A JMP snd_request_if_allowed
snd_stop_music_08:
        ldx  #<(sreq_stop_song_8-80)         ; F99D A2 73                AF4D LDU #sreq_stop_song_8
        stx  rRU                             ; F99F 86 05
        ldx  #>(sreq_stop_song_8-80)         ; F9A1 A2 D9
        stx  rRU+1                           ; F9A3 86 06
        jmp  snd_request_if_allowed          ; F9A5 4C 94 F7             AF50 JMP snd_request_if_allowed
snd_stop_music_06:
        ldx  #<(sreq_stop_song_6-80)         ; F9A8 A2 71                AF53 LDU #sreq_stop_song_6
        stx  rRU                             ; F9AA 86 05
        ldx  #>(sreq_stop_song_6-80)         ; F9AC A2 D9
        stx  rRU+1                           ; F9AE 86 06
        jmp  snd_request_if_allowed          ; F9B0 4C 94 F7             AF56 JMP snd_request_if_allowed
snd_music_0d:
        ldx  #<(sreq_song_d-80)              ; F9B3 A2 76                AF59 LDU #sreq_song_d
        stx  rRU                             ; F9B5 86 05
        ldx  #>(sreq_song_d-80)              ; F9B7 A2 D9
        stx  rRU+1                           ; F9B9 86 06
        jmp  snd_request_if_allowed          ; F9BB 4C 94 F7             AF5C JMP snd_request_if_allowed
snd_music_04:
        ldx  #<(sreq_song_4-80)              ; F9BE A2 75                AF5F LDU #sreq_song_4
        stx  rRU                             ; F9C0 86 05
        ldx  #>(sreq_song_4-80)              ; F9C2 A2 D9
        stx  rRU+1                           ; F9C4 86 06
        jmp  snd_request_if_allowed          ; F9C6 4C 94 F7             AF62 JMP snd_request_if_allowed
snd_music_0a:
        ldx  #<(sreq_song_a-80)              ; F9C9 A2 78                AF65 LDU #sreq_song_a
        stx  rRU                             ; F9CB 86 05
        ldx  #>(sreq_song_a-80)              ; F9CD A2 D9
        stx  rRU+1                           ; F9CF 86 06
        jmp  snd_request_if_allowed          ; F9D1 4C 94 F7             AF68 JMP snd_request_if_allowed
snd_music_0f:
        ldx  #<(sreq_song_f-80)              ; F9D4 A2 79                AF6B LDU #sreq_song_f
        stx  rRU                             ; F9D6 86 05
        ldx  #>(sreq_song_f-80)              ; F9D8 A2 D9
        stx  rRU+1                           ; F9DA 86 06
        jmp  snd_request_if_allowed          ; F9DC 4C 94 F7             AF6E JMP snd_request_if_allowed
snd_music_0e:
        ldx  #<(sreq_song_e-80)              ; F9DF A2 7A                AF71 LDU #sreq_song_e
        stx  rRU                             ; F9E1 86 05
        ldx  #>(sreq_song_e-80)              ; F9E3 A2 D9
        stx  rRU+1                           ; F9E5 86 06
        jmp  snd_request_if_allowed          ; F9E7 4C 94 F7             AF74 JMP snd_request_if_allowed
snd_music_0c:
        ldx  #<(sreq_song_c-80)              ; F9EA A2 7B                AF77 LDU #sreq_song_c
        stx  rRU                             ; F9EC 86 05
        ldx  #>(sreq_song_c-80)              ; F9EE A2 D9
        stx  rRU+1                           ; F9F0 86 06
        jmp  snd_request_if_allowed          ; F9F2 4C 94 F7             AF7A JMP snd_request_if_allowed
snd_music_01:
        ldx  #<(sreq_song_1-80)              ; F9F5 A2 7C                AF7D LDU #sreq_song_1
        stx  rRU                             ; F9F7 86 05
        ldx  #>(sreq_song_1-80)              ; F9F9 A2 D9
        stx  rRU+1                           ; F9FB 86 06
        jmp  snd_request_if_allowed          ; F9FD 4C 94 F7             AF80 JMP snd_request_if_allowed
snd_music_0a_tempo7:
        ldx  #<(sreq_song_a_tick7-80)        ; FA00 A2 7D                AF83 LDU #sreq_song_a_tick7
        stx  rRU                             ; FA02 86 05
        ldx  #>(sreq_song_a_tick7-80)        ; FA04 A2 D9
        stx  rRU+1                           ; FA06 86 06
        jmp  snd_request_if_allowed          ; FA08 4C 94 F7             AF86 JMP snd_request_if_allowed
snd_music_0f_tempo7:
        ldx  #<(sreq_song_f_tick7-80)        ; FA0B A2 7F                AF89 LDU #sreq_song_f_tick7
        stx  rRU                             ; FA0D 86 05
        ldx  #>(sreq_song_f_tick7-80)        ; FA0F A2 D9
        stx  rRU+1                           ; FA11 86 06
        jmp  snd_request_if_allowed          ; FA13 4C 94 F7             AF8C JMP snd_request_if_allowed
snd_music_0e_tempo4:
        ldx  #<(sreq_song_e_tick4-80)        ; FA16 A2 81                AF8F LDU #sreq_song_e_tick4
        stx  rRU                             ; FA18 86 05
        ldx  #>(sreq_song_e_tick4-80)        ; FA1A A2 D9
        stx  rRU+1                           ; FA1C 86 06
        jmp  snd_request_if_allowed          ; FA1E 4C 94 F7             AF92 JMP snd_request_if_allowed
snd_music_0c_tempo7:
        ldx  #<(sreq_song_c_tick7-80)        ; FA21 A2 83                AF95 LDU #sreq_song_c_tick7
        stx  rRU                             ; FA23 86 05
        ldx  #>(sreq_song_c_tick7-80)        ; FA25 A2 D9
        stx  rRU+1                           ; FA27 86 06
        jmp  snd_request_if_allowed          ; FA29 4C 94 F7             AF98 JMP snd_request_if_allowed
snd_music_01_tempo6:
        ldx  #<(sreq_song_1_tick6-80)        ; FA2C A2 85                AF9B LDU #sreq_song_1_tick6
        stx  rRU                             ; FA2E 86 05
        ldx  #>(sreq_song_1_tick6-80)        ; FA30 A2 D9
        stx  rRU+1                           ; FA32 86 06
        jmp  snd_request_if_allowed          ; FA34 4C 94 F7             AF9E JMP snd_request_if_allowed
