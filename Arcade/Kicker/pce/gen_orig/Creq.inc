snd_request_if_allowed:
        ; AE60 LDA <dsw3
        lda dsw3
        ; AE62 BITA #$04
        bit #<($04)
        ; AE64 BNE snd_request
        bne snd_request
        ; AE66 TST <demo_sound_flag
        ldx demo_sound_flag
        ; AE68 BNE snd_request
        bne snd_request
        ; AE6A TST <game_active
        ldx game_active
        ; AE6C BEQ snd_request_skip
        beq snd_request_skip
snd_request:
        ; AE6E LDY <sndq_wr
        lda sndq_wr+1
        sec
        sbc #80
        sta rRY
        lda sndq_wr
        sbc #0
        sta rRY+1
snd_request_copy:
        ; AE71 LDA ,U+
        ldy #80
        lda (rRU),y
        inc rRU
        bne L306_
        inc rRU+1
L306_:
        ; AE73 BITA #$80
        bit #<($80)
        ; AE75 BNE snd_request_last
        bne snd_request_last
        ; AE77 STA ,Y+
        ldy #80
        sta (rRY),y
        inc rRY
        bne L307_
        inc rRY+1
L307_:
        ; AE79 CMPY #$2BBF
        ldx rRY+1
        cpx #>($2BBF-80)
        bne L308_
        ldx rRY
        cpx #<($2BBF-80)
L308_:
        ; AE7D BLS snd_request_copy
        bcc snd_request_copy
        beq snd_request_copy
        ; AE7F LDY #snd_queue
        ldx #<(snd_queue-80)
        stx rRY
        ldx #>(snd_queue-80)
        stx rRY+1
        ; AE83 BRA snd_request_copy
        bra snd_request_copy
snd_request_last:
        ; AE85 ANDA #$7F
        and #<($7F)
        ; AE87 STA ,Y+
        ldy #80
        sta (rRY),y
        inc rRY
        bne L309_
        inc rRY+1
L309_:
        ; AE89 CMPY #$2BBF
        ldx rRY+1
        cpx #>($2BBF-80)
        bne L310_
        ldx rRY
        cpx #<($2BBF-80)
L310_:
        ; AE8D BLS snd_request_done
        bcc snd_request_done
        beq snd_request_done
        ; AE8F LDY #snd_queue
        ldx #<(snd_queue-80)
        stx rRY
        ldx #>(snd_queue-80)
        stx rRY+1
snd_request_done:
        ; AE93 STY <sndq_wr
        tax
        clc
        lda rRY
        adc #80
        sta sndq_wr+1
        lda rRY+1
        adc #0
        sta sndq_wr
        sax
snd_request_skip:
        ; AE96 RTS 
        rts
snd_queue_to_nmi:
        ; AE97 BSR snd_queue_pop
        jsr snd_queue_pop
        ; AE99 BCS snd_queue_to_nmi_end
        bcs snd_queue_to_nmi_end
        ; AE9B STB snd_cmd
        ldx rB
        stx snd_cmd
        ; AE9E CLR snd_cmd_pending
        stz snd_cmd_pending
        ; AEA1 LDB #$01
        ldx #<($01)
        stx rB
        ; AEA3 STB snd_cmd_pending
        ldx rB
        stx snd_cmd_pending
snd_queue_to_nmi_end:
        ; AEA6 RTS 
        rts
snd_queue_pop:
        ; AEA7 LDX <sndq_rd
        tax
        lda sndq_rd+1
        sec
        sbc #80
        sta rRX
        lda sndq_rd
        sbc #0
        sta rRX+1
        sax
        ; AEA9 CMPX <sndq_wr
        pha
        clc
        lda rRX
        adc #80
        sta rT
        lda rRX+1
        adc #0
        cmp sndq_wr
        bne L311_
        lda rT
        cmp sndq_wr+1
L311_:
        php
        plx
        pla
        phx
        plp
        ; AEAB BEQ snd_queue_empty
        beq snd_queue_empty
        ; AEAD LDB ,X+
        ldy #80
        lda (rRX),y
        sta rB
        inc rRX
        bne L312_
        inc rRX+1
L312_:
        ; AEAF CMPX #$2BBF
        ldx rRX+1
        cpx #>($2BBF-80)
        bne L313_
        ldx rRX
        cpx #<($2BBF-80)
