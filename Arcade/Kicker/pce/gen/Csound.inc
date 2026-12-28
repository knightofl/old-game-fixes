sound_stop_all:
        ; A6D0 CLRA 
        cla
        ; A6D1 CLRB 
        stz sB
        ; A6D2 STD snd_sfx_active
        sta snd_sfx_active
        ldx sB
        stx snd_sfx_active+1
        ; A6D5 STD snd_music_active
        sta snd_music_active
        ldx sB
        stx snd_music_active+1
        ; A6D8 JSR silence_sfx_channels
        jsr silence_sfx_channels
        ; A6DB JSR silence_music_channels
        jsr silence_music_channels
        ; A6DE JMP sound_cmd_rts
        jmp sound_cmd_rts
sound_poll_command:
        ; A6E1 LDA snd_cmd_pending
        lda snd_cmd_pending
        ; A6E4 BEQ sound_cmd_rts
        jeq sound_cmd_rts
        ; A6E6 CLR snd_cmd_pending
        stz snd_cmd_pending
        ; A6E9 LDA snd_cmd
        lda snd_cmd
        ; A6EC BEQ sound_stop_all
        beq sound_stop_all
        ; A6EE STA snd_cmd_copy
        sta snd_cmd_copy
        ; A6F1 BITA #$80
        bit #<($80)
        ; A6F3 BNE sound_cmd_rts
        jne sound_cmd_rts
        ; A6F5 BITA #$40
        bit #<($40)
        ; A6F7 BNE sound_start_music
        bne sound_start_music
        ; A6F9 BITA #$20
        bit #<($20)
        ; A6FB BNE sound_set_music_param
        bne sound_set_music_param
        ; A6FD CMPA #$18
        cmp #<($18)
        ; A6FF BCC sound_cmd_rts
        jcs sound_cmd_rts
        ; A701 LDA snd_sfx_active
        lda snd_sfx_active
        ; A704 BEQ sound_start_sfx
        beq sound_start_sfx
        ; A706 LDA snd_sfx_id
        lda snd_sfx_id
        ; A709 CMPA #$0C
        cmp #<($0C)
        ; A70B BEQ sound_cmd_rts
        jeq sound_cmd_rts
        ; A70D CMPA #$15
        cmp #<($15)
        ; A70F BEQ sound_cmd_rts
        jeq sound_cmd_rts
sound_start_sfx:
        ; A711 LDA snd_cmd_copy
        lda snd_cmd_copy
        ; A714 STA snd_sfx_id
        sta snd_sfx_id
        ; A717 LDU #snd_sfx_active
        ldx #<(snd_sfx_active-80)
        stx sRU
        ldx #>(snd_sfx_active-80)
        stx sRU+1
        ; A71A LDA #$01
        lda #<($01)
        ; A71C CLRB 
        stz sB
        ; A71D STD ,U
        ldy #80
        sta (sRU),y
        iny
        lda sB
        sta (sRU),y
        ; A71F BRA sound_cmd_rts
        bra sound_cmd_rts
sound_set_music_param:
        ; A721 SUBA #$20
        sec
        sbc #<($20)
        ; A723 LDX #trk_music0
        ldx #<(trk_music0-80)
        stx sRX
        ldx #>(trk_music0-80)
        stx sRX+1
        ; A726 STA <<$0A,X
        ldy #90
        sta (sRX),y
        ; A728 LDX #trk_music1
        ldx #<(trk_music1-80)
        stx sRX
        ldx #>(trk_music1-80)
        stx sRX+1
        ; A72B STA <<$0A,X
        ldy #90
        sta (sRX),y
        ; A72D LDX #trk_music2
        ldx #<(trk_music2-80)
        stx sRX
        ldx #>(trk_music2-80)
        stx sRX+1
        ; A730 STA <<$0A,X
        ldy #90
        sta (sRX),y
        ; A732 LDX #trk_music3
        ldx #<(trk_music3-80)
        stx sRX
        ldx #>(trk_music3-80)
        stx sRX+1
        ; A735 STA <<$0A,X
        ldy #90
        sta (sRX),y
        ; A737 BRA sound_cmd_rts
        bra sound_cmd_rts
sound_start_music:
        ; A739 LDA snd_music_active
        lda snd_music_active
        ; A73C BEQ loc_A745
        beq loc_A745
        ; A73E LDA snd_music_id
        lda snd_music_id
        ; A741 CMPA #$09
        cmp #<($09)
        ; A743 BEQ sound_cmd_rts
        beq sound_cmd_rts
loc_A745:
        ; A745 CMPA #$51
        cmp #<($51)
        ; A747 BCC sound_cmd_rts
        bcs sound_cmd_rts
        ; A749 LDA snd_cmd_copy
        lda snd_cmd_copy
        ; A74C SUBA #$40
        sec
        sbc #<($40)
        ; A74E STA snd_music_id
        sta snd_music_id
        ; A751 LDU #snd_music_active
        ldx #<(snd_music_active-80)
        stx sRU
        ldx #>(snd_music_active-80)
        stx sRU+1
        ; A754 LDA #$02
        lda #<($02)
        ; A756 CLRB 
        stz sB
        ; A757 STD ,U
        ldy #80
        sta (sRU),y
        iny
        lda sB
        sta (sRU),y
        ; A759 BRA sound_cmd_rts
        bra sound_cmd_rts
sound_cmd_rts:
        ; A75B RTS 
        rts
nmi_body:
        ; A765 JSR sound_poll_command
        jsr sound_poll_command
        ; A768 LDD snd_sfx_active
        ldx snd_sfx_active+1
        stx sB
        lda snd_sfx_active
        ; A76B TSTB 
        ldx sB
        ; A76C LBEQ sfx_init_track
        jeq sfx_init_track
        ; A770 TSTA 
        ora #0
        ; A771 BEQ nmi_music_slot
        beq nmi_music_slot
        ; A773 CLR snd_music_mode
        stz snd_music_mode
        ; A776 LDA #$01
        lda #<($01)
        ; A778 STA snd_voice
        sta snd_voice
        ; A77B LDX #trk_sfx
        ldx #<(trk_sfx-80)
        stx sRX
        ldx #>(trk_sfx-80)
        stx sRX+1
        ; A77E JSR track_tick_if_live
        jsr track_tick_if_live
        ; A781 TSTA 
        ora #0
        ; A782 BEQ nmi_music_slot
        beq nmi_music_slot
        ; A784 CLRA 
        cla
        ; A785 CLRB 
        stz sB
        ; A786 STD snd_sfx_active
        sta snd_sfx_active
        ldx sB
        stx snd_sfx_active+1
        ; A789 BRA nmi_music_slot
        bra nmi_music_slot
