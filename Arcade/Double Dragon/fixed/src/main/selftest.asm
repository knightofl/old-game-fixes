* selftest - starts at $B77C

* Wait A frames. In: A frames. Out: A = 0, B kept
delay_frames
        PSHS   B                        ; B77C 3404
loc_B77E
        BSR    wait_vblank              ; B77E 8d1b  one VBLANK pulse per turn
        BSR    wait_vblank_end          ; B780 8d11  and its end, so one frame per turn
        DECA                            ; B782 4a
        BNE    loc_B77E                 ; B783 26f9
        PULS   B,PC                     ; B785 3584

* Same as delay_frames but keeps all registers. No caller: left over
delay_frames_saved
        PSHS   U,Y,X,B,A                ; B787 3476  no code refers to this routine
loc_B789
        BSR    wait_vblank              ; B789 8d10  one VBLANK pulse per turn
        BSR    wait_vblank_end          ; B78B 8d06
        DEC    ,S                       ; B78D 6ae4  counts the A on the stack
        BNE    loc_B789                 ; B78F 26f8
        PULS   A,B,X,Y,U,PC             ; B791 35f6

* Wait until the VBLANK input (IO_EXTRA b3) is 0. Changes B
wait_vblank_end
        LDB    IO_EXTRA                 ; B793 f63802
        ANDB   #$08                     ; B796 c408
        BNE    wait_vblank_end          ; B798 26f9
        RTS                             ; B79A 39

* Wait until the VBLANK input is 1. Changes B
wait_vblank
        LDB    IO_EXTRA                 ; B79B f63802
        ANDB   #$08                     ; B79E c408
        BEQ    wait_vblank              ; B7A0 27f9
        RTS                             ; B7A2 39

* Five bytes nobody refers to; as code: TST <$53 / BNE back to the TST / RTS, a wait for zero in $53, which this program never uses
        FCB    $0D,$53,$26,$FC,$39      ; B7A3

* Wait one frame, B kept. No caller: left over
wait_frame
        PSHS   B                        ; B7A8 3404  no code refers to this routine
        BSR    wait_vblank              ; B7AA 8def
        BSR    wait_vblank_end          ; B7AC 8de5
        PULS   B,PC                     ; B7AE 3584

* Bank 3 $700C: move and draw the bullets (item kind $0F) of the last boss, mission 3 only
b3_item0f_update
        LDA    <bank_shadow             ; B7B0 963a
        ORA    #$60                     ; B7B2 8a60  b6, b5: bank 3
        STA    <bank_shadow             ; B7B4 973a
        STA    IO_BANKSWITCH            ; B7B6 b73808
        JSR    b3_bullet_update         ; B7B9 bd6c0f
        JSR    bank0_select             ; B7BC bdfc8f  back to bank 0
        RTS                             ; B7BF 39

* Bank 3 $715E: the ending, active in mission 3 with one player at exit step 2. Out: B = 0 when active, 1 when not
b3_ending_update
        LDA    <bank_shadow             ; B7C0 963a
        ORA    #$60                     ; B7C2 8a60  bank 3
        STA    <bank_shadow             ; B7C4 973a
        STA    IO_BANKSWITCH            ; B7C6 b73808
        JSR    b3_ending                ; B7C9 bd6c15
        PSHS   CC                       ; B7CC 3401  the flags survive the bank change; B is the result
        JSR    bank0_select             ; B7CE bdfc8f
        PULS   CC,PC                    ; B7D1 3581

* Bank 3 $74E7: the woman in the last hall (record $096B): places her when cam_x reaches $1900, then updates her
b3_ending_object_update
        LDA    <bank_shadow             ; B7D3 963a
        ORA    #$60                     ; B7D5 8a60  bank 3
        STA    <bank_shadow             ; B7D7 973a
        STA    IO_BANKSWITCH            ; B7D9 b73808
        JSR    b3_end_npc               ; B7DC bd6c18
        JSR    bank0_select             ; B7DF bdfc8f
        RTS                             ; B7E2 39

* Bank 5 $68A2: object X touched by a bullet (item kind $0F): reaction and loss of energy. The flags on return are those of the bank restore, not a result of the routine
* The only caller is the jump attack of enemy type 3 ($AC1D), which is planned in mission 1 only (b5:4609), where there are no bullets
b5_item0f_hit
        JSR    bank5_or                 ; B7E3 bdfc82  not seen in play: that attack is hardly ever chosen
        JSR    v_object_bullet_contact  ; B7E6 bd40ab
        PSHS   CC                       ; B7E9 3401  keep the result flags
        JSR    bank0_select             ; B7EB bdfc8f
        PULS   CC,PC                    ; B7EE 3581