L313_:
        ; AEB2 BLS snd_queue_pop_store
        bcc snd_queue_pop_store
        beq snd_queue_pop_store
        ; AEB4 LDX #snd_queue
        ldx #<(snd_queue-80)
        stx rRX
        ldx #>(snd_queue-80)
        stx rRX+1
snd_queue_pop_store:
        ; AEB7 STX <sndq_rd
        clc
        lda rRX
        adc #80
        sta sndq_rd+1
        lda rRX+1
        adc #0
        sta sndq_rd
        ; AEB9 CLRA 
        cla
        clc
        ; AEBA RTS 
        rts
snd_queue_empty:
        ; AEBB COMA 
        eor #$FF
        sec
        ; AEBC RTS 
        rts
snd_stop_all:
        ; AEBD LDU #sreq_stop
        ldx #<(sreq_stop-80)
        stx rRU
        ldx #>(sreq_stop-80)
        stx rRU+1
        ; AEC0 JMP snd_request_if_allowed
        jmp snd_request_if_allowed
snd_sfx_05:
        ; AEC3 LDU #sreq_sfx_05
        ldx #<(sreq_sfx_05-80)
        stx rRU
        ldx #>(sreq_sfx_05-80)
        stx rRU+1
        ; AEC6 JMP snd_request_if_allowed
        jmp snd_request_if_allowed
snd_sfx_12:
        ; AEC9 LDU #sreq_sfx_12
        ldx #<(sreq_sfx_12-80)
        stx rRU
        ldx #>(sreq_sfx_12-80)
        stx rRU+1
        ; AECC JMP snd_request_if_allowed
        jmp snd_request_if_allowed
snd_sfx_07:
        ; AECF LDU #sreq_sfx_07
        ldx #<(sreq_sfx_07-80)
        stx rRU
        ldx #>(sreq_sfx_07-80)
        stx rRU+1
        ; AED2 JMP snd_request_if_allowed
        jmp snd_request_if_allowed
snd_stop_sfx_01:
        ; AED5 LDU #sreq_stop_sfx_01
        ldx #<(sreq_stop_sfx_01-80)
        stx rRU
        ldx #>(sreq_stop_sfx_01-80)
        stx rRU+1
        ; AED8 JMP snd_request
        jmp snd_request
snd_sfx_03:
        ; AEDB LDU #sreq_sfx_03
        ldx #<(sreq_sfx_03-80)
        stx rRU
        ldx #>(sreq_sfx_03-80)
        stx rRU+1
        ; AEDE JMP snd_request_if_allowed
        jmp snd_request_if_allowed
snd_stop_sfx_02:
        ; AEE1 LDU #sreq_stop_sfx_02
        ldx #<(sreq_stop_sfx_02-80)
        stx rRU
        ldx #>(sreq_stop_sfx_02-80)
        stx rRU+1
        ; AEE4 JMP snd_request_if_allowed
        jmp snd_request_if_allowed
snd_sfx_0a:
        ; AEE7 LDU #sreq_sfx_0a
        ldx #<(sreq_sfx_0a-80)
        stx rRU
        ldx #>(sreq_sfx_0a-80)
        stx rRU+1
        ; AEEA JMP snd_request_if_allowed
        jmp snd_request_if_allowed
snd_sfx_06:
        ; AEED LDU #sreq_sfx_06
        ldx #<(sreq_sfx_06-80)
        stx rRU
        ldx #>(sreq_sfx_06-80)
        stx rRU+1
        ; AEF0 JMP snd_request_if_allowed
        jmp snd_request_if_allowed
snd_sfx_09:
        ; AEF3 LDU #sreq_sfx_09
        ldx #<(sreq_sfx_09-80)
        stx rRU
        ldx #>(sreq_sfx_09-80)
        stx rRU+1
        ; AEF6 JMP snd_request_if_allowed
        jmp snd_request_if_allowed
snd_sfx_10:
        ; AEF9 LDU #sreq_sfx_10
        ldx #<(sreq_sfx_10-80)
        stx rRU
        ldx #>(sreq_sfx_10-80)
        stx rRU+1
        ; AEFC JMP snd_request_if_allowed
        jmp snd_request_if_allowed