sfx_silence_voice:
        ; A78B JSR silence_sfx_channels
        jsr silence_sfx_channels
        ; A78E LDA #$01
        lda #<($01)
        ; A790 STA sfx_ready
        sta sfx_ready
nmi_music_slot:
        ; A793 LDD snd_music_active
        ldx snd_music_active+1
        stx sB
        lda snd_music_active
        ; A796 TSTB 
        ldx sB
        ; A797 LBEQ music_init_tracks
        jeq music_init_tracks
        ; A79B TSTA 
        ora #0
        ; A79C BEQ nmi_exit
        jeq nmi_exit
        ; A79E LDA #$02
        lda #<($02)
        ; A7A0 STA snd_music_mode
        sta snd_music_mode
        ; A7A3 STA snd_voice
        sta snd_voice
        ; A7A6 LDX #trk_music0
        ldx #<(trk_music0-80)
        stx sRX
        ldx #>(trk_music0-80)
        stx sRX+1
        ; A7A9 JSR track_tick_if_live
        jsr track_tick_if_live
        ; A7AC LDA #$03
        lda #<($03)
        ; A7AE STA snd_voice
        sta snd_voice
        ; A7B1 LDX #trk_music1
        ldx #<(trk_music1-80)
        stx sRX
        ldx #>(trk_music1-80)
        stx sRX+1
        ; A7B4 JSR track_tick_if_live
        jsr track_tick_if_live
        ; A7B7 LDA #$04
        lda #<($04)
        ; A7B9 STA snd_voice
        sta snd_voice
        ; A7BC LDX #trk_music2
        ldx #<(trk_music2-80)
        stx sRX
        ldx #>(trk_music2-80)
        stx sRX+1
        ; A7BF JSR track_tick_if_live
        jsr track_tick_if_live
        ; A7C2 LDA #$05
        lda #<($05)
        ; A7C4 STA snd_voice
        sta snd_voice
        ; A7C7 LDX #trk_music3
        ldx #<(trk_music3-80)
        stx sRX
        ldx #>(trk_music3-80)
        stx sRX+1
        ; A7CA JSR track_tick_if_live
        jsr track_tick_if_live
        ; A7CD TSTA 
        ora #0
        ; A7CE BEQ nmi_exit
        jeq nmi_exit
        ; A7D0 CLRA 
        cla
        ; A7D1 CLRB 
        stz sB
        clc
        ; A7D2 STD snd_music_active
        sta snd_music_active
        ldx sB
        stx snd_music_active+1
        ; A7D5 BRA nmi_exit
        jmp nmi_exit
music_silence_voices:
        ; A7D7 JSR silence_music_channels
        jsr silence_music_channels
        ; A7DA LDA #$01
        lda #<($01)
        ; A7DC STA music_ready
        sta music_ready
        jmp nmi_exit
sfx_init_track:
        ; A7E9 TSTA 
        ora #0
        ; A7EA BEQ sfx_silence_voice
        jeq sfx_silence_voice
        ; A7EC LDY #trk_sfx_init
        ldx #<(trk_sfx_init-80)
        stx sRY
        ldx #>(trk_sfx_init-80)
        stx sRY+1
        ; A7F0 LDX #trk_sfx
        ldx #<(trk_sfx-80)
        stx sRX
        ldx #>(trk_sfx-80)
        stx sRX+1
        ; A7F3 LDB #$0B
        ldx #<($0B)
        stx sB
sfx_init_copy:
        ; A7F5 LDU ,Y++
        ldy #81
        lda (sRY),y
        sec
        sbc #80
        sta sT
        dey
        lda (sRY),y
        sbc #0
        sta sRU+1
        lda sT
        sta sRU
        tax
        clc
        lda sRY
        adc #2
        sta sRY
        bcc L294_
        inc sRY+1
L294_:
        txa
        ; A7F7 STU ,X++
        ldy #81
        clc
        lda sRU
        adc #80
        sta (sRX),y
        dey
        lda sRU+1
        adc #0
        sta (sRX),y
        tax
        clc
        lda sRX
        adc #2
        sta sRX
        bcc L295_
        inc sRX+1
L295_:
        txa
        ; A7F9 DECB 
        dec sB
        ; A7FA BNE sfx_init_copy
        bne sfx_init_copy
        ; A7FC LDA snd_sfx_id
        lda snd_sfx_id
        ; A7FF LSLA 
        asl a
        ; A800 LDU #sfx_stream_table
        ldx #<(sfx_stream_table-80)
        stx sRU
        ldx #>(sfx_stream_table-80)
        stx sRU+1
        ; A803 LDY #trk_sfx_ptr
        ldx #<(trk_sfx_ptr-80)
        stx sRY
        ldx #>(trk_sfx_ptr-80)
        stx sRY+1
        ; A807 LEAU A,U
        clx
        ora #0
        bpl L296_
        dex
L296_:
        clc
        adc sRU
        sta sRU
        txa
        adc sRU+1
        sta sRU+1
        ; A809 LDX ,U
        ldy #81
        lda (sRU),y
        sec
        sbc #80
        sta sRX
        dey
        lda (sRU),y
        sbc #0
        sta sRX+1
        ; A80B STX ,Y
        ldy #81
        clc
        lda sRX
        adc #80
        sta (sRY),y
        dey
        lda sRX+1
        adc #0
        sta (sRY),y
        ; A80D LDA #$01
        lda #<($01)
        ; A80F STA sfx_ready
        sta sfx_ready
        ; A812 JMP nmi_music_slot
        jmp nmi_music_slot
music_init_tracks:
        ; A815 TSTA 
        ora #0
        ; A816 BEQ music_silence_voices
        jeq music_silence_voices
        ; A818 LDY #trk_music_init
        ldx #<(trk_music_init-80)
        stx sRY
        ldx #>(trk_music_init-80)
        stx sRY+1
        ; A81C LDX #trk_music0
        ldx #<(trk_music0-80)
        stx sRX
        ldx #>(trk_music0-80)
        stx sRX+1
        ; A81F LDB #$2A
        ldx #<($2A)
        stx sB
music_init_copy:
        ; A821 LDU ,Y++
        ldy #81
        lda (sRY),y
        sec
        sbc #80
        sta sT
        dey
        lda (sRY),y
        sbc #0
        sta sRU+1
        lda sT
        sta sRU
        tax
        clc
        lda sRY
        adc #2
        sta sRY
        bcc L297_
        inc sRY+1
