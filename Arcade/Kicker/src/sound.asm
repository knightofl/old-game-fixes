* sound - starts at $A75C

* ---- nmi_handler: sound driver tick.
* NMI enable is dropped on entry and restored on exit (no re-entry). Reads a pending command,
* then advances the effect track (voice 1) and the four music tracks (voices 2..5).
* Track record ($15 bytes, X): +0 note ticks left ($FF = ended), +1 tempo prescaler,
* +2 stream pointer, +4 pitch table, +6 volume set by stream, +7 current volume,
* +8 envelope mode, +9 detune, +$A tempo reload, +$B second pitch table (effect voice),
* +$D noise flag, +$11/+$12 loop counter/active, +$13 subroutine return pointer.
nmi_handler
        LDA    <ctrl_shadow             ; A75C 961a
        ANDA   #$FD                     ; A75E 84fd
        STA    <ctrl_shadow             ; A760 971a
        STA    >IO_CTRL                 ; A762 b70000
        JSR    sound_poll_command       ; A765 bda6e1  take a pending command
        LDD    snd_sfx_active           ; A768 fc2838  A = snd_sfx_active, B = sfx_ready
        TSTB                            ; A76B 5d
        LBEQ   sfx_init_track           ; A76C 10270079
        TSTA                            ; A770 4d
        BEQ    nmi_music_slot           ; A771 2720
        CLR    snd_music_mode           ; A773 7f28fa  effect track: plain mode (no durations or envelope)
        LDA    #$01                     ; A776 8601
        STA    snd_voice                ; A778 b72844
        LDX    #trk_sfx                 ; A77B 8e284c
        JSR    track_tick_if_live       ; A77E bda85b
        TSTA                            ; A781 4d  non-zero = the track has ended
        BEQ    nmi_music_slot           ; A782 270f
        CLRA                            ; A784 4f
        CLRB                            ; A785 5f
        STD    snd_sfx_active           ; A786 fd2838
        BRA    nmi_music_slot           ; A789 2008
sfx_silence_voice
        JSR    silence_sfx_channels     ; A78B bda866  no effect wanted: mute its channels once
        LDA    #$01                     ; A78E 8601
        STA    sfx_ready                ; A790 b72839
nmi_music_slot
        LDD    snd_music_active         ; A793 fc283a  A = snd_music_active, B = music_ready
        TSTB                            ; A796 5d
        LBEQ   music_init_tracks        ; A797 1027007a
        TSTA                            ; A79B 4d
        BEQ    nmi_exit                 ; A79C 2741
        LDA    #$02                     ; A79E 8602  envelope / duration mode for music
        STA    snd_music_mode           ; A7A0 b728fa
        STA    snd_voice                ; A7A3 b72844
        LDX    #trk_music0              ; A7A6 8e2877
        JSR    track_tick_if_live       ; A7A9 bda85b
        LDA    #$03                     ; A7AC 8603
        STA    snd_voice                ; A7AE b72844
        LDX    #trk_music1              ; A7B1 8e288c
        JSR    track_tick_if_live       ; A7B4 bda85b
        LDA    #$04                     ; A7B7 8604
        STA    snd_voice                ; A7B9 b72844
        LDX    #trk_music2              ; A7BC 8e28a1
        JSR    track_tick_if_live       ; A7BF bda85b
        LDA    #$05                     ; A7C2 8605
        STA    snd_voice                ; A7C4 b72844
        LDX    #trk_music3              ; A7C7 8e28b6
        JSR    track_tick_if_live       ; A7CA bda85b
        TSTA                            ; A7CD 4d  only the result of the 4th track is tested
        BEQ    nmi_exit                 ; A7CE 270f
        CLRA                            ; A7D0 4f
        CLRB                            ; A7D1 5f
        STD    snd_music_active         ; A7D2 fd283a
        BRA    nmi_exit                 ; A7D5 2008
music_silence_voices
        JSR    silence_music_channels   ; A7D7 bda884
        LDA    #$01                     ; A7DA 8601
        STA    music_ready              ; A7DC b7283b
nmi_exit
        LDA    <ctrl_shadow             ; A7DF 961a  re-enable NMI
        ORA    #$02                     ; A7E1 8a02
        STA    <ctrl_shadow             ; A7E3 971a
        STA    >IO_CTRL                 ; A7E5 b70000
        RTI                             ; A7E8 3b
sfx_init_track
        TSTA                            ; A7E9 4d
        BEQ    sfx_silence_voice        ; A7EA 279f
        LDY    #trk_sfx_init            ; A7EC 108eadb8  copy the initial record (11 words)
        LDX    #trk_sfx                 ; A7F0 8e284c
        LDB    #$0B                     ; A7F3 c60b
sfx_init_copy
        LDU    ,Y++                     ; A7F5 eea1
        STU    ,X++                     ; A7F7 ef81
        DECB                            ; A7F9 5a
        BNE    sfx_init_copy            ; A7FA 26f9
        LDA    snd_sfx_id               ; A7FC b628f6  stream pointer = sfx_stream_table[snd_sfx_id]
        LSLA                            ; A7FF 48
        LDU    #sfx_stream_table        ; A800 cee51e
        LDY    #trk_sfx_ptr             ; A803 108e284e
        LEAU   A,U                      ; A807 33c6
        LDX    ,U                       ; A809 aec4
        STX    ,Y                       ; A80B afa4
        LDA    #$01                     ; A80D 8601
        STA    sfx_ready                ; A80F b72839
        JMP    nmi_music_slot           ; A812 7ea793
music_init_tracks
        TSTA                            ; A815 4d
        BEQ    music_silence_voices     ; A816 27bf
        LDY    #trk_music_init          ; A818 108eade2  copy four initial records ($2A words)
        LDX    #trk_music0              ; A81C 8e2877
        LDB    #$2A                     ; A81F c62a
music_init_copy
        LDU    ,Y++                     ; A821 eea1
        STU    ,X++                     ; A823 ef81
        DECB                            ; A825 5a
        BNE    music_init_copy          ; A826 26f9
        LDA    snd_music_id             ; A828 b628f7  music_stream_table entry = four stream pointers
        LSLA                            ; A82B 48
        LSLA                            ; A82C 48
        LSLA                            ; A82D 48
        LDU    #music_stream_table      ; A82E cee54e
        LDY    #trk_music0_ptr          ; A831 108e2879
        LEAU   A,U                      ; A835 33c6
        LDX    ,U++                     ; A837 aec1
        STX    ,Y                       ; A839 afa4
        LDY    #trk_music1_ptr          ; A83B 108e288e
        LDX    ,U++                     ; A83F aec1
        STX    ,Y                       ; A841 afa4
        LDY    #trk_music2_ptr          ; A843 108e28a3
        LDX    ,U++                     ; A847 aec1
        STX    ,Y                       ; A849 afa4
        LDY    #trk_music3_ptr          ; A84B 108e28b8
        LDX    ,U                       ; A84F aec4
        STX    ,Y                       ; A851 afa4
        LDA    #$01                     ; A853 8601
        STA    music_ready              ; A855 b7283b
        JMP    nmi_exit                 ; A858 7ea7df

