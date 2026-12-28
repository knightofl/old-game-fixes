* selftest - starts at $B7E1

* ---- RAM test of X .. Y-1: four constant patterns, then an incrementing one.
* Carry set on mismatch. The end address is kept at $33A1 (stack area, tested separately).
ram_test_region
        CLRA                            ; B7E1 4f
ram_test_pattern
        TFR    X,U                      ; B7E2 1f13
        STY    ram_test_end             ; B7E4 10bf33a1
ram_test_pattern_loop
        STA    IO_WATCHDOG              ; B7E8 b70100
        STA    ,U                       ; B7EB a7c4
        CMPA   ,U+                      ; B7ED a1c0
        BNE    ram_test_failed          ; B7EF 261e
        CMPU   ram_test_end             ; B7F1 11b333a1
        BCS    ram_test_pattern_loop    ; B7F5 25f1
        ADDA   #$55                     ; B7F7 8b55
        CMPA   #$54                     ; B7F9 8154
        BNE    ram_test_pattern         ; B7FB 26e5
ram_test_ramp
        CLRA                            ; B7FD 4f
        TFR    X,U                      ; B7FE 1f13
ram_test_ramp_loop
        STA    ,U                       ; B800 a7c4
        CMPA   ,U+                      ; B802 a1c0
        BNE    ram_test_failed          ; B804 2609
        INCA                            ; B806 4c
        CMPU   ram_test_end             ; B807 11b333a1
        BCS    ram_test_ramp_loop       ; B80B 25f3
        CLRA                            ; B80D 4f
        RTS                             ; B80E 39
ram_test_failed
        COMA                            ; B80F 43
        RTS                             ; B810 39

* ---- the RAM at $33A0-$33FF failed: show the message, then run into reset again
ram_fail_restart
        LDA    #$FF                     ; B811 86ff
        STA    IO_SCROLL                ; B813 b72000
        LDU    #$1010                   ; B816 ce1010
        LDX    #VIDEORAM                ; B819 8e3c00
ram_fail_clear
        STU    ,X++                     ; B81C ef81
        CMPX   #$4000                   ; B81E 8c4000
        BCS    ram_fail_clear           ; B821 25f9
        CLRA                            ; B823 4f
        STA    IO_WATCHDOG              ; B824 b70100
        LDX    #vram_3E89               ; B827 8e3e89
        LDU    #txt_ram_check           ; B82A cefc47
        LDB    #$00                     ; B82D c600
ram_fail_msg1
        LDA    ,U+                      ; B82F a6c0
        BEQ    ram_fail_msg2_start      ; B831 270b
        STA    ,X                       ; B833 a784
        STB    >-$400,X                 ; B835 e789fc00
        LEAX   <-$20,X                  ; B839 3088e0
        BRA    ram_fail_msg1            ; B83C 20f1
ram_fail_msg2_start
        LDX    #vram_3E6B               ; B83E 8e3e6b
        LDU    #txt_ram1_bad            ; B841 cefc51
ram_fail_msg2
        LDA    ,U+                      ; B844 a6c0
        BEQ    reset                    ; B846 270b
        STA    ,X                       ; B848 a784
        STB    >-$400,X                 ; B84A e789fc00
        LEAX   <-$20,X                  ; B84E 3088e0
        BRA    ram_fail_msg2            ; B851 20f1

