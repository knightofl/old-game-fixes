* boot_main - starts at $6000

* ---- Game entry after the reset-time checks: init video, RAM, queues, DIP settings, then run the task loop
game_start
        CLRA                            ; 6000 4f
        STA    IO_PALBANK               ; 6001 b71800  palette bank 0
        LDA    #$FF                     ; 6004 86ff
        STA    IO_SCROLL                ; 6006 b72000
        LDA    #$01                     ; 6009 8601  delay: 5 x 65536 watchdog writes
        LDB    #$05                     ; 600B c605
loc_600D
        LDX    #$0000                   ; 600D 8e0000
loc_6010
        STA    IO_WATCHDOG              ; 6010 b70100
        LEAX   <<-1,X                   ; 6013 301f
        BNE    loc_6010                 ; 6015 26f9
        DECB                            ; 6017 5a
        BNE    loc_600D                 ; 6018 26f3
        LDX    #COLORRAM                ; 601A 8e3800  clear colour RAM
        LDD    #$0001                   ; 601D cc0001
loc_6020
        STA    ,X+                      ; 6020 a780
        STB    IO_WATCHDOG              ; 6022 f70100
        CMPX   #$3BFF                   ; 6025 8c3bff
        BLS    loc_6020                 ; 6028 23f6
        LDX    #vram_3C40               ; 602A 8e3c40  fill video RAM rows with a 2x2 pattern of tiles $3F $2D / $2E $2F
        LDY    #$0000                   ; 602D 108e0000
        LDB    #$01                     ; 6031 c601
loc_6033
        LDA    #$3F                     ; 6033 863f
        STA    ,X                       ; 6035 a784
        STB    IO_WATCHDOG              ; 6037 f70100
        LDA    #$2D                     ; 603A 862d
        STA    <$20,X                   ; 603C a78820
        STB    IO_WATCHDOG              ; 603F f70100
        LEAX   <<1,X                    ; 6042 3001
        LDA    #$2E                     ; 6044 862e
        STA    ,X                       ; 6046 a784
        STB    IO_WATCHDOG              ; 6048 f70100
        LDA    #$2F                     ; 604B 862f
        STA    <$20,X                   ; 604D a78820
        STB    IO_WATCHDOG              ; 6050 f70100
        LEAX   <<1,X                    ; 6053 3001
        LEAY   <<1,Y                    ; 6055 3121
        CMPY   #$000F                   ; 6057 108c000f
        BLS    loc_6033                 ; 605B 23d6
        LDY    #$0000                   ; 605D 108e0000
        LEAX   <$20,X                   ; 6061 308820
        CMPX   #$3FBF                   ; 6064 8c3fbf
        BLS    loc_6033                 ; 6067 23ca
        LDX    #SPRITERAM0              ; 6069 8e2800  clear both sprite RAMs (24 entries)
        LDY    #SPRITERAM1              ; 606C 108e3000
        LDU    #$0000                   ; 6070 ce0000
        LDA    #$18                     ; 6073 8618
loc_6075
        STU    ,X++                     ; 6075 ef81
        STU    ,Y++                     ; 6077 efa1
        DECA                            ; 6079 4a
        BNE    loc_6075                 ; 607A 26f9
        LDA    #$05                     ; 607C 8605  second delay
        LDB    #$01                     ; 607E c601
loc_6080
        LDX    #$0000                   ; 6080 8e0000
loc_6083
        STB    IO_WATCHDOG              ; 6083 f70100
        LEAX   <<-1,X                   ; 6086 301f
        BNE    loc_6083                 ; 6088 26f9
        DECA                            ; 608A 4a
        BNE    loc_6080                 ; 608B 26f3
        LDA    #$2A                     ; 608D 862a  direct page = $2A for all game variables
        TFR    A,DP                     ; 608F 1f8b
        LDS    #$29C0                   ; 6091 10ce29c0
        LDD    #$0000                   ; 6095 cc0000  clear work RAM $2800-$2BFF
        LDX    #$0200                   ; 6098 8e0200
        LDU    #SPRITERAM0              ; 609B ce2800