* ---- X = track record. Returns A = $FF if the track has ended, else runs one tick and returns 0.
track_tick_if_live
        LDA    ,X                       ; A85B a684
        CMPA   #$FF                     ; A85D 81ff
        BEQ    track_ended              ; A85F 2704
        JSR    track_tick               ; A861 bdaa70
        CLRA                            ; A864 4f
track_ended
        RTS                             ; A865 39

* ---- mute the effect voice: SN2 tone 0, SN1 tone 2 and SN1 noise. Returns A = 0.
* The MUL pairs here and below only waste time between PSG writes.
silence_sfx_channels
        LDA    #$9F                     ; A866 869f  SN2 tone 0 off
        STA    IO_SN2_DATA              ; A868 b71000
        STA    IO_SN2_STROBE            ; A86B b70400
        MUL                             ; A86E 3d
        MUL                             ; A86F 3d
        LDA    #$DF                     ; A870 86df  SN1 tone 2 off
        STA    IO_SN1_DATA              ; A872 b70800
        STA    IO_SN1_STROBE            ; A875 b70300
        MUL                             ; A878 3d
        MUL                             ; A879 3d
        LDA    #$FF                     ; A87A 86ff  SN1 noise off
        STA    IO_SN1_DATA              ; A87C b70800
        STA    IO_SN1_STROBE            ; A87F b70300
        CLRA                            ; A882 4f
        RTS                             ; A883 39

* ---- mute the four music voices: SN2 tone 1, 2 (and SN2 noise) and SN1 tone 0, 1. Returns A = 0.
silence_music_channels
        LDA    #$BF                     ; A884 86bf
        STA    IO_SN2_DATA              ; A886 b71000
        STA    IO_SN2_STROBE            ; A889 b70400
        MUL                             ; A88C 3d
        MUL                             ; A88D 3d
        LDA    #$DF                     ; A88E 86df
        STA    IO_SN2_DATA              ; A890 b71000
        STA    IO_SN2_STROBE            ; A893 b70400
        MUL                             ; A896 3d
        MUL                             ; A897 3d
        LDA    #$FF                     ; A898 86ff
        STA    IO_SN2_DATA              ; A89A b71000
        STA    IO_SN2_STROBE            ; A89D b70400
        MUL                             ; A8A0 3d
        MUL                             ; A8A1 3d
        LDA    #$9F                     ; A8A2 869f
        STA    IO_SN1_DATA              ; A8A4 b70800
        STA    IO_SN1_STROBE            ; A8A7 b70300
        MUL                             ; A8AA 3d
        MUL                             ; A8AB 3d
        LDA    #$BF                     ; A8AC 86bf
        STA    IO_SN1_DATA              ; A8AE b70800
        STA    IO_SN1_STROBE            ; A8B1 b70300
        CLRA                            ; A8B4 4f
        RTS                             ; A8B5 39

* ---- write 16 bit period D to the tone channel of snd_voice (latch byte, then high bits).
* Voices 2,3 = SN2 channels 1,2; voices 4,5 = SN1 channels 0,1; voice 1 handled at A925.
psg_write_period
        STD    snd_period               ; A8B6 fd2832
        LDA    snd_voice                ; A8B9 b62844  voice number -> channel bits of the latch byte
        CMPA   #$01                     ; A8BC 8101
        BEQ    sfx_write_period         ; A8BE 2765
        CMPA   #$04                     ; A8C0 8104  voices 4,5 fold back to 1,2
        BCS    period_channel_bits      ; A8C2 2502
        SBCA   #$03                     ; A8C4 8203
period_channel_bits
        DECA                            ; A8C6 4a
        LSRA                            ; A8C7 44
        RORA                            ; A8C8 46
        RORA                            ; A8C9 46
        ORCC   #$01                     ; A8CA 1a01
        RORA                            ; A8CC 46
        ANDB   #$0F                     ; A8CD c40f
        STB    snd_period_lo            ; A8CF f72834
        ORA    snd_period_lo            ; A8D2 ba2834
        NOP                             ; A8D5 12
        LDB    snd_voice                ; A8D6 f62844
        CMPB   #$04                     ; A8D9 c104
        BCC    period_low_to_sn1        ; A8DB 240c
        STA    IO_SN2_DATA              ; A8DD b71000
        STA    IO_SN2_STROBE            ; A8E0 b70400
        NOP                             ; A8E3 12
        NOP                             ; A8E4 12
        NOP                             ; A8E5 12
        NOP                             ; A8E6 12
        BRA    period_high_byte         ; A8E7 200a
period_low_to_sn1
        STA    IO_SN1_DATA              ; A8E9 b70800
        STA    IO_SN1_STROBE            ; A8EC b70300
        NOP                             ; A8EF 12
        NOP                             ; A8F0 12
        NOP                             ; A8F1 12
        NOP                             ; A8F2 12
period_high_byte
        LDD    snd_period               ; A8F3 fc2832  second byte = period bits 4..9
        LSLB                            ; A8F6 58
        ROLA                            ; A8F7 49
        LSLB                            ; A8F8 58
        ROLA                            ; A8F9 49
        LSLB                            ; A8FA 58
        ROLA                            ; A8FB 49
        LSLB                            ; A8FC 58
        ROLA                            ; A8FD 49
        STD    snd_period               ; A8FE fd2832
        ANDA   #$3F                     ; A901 843f
        LDB    snd_voice                ; A903 f62844
        CMPB   #$04                     ; A906 c104
        BCC    period_high_to_sn1       ; A908 240b
        STA    IO_SN2_DATA              ; A90A b71000
        STA    IO_SN2_STROBE            ; A90D b70400
        NOP                             ; A910 12
        NOP                             ; A911 12
        NOP                             ; A912 12
        NOP                             ; A913 12
        RTS                             ; A914 39
period_high_to_sn1
        STA    IO_SN1_DATA              ; A915 b70800
        STA    IO_SN1_STROBE            ; A918 b70300
        NOP                             ; A91B 12
        NOP                             ; A91C 12
        NOP                             ; A91D 12
        NOP                             ; A91E 12
        RTS                             ; A91F 39