* ---- reset: silence both PSGs, delay, test RAM and ROM, then jump to game_start
reset   CLRA                            ; B853 4f
        STA    >IO_CTRL                 ; B854 b70000
        STA    IO_PALBANK               ; B857 b71800
        LDB    #$FF                     ; B85A c6ff
        STB    IO_SCROLL                ; B85C f72000
        LDA    #$9F                     ; B85F 869f  all channels of SN2 off
        STA    IO_SN2_DATA              ; B861 b71000
        STA    IO_SN2_STROBE            ; B864 b70400
        MUL                             ; B867 3d
        MUL                             ; B868 3d
        LDA    #$BF                     ; B869 86bf
        STA    IO_SN2_DATA              ; B86B b71000
        STA    IO_SN2_STROBE            ; B86E b70400
        MUL                             ; B871 3d
        MUL                             ; B872 3d
        LDA    #$DF                     ; B873 86df
        STA    IO_SN2_DATA              ; B875 b71000
        STA    IO_SN2_STROBE            ; B878 b70400
        MUL                             ; B87B 3d
        MUL                             ; B87C 3d
        LDA    #$FF                     ; B87D 86ff
        STA    IO_SN2_DATA              ; B87F b71000
        STA    IO_SN2_STROBE            ; B882 b70400
        MUL                             ; B885 3d
        MUL                             ; B886 3d
        LDA    #$9F                     ; B887 869f  all channels of SN1 off
        STA    IO_SN1_DATA              ; B889 b70800
        STA    IO_SN1_STROBE            ; B88C b70300
        MUL                             ; B88F 3d
        MUL                             ; B890 3d
        LDA    #$BF                     ; B891 86bf
        STA    IO_SN1_DATA              ; B893 b70800
        STA    IO_SN1_STROBE            ; B896 b70300
        MUL                             ; B899 3d
        MUL                             ; B89A 3d
        LDA    #$DF                     ; B89B 86df
        STA    IO_SN1_DATA              ; B89D b70800
        STA    IO_SN1_STROBE            ; B8A0 b70300
        MUL                             ; B8A3 3d
        MUL                             ; B8A4 3d
        LDA    #$FF                     ; B8A5 86ff
        STA    IO_SN1_DATA              ; B8A7 b70800
        STA    IO_SN1_STROBE            ; B8AA b70300
        MUL                             ; B8AD 3d
        MUL                             ; B8AE 3d
        LDB    IO_DSW3                  ; B8AF f60600  flip screen DIP
        COMB                            ; B8B2 53
        BITB   #$01                     ; B8B3 c501
        BEQ    reset_delay              ; B8B5 2705
        LDA    #$01                     ; B8B7 8601
        STA    >IO_CTRL                 ; B8B9 b70000
reset_delay
        LDX    #$0000                   ; B8BC 8e0000
reset_delay_loop
        STA    IO_WATCHDOG              ; B8BF b70100
        MUL                             ; B8C2 3d
        MUL                             ; B8C3 3d
        LEAX   <<-1,X                   ; B8C4 301f
        BNE    reset_delay_loop         ; B8C6 26f7
        LDS    #$3400                   ; B8C8 10ce3400
        LDA    #$2A                     ; B8CC 862a
        TFR    A,DP                     ; B8CE 1f8b
        CLRA                            ; B8D0 4f
stack_ram_pattern
        LDX    #spr33A0_on              ; B8D1 8e33a0
stack_ram_pattern_loop
        STA    IO_WATCHDOG              ; B8D4 b70100  test $33A0-$33FF first, without using the stack
        STA    ,X                       ; B8D7 a784
        CMPA   ,X+                      ; B8D9 a180
        LBNE   ram_fail_restart         ; B8DB 1026ff32
        CMPX   #$3400                   ; B8DF 8c3400
        BCS    stack_ram_pattern_loop   ; B8E2 25f0
        ADDA   #$55                     ; B8E4 8b55
        CMPA   #$54                     ; B8E6 8154
        BNE    stack_ram_pattern        ; B8E8 26e7
        LDX    #spr33A0_on              ; B8EA 8e33a0
        CLRA                            ; B8ED 4f
stack_ram_ramp_loop
        STA    ,X                       ; B8EE a784
        CMPA   ,X+                      ; B8F0 a180
        LBNE   ram_fail_restart         ; B8F2 1026ff1b
        INCA                            ; B8F6 4c
        CMPX   #$3400                   ; B8F7 8c3400
        BCS    stack_ram_ramp_loop      ; B8FA 25f2
        LDX    #SPRITERAM1              ; B8FC 8e3000  results: $33A6 = $3000 block, $33A7 = $2800 block, $33A8 = $3800 block (1 = bad)
        LDY    #spr33A0_on              ; B8FF 108e33a0
        JSR    ram_test_region          ; B903 bdb7e1
        LDB    #$01                     ; B906 c601
        BCS    selftest_flag_3000       ; B908 2501
        CLRB                            ; B90A 5f