snd_sfx_0b:
        ; AEFF LDU #sreq_sfx_0b
        ldx #<(sreq_sfx_0b-80)
        stx rRU
        ldx #>(sreq_sfx_0b-80)
        stx rRU+1
        ; AF02 JMP snd_request_if_allowed
        jmp snd_request_if_allowed
snd_sfx_07_b:
        ; AF05 LDU #sreq_sfx_07_b
        ldx #<(sreq_sfx_07_b-80)
        stx rRU
        ldx #>(sreq_sfx_07_b-80)
        stx rRU+1
        ; AF08 JMP snd_request_if_allowed
        jmp snd_request_if_allowed
snd_sfx_0e:
        ; AF0B LDU #sreq_sfx_0e
        ldx #<(sreq_sfx_0e-80)
        stx rRU
        ldx #>(sreq_sfx_0e-80)
        stx rRU+1
        ; AF0E JMP snd_request_if_allowed
        jmp snd_request_if_allowed
snd_sfx_0d:
        ; AF11 LDU #sreq_sfx_0d
        ldx #<(sreq_sfx_0d-80)
        stx rRU
        ldx #>(sreq_sfx_0d-80)
        stx rRU+1
        ; AF14 JMP snd_request_if_allowed
        jmp snd_request_if_allowed
snd_sfx_15:
        ; AF17 LDU #sreq_sfx_15
        ldx #<(sreq_sfx_15-80)
        stx rRU
        ldx #>(sreq_sfx_15-80)
        stx rRU+1
        ; AF1A JMP snd_request_if_allowed
        jmp snd_request_if_allowed
snd_sfx_16:
        ; AF1D LDU #sreq_sfx_16
        ldx #<(sreq_sfx_16-80)
        stx rRU
        ldx #>(sreq_sfx_16-80)
        stx rRU+1
        ; AF20 JMP snd_request_if_allowed
        jmp snd_request_if_allowed
snd_sfx_08:
        ; AF23 LDU #sreq_sfx_08
        ldx #<(sreq_sfx_08-80)
        stx rRU
        ldx #>(sreq_sfx_08-80)
        stx rRU+1
        ; AF26 JMP snd_request_if_allowed
        jmp snd_request_if_allowed
snd_sfx_04:
        ; AF29 LDU #sreq_sfx_04
        ldx #<(sreq_sfx_04-80)
        stx rRU
        ldx #>(sreq_sfx_04-80)
        stx rRU+1
        ; AF2C JMP snd_request_if_allowed
        jmp snd_request_if_allowed
snd_sfx_0c:
        ; AF2F LDU #sreq_sfx_0c
        ldx #<(sreq_sfx_0c-80)
        stx rRU
        ldx #>(sreq_sfx_0c-80)
        stx rRU+1
        ; AF32 JMP snd_request_if_allowed
        jmp snd_request_if_allowed
snd_sfx_14:
        ; AF35 LDU #sreq_sfx_14
        ldx #<(sreq_sfx_14-80)
        stx rRU
        ldx #>(sreq_sfx_14-80)
        stx rRU+1
        ; AF38 JMP snd_request_if_allowed
        jmp snd_request_if_allowed
snd_sfx_0f:
        ; AF3B LDU #sreq_sfx_0f
        ldx #<(sreq_sfx_0f-80)
        stx rRU
        ldx #>(sreq_sfx_0f-80)
        stx rRU+1
        ; AF3E JMP snd_request_if_allowed
        jmp snd_request_if_allowed
snd_sfx_17:
        ; AF41 LDU #sreq_sfx_17
        ldx #<(sreq_sfx_17-80)
        stx rRU
        ldx #>(sreq_sfx_17-80)
        stx rRU+1
        ; AF44 JMP snd_request_if_allowed
        jmp snd_request_if_allowed
snd_music_09:
        ; AF47 LDU #sreq_song_9
        ldx #<(sreq_song_9-80)
        stx rRU
        ldx #>(sreq_song_9-80)
        stx rRU+1
        ; AF4A JMP snd_request_if_allowed
        jmp snd_request_if_allowed