* Bank 3 $752B: the blinking markers above the players at the start of a mission (records $09AD and $09CE)
b3_player_markers
        LDA    <bank_shadow             ; B7F0 963a
        ORA    #$60                     ; B7F2 8a60  bank 3
        STA    <bank_shadow             ; B7F4 973a
        STA    IO_BANKSWITCH            ; B7F6 b73808
        JSR    b3_markers               ; B7F9 bd6c1b
        LDA    <bank_shadow             ; B7FC 963a
        ANDA   #$1F                     ; B7FE 841f  bank 0
        STA    <bank_shadow             ; B800 973a
        STA    IO_BANKSWITCH            ; B802 b73808
        RTS                             ; B805 39

* Bank 5 $7537: enemy X waits before its attack, +$3F counts down. Out: carry set = attack now, clear = wait or the target has left
b5_attack_wait
        JSR    bank5_or                 ; B806 bdfc82
        JSR    v_attack_wait            ; B809 bd40c6
        PSHS   CC                       ; B80C 3401  keep the carry
        JSR    bank0_select             ; B80E bdfc8f
        PULS   CC,PC                    ; B811 3581

* Power-on test: work RAM 0000-0FFF, the three ROMs of the bank window, the fixed ROM, the sprite CPU. Entered by a jump from reset.
* The results are only printed: the game starts with bad RAM or ROM all the same, only a wrong answer of the sprite CPU stops it
selftest
        LDU    <bank_shadow             ; B813 de3a  U keeps $3A/$3B because the RAM test destroys them
        LDX    #$0000                   ; B815 8e0000  first byte of the work RAM
        LDY    #selftest_ram_patterns   ; B818 108eb90b
loc_B81C
        LDB    #$03                     ; B81C c603  4 patterns per byte: $AA, $99, $44, $00, so the RAM is clear afterwards
loc_B81E
        LDA    B,Y                      ; B81E a6a5  write four patterns to each byte and read them back
        STA    ,X                       ; B820 a784  write ...
        LDA    ,X                       ; B822 a684  ... and read back
        CMPA   B,Y                      ; B824 a1a5  a wrong value read back
        BNE    loc_B836                 ; B826 260e
        DECB                            ; B828 5a  next pattern
        BPL    loc_B81E                 ; B829 2af3
        LEAX   <<1,X                    ; B82B 3001  next byte
        CMPX   #$1000                   ; B82D 8c1000  end of the work RAM
        BNE    loc_B81C                 ; B830 26ea
        LDB    #$00                     ; B832 c600  0 = OK, 1 = ERROR
        BRA    loc_B838                 ; B834 2002
loc_B836
        LDB    #$01                     ; B836 c601  only with a bad RAM chip
loc_B838
        LDA    #$00                     ; B838 8600  screen line 0
        STU    <bank_shadow             ; B83A df3a  put bank_shadow back
        JSR    far_flip_screen_set      ; B83C bdfea1  sets b2 of the bank register again, the RAM test has cleared its shadow
        JSR    selftest_print           ; B83F bdb910  line 0: WORK RAM
        CLR    <tmp2                    ; B842 0f02  tmp2 = ROM number 0-2
        LDA    <bank_shadow             ; B844 963a
        ANDA   #$1F                     ; B846 841f  bank 0
        STA    <bank_shadow             ; B848 973a
loc_B84A
        CLR    <tmp0                    ; B84A 0f00  sum of this ROM
        CLR    <tmp1                    ; B84C 0f01  tmp1 = bank inside this ROM, two of $4000 bytes
loc_B84E
        LDX    #$4000                   ; B84E 8e4000  bank window $4000-$7FFF
        LDA    <bank_shadow             ; B851 963a
        STA    IO_BANKSWITCH            ; B853 b73808
loc_B856
        LDA    ,X+                      ; B856 a680  8 bit sum of the whole ROM
        ADDA   <tmp0                    ; B858 9b00
        STA    <tmp0                    ; B85A 9700  keep the sum
        CMPX   #$8000                   ; B85C 8c8000  end of the window
        BNE    loc_B856                 ; B85F 26f5
        INC    <tmp1                    ; B861 0c01
        LDA    <bank_shadow             ; B863 963a  bank number is in b7-b5
        ADDA   #$20                     ; B865 8b20  next bank
        STA    <bank_shadow             ; B867 973a
        LDA    <tmp1                    ; B869 9601
        CMPA   #$02                     ; B86B 8102  both banks of this ROM
        BNE    loc_B84E                 ; B86D 26df
        LDY    #rom_checksums           ; B86F 108effe0  expected sums, one byte per ROM (at $FFE0)
        LDB    <tmp2                    ; B873 d602
        LDA    <tmp0                    ; B875 9600
        CMPA   B,Y                      ; B877 a1a5  sum as expected
        BEQ    loc_B87F                 ; B879 2704
        LDB    #$01                     ; B87B c601  only with a bad ROM
        BRA    loc_B881                 ; B87D 2002
