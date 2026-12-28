* irq_coins - starts at $620D

* ---- Vblank IRQ: watchdog, sprite copy, sound queue, inputs, coins, then the main_state handler
irq_handler
        LDA    <ctrl_shadow             ; 620D 961a
        ANDA   #$FB                     ; 620F 84fb  clear bit 2 (IRQ acknowledge), set again before RTI
        STA    <ctrl_shadow             ; 6211 971a
        STA    >IO_CTRL                 ; 6213 b70000
        STA    IO_WATCHDOG              ; 6216 b70100
        BSR    copy_sprites_to_hw       ; 6219 8d35
        JSR    snd_queue_to_nmi         ; 621B bdae97
        LDA    <main_state              ; 621E 9602  test mode skips the normal frame work
        CMPA   #$03                     ; 6220 8103
        BEQ    irq_test_mode            ; 6222 2724
        LDD    #$0001                   ; 6224 cc0001
        ADDD   <frame_count             ; 6227 d31f
        STD    <frame_count             ; 6229 dd1f
        LDA    <scroll_y                ; 622B 96d4
        STA    IO_SCROLL                ; 622D b72000
        JSR    read_inputs              ; 6230 bd626b
        JSR    service_coins            ; 6233 bd6290
        LDA    <main_state              ; 6236 9602
        LSLA                            ; 6238 48
        LDX    #main_state_tbl          ; 6239 8ebafd
        JSR    [A,X]                    ; 623C ad96
irq_exit
        LDA    <ctrl_shadow             ; 623E 961a
        ORA    #$04                     ; 6240 8a04
        STA    <ctrl_shadow             ; 6242 971a
        STA    >IO_CTRL                 ; 6244 b70000
        RTI                             ; 6247 3b
irq_test_mode
        JSR    update_flip_screen       ; 6248 bd634c
        JSR    test_mode_frame          ; 624B bdb453
        BRA    irq_exit                 ; 624E 20ee

* ---- Copy sprite_buffer (24 x 4) to sprite RAM: bytes 0-1 to SPRITERAM0, 2-3 to SPRITERAM1
copy_sprites_to_hw
        LDU    #sprite_buffer           ; 6250 ce30a0
        LDX    #SPRITERAM0              ; 6253 8e2800
        LDY    #SPRITERAM1              ; 6256 108e3000
        LDA    #$18                     ; 625A 8618
        STA    <tmp_50                  ; 625C 9750
loc_625E
        LDD    ,U++                     ; 625E ecc1
        STD    ,X++                     ; 6260 ed81
        LDD    ,U++                     ; 6262 ecc1
        STD    ,Y++                     ; 6264 eda1
        DEC    <tmp_50                  ; 6266 0a50
        BNE    loc_625E                 ; 6268 26f4
        RTS                             ; 626A 39

* ---- Age the input history (4 samples of SYSTEM, 2 of P1 / P2) and read the ports inverted
read_inputs
        LDA    <in_system_old2          ; 626B 9636
        STA    <in_system_old3          ; 626D 9737
        LDA    <in_system_old           ; 626F 9633
        STA    <in_system_old2          ; 6271 9736
        LDA    <in_system               ; 6273 9630
        STA    <in_system_old           ; 6275 9733
        LDA    <in_p1                   ; 6277 9631
        STA    <in_p1_old               ; 6279 9734
        LDA    <in_p2                   ; 627B 9632
        STA    <in_p2_old               ; 627D 9735
        LDA    IO_SYSTEM                ; 627F b60700
        COMA                            ; 6282 43
        STA    <in_system               ; 6283 9730
        LDA    IO_P1                    ; 6285 b60701
        COMA                            ; 6288 43
        LDB    IO_P2                    ; 6289 f60702
        COMB                            ; 628C 53
        STD    <in_p1                   ; 628D dd31
        RTS                             ; 628F 39

* ---- Drive the two coin counter outputs, then detect and count new coins
service_coins
        LDX    #coin1_state             ; 6290 8e2a23
        LDU    #coin1_counter_out       ; 6293 ce2a3d
        BSR    pulse_coin_counter       ; 6296 8d30
        LDB    <ctrl_shadow             ; 6298 d61a
        TST    ,U                       ; 629A 6dc4
        BEQ    loc_62A2                 ; 629C 2704
        ORB    #$08                     ; 629E ca08  ctrl bit 3 = coin counter 1
        BRA    loc_62A4                 ; 62A0 2002
loc_62A2
        ANDB   #$F7                     ; 62A2 c4f7