L297_:
        txa
        ; A823 STU ,X++
        ldy #81
        clc
        lda sRU
        adc #80
        sta (sRX),y
        dey
        lda sRU+1
        adc #0
        sta (sRX),y
        tax
        clc
        lda sRX
        adc #2
        sta sRX
        bcc L298_
        inc sRX+1
L298_:
        txa
        ; A825 DECB 
        dec sB
        ; A826 BNE music_init_copy
        bne music_init_copy
        ; A828 LDA snd_music_id
        lda snd_music_id
        ; A82B LSLA 
        asl a
        ; A82C LSLA 
        asl a
        ; A82D LSLA 
        asl a
        ; A82E LDU #music_stream_table
        ldx #<(music_stream_table-80)
        stx sRU
        ldx #>(music_stream_table-80)
        stx sRU+1
        ; A831 LDY #trk_music0_ptr
        ldx #<(trk_music0_ptr-80)
        stx sRY
        ldx #>(trk_music0_ptr-80)
        stx sRY+1
        ; A835 LEAU A,U
        clx
        ora #0
        bpl L299_
        dex
L299_:
        clc
        adc sRU
        sta sRU
        txa
        adc sRU+1
        sta sRU+1
        ; A837 LDX ,U++
        ldy #81
        lda (sRU),y
        sec
        sbc #80
        sta sT
        dey
        lda (sRU),y
        sbc #0
        sta sRX+1
        lda sT
        sta sRX
        tax
        clc
        lda sRU
        adc #2
        sta sRU
        bcc L300_
        inc sRU+1
L300_:
        txa
        ; A839 STX ,Y
        ldy #81
        clc
        lda sRX
        adc #80
        sta (sRY),y
        dey
        lda sRX+1
        adc #0
        sta (sRY),y
        ; A83B LDY #trk_music1_ptr
        ldx #<(trk_music1_ptr-80)
        stx sRY
        ldx #>(trk_music1_ptr-80)
        stx sRY+1
        ; A83F LDX ,U++
        ldy #81
        lda (sRU),y
        sec
        sbc #80
        sta sT
        dey
        lda (sRU),y
        sbc #0
        sta sRX+1
        lda sT
        sta sRX
        tax
        clc
        lda sRU
        adc #2
        sta sRU
        bcc L301_
        inc sRU+1
L301_:
        txa
        ; A841 STX ,Y
        ldy #81
        clc
        lda sRX
        adc #80
        sta (sRY),y
        dey
        lda sRX+1
        adc #0
        sta (sRY),y
        ; A843 LDY #trk_music2_ptr
        ldx #<(trk_music2_ptr-80)
        stx sRY
        ldx #>(trk_music2_ptr-80)
        stx sRY+1
        ; A847 LDX ,U++
        ldy #81
        lda (sRU),y
        sec
        sbc #80
        sta sT
        dey
        lda (sRU),y
        sbc #0
        sta sRX+1
        lda sT
        sta sRX
        tax
        clc
        lda sRU
        adc #2
        sta sRU
        bcc L302_
        inc sRU+1
L302_:
        txa
        ; A849 STX ,Y
        ldy #81
        clc
        lda sRX
        adc #80
        sta (sRY),y
        dey
        lda sRX+1
        adc #0
        sta (sRY),y
        ; A84B LDY #trk_music3_ptr
        ldx #<(trk_music3_ptr-80)
        stx sRY
        ldx #>(trk_music3_ptr-80)
        stx sRY+1
        ; A84F LDX ,U
        ldy #81
        lda (sRU),y
        sec
        sbc #80
        sta sRX
        dey
        lda (sRU),y
        sbc #0
        sta sRX+1
        ; A851 STX ,Y
        ldy #81
        clc
        lda sRX
        adc #80
        sta (sRY),y
        dey
        lda sRX+1
        adc #0
        sta (sRY),y
        ; A853 LDA #$01
        lda #<($01)
        ; A855 STA music_ready
        sta music_ready
        ; A858 JMP nmi_exit
        jmp nmi_exit
track_tick_if_live:
        ; A85B LDA ,X
        ldy #80
        lda (sRX),y
        ; A85D CMPA #$FF
        cmp #<($FF)
        ; A85F BEQ track_ended
        beq track_ended
        ; A861 JSR track_tick
        jsr track_tick
        ; A864 CLRA 
        cla
track_ended:
        ; A865 RTS 
        rts
silence_sfx_channels:
        ; A866 LDA #$9F
        lda #<($9F)
        ; A868 STA IO_SN2_DATA
        jsr sn2_write
        ; A86B STA IO_SN2_STROBE
        ; A86E MUL 
        ; A86F MUL 
        ; A870 LDA #$DF
        lda #<($DF)
        ; A872 STA IO_SN1_DATA
        jsr sn1_write
        ; A875 STA IO_SN1_STROBE
        ; A878 MUL 
        ; A879 MUL 
        ; A87A LDA #$FF
        lda #<($FF)
        ; A87C STA IO_SN1_DATA
        jsr sn1_write
        ; A87F STA IO_SN1_STROBE
        ; A882 CLRA 
        cla
        ; A883 RTS 
        rts
silence_music_channels:
        ; A884 LDA #$BF
        lda #<($BF)
        ; A886 STA IO_SN2_DATA
        jsr sn2_write
        ; A889 STA IO_SN2_STROBE
        ; A88C MUL 
        ; A88D MUL 
        ; A88E LDA #$DF
        lda #<($DF)
        ; A890 STA IO_SN2_DATA
        jsr sn2_write
        ; A893 STA IO_SN2_STROBE
        ; A896 MUL 
        ; A897 MUL 
        ; A898 LDA #$FF
        lda #<($FF)
        ; A89A STA IO_SN2_DATA
        jsr sn2_write
        ; A89D STA IO_SN2_STROBE
        ; A8A0 MUL 
        ; A8A1 MUL 
        ; A8A2 LDA #$9F
        lda #<($9F)
        ; A8A4 STA IO_SN1_DATA
        jsr sn1_write
        ; A8A7 STA IO_SN1_STROBE
        ; A8AA MUL 
        ; A8AB MUL 
        ; A8AC LDA #$BF
        lda #<($BF)
        ; A8AE STA IO_SN1_DATA
        jsr sn1_write
        ; A8B1 STA IO_SN1_STROBE
        ; A8B4 CLRA 
        cla
        ; A8B5 RTS 
        rts
psg_write_period:
        ; A8B6 STD snd_period
        sta snd_period
        ldx sB
        stx snd_period+1
        ; A8B9 LDA snd_voice
        lda snd_voice
        ; A8BC CMPA #$01
        cmp #<($01)
        ; A8BE BEQ sfx_write_period
        beq sfx_write_period
        ; A8C0 CMPA #$04
        cmp #<($04)
        ; A8C2 BCS period_channel_bits
        bcc period_channel_bits
        ; A8C4 SBCA #$03
        sbc #<($03)