selftest_flag_3000
        STB    spr33A0_y                ; B90B f733a6
        LDX    #SPRITERAM0              ; B90E 8e2800
        LDY    #other_player_end        ; B911 108e2c00
        JSR    ram_test_region          ; B915 bdb7e1
        LDB    #$01                     ; B918 c601
        BCS    selftest_flag_2800       ; B91A 2501
        CLRB                            ; B91C 5f
selftest_flag_2800
        STB    ram_2800_bad             ; B91D f733a7
        LDX    #COLORRAM                ; B920 8e3800
        LDY    #$4000                   ; B923 108e4000
        JSR    ram_test_region          ; B927 bdb7e1
        LDB    #$01                     ; B92A c601
        BCS    selftest_flag_3800       ; B92C 2501
        CLRB                            ; B92E 5f
selftest_flag_3800
        STB    spr33A0_code             ; B92F f733a8
        JSR    clear_screen             ; B932 bdb7af
        LDX    #SPRITERAM0              ; B935 8e2800
        LDU    #$0000                   ; B938 ce0000
selftest_clear_a
        STU    ,X++                     ; B93B ef81
        CMPX   #$2830                   ; B93D 8c2830
        BCS    selftest_clear_a         ; B940 25f9
        LDA    #$00                     ; B942 8600
        STA    >text_attr               ; B944 b72a60
        LDB    #$08                     ; B947 c608
        JSR    task_print_string        ; B949 bd6f5f  print message 8: RAM check screen
        LDX    #vram_3DCB               ; B94C 8e3dcb
        LDU    #spr33A0_y               ; B94F ce33a6
selftest_ram_result_loop
        LDA    ,U+                      ; B952 a6c0
        BEQ    selftest_ram_result_next ; B954 270d
        LDD    #$1211                   ; B956 cc1211
        STA    ,X                       ; B959 a784
        STB    <-$20,X                  ; B95B e788e0
        LDA    #$14                     ; B95E 8614
        STA    <-$40,X                  ; B960 a788c0
selftest_ram_result_next
        LEAX   <<2,X                    ; B963 3002
        CMPX   #$3DD1                   ; B965 8c3dd1
        BCS    selftest_ram_result_loop ; B968 25e8
        JSR    selftest_delay           ; B96A bdba2e
        CLRA                            ; B96D 4f
        CLRB                            ; B96E 5f
        LDX    #SPRITERAM0              ; B96F 8e2800
selftest_clear_b
        STD    ,X++                     ; B972 ed81
        CMPX   #$2830                   ; B974 8c2830
        BCS    selftest_clear_b         ; B977 25f9
        STA    IO_WATCHDOG              ; B979 b70100
        JSR    clear_screen             ; B97C bdb7af
        STA    IO_WATCHDOG              ; B97F b70100
        LDD    #$0010                   ; B982 cc0010
        LDX    #flyby_sprite2           ; B985 8e3300
selftest_clear_flags
        STA    ,X+                      ; B988 a780
        DECB                            ; B98A 5a
        BNE    selftest_clear_flags     ; B98B 26fb
        LDU    #rom_checksum_tbl        ; B98D cefc63  ROM checksums: expected 16 bit byte sums at $FC63
        LDX    #$2000                   ; B990 8e2000  $6000-$7FFF
        LDY    #$8000                   ; B993 108e8000
        JSR    rom_sum_down             ; B997 bdba01
        CMPD   ,U++                     ; B99A 10a3c1
        BEQ    selftest_rom2            ; B99D 2706
        INC    spr3300_x                ; B99F 7c3304  rom1_bad (first ROM $6000-$7FFF wrong), record area reused by the self-test
        INC    bad_rom_count            ; B9A2 7c330a