loc_609E
        STD    ,U++                     ; 609E edc1
        LEAX   <<-1,X                   ; 60A0 301f
        BNE    loc_609E                 ; 60A2 26fa
        LDA    boot_main_state          ; 60A4 b633ff  keep the mode byte left by the reset code across the clear of $3000-$33FF
        PSHS   A                        ; 60A7 3402
        LDX    #$0200                   ; 60A9 8e0200
        LDU    #SPRITERAM1              ; 60AC ce3000
loc_60AF
        STD    ,U++                     ; 60AF edc1
        LEAX   <<-1,X                   ; 60B1 301f
        BNE    loc_60AF                 ; 60B3 26fa
        PULS   A                        ; 60B5 3502
        STA    <main_state              ; 60B7 9702  main_state = 0 (normal) or 3 (test mode)
        LDX    #snd_queue               ; 60B9 8e2b80  empty sound queue
        STX    <sndq_rd                 ; 60BC 9f18
        STX    <sndq_wr                 ; 60BE 9f16
        LDX    #task_queue              ; 60C0 8e2b40  empty task queue ($FFFF = free slot)
        STX    <task_rd                 ; 60C3 9f14
        STX    <task_wr                 ; 60C5 9f12
        LDD    #$FFFF                   ; 60C7 ccffff
loc_60CA
        STD    ,X++                     ; 60CA ed81
        STD    ,X++                     ; 60CC ed81
        CMPX   #$2B7F                   ; 60CE 8c2b7f
        BLS    loc_60CA                 ; 60D1 23f7
        LDU    #default_hiscores        ; 60D3 cebabd  copy 64 bytes of default high-score ranking to ranking_table
        LDX    #ranking_table           ; 60D6 8e2b00
        LDB    #$08                     ; 60D9 c608
        STB    ,-S                      ; 60DB e7e2
        LEAY   ,U                       ; 60DD 31c4
loc_60DF
        LDB    #$08                     ; 60DF c608
loc_60E1
        LDA    ,Y+                      ; 60E1 a6a0
        STA    ,X+                      ; 60E3 a780
        DECB                            ; 60E5 5a
        BNE    loc_60E1                 ; 60E6 26f9
        DEC    ,S                       ; 60E8 6ae4
        BNE    loc_60DF                 ; 60EA 26f3
        LEAS   <<1,S                    ; 60EC 3261
        LDX    <<4,U                    ; 60EE ae44  top default score becomes hi_score and the initial score
        LDD    <<6,U                    ; 60F0 ec46
        STX    <hi_score                ; 60F2 9ff0
        STD    <hi_score_2              ; 60F4 ddf2
        STX    <score                   ; 60F6 9f81
        STD    <score_2                 ; 60F8 dd83
        CLRB                            ; 60FA 5f
        STB    snd_cmd                  ; 60FB f72830
        STB    snd_cmd_pending          ; 60FE f72831
        LDA    IO_DSW1                  ; 6101 b60703  read DIP switches, stored inverted (1 = switch bit reads low)
        COMA                            ; 6104 43
        STA    <dsw1                    ; 6105 972d
        LDA    IO_DSW2                  ; 6107 b60500
        COMA                            ; 610A 43
        STA    <dsw2                    ; 610B 972e
        LDA    IO_DSW3                  ; 610D b60600
        COMA                            ; 6110 43
        STA    <dsw3                    ; 6111 972f
        CLRB                            ; 6113 5f
        LDA    <dsw1                    ; 6114 962d
        ANDA   #$0F                     ; 6116 840f  DSW1 low nibble all on = free play
        CMPA   #$0F                     ; 6118 810f
        BNE    loc_611D                 ; 611A 2601
        INCB                            ; 611C 5c