period_channel_bits:
        ; A8C6 DECA 
        dec a
        ; A8C7 LSRA 
        lsr a
        ; A8C8 RORA 
        ror a
        ; A8C9 RORA 
        ror a
        ; A8CA ORCC #$01
        sec
        ; A8CC RORA 
        ror a
        ; A8CD ANDB #$0F
        tax
        lda sB
        and #<($0F)
        sta sB
        sax
        ; A8CF STB snd_period_lo
        ldx sB
        stx snd_period_lo
        ; A8D2 ORA snd_period_lo
        ora snd_period_lo
        ; A8D5 NOP 
        ; A8D6 LDB snd_voice
        ldx snd_voice
        stx sB
        ; A8D9 CMPB #$04
        ldx sB
        cpx #<($04)
        ; A8DB BCC period_low_to_sn1
        bcs period_low_to_sn1
        ; A8DD STA IO_SN2_DATA
        jsr sn2_write
        ; A8E0 STA IO_SN2_STROBE
        ; A8E3 NOP 
        ; A8E4 NOP 
        ; A8E5 NOP 
        ; A8E6 NOP 
        ; A8E7 BRA period_high_byte
        bra period_high_byte
period_low_to_sn1:
        ; A8E9 STA IO_SN1_DATA
        jsr sn1_write
        ; A8EC STA IO_SN1_STROBE
        ; A8EF NOP 
        ; A8F0 NOP 
        ; A8F1 NOP 
        ; A8F2 NOP 
period_high_byte:
        ; A8F3 LDD snd_period
        ldx snd_period+1
        stx sB
        lda snd_period
        ; A8F6 LSLB 
        asl sB
        ; A8F7 ROLA 
        rol a
        ; A8F8 LSLB 
        asl sB
        ; A8F9 ROLA 
        rol a
        ; A8FA LSLB 
        asl sB
        ; A8FB ROLA 
        rol a
        ; A8FC LSLB 
        asl sB
        ; A8FD ROLA 
        rol a
        ; A8FE STD snd_period
        sta snd_period
        ldx sB
        stx snd_period+1
        ; A901 ANDA #$3F
        and #<($3F)
        ; A903 LDB snd_voice
        ldx snd_voice
        stx sB
        ; A906 CMPB #$04
        ldx sB
        cpx #<($04)
        ; A908 BCC period_high_to_sn1
        bcs period_high_to_sn1
        ; A90A STA IO_SN2_DATA
        jsr sn2_write
        ; A90D STA IO_SN2_STROBE
        ; A910 NOP 
        ; A911 NOP 
        ; A912 NOP 
        ; A913 NOP 
        ; A914 RTS 
        rts
period_high_to_sn1:
        ; A915 STA IO_SN1_DATA
        jsr sn1_write
        ; A918 STA IO_SN1_STROBE
        ; A91B NOP 
        ; A91C NOP 
        ; A91D NOP 
        ; A91E NOP 
        ; A91F RTS 
        rts
sfx_detune_period2:
        ; A920 ADDB snd_period2_b
        tax
        lda sB
        clc
        adc snd_period2_b
        sta sB
        sax
        ; A923 BRA sfx_period2_store
        bra sfx_period2_store
sfx_write_period:
        ; A925 LDA trk_sfx_noise
        lda trk_sfx_noise
        ; A928 LBNE sfx_write_noise_clock
        jne sfx_write_noise_clock
        ; A92C LDA #$80
        lda #<($80)
        ; A92E ANDB #$0F
        tax
        lda sB
        and #<($0F)
        sta sB
        sax
        ; A930 STB snd_period_lo
        ldx sB
        stx snd_period_lo
        ; A933 ORA snd_period_lo
        ora snd_period_lo
        ; A936 STA IO_SN2_DATA
        jsr sn2_write
        ; A939 STA IO_SN2_STROBE
        ; A93C NOP 
        ; A93D NOP 
        ; A93E NOP 
        ; A93F NOP 
        ; A940 LDA <<$0B,X
        ldy #91
        lda (sRX),y
        ; A942 BEQ sfx_period2_same
        beq sfx_period2_same
        ; A944 LDB snd_byte
        ldx snd_byte
        stx sB
        ; A947 ANDB #$1F
        lda sB
        and #<($1F)
        sta sB
        ; A949 DECB 
        dec sB
        ; A94A LSLB 
        asl sB
        ; A94B LDU <<$0B,X
        ldy #92
        lda (sRX),y
        sec
        sbc #80
        sta sRU
        dey
        lda (sRX),y
        sbc #0
        sta sRU+1
        ; A94D LDD B,U
        tax
        lda sB
        clc
        adc #81
        tay
        txa
        lda (sRU),y
        sta sB
        dey
        lda (sRU),y
        ; A94F STD snd_period2
        sta snd_period2
        ldx sB
        stx snd_period2+1
        ; A952 LDB <<9,X
        ldy #89
        tax
        lda (sRX),y
        sta sB
        sax
        ; A954 BNE sfx_detune_period2
        bne sfx_detune_period2
        ; A956 LDB snd_period2_b
        ldx snd_period2_b
        stx sB
sfx_period2_store:
        ; A959 STD snd_period2
        sta snd_period2
        ldx sB
        stx snd_period2+1
        ; A95C ANDB #$0F
        lda sB
        and #<($0F)
        sta sB
        ; A95E STB snd_period2_lo
        ldx sB
        stx snd_period2_lo
        ; A961 LDA #$C0
        lda #<($C0)
        ; A963 ORA snd_period2_lo
        ora snd_period2_lo
        ; A966 BRA sfx_period2_write_low
        bra sfx_period2_write_low
sfx_period2_same:
        ; A968 LDA #$C0
        lda #<($C0)
        ; A96A ORA snd_period_lo
        ora snd_period_lo