selftest_rom2
        LDY    #$C000                   ; B9A5 108ec000  $8000-$BFFF
        JSR    rom_sum_16k              ; B9A9 bdb9fe
        CMPD   ,U++                     ; B9AC 10a3c1
        BEQ    selftest_rom3            ; B9AF 2706
        INC    rom2_bad                 ; B9B1 7c3305
        INC    bad_rom_count            ; B9B4 7c330a
selftest_rom3
        LDY    #$0000                   ; B9B7 108e0000  $C000-$FFFF
        JSR    rom_sum_16k              ; B9BB bdb9fe
        CMPD   ,U                       ; B9BE 10a3c4
        BEQ    selftest_rom_report      ; B9C1 2706
        INC    spr3300_y                ; B9C3 7c3306  rom3_bad ($C000-$FFFF wrong)
        INC    bad_rom_count            ; B9C6 7c330a
selftest_rom_report
        LDA    #$00                     ; B9C9 8600
        STA    >text_attr               ; B9CB b72a60
        LDB    #$09                     ; B9CE c609  print message 9: ROM check screen
        JSR    task_print_string        ; B9D0 bd6f5f
        LDA    spr3300_x                ; B9D3 b63304
        BEQ    selftest_rom2_report     ; B9D6 2705
        LDX    #vram_3DCB               ; B9D8 8e3dcb
        BSR    print_bad                ; B9DB 8d32
selftest_rom2_report
        LDA    rom2_bad                 ; B9DD b63305
        BEQ    selftest_rom3_report     ; B9E0 2705
        LDX    #vram_3DCD               ; B9E2 8e3dcd
        BSR    print_bad                ; B9E5 8d28
selftest_rom3_report
        LDA    spr3300_y                ; B9E7 b63306
        BEQ    selftest_rom_wait        ; B9EA 2705
        LDX    #vram_3DCF               ; B9EC 8e3dcf
        BSR    print_bad                ; B9EF 8d1e
selftest_rom_wait
        JSR    selftest_delay           ; B9F1 bdba2e
        LDA    bad_rom_count            ; B9F4 b6330a
        LBNE   reset                    ; B9F7 1026fe58  any bad ROM: start over
        JMP    selftest_done            ; B9FB 7eba1d

rom_sum_16k
        LDX    #$4000                   ; B9FE 8e4000

* ---- D = 16 bit sum of X bytes below Y (watchdog kicked)
rom_sum_down
        CLRA                            ; BA01 4f
        CLRB                            ; BA02 5f
rom_sum_loop
        STA    IO_WATCHDOG              ; BA03 b70100
        ADDB   ,-Y                      ; BA06 eba2
        ADCA   #$00                     ; BA08 8900
        LEAX   <<-1,X                   ; BA0A 301f
        BNE    rom_sum_loop             ; BA0C 26f5
        RTS                             ; BA0E 39

* ---- write "BAD" at video address X
print_bad
        LDD    #$1211                   ; BA0F cc1211
        STA    ,X                       ; BA12 a784
        STB    <-$20,X                  ; BA14 e788e0
        LDA    #$14                     ; BA17 8614
        STA    <-$40,X                  ; BA19 a788c0
        RTS                             ; BA1C 39
selftest_done
        LDA    IO_DSW3                  ; BA1D b60600
        COMA                            ; BA20 43
        CLRB                            ; BA21 5f
        BITA   #$04                     ; BA22 8504  service switch on: start in test mode
        BEQ    selftest_start_game      ; BA24 2702
        LDB    #$03                     ; BA26 c603
selftest_start_game
        STB    boot_main_state          ; BA28 f733ff
        JMP    game_start               ; BA2B 7e6000

selftest_delay
        LDX    #$0000                   ; BA2E 8e0000
selftest_delay_loop
        STA    IO_WATCHDOG              ; BA31 b70100
        MUL                             ; BA34 3d
        MUL                             ; BA35 3d
        LEAX   <<-1,X                   ; BA36 301f
        BNE    selftest_delay_loop      ; BA38 26f7
        RTS                             ; BA3A 39