loc_62A4
        STB    <ctrl_shadow             ; 62A4 d71a
        STB    >IO_CTRL                 ; 62A6 f70000
        LEAX   <<5,X                    ; 62A9 3005
        LDU    #coin2_counter_out       ; 62AB ce2a3f
        BSR    pulse_coin_counter       ; 62AE 8d18
        LDB    <ctrl_shadow             ; 62B0 d61a
        TST    ,U                       ; 62B2 6dc4
        BEQ    loc_62BA                 ; 62B4 2704
        ORB    #$10                     ; 62B6 ca10  ctrl bit 4 = coin counter 2
        BRA    loc_62BC                 ; 62B8 2002
loc_62BA
        ANDB   #$EF                     ; 62BA c4ef
loc_62BC
        STB    <ctrl_shadow             ; 62BC d71a
        STB    >IO_CTRL                 ; 62BE f70000
        BSR    detect_coin_edges        ; 62C1 8d22
        STB    <tmp_50                  ; 62C3 d750
        BSR    register_coins           ; 62C5 8d36
        RTS                             ; 62C7 39

* ---- X = coin state, U = output flag: each pending pulse is 30 frames on, 30 frames off
pulse_coin_counter
        CLRA                            ; 62C8 4f
        LDB    <<2,X                    ; 62C9 e602
        BEQ    loc_62D7                 ; 62CB 270a
        DECB                            ; 62CD 5a
        STB    <<2,X                    ; 62CE e702
        CMPB   #$1E                     ; 62D0 c11e  timer reached $1E: switch the output off (A = 0)
        BNE    loc_62E4                 ; 62D2 2610
        STA    ,U                       ; 62D4 a7c4
        RTS                             ; 62D6 39
loc_62D7
        LDB    ,X                       ; 62D7 e684
        BEQ    loc_62E4                 ; 62D9 2709
        DEC    ,X                       ; 62DB 6a84
        INCA                            ; 62DD 4c  start a new pulse
        STA    ,U                       ; 62DE a7c4
        LDB    #$3C                     ; 62E0 c63c
        STB    <<2,X                    ; 62E2 e702
loc_62E4
        RTS                             ; 62E4 39

* ---- Returns B = debounced edges of coin1 / coin2 / service: two samples active then two inactive
detect_coin_edges
        LDB    <in_system               ; 62E5 d630
        ORB    <in_system_old           ; 62E7 da33
        COMB                            ; 62E9 53
        ANDB   <in_system_old2          ; 62EA d436
        ANDB   <in_system_old3          ; 62EC d437
        ANDB   #$07                     ; 62EE c407
        BEQ    loc_631F                 ; 62F0 272d
        PSHS   B                        ; 62F2 3404
        TST    <game_active             ; 62F4 0d1e  coin sound only when no game is running
        BNE    loc_62FB                 ; 62F6 2603
        JSR    snd_stop_sfx_01          ; 62F8 bdaed5
loc_62FB
        PULS   B,PC                     ; 62FB 3584

* ---- Count the edges in tmp_50: bit0 coin1, bit1 coin2, bit2 service (one credit)
register_coins
        LDB    <tmp_50                  ; 62FD d650
        BITB   #$01                     ; 62FF c501
        BEQ    loc_6308                 ; 6301 2705
        LDX    #coin1_state             ; 6303 8e2a23
        BSR    count_coin               ; 6306 8d18
loc_6308
        LDB    <tmp_50                  ; 6308 d650
        BITB   #$02                     ; 630A c502
        BEQ    loc_6313                 ; 630C 2705
        LDX    #coin2_state             ; 630E 8e2a28
        BSR    count_coin               ; 6311 8d0d
loc_6313
        LDB    <tmp_50                  ; 6313 d650
        BITB   #$04                     ; 6315 c504
        BEQ    loc_631F                 ; 6317 2706
        INC    <credits                 ; 6319 0c21  service credit, saturates at 255
        BNE    loc_631F                 ; 631B 2602
        DEC    <credits                 ; 631D 0a21
loc_631F
        RTS                             ; 631F 39

* ---- X = coin state: queue a counter pulse; when coins reach the rate add the credits
count_coin
        INC    ,X                       ; 6320 6c84
        INC    <<1,X                    ; 6322 6c01
        LDA    <<1,X                    ; 6324 a601
        CMPA   <<3,X                    ; 6326 a103
        BNE    loc_631F                 ; 6328 26f5
        LDA    <<4,X                    ; 632A a604
        ADDA   <credits                 ; 632C 9b21
        BCS    loc_6332                 ; 632E 2502  discard if the credit count would overflow
        STA    <credits                 ; 6330 9721
loc_6332
        CLR    <<1,X                    ; 6332 6f01
        RTS                             ; 6334 39