sfx_period2_write_low:
        ; A96D STA IO_SN1_DATA
        jsr sn1_write
        ; A970 STA IO_SN1_STROBE
        ; A973 NOP 
        ; A974 NOP 
        ; A975 NOP 
        ; A976 NOP 
        ; A977 LDD snd_period
        ldx snd_period+1
        stx sB
        lda snd_period
        ; A97A LSLB 
        asl sB
        ; A97B ROLA 
        rol a
        ; A97C LSLB 
        asl sB
        ; A97D ROLA 
        rol a
        ; A97E LSLB 
        asl sB
        ; A97F ROLA 
        rol a
        ; A980 LSLB 
        asl sB
        ; A981 ROLA 
        rol a
        ; A982 STD snd_period
        sta snd_period
        ldx sB
        stx snd_period+1
        ; A985 ANDA #$3F
        and #<($3F)
        ; A987 STA IO_SN2_DATA
        jsr sn2_write
        ; A98A STA IO_SN2_STROBE
        ; A98D NOP 
        ; A98E NOP 
        ; A98F NOP 
        ; A990 NOP 
        ; A991 TFR A,B
        sta sB
        ; A993 LDA <<$0B,X
        ldy #91
        lda (sRX),y
        ; A995 BEQ sfx_period2_high_same
        beq sfx_period2_high_same
        ; A997 LDD snd_period2
        ldx snd_period2+1
        stx sB
        lda snd_period2
        ; A99A LSLB 
        asl sB
        ; A99B ROLA 
        rol a
        ; A99C LSLB 
        asl sB
        ; A99D ROLA 
        rol a
        ; A99E LSLB 
        asl sB
        ; A99F ROLA 
        rol a
        ; A9A0 LSLB 
        asl sB
        ; A9A1 ROLA 
        rol a
        ; A9A2 STD snd_period2
        sta snd_period2
        ldx sB
        stx snd_period2+1
        ; A9A5 ANDA #$3F
        and #<($3F)
        ; A9A7 BRA sfx_period2_high_write
        bra sfx_period2_high_write
sfx_period2_high_same:
        ; A9A9 TFR B,A
        lda sB
sfx_period2_high_write:
        ; A9AB STA IO_SN1_DATA
        jsr sn1_write
        ; A9AE STA IO_SN1_STROBE
        ; A9B1 NOP 
        ; A9B2 NOP 
        ; A9B3 NOP 
        ; A9B4 NOP 
        ; A9B5 RTS 
        rts
sfx_write_noise_clock:
        ; A9B6 LDA #$C0
        lda #<($C0)
        ; A9B8 ANDB #$0F
        tax
        lda sB
        and #<($0F)
        sta sB
        sax
        ; A9BA STB snd_period_lo
        ldx sB
        stx snd_period_lo
        ; A9BD ORA snd_period_lo
        ora snd_period_lo
        ; A9C0 STA IO_SN1_DATA
        jsr sn1_write
        ; A9C3 STA IO_SN1_STROBE
        ; A9C6 MUL 
        ; A9C7 MUL 
        ; A9C8 MUL 
        ; A9C9 MUL 
        ; A9CA LDD snd_period
        ldx snd_period+1
        stx sB
        lda snd_period
        ; A9CD LSLB 
        asl sB
        ; A9CE ROLA 
        rol a
        ; A9CF LSLB 
        asl sB
        ; A9D0 ROLA 
        rol a
        ; A9D1 LSLB 
        asl sB
        ; A9D2 ROLA 
        rol a
        ; A9D3 LSLB 
        asl sB
        ; A9D4 ROLA 
        rol a
        ; A9D5 STD snd_period
        sta snd_period
        ldx sB
        stx snd_period+1
        ; A9D8 ANDA #$3F
        and #<($3F)
        ; A9DA STA IO_SN1_DATA
        jsr sn1_write
        ; A9DD STA IO_SN1_STROBE
        ; A9E0 RTS 
        rts
psg_volume_noise:
        ; A9E1 LDA #$F0
        lda #<($F0)
        ; A9E3 LDU #volume_to_atten
        ldx #<(volume_to_atten-80)
        stx sRU
        ldx #>(volume_to_atten-80)
        stx sRU+1
        ; A9E6 ANDB #$0F
        tax
        lda sB
        and #<($0F)
        sta sB
        sax
        ; A9E8 LDB B,U
        tax
        lda sB
        clc
        adc #80
        tay
        txa
        tax
        lda (sRU),y
        sta sB
        sax
        ; A9EA STB snd_att_nibble
        ldx sB
        stx snd_att_nibble
        ; A9ED ORA snd_att_nibble
        ora snd_att_nibble
        ; A9F0 STA IO_SN1_DATA
        jsr sn1_write
        ; A9F3 STA IO_SN1_STROBE
        ; A9F6 RTS 
        rts
psg_volume_sfx:
        ; A9F7 LDA trk_sfx_noise
        lda trk_sfx_noise
        ; A9FA BNE psg_volume_noise
        bne psg_volume_noise
        ; A9FC LDA #$90
        lda #<($90)
        ; A9FE LDU #volume_to_atten
        ldx #<(volume_to_atten-80)
        stx sRU
        ldx #>(volume_to_atten-80)
        stx sRU+1
        ; AA01 ANDB #$0F
        tax
        lda sB
        and #<($0F)
        sta sB
        sax
        ; AA03 LDB B,U
        tax
        lda sB
        clc
        adc #80
        tay
        txa
        tax
        lda (sRU),y
        sta sB
        sax
        ; AA05 STB snd_att_nibble
        ldx sB
        stx snd_att_nibble
        ; AA08 ORA snd_att_nibble
        ora snd_att_nibble
        ; AA0B STA IO_SN2_DATA
        jsr sn2_write
        ; AA0E STA IO_SN2_STROBE
        ; AA11 NOP 
        ; AA12 NOP 
        ; AA13 NOP 
        ; AA14 NOP 
        ; AA15 LDA #$D0
        lda #<($D0)
        ; AA17 ORA snd_att_nibble
        ora snd_att_nibble
        ; AA1A STA IO_SN1_DATA
        jsr sn1_write
        ; AA1D STA IO_SN1_STROBE
        ; AA20 NOP 
        ; AA21 NOP 
        ; AA22 NOP 
        ; AA23 NOP 
        ; AA24 RTS 
        rts
psg_set_volume:
        ; AA25 LDA snd_voice
        lda snd_voice
        ; AA28 DECA 
        dec a
        ; AA29 BEQ psg_volume_sfx
        beq psg_volume_sfx
        ; AA2B CMPA #$03
        cmp #<($03)
        ; AA2D BCS volume_channel_bits
        bcc volume_channel_bits
        ; AA2F SBCA #$03
        sbc #<($03)