sfx_detune_period2
        ADDB   snd_period2_b            ; A920 fb2836
        BRA    sfx_period2_store        ; A923 2034

* ---- effect voice pitch: SN2 tone 0 plus SN1 tone 2 as a second oscillator.
* With the noise flag set only SN1 tone 2 is written (it then clocks the noise generator).
sfx_write_period
        LDA    trk_sfx_noise            ; A925 b62859  test for a noise effect
        LBNE   sfx_write_noise_clock    ; A928 1026008a
        LDA    #$80                     ; A92C 8680
        ANDB   #$0F                     ; A92E c40f
        STB    snd_period_lo            ; A930 f72834
        ORA    snd_period_lo            ; A933 ba2834
        STA    IO_SN2_DATA              ; A936 b71000
        STA    IO_SN2_STROBE            ; A939 b70400
        NOP                             ; A93C 12
        NOP                             ; A93D 12
        NOP                             ; A93E 12
        NOP                             ; A93F 12
        LDA    <<$0B,X                  ; A940 a60b  test for a separate pitch table of the second oscillator
        BEQ    sfx_period2_same         ; A942 2724
        LDB    snd_byte                 ; A944 f628f8
        ANDB   #$1F                     ; A947 c41f
        DECB                            ; A949 5a
        LSLB                            ; A94A 58
        LDU    <<$0B,X                  ; A94B ee0b
        LDD    B,U                      ; A94D ecc5
        STD    snd_period2              ; A94F fd2835
        LDB    <<9,X                    ; A952 e609  add the track detune to the low byte (no carry)
        BNE    sfx_detune_period2       ; A954 26ca
        LDB    snd_period2_b            ; A956 f62836
sfx_period2_store
        STD    snd_period2              ; A959 fd2835
        ANDB   #$0F                     ; A95C c40f
        STB    snd_period2_lo           ; A95E f72837
        LDA    #$C0                     ; A961 86c0
        ORA    snd_period2_lo           ; A963 ba2837
        BRA    sfx_period2_write_low    ; A966 2005
sfx_period2_same
        LDA    #$C0                     ; A968 86c0  no second table: same period value on SN1 tone 2 (one octave lower, slower chip clock)
        ORA    snd_period_lo            ; A96A ba2834
sfx_period2_write_low
        STA    IO_SN1_DATA              ; A96D b70800
        STA    IO_SN1_STROBE            ; A970 b70300
        NOP                             ; A973 12
        NOP                             ; A974 12
        NOP                             ; A975 12
        NOP                             ; A976 12
        LDD    snd_period               ; A977 fc2832
        LSLB                            ; A97A 58
        ROLA                            ; A97B 49
        LSLB                            ; A97C 58
        ROLA                            ; A97D 49
        LSLB                            ; A97E 58
        ROLA                            ; A97F 49
        LSLB                            ; A980 58
        ROLA                            ; A981 49
        STD    snd_period               ; A982 fd2832
        ANDA   #$3F                     ; A985 843f
        STA    IO_SN2_DATA              ; A987 b71000
        STA    IO_SN2_STROBE            ; A98A b70400
        NOP                             ; A98D 12
        NOP                             ; A98E 12
        NOP                             ; A98F 12
        NOP                             ; A990 12
        TFR    A,B                      ; A991 1f89
        LDA    <<$0B,X                  ; A993 a60b
        BEQ    sfx_period2_high_same    ; A995 2712
        LDD    snd_period2              ; A997 fc2835
        LSLB                            ; A99A 58
        ROLA                            ; A99B 49
        LSLB                            ; A99C 58
        ROLA                            ; A99D 49
        LSLB                            ; A99E 58
        ROLA                            ; A99F 49
        LSLB                            ; A9A0 58
        ROLA                            ; A9A1 49
        STD    snd_period2              ; A9A2 fd2835
        ANDA   #$3F                     ; A9A5 843f
        BRA    sfx_period2_high_write   ; A9A7 2002
sfx_period2_high_same
        TFR    B,A                      ; A9A9 1f98
sfx_period2_high_write
        STA    IO_SN1_DATA              ; A9AB b70800
        STA    IO_SN1_STROBE            ; A9AE b70300
        NOP                             ; A9B1 12
        NOP                             ; A9B2 12
        NOP                             ; A9B3 12
        NOP                             ; A9B4 12
        RTS                             ; A9B5 39
sfx_write_noise_clock
        LDA    #$C0                     ; A9B6 86c0
        ANDB   #$0F                     ; A9B8 c40f
        STB    snd_period_lo            ; A9BA f72834
        ORA    snd_period_lo            ; A9BD ba2834
        STA    IO_SN1_DATA              ; A9C0 b70800
        STA    IO_SN1_STROBE            ; A9C3 b70300
        MUL                             ; A9C6 3d
        MUL                             ; A9C7 3d
        MUL                             ; A9C8 3d
        MUL                             ; A9C9 3d
        LDD    snd_period               ; A9CA fc2832
        LSLB                            ; A9CD 58
        ROLA                            ; A9CE 49
        LSLB                            ; A9CF 58
        ROLA                            ; A9D0 49
        LSLB                            ; A9D1 58
        ROLA                            ; A9D2 49
        LSLB                            ; A9D3 58
        ROLA                            ; A9D4 49
        STD    snd_period               ; A9D5 fd2832
        ANDA   #$3F                     ; A9D8 843f
        STA    IO_SN1_DATA              ; A9DA b70800
        STA    IO_SN1_STROBE            ; A9DD b70300
        RTS                             ; A9E0 39

* ---- effect voice volume when it is a noise effect: SN1 noise attenuation. B = level 0..15.
psg_volume_noise
        LDA    #$F0                     ; A9E1 86f0
        LDU    #volume_to_atten         ; A9E3 ceaa60
        ANDB   #$0F                     ; A9E6 c40f
        LDB    B,U                      ; A9E8 e6c5
        STB    snd_att_nibble           ; A9EA f72847
        ORA    snd_att_nibble           ; A9ED ba2847
        STA    IO_SN1_DATA              ; A9F0 b70800
        STA    IO_SN1_STROBE            ; A9F3 b70300
        RTS                             ; A9F6 39