loc_B87F
        LDB    #$00                     ; B87F c600  OK
loc_B881
        INC    <tmp2                    ; B881 0c02  the line number is the ROM number + 1
        LDA    <tmp2                    ; B883 9602
        JSR    selftest_print           ; B885 bdb910  lines 1-3: ROM 1 to ROM 3
        LDA    <tmp2                    ; B888 9602
        CMPA   #$03                     ; B88A 8103  three ROMs
        BNE    loc_B84A                 ; B88C 26bc
        LDX    #reset                   ; B88E 8e8000  fixed ROM, 8000-DFFF only
        CLR    <tmp0                    ; B891 0f00  the sum starts again
loc_B893
        LDA    ,X+                      ; B893 a680
        ADDA   <tmp0                    ; B895 9b00
        STA    <tmp0                    ; B897 9700
        CMPX   #selftest_sum_end        ; B899 8ce000  $E000: the second half with the sums at $FFE0 is not tested
        BNE    loc_B893                 ; B89C 26f5
        LDB    #$00                     ; B89E c600  OK
        LDY    #rom_checksums           ; B8A0 108effe0
        LDA    <tmp0                    ; B8A4 9600
        CMPA   <<3,Y                    ; B8A6 a123  expected sum of the fixed ROM
        BEQ    loc_B8AC                 ; B8A8 2702
        LDB    #$01                     ; B8AA c601  only with a bad ROM
loc_B8AC
        LDA    #$04                     ; B8AC 8604
        JSR    selftest_print           ; B8AE bdb910  line 4: ROM 4
        CLR    sub_done                 ; B8B1 7f0e3e  reset the answer flag
        LDA    <bank_shadow             ; B8B4 963a
        ORA    #$10                     ; B8B6 8a10  halt the sprite CPU
        STA    <bank_shadow             ; B8B8 973a
        STA    IO_BANKSWITCH            ; B8BA b73808
loc_B8BD
        LDA    IO_EXTRA                 ; B8BD b63802  wait until it is halted (IO_EXTRA b4 = 0)
        ANDA   #$10                     ; B8C0 8410
        BNE    loc_B8BD                 ; B8C2 26f9  not halted yet
        LDA    <bank_shadow             ; B8C4 963a  let it run again
        ANDA   #$EF                     ; B8C6 84ef  and let it run again
        STA    <bank_shadow             ; B8C8 973a
        STA    IO_BANKSWITCH            ; B8CA b73808
loc_B8CD
        LDA    IO_EXTRA                 ; B8CD b63802  wait until it runs again
        ANDA   #$10                     ; B8D0 8410  b4 = 1: it runs
        BEQ    loc_B8CD                 ; B8D2 27f9
        STA    IO_SUB_NMI               ; B8D4 b7380f  NMI to the sprite CPU
loc_B8D7
        TST    sub_done                 ; B8D7 7d0e3e  no time limit: a dead sprite CPU stops the program here without a message
        BEQ    loc_B8D7                 ; B8DA 27fb
        JSR    sub_cpu_halt_wait        ; B8DC bd8a8c  halt it to read the shared RAM
        LDA    com_ram                  ; B8DF b62000  first byte of the shared RAM
        CMPA   #$84                     ; B8E2 8184  the sprite CPU leaves $84 in the shared RAM when it is fine
        BEQ    loc_B8F0                 ; B8E4 270a
        LDA    #$05                     ; B8E6 8605  only when the sprite CPU found a fault in its own test; forced: ERROR is printed
        LDB    #$01                     ; B8E8 c601  result 1 = ERROR
        JSR    selftest_print           ; B8EA bdb910
loc_B8ED
        JMP    loc_B8ED                 ; B8ED 7eb8ed  failed: stop here