volume_channel_bits:
        ; AA31 LSRA 
        lsr a
        ; AA32 RORA 
        ror a
        ; AA33 RORA 
        ror a
        ; AA34 RORA 
        ror a
        ; AA35 LDU #volume_to_atten
        ldx #<(volume_to_atten-80)
        stx sRU
        ldx #>(volume_to_atten-80)
        stx sRU+1
        ; AA38 ANDB #$0F
        tax
        lda sB
        and #<($0F)
        sta sB
        sax
        ; AA3A LDB B,U
        tax
        lda sB
        clc
        adc #80
        tay
        txa
        tax
        lda (sRU),y
        sta sB
        sax
        ; AA3C STB snd_att_nibble
        ldx sB
        stx snd_att_nibble
        ; AA3F ORA snd_att_nibble
        ora snd_att_nibble
        ; AA42 NOP 
        ; AA43 LDB snd_voice
        ldx snd_voice
        stx sB
        ; AA46 CMPB #$04
        ldx sB
        cpx #<($04)
        ; AA48 BCC volume_to_sn1
        bcs volume_to_sn1
        ; AA4A STA IO_SN2_DATA
        jsr sn2_write
        ; AA4D STA IO_SN2_STROBE
        ; AA50 NOP 
        ; AA51 NOP 
        ; AA52 NOP 
        ; AA53 NOP 
        ; AA54 RTS 
        rts
volume_to_sn1:
        ; AA55 STA IO_SN1_DATA
        jsr sn1_write
        ; AA58 STA IO_SN1_STROBE
        ; AA5B NOP 
        ; AA5C NOP 
        ; AA5D NOP 
        ; AA5E NOP 
psg_write_return:
        ; AA5F RTS 
        rts
track_tick:
        ; AA70 DEC <<1,X
        ldy #81
        lda (sRX),y
        dec a
        sta (sRX),y
        ; AA72 BNE psg_write_return
        bne psg_write_return
        ; AA74 LDA <<$0A,X
        ldy #90
        lda (sRX),y
        ; AA76 STA <<1,X
        ldy #81
        sta (sRX),y
        ; AA78 LDA snd_music_mode
        lda snd_music_mode
        ; AA7B BEQ track_fetch
        beq track_fetch
        ; AA7D LDA <<8,X
        ldy #88
        lda (sRX),y
        ; AA7F CMPA #$01
        cmp #<($01)
        ; AA81 BEQ track_count_note
        beq track_count_note
        ; AA83 CMPA #$02
        cmp #<($02)
        ; AA85 BEQ envelope_decay
        beq envelope_decay
        ; AA87 LDA #$01
        lda #<($01)
        ; AA89 BITA ,X
        ldy #80
        tax
        and (sRX),y
        sax
        ; AA8B BNE track_count_note
        bne track_count_note
envelope_decay:
        ; AA8D DEC <<7,X
        ldy #87
        lda (sRX),y
        dec a
        sta (sRX),y
        ; AA8F BPL envelope_apply
        bpl envelope_apply
        ; AA91 LDB #$00
        stz sB
        ; AA93 STB <<7,X
        ldy #87
        lda sB
        sta (sRX),y
envelope_apply:
        ; AA95 LDB <<7,X
        ldy #87
        lda (sRX),y
        sta sB
        ; AA97 JSR psg_set_volume
        jsr psg_set_volume
track_count_note:
        ; AA9A DEC ,X
        ldy #80
        lda (sRX),y
        dec a
        sta (sRX),y
        ; AA9C BNE psg_write_return
        bne psg_write_return
track_fetch:
        ; AA9E LDA [<2,X]
        ldy #83
        lda (sRX),y
        sta sP
        dey
        lda (sRX),y
        sta sP+1
        lda (sP)
        ; AAA1 STA snd_byte
        sta snd_byte
        ; AAA4 ANDA #$1F
        and #<($1F)
        ; AAA6 LBEQ track_rest
        jeq track_rest
        ; AAAA CMPA #$1F
        cmp #<($1F)
        ; AAAC BEQ track_command
        beq track_command
        ; AAAE LDA snd_byte
        lda snd_byte
        ; AAB1 CMPA #$10
        cmp #<($10)
        ; AAB3 BEQ cmd_noise_control
        beq cmd_noise_control
        ; AAB5 CMPA #$1F
        cmp #<($1F)
        ; AAB7 BCS cmd_volume_byte
        bcc cmd_volume_byte
        ; AAB9 JMP track_note
        jmp track_note
cmd_volume_byte:
        ; AABC STA <<6,X
        ldy #86
        sta (sRX),y
        ; AABE BRA track_next_item
        jmp track_next_item
cmd_noise_control:
        ; AAC0 STA <<$0D,X
        ldy #93
        sta (sRX),y
        ; AAC2 LDD #$0001
        ldx #<($0001)
        stx sB
        lda #>($0001)
        ; AAC5 ADDD <<2,X
        ldy #83
        tax
        clc
        lda sB
        adc (sRX),y
        sta sB
        txa
        dey
        adc (sRX),y
        ; AAC7 STD <<2,X
        ldy #82
        sta (sRX),y
        iny
        lda sB
        sta (sRX),y
        ; AAC9 LDA [<2,X]
        ldy #83
        lda (sRX),y
        sta sP
        dey
        lda (sRX),y
        sta sP+1
        lda (sP)
        ; AACC BEQ cmd_noise_off
        beq cmd_noise_off
        ; AACE STA IO_SN1_DATA
        jsr sn1_write
        ; AAD1 STA IO_SN1_STROBE
        ; AAD4 MUL 
        ; AAD5 MUL 
        ; AAD6 MUL 
        ; AAD7 LDA #$DF
        lda #<($DF)
        ; AAD9 STA IO_SN1_DATA
        jsr sn1_write
        ; AADC STA IO_SN1_STROBE
        ; AADF BRA track_next_item
        jmp track_next_item
cmd_noise_off:
        ; AAE1 LDA #$00
        lda #<($00)
        ; AAE3 STA <<$0D,X
        ldy #93
        sta (sRX),y
        ; AAE5 LDA #$FF
        lda #<($FF)
        ; AAE7 STA IO_SN1_DATA
        jsr sn1_write
        ; AAEA STA IO_SN1_STROBE
        ; AAED BRA track_next_item
        bra track_next_item
track_command:
        ; AAEF LDD #$0001
        ldx #<($0001)
        stx sB
        lda #>($0001)
        ; AAF2 ADDD <<2,X
        ldy #83
        tax
        clc
        lda sB
        adc (sRX),y
        sta sB
        txa
        dey
        adc (sRX),y
        ; AAF4 STD <<2,X
        ldy #82
        sta (sRX),y
        iny
        lda sB
        sta (sRX),y
        ; AAF6 LDB snd_byte
        ldx snd_byte
        stx sB
        ; AAF9 ANDB #$E0
        lda sB
        and #<($E0)
        sta sB
        ; AAFB LSRB 
        lsr sB
        ; AAFC LSRB 
        lsr sB
        ; AAFD LSRB 
        lsr sB
        ; AAFE LSRB 
        lsr sB
        ; AAFF LDU #snd_cmd_table
        ldx #<(snd_cmd_table-80)
        stx sRU
        ldx #>(snd_cmd_table-80)
        stx sRU+1
        ; AB02 JMP [B,U]
        lda sB
        clc
        adc #80
        tay
        lda (sRU),y
        sta sJ+1
        iny
        lda (sRU),y
        sta sJ
        jmp (sJ+$2000)