loc_611D
        STB    <free_play               ; 611D d741
        LSLA                            ; 611F 48  coinage table lookup for chute 1
        LDX    #coinage_a_tbl           ; 6120 8eba5b
        LDD    A,X                      ; 6123 ec86
        STD    <coin1_rate              ; 6125 dd26
        LDA    <dsw1                    ; 6127 962d
        ANDA   #$F0                     ; 6129 84f0  coinage for chute 2 from DSW1 high nibble
        LSRA                            ; 612B 44
        LSRA                            ; 612C 44
        LSRA                            ; 612D 44
        LDX    #coinage_b_tbl           ; 612E 8eba7b
        LDD    A,X                      ; 6131 ec86
        STD    <coin2_rate              ; 6133 dd2b
        LDA    <dsw2                    ; 6135 962e
        ANDA   #$03                     ; 6137 8403
        LDX    #dsw_lives_tbl           ; 6139 8eba3b  starting lives table (DSW2 bits 0-1)
        LDA    A,X                      ; 613C a686
        STA    <start_lives             ; 613E 9740
        CLRB                            ; 6140 5f
        LDA    <dsw2                    ; 6141 962e  DSW2 bit 2 = cabinet type
        BITA   #$04                     ; 6143 8504
        BNE    loc_6149                 ; 6145 2602
        LDB    #$01                     ; 6147 c601
loc_6149
        STB    <cocktail_flag           ; 6149 d743
        LDB    <dsw2                    ; 614B d62e  DSW2 bits 3-4 select a 7-byte extra-life record (index * 7)
        ANDB   #$18                     ; 614D c418
        LSRB                            ; 614F 54
        PSHS   B                        ; 6150 3404
        LSRB                            ; 6152 54
        PSHS   B                        ; 6153 3404
        LSRB                            ; 6155 54
        ADDB   ,S+                      ; 6156 ebe0
        ADDB   ,S+                      ; 6158 ebe0
        LDX    #dsw_bonus_tbl           ; 615A 8eba3f
        LEAX   B,X                      ; 615D 3085
        LDA    ,X+                      ; 615F a680
        STA    <extend_repeat_flag      ; 6161 9745
        LDD    ,X++                     ; 6163 ec81
        STD    <extend_first            ; 6165 dd49
        LDB    ,X+                      ; 6167 e680
        STB    <extend_first_2          ; 6169 d74b
        LDD    ,X++                     ; 616B ec81
        STD    <extend_step             ; 616D dd46
        LDB    ,X+                      ; 616F e680
        STB    <extend_step_2           ; 6171 d748
        LDA    <dsw2                    ; 6173 962e  starting difficulty table (DSW2 bits 5-6)
        ANDA   #$60                     ; 6175 8460
        LSRA                            ; 6177 44
        LSRA                            ; 6178 44
        LSRA                            ; 6179 44
        LSRA                            ; 617A 44
        LSRA                            ; 617B 44
        LDX    #dsw_rank_tbl            ; 617C 8eba9b
        LDA    A,X                      ; 617F a686
        STA    <start_difficulty        ; 6181 9744
        LDB    <dsw2                    ; 6183 d62e  DSW2 bit 7 sign-extended: demo sounds flag
        ANDB   #$80                     ; 6185 c480
        SEX                             ; 6187 1d
        STA    <demo_sound_flag         ; 6188 9742
        LDA    #$27                     ; 618A 8627  hidden setting (confirmed at runtime): inverted DSW2=$27 and DSW1=$FF give 255 lives
        CMPA   <dsw2                    ; 618C 912e
        BNE    loc_619C                 ; 618E 260c
        LDA    #$FF                     ; 6190 86ff
        CMPA   <dsw1                    ; 6192 912d
        BNE    loc_619C                 ; 6194 2606
        STA    <start_lives             ; 6196 9740
        LDA    #$FF                     ; 6198 86ff
        STA    <scroll_y                ; 619A 97d4