loc_B8F0
        LDA    #$05                     ; B8F0 8605  line 5: 63701 OK
        LDB    #$00                     ; B8F2 c600
        JSR    selftest_print           ; B8F4 bdb910
        LDA    #$80                     ; B8F7 8680  128 frames = about 2 seconds
        JSR    delay_frames             ; B8F9 bdb77c
        LDU    #u_stack_top             ; B8FC ce0eff  stack for the main program is set by reset; U as at $8015
        LDA    <bank_shadow             ; B8FF 963a
        ANDA   #$1F                     ; B901 841f  bank 0
        STA    <bank_shadow             ; B903 973a
        STA    IO_BANKSWITCH            ; B905 b73808
        JMP    reset_continue           ; B908 7e8043  second half of the initialisation

* 5 test patterns, only the first four are used
selftest_ram_patterns
        FCB    $00,$44,$99,$AA,$88      ; B90B

* Print line A (0-5) of the test screen and behind it OK (B = 0) or ERROR (B = 1). Changes A, B, X, Y, $0E, $0F
selftest_print
        STB    <ptr_0e                  ; B910 d70e  result
        STA    <tmp15                   ; B912 970f  line
        LDY    #selftest_text_tbl       ; B914 108eb950
        LSLA                            ; B918 48
        LDY    A,Y                      ; B919 10aea6  text record
        LDX    ,Y++                     ; B91C aea1  first word = address in the FG VRAM
loc_B91E
        LDB    ,Y+                      ; B91E e6a0  next character
        BEQ    loc_B92A                 ; B920 2708
        LDA    #$04                     ; B922 8604  attribute 4, character code = ASCII - $20
        SUBB   #$20                     ; B924 c020  the character set begins with the space
        STD    ,X++                     ; B926 ed81  store and advance one cell
        BRA    loc_B91E                 ; B928 20f4
loc_B92A
        LDX    #fg_vram+$230            ; B92A 8e1a30  result column, one line per $80 bytes
loc_B92D
        LDA    <tmp15                   ; B92D 960f  lines left
        BEQ    loc_B939                 ; B92F 2708
        DEC    <tmp15                   ; B931 0a0f  one line down
        LEAX   >$80,X                   ; B933 30890080
        BRA    loc_B92D                 ; B937 20f4
loc_B939
        LDY    #selftest_result_tbl     ; B939 108eb98f
        LDA    <ptr_0e                  ; B93D 960e  0 = OK, 1 = ERROR
        LSLA                            ; B93F 48
        LDY    A,Y                      ; B940 10aea6
loc_B943
        LDB    ,Y+                      ; B943 e6a0  next character
        BEQ    loc_B94F                 ; B945 2708  end of the text
        LDA    #$04                     ; B947 8604  attribute 4
        SUBB   #$20                     ; B949 c020
        STD    ,X++                     ; B94B ed81  character cell: attribute, code
        BRA    loc_B943                 ; B94D 20f4
loc_B94F
        RTS                             ; B94F 39

* text lines: VRAM address word, characters, 0
selftest_text_tbl
        FDB    selftest_txt_ram         ; B950
        FDB    selftest_txt_rom1        ; B952
        FDB    selftest_txt_rom2        ; B954
        FDB    selftest_txt_rom3        ; B956
        FDB    selftest_txt_rom4        ; B958
        FDB    selftest_txt_63701       ; B95A
selftest_txt_ram
        FDB    $1A10                    ; B95C
        FCB    $57,$4F,$52,$4B,$20,$52,$41,$4D,$00 ; B95E  WORK RAM
selftest_txt_rom1
        FDB    $1A90                    ; B967
        FCB    $52,$4F,$4D,$20,$31,$00  ; B969  ROM 1
selftest_txt_rom2
        FDB    $1B10                    ; B96F
        FCB    $52,$4F,$4D,$20,$32,$00  ; B971  ROM 2
selftest_txt_rom3
        FDB    $1B90                    ; B977
        FCB    $52,$4F,$4D,$20,$33,$00  ; B979  ROM 3
selftest_txt_rom4
        FDB    $1C10                    ; B97F
        FCB    $52,$4F,$4D,$20,$34,$00  ; B981  ROM 4
selftest_txt_63701
        FDB    $1C90                    ; B987
        FCB    $36,$33,$37,$30,$31,$00  ; B989  63701
selftest_result_tbl
        FDB    selftest_txt_ok          ; B98F
        FDB    selftest_txt_error       ; B991
selftest_txt_ok
        FCB    $4F,$4B,$00              ; B993  OK
selftest_txt_error
        FCB    $45,$52,$52,$4F,$52,$00  ; B996  ERROR
        FCB    $9C,$9D                  ; B99C  two stray bytes nobody refers to
        FCB    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; B99E  unused, $FF fill
        FCB    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; B9A6
        FCB    $FF,$FF                  ; B9AE