sndcmd_set_pitch_table:
        ; AB14 LDA [<2,X]
        ldy #83
        lda (sRX),y
        sta sP
        dey
        lda (sRX),y
        sta sP+1
        lda (sP)
        ; AB17 LSLA 
        asl a
        ; AB18 LDU #pitch_table_ptrs
        ldx #<(pitch_table_ptrs-80)
        stx sRU
        ldx #>(pitch_table_ptrs-80)
        stx sRU+1
        ; AB1B LDD A,U
        tax
        clc
        adc #81
        tay
        txa
        lda (sRU),y
        sta sB
        dey
        lda (sRU),y
        ; AB1D STD <<4,X
        ldy #84
        sta (sRX),y
        iny
        lda sB
        sta (sRX),y
track_next_item:
        ; AB1F LDD #$0001
        ldx #<($0001)
        stx sB
        lda #>($0001)
        ; AB22 ADDD <<2,X
        ldy #83
        tax
        clc
        lda sB
        adc (sRX),y
        sta sB
        txa
        dey
        adc (sRX),y
        ; AB24 STD <<2,X
        ldy #82
        sta (sRX),y
        iny
        lda sB
        sta (sRX),y
        ; AB26 JMP track_fetch
        jmp track_fetch
sndcmd_set_tempo:
        ; AB29 LDA [<2,X]
        ldy #83
        lda (sRX),y
        sta sP
        dey
        lda (sRX),y
        sta sP+1
        lda (sP)
        ; AB2C STA <<$0A,X
        ldy #90
        sta (sRX),y
        ; AB2E STA <<1,X
        ldy #81
        sta (sRX),y
        ; AB30 LDA <<$0D,X
        ldy #93
        lda (sRX),y
        ; AB32 BEQ tempo_mute_noise
        beq tempo_mute_noise
        ; AB34 LDA #$9F
        lda #<($9F)
        ; AB36 STA IO_SN2_DATA
        jsr sn2_write
        ; AB39 STA IO_SN2_STROBE
        ; AB3C BRA track_next_item
        bra track_next_item
tempo_mute_noise:
        ; AB3E LDA #$FF
        lda #<($FF)
        ; AB40 STA IO_SN1_DATA
        jsr sn1_write
        ; AB43 STA IO_SN1_STROBE
        ; AB46 BRA track_next_item
        bra track_next_item
sndcmd_set_envelope:
        ; AB48 LDA [<2,X]
        ldy #83
        lda (sRX),y
        sta sP
        dey
        lda (sRX),y
        sta sP+1
        lda (sP)
        ; AB4B STA <<8,X
        ldy #88
        sta (sRX),y
        ; AB4D BRA track_next_item
        bra track_next_item
sndcmd_set_detune:
        ; AB4F LDA [<2,X]
        ldy #83
        lda (sRX),y
        sta sP
        dey
        lda (sRX),y
        sta sP+1
        lda (sP)
        ; AB52 STA <<9,X
        ldy #89
        sta (sRX),y
        ; AB54 BRA track_next_item
        bra track_next_item
sndcmd_set_volume:
        ; AB56 LDA [<2,X]
        ldy #83
        lda (sRX),y
        sta sP
        dey
        lda (sRX),y
        sta sP+1
        lda (sP)
        ; AB59 STA <<6,X
        ldy #86
        sta (sRX),y
        ; AB5B STA <<7,X
        ldy #87
        sta (sRX),y
        ; AB5D BRA track_next_item
        jmp track_next_item
sndcmd_goto_unused:
        ; AB5F LDD [<2,X]
        ldy #83
        lda (sRX),y
        sta sP
        dey
        lda (sRX),y
        sta sP+1
        ldy #1
        lda (sP),y
        sta sB
        lda (sP)
        ; AB62 STD <<2,X
        ldy #82
        sta (sRX),y
        iny
        lda sB
        sta (sRX),y
        ; AB64 JMP track_fetch
        jmp track_fetch
sndcmd_flow:
        ; AB67 LDU <<2,X
        ldy #83
        lda (sRX),y
        sec
        sbc #80
        sta sRU
        dey
        lda (sRX),y
        sbc #0
        sta sRU+1
        ; AB69 LDA ,U
        ldy #80
        lda (sRU),y
        ; AB6B CMPA #$20
        cmp #<($20)
        ; AB6D BEQ flow_call
        beq flow_call
        ; AB6F CMPA #$30
        cmp #<($30)
        ; AB71 BEQ flow_return
        jeq flow_return
        ; AB73 LDA <$11,X
        ldy #97
        lda (sRX),y
        ; AB76 BNE flow_loop_again
        bne flow_loop_again
        ; AB78 LDA <$12,X
        ldy #98
        lda (sRX),y
        ; AB7B BNE flow_loop_done
        bne flow_loop_done
        ; AB7D LDA ,U
        ldy #80
        lda (sRU),y
        ; AB7F BEQ flow_jump
        beq flow_jump
        ; AB81 STA <$12,X
        ldy #98
        sta (sRX),y
flow_loop_again:
        ; AB84 DECA 
        dec a
        ; AB85 STA <$11,X
        ldy #97
        sta (sRX),y
flow_jump:
        ; AB88 LDD <<1,U
        ldy #82
        lda (sRU),y
        sta sB
        dey
        lda (sRU),y
        ; AB8A STD <<2,X
        ldy #82
        sta (sRX),y
        iny
        lda sB
        sta (sRX),y
        ; AB8C JMP track_fetch
        jmp track_fetch
flow_loop_done:
        ; AB8F CLR <$12,X
        ldy #98
        cla
        sta (sRX),y
        ; AB92 LEAU <<3,U
        tax
        clc
        lda sRU
        adc #3
        sta sRU
        bcc L303_
        inc sRU+1
L303_:
        txa
        ; AB94 STU <<2,X
        ldy #83
        clc
        lda sRU
        adc #80
        sta (sRX),y
        dey
        lda sRU+1
        adc #0
        sta (sRX),y
        ; AB96 JMP track_fetch
        jmp track_fetch