loc_619C
        LDA    <ctrl_shadow             ; 619C 961a  enable NMI (bit 1); bit 2 = IRQ enable / clear when 0 (not in MAME; jtkicker FPGA core)
        ORA    #$06                     ; 619E 8a06
        STA    <ctrl_shadow             ; 61A0 971a
        STA    >IO_CTRL                 ; 61A2 b70000
        ANDCC  #$EF                     ; 61A5 1cef  enable IRQ; from here the game runs from the IRQ plus this task loop
        BRA    main_loop                ; 61A7 2016

* ---- Run one queued task: A = task number, B = argument; the slot is freed first
run_task
        ANDA   #$7F                     ; 61A9 847f  A holds task number * 2
        LDU    #$FFFF                   ; 61AB ceffff
        STU    ,X++                     ; 61AE ef81
        CMPX   #$2B7F                   ; 61B0 8c2b7f
        BLS    loc_61B8                 ; 61B3 2303
        LDX    #task_queue              ; 61B5 8e2b40
loc_61B8
        STX    <task_rd                 ; 61B8 9f14
        LDX    #task_table              ; 61BA 8eba9f
        JSR    [A,X]                    ; 61BD ad96

* ---- Main loop: poll the task queue; bit 7 of the task byte set means the slot is empty
main_loop
        LDX    <task_rd                 ; 61BF 9e14
        LDD    ,X                       ; 61C1 ec84
        LSLA                            ; 61C3 48
        BCC    run_task                 ; 61C4 24e3
        BSR    blink_player_indicator   ; 61C6 8d02
        BRA    main_loop                ; 61C8 20f5

* ---- Idle work: blink "1P" / "2P" next to the score of the player in turn (credited game only)
blink_player_indicator
        TST    <game_active             ; 61CA 0d1e
        BEQ    loc_61FE                 ; 61CC 2730
        LDB    <frame_count_lo          ; 61CE d620
        BITB   #$0F                     ; 61D0 c50f
        BEQ    loc_61FE                 ; 61D2 272a  only on frames where the low nibble is non-zero
        BITB   #$10                     ; 61D4 c510  frame bit 4: off phase (blank tiles $10)
        BEQ    loc_61EA                 ; 61D6 2712
        LDX    #vram_3FA0               ; 61D8 8e3fa0
        TST    <cur_player              ; 61DB 0d1c
        BEQ    loc_61E2                 ; 61DD 2703
        LDX    #vram_3D20               ; 61DF 8e3d20
loc_61E2
        LDA    #$10                     ; 61E2 8610
        STA    ,X                       ; 61E4 a784
        STA    <-$20,X                  ; 61E6 a788e0
        RTS                             ; 61E9 39
loc_61EA
        LDX    #vram_3FA0               ; 61EA 8e3fa0  on phase: player digit and tile $20 ('P')
        LDB    #$01                     ; 61ED c601
        TST    <cur_player              ; 61EF 0d1c
        BEQ    loc_61F7                 ; 61F1 2704
        LDX    #vram_3D20               ; 61F3 8e3d20
        INCB                            ; 61F6 5c
loc_61F7
        STB    ,X                       ; 61F7 e784
        LDB    #$20                     ; 61F9 c620
        STB    <-$20,X                  ; 61FB e788e0
loc_61FE
        RTS                             ; 61FE 39

* ---- Unreferenced: write A to 28 video cells starting at $3C41, step $20
fill_column_unused
        LDX    #vram_3C41               ; 61FF 8e3c41
        LDB    #$1C                     ; 6202 c61c
loc_6204
        STA    ,X                       ; 6204 a784
        LEAX   <$20,X                   ; 6206 308820
        DECB                            ; 6209 5a
        BNE    loc_6204                 ; 620A 26f8
        RTS                             ; 620C 39