* ---- effect voice volume: SN2 tone 0 and SN1 tone 2 (or noise, see A9E1). B = level 0..15.
psg_volume_sfx
        LDA    trk_sfx_noise            ; A9F7 b62859
        BNE    psg_volume_noise         ; A9FA 26e5
        LDA    #$90                     ; A9FC 8690
        LDU    #volume_to_atten         ; A9FE ceaa60
        ANDB   #$0F                     ; AA01 c40f
        LDB    B,U                      ; AA03 e6c5
        STB    snd_att_nibble           ; AA05 f72847
        ORA    snd_att_nibble           ; AA08 ba2847
        STA    IO_SN2_DATA              ; AA0B b71000
        STA    IO_SN2_STROBE            ; AA0E b70400
        NOP                             ; AA11 12
        NOP                             ; AA12 12
        NOP                             ; AA13 12
        NOP                             ; AA14 12
        LDA    #$D0                     ; AA15 86d0
        ORA    snd_att_nibble           ; AA17 ba2847
        STA    IO_SN1_DATA              ; AA1A b70800
        STA    IO_SN1_STROBE            ; AA1D b70300
        NOP                             ; AA20 12
        NOP                             ; AA21 12
        NOP                             ; AA22 12
        NOP                             ; AA23 12
        RTS                             ; AA24 39

* ---- set the volume of snd_voice. B = level, 0 = silent, 15 = loudest.
psg_set_volume
        LDA    snd_voice                ; AA25 b62844
        DECA                            ; AA28 4a
        BEQ    psg_volume_sfx           ; AA29 27cc
        CMPA   #$03                     ; AA2B 8103
        BCS    volume_channel_bits      ; AA2D 2502  voices 4,5 fold back to SN1 channels 0,1
        SBCA   #$03                     ; AA2F 8203
volume_channel_bits
        LSRA                            ; AA31 44
        RORA                            ; AA32 46
        RORA                            ; AA33 46
        RORA                            ; AA34 46
        LDU    #volume_to_atten         ; AA35 ceaa60  level -> attenuation
        ANDB   #$0F                     ; AA38 c40f
        LDB    B,U                      ; AA3A e6c5
        STB    snd_att_nibble           ; AA3C f72847
        ORA    snd_att_nibble           ; AA3F ba2847
        NOP                             ; AA42 12
        LDB    snd_voice                ; AA43 f62844
        CMPB   #$04                     ; AA46 c104
        BCC    volume_to_sn1            ; AA48 240b
        STA    IO_SN2_DATA              ; AA4A b71000
        STA    IO_SN2_STROBE            ; AA4D b70400
        NOP                             ; AA50 12
        NOP                             ; AA51 12
        NOP                             ; AA52 12
        NOP                             ; AA53 12
        RTS                             ; AA54 39
volume_to_sn1
        STA    IO_SN1_DATA              ; AA55 b70800
        STA    IO_SN1_STROBE            ; AA58 b70300
        NOP                             ; AA5B 12
        NOP                             ; AA5C 12
        NOP                             ; AA5D 12
        NOP                             ; AA5E 12
psg_write_return
        RTS                             ; AA5F 39

* level 0..15 -> attenuation latch byte for channel 0 volume ($9F..$90); channel bits are ORed in
volume_to_atten
        FCB    $9F,$9E,$9D,$9C,$9B,$9A,$99,$98,$97,$96,$95,$94,$93,$92,$91,$90 ; AA60

* ---- one NMI tick of the track record at X.
* Stream byte: bits 7..5 = length code (note lasts 2^(code-1) units), bits 4..0 = pitch 1..30,
* 0 = rest, $1F = command selected by the top 3 bits (table AB04).
* Exceptions: $10 = noise control, other values below $1F = set volume.
* The effect track ignores the length code and reads one item per tempo period.
track_tick
        DEC    <<1,X                    ; AA70 6a01  tempo prescaler
        BNE    psg_write_return         ; AA72 26eb
        LDA    <<$0A,X                  ; AA74 a60a
        STA    <<1,X                    ; AA76 a701
        LDA    snd_music_mode           ; AA78 b628fa  envelope only for music
        BEQ    track_fetch              ; AA7B 2721
        LDA    <<8,X                    ; AA7D a608  mode 1 = no decay, 2 = decay every unit, other = every second unit
        CMPA   #$01                     ; AA7F 8101
        BEQ    track_count_note         ; AA81 2717
        CMPA   #$02                     ; AA83 8102
        BEQ    envelope_decay           ; AA85 2706
        LDA    #$01                     ; AA87 8601
        BITA   ,X                       ; AA89 a584
        BNE    track_count_note         ; AA8B 260d
envelope_decay
        DEC    <<7,X                    ; AA8D 6a07
        BPL    envelope_apply           ; AA8F 2a04
        LDB    #$00                     ; AA91 c600
        STB    <<7,X                    ; AA93 e707
envelope_apply
        LDB    <<7,X                    ; AA95 e607
        JSR    psg_set_volume           ; AA97 bdaa25
track_count_note
        DEC    ,X                       ; AA9A 6a84  return while the note is still sounding
        BNE    psg_write_return         ; AA9C 26c1
track_fetch
        LDA    [<2,X]                   ; AA9E a69802
        STA    snd_byte                 ; AAA1 b728f8
        ANDA   #$1F                     ; AAA4 841f
        LBEQ   track_rest               ; AAA6 10270120  rest
        CMPA   #$1F                     ; AAAA 811f
        BEQ    track_command            ; AAAC 2741  command byte
        LDA    snd_byte                 ; AAAE b628f8
        CMPA   #$10                     ; AAB1 8110  noise control
        BEQ    cmd_noise_control        ; AAB3 270b
        CMPA   #$1F                     ; AAB5 811f  length code 0: volume
        BCS    cmd_volume_byte          ; AAB7 2503
        JMP    track_note               ; AAB9 7eabd9
cmd_volume_byte
        STA    <<6,X                    ; AABC a706
        BRA    track_next_item          ; AABE 205f
cmd_noise_control
        STA    <<$0D,X                  ; AAC0 a70d  next byte = SN noise register value, or 0 to switch noise off
        LDD    #$0001                   ; AAC2 cc0001
        ADDD   <<2,X                    ; AAC5 e302
        STD    <<2,X                    ; AAC7 ed02
        LDA    [<2,X]                   ; AAC9 a69802
        BEQ    cmd_noise_off            ; AACC 2713
        STA    IO_SN1_DATA              ; AACE b70800
        STA    IO_SN1_STROBE            ; AAD1 b70300
        MUL                             ; AAD4 3d
        MUL                             ; AAD5 3d
        MUL                             ; AAD6 3d
        LDA    #$DF                     ; AAD7 86df  SN1 tone 2 is muted while it clocks the noise
        STA    IO_SN1_DATA              ; AAD9 b70800
        STA    IO_SN1_STROBE            ; AADC b70300
        BRA    track_next_item          ; AADF 203e