flow_call:
        ; AB99 LEAU <<1,U
        inc sRU
        bne L304_
        inc sRU+1
L304_:
        ; AB9B LDD ,U++
        ldy #81
        lda (sRU),y
        sta sB
        dey
        lda (sRU),y
        tax
        clc
        lda sRU
        adc #2
        sta sRU
        bcc L305_
        inc sRU+1
L305_:
        txa
        ; AB9D STD <<2,X
        ldy #82
        sta (sRX),y
        iny
        lda sB
        sta (sRX),y
        ; AB9F STU <$13,X
        ldy #100
        clc
        lda sRU
        adc #80
        sta (sRX),y
        dey
        lda sRU+1
        adc #0
        sta (sRX),y
        ; ABA2 JMP track_fetch
        jmp track_fetch
flow_return:
        ; ABA5 LDD <$13,X
        ldy #100
        lda (sRX),y
        sta sB
        dey
        lda (sRX),y
        ; ABA8 STD <<2,X
        ldy #82
        sta (sRX),y
        iny
        lda sB
        sta (sRX),y
        ; ABAA JMP track_fetch
        jmp track_fetch
sndcmd_set_pitch_table2:
        ; ABAD LDA [<2,X]
        ldy #83
        lda (sRX),y
        sta sP
        dey
        lda (sRX),y
        sta sP+1
        lda (sP)
        ; ABB0 BNE pitch_table2_lookup
        bne pitch_table2_lookup
        ; ABB2 CLRA 
        cla
        ; ABB3 CLRB 
        stz sB
        ; ABB4 BRA pitch_table2_store
        bra pitch_table2_store
pitch_table2_lookup:
        ; ABB6 LSLA 
        asl a
        ; ABB7 LDU #pitch_table_ptrs
        ldx #<(pitch_table_ptrs-80)
        stx sRU
        ldx #>(pitch_table_ptrs-80)
        stx sRU+1
        ; ABBA LDD A,U
        tax
        clc
        adc #81
        tay
        txa
        lda (sRU),y
        sta sB
        dey
        lda (sRU),y
pitch_table2_store:
        ; ABBC STD <<$0B,X
        ldy #91
        sta (sRX),y
        iny
        lda sB
        sta (sRX),y
        ; ABBE JMP track_next_item
        jmp track_next_item
sndcmd_end:
        ; ABC1 CLRB 
        stz sB
        ; ABC2 JSR psg_set_volume
        jsr psg_set_volume
        ; ABC5 LDA #$FF
        lda #<($FF)
        ; ABC7 STA ,X
        ldy #80
        sta (sRX),y
        ; ABC9 RTS 
        rts
track_rest:
        ; ABCA JSR set_note_length
        jsr set_note_length
        ; ABCD CLRB 
        stz sB
        ; ABCE JSR psg_set_volume
        jsr psg_set_volume
        ; ABD1 LDD #$0001
        ldx #<($0001)
        stx sB
        lda #>($0001)
        ; ABD4 ADDD <<2,X
        ldy #83
        tax
        clc
        lda sB
        adc (sRX),y
        sta sB
        txa
        dey
        adc (sRX),y
        ; ABD6 STD <<2,X
        ldy #82
        sta (sRX),y
        iny
        lda sB
        sta (sRX),y
        ; ABD8 RTS 
        rts
track_note:
        ; ABD9 LDA snd_music_mode
        lda snd_music_mode
        ; ABDC BEQ note_lookup_period
        beq note_lookup_period
        ; ABDE BSR set_note_length
        jsr set_note_length
note_lookup_period:
        ; ABE0 LDB snd_byte
        ldx snd_byte
        stx sB
        ; ABE3 ANDB #$1F
        lda sB
        and #<($1F)
        sta sB
        ; ABE5 DECB 
        dec sB
        ; ABE6 LSLB 
        asl sB
        ; ABE7 LDU <<4,X
        ldy #85
        lda (sRX),y
        sec
        sbc #80
        sta sRU
        dey
        lda (sRX),y
        sbc #0
        sta sRU+1
        ; ABE9 LDD B,U
        jsr pitch_null
        tax
        lda sB
        clc
        adc #81
        tay
        txa
        lda (sRU),y
        sta sB
        dey
        lda (sRU),y
        ; ABEB STD snd_period
        sta snd_period
        ldx sB
        stx snd_period+1
        ; ABEE LDA snd_music_mode
        lda snd_music_mode
        ; ABF1 BEQ note_write_period
        beq note_write_period
        ; ABF3 LDB <<9,X
        ldy #89
        lda (sRX),y
        sta sB
        ; ABF5 BNE note_add_detune
        bne note_add_detune
        ; ABF7 LDB snd_period_b
        ldx snd_period_b
        stx sB
note_write_period:
        ; ABFA LDA snd_period
        lda snd_period
        ; ABFD JSR psg_write_period
        jsr psg_write_period
        ; AC00 LDB <<6,X
        ldy #86
        lda (sRX),y
        sta sB
        ; AC02 STB <<7,X
        ldy #87
        lda sB
        sta (sRX),y
        ; AC04 JSR psg_set_volume
        jsr psg_set_volume
        ; AC07 LDD #$0001
        ldx #<($0001)
        stx sB
        lda #>($0001)
        ; AC0A ADDD <<2,X
        ldy #83
        tax
        clc
        lda sB
        adc (sRX),y
        sta sB
        txa
        dey
        adc (sRX),y
        ; AC0C STD <<2,X
        ldy #82
        sta (sRX),y
        iny
        lda sB
        sta (sRX),y
        ; AC0E RTS 
        rts
note_add_detune:
        ; AC0F ADDB snd_period_b
        lda sB
        clc
        adc snd_period_b
        sta sB
        ; AC12 BRA note_write_period
        bra note_write_period
set_note_length:
        ; AC14 LDD #$01E0
        ldx #<($01E0)
        stx sB
        lda #>($01E0)
        ; AC17 ANDB snd_byte
        tax
        lda sB
        and snd_byte
        sta sB
        sax
        ; AC1A LSRB 
        lsr sB
        ; AC1B LSRB 
        lsr sB
        ; AC1C LSRB 
        lsr sB
        ; AC1D LSRB 
        lsr sB
        ; AC1E LSRB 
        lsr sB
        ; AC1F BRA note_length_count
        bra note_length_count
note_length_shift:
        ; AC21 LSLA 
        asl a
note_length_count:
        ; AC22 DECB 
        dec sB
        ; AC23 BNE note_length_shift
        bne note_length_shift
        ; AC25 STA ,X
        ldy #80
        sta (sRX),y
        ; AC27 RTS 
        rts