snd_stop_music_08:
        ; AF4D LDU #sreq_stop_song_8
        ldx #<(sreq_stop_song_8-80)
        stx rRU
        ldx #>(sreq_stop_song_8-80)
        stx rRU+1
        ; AF50 JMP snd_request_if_allowed
        jmp snd_request_if_allowed
snd_stop_music_06:
        ; AF53 LDU #sreq_stop_song_6
        ldx #<(sreq_stop_song_6-80)
        stx rRU
        ldx #>(sreq_stop_song_6-80)
        stx rRU+1
        ; AF56 JMP snd_request_if_allowed
        jmp snd_request_if_allowed
snd_music_0d:
        ; AF59 LDU #sreq_song_d
        ldx #<(sreq_song_d-80)
        stx rRU
        ldx #>(sreq_song_d-80)
        stx rRU+1
        ; AF5C JMP snd_request_if_allowed
        jmp snd_request_if_allowed
snd_music_04:
        ; AF5F LDU #sreq_song_4
        ldx #<(sreq_song_4-80)
        stx rRU
        ldx #>(sreq_song_4-80)
        stx rRU+1
        ; AF62 JMP snd_request_if_allowed
        jmp snd_request_if_allowed
snd_music_0a:
        ; AF65 LDU #sreq_song_a
        ldx #<(sreq_song_a-80)
        stx rRU
        ldx #>(sreq_song_a-80)
        stx rRU+1
        ; AF68 JMP snd_request_if_allowed
        jmp snd_request_if_allowed
snd_music_0f:
        ; AF6B LDU #sreq_song_f
        ldx #<(sreq_song_f-80)
        stx rRU
        ldx #>(sreq_song_f-80)
        stx rRU+1
        ; AF6E JMP snd_request_if_allowed
        jmp snd_request_if_allowed
snd_music_0e:
        ; AF71 LDU #sreq_song_e
        ldx #<(sreq_song_e-80)
        stx rRU
        ldx #>(sreq_song_e-80)
        stx rRU+1
        ; AF74 JMP snd_request_if_allowed
        jmp snd_request_if_allowed
snd_music_0c:
        ; AF77 LDU #sreq_song_c
        ldx #<(sreq_song_c-80)
        stx rRU
        ldx #>(sreq_song_c-80)
        stx rRU+1
        ; AF7A JMP snd_request_if_allowed
        jmp snd_request_if_allowed
snd_music_01:
        ; AF7D LDU #sreq_song_1
        ldx #<(sreq_song_1-80)
        stx rRU
        ldx #>(sreq_song_1-80)
        stx rRU+1
        ; AF80 JMP snd_request_if_allowed
        jmp snd_request_if_allowed
snd_music_0a_tempo7:
        ; AF83 LDU #sreq_song_a_tick7
        ldx #<(sreq_song_a_tick7-80)
        stx rRU
        ldx #>(sreq_song_a_tick7-80)
        stx rRU+1
        ; AF86 JMP snd_request_if_allowed
        jmp snd_request_if_allowed
snd_music_0f_tempo7:
        ; AF89 LDU #sreq_song_f_tick7
        ldx #<(sreq_song_f_tick7-80)
        stx rRU
        ldx #>(sreq_song_f_tick7-80)
        stx rRU+1
        ; AF8C JMP snd_request_if_allowed
        jmp snd_request_if_allowed
snd_music_0e_tempo4:
        ; AF8F LDU #sreq_song_e_tick4
        ldx #<(sreq_song_e_tick4-80)
        stx rRU
        ldx #>(sreq_song_e_tick4-80)
        stx rRU+1
        ; AF92 JMP snd_request_if_allowed
        jmp snd_request_if_allowed
snd_music_0c_tempo7:
        ; AF95 LDU #sreq_song_c_tick7
        ldx #<(sreq_song_c_tick7-80)
        stx rRU
        ldx #>(sreq_song_c_tick7-80)
        stx rRU+1
        ; AF98 JMP snd_request_if_allowed
        jmp snd_request_if_allowed
snd_music_01_tempo6:
        ; AF9B LDU #sreq_song_1_tick6
        ldx #<(sreq_song_1_tick6-80)
        stx rRU
        ldx #>(sreq_song_1_tick6-80)
        stx rRU+1
        ; AF9E JMP snd_request_if_allowed
        jmp snd_request_if_allowed