cmd_noise_off
        LDA    #$00                     ; AAE1 8600
        STA    <<$0D,X                  ; AAE3 a70d
        LDA    #$FF                     ; AAE5 86ff
        STA    IO_SN1_DATA              ; AAE7 b70800
        STA    IO_SN1_STROBE            ; AAEA b70300
        BRA    track_next_item          ; AAED 2030
track_command
        LDD    #$0001                   ; AAEF cc0001  command index = top three bits
        ADDD   <<2,X                    ; AAF2 e302
        STD    <<2,X                    ; AAF4 ed02
        LDB    snd_byte                 ; AAF6 f628f8
        ANDB   #$E0                     ; AAF9 c4e0
        LSRB                            ; AAFB 54
        LSRB                            ; AAFC 54
        LSRB                            ; AAFD 54
        LSRB                            ; AAFE 54
        LDU    #snd_cmd_table           ; AAFF ceab04
        JMP    [B,U]                    ; AB02 6ed5
snd_cmd_table
        FDB    sndcmd_set_pitch_table   ; AB04
        FDB    sndcmd_set_tempo         ; AB06
        FDB    sndcmd_set_volume        ; AB08
        FDB    sndcmd_set_envelope      ; AB0A
        FDB    sndcmd_set_detune        ; AB0C
        FDB    sndcmd_flow              ; AB0E
        FDB    sndcmd_set_pitch_table2  ; AB10
        FDB    sndcmd_end               ; AB12

* ---- command $1F nn: track pitch table = pitch_table_ptrs[nn] (transposition)
sndcmd_set_pitch_table
        LDA    [<2,X]                   ; AB14 a69802
        LSLA                            ; AB17 48
        LDU    #pitch_table_ptrs        ; AB18 ceac28
        LDD    A,U                      ; AB1B ecc6
        STD    <<4,X                    ; AB1D ed04
track_next_item
        LDD    #$0001                   ; AB1F cc0001
        ADDD   <<2,X                    ; AB22 e302
        STD    <<2,X                    ; AB24 ed02
        JMP    track_fetch              ; AB26 7eaa9e

* ---- command $3F nn: NMIs per time unit; also mutes SN2 tone 0 (noise track) or SN1 noise
sndcmd_set_tempo
        LDA    [<2,X]                   ; AB29 a69802
        STA    <<$0A,X                  ; AB2C a70a
        STA    <<1,X                    ; AB2E a701
        LDA    <<$0D,X                  ; AB30 a60d
        BEQ    tempo_mute_noise         ; AB32 270a
        LDA    #$9F                     ; AB34 869f
        STA    IO_SN2_DATA              ; AB36 b71000
        STA    IO_SN2_STROBE            ; AB39 b70400
        BRA    track_next_item          ; AB3C 20e1
tempo_mute_noise
        LDA    #$FF                     ; AB3E 86ff
        STA    IO_SN1_DATA              ; AB40 b70800
        STA    IO_SN1_STROBE            ; AB43 b70300
        BRA    track_next_item          ; AB46 20d7

* ---- command $7F nn: envelope mode
sndcmd_set_envelope
        LDA    [<2,X]                   ; AB48 a69802
        STA    <<8,X                    ; AB4B a708
        BRA    track_next_item          ; AB4D 20d0

* ---- command $9F nn: detune added to the low byte of each period
sndcmd_set_detune
        LDA    [<2,X]                   ; AB4F a69802
        STA    <<9,X                    ; AB52 a709
        BRA    track_next_item          ; AB54 20c9

* ---- command $5F nn: volume (level 0..15)
sndcmd_set_volume
        LDA    [<2,X]                   ; AB56 a69802
        STA    <<6,X                    ; AB59 a706
        STA    <<7,X                    ; AB5B a707
        BRA    track_next_item          ; AB5D 20c0

* ---- jump to a new stream pointer. No reference found (not in snd_cmd_table): apparently dead.
sndcmd_goto_unused
        LDD    [<2,X]                   ; AB5F ec9802
        STD    <<2,X                    ; AB62 ed02
        JMP    track_fetch              ; AB64 7eaa9e

* ---- command $BF op: op $20 aaaa = call, $30 = return (one level),
* other op = repeat count, followed by target: jump back that many times; 0 = jump forever.
sndcmd_flow
        LDU    <<2,X                    ; AB67 ee02
        LDA    ,U                       ; AB69 a6c4
        CMPA   #$20                     ; AB6B 8120
        BEQ    flow_call                ; AB6D 272a  call
        CMPA   #$30                     ; AB6F 8130
        BEQ    flow_return              ; AB71 2732  return
        LDA    <$11,X                   ; AB73 a68811  test for a repeat already running
        BNE    flow_loop_again          ; AB76 260c
        LDA    <$12,X                   ; AB78 a68812
        BNE    flow_loop_done           ; AB7B 2612
        LDA    ,U                       ; AB7D a6c4  count 0: endless loop
        BEQ    flow_jump                ; AB7F 2707
        STA    <$12,X                   ; AB81 a78812
flow_loop_again
        DECA                            ; AB84 4a
        STA    <$11,X                   ; AB85 a78811
flow_jump
        LDD    <<1,U                    ; AB88 ec41
        STD    <<2,X                    ; AB8A ed02
        JMP    track_fetch              ; AB8C 7eaa9e
flow_loop_done
        CLR    <$12,X                   ; AB8F 6f8812
        LEAU   <<3,U                    ; AB92 3343
        STU    <<2,X                    ; AB94 ef02
        JMP    track_fetch              ; AB96 7eaa9e
flow_call
        LEAU   <<1,U                    ; AB99 3341
        LDD    ,U++                     ; AB9B ecc1
        STD    <<2,X                    ; AB9D ed02
        STU    <$13,X                   ; AB9F ef8813
        JMP    track_fetch              ; ABA2 7eaa9e
flow_return
        LDD    <$13,X                   ; ABA5 ec8813
        STD    <<2,X                    ; ABA8 ed02
        JMP    track_fetch              ; ABAA 7eaa9e

* ---- command $DF nn: second pitch table of the effect voice (0 = none)
sndcmd_set_pitch_table2
        LDA    [<2,X]                   ; ABAD a69802
        BNE    pitch_table2_lookup      ; ABB0 2604
        CLRA                            ; ABB2 4f
        CLRB                            ; ABB3 5f
        BRA    pitch_table2_store       ; ABB4 2006
pitch_table2_lookup
        LSLA                            ; ABB6 48
        LDU    #pitch_table_ptrs        ; ABB7 ceac28
        LDD    A,U                      ; ABBA ecc6
