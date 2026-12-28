* sound_command - starts at $A6E1

* ---- sound_poll_command: take snd_cmd. 0 stop all; $01-$17 effect; $20-$3F music
* parameter; $40-$50 music; bit7 ignored
sound_poll_command
        LDA    snd_cmd_pending          ; A6E1 b62831
        BEQ    sound_cmd_rts            ; A6E4 2775
        CLR    snd_cmd_pending          ; A6E6 7f2831
        LDA    snd_cmd                  ; A6E9 b62830
        BEQ    sound_stop_all           ; A6EC 27e2
        STA    snd_cmd_copy             ; A6EE b72846
        BITA   #$80                     ; A6F1 8580
        BNE    sound_cmd_rts            ; A6F3 2666
        BITA   #$40                     ; A6F5 8540
        BNE    sound_start_music        ; A6F7 2640
        BITA   #$20                     ; A6F9 8520
        BNE    sound_set_music_param    ; A6FB 2624
        CMPA   #$18                     ; A6FD 8118
        BCC    sound_cmd_rts            ; A6FF 245a
        LDA    snd_sfx_active           ; A701 b62838  effects $0C and $15 are not interrupted
        BEQ    sound_start_sfx          ; A704 270b
        LDA    snd_sfx_id               ; A706 b628f6
        CMPA   #$0C                     ; A709 810c
        BEQ    sound_cmd_rts            ; A70B 274e
        CMPA   #$15                     ; A70D 8115
        BEQ    sound_cmd_rts            ; A70F 274a
sound_start_sfx
        LDA    snd_cmd_copy             ; A711 b62846
        STA    snd_sfx_id               ; A714 b728f6
        LDU    #snd_sfx_active          ; A717 ce2838
        LDA    #$01                     ; A71A 8601
        CLRB                            ; A71C 5f
        STD    ,U                       ; A71D edc4
        BRA    sound_cmd_rts            ; A71F 203a
sound_set_music_param
        SUBA   #$20                     ; A721 8020
        LDX    #trk_music0              ; A723 8e2877  byte +$A of the four music channel records
        STA    <<$0A,X                  ; A726 a70a
        LDX    #trk_music1              ; A728 8e288c
        STA    <<$0A,X                  ; A72B a70a
        LDX    #trk_music2              ; A72D 8e28a1
        STA    <<$0A,X                  ; A730 a70a
        LDX    #trk_music3              ; A732 8e28b6
        STA    <<$0A,X                  ; A735 a70a
        BRA    sound_cmd_rts            ; A737 2022
sound_start_music
        LDA    snd_music_active         ; A739 b6283a
        BEQ    loc_A745                 ; A73C 2707
        LDA    snd_music_id             ; A73E b628f7
        CMPA   #$09                     ; A741 8109  music $09 is not interrupted
        BEQ    sound_cmd_rts            ; A743 2716
loc_A745
        CMPA   #$51                     ; A745 8151
        BCC    sound_cmd_rts            ; A747 2412
        LDA    snd_cmd_copy             ; A749 b62846
        SUBA   #$40                     ; A74C 8040
        STA    snd_music_id             ; A74E b728f7
        LDU    #snd_music_active        ; A751 ce283a
        LDA    #$02                     ; A754 8602
        CLRB                            ; A756 5f
        STD    ,U                       ; A757 edc4
        BRA    sound_cmd_rts            ; A759 2000
sound_cmd_rts
        RTS                             ; A75B 39