pitch_table2_store
        STD    <<$0B,X                  ; ABBC ed0b
        JMP    track_next_item          ; ABBE 7eab1f

* ---- command $FF: end of stream; mute and mark the track ended
sndcmd_end
        CLRB                            ; ABC1 5f
        JSR    psg_set_volume           ; ABC2 bdaa25
        LDA    #$FF                     ; ABC5 86ff  $FF in the tick counter = ended
        STA    ,X                       ; ABC7 a784
        RTS                             ; ABC9 39
track_rest
        JSR    set_note_length          ; ABCA bdac14
        CLRB                            ; ABCD 5f
        JSR    psg_set_volume           ; ABCE bdaa25
        LDD    #$0001                   ; ABD1 cc0001
        ADDD   <<2,X                    ; ABD4 e302
        STD    <<2,X                    ; ABD6 ed02
        RTS                             ; ABD8 39
track_note
        LDA    snd_music_mode           ; ABD9 b628fa
        BEQ    note_lookup_period       ; ABDC 2702
        BSR    set_note_length          ; ABDE 8d34  music notes take a duration from the length code
note_lookup_period
        LDB    snd_byte                 ; ABE0 f628f8
        ANDB   #$1F                     ; ABE3 c41f
        DECB                            ; ABE5 5a
        LSLB                            ; ABE6 58
        LDU    <<4,X                    ; ABE7 ee04
        LDD    B,U                      ; ABE9 ecc5  period from the track pitch table
        STD    snd_period               ; ABEB fd2832
        LDA    snd_music_mode           ; ABEE b628fa
        BEQ    note_write_period        ; ABF1 2707
        LDB    <<9,X                    ; ABF3 e609  music: detune
        BNE    note_add_detune          ; ABF5 2618
        LDB    snd_period_b             ; ABF7 f62833
note_write_period
        LDA    snd_period               ; ABFA b62832
        JSR    psg_write_period         ; ABFD bda8b6
        LDB    <<6,X                    ; AC00 e606  restart the envelope
        STB    <<7,X                    ; AC02 e707
        JSR    psg_set_volume           ; AC04 bdaa25
        LDD    #$0001                   ; AC07 cc0001
        ADDD   <<2,X                    ; AC0A e302
        STD    <<2,X                    ; AC0C ed02
        RTS                             ; AC0E 39
note_add_detune
        ADDB   snd_period_b             ; AC0F fb2833
        BRA    note_write_period        ; AC12 20e6

* ---- ticks = 2^(code-1) from bits 7..5 of snd_byte (code 0 would give 0, i.e. 256 ticks)
set_note_length
        LDD    #$01E0                   ; AC14 cc01e0
        ANDB   snd_byte                 ; AC17 f428f8
        LSRB                            ; AC1A 54
        LSRB                            ; AC1B 54
        LSRB                            ; AC1C 54
        LSRB                            ; AC1D 54
        LSRB                            ; AC1E 54
        BRA    note_length_count        ; AC1F 2001
note_length_shift
        LSLA                            ; AC21 48
note_length_count
        DECB                            ; AC22 5a
        BNE    note_length_shift        ; AC23 26fc
        STA    ,X                       ; AC25 a784
        RTS                             ; AC27 39

* 50 pointers, entry n = period_table + 4*n, i.e. each step transposes by two entries.
* Only the first 50 point inside period_table; the highest index found in the streams is 45.
pitch_table_ptrs
        FDB    period_table             ; AC28
        FDB    pitch_01                 ; AC2A
        FDB    pitch_02                 ; AC2C
        FDB    pitch_03                 ; AC2E
        FDB    pitch_04                 ; AC30
        FDB    pitch_05                 ; AC32
        FDB    pitch_06                 ; AC34
        FDB    pitch_07                 ; AC36
        FDB    pitch_08                 ; AC38
        FDB    pitch_09                 ; AC3A
        FDB    pitch_10                 ; AC3C
        FDB    pitch_11                 ; AC3E
        FDB    pitch_12                 ; AC40
        FDB    pitch_13                 ; AC42
        FDB    pitch_14                 ; AC44
        FDB    pitch_15                 ; AC46
        FDB    pitch_16                 ; AC48
        FDB    pitch_17                 ; AC4A
        FDB    pitch_18                 ; AC4C
        FDB    pitch_19                 ; AC4E
        FDB    pitch_20                 ; AC50
        FDB    pitch_21                 ; AC52
        FDB    pitch_22                 ; AC54
        FDB    pitch_23                 ; AC56
        FDB    pitch_24                 ; AC58
        FDB    pitch_25                 ; AC5A
        FDB    pitch_26                 ; AC5C
        FDB    pitch_27                 ; AC5E
        FDB    pitch_28                 ; AC60
        FDB    pitch_29                 ; AC62
        FDB    pitch_30                 ; AC64
        FDB    pitch_31                 ; AC66
        FDB    pitch_32                 ; AC68
        FDB    pitch_33                 ; AC6A
        FDB    pitch_34                 ; AC6C
        FDB    pitch_35                 ; AC6E
        FDB    pitch_36                 ; AC70
        FDB    pitch_37                 ; AC72
        FDB    pitch_38                 ; AC74
        FDB    pitch_39                 ; AC76
        FDB    pitch_40                 ; AC78
        FDB    pitch_41                 ; AC7A
        FDB    pitch_42                 ; AC7C
        FDB    pitch_43                 ; AC7E
        FDB    pitch_44                 ; AC80
        FDB    pitch_45                 ; AC82
        FDB    pitch_46                 ; AC84
        FDB    pitch_47                 ; AC86
        FDB    pitch_48                 ; AC88
        FDB    pitch_49                 ; AC8A

* entries 50..99 of the pointer table: they point past period_table (not referenced by any stream)
        FDB    $ADB8,$ADBC,$ADC0,$ADC4,$ADC8,$ADCC,$ADCC,$ADD0 ; AC8C
        FDB    $ADD4,$ADD8,$ADDC,$ADE0,$ADE4,$ADE8,$ADEC,$ADF0 ; AC9C
        FDB    $ADF4,$ADF8,$ADFC,$AE00,$AE04,$AE08,$AE0C,$AE10 ; ACAC
        FDB    $AE14,$AE18,$AE1C,$AE20,$AE24,$AE28,$AE2C,$AE30 ; ACBC
        FDB    $AE34,$AE38,$AE3C,$AE40,$AE44,$AE48,$AE4C,$AE50 ; ACCC
        FDB    $AE54,$AE58,$AE5C,$AE60,$AE64,$AE68,$AE6C,$AE70 ; ACDC
        FDB    $AE74,$AE78              ; ACEC

* 100 tone periods (big endian). Semitone steps at first; $AD7E onward is a second run.
period_table
        FDB    $0434,$03F4              ; ACF0
pitch_01
        FDB    $03BC,$0386              ; ACF4
pitch_02
        FDB    $0353,$0324              ; ACF8
pitch_03
        FDB    $02F6,$02CC              ; ACFC
pitch_04
        FDB    $02A4,$027E              ; AD00
pitch_05
        FDB    $025A,$0238              ; AD04
pitch_06
        FDB    $0218,$01FA              ; AD08
pitch_07
        FDB    $01DE,$01C3              ; AD0C
pitch_08
        FDB    $01AA,$0192              ; AD10
pitch_09
        FDB    $017B,$0166              ; AD14
pitch_10
        FDB    $0152,$013F              ; AD18
pitch_11
        FDB    $012D,$011C              ; AD1C
pitch_12
        FDB    $010C,$00FD              ; AD20
pitch_13
        FDB    $00EF,$00E1              ; AD24
pitch_14
        FDB    $00D5,$00C9              ; AD28
pitch_15
        FDB    $00BE,$00B3              ; AD2C
pitch_16
        FDB    $00A9,$009F              ; AD30
pitch_17
        FDB    $0097,$008E              ; AD34
pitch_18
        FDB    $0086,$007F              ; AD38
pitch_19
        FDB    $0078,$0071              ; AD3C
pitch_20
        FDB    $006A,$0064              ; AD40
pitch_21
        FDB    $005F,$005A              ; AD44
pitch_22
        FDB    $0055,$0050              ; AD48
pitch_23
        FDB    $004B,$0047              ; AD4C
pitch_24
        FDB    $0043,$003F              ; AD50
pitch_25
        FDB    $003C,$0038              ; AD54
pitch_26
        FDB    $0035,$0032              ; AD58
pitch_27
        FDB    $002F,$002D              ; AD5C
pitch_28
        FDB    $002A,$0028              ; AD60
pitch_29
        FDB    $0026,$0024              ; AD64
pitch_30
        FDB    $0022,$001F              ; AD68
pitch_31
        FDB    $001D,$001C              ; AD6C
pitch_32
        FDB    $001A,$0019              ; AD70
pitch_33
        FDB    $0017,$0016              ; AD74
pitch_34
        FDB    $0015,$0013              ; AD78
pitch_35
        FDB    $0012,$001A              ; AD7C
pitch_36
        FDB    $0019,$0017              ; AD80
pitch_37
        FDB    $0016,$0015              ; AD84
pitch_38
        FDB    $0013,$0012              ; AD88
pitch_39
        FDB    $0011,$0010              ; AD8C
pitch_40
        FDB    $000F,$000E              ; AD90
pitch_41
        FDB    $000E,$000D              ; AD94
pitch_42
        FDB    $000C,$000B              ; AD98
pitch_43
        FDB    $000B,$000A              ; AD9C
pitch_44
        FDB    $0009,$0008              ; ADA0
pitch_45
        FDB    $0007,$0006              ; ADA4
pitch_46
        FDB    $0005,$0004              ; ADA8
pitch_47
        FDB    $0003,$0002              ; ADAC
pitch_48
        FDB    $0001,$0001              ; ADB0
pitch_49
        FDB    $0001,$0001              ; ADB4

* initial track records, $15 bytes each. Only the first 22 bytes are copied for the effect.
trk_sfx_init
        FCB    $01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; ADB8
        FCB    $01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; ADCD

* four initial music records are copied ($54 bytes); the remaining 42 bytes are not referenced
trk_music_init
        FCB    $01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; ADE2
        FCB    $01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; ADF7
        FCB    $01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; AE0C
        FCB    $01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; AE21
        FCB    $01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; AE36
        FCB    $01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; AE4B

* ---- queue the command string at U only if sound is wanted now:
* service switch on, or demo sounds on (demo_sound_flag), or a credited game running.
snd_request_if_allowed
        LDA    <dsw3                    ; AE60 962f
        BITA   #$04                     ; AE62 8504  DSW3 bit 2 = service mode
        BNE    snd_request              ; AE64 2608
        TST    <demo_sound_flag         ; AE66 0d42  demo sounds DIP
        BNE    snd_request              ; AE68 2604
        TST    <game_active             ; AE6A 0d1e
        BEQ    snd_request_skip         ; AE6C 2728

* ---- append command string at U to snd_queue; the last byte has bit 7 set.
snd_request
        LDY    <sndq_wr                 ; AE6E 109e16
snd_request_copy
        LDA    ,U+                      ; AE71 a6c0
        BITA   #$80                     ; AE73 8580
        BNE    snd_request_last         ; AE75 260e
        STA    ,Y+                      ; AE77 a7a0
        CMPY   #$2BBF                   ; AE79 108c2bbf
        BLS    snd_request_copy         ; AE7D 23f2
        LDY    #snd_queue               ; AE7F 108e2b80
        BRA    snd_request_copy         ; AE83 20ec
snd_request_last
        ANDA   #$7F                     ; AE85 847f
        STA    ,Y+                      ; AE87 a7a0
        CMPY   #$2BBF                   ; AE89 108c2bbf
        BLS    snd_request_done         ; AE8D 2304
        LDY    #snd_queue               ; AE8F 108e2b80
snd_request_done
        STY    <sndq_wr                 ; AE93 109f16
snd_request_skip
        RTS                             ; AE96 39

* ---- once per IRQ: hand one queued command to the NMI driver
snd_queue_to_nmi
        BSR    snd_queue_pop            ; AE97 8d0e
        BCS    snd_queue_to_nmi_end     ; AE99 250b
        STB    snd_cmd                  ; AE9B f72830
        CLR    snd_cmd_pending          ; AE9E 7f2831
        LDB    #$01                     ; AEA1 c601
        STB    snd_cmd_pending          ; AEA3 f72831
snd_queue_to_nmi_end
        RTS                             ; AEA6 39

* ---- B = next queued command; carry set if the queue is empty
snd_queue_pop
        LDX    <sndq_rd                 ; AEA7 9e18
        CMPX   <sndq_wr                 ; AEA9 9c16
        BEQ    snd_queue_empty          ; AEAB 270e
        LDB    ,X+                      ; AEAD e680
        CMPX   #$2BBF                   ; AEAF 8c2bbf
        BLS    snd_queue_pop_store      ; AEB2 2303
        LDX    #snd_queue               ; AEB4 8e2b80
snd_queue_pop_store
        STX    <sndq_rd                 ; AEB7 9f18
        CLRA                            ; AEB9 4f
        RTS                             ; AEBA 39
snd_queue_empty
        COMA                            ; AEBB 43
        RTS                             ; AEBC 39

* ---- request stubs, 6 bytes each (LDU string, JMP). The sound check steps through AEC3..AF9B.
* Command codes: 0 = stop all, $01-$17 effect, $20+n tempo of the music, $40+n music n.
snd_stop_all
        LDU    #sreq_stop               ; AEBD cef7f4
        JMP    snd_request_if_allowed   ; AEC0 7eae60

* The stubs from here to $AF9B must stay contiguous and 6 bytes each: the sound check page
* ($B77F-$B791) steps through them with LEAU 6,U. (Found by the relocation test.)
snd_sfx_05
        LDU    #sreq_sfx_05             ; AEC3 cef7f5
        JMP    snd_request_if_allowed   ; AEC6 7eae60

snd_sfx_12
        LDU    #sreq_sfx_12             ; AEC9 cef7f6
        JMP    snd_request_if_allowed   ; AECC 7eae60

snd_sfx_07
        LDU    #sreq_sfx_07             ; AECF cef7f7
        JMP    snd_request_if_allowed   ; AED2 7eae60

snd_stop_sfx_01
        LDU    #sreq_stop_sfx_01        ; AED5 cef7f8
        JMP    snd_request              ; AED8 7eae6e  unconditional: ignores the demo sound setting

snd_sfx_03
        LDU    #sreq_sfx_03             ; AEDB cef7fa
        JMP    snd_request_if_allowed   ; AEDE 7eae60

snd_stop_sfx_02
        LDU    #sreq_stop_sfx_02        ; AEE1 cef7fb
        JMP    snd_request_if_allowed   ; AEE4 7eae60

snd_sfx_0a
        LDU    #sreq_sfx_0a             ; AEE7 cef7fd
        JMP    snd_request_if_allowed   ; AEEA 7eae60

snd_sfx_06
        LDU    #sreq_sfx_06             ; AEED cef7fe
        JMP    snd_request_if_allowed   ; AEF0 7eae60
snd_sfx_09
        LDU    #sreq_sfx_09             ; AEF3 cef7ff
        JMP    snd_request_if_allowed   ; AEF6 7eae60

snd_sfx_10
        LDU    #sreq_sfx_10             ; AEF9 cef800
        JMP    snd_request_if_allowed   ; AEFC 7eae60

snd_sfx_0b
        LDU    #sreq_sfx_0b             ; AEFF cef801
        JMP    snd_request_if_allowed   ; AF02 7eae60

snd_sfx_07_b
        LDU    #sreq_sfx_07_b           ; AF05 cef802
        JMP    snd_request_if_allowed   ; AF08 7eae60

snd_sfx_0e
        LDU    #sreq_sfx_0e             ; AF0B cef803
        JMP    snd_request_if_allowed   ; AF0E 7eae60

snd_sfx_0d
        LDU    #sreq_sfx_0d             ; AF11 cef807
        JMP    snd_request_if_allowed   ; AF14 7eae60

snd_sfx_15
        LDU    #sreq_sfx_15             ; AF17 cef804
        JMP    snd_request_if_allowed   ; AF1A 7eae60

snd_sfx_16
        LDU    #sreq_sfx_16             ; AF1D cef805
        JMP    snd_request_if_allowed   ; AF20 7eae60

snd_sfx_08
        LDU    #sreq_sfx_08             ; AF23 cef806
        JMP    snd_request_if_allowed   ; AF26 7eae60

snd_sfx_04
        LDU    #sreq_sfx_04             ; AF29 cef808
        JMP    snd_request_if_allowed   ; AF2C 7eae60

snd_sfx_0c
        LDU    #sreq_sfx_0c             ; AF2F cef809
        JMP    snd_request_if_allowed   ; AF32 7eae60

snd_sfx_14
        LDU    #sreq_sfx_14             ; AF35 cef80a
        JMP    snd_request_if_allowed   ; AF38 7eae60

snd_sfx_0f
        LDU    #sreq_sfx_0f             ; AF3B cef80b
        JMP    snd_request_if_allowed   ; AF3E 7eae60
snd_sfx_17
        LDU    #sreq_sfx_17             ; AF41 cef80c
        JMP    snd_request_if_allowed   ; AF44 7eae60

snd_music_09
        LDU    #sreq_song_9             ; AF47 cef813
        JMP    snd_request_if_allowed   ; AF4A 7eae60

snd_stop_music_08
        LDU    #sreq_stop_song_8        ; AF4D cef80f
        JMP    snd_request_if_allowed   ; AF50 7eae60

snd_stop_music_06
        LDU    #sreq_stop_song_6        ; AF53 cef80d
        JMP    snd_request_if_allowed   ; AF56 7eae60

snd_music_0d
        LDU    #sreq_song_d             ; AF59 cef812
        JMP    snd_request_if_allowed   ; AF5C 7eae60

snd_music_04
        LDU    #sreq_song_4             ; AF5F cef811
        JMP    snd_request_if_allowed   ; AF62 7eae60

snd_music_0a
        LDU    #sreq_song_a             ; AF65 cef814
        JMP    snd_request_if_allowed   ; AF68 7eae60

snd_music_0f
        LDU    #sreq_song_f             ; AF6B cef815
        JMP    snd_request_if_allowed   ; AF6E 7eae60

snd_music_0e
        LDU    #sreq_song_e             ; AF71 cef816
        JMP    snd_request_if_allowed   ; AF74 7eae60

snd_music_0c
        LDU    #sreq_song_c             ; AF77 cef817
        JMP    snd_request_if_allowed   ; AF7A 7eae60

snd_music_01
        LDU    #sreq_song_1             ; AF7D cef818
        JMP    snd_request_if_allowed   ; AF80 7eae60

snd_music_0a_tempo7
        LDU    #sreq_song_a_tick7       ; AF83 cef819
        JMP    snd_request_if_allowed   ; AF86 7eae60

snd_music_0f_tempo7
        LDU    #sreq_song_f_tick7       ; AF89 cef81b
        JMP    snd_request_if_allowed   ; AF8C 7eae60

snd_music_0e_tempo4
        LDU    #sreq_song_e_tick4       ; AF8F cef81d
        JMP    snd_request_if_allowed   ; AF92 7eae60

snd_music_0c_tempo7
        LDU    #sreq_song_c_tick7       ; AF95 cef81f
        JMP    snd_request_if_allowed   ; AF98 7eae60

snd_music_01_tempo6
        LDU    #sreq_song_1_tick6       ; AF9B cef821
        JMP    snd_request_if_allowed   ; AF9E 7eae60
