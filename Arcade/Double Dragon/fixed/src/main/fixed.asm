* fixed - starts at $8000

* Reset entry: hardware and RAM initialisation, then the power-on self test at $B813.
* The self test comes back through reset_continue.
reset   CLRA                            ; 8000 4f
        STA    nmi_enable               ; 8001 b70e71  no frame transfer before the main loop runs
        STA    IO_BANKSWITCH            ; 8004 b73808  bank 0, sprite CPU held in reset (b3 = 0), picture not flipped
        ORCC   #$50                     ; 8007 1a50  IRQ and FIRQ off during the initialisation
        STA    IO_IRQ_ACK               ; 8009 b7380d  acknowledge all three interrupt sources
        STA    IO_NMI_ACK               ; 800C b7380b
        STA    IO_FIRQ_ACK              ; 800F b7380c
        CLRA                            ; 8012 4f
        TFR    A,DP                     ; 8013 1f8b  direct page 0 for the whole program
        LDU    #u_stack_top             ; 8015 ce0eff  U is only a defined start value, nothing is pushed there
        LDS    #$0FFF                   ; 8018 10ce0fff  stack grows down from $0FFF
        JSR    far_clear_zp_tail        ; 801C bdfe95  clear RAM $0020-$0E72; the high score table behind it is kept
        JSR    far_clear_fg_vram        ; 801F bdfe98  text layer
        JSR    far_clear_bg_vram        ; 8022 bdfe9b  background layer
        JSR    far_clear_sprites        ; 8025 bdfe9e  sprites
        JSR    far_flip_screen_set      ; 8028 bdfea1  apply the cabinet and flip switches to the bank register
        JSR    far_palette_sets_init    ; 802B bdfdf0  load the palettes
        ANDCC  #$EF                     ; 802E 1cef  enable IRQ (sprite CPU ready)
        LDA    <bank_shadow             ; 8030 963a  let the sprite CPU start: first make sure that it is in reset
        ANDA   #$E7                     ; 8032 84e7  b4/b3 = 0: sprite CPU not halted but held in reset
        STA    <bank_shadow             ; 8034 973a
        STA    IO_BANKSWITCH            ; 8036 b73808
        ORA    #$08                     ; 8039 8a08  b3 = 1: release the sprite CPU from reset
        STA    <bank_shadow             ; 803B 973a
        STA    IO_BANKSWITCH            ; 803D b73808
        JMP    selftest                 ; 8040 7eb813  jumps, because the RAM test destroys the stack; returns through reset_continue

* Second half of the initialisation, entered after the self test.
reset_continue
        LDA    #$20                     ; 8043 8620  leave the result of the self test on the screen for 32 frames
        JSR    delay_frames             ; 8045 bdb77c  IRQ and FIRQ stay off during this wait
        JSR    bank3_or                 ; 8048 bdff4a  bank 3 holds the high score code
        JSR    b3_hiscore_init          ; 804B bd6c00  copy the default high score table to $0E73 and set the high score
        JSR    bank0_select             ; 804E bdfc8f
        ANDCC  #$AF                     ; 8051 1caf  enable IRQ and FIRQ
        JMP    attract_start            ; 8053 7e80ba

* NMI, once per frame at the start of the vertical blank: copies the finished frame to the video hardware.
* Handshake in nmi_state: the main loop sets b0 (frame ready), the NMI answers with b1 (transferred); the main loop clears it at the next pass.
* A pass that takes longer than a frame skips NMIs, the picture then stays unchanged. All registers are saved by the interrupt itself.
nmi_vblank
        CLRA                            ; 8056 4f  the interrupted code may use another direct page
        TFR    A,DP                     ; 8057 1f8b
        LDB    nmi_enable               ; 8059 f60e71
        BPL    loc_808E                 ; 805C 2a30  transfers switched off
        LDA    <nmi_state               ; 805E 9622  b7
        BMI    loc_808E                 ; 8060 2b2c  the previous NMI still runs
        ORA    #$80                     ; 8062 8a80
        STA    <nmi_state               ; 8064 9722  b7 = busy; a second NMI during the transfer returns at once
        INC    <nmi_busy                ; 8066 0c2f  nmi_busy is only written, nobody tests it
        LDA    <nmi_state               ; 8068 9622
        ANDA   #$01                     ; 806A 8401
        BEQ    loc_8088                 ; 806C 271a  no finished frame: leave the video memory alone
        JSR    far_scroll_regs_nmi      ; 806E bdfdfc  also uses the flip bit; writes IO_SCROLLX/Y and the bank register
        JSR    bank0_push_nmi           ; 8071 bdff24  the interrupted code may run in any bank: remember it and select bank 0
        JSR    far_copy_sprites         ; 8074 bdfea4  sprite list from the shared RAM to the sprite RAM
        JSR    far_palette_queue_flush  ; 8077 bdfea7  pending palette writes
        JSR    far_palette_sets_load    ; 807A bdfdf3  palette sets that changed
        JSR    bank0_pop_nmi            ; 807D bdff34
        LDA    <nmi_state               ; 8080 9622
        ORA    #$02                     ; 8082 8a02  b1 = transfer done, the main loop waits for it
        STA    <nmi_state               ; 8084 9722
        CLR    <nmi_busy                ; 8086 0f2f
loc_8088
        LDA    <nmi_state               ; 8088 9622  b7 off, b0 and b1 stay for the main loop
        ANDA   #$7F                     ; 808A 847f
        STA    <nmi_state               ; 808C 9722
loc_808E
        STA    IO_NMI_ACK               ; 808E b7380b  acknowledge, else the next NMI does not come
        RTI                             ; 8091 3b

* FIRQ, every 8 scanlines: polls the coin switches. b5 of nmi_state blocks re-entry; the FIRQ masks itself, so the block matters only
* after ANDCC in coin_poll. nmi_state is changed without protection against the NMI: an NMI between load and store costs one frame at most.
firq_timer
        PSHS   U,Y,X,DP,B,A,CC          ; 8092 347f  FIRQ saves only PC and CC by itself
        CLRA                            ; 8094 4f
        TFR    A,DP                     ; 8095 1f8b
        LDA    <nmi_state               ; 8097 9622
        BITA   #$20                     ; 8099 8520
        BNE    loc_80AA                 ; 809B 260d  already inside: only acknowledge
        ORA    #$20                     ; 809D 8a20
        STA    <nmi_state               ; 809F 9722
        JSR    coin_poll                ; 80A1 bd897c  does not return when the first coin of the attract mode is accepted
        LDA    <nmi_state               ; 80A4 9622
        ANDA   #$DF                     ; 80A6 84df  b5 off
        STA    <nmi_state               ; 80A8 9722
loc_80AA
        STA    IO_FIRQ_ACK              ; 80AA b7380c
        PULS   CC,A,B,DP,X,Y,U          ; 80AD 357f
        RTI                             ; 80AF 3b

* IRQ from the sprite CPU (port 6 b1): its hardware sprite list for this pass is complete. The main loop waits for sub_done.
irq_sprite_cpu
        LDA    #$01                     ; 80B0 8601  A is saved by the interrupt
        STA    sub_done                 ; 80B2 b70e3e
        STA    IO_IRQ_ACK               ; 80B5 b7380d
        RTI                             ; 80B8 3b

* SWI, SWI2, SWI3 and the reserved vector. Never executed: the program has no SWI and the 6309 trap is not used.
swi_unused
        RTI                             ; 80B9 3b  only reached through the unused vectors

* Attract mode, entered after reset, after the demo and after the end of a game without credits. Shows the title page with a blinking
* INSERT COIN, then falls into game_start with in_game = 0: the demo. Left only by the coin interrupt (coin_poll).
attract_start
        LDA    #$FF                     ; 80BA 86ff  sound command $FF: stop the music
        STA    IO_SOUNDLATCH            ; 80BC b7380e
        LDB    #$FF                     ; 80BF c6ff
loc_80C1
        DECB                            ; 80C1 5a  short delay between the two sound commands
        BNE    loc_80C1                 ; 80C2 26fd
        LDA    #$FE                     ; 80C4 86fe  sound command $FE: stop the effects; the latch holds one command, so give the sound CPU time in between
        STA    IO_SOUNDLATCH            ; 80C6 b7380e
        LDX    <hiscore                 ; 80C9 9e23  keep the high score and the bank shadow over the RAM clear
        LDA    <hiscore_low             ; 80CB 9625  third byte of the high score
        LDB    <bank_shadow             ; 80CD d63a
        PSHS   X,B,A                    ; 80CF 3416
        JSR    far_clear_zp_tail        ; 80D1 bdfe95  all variables 0; the high score table at $0E73 is kept
        PULS   A,B,X                    ; 80D4 3516
        STX    <hiscore                 ; 80D6 9f23
        STA    <hiscore_low             ; 80D8 9725
        STB    <bank_shadow             ; 80DA d73a
        LDA    #$01                     ; 80DC 8601  sound 1 = the music of title and demo
        JSR    far_sound_play           ; 80DE bdfeb6  sound 1 (silent in attract mode when the demo sound switch is off)
        CLR    <in_game                 ; 80E1 0f26  0 = attract mode: demo input, no score, no name entry
        CLR    <player_mask             ; 80E3 0f29
        CLR    p1_status                ; 80E5 7f03ee  status 0: both players in the game
        CLR    p2_status                ; 80E8 7f044c
        JSR    far_flip_screen_set      ; 80EB bdfea1
        JSR    far_clear_bg_vram        ; 80EE bdfe9b
        JSR    far_clear_sprites        ; 80F1 bdfe9e
        JSR    far_clear_fg_vram        ; 80F4 bdfe98
        CLR    <mission                 ; 80F7 0f36  the title uses the palettes of mission 1
        CLR    <area_no                 ; 80F9 0f38
        CLR    <section                 ; 80FB 0f37
        JSR    far_palette_sets_init    ; 80FD bdfdf0
        JSR    far_palette_sets_load    ; 8100 bdfdf3
        JSR    far_title_sequence       ; 8103 bdfef8  title logo animation
        LDA    #$06                     ; 8106 8606  message 6: copyright line
        JSR    far_text_print_feb0      ; 8108 bdfeb0  message 6: 1987 TAITO CORPORATION
        LDA    #$0A                     ; 810B 860a  blink 10 times
        STA    stage_end_phase          ; 810D b70e2d
loc_8110
        LDA    #$07                     ; 8110 8607  one blink = $18 + 8 frames
        JSR    far_text_print_feb0      ; 8112 bdfeb0  message 7: INSERT COIN
        LDA    #$18                     ; 8115 8618
        JSR    delay_frames             ; 8117 bdb77c
        LDA    #$87                     ; 811A 8687  $80 + message = print spaces over it
        JSR    far_text_print_feb0      ; 811C bdfeb0  erase message 7
        LDA    #$08                     ; 811F 8608
        JSR    delay_frames             ; 8121 bdb77c  the text is off for 8 frames
        DEC    stage_end_phase          ; 8124 7a0e2d
        BNE    loc_8110                 ; 8127 26e7
        LDA    #$FF                     ; 8129 86ff  keep the page for 288 more frames
        JSR    delay_frames             ; 812B bdb77c
        LDA    #$20                     ; 812E 8620
        JSR    delay_frames             ; 8130 bdb77c
        JSR    far_clear_bg_vram        ; 8133 bdfe9b
        JSR    far_clear_fg_vram        ; 8136 bdfe98
        JSR    far_clear_sprites        ; 8139 bdfe9e
        LDA    #$01                     ; 813C 8601  one frame for the empty page
        JSR    delay_frames             ; 813E bdb77c
        LBRA   game_start               ; 8141 1600bd  start the demo game

* A coin is in: draw the start page and wait for a start button. Also entered at the end of a game when credits are left.
* Out: player_mask 1 = one player, $83 = two players; credits paid; goes on in game_start. The stack is not reset here.
credit_wait_start
        LDA    #$FF                     ; 8144 86ff  stop music and effects as at $80BA
        STA    IO_SOUNDLATCH            ; 8146 b7380e
        LDB    #$FF                     ; 8149 c6ff
loc_814B
        DECB                            ; 814B 5a
        BNE    loc_814B                 ; 814C 26fd
        LDA    #$FE                     ; 814E 86fe
        STA    IO_SOUNDLATCH            ; 8150 b7380e
        CLR    p1_status                ; 8153 7f03ee  forget the players of the last game
        CLR    p2_status                ; 8156 7f044c  both status bytes 0
        CLR    <player_mask             ; 8159 0f29  nobody has joined yet
        JSR    far_flip_screen_set      ; 815B bdfea1
        JSR    far_clear_bg_vram        ; 815E bdfe9b  empty the screen
        JSR    far_clear_sprites        ; 8161 bdfe9e
        CLR    <mission                 ; 8164 0f36
        JSR    far_palette_sets_init    ; 8166 bdfdf0  the start page uses the palettes of mission 1 too
        JSR    far_palette_sets_load    ; 8169 bdfdf3
        JSR    far_clear_fg_vram        ; 816C bdfe98
        JSR    far_title_draw           ; 816F bdfee3  draw the start page
credit_wait_loop
        LDA    #$FF                     ; 8172 86ff  stop command every frame, so the page is silent apart from the coin sound
        STA    IO_SOUNDLATCH            ; 8174 b7380e
        INC    start_blink_timer        ; 8177 7c0e34
        LDA    start_blink_timer        ; 817A b60e34
        LDY    #blink_time_tbl          ; 817D 108e882d  display time of the two blink phases
        LDB    start_blink_phase        ; 8181 f60e35
        ANDB   #$01                     ; 8184 c401  phase b0 = 0 text visible, 1 text erased
        CMPA   B,Y                      ; 8186 a1a5  phase still running
        BCS    loc_81C7                 ; 8188 253d
        CLR    start_blink_timer        ; 818A 7f0e34
        LDA    start_blink_phase        ; 818D b60e35  next phase
        EORA   #$01                     ; 8190 8801
        STA    start_blink_phase        ; 8192 b70e35
        BMI    loc_81AB                 ; 8195 2b14  b7 set: the other text
        LDA    #$02                     ; 8197 8602  message 2: PUSH START BUTTON
        TSTB                            ; 8199 5d
        BNE    loc_81A6                 ; 819A 260a
        LDB    start_blink_phase        ; 819C f60e35  b7 selects which of the two texts is shown
        EORB   #$80                     ; 819F c880
        STB    start_blink_phase        ; 81A1 f70e35
        LDA    #$84                     ; 81A4 8684  message 4 is the longest of the three: erasing it clears any of them
loc_81A6
        JSR    far_text_print_feb0      ; 81A6 bdfeb0
        BRA    loc_81C7                 ; 81A9 201c
loc_81AB
        LDA    #$03                     ; 81AB 8603  message 3: 1 PLAYER ONLY
        PSHS   B                        ; 81AD 3404
        LDB    <credits                 ; 81AF d621  BCD, 1 = a single credit
        DECB                            ; 81B1 5a
        BEQ    loc_81B5                 ; 81B2 2701  exactly one credit
        INCA                            ; 81B4 4c  message 4: ONE OR TWO PLAYERS
loc_81B5
        PULS   B                        ; 81B5 3504
        TSTB                            ; 81B7 5d
        BNE    loc_81C4                 ; 81B8 260a
        LDA    start_blink_phase        ; 81BA b60e35
        EORA   #$80                     ; 81BD 8880
        STA    start_blink_phase        ; 81BF b70e35
        LDA    #$84                     ; 81C2 8684
loc_81C4
        JSR    far_text_print_feb0      ; 81C4 bdfeb0
loc_81C7
        JSR    credit_draw              ; 81C7 bd8431  CREDIT text and number
        LDA    #$01                     ; 81CA 8601
        JSR    delay_frames             ; 81CC bdb77c
        LDB    IO_P1                    ; 81CF f63800  start buttons, active low
        COMB                            ; 81D2 53
        ANDB   #$C0                     ; 81D3 c4c0  b6 = start 1, b7 = start 2
        BEQ    credit_wait_loop         ; 81D5 279b
        CMPB   #$40                     ; 81D7 c140  start 1 alone
        BNE    loc_81E3                 ; 81D9 2608
        LDA    <player_mask             ; 81DB 9629  one player game
        ORA    #$01                     ; 81DD 8a01  b0 = player 1, b7 clear = one player game
        STA    <player_mask             ; 81DF 9729
        BRA    credit_pay               ; 81E1 2017
loc_81E3
        CMPB   #$80                     ; 81E3 c180  start 2 alone; both together are ignored
        BNE    credit_wait_loop         ; 81E5 268b
        LDB    <credits                 ; 81E7 d621
        CMPB   #$02                     ; 81E9 c102  a two player game needs two credits
        BCS    credit_wait_loop         ; 81EB 2585
        LDA    <player_mask             ; 81ED 9629  both players and b7 = two player game
        ORA    #$83                     ; 81EF 8a83
        STA    <player_mask             ; 81F1 9729
        LDA    <credits                 ; 81F3 9621  first of the two credits
        ADDA   #$99                     ; 81F5 8b99  BCD - 1 (adding $99 and DAA)
        DAA                             ; 81F7 19
        STA    <credits                 ; 81F8 9721

* Pay one credit (the second one of a two player game) and start.
credit_pay
        LDA    <credits                 ; 81FA 9621  second credit, or the only one
        ADDA   #$99                     ; 81FC 8b99  BCD - 1
        DAA                             ; 81FE 19
        STA    <credits                 ; 81FF 9721

* Start a game, or the demo when in_game is 0. In: in_game, player_mask. Sets lives, difficulty and score,
* then falls through game_ram_clear and mission_start into the main loop.
game_start
        LDA    <in_game                 ; 8201 9626  0 = the demo
        BNE    loc_8209                 ; 8203 2604
        LDA    #$83                     ; 8205 8683  the demo always runs with two players
        STA    <player_mask             ; 8207 9729
loc_8209
        LDA    #$02                     ; 8209 8602  tmp0 b1: lives_from_dsw returns the value for both players
        STA    <tmp0                    ; 820B 9700  lives for both players into tmp0 / tmp1
        BSR    lives_from_dsw           ; 820D 8d4c
        LDD    <tmp0                    ; 820F dc00
        STA    p1_lives                 ; 8211 b703ea
        STB    p2_lives                 ; 8214 f70448  same number for player 2
        TST    <player_mask             ; 8217 0d29  b7 = two player game
        BMI    loc_821E                 ; 8219 2b03
        CLR    p2_lives                 ; 821B 7f0448  one player game: player 2 has no lives
loc_821E
        LDA    IO_DSW1                  ; 821E b63804
        COMA                            ; 8221 43  switches are active low
        ANDA   #$03                     ; 8222 8403
        LDX    #difficulty_tbl          ; 8224 8e8257
        LDA    A,X                      ; 8227 a686
        STA    <difficulty              ; 8229 9755
        LDA    #$40                     ; 822B 8640  energy $40; has no effect, the clear at $8291 removes it and the players get it again when they are placed
        STA    p1_energy                ; 822D b703c1
        STA    p2_energy                ; 8230 b7041f
        CLR    player1+$4D              ; 8233 7f03ef  +$4D = extra lives earned by score; cleared again below
        CLR    player2+$4D              ; 8236 7f044d
        TST    <in_game                 ; 8239 0d26
        BEQ    loc_8255                 ; 823B 2718
        LDD    #$0000                   ; 823D cc0000  score 000000 for both; the demo leaves the score alone, the clear below removes it anyway
        STD    p1_score                 ; 8240 fd03eb
        STA    player1+$4B              ; 8243 b703ed
        STD    p2_score                 ; 8246 fd0449
        STA    player2+$4B              ; 8249 b7044b
        STA    <area_no                 ; 824C 9738  first section of mission 1
        STA    <mission                 ; 824E 9736
        STA    <section                 ; 8250 9737
        STA    stage_flags              ; 8252 b709f2  clear the section end flags
loc_8255
        BRA    game_ram_clear           ; 8255 2028

* difficulty by DSW1 b1-b0 after inversion: 0 = medium (value 1), 1 = hard (2), 2 = easy (0), 3 = hardest (3).
difficulty_tbl
        FCB    $01,$02,$00,$03          ; 8257  values: 0 easy, 1 medium, 2 hard, 3 hardest

* Read the number of spare lives from DSW1 b7-b6. In: tmp0 = 0 player 1, 1 player 2, 2 both.
* Out: tmp0 = lives of player 1, tmp1 = lives of player 2, only the wanted ones; A = the value; X kept.
lives_from_dsw
        LDB    IO_DSW1                  ; 825B f63804
        COMB                            ; 825E 53  switches are active low; the two top bits go through the carry to b1-b0
        LSLB                            ; 825F 58
        ROLB                            ; 8260 59
        ROLB                            ; 8261 59
        ANDB   #$03                     ; 8262 c403
        PSHS   X                        ; 8264 3410
        LDX    #lives_tbl               ; 8266 8e827b
        LDA    B,X                      ; 8269 a685
        LDB    <tmp0                    ; 826B d600
        BITB   #$01                     ; 826D c501  1: only the second result
        BNE    loc_8277                 ; 826F 2606
        STA    <tmp0                    ; 8271 9700  player 1
        BITB   #$02                     ; 8273 c502  2: store it for player 2 as well
        BEQ    loc_8279                 ; 8275 2702
loc_8277
        STA    <tmp1                    ; 8277 9701  player 2
loc_8279
        PULS   X,PC                     ; 8279 3590

* Spare lives; the switch settings are called one more (2, 3, 4) because the life in play is not counted. $99 = endless.
lives_tbl
        FCB    $01,$02,$03,$99          ; 827B

* Clear the game variables twice, keep only the lives.
game_ram_clear
        LDA    p1_lives                 ; 827F b603ea  the lives survive the clear
        LDB    p2_lives                 ; 8282 f60448
        PSHS   B,A                      ; 8285 3406
        CLR    nmi_enable               ; 8287 7f0e71  no transfer while the picture is cleared
        LDX    #player1                 ; 828A 8e03a2
        LDY    #game_ram_size           ; 828D 108e0acf  $03A2-$0E70: all object records and game variables
        JSR    far_mem_clear            ; 8291 bdfeaa
        LDX    #$0060                   ; 8294 8e0060  $0060-$007F
        LDY    #$0020                   ; 8297 108e0020
        JSR    far_mem_clear            ; 829B bdfeaa  pending messages
        JSR    far_clear_sprites        ; 829E bdfe9e  also takes player 1 out of play (clears +0)
        JSR    far_clear_fg_vram        ; 82A1 bdfe98
        JSR    far_clear_bg_vram        ; 82A4 bdfe9b
        JSR    far_flip_screen_set      ; 82A7 bdfea1
        PULS   A,B                      ; 82AA 3506
        STA    p1_lives                 ; 82AC b703ea
        STB    p2_lives                 ; 82AF f70448
        CLR    pal_queue_n              ; 82B2 7f0bc0  forget queued palette writes
        JSR    far_palette_sets_init    ; 82B5 bdfdf0
        LDA    p1_status                ; 82B8 b603ee  no effect: the status bytes were cleared at $8291
        ANDA   #$83                     ; 82BB 8483
        STA    p1_status                ; 82BD b703ee
        LDA    p2_status                ; 82C0 b6044c
        ANDA   #$83                     ; 82C3 8483
        STA    p2_status                ; 82C5 b7044c
        LDA    p1_lives                 ; 82C8 b603ea  the same clear again; lives are saved around it. Changes nothing
        LDB    p2_lives                 ; 82CB f60448
        PSHS   B,A                      ; 82CE 3406
        JSR    far_clear_bg_vram        ; 82D0 bdfe9b  second time as well
        LDX    #player1                 ; 82D3 8e03a2
        LDY    #game_ram_size           ; 82D6 108e0acf
        JSR    far_mem_clear            ; 82DA bdfeaa
        PULS   A,B                      ; 82DD 3506
        STA    p1_lives                 ; 82DF b703ea
        STB    p2_lives                 ; 82E2 f70448

* Set up the mission in mission / section: palettes, map, status display, clock, music. Also entered from stage_end for the next mission.
* Missions 1 and 4 (0 and 3 in RAM) open with a scene in which the players walk in.
mission_start
        LDX    #mission_palette_tbl     ; 82E5 8e8362
        LDB    <mission                 ; 82E8 d636  sprite palette set = mission number
        LDA    B,X                      ; 82EA a685
        STA    <pal_set_spr             ; 82EC 974b
        TSTB                            ; 82EE 5d  only mission 1 sets the background palette here, the others get it from the scroll code by position
        BNE    loc_82F7                 ; 82EF 2606
        ADDB   #$04                     ; 82F1 cb04  only for mission 0: entry 4
        LDA    B,X                      ; 82F3 a685
        STA    <pal_set_bg              ; 82F5 974f
loc_82F7
        CLR    <pal_set_fg              ; 82F7 0f4d  the only text palette set
        JSR    far_palette_sets_load    ; 82F9 bdfdf3  load the changed palette sets
        JSR    far_stage_scroll_init    ; 82FC bdfdf6  map, camera and start position of the mission
        JSR    far_hud_draw             ; 82FF bdfc5a  frame, labels and scores of the status display
        JSR    far_clock_init           ; 8302 bdfcbe  start the mission timer
        JSR    bank5_or                 ; 8305 bdfc82
        JSR    v_hud_draw_lives         ; 8308 bd405a  lives
        JSR    bank0_select             ; 830B bdfc8f
        LDA    p1_status                ; 830E b603ee
        ANDA   #$5F                     ; 8311 845f  back in the game: b7 (out) and b5 (name entry) off, b6 (stage finished) is already 0
        STA    p1_status                ; 8313 b703ee
        LDA    p2_status                ; 8316 b6044c
        ANDA   #$5F                     ; 8319 845f
        STA    p2_status                ; 831B b7044c
        LDA    <mission                 ; 831E 9636  the scene exists in missions 1 and 4 only
        BEQ    loc_8326                 ; 8320 2704
        CMPA   #$03                     ; 8322 8103
        BNE    loc_8329                 ; 8324 2603
loc_8326
        JSR    mission_intro            ; 8326 bd84e4
loc_8329
        LDA    #$80                     ; 8329 8680  marker above every active player
        LDB    #$35                     ; 832B c635  energy $35 at the start of a mission, the same as after a lost life
        TST    player1                  ; 832D 7d03a2  player 1 active
        BPL    loc_8338                 ; 8330 2a06
        STA    p1_marker                ; 8332 b709ad
        STB    p1_energy                ; 8335 f703c1  the energy bar is drawn full from here
loc_8338
        TST    player2                  ; 8338 7d0400
        BPL    loc_8343                 ; 833B 2a06
        STA    p2_marker                ; 833D b709ce  the same for player 2
        STB    p2_energy                ; 8340 f7041f
loc_8343
        LDA    <in_game                 ; 8343 9626
        BNE    loc_8351                 ; 8345 260a
        LDD    #$0458                   ; 8347 cc0458  the demo lasts $458 = 1112 passes, about 20 seconds
        STD    demo_timer               ; 834A fd0e50
        LDA    #$01                     ; 834D 8601  sound 1 for the demo
        BRA    loc_8359                 ; 834F 2008
loc_8351
        LDY    #mission_music_tbl       ; 8351 108e835e  music of the mission
        LDA    <mission                 ; 8355 9636
        LDA    A,Y                      ; 8357 a6a6
loc_8359
        JSR    far_sound_play           ; 8359 bdfeb6
        BRA    play_start               ; 835C 200c

* Sound command of the music by mission. The demo uses sound 1.
mission_music_tbl
        FCB    $09,$07,$0A,$0D          ; 835E

* Palette set by mission. First line: sprites ($4B). Second line: background ($4F), only its first entry is used.
mission_palette_tbl
        FCB    $00,$01,$02,$03          ; 8362
        FCB    $00,$01,$02,$03          ; 8366

* Switch the frame transfer on and enter the main loop. Also the way back after a lost game was continued.
play_start
        LDA    nmi_enable               ; 836A b60e71
        ORA    #$80                     ; 836D 8a80
        STA    nmi_enable               ; 836F b70e71  b7 = the NMI may copy frames
        CLR    stage_ending             ; 8372 7f0e52  not in the stage end sequence: a continue comes back here

* One pass per frame at best. Order: hand the draw list of the last pass to the sprite CPU, run the game logic while it works,
* wait for its sprite list, let the NMI copy everything, then look at the status of the players.
* The picture is one pass behind the logic. Leaves through stage_end, all_players_out or demo_end; those are jumps, the stack is level.
main_loop
        CLR    sub_done                 ; 8375 7f0e3e  the IRQ sets it when the sprite list is complete
        CLR    <nmi_state               ; 8378 0f22
        LDB    com_sprite_n             ; 837A f621fd  sprites in the previous list, needed by sprites_blank_rest below
        PSHS   B                        ; 837D 3404  kept on the stack over the whole pass
        JSR    far_draw_list_send       ; 837F bdff1a  give the queued objects to the sprite CPU (it works in parallel to the code below)
        JSR    far_hits_check           ; 8382 bdfec5  hit tests of players, enemies and items, with the positions of the last pass
        JSR    players_update           ; 8385 bd846a  player 1 and 2: input, state, movement, joining, name entry
        JSR    far_enemies_update       ; 8388 bdfd0c  enemies
        JSR    far_enemies_spawn        ; 838B bdfed7  new enemies by the script of the section
        JSR    far_stage_items_update   ; 838E bdfa56  doors, lifts and other machinery of the mission
        JSR    far_items_update         ; 8391 bdfd15  weapons and items
        JSR    far_mission_events_run   ; 8394 bdfef5  mission events
        JSR    far_clock_update         ; 8397 bdfcc8  game clock, stops when the last enemy of a section is gone
        JSR    b3_player_markers        ; 839A bdb7f0  markers above the players
        JSR    bank5_or                 ; 839D bdfc82
        JSR    v_hud_draw_energy        ; 83A0 bd405d  energy bars
        JSR    bank0_select             ; 83A3 bdfc8f
        JSR    far_msg_slots_run        ; 83A6 bdff01  delayed messages
        JSR    far_sign_update          ; 83A9 bdff5e  blinking sign
        JSR    credit_number_draw       ; 83AC bd8436  credit number
        JSR    far_scroll_update        ; 83AF bdfdf9  scrolling
        JSR    demo_energy_refill       ; 83B2 bd8a7f  only in the demo
        LDA    <mission                 ; 83B5 9636
        CMPA   #$03                     ; 83B7 8103  mission 4 only
        BNE    main_wait_sprites        ; 83B9 2606
        JSR    b3_item0f_update         ; 83BB bdb7b0  bullets of the last boss
        JSR    b3_ending_object_update  ; 83BE bdb7d3  the woman at the end of the mission

* End of the logic: wait for the sprite CPU, let the NMI transfer the frame.
main_wait_sprites
        LDA    sub_done                 ; 83C1 b60e3e  wait for the IRQ of the sprite CPU
        BEQ    main_wait_sprites        ; 83C4 27fb
        JSR    sub_cpu_halt_wait        ; 83C6 bd8a8c  stop the sprite CPU: only then the main CPU and the NMI can read the shared RAM
        PULS   B                        ; 83C9 3504
        JSR    far_sprites_hide_rest    ; 83CB bdfead  blank the sprites the previous list had and the new one does not have
        LDA    <nmi_state               ; 83CE 9622
        ORA    #$01                     ; 83D0 8a01  frame ready: let the NMI transfer it
        STA    <nmi_state               ; 83D2 9722
        CLR    IO_NMI_ACK               ; 83D4 7f380b  acknowledge: drops an NMI request that is still pending
loc_83D7
        LDA    <nmi_state               ; 83D7 9622  the NMI handler sets b1 after the copy
        ANDA   #$02                     ; 83D9 8402  wait for the NMI
        BEQ    loc_83D7                 ; 83DB 27fa
        INC    <frame_count             ; 83DD 0c51
        LDA    stage_flags              ; 83DF b609f2  section end flags b7/b6 and no enemy left: the section is won
        ANDA   #$C0                     ; 83E2 84c0  b7 = final enemy or boss gone, b6 = last wave of the section gone
        BEQ    main_check_status        ; 83E4 2715
        LDA    enemy_count              ; 83E6 b609ef
        BNE    main_check_status        ; 83E9 2610  enemies left: go on
        LDA    p1_status                ; 83EB b603ee  both get the bit, also a player who is out of the game (this matters in all_players_out)
        ORA    #$40                     ; 83EE 8a40  status b6 = stage finished
        STA    p1_status                ; 83F0 b703ee
        LDA    p2_status                ; 83F3 b6044c
        ORA    #$40                     ; 83F6 8a40
        STA    p2_status                ; 83F8 b7044c

* Evaluate the status bytes: both out, stage finished, or the next pass.
main_check_status
        LDA    p2_status                ; 83FB b6044c  collect both status bits: b7/b6 = player 1 out / finished, b5/b4 = player 2
        ANDA   #$C0                     ; 83FE 84c0  the two bits of player 2 move to b5-b4
        LSRA                            ; 8400 44
        LSRA                            ; 8401 44
        STA    <tmp0                    ; 8402 9700  b5/b4 = player 2
        LDA    p1_status                ; 8404 b603ee  player 1 stays at b7-b6
        ANDA   #$C0                     ; 8407 84c0
        ORA    <tmp0                    ; 8409 9a00
        ANDA   #$F0                     ; 840B 84f0
        TFR    A,B                      ; 840D 1f89
        ANDA   #$A0                     ; 840F 84a0  b7 and b5 = out of the game
        CMPA   #$A0                     ; 8411 81a0  b7 and b5 both set
        LBEQ   all_players_out          ; 8413 10270420  both players are out
        ANDB   #$50                     ; 8417 c450
        LBNE   stage_end                ; 8419 10260133  at least one player has finished the stage
        LDA    <in_game                 ; 841D 9626  a real game: next pass
        LBNE   main_loop                ; 841F 1026ff52
        LDD    demo_timer               ; 8423 fc0e50  demo: count down
        SUBD   #$0001                   ; 8426 830001
        STD    demo_timer               ; 8429 fd0e50
        BEQ    demo_end                 ; 842C 270e  time over: high score page
        JMP    main_loop                ; 842E 7e8375

* Print CREDIT and its number.
credit_draw
        LDA    #$01                     ; 8431 8601  message 1: CREDIT
        JSR    far_text_print_feb0      ; 8433 bdfeb0

* Print the number of credits: field 4 of the table at b5:64C7, two BCD digits from $0021.
credit_number_draw
        LDA    #$04                     ; 8436 8604
        JSR    far_print_number_feb3    ; 8438 bdfeb3
        RTS                             ; 843B 39

* The demo is over: high score page, then the attract mode from the start.
demo_end
        CLR    nmi_enable               ; 843C 7f0e71
        LDA    #$FF                     ; 843F 86ff  stop music and effects
        STA    IO_SOUNDLATCH            ; 8441 b7380e
        JSR    far_clear_fg_vram        ; 8444 bdfe98  empty the screen
        JSR    far_clear_bg_vram        ; 8447 bdfe9b
        JSR    far_clear_sprites        ; 844A bdfe9e
        LDA    #$FE                     ; 844D 86fe
        STA    IO_SOUNDLATCH            ; 844F b7380e
        LDA    <bank_shadow             ; 8452 963a  bank 3 = high score code
        ORA    #$60                     ; 8454 8a60
        STA    IO_BANKSWITCH            ; 8456 b73808
        STA    <bank_shadow             ; 8459 973a
        JSR    b3_hiscore_show          ; 845B bd6c1e  shows the page for $FF + $40 = 319 frames
        LDA    <bank_shadow             ; 845E 963a  back to bank 0
        ANDA   #$1F                     ; 8460 841f
        STA    IO_BANKSWITCH            ; 8462 b73808
        STA    <bank_shadow             ; 8465 973a
        JMP    attract_start            ; 8467 7e80ba

* Process both players, called once per pass. In a one player game the second one only shows the prompt and waits for his start button.
players_update
        LDA    <player_mask             ; 846A 9629
        BMI    loc_848B                 ; 846C 2b1d  b7 = two player game
        CLR    <cur_player              ; 846E 0f2a
        LDX    #player1                 ; 8470 8e03a2
        JSR    player_step              ; 8473 bd849c
        LDA    #$80                     ; 8476 8680  not in the game: b7 set in every pass (the main loop may add b6)
        STA    p2_status                ; 8478 b7044c  player 2 is not in the game
        CLR    p2_lives                 ; 847B 7f0448
        LEAX   <$5E,X                   ; 847E 30885e
        INC    <cur_player              ; 8481 0c2a
        JSR    player_try_join          ; 8483 bd874b  join when start 2 is pressed and a credit is there
        JSR    prompt_blink             ; 8486 bd87c1  INSERT COIN or PUSH 2P at the score of player 2
        BRA    loc_849B                 ; 8489 2010
loc_848B
        CLR    <cur_player              ; 848B 0f2a  two player game: both the same way
        LDX    #player1                 ; 848D 8e03a2
        JSR    player_step              ; 8490 bd849c
        INC    <cur_player              ; 8493 0c2a
        LEAX   <$5E,X                   ; 8495 30885e  next object record
        JSR    player_step              ; 8498 bd849c
loc_849B
        RTS                             ; 849B 39

* One player by his status byte +$4C: b7 = out of the game (life lost), b6 = stage finished, both clear = playing.
* In: X object, cur_player.
player_step
        LDA    ,X                       ; 849C a684
        BMI    loc_84A8                 ; 849E 2b08  b7 of +0 = object active
        LDA    <$4C,X                   ; 84A0 a6884c  the object was switched off: status b7 = out
        ORA    #$80                     ; 84A3 8a80
        STA    <$4C,X                   ; 84A5 a7884c
loc_84A8
        LDA    <$4C,X                   ; 84A8 a6884c
        ANDA   #$C0                     ; 84AB 84c0
        BEQ    loc_84B6                 ; 84AD 2707
        BMI    loc_84BB                 ; 84AF 2b0a  b7 set: the life is gone
        NOP                             ; 84B1 12  FIX duel_stack: no call of the stage end from here; the main loop does it, so nothing stays on the stack
        NOP                             ; 84B2 12
        NOP                             ; 84B3 12
        BRA    loc_84E3                 ; 84B4 202d
loc_84B6
        JSR    player_update            ; 84B6 bd8a9d
        BRA    loc_84E3                 ; 84B9 2028
loc_84BB
        LDA    <$48,X                   ; 84BB a68848  lives left are used up at once, without a pause
        LBEQ   player_out               ; 84BE 10270243  no life left

* Take one life and put the player back into the game. In: X object. Out: A = 0, status 0. Falls into the RTS of player_step.
player_respawn
        LDA    IO_DSW1                  ; 84C2 b63804
        COMA                            ; 84C5 43
        ANDA   #$C0                     ; 84C6 84c0  both switches on = endless lives
        CMPA   #$C0                     ; 84C8 81c0  endless lives selected
        BEQ    loc_84D5                 ; 84CA 2709
        LDA    <$48,X                   ; 84CC a68848
        ADDA   #$99                     ; 84CF 8b99  BCD - 1
        DAA                             ; 84D1 19
        STA    <$48,X                   ; 84D2 a78848  one life less
loc_84D5
        JSR    far_player_respawn_place ; 84D5 bdfcaa  set up the player object
        CLR    <$4C,X                   ; 84D8 6f884c
        LDD    clock_hi                 ; 84DB fc0e5d  BCD time left; not 0: keep the clock
        BNE    loc_84E3                 ; 84DE 2603
        JSR    far_clock_init           ; 84E0 bdfcbe
loc_84E3
        RTS                             ; 84E3 39

* Opening scene of missions 1 and 4: own small main loop until both players have reached their start position.
* Mission 1: the garage door opens, the woman is hit and carried off, then the players walk out. Runs at one pass in two frames.
mission_intro
        LDA    <mission                 ; 84E4 9636
        BNE    loc_84EF                 ; 84E6 2607
        LDA    #$05                     ; 84E8 8605  sprite palette set 5 for the woman and the gang
        STA    <pal_set_spr             ; 84EA 974b
        JSR    intro_door_init          ; 84EC bdb412  garage door of five panels
loc_84EF
        JSR    intro_players_init       ; 84EF bdb357  place the players at the start of the walk
        LDA    nmi_enable               ; 84F2 b60e71
        ORA    #$80                     ; 84F5 8a80
        STA    nmi_enable               ; 84F7 b70e71
mission_intro_loop
        CLR    sub_done                 ; 84FA 7f0e3e
        CLR    <nmi_state               ; 84FD 0f22
        LDB    com_sprite_n             ; 84FF f621fd
        PSHS   B                        ; 8502 3404
        JSR    far_draw_list_send       ; 8504 bdff1a
        JSR    intro_door_update        ; 8507 bdb41c  open the door panel by panel (nothing in mission 4)
        JSR    intro_players_walk       ; 850A bdb376  move the players
        JSR    intro_kidnap_update      ; 850D bdb426  mission 1: the woman is hit and carried away; ends itself by palette set 0
        JSR    far_sprites_hide_rest    ; 8510 bdfead  no effect: the sprite CPU owns the shared RAM now, com_sprite_n reads $FF and nothing is cleared; the real call is at $8523
        JSR    far_scroll_update        ; 8513 bdfdf9
        JSR    credit_draw              ; 8516 bd8431
loc_8519
        LDA    sub_done                 ; 8519 b60e3e  wait for the sprite list, as in main_loop
        BEQ    loc_8519                 ; 851C 27fb
        JSR    sub_cpu_halt_wait        ; 851E bd8a8c  take the shared RAM
        PULS   B                        ; 8521 3504  number of sprites in the last list
        JSR    far_sprites_hide_rest    ; 8523 bdfead  blank those the new list does not use
        LDA    <nmi_state               ; 8526 9622
        ORA    #$01                     ; 8528 8a01  frame ready
        STA    <nmi_state               ; 852A 9722
        CLR    IO_NMI_ACK               ; 852C 7f380b
loc_852F
        LDA    <nmi_state               ; 852F 9622  wait for the NMI
        ANDA   #$02                     ; 8531 8402
        BEQ    loc_852F                 ; 8533 27fa
        INC    <frame_count             ; 8535 0c51
        LDA    intro_ready              ; 8537 b60e30  one bit per player
        ANDA   #$03                     ; 853A 8403
        CMPA   #$03                     ; 853C 8103
        BNE    mission_intro_loop       ; 853E 26ba  not both there yet; a player who does not play counts as arrived
        LDA    <mission                 ; 8540 9636  erase the MISSION text
        ANDA   #$01                     ; 8542 8401
        LDY    #intro_erase_msg_tbl     ; 8544 108e854e
        LDA    A,Y                      ; 8548 a6a6
        JSR    far_text_print_feb0      ; 854A bdfeb0
        RTS                             ; 854D 39

* Erase the text of the scene: message $10 MISSION 1 or $13 MISSION 4, + $80 = erase. Index mission & 1.
intro_erase_msg_tbl
        FCB    $90,$93                  ; 854E

* A stage is finished: bonus, then a loop that walks the players out (steps in stage_end_phase, AEE4), then the next mission,
* the ending or the final duel. In: mission, section. Does not return, all exits are jumps.
stage_end
        LDA    #$80                     ; 8550 8680  tells the continue code to come back here
        STA    stage_ending             ; 8552 b70e52
        LDA    #$FE                     ; 8555 86fe  stop the effects (moving floor)
        STA    IO_SOUNDLATCH            ; 8557 b7380e
        LDB    #$FF                     ; 855A c6ff  let the sound CPU take the command
loc_855C
        DECB                            ; 855C 5a
        BNE    loc_855C                 ; 855D 26fd
        CLRA                            ; 855F 4f
        JSR    far_sign_draw            ; 8560 bdfada  A = 0: erase the blinking sign
        CLR    sign_active              ; 8563 7f0e3f  no sign pending
        CLR    wall_broken              ; 8566 7f0e15  all walls of mission 3 are whole again
        LDA    #$0C                     ; 8569 860c  sound $0C
        JSR    far_sound_play           ; 856B bdfeb6  music of a cleared stage
        LDA    <mission                 ; 856E 9636
        CMPA   #$03                     ; 8570 8103  no bonus after mission 4 ...
        BEQ    loc_85D1                 ; 8572 275d
        CMPA   #$02                     ; 8574 8102  ... and after the first part of mission 3
        BNE    loc_857C                 ; 8576 2604
        TST    <section                 ; 8578 0d37  0 = first part of mission 3
        BEQ    loc_85D1                 ; 857A 2755  first part of mission 3: only a walk into the base, no bonus, area_no stays
loc_857C
        CLR    <area_no                 ; 857C 0f38
        LDA    nmi_enable               ; 857E b60e71  freeze the picture during the bonus text
        ANDA   #$7F                     ; 8581 847f
        STA    nmi_enable               ; 8583 b70e71
        LDY    #bonus_msg_tbl           ; 8586 108e86cc
        LDA    <mission                 ; 858A 9636
        LDA    A,Y                      ; 858C a6a6
        CMPA   #$FF                     ; 858E 81ff
        BEQ    loc_85D1                 ; 8590 273f
        TFR    A,B                      ; 8592 1f89  B keeps the message; delay_frames and the text routine do not change it
        JSR    far_text_print_feb0      ; 8594 bdfeb0  bonus value, $15-$17: 3000, 5000, 8000
        LDA    #$14                     ; 8597 8614  message $14: BONUS POINT
        JSR    far_text_print_feb0      ; 8599 bdfeb0
        LDA    #$40                     ; 859C 8640
        JSR    delay_frames             ; 859E bdb77c  show it for 64 frames
        TFR    B,A                      ; 85A1 1f98  message with the bonus again
        ORA    #$80                     ; 85A3 8a80  erase both texts
        JSR    far_text_print_feb0      ; 85A5 bdfeb0
        LDA    #$94                     ; 85A8 8694
        JSR    far_text_print_feb0      ; 85AA bdfeb0
        LDA    <mission                 ; 85AD 9636
        LDY    #bonus_score_tbl         ; 85AF 108e86d4
        LDA    A,Y                      ; 85B3 a6a6  score table index of the bonus
        PSHS   A                        ; 85B5 3402
        LDX    #player1                 ; 85B7 8e03a2  only active players
        LDB    player1                  ; 85BA f603a2
        BPL    loc_85C2                 ; 85BD 2a03  not active (just died): no bonus
        JSR    far_score_add_faf8       ; 85BF bdfaf8  add to the score of player 1
loc_85C2
        LEAX   <$5E,X                   ; 85C2 30885e
        LDB    player2                  ; 85C5 f60400
        BPL    loc_85CF                 ; 85C8 2a05
        LDA    ,S                       ; 85CA a6e4  the score index again
        JSR    far_score_add_faf8       ; 85CC bdfaf8  the same for player 2
loc_85CF
        PULS   A                        ; 85CF 3502
loc_85D1
        LDA    <mission                 ; 85D1 9636
        CMPA   #$02                     ; 85D3 8102  first part of mission 3 has no sound of its own
        BNE    loc_85DB                 ; 85D5 2604
        TST    <section                 ; 85D7 0d37  first part of mission 3
        BEQ    stage_end_resume         ; 85D9 270d
loc_85DB
        LDY    #stage_end_sound_tbl     ; 85DB 108e86d0
        LDA    A,Y                      ; 85DF a6a6
        CMPA   #$FF                     ; 85E1 81ff  no sound
        BEQ    stage_end_resume         ; 85E3 2703
        JSR    far_sound_play           ; 85E5 bdfeb6

* Loop of the stage end. A continue during it comes back here (continue_accepted).
stage_end_resume
        LDA    nmi_enable               ; 85E8 b60e71
        ORA    #$80                     ; 85EB 8a80  b7 = frame transfer on again
        STA    nmi_enable               ; 85ED b70e71
stage_end_loop
        CLR    sub_done                 ; 85F0 7f0e3e
        CLR    <nmi_state               ; 85F3 0f22
        LDB    com_sprite_n             ; 85F5 f621fd
        PSHS   B                        ; 85F8 3404
        JSR    far_draw_list_send       ; 85FA bdff1a  the same frame as main_loop from here on
        JSR    far_mission_events_run   ; 85FD bdfef5  doors, lift and gate used by the walk
        JSR    b3_ending_update         ; 8600 bdb7c0  ending of mission 4 for a single survivor; B = 0 while it has the control
        LDA    <mission                 ; 8603 9636
        CMPA   #$04                     ; 8605 8104
        BEQ    loc_8621                 ; 8607 2718  mission = 4: the ending is over
        TSTB                            ; 8609 5d
        BEQ    stage_end_wait_sprites   ; 860A 2718  ending: only name entry and display
        JSR    stage_end_update         ; 860C bdaee4  move the players to the next step of the sequence
        JSR    far_enemies_update       ; 860F bdfd0c
        JSR    far_items_update         ; 8612 bdfd15  items still fly and fall
        JSR    far_enemies_spawn        ; 8615 bdfed7  already creates the enemies of the next section
        JSR    credit_draw              ; 8618 bd8431
        JSR    far_scroll_update        ; 861B bdfdf9
        JSR    b3_ending_object_update  ; 861E bdb7d3  the woman at the end of mission 4
loc_8621
        JSR    ending_name_entry        ; 8621 bd86d8  letters of the high score name
stage_end_wait_sprites
        LDA    sub_done                 ; 8624 b60e3e  wait for the sprite list, transfer, wait for the NMI: as in main_loop
        BEQ    stage_end_wait_sprites   ; 8627 27fb
        JSR    sub_cpu_halt_wait        ; 8629 bd8a8c
        PULS   B                        ; 862C 3504
        JSR    far_sprites_hide_rest    ; 862E bdfead  blank the sprites that are no longer used
        LDA    <nmi_state               ; 8631 9622  frame ready for the NMI
        ORA    #$01                     ; 8633 8a01
        STA    <nmi_state               ; 8635 9722
        CLR    IO_NMI_ACK               ; 8637 7f380b
loc_863A
        LDA    <nmi_state               ; 863A 9622
        ANDA   #$02                     ; 863C 8402  transferred
        BEQ    loc_863A                 ; 863E 27fa
        LDA    stage_end_phase          ; 8640 b60e2d
        ANDA   #$3F                     ; 8643 843f  only in step 0; b7 (step started) does not count
        BNE    loc_8659                 ; 8645 2612
        LDA    player1                  ; 8647 b603a2  somebody is still active
        ORA    player2                  ; 864A ba0400
        BMI    loc_8659                 ; 864D 2b0a
        LDA    p1_lives                 ; 864F b603ea  somebody has a life left and will be put back
        ORA    p2_lives                 ; 8652 ba0448
        LBEQ   game_over                ; 8655 10270245  nobody active and no life left: the last life was lost in step 0. Forced only; a continue comes back to $85E8
loc_8659
        INC    <frame_count             ; 8659 0c51
        LDA    stage_end_phase          ; 865B b60e2d
        CMPA   #$FF                     ; 865E 81ff  $FF = sequence finished, written by the last step
        BNE    stage_end_loop           ; 8660 268e
        LDA    <mission                 ; 8662 9636  where does the game go on
        CMPA   #$03                     ; 8664 8103  mission 4, both players alive: prepare the final duel
        BNE    stage_end_leave          ; 8666 2628
        LDA    <area_no                 ; 8668 9638  area 0: the duel is not reached yet
        BEQ    stage_end_leave          ; 866A 2724  area 0: mission 4 has only just begun, the walk ended mission 3
        LDA    <player_mask             ; 866C 9629
        ANDA   #$03                     ; 866E 8403
        CMPA   #$03                     ; 8670 8103  only one player left: no duel
        BNE    stage_end_leave          ; 8672 261c
        LDA    stage_flags              ; 8674 b609f2  let stage_flags be raised again in the same section
        ANDA   #$3F                     ; 8677 843f
        STA    stage_flags              ; 8679 b709f2
        LDA    nmi_enable               ; 867C b60e71
        ANDA   #$7F                     ; 867F 847f
        STA    nmi_enable               ; 8681 b70e71
        LDA    #$80                     ; 8684 8680
        JSR    delay_frames             ; 8686 bdb77c  128 frames to read the text
        LDA    #$8F                     ; 8689 868f  erase message $0F: LET'S FIGHT 1PLAYER VS 2PLAYER
        JSR    far_text_print_feb0      ; 868B bdfeb0  erase it
        BRA    loc_8693                 ; 868E 2003

* No duel: clear the flags of the section and go on.
stage_end_leave
        CLR    stage_flags              ; 8690 7f09f2
loc_8693
        CLR    stage_end_phase          ; 8693 7f0e2d  step 0 for the next stage end
        CLR    stage_end_ready          ; 8696 7f0e2e  nobody has arrived
        LDA    <mission                 ; 8699 9636
        CMPA   #$04                     ; 869B 8104  the game is complete
        BNE    loc_86AE                 ; 869D 260f  the ending has counted mission up to 4
        CLR    stage_flags              ; 869F 7f09f2  reached after the ending (executed in forced runs): a new game starts clean
        CLR    nmi_enable               ; 86A2 7f0e71
        TST    <credits                 ; 86A5 0d21  BCD, 0 = none
        LBNE   credit_wait_start        ; 86A7 1026fa99  credits left: back to the start page
        JMP    attract_start            ; 86AB 7e80ba  in_game is cleared there
loc_86AE
        CMPA   #$03                     ; 86AE 8103  mission 4 needs a closer look, all others start normally
        LBNE   mission_start            ; 86B0 1026fc31  next mission
        TST    <area_no                 ; 86B4 0d38  area 0 = it has just been reached
        LBEQ   mission_start            ; 86B6 1027fc2b
        LDA    <player_mask             ; 86BA 9629  both players still in: duel
        ANDA   #$03                     ; 86BC 8403
        CMPA   #$03                     ; 86BE 8103
        LBNE   mission_start            ; 86C0 1026fc21
        LDA    #$09                     ; 86C4 8609  sound 9 for the duel
        JSR    far_sound_play           ; 86C6 bdfeb6
        JMP    play_start               ; 86C9 7e836a  the duel: no new set-up, the players keep their places

* Message with the bonus by mission: $15 = 3000, $16 = 5000, $17 = 8000 points, $FF = none.
bonus_msg_tbl
        FCB    $15,$16,$17,$FF          ; 86CC

* Second sound of the stage end by mission (after the bonus), $FF = none.
stage_end_sound_tbl
        FCB    $0E,$0E,$0E,$FF          ; 86D0

* Index into the score table b0:43BF by mission: 3000, 5000, 8000, none.
bonus_score_tbl
        FCB    $15,$17,$1A,$00          ; 86D4

* Mission 4 with one player left: high score name entry during the ending, for the player whose status has b5 (set by final_duel_check).
ending_name_entry
        LDA    <mission                 ; 86D8 9636
        CMPA   #$03                     ; 86DA 8103
        BNE    loc_8704                 ; 86DC 2626
        LDA    <player_mask             ; 86DE 9629  two players left: the duel comes first
        ANDA   #$03                     ; 86E0 8403
        CMPA   #$03                     ; 86E2 8103
        BEQ    loc_8704                 ; 86E4 271e
        LDX    #player1                 ; 86E6 8e03a2
        CLR    <cur_player              ; 86E9 0f2a  the entry reads the controls of cur_player
        LDA    <$4C,X                   ; 86EB a6884c
        BITA   #$20                     ; 86EE 8520  status b5 = name entry pending
        BEQ    loc_86F5                 ; 86F0 2703
        JSR    far_name_entry_update    ; 86F2 bdff54  the winner may enter his name if his score is good enough
loc_86F5
        LEAX   <$5E,X                   ; 86F5 30885e  the same for player 2
        INC    <cur_player              ; 86F8 0c2a
        LDA    <$4C,X                   ; 86FA a6884c
        BITA   #$20                     ; 86FD 8520
        BEQ    loc_8704                 ; 86FF 2703
        JSR    far_name_entry_update    ; 8701 bdff54  the same for player 2
loc_8704
        RTS                             ; 8704 39

* The player in cur_player is out and has no life left: name entry while status b5 is set, else take him off player_mask,
* decide the final duel, blink the prompt and let him join again. In: cur_player (X is found from it). All registers kept.
player_out
        PSHS   U,Y,X,B,A                ; 8705 3476  executed only when a player has no lives left (coverage runs had endless lives)
        LDX    #player1                 ; 8707 8e03a2
        LDU    #player2                 ; 870A ce0400  U = the other player, not used by anything called here
        TST    <cur_player              ; 870D 0d2a
        BEQ    loc_8717                 ; 870F 2706
        LEAX   <$5E,X                   ; 8711 30885e
        LDU    #player1                 ; 8714 ce03a2
loc_8717
        LDA    <$4C,X                   ; 8717 a6884c
        ANDA   #$20                     ; 871A 8420  b5 = name entry pending
        BEQ    loc_8728                 ; 871C 270a
        TST    <$48,X                   ; 871E 6d8848  b5 with lives left: not a name entry
        BNE    loc_8728                 ; 8721 2605
        JSR    far_name_entry_update    ; 8723 bdff54  one step of the entry per call; clears b5 when it is finished
        BRA    loc_8749                 ; 8726 2021
loc_8728
        LDA    <player_mask             ; 8728 9629  clear the joined bit
        LDB    <cur_player              ; 872A d62a
        LDY    #player_mask_tbl         ; 872C 108e87bd
        ANDA   B,Y                      ; 8730 a4a5
        STA    <player_mask             ; 8732 9729  b7 (two player game) stays set
        JSR    bank1_push               ; 8734 bdfda0
        JSR    v_final_duel_check       ; 8737 bd4099  final duel: C = 1 when the partner wins by this death; his status gets b6 (stage finished) and b5 (name entry)
        PSHS   CC                       ; 873A 3401
        JSR    bank1_pop                ; 873C bdfdb2
        PULS   CC                       ; 873F 3501
        BCS    loc_8749                 ; 8741 2506  the game is won, no prompt
        JSR    prompt_blink             ; 8743 bd87c1  text at his score
        JSR    player_try_join          ; 8746 bd874b  join again by start button and credit
loc_8749
        PULS   A,B,X,Y,U,PC             ; 8749 35f6

* Let the player in when his start button is pressed and a credit is there. In: X object, cur_player. Registers kept.
* Out: when he joins: credits - 1, new lives, score 0, status 0, bit in player_mask, object active, clock restarted.
player_try_join
        PSHS   Y,X,B,A                  ; 874B 3436
        TST    <credits                 ; 874D 0d21
        BEQ    loc_87B9                 ; 874F 2768
        LDB    IO_P1                    ; 8751 f63800  active low
        COMB                            ; 8754 53
        ANDB   #$C0                     ; 8755 c4c0  b6 = start 1, b7 = start 2
        BEQ    loc_87B9                 ; 8757 2760
        TST    <cur_player              ; 8759 0d2a
        BNE    loc_8763                 ; 875B 2606
        CMPB   #$40                     ; 875D c140  player 1: only start 1 alone
        BNE    loc_87B9                 ; 875F 2658
        BEQ    loc_8767                 ; 8761 2704
loc_8763
        CMPB   #$40                     ; 8763 c140  player 2: start 2, also together with start 1
        BEQ    loc_87B9                 ; 8765 2752
loc_8767
        LDA    <credits                 ; 8767 9621  not in the coverage logs, they never press start in a game; runs in forced tests
        ADDA   #$99                     ; 8769 8b99  BCD - 1
        DAA                             ; 876B 19
        STA    <credits                 ; 876C 9721  credit paid
        LDA    <cur_player              ; 876E 962a
        STA    <tmp0                    ; 8770 9700
        JSR    lives_from_dsw           ; 8772 bd825b  tmp0 = player number selects the result byte
        LDY    #$0000                   ; 8775 108e0000  result of lives_from_dsw
        LDA    <cur_player              ; 8779 962a  tmp0 or tmp1
        LDB    A,Y                      ; 877B e6a6
        STB    <$48,X                   ; 877D e78848  new lives
        LDD    #$0000                   ; 8780 cc0000  +$4D = extra lives earned by score
        STA    <$4D,X                   ; 8783 a7884d
        STA    <$4C,X                   ; 8786 a7884c  back in the game
        STD    <$49,X                   ; 8789 ed8849  score = 0
        STA    <$4B,X                   ; 878C a7884b  lowest byte of the score
        LDA    #$00                     ; 878F 8600  number 0 / 5 = score of player 1 / 2
        TST    <cur_player              ; 8791 0d2a
        BEQ    loc_8797                 ; 8793 2702
        LDA    #$05                     ; 8795 8605
loc_8797
        JSR    far_print_number_feb3    ; 8797 bdfeb3  print the score 000000
        LDA    <player_mask             ; 879A 9629  joined bit; for player 2 also b7 = two player game
        LDB    <cur_player              ; 879C d62a
        LDY    #player_mask_tbl         ; 879E 108e87bd
        ADDB   #$02                     ; 87A2 cb02  second half of the mask table: join
        ORA    B,Y                      ; 87A4 aaa5
        STA    <player_mask             ; 87A6 9729
        LDY    #prompt_erase_tbl        ; 87A8 108e87bb
        LDB    <cur_player              ; 87AC d62a
        LDA    B,Y                      ; 87AE a6a5
        JSR    far_text_print_feb0      ; 87B0 bdfeb0  erase the prompt over the score
        JSR    far_player_respawn_place ; 87B3 bdfcaa  set up the player object
        JSR    far_clock_init           ; 87B6 bdfcbe  restart the mission timer for everybody, also when the partner is still playing
loc_87B9
        PULS   A,B,X,Y,PC               ; 87B9 35b6

* Erase message $0B or $0C, the texts at the score of player 1 / 2 ($80 + message).
prompt_erase_tbl
        FCB    $8B,$8C                  ; 87BB

* player_mask: AND masks to remove player 1 / 2, OR masks to add player 1 / 2 (the second also sets two player game).
player_mask_tbl
        FCB    $FE,$FD                  ; 87BD
        FCB    $01,$82                  ; 87BF

* Blinking prompt at the score of a player who is out: GAME OVER in turn with INSERT COIN or PUSH 1P / 2P.
* In: cur_player, player_mask, credits. State: start_blink_timer, start_blink_phase (b7 0 = text on, b0 which text); shared by both players.
prompt_blink
        LEAS   <<-3,S                   ; 87C1 327d  S+0 = 1 while the text is off, S+1 = 3 * player
        INC    start_blink_timer        ; 87C3 7c0e34
        LDA    start_blink_timer        ; 87C6 b60e34
        LDY    #blink_time_tbl          ; 87C9 108e882d
        LDB    start_blink_phase        ; 87CD f60e35  b7 of the phase: 0 = text is on, 1 = text is off
        ROLB                            ; 87D0 59  b7 to b0 through the carry
        ROLB                            ; 87D1 59
        ANDB   #$01                     ; 87D2 c401
        CMPA   B,Y                      ; 87D4 a1a5
        BCS    loc_882A                 ; 87D6 2552  phase not over
        CLR    start_blink_timer        ; 87D8 7f0e34
        STB    ,S                       ; 87DB e7e4  phase of the text for the test at $8809
        LDY    #prompt_msg_tbl          ; 87DD 108e882f
        TST    <player_mask             ; 87E1 0d29
        BMI    loc_87EF                 ; 87E3 2b0a  two player game
        LEAY   <<6,Y                    ; 87E5 3126  one player game: only the prompts for player 2
        CLRB                            ; 87E7 5f  PUSH 2P START
        TST    <credits                 ; 87E8 0d21
        BNE    loc_87ED                 ; 87EA 2601
        INCB                            ; 87EC 5c  no credit: INSERT COIN
loc_87ED
        BRA    loc_8807                 ; 87ED 2018
loc_87EF
        LDB    start_blink_phase        ; 87EF f60e35  b0 of the phase: GAME OVER or the other text
        ANDB   #$01                     ; 87F2 c401  0 = GAME OVER, 1 = the other text
        LDA    <cur_player              ; 87F4 962a
        LSLA                            ; 87F6 48  3 entries per player
        ADDA   <cur_player              ; 87F7 9b2a
        STA    <<1,S                    ; 87F9 a761  first entry of this player
        TFR    B,A                      ; 87FB 1f98
        ADDB   <<1,S                    ; 87FD eb61
        TSTA                            ; 87FF 4d  GAME OVER does not depend on the credits
        BEQ    loc_8807                 ; 8800 2705
        TST    <credits                 ; 8802 0d21
        BEQ    loc_8807                 ; 8804 2701
        INCB                            ; 8806 5c  credit there: PUSH instead of INSERT COIN
loc_8807
        LDA    B,Y                      ; 8807 a6a5
        TST    ,S                       ; 8809 6de4  text was off: print it, else erase it
        BNE    loc_881F                 ; 880B 2612
        LDA    #$8B                     ; 880D 868b  text off: erase it
        TST    <cur_player              ; 880F 0d2a
        BEQ    loc_8815                 ; 8811 2702
        LDA    #$8C                     ; 8813 868c
loc_8815
        LDB    start_blink_phase        ; 8815 f60e35
        EORB   #$81                     ; 8818 c881  next text, switch on
        STB    start_blink_phase        ; 881A f70e35
        BRA    loc_8827                 ; 881D 2008
loc_881F
        LDB    start_blink_phase        ; 881F f60e35
        EORB   #$80                     ; 8822 c880  keep the text, switch off
        STB    start_blink_phase        ; 8824 f70e35  b7 = 0 text on, 1 text off
loc_8827
        JSR    far_text_print_feb0      ; 8827 bdfeb0
loc_882A
        LEAS   <<3,S                    ; 882A 3263
        RTS                             ; 882C 39

* Passes per blink phase: text on 64, off 8. Used by all blinking texts.
blink_time_tbl
        FCB    $40,$08                  ; 882D

* Messages of prompt_blink. 3 per player: GAME OVER, INSERT COIN, PUSH nP. Last line: one player game, PUSH 2P / INSERT COIN.
prompt_msg_tbl
        FCB    $09,$0B,$18              ; 882F
        FCB    $0A,$0C,$19              ; 8832
        FCB    $19,$0C                  ; 8835

* Both players are out in this pass: use up a life, run the name entry, or end the game. In: p1_status, p2_status. Goes to
* play_start or game_over. In a one player game player 2 always counts as out, so every lost life of player 1 comes here.
all_players_out
        CLR    nmi_enable               ; 8837 7f0e71  no transfer while the players are put back
        LDA    p1_status                ; 883A b603ee  executed in normal games; the coverage runs reached only the path with lives left
        NOP                             ; 883D 12  FIX game_over: the bits of player 2 are not shifted any more
        ORA    p2_status                ; 883E ba044c  player 2 is not shifted: his b6 gets in too. When the section was won in this same pass GAME OVER is skipped (see bugs/f80.md)
        ANDA   #$20                     ; 8841 8420  FIX game_over: b5 = his name entry
        BNE    loc_884D                 ; 8843 2608  not over yet: name entry pending
        LDA    p1_lives                 ; 8845 b603ea  any lives left
        ORA    p2_lives                 ; 8848 ba0448
        BEQ    game_over                ; 884B 2751  nobody: end of the game
loc_884D
        LDX    #player1                 ; 884D 8e03a2
        CLR    <cur_player              ; 8850 0f2a
        LDA    p1_lives                 ; 8852 b603ea
        BEQ    loc_885C                 ; 8855 2705
        JSR    player_respawn           ; 8857 bd84c2  player 1 plays on
        BRA    loc_8866                 ; 885A 200a
loc_885C
        LDA    <$4C,X                   ; 885C a6884c
        ANDA   #$20                     ; 885F 8420  name entry pending
        BEQ    loc_8866                 ; 8861 2703
        JSR    far_name_entry_update    ; 8863 bdff54  one step of the entry; player_step has made one in this pass already, so letters and time limit run at double speed
loc_8866
        LEAX   <$5E,X                   ; 8866 30885e
        INC    <cur_player              ; 8869 0c2a
        LDA    p2_lives                 ; 886B b60448  the same for player 2
        BEQ    loc_8875                 ; 886E 2705
        JSR    player_respawn           ; 8870 bd84c2  only in a two player game when both die in the same pass
        BRA    loc_887F                 ; 8873 200a
loc_8875
        LDA    <$4C,X                   ; 8875 a6884c
        ANDA   #$20                     ; 8878 8420
        BEQ    loc_887F                 ; 887A 2703
        JSR    far_name_entry_update    ; 887C bdff54
loc_887F
        CLR    <cur_player              ; 887F 0f2a
        BITA   #$00                     ; 8881 8500  FIX entry_speed: never true, so no extra step by chance
        BEQ    loc_888D                 ; 8883 2708
        TST    p1_lives                 ; 8885 7d03ea  forced: runs when the entry of player 2 is pending
        BNE    loc_888D                 ; 8888 2603
        JSR    player_out               ; 888A bd8705
loc_888D
        INC    <cur_player              ; 888D 0c2a
        BITA   #$00                     ; 888F 8500  FIX entry_speed: the same for player 2
        BEQ    loc_889B                 ; 8891 2708
        TST    p2_lives                 ; 8893 7d0448
        BNE    loc_889B                 ; 8896 2603
        JSR    player_out               ; 8898 bd8705
loc_889B
        JMP    play_start               ; 889B 7e836a

* GAME OVER page, then the continue countdown. Out: play_start or stage_end_resume when a player continues, else the start page or attract mode.
game_over
        CLR    nmi_enable               ; 889E 7f0e71  not in the coverage logs (endless lives); normal code, runs in every lost game
        LDA    #$8B                     ; 88A1 868b  erase the prompts of both players
        JSR    far_text_print_feb0      ; 88A3 bdfeb0
        LDA    #$8C                     ; 88A6 868c
        JSR    far_text_print_feb0      ; 88A8 bdfeb0
        LDA    #$09                     ; 88AB 8609  message 9: GAME OVER (player 1)
        JSR    far_text_print_feb0      ; 88AD bdfeb0
        LDA    <player_mask             ; 88B0 9629
        BPL    loc_88B9                 ; 88B2 2a05  one player game: no text for player 2
        LDA    #$0A                     ; 88B4 860a  message $0A: GAME OVER (player 2)
        JSR    far_text_print_feb0      ; 88B6 bdfeb0
loc_88B9
        LDA    #$80                     ; 88B9 8680  for 128 frames
        JSR    delay_frames             ; 88BB bdb77c
        LDA    #$8B                     ; 88BE 868b  the texts have the same places as INSERT COIN: this erases GAME OVER
        JSR    far_text_print_feb0      ; 88C0 bdfeb0
        LDA    #$8C                     ; 88C3 868c
        JSR    far_text_print_feb0      ; 88C5 bdfeb0
        LDD    #$0280                   ; 88C8 cc0280  640 frames, about 11 seconds, to continue; the time is not shown
        STD    continue_timer           ; 88CB fd0e4d
        LDA    <mission                 ; 88CE 9636
        CMPA   #$03                     ; 88D0 8103
        BNE    continue_loop            ; 88D2 2604
        TST    <section                 ; 88D4 0d37  section 1 of mission 4 = the duel: nobody can continue
        BNE    continue_expired         ; 88D6 2631

* Once per frame: blink CONTINUE and look at the start buttons.
continue_loop
        JSR    continue_blink           ; 88D8 bd8933
        CLR    <cur_player              ; 88DB 0f2a
        LDX    #player1                 ; 88DD 8e03a2
        JSR    player_try_join          ; 88E0 bd874b  with start button and credit
        LDA    player1                  ; 88E3 b603a2  active again: a player has continued
        BMI    continue_accepted        ; 88E6 2b35
        LDA    <player_mask             ; 88E8 9629
        BPL    loc_88F9                 ; 88EA 2a0d  b7 clear: only player 1 is asked
        INC    <cur_player              ; 88EC 0c2a  player 2
        LEAX   <$5E,X                   ; 88EE 30885e
        JSR    player_try_join          ; 88F1 bd874b
        LDA    player2                  ; 88F4 b60400
        BMI    continue_accepted        ; 88F7 2b24
loc_88F9
        LDA    #$01                     ; 88F9 8601  one frame
        JSR    delay_frames             ; 88FB bdb77c
        LDD    continue_timer           ; 88FE fc0e4d
        SUBD   #$0001                   ; 8901 830001
        STD    continue_timer           ; 8904 fd0e4d  one frame less
        BNE    continue_loop            ; 8907 26cf

* Nobody continued: empty the screen, then start page or attract mode.
continue_expired
        JSR    far_clear_bg_vram        ; 8909 bdfe9b
        JSR    far_clear_fg_vram        ; 890C bdfe98
        JSR    far_clear_sprites        ; 890F bdfe9e
        TST    <credits                 ; 8912 0d21  credits left: start page, else attract mode
        LBNE   credit_wait_start        ; 8914 1026f82c
        CLR    <in_game                 ; 8918 0f26
        JMP    attract_start            ; 891A 7e80ba

* A player has continued: the game goes on in the same place. The partner can join later by his own prompt.
continue_accepted
        LDA    #$8B                     ; 891D 868b
        JSR    far_text_print_feb0      ; 891F bdfeb0
        LDA    #$8C                     ; 8922 868c
        JSR    far_text_print_feb0      ; 8924 bdfeb0
        LDA    #$40                     ; 8927 8640  no effect, A is loaded again
        LDA    stage_ending             ; 8929 b60e52
        LBNE   stage_end_resume         ; 892C 1026fcb8  b7: the game was lost during the stage end, return to it
        JMP    play_start               ; 8930 7e836a

* Blink CONTINUE (messages $21 and $22 at the scores of players 1 and 2) and show the credits. Called once per frame.
continue_blink
        LEAS   <<-2,S                   ; 8933 327e
        INC    start_blink_timer        ; 8935 7c0e34
        LDA    start_blink_timer        ; 8938 b60e34
        LDY    #blink_time_tbl          ; 893B 108e882d
        LDB    start_blink_phase        ; 893F f60e35  b0: 0 = text on
        ANDB   #$01                     ; 8942 c401
        CMPA   B,Y                      ; 8944 a1a5
        BCS    loc_8974                 ; 8946 252c  phase not over
        LDA    #$21                     ; 8948 8621  text was off: print
        STA    ,S                       ; 894A a7e4
        LDA    #$22                     ; 894C 8622
        STA    <<1,S                    ; 894E a761
        TSTB                            ; 8950 5d  1 = the text was off
        BNE    loc_895B                 ; 8951 2608
        LDA    #$A1                     ; 8953 86a1  text was on: erase ($80 + message)
        STA    ,S                       ; 8955 a7e4
        LDA    #$A2                     ; 8957 86a2
        STA    <<1,S                    ; 8959 a761
loc_895B
        CLR    start_blink_timer        ; 895B 7f0e34
        LDA    start_blink_phase        ; 895E b60e35  other phase
        EORA   #$01                     ; 8961 8801
        STA    start_blink_phase        ; 8963 b70e35
        LDA    ,S                       ; 8966 a6e4  S+0 = message for player 1
        JSR    far_text_print_feb0      ; 8968 bdfeb0
        TST    <player_mask             ; 896B 0d29  two player game
        BPL    loc_8974                 ; 896D 2a05
        LDA    <<1,S                    ; 896F a661  S+1 = message for player 2
        JSR    far_text_print_feb0      ; 8971 bdfeb0
loc_8974
        LDA    #$04                     ; 8974 8604  number field 4 = credits
        JSR    far_print_number_feb3    ; 8976 bdfeb3
        LEAS   <<2,S                    ; 8979 3262
        RTS                             ; 897B 39

* Called by the FIRQ: debounce the coin switches, count coins to credits, leave the attract mode with the first credit.
* The game stands still while the switch is closed, because this runs inside the interrupt and waits for the release.
coin_poll
        LEAS   <<-2,S                   ; 897C 327e  S+0 = chute, S+1 = price setting
        LDA    nmi_enable               ; 897E b60e71
        STA    nmi_enable_save          ; 8981 b70e72  give it back at the end
        LDA    IO_P2                    ; 8984 b63801  b7 = coin 2, b6 = coin 1, active low
        COMA                            ; 8987 43
        LDB    IO_EXTRA                 ; 8988 f63802  b0 = service coin, active low
        COMB                            ; 898B 53
        LSRB                            ; 898C 54  service coin into the carry
        RORA                            ; 898D 46  A b7 = service, b6 = coin 2, b5 = coin 1
        ANDA   #$E0                     ; 898E 84e0  nothing closed: the usual case
        LBEQ   coin_poll_exit           ; 8990 102700bb
        STA    <coin_bits               ; 8994 9720
        CLR    nmi_enable               ; 8996 7f0e71  the NMI must not copy an unfinished frame meanwhile
        LBSR   coin_sample              ; 8999 1700bc  four more samples must confirm it
        LBEQ   coin_poll_exit           ; 899C 102700af  bounced: not a coin
        LBSR   coin_sample              ; 89A0 1700b5
        LBEQ   coin_poll_exit           ; 89A3 102700a8
        LBSR   coin_sample              ; 89A7 1700ae
        LBEQ   coin_poll_exit           ; 89AA 102700a1
        LBSR   coin_sample              ; 89AE 1700a7
        LBEQ   coin_poll_exit           ; 89B1 1027009a
coin_wait_release
        LDA    IO_P2                    ; 89B5 b63801  wait until the switch is released
        COMA                            ; 89B8 43
        LDB    IO_EXTRA                 ; 89B9 f63802
        COMB                            ; 89BC 53
        LSRB                            ; 89BD 54
        RORA                            ; 89BE 46
        ANDA   #$E0                     ; 89BF 84e0
        BNE    coin_wait_release        ; 89C1 26f2  still closed
        LDA    #$02                     ; 89C3 8602  sound 2: coin
        STA    IO_SOUNDLATCH            ; 89C5 b7380e
        CLR    ,S                       ; 89C8 6fe4  chute 0
        CLRB                            ; 89CA 5f
        LDA    <coin_bits               ; 89CB 9620  b7 = service, wins over the others when several are closed; coin 2 wins over coin 1
        BMI    loc_89DE                 ; 89CD 2b0f  service coin: price 1 coin 1 credit, counted in chute 0
        LDB    IO_DSW0                  ; 89CF f63803
        COMB                            ; 89D2 53
        ANDB   #$3F                     ; 89D3 c43f  b2-b0 price of chute 0, b5-b3 of chute 1
        LSLA                            ; 89D5 48
        LSLA                            ; 89D6 48
        BCC    loc_89DE                 ; 89D7 2405  not coin 2
        INC    ,S                       ; 89D9 6ce4  chute 1, DSW0 b5-b3
        LSRB                            ; 89DB 54
        LSRB                            ; 89DC 54
        LSRB                            ; 89DD 54
loc_89DE
        ANDB   #$07                     ; 89DE c407  price setting 0-7
        STB    <<1,S                    ; 89E0 e761
        LDY    #$002D                   ; 89E2 108e002d  one coin counter per chute
        LDX    #coins_needed_tbl        ; 89E6 8e8a6f
        LDA    ,S                       ; 89E9 a6e4
        LDB    A,Y                      ; 89EB e6a6
        ADDB   #$01                     ; 89ED cb01  one coin more in this chute
        STB    A,Y                      ; 89EF e7a6
        TFR    B,A                      ; 89F1 1f98
        LDB    <<1,S                    ; 89F3 e661
        CMPA   B,X                      ; 89F5 a185  not enough coins yet
        BCS    coin_poll_exit           ; 89F7 2556
        LDA    ,S                       ; 89F9 a6e4  payout: coin counter back to 0
        CLR    A,Y                      ; 89FB 6fa6
        LDX    #credits_given_tbl       ; 89FD 8e8a77
        LDA    <credits                 ; 8A00 9621  BCD addition
        ADDA   B,X                      ; 8A02 ab85
        DAA                             ; 8A04 19
        BCC    loc_8A09                 ; 8A05 2402
        LDA    #$99                     ; 8A07 8699  credits are limited to 99; only with 100 or more, not reached in play
loc_8A09
        STA    <credits                 ; 8A09 9721
        LDA    ending_flags             ; 8A0B b60b03  b7 set = the ending has left the game picture: do not print into it
        BMI    loc_8A25                 ; 8A0E 2b15
        LDA    <bank_shadow             ; 8A10 963a  the interrupted code may run in any bank
        PSHS   A                        ; 8A12 3402
        ANDA   #$1F                     ; 8A14 841f  the text routine expects bank 0 and changes the bank register
        STA    <bank_shadow             ; 8A16 973a
        STA    IO_BANKSWITCH            ; 8A18 b73808
        JSR    credit_number_draw       ; 8A1B bd8436
        PULS   A                        ; 8A1E 3502
        STA    <bank_shadow             ; 8A20 973a
        STA    IO_BANKSWITCH            ; 8A22 b73808
loc_8A25
        LDA    <in_game                 ; 8A25 9626  already playing
        BNE    coin_poll_exit           ; 8A27 2626
        LDS    #$0FFF                   ; 8A29 10ce0fff  attract mode: drop the stack and go to the start page
        LDU    #u_stack_top             ; 8A2D ce0eff  as at reset
        CLR    nmi_enable               ; 8A30 7f0e71
        CLR    IO_IRQ_ACK               ; 8A33 7f380d
        LDA    #$44                     ; 8A36 8644  b5 off, because the FIRQ does not return; b6 and b2 are tested nowhere
        STA    <nmi_state               ; 8A38 9722
        INC    <in_game                 ; 8A3A 0c26  1 = a game: sound on, no second jump from here
        ANDCC  #$AF                     ; 8A3C 1caf  interrupts on again: this is no interrupt any more
        LDA    #$01                     ; 8A3E 8601
        JSR    delay_frames             ; 8A40 bdb77c
        LDA    <bank_shadow             ; 8A43 963a  bank 0 for the start page
        ANDA   #$1F                     ; 8A45 841f
        STA    <bank_shadow             ; 8A47 973a
        STA    IO_BANKSWITCH            ; 8A49 b73808
        JMP    credit_wait_start        ; 8A4C 7e8144
coin_poll_exit
        LEAS   <<2,S                    ; 8A4F 3262  not a payout, or in a game: normal return
        LDB    nmi_enable_save          ; 8A51 f60e72
        STB    nmi_enable               ; 8A54 f70e71
        RTS                             ; 8A57 39

* Wait 505 loops (about 2 ms), then read the coin switches again. In: coin_bits. Out: A = switches of coin_bits still closed, Z.
coin_sample
        LDX    #coin_history            ; 8A58 8e01f9
loc_8A5B
        LEAX   <<-1,X                   ; 8A5B 301f  a delay of 12 cycles per loop
        CMPX   #$0000                   ; 8A5D 8c0000
        BNE    loc_8A5B                 ; 8A60 26f9
        LDA    IO_P2                    ; 8A62 b63801
        COMA                            ; 8A65 43
        LDB    IO_EXTRA                 ; 8A66 f63802
        COMB                            ; 8A69 53
        LSRB                            ; 8A6A 54  the same bit order as at $898D
        RORA                            ; 8A6B 46
        ANDA   <coin_bits               ; 8A6C 9420  only those seen the first time
        RTS                             ; 8A6E 39

* Coins needed for a payout by the inverted switch value: 1C1C, 1C2C, 1C3C, 1C4C, 1C5C, 2C1C, 3C1C, 4C1C.
coins_needed_tbl
        FCB    $01,$01,$01,$01,$01,$02,$03,$04 ; 8A6F

* Credits per payout by the inverted switch value, together with the table above.
credits_given_tbl
        FCB    $01,$02,$03,$04,$05,$01,$01,$01 ; 8A77

* Demo only: full energy ($99) for both players in every pass, so they cannot lose it.
demo_energy_refill
        LDA    <in_game                 ; 8A7F 9626
        BNE    loc_8A8B                 ; 8A81 2608
        LDA    #$99                     ; 8A83 8699
        STA    p1_energy                ; 8A85 b703c1
        STA    p2_energy                ; 8A88 b7041f
loc_8A8B
        RTS                             ; 8A8B 39

* Ask the sprite CPU to stop (b4) and wait until it does; after that the shared RAM belongs to the main CPU.
sub_cpu_halt_wait
        LDA    <bank_shadow             ; 8A8C 963a
        ORA    #$10                     ; 8A8E 8a10  b4 = halt request
        STA    <bank_shadow             ; 8A90 973a  the shadow keeps the halt bit
        STA    IO_BANKSWITCH            ; 8A92 b73808
loc_8A95
        LDA    IO_EXTRA                 ; 8A95 b63802
        ANDA   #$10                     ; 8A98 8410  IO_EXTRA b4 = 1 while the sprite CPU still runs
        BNE    loc_8A95                 ; 8A9A 26f9
        RTS                             ; 8A9C 39

* Update one active player: input, contacts, damage, state routine, floor effects, picture border, draw. In: X object, cur_player. All registers kept.
* Input and drawing run in every pass; the contacts and all states except 0 only in every second pass (the players take turns).
player_update
        PSHS   U,Y,X,DP,B,A             ; 8A9D 347e
        CLRB                            ; 8A9F 5f  direct page 0
        TFR    B,DP                     ; 8AA0 1f9b
        LBSR   player_read_input        ; 8AA2 1700bd
        LDB    <frame_count             ; 8AA5 d651
        ANDB   #$01                     ; 8AA7 c401  player 1 has the odd passes, player 2 the even ones
        CMPB   <cur_player              ; 8AA9 d12a
        BEQ    loc_8AC0                 ; 8AAB 2713  this part and all states except 0 run every second frame, the players take turns
        LDA    <<1,X                    ; 8AAD a601
        CMPA   #$16                     ; 8AAF 8116  type $16 is set by state $18 only for its duration
        BEQ    loc_8AB7                 ; 8AB1 2704  $16 = pictures of the sinking in state $18: keep them
        LDA    <cur_player              ; 8AB3 962a  type = player number, repaired in case a scene has changed it
        STA    <<1,X                    ; 8AB5 a701
loc_8AB7
        JSR    player_time_over_stub    ; 8AB7 bda8d1  clock at 0: the player dies
        JSR    player_touch_item        ; 8ABA bda8bc  pick up, kick or be hit by the item he touches (+$34 b7)
        JSR    far_object_bullet_contact ; 8ABD bdfd18  mission 4: bullets of the last boss
loc_8AC0
        JSR    far_damage_apply         ; 8AC0 bdfed4  carry out a pending hit: energy, new state
        LDA    <$21,X                   ; 8AC3 a68821  0 = nothing in the hands
        BEQ    loc_8AD0                 ; 8AC6 2708
        LDY    <$41,X                   ; 8AC8 10ae8841  Y = the carried item
        LDA    <<3,X                    ; 8ACC a603  the weapon turns with the player
        STA    <<3,Y                    ; 8ACE a723
loc_8AD0
        LDA    <$1B,X                   ; 8AD0 a6881b  state number without b7
        ANDA   #$3F                     ; 8AD3 843f
        CMPA   #$00                     ; 8AD5 8100
        BEQ    loc_8AEC                 ; 8AD7 2713
        CMPA   #$19                     ; 8AD9 8119  invalid state: back to 0
        BCS    loc_8AE4                 ; 8ADB 2507
        LDA    #$00                     ; 8ADD 8600  never: no code gives a player a state above $18
        STA    <$1B,X                   ; 8ADF a7881b
        BRA    loc_8AEC                 ; 8AE2 2008
loc_8AE4
        LDB    <frame_count             ; 8AE4 d651  every second frame
        ANDB   #$01                     ; 8AE6 c401
        CMPB   <cur_player              ; 8AE8 d12a  not his turn: draw only
        BEQ    player_draw              ; 8AEA 271e
loc_8AEC
        LSLA                            ; 8AEC 48  state 0 comes here in every pass
        LDY    #player_state_tbl        ; 8AED 108e8b30
        JSR    [A,Y]                    ; 8AF1 adb6  state routine: moves the object, may change the state
        JSR    far_floor_probe_fd12     ; 8AF3 bdfd12  col_surface = kind of the map cell below him
        JSR    far_floor_conveyor_fd00  ; 8AF6 bdfd00  surface 9 in mission 2: a conveyor moves the player
        JSR    far_floor_pit_4_fd03     ; 8AF9 bdfd03  surface 4: a gap, he falls out of the map (state $0B)
        JSR    far_player_leave_screen  ; 8AFC bdfcb4  out of the picture: +0 = 0 and status b7
        JSR    player_screen_clamp      ; 8AFF bd8ce9  limits X to the picture
        JSR    far_floor_pit_6_fd06     ; 8B02 bdfd06  surface 6: a gap like 4; C = 1: he falls
        BCS    player_draw              ; 8B05 2503
        JSR    far_floor_hazard_5_fd09  ; 8B07 bdfd09  surface 5: sinks (state $18)

* Draw the player, blinking while he is protected after a respawn.
player_draw
        LDA    ,X                       ; 8B0A a684
        ANDA   #$C0                     ; 8B0C 84c0  b7 active, b6 can be hit
        CMPA   #$C0                     ; 8B0E 81c0  b6 clear = just respawned, cannot be hit
        BEQ    loc_8B23                 ; 8B10 2711
        DEC    <$2C,X                   ; 8B12 6a882c  $2C = passes of protection left, starts with 64
        BNE    loc_8B1D                 ; 8B15 2606
        LDA    ,X                       ; 8B17 a684
        ORA    #$40                     ; 8B19 8a40  protection over
        STA    ,X                       ; 8B1B a784
loc_8B1D
        LDA    <frame_count             ; 8B1D 9651
        ANDA   #$04                     ; 8B1F 8404  protected players blink
        BEQ    loc_8B26                 ; 8B21 2703
loc_8B23
        JSR    far_draw_list_add        ; 8B23 bdff10  queue the object for the sprite CPU
loc_8B26
        LDA    <$34,X                   ; 8B26 a68834
        ANDA   #$0C                     ; 8B29 840c  b7 touch, b1 and b0 of the item contact are set anew in every pass (b0:7AD3); b3 and b2 stay
        STA    <$34,X                   ; 8B2B a78834
        PULS   A,B,DP,X,Y,U,PC          ; 8B2E 35fe

* State routines of a player, index = +$1B b5-b0; b7 of +$1B is set by the routine once the state is initialised.
player_state_tbl
        FDB    h_state_walk             ; 8B30  0 stand, walk, climb
        FDB    obj_state_knocked        ; 8B32  1 heavy hit: knocked down or dying, by the reaction +$22
        FDB    obj_state_hit            ; 8B34  2 light hit
        FDB    obj_state_dazed          ; 8B36  3 dazed
        FDB    obj_state_get_up         ; 8B38  4 get up
        FDB    obj_state_lying          ; 8B3A  5 lying on the floor
        FDB    player_state_hold        ; 8B3C  6 holds a dazed enemy from the front
        FDB    player_state_attack      ; 8B3E  7 attack +$1E
        FDB    player_state_attack      ; 8B40  8 attack while holding
        FDB    player_state_hold_behind ; 8B42  9 holds an enemy from behind
        FDB    obj_state_grapple        ; 8B44  $0A is held
        FDB    obj_state_fall_out       ; 8B46  $0B falls out of the map
        FDB    obj_state_partner_hidden ; 8B48  $0C partner of a pair: drawn by the other one
        FDB    obj_state_pick_up        ; 8B4A  $0D lifts a heavy item or picks up a weapon
        FDB    h_state_walk             ; 8B4C  $0E like 0
        FDB    obj_state_airborne       ; 8B4E  $0F in the air
        FDB    obj_state_partner_hidden ; 8B50  $10
        FDB    obj_state_airborne       ; 8B52  $11 falls from an edge or ladder
        FDB    obj_state_partner_hidden ; 8B54
        FDB    obj_state_partner_hidden ; 8B56
        FDB    obj_state_partner_hidden ; 8B58
        FDB    obj_state_partner_hidden ; 8B5A
        FDB    obj_state_lift_item      ; 8B5C  $16 the other way of picking up
        FDB    obj_state_partner_hidden ; 8B5E
        FDB    obj_state_removed_by_terrain ; 8B60  $18 sinks into the floor

* Read the controls of cur_player into the object. In: X. Registers kept.
* Out: +$43 held buttons (b4-b6 = 1-3), +$40 newly pressed (b0-b2 = 1-3), +$45 and +$50 direction 0-8, +$44 for the next call.
player_read_input
        PSHS   U,Y,X,DP,B,A             ; 8B62 347e
        LBSR   far_input_read           ; 8B64 177352  A: b6-b4 buttons 3-1, b3-b0 right, left, up, down; from the recording in the demo
        TFR    A,B                      ; 8B67 1f89
        ANDA   #$70                     ; 8B69 8470  buttons
        STA    <$43,X                   ; 8B6B a78843  S+0 = buttons
        STA    ,S                       ; 8B6E a7e4
        EORA   <$44,X                   ; 8B70 a88844
        ANDA   ,S                       ; 8B73 a4e4  pressed now and not at the last call
        LSRA                            ; 8B75 44  newly pressed: b2-b0 = buttons 3-1
        LSRA                            ; 8B76 44
        LSRA                            ; 8B77 44
        LSRA                            ; 8B78 44
        STA    <$40,X                   ; 8B79 a78840
        LDA    ,S                       ; 8B7C a6e4
        STA    <$44,X                   ; 8B7E a78844  for the next call
        ANDB   #$0F                     ; 8B81 c40f  b3 right, b2 left, b1 up, b0 down
        LDY    #stick_direction_tbl     ; 8B83 108e8b94
        LDA    B,Y                      ; 8B87 a6a5
        STA    <$45,X                   ; 8B89 a78845  direction 0-8
        STA    <$50,X                   ; 8B8C a78850  a copy, used by walking and attacks
        JSR    far_random_fe86          ; 8B8F bdfe86  stir the random number generator with every read
        PULS   A,B,DP,X,Y,U,PC          ; 8B92 35fe

* Joystick bits (right, left, up, down) to direction: 0 none, 1 up, 2 up right, 3 right, ... clockwise to 8 up left.
stick_direction_tbl
        FCB    $00,$05,$01,$00,$07,$06,$08,$00,$03,$04,$02,$00,$00,$00,$00,$00 ; 8B94

* State 0: standing, walking, and climbing with the substate in +$37. In: X. Registers kept. Runs in every pass.
h_state_walk
        PSHS   U,Y,X,DP,B,A             ; 8BA4 347e
        LDA    <$1B,X                   ; 8BA6 a6881b
        BMI    loc_8BE4                 ; 8BA9 2b39  b7 set: already initialised
        JSR    state_begin              ; 8BAB bda504  step and timer = 0, b7 of the state set
        LDA    ,X                       ; 8BAE a684
        ANDA   #$F0                     ; 8BB0 84f0  movement mode 1: angle and speed
        ORA    #$01                     ; 8BB2 8a01
        STA    ,X                       ; 8BB4 a784
        LDA    <$15,X                   ; 8BB6 a68815
        ANDA   #$BF                     ; 8BB9 84bf  $15 b6 off: on the ground
        STA    <$15,X                   ; 8BBB a78815
        LDA    <$16,X                   ; 8BBE a68816
        ANDA   #$F9                     ; 8BC1 84f9  $16 b2-b1 off: no partner
        STA    <$16,X                   ; 8BC3 a78816
        LDA    #$07                     ; 8BC6 8607  pose 7: standing
        ORA    <<3,X                    ; 8BC8 aa03  b7 of the pose = mirrored
        STA    <<2,X                    ; 8BCA a702
        CLR    <$37,X                   ; 8BCC 6f8837  substate 0: walk
        LDA    <$21,X                   ; 8BCF a68821
        CMPA   #$08                     ; 8BD2 8108  codes 8 and up do not exist
        BCC    loc_8BE4                 ; 8BD4 240e
        LDY    #weapon_plain_pose_tbl   ; 8BD6 108e8bf0  weapons carried in the hand have poses of their own
        LDA    A,Y                      ; 8BDA a6a6  0: he carries something heavy
        BNE    loc_8BE4                 ; 8BDC 2606
        LDA    <<2,X                    ; 8BDE a602
        ADDA   #$4A                     ; 8BE0 8b4a  the poses with raised arms are $4A higher
        STA    <<2,X                    ; 8BE2 a702
loc_8BE4
        LDA    <$37,X                   ; 8BE4 a68837  substate
        LSLA                            ; 8BE7 48
        LDY    #walk_substate_tbl       ; 8BE8 108e8bf8
        JSR    [A,Y]                    ; 8BEC adb6
        PULS   A,B,DP,X,Y,U,PC          ; 8BEE 35fe

* By carried weapon code +$21: 0 = heavy, carried over the head: use the pose + $4A; $FF = normal pose.
* Codes: 0 nothing, 1 knife, 2 bat, 3 oil drum, 4 dynamite, 5 box, 6 rock, 7 whip.
weapon_plain_pose_tbl
        FCB    $FF,$FF,$FF,$00,$FF,$00,$00,$FF ; 8BF0

* Substates +$37 of state 0: 0/1 walk, 2-7 climb, 8 = steps from the top of a ladder onto the floor, 9 = steps off at the bottom.
* 4 and 5 are used by enemies only (b1:5034).
walk_substate_tbl
        FDB    h_walk_move              ; 8BF8
        FDB    h_walk_move              ; 8BFA
        FDB    h_walk_climb             ; 8BFC
        FDB    h_walk_climb             ; 8BFE
        FDB    h_walk_climb             ; 8C00
        FDB    h_walk_climb             ; 8C02
        FDB    h_walk_climb             ; 8C04
        FDB    h_walk_climb             ; 8C06
        FDB    h_walk_step_a            ; 8C08
        FDB    h_walk_step_b            ; 8C0A

* Walk by the joystick: facing, animation, movement, attack buttons, map collision. In: X.
h_walk_move
        LDA    <$45,X                   ; 8C0C a68845  direction 0-8, 0 = centre
        ANDA   #$0F                     ; 8C0F 840f
        CMPA   #$00                     ; 8C11 8100  joystick released
        BEQ    loc_8C62                 ; 8C13 274d
        LDY    #walk_facing_tbl         ; 8C15 108e8c98
        LDB    A,Y                      ; 8C19 e6a6
        CMPB   #$FF                     ; 8C1B c1ff  up and down keep the facing
        BEQ    loc_8C21                 ; 8C1D 2702
        STB    <<3,X                    ; 8C1F e703  right = 0, left = $80
loc_8C21
        LDY    #walk_substate_dir_tbl   ; 8C21 108e8e32
        LDB    A,Y                      ; 8C25 e6a6  1 when he walks away from the viewer
        STB    <$37,X                   ; 8C27 e78837
        LDY    #walk_pose_tbl           ; 8C2A 108e8e4a  first pose for the direction
        LDB    A,Y                      ; 8C2E e6a6
        ADDB   <$18,X                   ; 8C30 eb8818  animation step 0-3
        LDY    #weapon_plain_pose_tbl   ; 8C33 108e8bf0
        LDA    <$21,X                   ; 8C37 a68821
        CMPA   #$08                     ; 8C3A 8108
        BCC    loc_8C44                 ; 8C3C 2406
        LDA    A,Y                      ; 8C3E a6a6
        BNE    loc_8C44                 ; 8C40 2602  not heavy
        ADDB   #$4A                     ; 8C42 cb4a  pose with a weapon
loc_8C44
        ORB    <<3,X                    ; 8C44 ea03
        STB    <<2,X                    ; 8C46 e702  pose with facing
        INC    <$19,X                   ; 8C48 6c8819
        LDA    <$19,X                   ; 8C4B a68819
        CMPA   #$08                     ; 8C4E 8108  next step after 8 calls
        BCS    loc_8C62                 ; 8C50 2510
        CLR    <$19,X                   ; 8C52 6f8819
        INC    <$18,X                   ; 8C55 6c8818
        LDA    <$18,X                   ; 8C58 a68818
        CMPA   #$04                     ; 8C5B 8104  four steps, then again from 0
        BCS    loc_8C62                 ; 8C5D 2503
        CLR    <$18,X                   ; 8C5F 6f8818
loc_8C62
        LDY    #walk_speed_tbl          ; 8C62 108e8c86  also with the joystick released: speed 0
        LDA    <$50,X                   ; 8C66 a68850  $50 = direction 0-8
        LSLA                            ; 8C69 48
        LEAY   A,Y                      ; 8C6A 31a6
        LDA    ,Y+                      ; 8C6C a6a0
        STA    <<$0D,X                  ; 8C6E a70d  angle
        LDA    ,Y                       ; 8C70 a6a4
        STA    <<$0E,X                  ; 8C72 a70e  speed
        JSR    dash_check               ; 8C74 bd8e53  double tap to the side: C = 1, an attack was started
        BCS    loc_8C85                 ; 8C77 250c
        JSR    attack_buttons           ; 8C79 bd8e60  attack buttons
        JSR    move_with_map            ; 8C7C bd8ca1  move with the map
        JSR    walk_check_edge          ; 8C7F bd8d79  fall from an edge or take a ladder
        JSR    far_player_grab_from_behind ; 8C82 bdfd7a  contact with the other player: can start the two player grab from behind (state 9)
loc_8C85
        RTS                             ; 8C85 39

* By direction 0-8: angle (0 = away from the viewer, $40 = right, $80 = towards the viewer), speed in 1/16 pixel per pass ($0C on the diagonals).
walk_speed_tbl
        FCB    $00,$00                  ; 8C86  centre
        FCB    $00,$10                  ; 8C88  up
        FCB    $20,$0C                  ; 8C8A  up right
        FCB    $40,$10                  ; 8C8C  right
        FCB    $60,$0C                  ; 8C8E  down right
        FCB    $80,$10                  ; 8C90  down
        FCB    $A0,$0C                  ; 8C92  down left
        FCB    $C0,$10                  ; 8C94  left
        FCB    $E0,$0C                  ; 8C96  up left

* Facing by direction: 0 right, $80 left, $FF unchanged.
walk_facing_tbl
        FCB    $FF,$FF,$00,$00,$00,$FF,$80,$80,$80 ; 8C98

* Move an object one step and correct the position by the map and by special limits. In: X object (also enemies and flying players).
* Out: +4 to +9 corrected; col_surface, col_blocked, col_floor2 and $0B4D = contacts (b4:4000).
move_with_map
        LDY    #col_old_x               ; 8CA1 108e0b31  Y = argument block of the map test: old position, new position, facing
        LDD    <<4,X                    ; 8CA5 ec04
        STD    ,Y                       ; 8CA7 eda4  old position
        LDD    <<6,X                    ; 8CA9 ec06
        STD    <<2,Y                    ; 8CAB ed22
        LDD    <<8,X                    ; 8CAD ec08
        STD    <<4,Y                    ; 8CAF ed24
        LDA    <<3,X                    ; 8CB1 a603  mirrors the probe points
        STA    <<$0C,Y                  ; 8CB3 a72c
        JSR    far_object_move_fe80     ; 8CB5 bdfe80  add the speed, by the movement mode in the low nibble of +0
        JSR    bank1_push               ; 8CB8 bdfda0
        JSR    v_clamp_y_mission_x0f    ; 8CBB bd408a  mission 3, camera X $0F00-$0FFF: depth not below $88
        JSR    v_clamp_y_final          ; 8CBE bd40a8  mission 4 area 1: depth not above $55 left of X $1A10
        JSR    v_clamp_bottom_mission1  ; 8CC1 bd40ab  mission 2, last part: stay above the lower picture border
        JSR    bank1_pop                ; 8CC4 bdfdb2
        LDD    <<4,X                    ; 8CC7 ec04  new position
        STD    <<6,Y                    ; 8CC9 ed26
        LDD    <<6,X                    ; 8CCB ec06
        STD    <<8,Y                    ; 8CCD ed28
        LDD    <<8,X                    ; 8CCF ec08
        STD    <<$0A,Y                  ; 8CD1 ed2a
        JSR    load_hitbox              ; 8CD3 bd9022  probe points of the pose
        JSR    far_col_map_check_fd84   ; 8CD6 bdfd84  collision with the map at b4:4000
        LDD    col_out_x                ; 8CD9 fc0b4e  take the corrected position
        STD    <<4,X                    ; 8CDC ed04
        LDD    col_out_y                ; 8CDE fc0b50
        STD    <<6,X                    ; 8CE1 ed06
        LDD    col_out_z                ; 8CE3 fc0b52
        STD    <<8,X                    ; 8CE6 ed08
        RTS                             ; 8CE8 39

* Keep a player inside the picture: camera + $30 <= X <= camera + $C1. In: X object. Registers kept.
* The first part also stores the screen position in +$38 (X) and +$3A (depth + height), 8.8 fixed point, limited to $10-$C1. That is
* stale work: the scroll code computes both fields again without the limits (E174) before anybody reads them.
player_screen_clamp
        PSHS   U,Y,X,DP,B,A             ; 8CE9 347e
        LEAS   <<-6,S                   ; 8CEB 327a
        LDA    <<5,X                    ; 8CED a605  X low byte and fraction, minus the camera
        LDB    <<$0A,X                  ; 8CEF e60a
        SUBD   <cam_x_lo                ; 8CF1 933d  low bytes only: position modulo 256
        STD    <$38,X                   ; 8CF3 ed8838
        CLR    ,S                       ; 8CF6 6fe4
        LDA    <<7,X                    ; 8CF8 a607  depth with fraction
        LDB    <<$0B,X                  ; 8CFA e60b
        STD    <<1,S                    ; 8CFC ed61
        LDA    <<9,X                    ; 8CFE a609  height with fraction
        LDB    <<$0C,X                  ; 8D00 e60c
        ADDD   <<1,S                    ; 8D02 e361
        STD    <<1,S                    ; 8D04 ed61
        LDA    <<6,X                    ; 8D06 a606
        ADCA   #$00                     ; 8D08 8900
        ADDA   <<8,X                    ; 8D0A ab08  24 bit sum
        STA    ,S                       ; 8D0C a7e4
        LDD    <<1,S                    ; 8D0E ec61
        SUBD   <cam_y_lo                ; 8D10 9340  minus the camera, 24 bit
        STD    <<1,S                    ; 8D12 ed61
        LDA    ,S                       ; 8D14 a6e4
        SBCA   #$00                     ; 8D16 8200
        SUBA   <cam_y                   ; 8D18 903f
        STA    ,S                       ; 8D1A a7e4  high byte, not used any more
        LDD    <<1,S                    ; 8D1C ec61
        STD    <$3A,X                   ; 8D1E ed883a
        LDD    <$38,X                   ; 8D21 ec8838
        CMPD   #$C100                   ; 8D24 1083c100
        BCS    loc_8D30                 ; 8D28 2506
        LDD    #$C100                   ; 8D2A ccc100  right limit
        STD    <$38,X                   ; 8D2D ed8838
loc_8D30
        LDD    <$38,X                   ; 8D30 ec8838
        CMPD   #$1000                   ; 8D33 10831000
        BCC    loc_8D3F                 ; 8D37 2406
        LDD    #$1000                   ; 8D39 cc1000  left limit
        STD    <$38,X                   ; 8D3C ed8838
loc_8D3F
        LDD    <$3A,X                   ; 8D3F ec883a
        CMPD   #$C100                   ; 8D42 1083c100
        BCS    loc_8D4E                 ; 8D46 2506
        LDD    #$C100                   ; 8D48 ccc100  upper limit
        STD    <$3A,X                   ; 8D4B ed883a
loc_8D4E
        LDD    <$3A,X                   ; 8D4E ec883a
        CMPD   #$1000                   ; 8D51 10831000
        BCC    loc_8D5D                 ; 8D55 2406
        LDD    #$1000                   ; 8D57 cc1000  lower limit
        STD    <$3A,X                   ; 8D5A ed883a
loc_8D5D
        LDD    <cam_x                   ; 8D5D dc3c
        ADDD   #$00C1                   ; 8D5F c300c1  right limit: camera + $C1
        CMPD   <<4,X                    ; 8D62 10a304
        BCC    loc_8D69                 ; 8D65 2402  not beyond it
        STD    <<4,X                    ; 8D67 ed04
loc_8D69
        LDD    <cam_x                   ; 8D69 dc3c
        ADDD   #$0030                   ; 8D6B c30030  left limit: camera + $30
        CMPD   <<4,X                    ; 8D6E 10a304
        BCS    loc_8D75                 ; 8D71 2502  not beyond it
        STD    <<4,X                    ; 8D73 ed04
loc_8D75
        LEAS   <<6,S                    ; 8D75 3266
        PULS   A,B,DP,X,Y,U,PC          ; 8D77 35fe

* After a step: fall when there is no ground, or start to climb when a ladder, wall or fence was touched. In: X, collision result.
walk_check_edge
        LDA    col_floor                ; 8D79 b60b4d  low nibble = touches something to climb, high nibble = stands on ground
        BITA   #$0F                     ; 8D7C 850f  nothing to climb
        BNE    loc_8D92                 ; 8D7E 2612
        ANDA   #$F0                     ; 8D80 84f0
        BNE    loc_8DF4                 ; 8D82 2670  ground
        LDA    col_floor2               ; 8D84 b60b4c
        ANDA   #$F0                     ; 8D87 84f0
        BNE    loc_8DF4                 ; 8D89 2669
        LDA    #$11                     ; 8D8B 8611  state $11: falls
        STA    <$1B,X                   ; 8D8D a7881b
        BRA    loc_8DF4                 ; 8D90 2062
loc_8D92
        LDD    <cam_x                   ; 8D92 dc3c
        ADDD   #$00C0                   ; 8D94 c300c0  not at the right border
        CMPD   col_out_x                ; 8D97 10b30b4e
        BCS    loc_8DF4                 ; 8D9B 2557
        LDA    <$21,X                   ; 8D9D a68821  both hands must be free enough: nothing, knife, bat, dynamite, whip; not drum, box, rock
        CMPA   #$03                     ; 8DA0 8103
        BCS    loc_8DAC                 ; 8DA2 2508
        CMPA   #$04                     ; 8DA4 8104
        BEQ    loc_8DAC                 ; 8DA6 2704  dynamite
        CMPA   #$07                     ; 8DA8 8107
        BNE    loc_8DF4                 ; 8DAA 2648  whip = 7, all others are too heavy
loc_8DAC
        LDA    <$32,X                   ; 8DAC a68832
        ANDA   #$BF                     ; 8DAF 84bf  b6 off: not surface $0F
        STA    <$32,X                   ; 8DB1 a78832
        LDA    <$31,X                   ; 8DB4 a68831
        ANDA   #$FB                     ; 8DB7 84fb  clears b2, which nobody uses; b3 may be left from a fall off a ladder and forbids sideways climbing then (see bugs/f80.md)
        ORA    #$10                     ; 8DB9 8a10  $31 b4 = climbing
        LDB    col_surface              ; 8DBB f60b4a  kind of the climbable cell: 1 and $0F are ladders, 2 and 3 fences
        CMPB   #$01                     ; 8DBE c101
        BEQ    loc_8DCE                 ; 8DC0 270c
        CMPB   #$0F                     ; 8DC2 c10f
        BNE    loc_8DD0                 ; 8DC4 260a
        LDB    <$32,X                   ; 8DC6 e68832
        ORB    #$40                     ; 8DC9 ca40  $32 b6 marks surface $0F
        STB    <$32,X                   ; 8DCB e78832
loc_8DCE
        ORA    #$08                     ; 8DCE 8a08  b3 = ladder: up and down only
loc_8DD0
        STA    <$31,X                   ; 8DD0 a78831
        LDA    #$02                     ; 8DD3 8602  substate 2: climb up
        STA    <$37,X                   ; 8DD5 a78837
        LDA    <$50,X                   ; 8DD8 a68850
        CMPA   #$04                     ; 8DDB 8104  directions 4-6 = down
        BCS    loc_8DF4                 ; 8DDD 2515
        CMPA   #$07                     ; 8DDF 8107
        BCC    loc_8DF4                 ; 8DE1 2411
        LDD    <<8,X                    ; 8DE3 ec08  he walks towards the viewer over the upper end of the ladder
        ADDD   #$FFE8                   ; 8DE5 c3ffe8  step down by $18
        STD    <<8,X                    ; 8DE8 ed08
        LDA    #$04                     ; 8DEA 8604  climbing pose set
        STA    <$18,X                   ; 8DEC a78818
        LDA    #$03                     ; 8DEF 8603  substate 3: climb down
        STA    <$37,X                   ; 8DF1 a78837
loc_8DF4
        RTS                             ; 8DF4 39

* Substates 2-7: climb. The movement itself is done by b1:4E4B, which gets the direction in tmp15. In: X.
h_walk_climb
        CLR    <<$0E,X                  ; 8DF5 6f0e  no walking speed
        CLR    <<3,X                    ; 8DF7 6f03  looks right, in mission 2 left
        LDA    <mission                 ; 8DF9 9636
        CMPA   #$01                     ; 8DFB 8101
        BNE    loc_8E03                 ; 8DFD 2604
        LDA    #$80                     ; 8DFF 8680
        STA    <<3,X                    ; 8E01 a703
loc_8E03
        LDA    <$50,X                   ; 8E03 a68850
        BEQ    loc_8E2E                 ; 8E06 2726  joystick released: hang on
        LDY    #climb_substate_dir_tbl  ; 8E08 108e8e3b  substate by direction
        LDB    A,Y                      ; 8E0C e6a6
        STB    <$37,X                   ; 8E0E e78837  the substate changes even when the step is refused below
        LDB    <$31,X                   ; 8E11 e68831
        BITB   #$08                     ; 8E14 c508  b3: only up and down allowed
        BEQ    loc_8E20                 ; 8E16 2708  fence: all four directions
        CMPA   #$01                     ; 8E18 8101
        BEQ    loc_8E20                 ; 8E1A 2704
        CMPA   #$05                     ; 8E1C 8105
        BNE    loc_8E2E                 ; 8E1E 260e  ladder: not up or down
loc_8E20
        LDA    <$50,X                   ; 8E20 a68850
        TFR    A,B                      ; 8E23 1f89
        ANDB   #$01                     ; 8E25 c401  odd directions are up, right, down, left; diagonal: no step
        BEQ    loc_8E2E                 ; 8E27 2705
        STA    <tmp15                   ; 8E29 970f
        JSR    far_climb_move           ; 8E2B bdfa38  one climbing step
loc_8E2E
        JSR    far_floor_probe_fd12     ; 8E2E bdfd12  col_surface for the floor effects in player_update
        RTS                             ; 8E31 39

* Walking substate by direction: 1 = away from the viewer (up, up right, up left), 0 = all others.
walk_substate_dir_tbl
        FCB    $00,$01,$01,$00,$00,$00,$00,$00,$01 ; 8E32

* Climbing substate by direction: 2 up, 3 down, 6 right, 7 left.
climb_substate_dir_tbl
        FCB    $02,$02,$02,$06,$03,$03,$03,$07,$02 ; 8E3B

* Substate 8: climb_step_top, ends the climb on the upper floor (depth + 8, height + 7).
h_walk_step_a
        JMP    far_climb_step_top       ; 8E44 7efa42

* Substate 9: climb_step_bottom, ends the climb on the lower floor (depth - 2, height - 8).
h_walk_step_b
        JMP    far_climb_step_bottom    ; 8E47 7efa4c

* First walking pose by direction: 0 = away from the viewer, 4 = side or toward the viewer.
walk_pose_tbl
        FCB    $00,$00,$00,$04,$04,$04,$04,$04,$00 ; 8E4A

* Double tap left or right within 8 passes starts attack $0B. In: X. Out: C = 1 started. The tap timer is +$17, the last direction +$47.
dash_check
        JSR    bank1_push               ; 8E53 bdfda0
        JSR    v_player_double_tap      ; 8E56 bd4090
        PSHS   CC                       ; 8E59 3401
        JSR    bank1_pop                ; 8E5B bdfdb2
        PULS   CC,PC                    ; 8E5E 3581

* Collect button presses for 3 passes, so that two buttons need not be exact, then choose the attack by buttons, weapon, target and
* direction. In: X. Out: state 7 with attack number +$1E and variant +$1D, or nothing. A press shorter than the 3 passes is lost.
attack_buttons
        PSHS   U,Y,X,DP,B,A             ; 8E60 347e
        LEAS   <<-1,S                   ; 8E62 327f
        LDA    <$40,X                   ; 8E64 a68840
        ORA    <$51,X                   ; 8E67 aa8851  $51 = buttons pressed so far
        STA    <$51,X                   ; 8E6A a78851
        INC    <$53,X                   ; 8E6D 6c8853  passes since the last decision; runs without a press too
        LDA    <$53,X                   ; 8E70 a68853
        CMPA   #$03                     ; 8E73 8103  $53 = calls
        LBCS   loc_8ED9                 ; 8E75 10250060
        CLR    <$53,X                   ; 8E79 6f8853  decide now, start a new period
        LDA    <$51,X                   ; 8E7C a68851  nothing pressed
        LBEQ   loc_8ED3                 ; 8E7F 10270050
        CMPA   #$07                     ; 8E83 8107  all three buttons together do nothing
        LBEQ   loc_8ED3                 ; 8E85 1027004a
        TFR    A,B                      ; 8E89 1f89
        LSLA                            ; 8E8B 48  from b2-b0 to the places of +$43
        LSLA                            ; 8E8C 48
        LSLA                            ; 8E8D 48
        LSLA                            ; 8E8E 48
        CMPA   <$43,X                   ; 8E8F a18843  all of them still held, and no other
        LBNE   loc_8ED3                 ; 8E92 1026003d
        DECB                            ; 8E96 5a  combination 1-6 to 0-5
        LDY    #attack_tbls             ; 8E97 108e8efb
        LDA    <$21,X                   ; 8E9B a68821  table by weapon code (0-7, there is no range check)
        LSLA                            ; 8E9E 48
        LDY    A,Y                      ; 8E9F 10aea6  table of the weapon
        LSLB                            ; 8EA2 58  4 bytes per combination
        LSLB                            ; 8EA3 58
        LEAY   B,Y                      ; 8EA4 31a5
        JSR    attack_target_offset     ; 8EA6 bd8edd  + $18 for a stunned target
        LEAY   B,Y                      ; 8EA9 31a5  second half of the table
        LDA    <$50,X                   ; 8EAB a68850  no direction, up and down use the first column, the others the second
        BEQ    loc_8EBA                 ; 8EAE 270a  no direction
        CMPA   #$01                     ; 8EB0 8101
        BEQ    loc_8EBA                 ; 8EB2 2706  up
        CMPA   #$05                     ; 8EB4 8105
        BEQ    loc_8EBA                 ; 8EB6 2702  down
        LEAY   <<1,Y                    ; 8EB8 3121  sideways: second column
loc_8EBA
        LDA    ,Y                       ; 8EBA a6a4
        STA    <$1E,X                   ; 8EBC a7881e  attack number
        LDB    <<2,Y                    ; 8EBF e622  attack variant
        STB    <$1D,X                   ; 8EC1 e7881d
        CMPA   #$FF                     ; 8EC4 81ff  no attack for this combination
        BEQ    loc_8ED3                 ; 8EC6 270b
        LDA    #$07                     ; 8EC8 8607  state 7: attack
        STA    <$1B,X                   ; 8ECA a7881b
        CLR    <$19,X                   ; 8ECD 6f8819
        CLR    <$18,X                   ; 8ED0 6f8818
loc_8ED3
        CLR    <$51,X                   ; 8ED3 6f8851  forget the presses
        CLR    <$53,X                   ; 8ED6 6f8853
loc_8ED9
        LEAS   <<1,S                    ; 8ED9 3261
        PULS   A,B,DP,X,Y,U,PC          ; 8EDB 35fe

* Offset into the attack table. In: X. Out: B = $18 when the nearest enemy (+$3C) is dazed (state 3), else 0. U = that enemy. No test of the distance.
attack_target_offset
        PSHS   Y                        ; 8EDD 3420
        CLRB                            ; 8EDF 5f
        LDU    <$3C,X                   ; 8EE0 ee883c
        BEQ    loc_8EF5                 ; 8EE3 2710  no target
        LDA    <$1B,U                   ; 8EE5 a6c81b
        ANDA   #$3F                     ; 8EE8 843f
        CMPA   #$04                     ; 8EEA 8104  states above 3 count as 0
        BCS    loc_8EEF                 ; 8EEC 2501  states 0-3 are looked up
        CLRA                            ; 8EEE 4f
loc_8EEF
        LDY    #attack_offset_tbl       ; 8EEF 108e8ef7
        LDB    A,Y                      ; 8EF3 e6a6
loc_8EF5
        PULS   Y,PC                     ; 8EF5 35a0

* Offset by the state of the target 0-3
attack_offset_tbl
        FCB    $00,$00,$00,$18          ; 8EF7

* Attack table by weapon code +$21. Format of a line: attack number without / with a sideways direction, then the variant for both.
* Lines = buttons 1, 2, 1+2, 3, 1+3, 2+3; first six lines normal, next six for a dazed target. $FF = none.
* Both columns are equal in all lines, so the direction makes no difference.
attack_tbls
        FDB    attack_tbl_unarmed       ; 8EFB
        FDB    attack_tbl_weapon_1_4    ; 8EFD
        FDB    attack_tbl_weapon_2_7    ; 8EFF
        FDB    attack_tbl_weapon_3_5_6  ; 8F01
        FDB    attack_tbl_weapon_1_4    ; 8F03
        FDB    attack_tbl_weapon_3_5_6  ; 8F05
        FDB    attack_tbl_weapon_3_5_6  ; 8F07
        FDB    attack_tbl_weapon_2_7    ; 8F09

* Weapon code 0: nothing in the hands.
attack_tbl_unarmed
        FCB    $01,$01,$06,$06          ; 8F0B  button 1: strike, poses $1E/$1F
        FCB    $02,$02,$00,$00          ; 8F0F  button 2: jump, becomes a jump kick with 1 or 3
        FCB    $06,$06,$05,$05          ; 8F13  1+2: jump that turns around
        FCB    $00,$00,$00,$00          ; 8F17  button 3: strike with alternating arms
        FCB    $FF,$FF,$00,$00          ; 8F1B  1+3: nothing
        FCB    $05,$05,$00,$00          ; 8F1F  2+3: strike, poses $1C/$1D
        FCB    $08,$08,$00,$00          ; 8F23  dazed target, button 1: strike that ends facing the other way
        FCB    $02,$02,$00,$00          ; 8F27
        FCB    $06,$06,$00,$00          ; 8F2B
        FCB    $07,$07,$00,$00          ; 8F2F  dazed target, button 3: strike, poses $2C-$2E
        FCB    $FF,$FF,$00,$00          ; 8F33
        FCB    $05,$05,$00,$00          ; 8F37

* Weapon codes 1 (knife) and 4 (dynamite): button 3 throws.
attack_tbl_weapon_1_4
        FCB    $01,$01,$00,$00          ; 8F3B
        FCB    $02,$02,$00,$00          ; 8F3F
        FCB    $06,$06,$00,$00          ; 8F43
        FCB    $0C,$0C,$00,$00          ; 8F47  button 3: throw forwards
        FCB    $FF,$FF,$00,$00          ; 8F4B
        FCB    $0D,$0D,$00,$00          ; 8F4F  2+3: turn around and throw
        FCB    $08,$08,$00,$00          ; 8F53
        FCB    $02,$02,$00,$00          ; 8F57
        FCB    $06,$06,$00,$00          ; 8F5B
        FCB    $0C,$0C,$00,$00          ; 8F5F  dazed target: throw as well
        FCB    $FF,$FF,$00,$00          ; 8F63
        FCB    $0D,$0D,$00,$00          ; 8F67

* Weapon codes 2 (bat) and 7 (whip): button 3 swings.
attack_tbl_weapon_2_7
        FCB    $01,$01,$00,$00          ; 8F6B
        FCB    $02,$02,$00,$00          ; 8F6F
        FCB    $06,$06,$00,$00          ; 8F73
        FCB    $0E,$0E,$00,$00          ; 8F77  button 3: swing
        FCB    $FF,$FF,$00,$00          ; 8F7B
        FCB    $0F,$0F,$00,$00          ; 8F7F  2+3: turn around and swing
        FCB    $08,$08,$00,$00          ; 8F83
        FCB    $02,$02,$00,$00          ; 8F87
        FCB    $06,$06,$00,$00          ; 8F8B
        FCB    $0E,$0E,$00,$00          ; 8F8F
        FCB    $FF,$FF,$00,$00          ; 8F93
        FCB    $0F,$0F,$00,$00          ; 8F97

* Weapon codes 3 (drum), 5 (box) and 6 (rock), carried over the head: only hurl.
attack_tbl_weapon_3_5_6
        FCB    $10,$10,$00,$00          ; 8F9B  button 1: hurl
        FCB    $FF,$FF,$00,$00          ; 8F9F
        FCB    $FF,$FF,$00,$00          ; 8FA3
        FCB    $10,$10,$00,$00          ; 8FA7  button 3: hurl
        FCB    $FF,$FF,$00,$00          ; 8FAB
        FCB    $11,$11,$00,$00          ; 8FAF  2+3: turn around and hurl
        FCB    $10,$10,$00,$00          ; 8FB3
        FCB    $FF,$FF,$00,$00          ; 8FB7
        FCB    $FF,$FF,$00,$00          ; 8FBB
        FCB    $10,$10,$00,$00          ; 8FBF
        FCB    $FF,$FF,$00,$00          ; 8FC3
        FCB    $11,$11,$00,$00          ; 8FC7

* End of a jump or fall: when the ground was hit, land. In: X object, contacts of move_with_map. Out: state 0 (5 after state 1).
land_check
        LDA    <$15,X                   ; 8FCB a68815
        BITA   #$40                     ; 8FCE 8540  $15 b6 = in the air
        BEQ    loc_9006                 ; 8FD0 2734  not in the air
        LDA    col_floor                ; 8FD2 b60b4d
        BITA   #$F0                     ; 8FD5 85f0  ground flags of the collision test
        BNE    loc_8FE0                 ; 8FD7 2607
        LDA    col_floor2               ; 8FD9 b60b4c  second kind of ground
        ANDA   #$F0                     ; 8FDC 84f0
        BEQ    loc_9006                 ; 8FDE 2726  nothing below: still in the air
loc_8FE0
        LDA    <$15,X                   ; 8FE0 a68815
        ANDA   #$BF                     ; 8FE3 84bf  b6 off
        STA    <$15,X                   ; 8FE5 a78815
        LDA    <$1B,X                   ; 8FE8 a6881b
        ANDA   #$7F                     ; 8FEB 847f
        CMPA   #$01                     ; 8FED 8101  state 1 (knocked down) goes to state 5, all others to state 0
        BEQ    loc_8FF8                 ; 8FEF 2707
        LDA    #$00                     ; 8FF1 8600  state 0: stand
        STA    <$1B,X                   ; 8FF3 a7881b
        BRA    loc_9006                 ; 8FF6 200e
loc_8FF8
        LDA    #$05                     ; 8FF8 8605  never: the two callers are attacks 2 and 6, that is state 7; state 1 lands in obj_knocked_land
        STA    <$1B,X                   ; 8FFA a7881b
        LDA    <<3,X                    ; 8FFD a603  $22 = 1 when facing left
        ROLA                            ; 8FFF 49
        ROLA                            ; 9000 49  facing bit 7 becomes the reaction 0/1 in +$22
        ANDA   #$01                     ; 9001 8401  never executed: land_check is only called by the two jump attacks (state 7), nobody lands here in state 1
        STA    <$22,X                   ; 9003 a78822  reaction 1 = was facing left; state 5 uses it for the last turn
loc_9006
        RTS                             ; 9006 39

* 27 bytes without a reference: three tables of 9 bytes by stick direction 0-8 (0 none, 1 up, clockwise to 8 up left), left over from an older walk routine
* first: standing pose, 6 = away from the viewer (up), 7 = toward the viewer (down)
* FIX get_up: this was a table nobody reads. Continues 9D12: a player with energy gets up in state 0 and keeps his facing.
loc_9007
        LDA    <$1F,X                   ; 9007 a6881f  energy of the player
        LBNE   loc_9BE9                 ; 900A 10260bdb
        LDA    stage_flags              ; 900E b609f2  state of the fight, tested as before
        LBMI   loc_9BE9                 ; 9011 102b0bd4
        JMP    loc_9D1C                 ; 9015 7e9d1c  back to the old code
        FCB    $06                      ; 9018

* third: heading, the same values as the even bytes of walk_speed_tbl at $8C86
        FCB    $00,$00,$20,$40,$60,$80,$A0,$C0,$E0 ; 9019

* Copy the 12 byte map probe record of the pose to $0B3E for the map collision code (b4:4000). In: X object. All registers kept.
load_hitbox
        PSHS   U,Y,X,DP,B,A             ; 9022 347e  called by move_with_map after every move
        LDB    <<2,X                    ; 9024 e602
        ANDB   #$7F                     ; 9026 c47f  pose without the facing bit
        LSLB                            ; 9028 58
        CLRA                            ; 9029 4f
        LDY    #probe_ptr_tbl           ; 902A 108e903e  pointer table: 2 bytes per pose
        LEAY   [D,Y]                    ; 902E 31bb
        LDU    #col_probes              ; 9030 ce0b3e
        LDB    #$0C                     ; 9033 c60c  12 bytes = 4 probe points of x, y, z
load_hitbox_copy
        LDA    ,Y+                      ; 9035 a6a0
        STA    ,U+                      ; 9037 a7c0
        DECB                            ; 9039 5a
        BNE    load_hitbox_copy         ; 903A 26f9
        PULS   A,B,DP,X,Y,U,PC          ; 903C 35fe

* Probe record for each pose 0-$7F. Only the falling, lying and pose $22-$26 records differ from the default.
probe_ptr_tbl
        FDB    probe_records            ; 903E  pose 0
        FDB    probe_records            ; 9040
        FDB    probe_records            ; 9042
        FDB    probe_records            ; 9044
        FDB    probe_records            ; 9046
        FDB    probe_records            ; 9048
        FDB    probe_records            ; 904A
        FDB    probe_records            ; 904C
        FDB    probe_records            ; 904E
        FDB    probe_records            ; 9050
        FDB    probe_rec_1              ; 9052  poses $0A and $0B: falling forward
        FDB    probe_rec_1              ; 9054
        FDB    probe_rec_2              ; 9056  poses $0C and $0D: falling backward
        FDB    probe_rec_2              ; 9058
        FDB    probe_rec_3              ; 905A  pose $0E: lying
        FDB    probe_records            ; 905C
        FDB    probe_records            ; 905E
        FDB    probe_records            ; 9060
        FDB    probe_records            ; 9062
        FDB    probe_records            ; 9064
        FDB    probe_records            ; 9066
        FDB    probe_records            ; 9068
        FDB    probe_records            ; 906A
        FDB    probe_records            ; 906C
        FDB    probe_records            ; 906E
        FDB    probe_records            ; 9070
        FDB    probe_records            ; 9072
        FDB    probe_records            ; 9074
        FDB    probe_records            ; 9076
        FDB    probe_records            ; 9078
        FDB    probe_records            ; 907A
        FDB    probe_records            ; 907C
        FDB    probe_records            ; 907E
        FDB    probe_records            ; 9080
        FDB    probe_rec_4              ; 9082  poses $22-$25
        FDB    probe_rec_4              ; 9084
        FDB    probe_rec_4              ; 9086
        FDB    probe_rec_4              ; 9088
        FDB    probe_rec_5              ; 908A  pose $26
        FDB    probe_records            ; 908C
        FDB    probe_records            ; 908E
        FDB    probe_records            ; 9090
        FDB    probe_records            ; 9092
        FDB    probe_records            ; 9094
        FDB    probe_records            ; 9096
        FDB    probe_records            ; 9098
        FDB    probe_records            ; 909A
        FDB    probe_records            ; 909C
        FDB    probe_records            ; 909E
        FDB    probe_records            ; 90A0
        FDB    probe_records            ; 90A2
        FDB    probe_records            ; 90A4
        FDB    probe_records            ; 90A6
        FDB    probe_rec_2              ; 90A8  pose $35: thrown out of a hold
        FDB    probe_records            ; 90AA
        FDB    probe_records            ; 90AC
        FDB    probe_records            ; 90AE
        FDB    probe_records            ; 90B0
        FDB    probe_records            ; 90B2
        FDB    probe_records            ; 90B4
        FDB    probe_records            ; 90B6
        FDB    probe_records            ; 90B8
        FDB    probe_records            ; 90BA
        FDB    probe_records            ; 90BC
        FDB    probe_records            ; 90BE
        FDB    probe_records            ; 90C0
        FDB    probe_records            ; 90C2
        FDB    probe_records            ; 90C4
        FDB    probe_records            ; 90C6
        FDB    probe_records            ; 90C8
        FDB    probe_records            ; 90CA
        FDB    probe_records            ; 90CC
        FDB    probe_records            ; 90CE
        FDB    probe_records            ; 90D0
        FDB    probe_records            ; 90D2
        FDB    probe_records            ; 90D4
        FDB    probe_records            ; 90D6
        FDB    probe_records            ; 90D8
        FDB    probe_records            ; 90DA
        FDB    probe_records            ; 90DC
        FDB    probe_records            ; 90DE
        FDB    probe_records            ; 90E0
        FDB    probe_records            ; 90E2
        FDB    probe_records            ; 90E4
        FDB    probe_records            ; 90E6
        FDB    probe_records            ; 90E8
        FDB    probe_records            ; 90EA
        FDB    probe_records            ; 90EC
        FDB    probe_records            ; 90EE
        FDB    probe_records            ; 90F0
        FDB    probe_records            ; 90F2
        FDB    probe_records            ; 90F4
        FDB    probe_records            ; 90F6
        FDB    probe_records            ; 90F8
        FDB    probe_records            ; 90FA
        FDB    probe_records            ; 90FC
        FDB    probe_records            ; 90FE
        FDB    probe_records            ; 9100
        FDB    probe_records            ; 9102
        FDB    probe_records            ; 9104
        FDB    probe_records            ; 9106
        FDB    probe_records            ; 9108
        FDB    probe_records            ; 910A
        FDB    probe_records            ; 910C
        FDB    probe_records            ; 910E
        FDB    probe_records            ; 9110
        FDB    probe_records            ; 9112
        FDB    probe_records            ; 9114
        FDB    probe_records            ; 9116
        FDB    probe_records            ; 9118
        FDB    probe_records            ; 911A
        FDB    probe_records            ; 911C
        FDB    probe_records            ; 911E
        FDB    probe_records            ; 9120
        FDB    probe_records            ; 9122
        FDB    probe_records            ; 9124
        FDB    probe_records            ; 9126
        FDB    probe_records            ; 9128
        FDB    probe_records            ; 912A
        FDB    probe_records            ; 912C
        FDB    probe_records            ; 912E
        FDB    probe_records            ; 9130
        FDB    probe_records            ; 9132
        FDB    probe_records            ; 9134
        FDB    probe_records            ; 9136
        FDB    probe_records            ; 9138
        FDB    probe_records            ; 913A
        FDB    probe_records            ; 913C

* 6 records of 4 points x 3 signed bytes; the first is a sideways offset, mirrored by facing at b4:4030
probe_records
        FCB    $01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 913E  default: point 1 one pixel ahead, the others at the feet
probe_rec_1
        FCB    $E4,$00,$00,$F0,$00,$00,$E8,$00,$00,$00,$00,$00 ; 914A  poses $0A and $0B
probe_rec_2
        FCB    $10,$00,$00,$04,$00,$00,$14,$00,$00,$00,$00,$00 ; 9156  poses $0C, $0D and $35
probe_rec_3
        FCB    $10,$00,$00,$14,$00,$00,$0C,$00,$00,$00,$00,$00 ; 9162  pose $0E
probe_rec_4
        FCB    $00,$00,$28,$00,$00,$01,$00,$00,$00,$00,$00,$00 ; 916E  poses $22-$25
probe_rec_5
        FCB    $00,$00,$01,$00,$00,$01,$00,$00,$00,$00,$00,$00 ; 917A  pose $26

* State 5: lying on the ground. A living object gets up (state 4) when the timer ends; an enemy without energy blinks and its record is freed.
* In: X object, +$22 reaction that led here. Used by players and enemies.
obj_state_lying
        LDA    <$1B,X                   ; 9186 a6881b  state byte, b7 = initialised
        LBMI   lying_wait               ; 9189 102b0072  not the first call: go on with the timer
        JSR    state_begin              ; 918D bda504
        LDA    <$22,X                   ; 9190 a68822  reaction number 0-7
        LDY    #lying_facing_flip       ; 9193 108e925a  some fall types end with the facing reversed
        LDA    A,Y                      ; 9197 a6a6
        EORA   <<3,X                    ; 9199 a803
        STA    <<3,X                    ; 919B a703
        LDA    <$15,X                   ; 919D a68815  b6 of +$15 = airborne: on the ground now
        ANDA   #$BF                     ; 91A0 84bf
        STA    <$15,X                   ; 91A2 a78815
        LDA    ,X                       ; 91A5 a684  motion mode 1 = direction and speed
        ANDA   #$F0                     ; 91A7 84f0
        ORA    #$01                     ; 91A9 8a01
        STA    ,X                       ; 91AB a784
        CLR    <<$0E,X                  ; 91AD 6f0e  walking speed 0
        LDA    #$0E                     ; 91AF 860e  pose $0E = lying
        ORA    <<3,X                    ; 91B1 aa03
        STA    <<2,X                    ; 91B3 a702
        LDA    <$15,X                   ; 91B5 a68815  clear b7, b5 and b3 of +$15; b3 chose the recoil pose
        ANDA   #$57                     ; 91B8 8457
        STA    <$15,X                   ; 91BA a78815
        LDA    #$00                     ; 91BD 8600  time base: 0 for an enemy
        LDB    <<1,X                    ; 91BF e601  type, 0 and 1 = player
        CMPB   #$02                     ; 91C1 c102
        BCC    loc_91D5                 ; 91C3 2410
        LDA    #$08                     ; 91C5 8608  8 for a player
        LDB    <$17,X                   ; 91C7 e68817  +$17 of a player counts calls with the stick released and stops at $80 (b1:630D)
        BPL    loc_91D5                 ; 91CA 2a09  b7 clear: normal case
        LDA    #$00                     ; 91CC 8600  only for a player who left the stick alone for 128 calls before the fall; seen when forced
        LDB    <$1F,X                   ; 91CE e6881f  the energy is loaded, but the branch below tests the carry
        BCC    loc_91D5                 ; 91D1 2402  never taken: carry is still set by the CMPB at $91C1
        LDA    #$10                     ; 91D3 8610  $10 instead of 8. b7 of +$17 means "boss" for enemies, so this was probably meant for them
loc_91D5
        LDB    <$1F,X                   ; 91D5 e6881f  plus 3 to $18 calls, more with little energy
        LSRB                            ; 91D8 54  energy / 16
        LSRB                            ; 91D9 54
        LSRB                            ; 91DA 54
        LSRB                            ; 91DB 54
        ANDB   #$07                     ; 91DC c407  8 entries
        LDY    #lying_time_tbl          ; 91DE 108e9262
        ADDA   B,Y                      ; 91E2 aba5
        STA    <$19,X                   ; 91E4 a78819  total time on the ground in calls
        LDA    #$82                     ; 91E7 8682  sound $82: body hits the ground
        JSR    far_sound_play           ; 91E9 bdfeb6
        LDA    <$1F,X                   ; 91EC a6881f  energy left: will get up
        BNE    lying_wait               ; 91EF 260e
        LDA    <<1,X                    ; 91F1 a601  players never blink away here, they die in state 4
        CMPA   #$02                     ; 91F3 8102
        BCS    lying_wait               ; 91F5 2508
        LDA    <$15,X                   ; 91F7 a68815  b1 of +$15 = dead enemy, blinks from now on
        ORA    #$02                     ; 91FA 8a02
        STA    <$15,X                   ; 91FC a78815
lying_wait
        LDA    <$15,X                   ; 91FF a68815  from here on every call
        ANDA   #$02                     ; 9202 8402  dead: blink instead of getting up
        BNE    lying_dead_blink         ; 9204 260b
        DEC    <$19,X                   ; 9206 6a8819
        BNE    loc_9210                 ; 9209 2605
        LDA    #$04                     ; 920B 8604  time over: state 4, get up
        STA    <$1B,X                   ; 920D a7881b
loc_9210
        RTS                             ; 9210 39

* A dead enemy: pose $0E and invisible in turn, 16 phases of 4 calls; the timer counts on from the lying time, so the first phase lasts one call
lying_dead_blink
        INC    <$19,X                   ; 9211 6c8819
        LDA    <$19,X                   ; 9214 a68819
        CMPA   #$04                     ; 9217 8104  blink phase of 4 calls
        BCS    loc_9259                 ; 9219 253e
        CLR    <$19,X                   ; 921B 6f8819
        LDB    #$7F                     ; 921E c67f  odd phase: pose $7F = invisible
        INC    <$18,X                   ; 9220 6c8818  count the phases
        LDA    <$18,X                   ; 9223 a68818
        BITA   #$01                     ; 9226 8501
        BNE    loc_922E                 ; 9228 2604
        LDB    #$0E                     ; 922A c60e  even phase: lying
        ORB    <<3,X                    ; 922C ea03
loc_922E
        STB    <<2,X                    ; 922E e702
        CMPA   #$10                     ; 9230 8110  16 phases: free the record
        BCS    loc_9259                 ; 9232 2525
        CLR    ,X                       ; 9234 6f84  record free: neither active nor in play
        CLR    <$13,X                   ; 9236 6f8813
        LDA    <$17,X                   ; 9239 a68817  b7 of +$17 = boss
        BPL    lying_remove             ; 923C 2a08
        LDA    stage_flags              ; 923E b609f2  b7 of stage_flags = the boss is gone, the mission ends
        ORA    #$80                     ; 9241 8a80
        STA    stage_flags              ; 9243 b709f2
lying_remove
        CLR    ,X                       ; 9246 6f84
        CLR    <$13,X                   ; 9248 6f8813
        CLR    <$15,X                   ; 924B 6f8815
        DEC    enemy_count              ; 924E 7a09ef  one enemy less
        LDA    <$45,X                   ; 9251 a68845  enemies with +$45 not 0 are counted separately as well
        BEQ    loc_9259                 ; 9254 2703
        DEC    enemy_flag45_n           ; 9256 7a0ab5
loc_9259
        RTS                             ; 9259 39

* Turn while lying: value EORed into the facing, index = reaction +$22 (0 and 1 = hit from the front, from behind, 6 and 7 = thrown)
lying_facing_flip
        FCB    $80,$00,$80,$80,$00,$80,$00,$00 ; 925A  0, 2, 3 and 5 turn round, 1, 4, 6 and 7 do not

* Calls on the ground on top of the base, index = energy / 16: the weaker, the longer
lying_time_tbl
        FCB    $18,$10,$08,$03,$03,$03,$03,$03 ; 9262  less than $10 energy: $18 calls

* State 6 of a player: holds the dazed opponent at +$2D by the head. Reached by walking into it from the front (b0:7024).
* The holder is drawn with a pose that shows both, the victim (state $0C) is invisible. In: X player.
* Stick away from the victim: let go. Button 2 or 3: throw. Button 1: knee. Strong victims break free.
player_state_hold
        LDA    <$1B,X                   ; 926A a6881b  state byte, b7 = initialised
        BMI    player_hold_run          ; 926D 2b25
        LDA    <$15,X                   ; 926F a68815  b4 of +$15 = victim is breaking free: not yet
        ANDA   #$EF                     ; 9272 84ef
        STA    <$15,X                   ; 9274 a78815
        JSR    state_begin              ; 9277 bda504
        JSR    far_face_partner         ; 927A bdfa1a  look at the partner
        LDY    <$2D,X                   ; 927D 10ae882d
        LDA    <$21,Y                   ; 9281 a6a821  what the victim carries
        BEQ    player_hold_run          ; 9284 270e  always 0: b0:6CB0 refuses to grab when either of the two carries something
        PSHS   X                        ; 9286 3410  never executed for that reason: drop the weapon of the victim
        TFR    Y,X                      ; 9288 1f21
        JSR    item_release             ; 928A bd993f  returns Y = the item
        LDA    #$01                     ; 928D 8601  item state 1 = falls out of the hand
        STA    <$1B,Y                   ; 928F a7a81b
        PULS   X                        ; 9292 3510
player_hold_run
        LDY    <$2D,X                   ; 9294 10ae882d
        LDB    <<1,Y                    ; 9298 e621  type without b7-b5
        ANDB   #$1F                     ; 929A c41f
        CMPB   #$02                     ; 929C c102  the victim is the other player
        BCS    loc_92A8                 ; 929E 2508
        LDA    <$16,X                   ; 92A0 a68816  b2 of +$16: hit boxes = own pose with the type of the victim (b0:6A1F)
        ORA    #$04                     ; 92A3 8a04
        STA    <$16,X                   ; 92A5 a78816
loc_92A8
        LDA    <$15,X                   ; 92A8 a68815  b4 of +$15 = victim is breaking free, set below
        ANDA   #$10                     ; 92AB 8410
        LBNE   player_hold_breaks_free  ; 92AD 1026008a  victim is breaking free
        JSR    hold_pairing             ; 92B1 bd9f5b  B = pairing 0-5
        LDY    #hold_poses              ; 92B4 108e93d4  3 poses per pairing
        STB    <tmp0                    ; 92B8 d700  3 poses per pairing
        LSLB                            ; 92BA 58
        ADDB   <tmp0                    ; 92BB db00
        LEAY   B,Y                      ; 92BD 31a5
        LDA    <$19,X                   ; 92BF a68819  calls in this pose
        CMPA   #$08                     ; 92C2 8108  8 calls, then the next pose
        BCS    loc_92D3                 ; 92C4 250d
        LDA    <$18,X                   ; 92C6 a68818
        CMPA   #$02                     ; 92C9 8102  step 2 is the last pose, it stays
        BCC    loc_92D3                 ; 92CB 2406
        INC    <$18,X                   ; 92CD 6c8818
        CLR    <$19,X                   ; 92D0 6f8819
loc_92D3
        INC    <$19,X                   ; 92D3 6c8819
        LDA    <$18,X                   ; 92D6 a68818  pose of this step
        LDB    A,Y                      ; 92D9 e6a6
        ORB    <<3,X                    ; 92DB ea03
        STB    <<2,X                    ; 92DD e702
        TST    <$18,X                   ; 92DF 6d8818  result not used
        JSR    hold_check_break_free    ; 92E2 bd939a  decides about the next call only, the carry is not used
        BRA    loc_92E8                 ; 92E5 2001
        FCB    $39                      ; 92E7  RTS left over from an older version, never reached
loc_92E8
        LDA    <$45,X                   ; 92E8 a68845  stick direction 0-8
        LDY    #stick_facing_tbl        ; 92EB 108e93e6
        LDB    A,Y                      ; 92EF e6a6
        CMPB   #$FF                     ; 92F1 c1ff  $FF: only right and left count
        BEQ    player_hold_buttons      ; 92F3 2722
        CMPB   <<3,X                    ; 92F5 e103  toward the victim: go on holding
        BEQ    player_hold_buttons      ; 92F7 271e
        JSR    hold_separate_pair       ; 92F9 bda2c3  step back 16 pixels; the victim is in state $0C and stays where it is
        LDA    #$00                     ; 92FC 8600  both to state 0, not initialised
        STA    <$1B,X                   ; 92FE a7881b
        LDY    <$2D,X                   ; 9301 10ae882d
        STA    <$1B,Y                   ; 9305 a7a81b
        LDA    #$7F                     ; 9308 867f  both invisible for one call, state 0 sets the real pose
        STA    <<2,X                    ; 930A a702
        STA    <<2,Y                    ; 930C a722
        LDA    <$16,X                   ; 930E a68816
        ANDA   #$F9                     ; 9311 84f9  clear b2 and b1 of +$16, the hold bits
        STA    <$16,X                   ; 9313 a78816
        RTS                             ; 9316 39
player_hold_buttons
        LDB    <$43,X                   ; 9317 e68843  buttons as they are held down, not new presses
        BITB   #$60                     ; 931A c560  button 2 or 3: throw
        BEQ    loc_9327                 ; 931C 2709
        LDA    #$00                     ; 931E 8600  +$1D = attack variant
        STA    <$1D,X                   ; 9320 a7881d
        LDA    #$14                     ; 9323 8614  attack $14 = attack_hold_throw
        BRA    loc_9332                 ; 9325 200b
loc_9327
        BITB   #$10                     ; 9327 c510  button 1: knee
        BEQ    loc_933A                 ; 9329 270f
        LDA    #$00                     ; 932B 8600
        STA    <$1D,X                   ; 932D a7881d
        LDA    #$15                     ; 9330 8615  attack $15 = attack_hold_hit
loc_9332
        STA    <$1E,X                   ; 9332 a7881e
        LDA    #$08                     ; 9335 8608  state 8 = attack out of a hold, same handler as state 7
        STA    <$1B,X                   ; 9337 a7881b
loc_933A
        RTS                             ; 933A 39

* Victim breaks free: two poses of 3 calls, then both are in state 0. In: X holder, +$18 and +$19 cleared by hold_check_break_free
player_hold_breaks_free
        PSHS   U                        ; 933B 3440
        LDY    #break_free_poses        ; 933D 108e93cc
        LDU    <$2D,X                   ; 9341 ee882d  U = victim
        LDA    <<1,U                    ; 9344 a641  row = victim type - 2, 4 bytes per row
        SUBA   #$02                     ; 9346 8002  only types 2 and 3 can get here: type 6 would read behind the table ($93DC), but cannot be grabbed
        LSLA                            ; 9348 48
        LSLA                            ; 9349 48
        LEAY   A,Y                      ; 934A 31a6
        INC    <$19,X                   ; 934C 6c8819  calls in this pose
        LDA    <$18,X                   ; 934F a68818
        LDB    <$19,X                   ; 9352 e68819
        CMPB   #$03                     ; 9355 c103  3 calls per pose
        BCS    loc_938F                 ; 9357 2536
        INC    <$18,X                   ; 9359 6c8818
        LDA    <$18,X                   ; 935C a68818
        CMPA   #$02                     ; 935F 8102  two poses shown: free
        BCS    loc_938C                 ; 9361 2529
        JSR    hold_separate_pair       ; 9363 bda2c3  the holder steps back 16 pixels
        LDA    #$00                     ; 9366 8600  victim and holder to state 0
        STA    <$1B,U                   ; 9368 a7c81b  victim and holder to state 0
        STA    <$1B,X                   ; 936B a7881b
        LDA    #$07                     ; 936E 8607  pose 7 has no effect, $7F is written six bytes later
        ORA    <<3,X                    ; 9370 aa03  pose 7, overwritten by $7F at $9378
        STA    <<2,X                    ; 9372 a702
        LDA    #$7F                     ; 9374 867f  both invisible for one call
        STA    <<2,U                    ; 9376 a742
        STA    <<2,X                    ; 9378 a702
        LDA    <$16,X                   ; 937A a68816  clear the hold bits of both
        ANDA   #$F9                     ; 937D 84f9
        STA    <$16,X                   ; 937F a78816
        LDA    <$16,U                   ; 9382 a6c816
        ANDA   #$F9                     ; 9385 84f9
        STA    <$16,U                   ; 9387 a7c816
        BRA    loc_9398                 ; 938A 200c
loc_938C
        CLR    <$19,X                   ; 938C 6f8819  next pose
loc_938F
        LDA    <$18,X                   ; 938F a68818  current pose
        LDA    A,Y                      ; 9392 a6a6
        ORA    <<3,X                    ; 9394 aa03  with the facing of the holder
        STA    <<2,X                    ; 9396 a702
loc_9398
        PULS   U,PC                     ; 9398 35c0

* Strong victims break free at once: type 2, 3 or 6 with energy of 8 or more. In: X holder.
* Out: b4 of the holder's +$15 set, step and timer cleared, carry set; else carry clear
hold_check_break_free
        LDY    <$2D,X                   ; 939A 10ae882d  victim
        LDA    <<1,Y                    ; 939E a621
        CMPA   #$02                     ; 93A0 8102  type 2 = the enemy that shoots
        BEQ    loc_93AC                 ; 93A2 2708
        CMPA   #$03                     ; 93A4 8103  type 3 = the enemy with the poses and attacks of a player
        BEQ    loc_93AC                 ; 93A6 2704
        CMPA   #$06                     ; 93A8 8106  type 6 is never held, no reaction list of a grab names it (b0:7024)
        BNE    loc_93C9                 ; 93AA 261d
loc_93AC
        LDA    <$1F,Y                   ; 93AC a6a81f  energy of the victim
        CMPA   #$08                     ; 93AF 8108  below 8: too weak
        BCS    loc_93C9                 ; 93B1 2516
        LDA    <$15,X                   ; 93B3 a68815  b4 of +$15 = breaking free from the next call on
        ORA    #$10                     ; 93B6 8a10
        STA    <$15,X                   ; 93B8 a78815
        CLR    <$19,X                   ; 93BB 6f8819  timer and step for the break free poses
        CLR    <$18,X                   ; 93BE 6f8818
        LDA    #$03                     ; 93C1 8603  +$1A = 3, not read in this state
        STA    <$1A,X                   ; 93C3 a7881a
        ORCC   #$01                     ; 93C6 1a01  carry set = breaks free
        RTS                             ; 93C8 39
loc_93C9
        ANDCC  #$FE                     ; 93C9 1cfe  carry clear = stays in the hold
        RTS                             ; 93CB 39

* Poses while the victim breaks free, rows for victim type 2 and 3; only the first two of each row are shown
break_free_poses
        FCB    $58,$59,$59,$59          ; 93CC  type 2
        FCB    $63,$64,$64,$64          ; 93D0  type 3

* Poses of a hold (holder and victim in one picture), 3 for each pairing number of hold_pairing; 8 calls each, the last one stays
hold_poses
        FCB    $66,$67,$54              ; 93D4  pairing 0: two players
        FCB    $77,$78,$54              ; 93D7  pairing 1: player holds type 3
        FCB    $68,$69,$53              ; 93DA  pairing 2: player holds any other enemy
        FCB    $79,$7A,$68              ; 93DD  pairing 3: type 3 holds somebody
        FCB    $7F,$7F,$7F              ; 93E0  pairing 4: other holders use no picture of their own here
        FCB    $5D,$5E,$53              ; 93E3  pairing 5: player holds type 2

* facing asked for by stick direction 0-8, $FF = none
stick_facing_tbl
        FCB    $FF,$FF,$FF,$00,$FF,$FF,$FF,$80,$FF ; 93E6  0 = right, $80 = left

* States 7 and 8 of a player: run the attack in +$1E. In: X player. State 7 = free attack, 8 = attack out of a hold.
* Every handler starts itself while b7 of the state is clear, counts +$19 (calls left in the pose) and +$18 (step), and sets state 0 at the end
player_state_attack
        LDA    <$1E,X                   ; 93EF a6881e
        ANDA   #$7F                     ; 93F2 847f  b7 is only used by the enemies
        LSLA                            ; 93F4 48
        LDY    #player_attack_tbl       ; 93F5 108e93fb
        JMP    [A,Y]                    ; 93F9 6eb6  the handler returns to the caller of the state

* attack handlers, index = +$1E; chosen by the tables at $8F0B-$8F9B, $14 and $15 only while holding
player_attack_tbl
        FDB    attack_alternating       ; 93FB  0: button 3, punches
        FDB    attack_strike_1e         ; 93FD  1: button 1, kick
        FDB    attack_jump              ; 93FF  2: button 2, jump
        FDB    attack_strike_36         ; 9401  3: never chosen for a player
        FDB    attack_4_none            ; 9403  4: never chosen for a player
        FDB    attack_strike_1c         ; 9405  5: buttons 2 + 3
        FDB    attack_jump_turn         ; 9407  6: buttons 1 + 2, turning jump kick
        FDB    attack_strike_2c         ; 9409  7: button 3 at a dazed opponent
        FDB    attack_strike_turn       ; 940B  8: button 1 at a dazed opponent
        FDB    attack_kick_item         ; 940D  9: button 1 at a lying item (b5:6764)
        FDB    attack_strike_1a         ; 940F  $0A: never chosen for a player
        FDB    attack_strike_1a         ; 9411  $0B: double tap to the side (b1:630D)
        FDB    attack_throw_item        ; 9413  $0C: button 3 with knife or dynamite (weapon code 1, 4)
        FDB    attack_throw_item_back   ; 9415  $0D: buttons 2 + 3 with these
        FDB    attack_swing_weapon      ; 9417  $0E: button 3 with weapon code 2 or 7
        FDB    attack_swing_weapon_back ; 9419  $0F: buttons 2 + 3 with these
        FDB    attack_hurl_item         ; 941B  $10: button 1 or 3 with a heavy item (code 3, 5, 6)
        FDB    attack_hurl_item_back    ; 941D  $11: buttons 2 + 3 with these
        FDB    attack_12_none           ; 941F  $12, $13: never chosen for a player
        FDB    attack_12_none           ; 9421
        FDB    attack_hold_throw        ; 9423  $14: throw out of a hold
        FDB    attack_hold_hit          ; 9425  $15: knee out of a hold

* Attack 0 (button 3): three punch poses of 3 calls, left and right hand in turn. In: X player, state 7 or $87.
* Button 3 pressed again during the last pose queues the next attack: another punch, or attack 7 if the opponent is dazed by then
attack_alternating
        JSR    player_check_dazed_target ; 9427 bd94c1  a dazed enemy closer than 8 pixels: state 7 with attack 7 from the next call on
        JSR    far_b5_nop_55a8          ; 942A bdfd70  empty routine
        LDY    #attack_alternating_seq  ; 942D 108e94b5
        LDA    <$15,X                   ; 9431 a68815  b2 of +$15 = which hand
        ANDA   #$04                     ; 9434 8404
        BEQ    loc_943A                 ; 9436 2702
        LEAY   <<6,Y                    ; 9438 3126  second set
loc_943A
        LDA    <$1B,X                   ; 943A a6881b
        BMI    loc_944D                 ; 943D 2b0e  already running
        JSR    state_begin              ; 943F bda504
        LDA    ,Y+                      ; 9442 a6a0  first pose of the set
        ORA    <<3,X                    ; 9444 aa03
        STA    <<2,X                    ; 9446 a702
        LDA    ,Y                       ; 9448 a6a4  calls it lasts
        STA    <$19,X                   ; 944A a78819
loc_944D
        BEQ    loc_946B                 ; 944D 271c  remark: never taken, Z is clear on both ways in
        DEC    <$19,X                   ; 944F 6a8819  calls left in this pose
        BNE    loc_946B                 ; 9452 2617
        INC    <$18,X                   ; 9454 6c8818  next step
        LDA    <$18,X                   ; 9457 a68818
        CMPA   #$03                     ; 945A 8103  steps 0-2 have poses
        BCC    loc_946B                 ; 945C 240d
        LSLA                            ; 945E 48  2 bytes per step
        LDB    A,Y                      ; 945F e6a6
        ORB    <<3,X                    ; 9461 ea03
        STB    <<2,X                    ; 9463 e702  pose with the facing
        INCA                            ; 9465 4c
        LDB    A,Y                      ; 9466 e6a6
        STB    <$19,X                   ; 9468 e78819  calls of the new pose
loc_946B
        LDA    <$18,X                   ; 946B a68818  the queue is only open in step 2
        CMPA   #$02                     ; 946E 8102  steps 0 and 1: a press is ignored
        BCS    loc_94B4                 ; 9470 2542
        CMPA   #$03                     ; 9472 8103
        BCC    loc_9484                 ; 9474 240e  step 3: the punch is over
        LDA    <$40,X                   ; 9476 a68840  +$40 = newly pressed buttons, b2 = button 3
        BITA   #$04                     ; 9479 8504
        BEQ    loc_94B4                 ; 947B 2737
        LDA    #$01                     ; 947D 8601
        STA    <$51,X                   ; 947F a78851  remember the press
        BRA    loc_94B4                 ; 9482 2030
loc_9484
        LDA    <$51,X                   ; 9484 a68851  +$51 = a press was remembered
        BEQ    loc_94A4                 ; 9487 271b
        LDY    <$3C,X                   ; 9489 10ae883c  nearest enemy; it may be 0 (nobody near), then this reads zero page $1B
        LDA    <$1B,Y                   ; 948D a6a81b  its state
        ANDA   #$3F                     ; 9490 843f
        CMPA   #$03                     ; 9492 8103  state 3 = dazed
        BNE    loc_94A0                 ; 9494 260a
        LDA    #$07                     ; 9496 8607  then go on with attack 7
        STA    <$1E,X                   ; 9498 a7881e
        LDA    #$00                     ; 949B 8600  attack variant 0
        STA    <$1D,X                   ; 949D a7881d
loc_94A0
        LDA    #$07                     ; 94A0 8607  state 7 without b7: starts the next attack at once
        BRA    loc_94A6                 ; 94A2 2002
loc_94A4
        LDA    #$00                     ; 94A4 8600  no press: stand
loc_94A6
        STA    <$1B,X                   ; 94A6 a7881b
        CLR    <$51,X                   ; 94A9 6f8851  queue empty
        LDA    <$15,X                   ; 94AC a68815
        EORA   #$04                     ; 94AF 8804  other hand next time; the attacker's b2 also picks the recoil pose of the victim (b0:6C28)
        STA    <$15,X                   ; 94B1 a78815
loc_94B4
        RTS                             ; 94B4 39

* Two sets of 3 pairs: pose, calls. Poses $13 and $16 are the ones that hit (b0:70A1, b0:713B)
attack_alternating_seq
        FCB    $12,$03,$13,$03,$14,$03  ; 94B5  b2 of +$15 clear
        FCB    $15,$03,$16,$03,$11,$03  ; 94BB  b2 of +$15 set

* Bank 5 $56A5: attack 0 becomes attack 7 when a dazed enemy (state 3) is closer than 8 pixels. In: X player.
player_check_dazed_target
        JSR    bank5_or                 ; 94C1 bdfc82  select bank 5
        JSR    v_player_finish_stunned  ; 94C4 bd4078
        JSR    bank0_select             ; 94C7 bdfc8f  back to bank 0
        RTS                             ; 94CA 39

* Attack 1 (button 1): kick, poses $1E and $1F of 5 calls each. In: X player, also enemy type 3.
attack_strike_1e
        LDY    #attack_strike_1e_seq    ; 94CB 108e9506
        LDA    <$1B,X                   ; 94CF a6881b  state byte, b7 = running
        BMI    loc_94E2                 ; 94D2 2b0e
        JSR    state_begin              ; 94D4 bda504  first call: clears step and timer
        LDA    ,Y+                      ; 94D7 a6a0  first pose
        ORA    <<3,X                    ; 94D9 aa03
        STA    <<2,X                    ; 94DB a702
        LDA    ,Y                       ; 94DD a6a4  calls it lasts
        STA    <$19,X                   ; 94DF a78819
loc_94E2
        DEC    <$19,X                   ; 94E2 6a8819  calls left in this pose
        BNE    loc_9505                 ; 94E5 261e
        INC    <$18,X                   ; 94E7 6c8818  next step
        LDA    <$18,X                   ; 94EA a68818
        CMPA   #$02                     ; 94ED 8102  two poses
        BCC    loc_9500                 ; 94EF 240f
        LSLA                            ; 94F1 48  2 bytes per step
        LDB    A,Y                      ; 94F2 e6a6
        ORB    <<3,X                    ; 94F4 ea03  with the facing
        STB    <<2,X                    ; 94F6 e702
        INCA                            ; 94F8 4c
        LDB    A,Y                      ; 94F9 e6a6  calls of the new pose
        STB    <$19,X                   ; 94FB e78819
        BRA    loc_9505                 ; 94FE 2005
loc_9500
        LDA    #$00                     ; 9500 8600  kick over: state 0, the pose stays until state 0 sets its own
        STA    <$1B,X                   ; 9502 a7881b
loc_9505
        RTS                             ; 9505 39

* Pairs: pose, calls
attack_strike_1e_seq
        FCB    $1E,$05                  ; 9506
        FCB    $1F,$05                  ; 9508

* Attack 2 (button 2): jump. 4 calls crouching, then ballistic flight until land_check finds the ground. In: X player.
* Button 1 (left) or 3 (right) in the air turns it into a jump kick, against the direction of flight neither counts.
* +$18: b7 crouching, b6 kick pressed, b1-b0 index of the pose
attack_jump
        LDA    <$1B,X                   ; 950A a6881b  state byte, b7 = running
        BMI    loc_951C                 ; 950D 2b0d
        JSR    state_begin              ; 950F bda504
        LDA    #$04                     ; 9512 8604  4 calls crouching
        STA    <$19,X                   ; 9514 a78819
        LDA    #$80                     ; 9517 8680  b7 of +$18 = still crouching
        STA    <$18,X                   ; 9519 a78818
loc_951C
        LDA    <$18,X                   ; 951C a68818
        BPL    loc_9554                 ; 951F 2a33  in the air already
        DEC    <$19,X                   ; 9521 6a8819
        LBNE   attack_jump_show         ; 9524 1026008b  still crouching: only show the pose
        LDA    <$18,X                   ; 9528 a68818  take off
        ANDA   #$7F                     ; 952B 847f
        STA    <$18,X                   ; 952D a78818
        LDA    #$0B                     ; 9530 860b  entry $0B: height speed 9.94, side speed 2.0, gravity 1.0 pixels per call
        JSR    far_ballistic_start_fed1 ; 9532 bdfed1
        LDA    <<3,X                    ; 9535 a603  facing
        BPL    loc_953C                 ; 9537 2a03  the table is made for the right side
        JSR    far_speed_x_negate_fec2  ; 9539 bdfec2  facing left: negate the X speed
loc_953C
        LDA    <$45,X                   ; 953C a68845  stick direction at take-off
        CMPA   #$01                     ; 953F 8101  BUG: only 0 is below 1, so direction 1 (up) jumps sideways; attack_buttons tests 0, 1 and 5
        BCS    loc_9547                 ; 9541 2504
        CMPA   #$05                     ; 9543 8105  5 = down: straight up
        BNE    loc_954C                 ; 9545 2605
loc_9547
        LDD    #$0000                   ; 9547 cc0000  straight up: no side speed
        STD    <<$0F,X                  ; 954A ed0f
loc_954C
        LDA    <$15,X                   ; 954C a68815
        ORA    #$40                     ; 954F 8a40  b6 of +$15 = airborne
        STA    <$15,X                   ; 9551 a78815
loc_9554
        JSR    move_with_map            ; 9554 bd8ca1  fly, with map collision
        LDA    <$43,X                   ; 9557 a68843  buttons 1 and 3, held down
        ANDA   #$50                     ; 955A 8450  neither: no kick
        BEQ    loc_9588                 ; 955C 272a
        LDD    <<$0F,X                  ; 955E ec0f  X speed
        BEQ    attack_jump_kick_turn    ; 9560 2712  straight jump: both sides allowed
        BPL    loc_956D                 ; 9562 2a09  flying right: only button 3
        LDA    <$43,X                   ; 9564 a68843  flying left: only button 1
        ANDA   #$10                     ; 9567 8410
        BEQ    loc_9588                 ; 9569 271d
        BRA    attack_jump_kick_turn    ; 956B 2007
loc_956D
        LDA    <$43,X                   ; 956D a68843  flying right
        ANDA   #$40                     ; 9570 8440  button 3
        BEQ    loc_9588                 ; 9572 2714
attack_jump_kick_turn
        LDA    <$43,X                   ; 9574 a68843  button 1 kicks to the left, button 3 to the right
        CLRB                            ; 9577 5f
        ANDA   #$10                     ; 9578 8410
        BEQ    loc_957E                 ; 957A 2702
        LDB    #$80                     ; 957C c680  left
loc_957E
        STB    <<3,X                    ; 957E e703  look that way
        LDA    <$18,X                   ; 9580 a68818
        ORA    #$40                     ; 9583 8a40  b6 of +$18 = kick
        STA    <$18,X                   ; 9585 a78818
loc_9588
        LDA    <$18,X                   ; 9588 a68818  choose the pose index 1-3
        ANDA   #$FC                     ; 958B 84fc
        ORA    #$03                     ; 958D 8a03  3 = pose $19, the kick
        STA    <$18,X                   ; 958F a78818
        LDA    <$18,X                   ; 9592 a68818
        ANDA   #$40                     ; 9595 8440  no kick pressed: 2
        BEQ    loc_95A3                 ; 9597 270a
        LDA    <$11,X                   ; 9599 a68811  high byte of the height speed
        BPL    loc_959F                 ; 959C 2a01  absolute value
        NEGA                            ; 959E 40
loc_959F
        CMPA   #$08                     ; 959F 8108  the kick shows only below 8 pixels per call, so not in the first two and the last calls
        BCS    attack_jump_show         ; 95A1 2510
loc_95A3
        DEC    <$18,X                   ; 95A3 6a8818  index 2
        LDA    <$11,X                   ; 95A6 a68811
        BMI    attack_jump_show         ; 95A9 2b08  falling: stays 2
        NEGA                            ; 95AB 40  remark: negates a positive speed, probably meant for the falling half
        CMPA   #$08                     ; 95AC 8108
        BCS    attack_jump_show         ; 95AE 2503
        DEC    <$18,X                   ; 95B0 6a8818  index 1; no difference, 1 and 2 are the same pose
attack_jump_show
        LDA    <$18,X                   ; 95B3 a68818  index of the pose; 0 while crouching
        ANDA   #$0F                     ; 95B6 840f
        LDY    #attack_jump_poses       ; 95B8 108e95c6
        LDA    A,Y                      ; 95BC a6a6
        ORA    <<3,X                    ; 95BE aa03  with the facing
        STA    <<2,X                    ; 95C0 a702
        JSR    land_check               ; 95C2 bd8fcb  state 0 when the feet touch the ground
        RTS                             ; 95C5 39

* Poses of the jump, index = b3-b0 of +$18: 0 crouching, 1 and 2 flying, 3 kick, 4 not used
attack_jump_poses
        FCB    $17,$18,$18,$19,$18      ; 95C6  $17 crouch, $18 flight, $19 kick

* Attack 3, two poses. Never executed: no table gives a player attack 3, and none gives enemy type 3 its attacks 5 and 6
attack_strike_36
        LDY    #attack_strike_36_seq    ; 95CB 108e9606  two pairs pose, calls: the same code as attack_strike_1e
        LDA    <$1B,X                   ; 95CF a6881b
        BMI    loc_95E2                 ; 95D2 2b0e
        JSR    state_begin              ; 95D4 bda504  first call
        LDA    ,Y+                      ; 95D7 a6a0
        ORA    <<3,X                    ; 95D9 aa03
        STA    <<2,X                    ; 95DB a702
        LDA    ,Y                       ; 95DD a6a4  calls of the first pose
        STA    <$19,X                   ; 95DF a78819
loc_95E2
        DEC    <$19,X                   ; 95E2 6a8819  calls left in this pose
        BNE    loc_9605                 ; 95E5 261e
        INC    <$18,X                   ; 95E7 6c8818  next step
        LDA    <$18,X                   ; 95EA a68818
        CMPA   #$02                     ; 95ED 8102  two poses
        BCC    loc_9600                 ; 95EF 240f
        LSLA                            ; 95F1 48  2 bytes per step
        LDB    A,Y                      ; 95F2 e6a6
        ORB    <<3,X                    ; 95F4 ea03
        STB    <<2,X                    ; 95F6 e702
        INCA                            ; 95F8 4c
        LDB    A,Y                      ; 95F9 e6a6  calls of the new pose
        STB    <$19,X                   ; 95FB e78819
        BRA    loc_9605                 ; 95FE 2005
loc_9600
        LDA    #$00                     ; 9600 8600  over: state 0
        STA    <$1B,X                   ; 9602 a7881b
loc_9605
        RTS                             ; 9605 39

* Pairs: pose, calls
attack_strike_36_seq
        FCB    $36,$04                  ; 9606
        FCB    $37,$08                  ; 9608

* Attack 4: does nothing, the state would never end. Never executed, no attack table holds 4 for a player
attack_4_none
        RTS                             ; 960A 39  no caller but the table

* Attack 5 (buttons 2 + 3): blow with poses $1C and $1D, 5 and 9 calls. In: X object, also types 3 and 10.
attack_strike_1c
        LDY    #attack_strike_1c_seq    ; 960B 108e9651
        LDA    <$1B,X                   ; 960F a6881b  state byte, b7 = running
        BMI    loc_962D                 ; 9612 2b19
        JSR    state_begin              ; 9614 bda504  first call
        LDA    ,Y+                      ; 9617 a6a0
        ORA    <<3,X                    ; 9619 aa03
        STA    <<2,X                    ; 961B a702
        LDA    ,Y                       ; 961D a6a4  calls of the first pose
        STA    <$19,X                   ; 961F a78819
        LDA    <<1,X                    ; 9622 a601  enemies are silent here
        CMPA   #$02                     ; 9624 8102
        BCC    loc_962D                 ; 9626 2405
        LDA    #$86                     ; 9628 8686  sound $86 for a player only
        JSR    far_sound_play           ; 962A bdfeb6
loc_962D
        DEC    <$19,X                   ; 962D 6a8819  calls left in this pose
        BNE    loc_9650                 ; 9630 261e
        INC    <$18,X                   ; 9632 6c8818  next step
        LDA    <$18,X                   ; 9635 a68818
        CMPA   #$02                     ; 9638 8102  two poses
        BCC    loc_964B                 ; 963A 240f
        LSLA                            ; 963C 48  2 bytes per step
        LDB    A,Y                      ; 963D e6a6
        ORB    <<3,X                    ; 963F ea03
        STB    <<2,X                    ; 9641 e702
        INCA                            ; 9643 4c
        LDB    A,Y                      ; 9644 e6a6  calls of the new pose
        STB    <$19,X                   ; 9646 e78819
        BRA    loc_9650                 ; 9649 2005
loc_964B
        LDA    #$00                     ; 964B 8600  over: state 0
        STA    <$1B,X                   ; 964D a7881b
loc_9650
        RTS                             ; 9650 39

* Pairs: pose, calls
attack_strike_1c_seq
        FCB    $1C,$05                  ; 9651
        FCB    $1D,$09                  ; 9653

* Attack 6 (buttons 1 + 2): jump kick straight up that turns round in the air. In: X player, also enemy type 3.
* A player gets sound $86. The flight lasts about 17 calls on level ground, the five poses 22 calls.
attack_jump_turn
        LDY    #attack_jump_turn_seq    ; 9655 108e96bc
        LDA    <$1B,X                   ; 9659 a6881b  state byte, b7 = running
        BMI    loc_968C                 ; 965C 2b2e
        JSR    state_begin              ; 965E bda504  first call
        LDA    ,Y+                      ; 9661 a6a0  first pose: crouch
        ORA    <<3,X                    ; 9663 aa03
        STA    <<2,X                    ; 9665 a702
        LDA    ,Y                       ; 9667 a6a4  calls of the first pose
        STA    <$19,X                   ; 9669 a78819
        LDA    ,X                       ; 966C a684  motion flags
        ANDA   #$F0                     ; 966E 84f0  motion mode 2 = ballistic
        ORA    #$02                     ; 9670 8a02
        STA    ,X                       ; 9672 a784
        LDA    <$15,X                   ; 9674 a68815  b6 of +$15 = airborne
        ORA    #$40                     ; 9677 8a40
        STA    <$15,X                   ; 9679 a78815
        LDA    #$0C                     ; 967C 860c  entry $0C: height speed 7.0, no side speed, gravity 0.875 pixels per call
        JSR    far_ballistic_start_fed1 ; 967E bdfed1
        LDA    <<1,X                    ; 9681 a601  enemies are silent here
        CMPA   #$02                     ; 9683 8102
        BCC    loc_968C                 ; 9685 2405
        LDA    #$86                     ; 9687 8686
        JSR    far_sound_play           ; 9689 bdfeb6
loc_968C
        DEC    <$19,X                   ; 968C 6a8819  calls left in this pose
        BNE    loc_96B5                 ; 968F 2624
        LDA    <$18,X                   ; 9691 a68818  step
        CMPA   #$04                     ; 9694 8104  FIX turn_kick: 4 is the last step of the table
        BCC    loc_96A8                 ; 9696 2410
        INC    <$18,X                   ; 9698 6c8818  next step
        LDA    <$18,X                   ; 969B a68818
        CMPA   #$04                     ; 969E 8104  step 4: the second kick, to the other side
        BNE    loc_96A8                 ; 96A0 2606
        LDB    <<3,X                    ; 96A2 e603  turn round
        EORB   #$80                     ; 96A4 c880
        STB    <<3,X                    ; 96A6 e703
loc_96A8
        LSLA                            ; 96A8 48  2 bytes per step; step 5 gives pose $10 for $8E calls, the opcode at $96C6
        LDB    A,Y                      ; 96A9 e6a6
        ORB    <<3,X                    ; 96AB ea03  with the facing
        STB    <<2,X                    ; 96AD e702
        INCA                            ; 96AF 4c
        LDB    A,Y                      ; 96B0 e6a6  calls of the new pose
        STB    <$19,X                   ; 96B2 e78819
loc_96B5
        JSR    move_with_map            ; 96B5 bd8ca1  fly, with map collision
        JSR    land_check               ; 96B8 bd8fcb  state 0 when the feet touch the ground
        RTS                             ; 96BB 39

* Pairs: pose, calls. Poses $36, $37 and $2A hit; the last one looks the other way
attack_jump_turn_seq
        FCB    $17,$02                  ; 96BC  crouch
        FCB    $18,$02                  ; 96BE
        FCB    $36,$06                  ; 96C0  kick
        FCB    $37,$06                  ; 96C2
        FCB    $2A,$06                  ; 96C4

* Attack 7 (button 3 at a dazed opponent): poses $2C-$2E, 8 calls. Also started by attack 0, and used by enemy type 3. In: X object.
attack_strike_2c
        LDY    #attack_strike_2c_seq    ; 96C6 108e9701
        LDA    <$1B,X                   ; 96CA a6881b  state byte, b7 = running
        BMI    loc_96DD                 ; 96CD 2b0e
        JSR    state_begin              ; 96CF bda504  first call
        LDA    ,Y+                      ; 96D2 a6a0
        ORA    <<3,X                    ; 96D4 aa03
        STA    <<2,X                    ; 96D6 a702
        LDA    ,Y                       ; 96D8 a6a4  calls of the first pose
        STA    <$19,X                   ; 96DA a78819
loc_96DD
        DEC    <$19,X                   ; 96DD 6a8819  calls left in this pose
        BNE    loc_9700                 ; 96E0 261e
        INC    <$18,X                   ; 96E2 6c8818  next step
        LDA    <$18,X                   ; 96E5 a68818
        CMPA   #$03                     ; 96E8 8103  three poses
        BCC    loc_96FB                 ; 96EA 240f
        LSLA                            ; 96EC 48  2 bytes per step
        LDB    A,Y                      ; 96ED e6a6
        ORB    <<3,X                    ; 96EF ea03
        STB    <<2,X                    ; 96F1 e702
        INCA                            ; 96F3 4c
        LDB    A,Y                      ; 96F4 e6a6  calls of the new pose
        STB    <$19,X                   ; 96F6 e78819
        BRA    loc_9700                 ; 96F9 2005
loc_96FB
        LDA    #$00                     ; 96FB 8600  over: state 0
        STA    <$1B,X                   ; 96FD a7881b
loc_9700
        RTS                             ; 9700 39

* Pairs: pose, calls
attack_strike_2c_seq
        FCB    $2C,$02                  ; 9701
        FCB    $2D,$02                  ; 9703
        FCB    $2E,$04                  ; 9705

* Attack 8 (button 1 at a dazed opponent): six poses of 3 calls while the body turns, ends facing the other way. In: X object.
* Also entry 7 of enemy type 3, which none of its attack tables chooses
attack_strike_turn
        LDY    #attack_strike_turn_seq  ; 9707 108e9748
        LDA    <$1B,X                   ; 970B a6881b  state byte, b7 = running
        BMI    loc_971E                 ; 970E 2b0e
        JSR    state_begin              ; 9710 bda504  first call
        LDA    ,Y+                      ; 9713 a6a0
        EORA   <<3,X                    ; 9715 a803  EOR: the last entry of the table turns the picture round
        STA    <<2,X                    ; 9717 a702
        LDA    ,Y                       ; 9719 a6a4  calls of the first pose
        STA    <$19,X                   ; 971B a78819
loc_971E
        DEC    <$19,X                   ; 971E 6a8819  calls left in this pose
        BNE    loc_9747                 ; 9721 2624
        INC    <$18,X                   ; 9723 6c8818  next step
        LDA    <$18,X                   ; 9726 a68818
        CMPA   #$06                     ; 9729 8106  six poses
        BCC    loc_973C                 ; 972B 240f
        LSLA                            ; 972D 48  2 bytes per step
        LDB    A,Y                      ; 972E e6a6
        EORB   <<3,X                    ; 9730 e803
        STB    <<2,X                    ; 9732 e702
        INCA                            ; 9734 4c
        LDB    A,Y                      ; 9735 e6a6  calls of the new pose
        STB    <$19,X                   ; 9737 e78819
        BRA    loc_9747                 ; 973A 200b
loc_973C
        LDA    #$00                     ; 973C 8600  over: state 0
        STA    <$1B,X                   ; 973E a7881b
        LDA    <<3,X                    ; 9741 a603
        EORA   #$80                     ; 9743 8880  now the facing follows the picture
        STA    <<3,X                    ; 9745 a703
loc_9747
        RTS                             ; 9747 39

* Pairs: pose (EORed with the facing), calls
attack_strike_turn_seq
        FCB    $38,$03                  ; 9748
        FCB    $39,$03                  ; 974A
        FCB    $3A,$03                  ; 974C
        FCB    $3B,$03                  ; 974E
        FCB    $3C,$03                  ; 9750
        FCB    $80,$03                  ; 9752  pose 0 = walking, already turned

* Attack 9 (button 1 at a lying item): poses $20 and $21, 2 calls each; a heavy item (kind 0, 3, 4) starts to roll away. In: X object.
* b5:6764 starts it again on every call while button 1 is held at the item, so the kick ends only after the button is released
attack_kick_item
        LDY    #attack_kick_item_poses  ; 9754 108e97bc
        LDA    <$1B,X                   ; 9758 a6881b  state byte, b7 = running
        BMI    loc_976B                 ; 975B 2b0e
        JSR    state_begin              ; 975D bda504  first call
        LDA    ,Y+                      ; 9760 a6a0
        ORA    <<3,X                    ; 9762 aa03
        STA    <<2,X                    ; 9764 a702
        LDA    #$02                     ; 9766 8602  2 calls per pose
        STA    <$19,X                   ; 9768 a78819
loc_976B
        DEC    <$19,X                   ; 976B 6a8819  calls left in this pose
        BNE    loc_97BB                 ; 976E 264b
        INC    <$18,X                   ; 9770 6c8818  next step
        LDA    <$18,X                   ; 9773 a68818
        CMPA   #$02                     ; 9776 8102  two poses
        BCC    loc_97B6                 ; 9778 243c
        CMPA   #$01                     ; 977A 8101  always true here
        BNE    loc_97A9                 ; 977C 262b
        PSHS   U,Y,X,B,A                ; 977E 3476
        LDA    <$34,X                   ; 9780 a68834  b7 of +$34 = touches the item at +$35
        BPL    loc_97A7                 ; 9783 2a22  not at an item (any more)
        LDU    <$35,X                   ; 9785 ee8835  U = the item
        LDA    <$1B,U                   ; 9788 a6c81b  its state
        ANDA   #$3F                     ; 978B 843f
        CMPA   #$05                     ; 978D 8105  state 5 = lying still
        BNE    loc_97A7                 ; 978F 2616
        LDA    <$17,U                   ; 9791 a6c817  kind of the item
        LDY    #item_kickable_tbl       ; 9794 108e97be
        LDA    A,Y                      ; 9798 a6a6  by kind
        BNE    loc_97A7                 ; 979A 260b  cannot be kicked
        LDA    #$40                     ; 979C 8640  heading $40 = right, $C0 = left
        ORA    <<3,X                    ; 979E aa03
        STA    <<$0D,U                  ; 97A0 a74d
        LDA    #$13                     ; 97A2 8613  item state $13 = rolls along the heading with speed $30
        STA    <$1B,U                   ; 97A4 a7c81b
loc_97A7
        PULS   A,B,X,Y,U                ; 97A7 3576
loc_97A9
        LDB    A,Y                      ; 97A9 e6a6  second pose
        ORB    <<3,X                    ; 97AB ea03
        STB    <<2,X                    ; 97AD e702
        LDB    #$02                     ; 97AF c602  2 calls
        STB    <$19,X                   ; 97B1 e78819
        BRA    loc_97BB                 ; 97B4 2005
loc_97B6
        LDA    #$00                     ; 97B6 8600  over: state 0
        STA    <$1B,X                   ; 97B8 a7881b
loc_97BB
        RTS                             ; 97BB 39

* Poses of the kick
attack_kick_item_poses
        FCB    $20,$21                  ; 97BC

* 0 = can be kicked, index = item kind 0-$0E: kinds 0, 3 and 4, the heavy items that lie on the floor
item_kickable_tbl
        FCB    $00,$FF,$FF,$00,$00,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 97BE  kind 0: heavy item

* Attack $0B (double tap to the side): poses $1A and $1B, 5 and 8 calls. Also attacks 8 and $10 of enemy type 3. In: X object.
attack_strike_1a
        LDY    #attack_strike_1a_seq    ; 97CD 108e9808
        LDA    <$1B,X                   ; 97D1 a6881b  state byte, b7 = running
        BMI    loc_97E4                 ; 97D4 2b0e
        JSR    state_begin              ; 97D6 bda504  first call
        LDA    ,Y+                      ; 97D9 a6a0
        ORA    <<3,X                    ; 97DB aa03
        STA    <<2,X                    ; 97DD a702
        LDA    ,Y                       ; 97DF a6a4  calls of the first pose
        STA    <$19,X                   ; 97E1 a78819
loc_97E4
        DEC    <$19,X                   ; 97E4 6a8819  calls left in this pose
        BNE    loc_9807                 ; 97E7 261e
        INC    <$18,X                   ; 97E9 6c8818  next step
        LDA    <$18,X                   ; 97EC a68818
        CMPA   #$02                     ; 97EF 8102  two poses
        BCC    loc_9802                 ; 97F1 240f
        LSLA                            ; 97F3 48  2 bytes per step
        LDB    A,Y                      ; 97F4 e6a6
        ORB    <<3,X                    ; 97F6 ea03
        STB    <<2,X                    ; 97F8 e702
        INCA                            ; 97FA 4c
        LDB    A,Y                      ; 97FB e6a6  calls of the new pose
        STB    <$19,X                   ; 97FD e78819
        BRA    loc_9807                 ; 9800 2005
loc_9802
        LDA    #$00                     ; 9802 8600  over: state 0
        STA    <$1B,X                   ; 9804 a7881b
loc_9807
        RTS                             ; 9807 39

* Pairs: pose, calls
attack_strike_1a_seq
        FCB    $1A,$05                  ; 9808
        FCB    $1B,$08                  ; 980A

* Attack $0C: throw the carried knife or dynamite (weapon code 1, 4) forwards. 5 steps of 2 calls, the item leaves the hand at step 3.
* In: X object with the item at +$41, also enemy types 3, 8 and 9. target_side is set for enemies.
attack_throw_item
        LDY    #attack_throw_item_poses ; 980C 108e9904
        LDA    <$1B,X                   ; 9810 a6881b  state byte, b7 = running
        LBMI   throw_run                ; 9813 102b003e  go on
        JSR    state_begin              ; 9817 bda504
        LDA    <$21,X                   ; 981A a68821  nothing in the hand any more: stop
        LBEQ   loc_98BD                 ; 981D 1027009c
        LDA    <$34,X                   ; 9821 a68834
        ORA    #$10                     ; 9824 8a10  b4 of +$34 = throwing; nobody reads it, and the callers clear it at the end of each call
        STA    <$34,X                   ; 9826 a78834
        LDA    <<1,X                    ; 9829 a601
        CMPA   #$02                     ; 982B 8102  players keep their facing
        BCS    throw_begin              ; 982D 2509
        LDA    target_side              ; 982F b60e4a  b0 = target is on the left
        RORA                            ; 9832 46
        RORA                            ; 9833 46
        ANDA   #$80                     ; 9834 8480  facing $80 = left
        STA    <<3,X                    ; 9836 a703
throw_begin
        LDA    ,Y                       ; 9838 a6a4  first pose
        ORA    <<3,X                    ; 983A aa03
        STA    <<2,X                    ; 983C a702
        LDA    #$02                     ; 983E 8602  2 calls
        STA    <$19,X                   ; 9840 a78819
        LDA    <<1,X                    ; 9843 a601
        CMPA   #$02                     ; 9845 8102  only enemies take longer
        BCS    throw_run                ; 9847 250c
        LDA    <$21,X                   ; 9849 a68821
        CMPA   #$01                     ; 984C 8101  weapon code 1 = knife
        BNE    throw_run                ; 984E 2605
        LDA    #$06                     ; 9850 8606  an enemy shows the knife for 6 calls before it throws
        STA    <$19,X                   ; 9852 a78819
throw_run
        DEC    <$19,X                   ; 9855 6a8819  calls left in this pose
        BNE    loc_98D9                 ; 9858 267f
        INC    <$18,X                   ; 985A 6c8818  next step
        LDA    <$18,X                   ; 985D a68818
        CMPA   #$05                     ; 9860 8105  five steps
        BCC    loc_98BD                 ; 9862 2459
        CMPA   #$03                     ; 9864 8103  step 3 = the arm is stretched
        BNE    loc_9878                 ; 9866 2610
        LDB    <$21,X                   ; 9868 e68821
        CMPB   #$01                     ; 986B c101  only the knife makes a sound
        BNE    loc_9878                 ; 986D 2609
        PSHS   A                        ; 986F 3402  keep the step, the sound call destroys A
        LDA    #$8F                     ; 9871 868f  sound $8F, knife only
        JSR    far_sound_play           ; 9873 bdfeb6
        PULS   A                        ; 9876 3502
loc_9878
        CMPA   #$03                     ; 9878 8103  other steps: only the pose
        BNE    loc_98B0                 ; 987A 2634
        PSHS   Y,B,A                    ; 987C 3426
        JSR    item_release             ; 987E bd993f  the item leaves the hand; returns Y = item in state 2 (thrown)
        LDA    <$34,Y                   ; 9881 a6a834
        ANDA   #$93                     ; 9884 8493  forget the last thrower
        STA    <$34,Y                   ; 9886 a7a834
        LDB    #$08                     ; 9889 c608  thrower: b3 = an enemy
        LDA    <<1,X                    ; 988B a601
        CMPA   #$02                     ; 988D 8102  enemy
        BCC    loc_9898                 ; 988F 2407
        LDB    #$44                     ; 9891 c644  b2 = a player, b6 = player 1
        TSTA                            ; 9893 4d
        BEQ    loc_9898                 ; 9894 2702
        LDB    #$24                     ; 9896 c624  b5 = player 2
loc_9898
        ORB    <$34,Y                   ; 9898 eaa834
        STB    <$34,Y                   ; 989B e7a834
        LDA    #$40                     ; 989E 8640  heading $40 = right, $C0 = left
        ORA    <<3,X                    ; 98A0 aa03
        STA    <<$0D,Y                  ; 98A2 a72d
        LDA    <$17,X                   ; 98A4 a68817  enemy with an endless supply, b5 of +$17
        BITA   #$20                     ; 98A7 8520  +$17 of a player is the stick timer, item_refill refuses types below 8
        BEQ    loc_98AE                 ; 98A9 2703
        JSR    item_refill              ; 98AB bd990a  a new item of the same kind goes to the hand
loc_98AE
        PULS   A,B,Y                    ; 98AE 3526
loc_98B0
        LDB    A,Y                      ; 98B0 e6a6  pose of the step
        ORB    <<3,X                    ; 98B2 ea03
        STB    <<2,X                    ; 98B4 e702
        LDB    #$02                     ; 98B6 c602  2 calls
        STB    <$19,X                   ; 98B8 e78819
        BRA    loc_98D9                 ; 98BB 201c
loc_98BD
        LDA    <$4B,X                   ; 98BD a6884b  enemy: entrance number, 0 = already in the scene. Player: last score byte, always a multiple of $10, never 4 or 6
        CMPA   #$04                     ; 98C0 8104  entrances 4 and 6
        BEQ    loc_98C8                 ; 98C2 2704
        CMPA   #$06                     ; 98C4 8106
        BNE    loc_98CC                 ; 98C6 2604
loc_98C8
        LDA    #$10                     ; 98C8 8610  state $10 = the enemy stays at its entrance and may throw again
        BRA    loc_98CE                 ; 98CA 2002
loc_98CC
        LDA    #$00                     ; 98CC 8600  all others: state 0
loc_98CE
        STA    <$1B,X                   ; 98CE a7881b
        LDA    <$34,X                   ; 98D1 a68834
        ANDA   #$EF                     ; 98D4 84ef  no longer throwing
        STA    <$34,X                   ; 98D6 a78834
loc_98D9
        LDA    <<1,X                    ; 98D9 a601
        CMPA   #$02                     ; 98DB 8102  player only
        BCC    loc_98E5                 ; 98DD 2406
        JSR    player_check_dazed_target ; 98DF bd94c1  no effect: it only acts on attack 0
        JSR    far_b5_nop_55a8          ; 98E2 bdfd70
loc_98E5
        RTS                             ; 98E5 39

* Attack $0D (buttons 2 + 3): turn round, then as attack $0C. Players only.
attack_throw_item_back
        LDY    #attack_throw_item_poses ; 98E6 108e9904
        LDA    <$1B,X                   ; 98EA a6881b  state byte, b7 = running
        LBMI   throw_run                ; 98ED 102bff64
        LDA    <$21,X                   ; 98F1 a68821  nothing in the hand any more: stop
        LBEQ   loc_98BD                 ; 98F4 1027ffc5
        JSR    state_begin              ; 98F8 bda504
        LDA    <<3,X                    ; 98FB a603  turn round
        EORA   #$80                     ; 98FD 8880
        STA    <<3,X                    ; 98FF a703
        JMP    throw_begin              ; 9901 7e9838  no throwing mark here, see $9824

* Poses, index = step; the sixth is not used
attack_throw_item_poses
        FCB    $2F,$30,$31,$32,$33,$33  ; 9904  $32 = the arm is stretched

* Give the thrower a new item with the type and kind of item Y, in a free record. In: X enemy, Y item. Out: +$21 and +$41 set, or nothing done.
* Refused for an enemy without energy and for types below 8, so types 8 and up get one (types $22 and $23 included)
item_refill
        PSHS   U                        ; 990A 3440
        LDA    <$1F,X                   ; 990C a6881f  dead enemies get nothing
        BEQ    loc_993D                 ; 990F 272c
        LDA    <<1,X                    ; 9911 a601  type
        CMPA   #$08                     ; 9913 8108
        BCS    loc_993D                 ; 9915 2526
        CLRB                            ; 9917 5f
        LDU    #items                   ; 9918 ce075b  look for a free item record
loc_991B
        LDA    ,U                       ; 991B a6c4
        BPL    loc_9929                 ; 991D 2a0a  b7 clear = free
        LEAU   <$21,U                   ; 991F 33c821
        INCB                            ; 9922 5c
        CMPB   #$10                     ; 9923 c110  16 records
        BCS    loc_991B                 ; 9925 25f4
        BRA    loc_993D                 ; 9927 2014  never executed: needs all 16 item records in use at that moment
loc_9929
        LDA    #$80                     ; 9929 8680  active
        STA    ,U                       ; 992B a7c4
        STU    <$41,X                   ; 992D ef8841  now the item of the enemy
        LDA    <<1,Y                    ; 9930 a621  type and kind as the old one
        STA    <<1,U                    ; 9932 a741
        LDA    <$17,Y                   ; 9934 a6a817
        STA    <$17,U                   ; 9937 a7c817
        JSR    item_take                ; 993A bd9e53  mark it as carried; its position comes from the hand
loc_993D
        PULS   U,PC                     ; 993D 35c0

* Let go of the carried item. In: X object with the item at +$41. Out: Y = item, in state 2; +$21 and +$41 cleared (bank 1 $5C32).
item_release
        JSR    bank1_push               ; 993F bdfda0  select bank 1, keeps the old bank
        JSR    v_drop_held_item         ; 9942 bd4078
        JSR    bank1_pop                ; 9945 bdfdb2
        RTS                             ; 9948 39

* Attack $0E (button 3 with weapon code 2 or 7): swing the weapon, 4 poses. The item stays in the hand. In: X object, also enemies.
* Code 7 has a routine of its own with other poses and a speed by mission
attack_swing_weapon
        PSHS   U                        ; 9949 3440
        LDA    <$21,X                   ; 994B a68821  weapon code, 0 = nothing any more: state 0
        LBEQ   loc_99A3                 ; 994E 10270051
        CMPA   #$07                     ; 9952 8107  code 7 = item kind $0E
        BNE    loc_995B                 ; 9954 2605
        JSR    obj_attack_item_7        ; 9956 bdae1d
        PULS   U,PC                     ; 9959 35c0
loc_995B
        LDY    #attack_swing_seq        ; 995B 108e99b6
        LDA    <$1B,X                   ; 995F a6881b  state byte, b7 = running
        BMI    swing_run                ; 9962 2b1a
        JSR    state_begin              ; 9964 bda504  first call
swing_begin
        LDA    ,Y+                      ; 9967 a6a0  first pose; also entered from attack $0F after the turn
        ORA    <<3,X                    ; 9969 aa03
        STA    <<2,X                    ; 996B a702
        LDA    ,Y                       ; 996D a6a4  calls of the pose
        LDB    <<1,X                    ; 996F e601  type
        CMPB   #$02                     ; 9971 c102
        BCC    loc_9976                 ; 9973 2401
        INCA                            ; 9975 4c  a player is one frame slower per step
loc_9976
        STA    <$19,X                   ; 9976 a78819
        LDA    #$8E                     ; 9979 868e  sound $8E
        JSR    far_sound_play           ; 997B bdfeb6
swing_run
        DEC    <$19,X                   ; 997E 6a8819  calls left in this pose
        BNE    loc_99A8                 ; 9981 2625
        INC    <$18,X                   ; 9983 6c8818  next step
        LDA    <$18,X                   ; 9986 a68818
        CMPA   #$04                     ; 9989 8104  four poses
        BCC    loc_99A3                 ; 998B 2416
        LSLA                            ; 998D 48  2 bytes per step
        LDB    A,Y                      ; 998E e6a6
        ORB    <<3,X                    ; 9990 ea03
        STB    <<2,X                    ; 9992 e702
        INCA                            ; 9994 4c  calls of the new pose
        LDB    A,Y                      ; 9995 e6a6
        LDA    <<1,X                    ; 9997 a601
        CMPA   #$02                     ; 9999 8102  players get one more
        BCC    loc_999E                 ; 999B 2401
        INCB                            ; 999D 5c
loc_999E
        STB    <$19,X                   ; 999E e78819
        BRA    loc_99A8                 ; 99A1 2005
loc_99A3
        LDA    #$00                     ; 99A3 8600  over: state 0
        STA    <$1B,X                   ; 99A5 a7881b
loc_99A8
        LDA    <<1,X                    ; 99A8 a601  player only
        CMPA   #$02                     ; 99AA 8102
        BCC    loc_99B4                 ; 99AC 2406
        JSR    player_check_dazed_target ; 99AE bd94c1  no effect: it only acts on attack 0
        JSR    far_b5_nop_55a8          ; 99B1 bdfd70
loc_99B4
        PULS   U,PC                     ; 99B4 35c0

* Pairs: pose, calls (one more for a player)
attack_swing_seq
        FCB    $43,$02                  ; 99B6
        FCB    $44,$02                  ; 99B8
        FCB    $45,$02                  ; 99BA
        FCB    $46,$04                  ; 99BC

* Attack $0F (buttons 2 + 3 with weapon code 2 or 7): turn round, then swing the weapon. In: X player.
attack_swing_weapon_back
        PSHS   U                        ; 99BE 3440
        LDA    <$21,X                   ; 99C0 a68821  nothing in the hand: state 0
        LBEQ   loc_99A3                 ; 99C3 1027ffdc
        CMPA   #$07                     ; 99C7 8107  code 7 = item kind $0E
        BNE    loc_99E9                 ; 99C9 261e
        LDY    #obj_attack_item_7_pose_tbl ; 99CB 108eae73  carried item code 7: poses and per mission step time
        LDU    #obj_attack_item_7_time_tbl ; 99CF ceae77
        LDA    <mission                 ; 99D2 9636  speed by mission
        LEAU   A,U                      ; 99D4 33c6
        LDA    <$1B,X                   ; 99D6 a6881b  state byte
        LBMI   loc_AE49                 ; 99D9 102b146c  running: continue in obj_attack_item_7
        JSR    state_begin              ; 99DD bda504
        LDA    <<3,X                    ; 99E0 a603  turn round
        EORA   #$80                     ; 99E2 8880
        STA    <<3,X                    ; 99E4 a703
        JMP    loc_AE32                 ; 99E6 7eae32  continue with the first pose at $AE32
loc_99E9
        LDY    #attack_swing_seq        ; 99E9 108e99b6  weapon code 2
        LDA    <$1B,X                   ; 99ED a6881b
        BMI    swing_run                ; 99F0 2b8c  running: same as attack $0E
        JSR    state_begin              ; 99F2 bda504
        LDA    <<3,X                    ; 99F5 a603  turn round
        EORA   #$80                     ; 99F7 8880
        STA    <<3,X                    ; 99F9 a703
        JMP    swing_begin              ; 99FB 7e9967

* Attack $10 (button 1 or 3 with a heavy item, code 3, 5, 6): hurl it, pose $52 for 8 calls. In: X object, also enemies.
attack_hurl_item
        LDA    <$1B,X                   ; 99FE a6881b  state byte, b7 = running
        BMI    hurl_run                 ; 9A01 2b46
hurl_begin
        JSR    state_begin              ; 9A03 bda504
        LDA    <$21,X                   ; 9A06 a68821  nothing in the hand any more: stop
        BEQ    loc_9A4E                 ; 9A09 2743
        LDA    #$52                     ; 9A0B 8652  pose $52; it cannot be hit by flying items (b5:67C0)
        ORA    <<3,X                    ; 9A0D aa03
        STA    <<2,X                    ; 9A0F a702
        LDA    #$08                     ; 9A11 8608  8 calls
        STA    <$19,X                   ; 9A13 a78819
        JSR    item_release             ; 9A16 bd993f  the item leaves the hand at once; returns Y = item
        LDA    <$34,Y                   ; 9A19 a6a834
        ANDA   #$93                     ; 9A1C 8493  forget the last thrower
        STA    <$34,Y                   ; 9A1E a7a834
        LDB    #$08                     ; 9A21 c608  thrower: b3 = an enemy
        LDA    <<1,X                    ; 9A23 a601
        CMPA   #$02                     ; 9A25 8102
        BCC    loc_9A30                 ; 9A27 2407
        LDB    #$44                     ; 9A29 c644  b2 = a player, b6 = player 1
        TSTA                            ; 9A2B 4d
        BEQ    loc_9A30                 ; 9A2C 2702
        LDB    #$24                     ; 9A2E c624  b5 = player 2
loc_9A30
        ORB    <$34,Y                   ; 9A30 eaa834
        STB    <$34,Y                   ; 9A33 e7a834
        LDY    #hurl_sound_tbl          ; 9A36 108e9a54  sound by the type of the thrower
        LDA    <<1,X                    ; 9A3A a601
        CMPA   #$08                     ; 9A3C 8108  types 8 and up are silent
        BCC    hurl_run                 ; 9A3E 2409
        LDA    A,Y                      ; 9A40 a6a6
        CMPA   #$FF                     ; 9A42 81ff  $FF = no sound
        BEQ    hurl_run                 ; 9A44 2703
        JSR    far_sound_play           ; 9A46 bdfeb6
hurl_run
        DEC    <$19,X                   ; 9A49 6a8819  calls left
        BNE    loc_9A53                 ; 9A4C 2605
loc_9A4E
        LDA    #$00                     ; 9A4E 8600  over: state 0
        STA    <$1B,X                   ; 9A50 a7881b
loc_9A53
        RTS                             ; 9A53 39

* Sound of the thrower by object type 0-7, $FF = none
hurl_sound_tbl
        FCB    $86,$86,$FF,$FF,$98,$98,$98,$98 ; 9A54  players $86, types 2 and 3 none, types 4-7 $98

* Attack $11 (buttons 2 + 3 with a heavy item): turn round, then as attack $10. In: X player.
attack_hurl_item_back
        LDA    <$1B,X                   ; 9A5C a6881b  state byte
        BMI    hurl_run                 ; 9A5F 2be8
        LDA    <<3,X                    ; 9A61 a603  turn round
        EORA   #$80                     ; 9A63 8880
        STA    <<3,X                    ; 9A65 a703
        BRA    hurl_begin               ; 9A67 209a

* Attacks $12 and $13: do nothing. Never executed, no attack table gives them to a player
attack_12_none
        RTS                             ; 9A69 39  no caller but the table

* Attack $14 of a player, $11 of enemy type 3: throw the held victim over the shoulder. In: X holder, victim at +$2D.
* Steps 0 and 1: poses of 4 calls. Step 2: the victim is let go, 4 energy points, 50 points for a player. Step 3: last pose.
attack_hold_throw
        JSR    hold_pairing             ; 9A6A bd9f5b  B = pairing 0-5
        LDY    #hold_throw_poses        ; 9A6D 108e9b06  3 poses per pairing
        PSHS   B                        ; 9A71 3404
        LSLB                            ; 9A73 58
        ADDB   ,S                       ; 9A74 ebe4  3 poses per pairing
        LEAY   B,Y                      ; 9A76 31a5
        PULS   B                        ; 9A78 3504
        LDA    <$1B,X                   ; 9A7A a6881b  state byte
        BMI    loc_9A8D                 ; 9A7D 2b0e
        JSR    state_begin              ; 9A7F bda504  first call
        LDA    ,Y+                      ; 9A82 a6a0
        ORA    <<3,X                    ; 9A84 aa03
        STA    <<2,X                    ; 9A86 a702
        LDA    #$04                     ; 9A88 8604  4 calls per pose
        STA    <$19,X                   ; 9A8A a78819
loc_9A8D
        DEC    <$19,X                   ; 9A8D 6a8819  calls left in this pose
        BNE    loc_9AAE                 ; 9A90 261c
        INC    <$18,X                   ; 9A92 6c8818  next step
        LDA    <$18,X                   ; 9A95 a68818
        CMPA   #$03                     ; 9A98 8103  step 4 comes after 3
        BCS    loc_9AA3                 ; 9A9A 2507
        LDA    #$00                     ; 9A9C 8600  over: state 0
        STA    <$1B,X                   ; 9A9E a7881b
        BRA    loc_9AF6                 ; 9AA1 2053
loc_9AA3
        LDB    A,Y                      ; 9AA3 e6a6  pose of the step
        ORB    <<3,X                    ; 9AA5 ea03
        STB    <<2,X                    ; 9AA7 e702
        LDB    #$04                     ; 9AA9 c604
        STB    <$19,X                   ; 9AAB e78819
loc_9AAE
        LDA    <$18,X                   ; 9AAE a68818  step 2 lasts only this moment
        CMPA   #$02                     ; 9AB1 8102
        BNE    loc_9AF6                 ; 9AB3 2641  no: nothing more to do
        LDD    #$0010                   ; 9AB5 cc0010  the victim appears 16 pixels behind the thrower
        TST    <<3,X                    ; 9AB8 6d03
        BMI    loc_9ABF                 ; 9ABA 2b03  facing left: behind is at the right
        LDD    #$FFF0                   ; 9ABC ccfff0  facing right: 16 pixels to the left
loc_9ABF
        INC    <$18,X                   ; 9ABF 6c8818  step 3, so this happens once
        LDY    <$2D,X                   ; 9AC2 10ae882d
        ADDD   <<4,X                    ; 9AC6 e304  position of the thrower
        STD    <<4,Y                    ; 9AC8 ed24
        LDA    #$01                     ; 9ACA 8601  victim state 1 = knocked down
        STA    <$1B,Y                   ; 9ACC a7a81b
        LDA    #$7F                     ; 9ACF 867f  invisible until state 1 has run
        STA    <<2,Y                    ; 9AD1 a722
        LDA    #$06                     ; 9AD3 8606  reaction 6 = thrown; a flying victim knocks over other enemies (b0:6D64)
        STA    <$22,Y                   ; 9AD5 a7a822
        LDA    #$04                     ; 9AD8 8604  4 energy points
        JSR    obj_damage_partner       ; 9ADA bda524
        LDA    <<3,X                    ; 9ADD a603  the victim looks where the thrower looked
        STA    <<3,Y                    ; 9ADF a723
        EORA   #$80                     ; 9AE1 8880  the thrower turns around
        STA    <<3,X                    ; 9AE3 a703
        LDA    <<2,X                    ; 9AE5 a602
        EORA   #$80                     ; 9AE7 8880  and so does the picture
        STA    <<2,X                    ; 9AE9 a702
        LDA    <<1,X                    ; 9AEB a601  enemies get no points
        CMPA   #$02                     ; 9AED 8102
        BCC    loc_9AF6                 ; 9AEF 2405
        LDA    #$05                     ; 9AF1 8605  score entry 5 = 50 points
        JSR    far_score_add_faf8       ; 9AF3 bdfaf8
loc_9AF6
        LDA    <$18,X                   ; 9AF6 a68818  from step 2 on
        CMPA   #$02                     ; 9AF9 8102
        BCS    loc_9B05                 ; 9AFB 2508
        LDA    <$16,X                   ; 9AFD a68816  clear the hold bits b2 and b1
        ANDA   #$F9                     ; 9B00 84f9
        STA    <$16,X                   ; 9B02 a78816
loc_9B05
        RTS                             ; 9B05 39

* 3 poses for each pairing number of hold_pairing; $34 = after the throw
hold_throw_poses
        FCB    $57,$58,$34              ; 9B06  0: two players
        FCB    $57,$58,$34              ; 9B09  1: player throws type 3
        FCB    $56,$57,$34              ; 9B0C  2: player throws any other enemy
        FCB    $6B,$6C,$34              ; 9B0F  3: type 3 throws somebody
        FCB    $7F,$7F,$7F              ; 9B12  4: not used
        FCB    $56,$57,$34              ; 9B15  5: player throws type 2

* Attack $15 of a player, $12 of enemy type 3: knee into the held victim. In: X holder, U = victim inside.
* Two poses of 4 calls, then 2 energy points and 50 points for a player. The third knee of a player, or the first of an enemy, drops the victim
* (hits are forgotten when +$24 of the victim runs out, 64 of its calls after the last blow); otherwise back to holding
attack_hold_hit
        PSHS   U                        ; 9B18 3440
        JSR    hold_pairing             ; 9B1A bd9f5b  B = pairing 0-5
        LDU    <$2D,X                   ; 9B1D ee882d  victim
        LDY    #hold_hit_poses          ; 9B20 108e9bdd  2 poses per pairing
        LSLB                            ; 9B24 58  2 poses per pairing
        LEAY   B,Y                      ; 9B25 31a5
        LDA    <$1B,X                   ; 9B27 a6881b  state byte
        BMI    loc_9B3D                 ; 9B2A 2b11
        JSR    state_begin              ; 9B2C bda504  first call
        LDA    ,Y+                      ; 9B2F a6a0
        ORA    <<3,X                    ; 9B31 aa03
        STA    <<2,X                    ; 9B33 a702
        LDA    #$04                     ; 9B35 8604  4 calls per pose
        STA    <$19,X                   ; 9B37 a78819
        INC    <$25,U                   ; 9B3A 6cc825  one more hit in a row for the victim
loc_9B3D
        DEC    <$19,X                   ; 9B3D 6a8819  calls left in this pose
        BNE    loc_9B57                 ; 9B40 2615
        INC    <$18,X                   ; 9B42 6c8818  next step
        LDA    <$18,X                   ; 9B45 a68818
        CMPA   #$02                     ; 9B48 8102  both poses shown: the blow lands
        BCC    loc_9B59                 ; 9B4A 240d
        LDB    A,Y                      ; 9B4C e6a6  second pose
        ORB    <<3,X                    ; 9B4E ea03
        STB    <<2,X                    ; 9B50 e702
        LDB    #$04                     ; 9B52 c604
        STB    <$19,X                   ; 9B54 e78819
loc_9B57
        PULS   U,PC                     ; 9B57 35c0
loc_9B59
        CMPA   #$02                     ; 9B59 8102  always 2 here
        BNE    loc_9BA1                 ; 9B5B 2644
        INC    <$18,X                   ; 9B5D 6c8818
        LDA    #$02                     ; 9B60 8602  remnant of a version that hit several times, see $9BA1
        STA    <$19,X                   ; 9B62 a78819
        LDA    #$81                     ; 9B65 8681  sound $81: blow
        JSR    far_sound_play           ; 9B67 bdfeb6
        LDA    <<1,X                    ; 9B6A a601  enemies get no points
        CMPA   #$02                     ; 9B6C 8102
        BCC    loc_9B75                 ; 9B6E 2405
        LDA    #$05                     ; 9B70 8605  score entry 5 = 50 points
        JSR    far_score_add_faf8       ; 9B72 bdfaf8
loc_9B75
        LDA    #$02                     ; 9B75 8602  2 energy points
        JSR    obj_damage_partner       ; 9B77 bda524
        LDA    <<1,X                    ; 9B7A a601  an enemy drops the victim at once
        CMPA   #$02                     ; 9B7C 8102
        BCC    loc_9B87                 ; 9B7E 2407
        LDA    <$25,U                   ; 9B80 a6c825  hits in a row
        CMPA   #$03                     ; 9B83 8103  fewer than 3: keep holding
        BCS    loc_9BA1                 ; 9B85 251a
loc_9B87
        LDA    #$01                     ; 9B87 8601  victim state 1 = knocked down
        STA    <$1B,U                   ; 9B89 a7c81b
        LDA    #$00                     ; 9B8C 8600  reaction 0
        STA    <$22,U                   ; 9B8E a7c822
        LDA    <$16,X                   ; 9B91 a68816
        ANDA   #$F9                     ; 9B94 84f9  clear the hold bits b2 and b1
        STA    <$16,X                   ; 9B96 a78816
        LDA    #$7F                     ; 9B99 867f  invisible until state 1 has run
        STA    <<2,U                    ; 9B9B a742
        LDA    #$00                     ; 9B9D 8600  holder to state 0
        BRA    loc_9BD8                 ; 9B9F 2037

* Rest of an older version: enemies would repeat the damage here, but they have left at $9B87
loc_9BA1
        DEC    <$19,X                   ; 9BA1 6a8819  2 to 1, so the next branch is never taken
        BEQ    loc_9BAE                 ; 9BA4 2708
        LDA    <<1,X                    ; 9BA6 a601  only a player gets here
        CMPA   #$02                     ; 9BA8 8102
        LBCC   loc_9B75                 ; 9BAA 1024ffc7  never taken: enemies have left at $9B87
loc_9BAE
        LDA    #$06                     ; 9BAE 8606  back to state 6, already initialised
        STA    <$1B,X                   ; 9BB0 a7881b
        JSR    state_begin              ; 9BB3 bda504
        JSR    hold_pairing             ; 9BB6 bd9f5b  B = pairing
        LDY    #hold_poses              ; 9BB9 108e93d4
        PSHS   B                        ; 9BBD 3404
        LSLB                            ; 9BBF 58  3 poses per pairing
        ADDB   ,S                       ; 9BC0 ebe4
        LEAY   B,Y                      ; 9BC2 31a5
        PULS   B                        ; 9BC4 3504
        LDA    #$02                     ; 9BC6 8602  last pose of the hold
        STA    <$18,X                   ; 9BC8 a78818
        LDB    A,Y                      ; 9BCB e6a6
        ORB    <<3,X                    ; 9BCD ea03
        STB    <<2,X                    ; 9BCF e702
        LDB    #$04                     ; 9BD1 c604  calls count from 4
        STB    <$19,X                   ; 9BD3 e78819
        BRA    loc_9BDB                 ; 9BD6 2003
loc_9BD8
        STA    <$1B,X                   ; 9BD8 a7881b  state 0
loc_9BDB
        PULS   U,PC                     ; 9BDB 35c0

* 2 poses for each pairing number of hold_pairing
hold_hit_poses
        FCB    $55,$56                  ; 9BDD  0: two players
        FCB    $55,$56                  ; 9BDF  1: player and type 3
        FCB    $54,$55                  ; 9BE1  2: player and any other enemy
        FCB    $69,$6A                  ; 9BE3  3: type 3 as holder
        FCB    $7F,$7F                  ; 9BE5  4: not used
        FCB    $54,$55                  ; 9BE7  5: player and type 2

* Code of an older version (LDA #0 / STA $1B,X / RTS = state 0), no path leads here
* FIX get_up: used again by the code at $9007.
loc_9BE9
        LDA    #$00                     ; 9BE9 8600  state 0; facing and pose stay
        STA    <$1B,X                   ; 9BEB a7881b
        RTS                             ; 9BEE 39

* State 2: recoils from a light hit for 6 calls, then state 0, or state 3 (dazed) after enough hits. In: X object.
* Falls instead (state 1) when airborne, pushed with 4 pixels per call or more, or after 5 hits (obj_hit_stays_up). A normal blow counts 2 hits.
obj_state_hit
        LDA    <$1B,X                   ; 9BEF a6881b  state byte, b7 = running
        BMI    hit_recoil_run           ; 9BF2 2b2c
        JSR    obj_hit_stays_up         ; 9BF4 bda531  carry set = stays on its feet
        BCS    loc_9C01                 ; 9BF7 2508
        LDA    #$01                     ; 9BF9 8601  cannot stay up: state 1
        STA    <$1B,X                   ; 9BFB a7881b
        LBRA   obj_state_knocked        ; 9BFE 160ace  run it in the same call
loc_9C01
        JSR    state_begin              ; 9C01 bda504  stays up
        LDA    #$06                     ; 9C04 8606  6 calls
        STA    <$19,X                   ; 9C06 a78819
        LDY    #weapon_plain_pose_tbl   ; 9C09 108e8bf0
        LDA    <$21,X                   ; 9C0D a68821  weapon code
        CMPA   #$07                     ; 9C10 8107  code 7 stays in the hand
        BCC    hit_recoil_run           ; 9C12 240c
        LDA    A,Y                      ; 9C14 a6a6  0 = heavy item (codes 3, 5, 6): dropped by a hit ($8BF0); entry 0 = empty hands is $FF
        BNE    hit_recoil_run           ; 9C16 2608
        JSR    item_release             ; 9C18 bd993f
        LDA    #$01                     ; 9C1B 8601  item state 1 = falls out of the hand
        STA    <$1B,Y                   ; 9C1D a7a81b
hit_recoil_run
        DEC    <$19,X                   ; 9C20 6a8819  calls left
        BNE    loc_9C42                 ; 9C23 261d
        LDA    #$00                     ; 9C25 8600  over: state 0, unless dazed
        STA    <$1B,X                   ; 9C27 a7881b
        LDB    <<1,X                    ; 9C2A e601
        LDA    <$25,X                   ; 9C2C a68825  hits in a row
        CMPB   #$22                     ; 9C2F c122  types from $22 follow behind the low types in the table
        BCS    loc_9C35                 ; 9C31 2502
        SUBB   #$17                     ; 9C33 c017
loc_9C35
        LDY    #hits_to_dazed_tbl       ; 9C35 108e9c59
        CMPA   B,Y                      ; 9C39 a1a5
        BCS    loc_9C42                 ; 9C3B 2505
        LDA    #$03                     ; 9C3D 8603  enough hits (3, so the second blow): state 3, dazed
        STA    <$1B,X                   ; 9C3F a7881b
loc_9C42
        LDA    <$15,X                   ; 9C42 a68815  b3 of +$15 = which hand hit, set by b0:6D39
        LSRA                            ; 9C45 44
        LSRA                            ; 9C46 44
        LSRA                            ; 9C47 44
        ANDA   #$01                     ; 9C48 8401
        LDY    #hit_poses               ; 9C4A 108e9c57
        LDB    <<3,X                    ; 9C4E e603  facing only
        ANDB   #$80                     ; 9C50 c480
        ORB    A,Y                      ; 9C52 eaa6
        STB    <<2,X                    ; 9C54 e702  pose 8 or 9
        RTS                             ; 9C56 39

* Recoil poses, index = b3 of +$15
hit_poses
        FCB    $08,$09                  ; 9C57

* Hits in +$25 that make the object dazed, the same for all; index = type (from $22 on: type - $17)
hits_to_dazed_tbl
        FCB    $03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03 ; 9C59  types 0-$0A, $22, $23

* State 3: stands dazed (pose $0F) for 13 calls, 8 if b7 of +$17 is set; can be grabbed or hit with attacks 7 and 8 meanwhile. In: X object.
* Falls instead (state 1) under the conditions of state 2; enemy type $0A always falls
obj_state_dazed
        PSHS   U                        ; 9C66 3440
        LDA    <$1B,X                   ; 9C68 a6881b  state byte, b7 = running
        BMI    dazed_run                ; 9C6B 2b32
        LDA    <$21,X                   ; 9C6D a68821  the hand opens in any case
        BEQ    loc_9C7A                 ; 9C70 2708
        JSR    item_release             ; 9C72 bd993f
        LDA    #$01                     ; 9C75 8601  item state 1 = falls out of the hand
        STA    <$1B,Y                   ; 9C77 a7a81b
loc_9C7A
        LDA    <<1,X                    ; 9C7A a601
        CMPA   #$0A                     ; 9C7C 810a  type $0A always falls instead
        BEQ    loc_9C85                 ; 9C7E 2705
        JSR    obj_hit_stays_up         ; 9C80 bda531  carry set = stays on its feet
        BCS    loc_9C8F                 ; 9C83 250a
loc_9C85
        LDA    #$01                     ; 9C85 8601  state 1 = knocked down
        STA    <$1B,X                   ; 9C87 a7881b
        JSR    obj_state_knocked        ; 9C8A bda6cf  run it in the same call
        PULS   U,PC                     ; 9C8D 35c0
loc_9C8F
        JSR    state_begin              ; 9C8F bda504  stays up, dazed
        LDA    #$0A                     ; 9C92 860a  10 calls
        LDB    <$17,X                   ; 9C94 e68817  b7 of +$17 = boss; for a player: stick not touched for 128 calls
        BPL    loc_9C9A                 ; 9C97 2a01
        LSRA                            ; 9C99 44  5 calls
loc_9C9A
        ADDA   #$03                     ; 9C9A 8b03  plus 3
        STA    <$19,X                   ; 9C9C a78819
dazed_run
        LDA    <$16,X                   ; 9C9F a68816  hold bits
        BITA   #$10                     ; 9CA2 8510  never set: no code writes b4 of +$16 of a player or enemy
        BNE    loc_9CB0                 ; 9CA4 260a
        DEC    <$19,X                   ; 9CA6 6a8819  calls left
        BNE    loc_9CB0                 ; 9CA9 2605
        LDA    #$00                     ; 9CAB 8600  over: state 0
        STA    <$1B,X                   ; 9CAD a7881b
loc_9CB0
        LDA    #$0F                     ; 9CB0 860f  pose $0F = dazed
        ORA    <<3,X                    ; 9CB2 aa03
        STA    <<2,X                    ; 9CB4 a702
        PULS   U,PC                     ; 9CB6 35c0

* State 4: gets up, pose $10 for 8 calls. Then: player without energy dies (state 1, reaction 8); player with energy goes to state 0;
* enemy waits while its target is in a jump attack, then may attack at once, else state 0. In: X object, target_obj.
obj_state_get_up
        LDA    <$1B,X                   ; 9CB8 a6881b  state byte, b7 = running
        BMI    loc_9CDE                 ; 9CBB 2b21
        JSR    state_begin              ; 9CBD bda504  first call
        LDA    <<1,X                    ; 9CC0 a601  players have no entrance
        CMPA   #$02                     ; 9CC2 8102
        BCS    loc_9CC9                 ; 9CC4 2503
        CLR    <$4B,X                   ; 9CC6 6f884b  enemy: no longer bound to an entrance
loc_9CC9
        LDA    ,X                       ; 9CC9 a684  motion mode 1 = direction and speed
        ANDA   #$F0                     ; 9CCB 84f0
        ORA    #$01                     ; 9CCD 8a01
        STA    ,X                       ; 9CCF a784
        LDA    <$15,X                   ; 9CD1 a68815
        ANDA   #$BF                     ; 9CD4 84bf  b6 of +$15 off: on the ground
        STA    <$15,X                   ; 9CD6 a78815
        LDA    #$08                     ; 9CD9 8608  8 frames
        STA    <$19,X                   ; 9CDB a78819
loc_9CDE
        LDA    <$19,X                   ; 9CDE a68819  calls left, stays 0 at the end
        BEQ    get_up_done              ; 9CE1 2707
        DEC    <$19,X                   ; 9CE3 6a8819
        LBNE   get_up_show              ; 9CE6 102600ce  not yet: only the pose
get_up_done
        LDA    <<1,X                    ; 9CEA a601  player or enemy
        CMPA   #$02                     ; 9CEC 8102
        BCS    get_up_player            ; 9CEE 2522
        LDY    #player1                 ; 9CF0 108e03a2  target of the enemy: player 1, or player 2 if b6 of +$14
        LDA    <$14,X                   ; 9CF4 a68814
        ANDA   #$40                     ; 9CF7 8440
        BEQ    loc_9CFE                 ; 9CF9 2703
        LEAY   <$5E,Y                   ; 9CFB 31a85e  player 2
loc_9CFE
        LDA    <$1B,Y                   ; 9CFE a6a81b
        ANDA   #$7F                     ; 9D01 847f  state of the target
        CMPA   #$07                     ; 9D03 8107  7 = attack
        BNE    get_up_choose            ; 9D05 261f  no attack: get up
        LDA    <$15,Y                   ; 9D07 a6a815  b6 of +$15 = the target is in the air
        BITA   #$40                     ; 9D0A 8540
        LBNE   get_up_show              ; 9D0C 102600a8  then stay in state 4, pose $10
        BEQ    get_up_choose            ; 9D10 2714  always taken here
get_up_player
        JMP    loc_9007                 ; 9D12 7e9007  FIX get_up: the test goes on in the free place at $9007
        BNE    get_up_choose            ; 9D15 260f
        LDA    stage_flags              ; 9D17 b609f2  b7 of stage_flags = the boss is beaten: the player survives without energy
        BMI    get_up_choose            ; 9D1A 2b0a
loc_9D1C
        LDA    #$08                     ; 9D1C 8608  reaction 8 = death
        STA    <$22,X                   ; 9D1E a78822
        LDA    #$01                     ; 9D21 8601  state 1
        JMP    get_up_set_state         ; 9D23 7e9db2
get_up_choose
        LDA    <$3A,X                   ; 9D26 a6883a  also passed by a player, whose +$3A-$3D are something else; harmless, his row in the table is $FF
        STA    <tmp0                    ; 9D29 9700  tmp0 = distance in x
        LDA    <$3B,X                   ; 9D2B a6883b
        STA    <tmp1                    ; 9D2E 9701  tmp1 = distance in depth
        LDB    <$14,X                   ; 9D30 e68814  b6 of +$14 = the target is player 2
        BITB   #$40                     ; 9D33 c540
        BEQ    loc_9D41                 ; 9D35 270a
        LDA    <$3C,X                   ; 9D37 a6883c  distances to player 2
        STA    <tmp0                    ; 9D3A 9700
        LDA    <$3D,X                   ; 9D3C a6883d
        STA    <tmp1                    ; 9D3F 9701
loc_9D41
        LDA    <tmp1                    ; 9D41 9601  depth
        CMPA   #$04                     ; 9D43 8104  4 pixels or more away: no attack
        BCC    get_up_no_attack         ; 9D45 245a
        LDA    <tmp0                    ; 9D47 9600
        CMPA   #$20                     ; 9D49 8120  $20 pixels or more: no attack
        BCC    get_up_no_attack         ; 9D4B 2454
        CMPA   #$04                     ; 9D4D 8104  nearer than 4 pixels: no attack
        BCS    get_up_no_attack         ; 9D4F 2550
        LDY    target_obj               ; 9D51 10be0e4b  the target must stand
        LDA    <$1B,Y                   ; 9D55 a6a81b
        ANDA   #$3F                     ; 9D58 843f
        CMPA   #$04                     ; 9D5A 8104  state 4 and up: no attack, so 0, 2 or 3 remain
        BCC    get_up_no_attack         ; 9D5C 2443
        CMPA   #$01                     ; 9D5E 8101  knocked down: no attack
        BEQ    get_up_no_attack         ; 9D60 273f
        LDA    <$1F,X                   ; 9D62 a6881f  energy of the enemy
        CMPA   #$04                     ; 9D65 8104  below 4: no attack
        BCS    get_up_no_attack         ; 9D67 2538
        LDA    <<1,X                    ; 9D69 a601
        CMPA   #$03                     ; 9D6B 8103  type 3 does not roll the dice
        BEQ    get_up_attack            ; 9D6D 2714
        LDY    #get_up_attack_chance    ; 9D6F 108e9dcc
        LDA    <mission                 ; 9D73 9636  row of 8 by mission
        LSLA                            ; 9D75 48
        LSLA                            ; 9D76 48
        LSLA                            ; 9D77 48
        LEAY   A,Y                      ; 9D78 31a6
        JSR    far_random_fe86          ; 9D7A bdfe86  others by chance, by mission and random number
        ANDA   #$07                     ; 9D7D 8407  random number 0-7
        LDA    A,Y                      ; 9D7F a6a6
        BNE    get_up_no_attack         ; 9D81 261e  $FF = no attack
get_up_attack
        LDY    #get_up_attack_tbl       ; 9D83 108e9dbf  attack by type
        LDA    <<1,X                    ; 9D87 a601
        CMPA   #$22                     ; 9D89 8122
        BCS    loc_9D8F                 ; 9D8B 2502
        SUBA   #$17                     ; 9D8D 8017  types $22 and $23 are the entries 11 and 12
loc_9D8F
        LDA    A,Y                      ; 9D8F a6a6
        CMPA   #$FF                     ; 9D91 81ff  this type has none
        BEQ    get_up_no_attack         ; 9D93 270c
        STA    <$1E,X                   ; 9D95 a7881e  attack number
        LDA    #$00                     ; 9D98 8600  variant 0
        STA    <$1D,X                   ; 9D9A a7881d
        LDA    #$07                     ; 9D9D 8607  state 7 = attack
        BRA    get_up_set_state         ; 9D9F 2011
get_up_no_attack
        JSR    bank1_push               ; 9DA1 bdfda0  select bank 1
        JSR    v_enemy_unarmed_attack   ; 9DA4 bd405a  bank 1 $5F90: types 4-7 may grab or punch a target that is close; carry set = state 7 already set
        PSHS   CC                       ; 9DA7 3401
        JSR    bank1_pop                ; 9DA9 bdfdb2
        PULS   CC                       ; 9DAC 3501
        BCS    loc_9DB5                 ; 9DAE 2505  keep that state
        LDA    #$00                     ; 9DB0 8600  state 0
get_up_set_state
        STA    <$1B,X                   ; 9DB2 a7881b
loc_9DB5
        JSR    far_enemy_face_target_fc14 ; 9DB5 bdfc14  bank 5 $6BE1: turn to the target. BUG: also run for a player, who then gets the facing meant for the enemy handled last
get_up_show
        LDA    #$10                     ; 9DB8 8610  pose $10 = kneeling
        ORA    <<3,X                    ; 9DBA aa03
        STA    <<2,X                    ; 9DBC a702
        RTS                             ; 9DBE 39

* Attack number after getting up, $FF = none; index = type (from $22 on: type - $17). Numbers of the attack table of that type.
get_up_attack_tbl
        FCB    $FF,$FF,$FF,$03,$FF,$FF,$FF,$FF,$01,$05,$FF,$01,$05 ; 9DBF  only types 3, 8, 9, $22 and $23 have one

* Chance to attack after getting up: 8 random entries for each mission, 0 = attack
get_up_attack_chance
        FCB    $00,$00,$00,$00,$FF,$FF,$FF,$FF ; 9DCC  mission 1: 4 of 8
        FCB    $00,$00,$00,$FF,$FF,$FF,$FF,$FF ; 9DD4  mission 2: 3 of 8
        FCB    $00,$00,$FF,$FF,$FF,$FF,$FF,$FF ; 9DDC  mission 3: 2 of 8
        FCB    $00,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 9DE4  mission 4: 1 of 8, so it gets easier

* State $0D: bends down for 8 calls (pose $10) and takes the item at +$41. In: X object. Used for item kinds 5, 6, 7 and $0E, see b5:6881.
obj_state_pick_up
        LDA    <$1B,X                   ; 9DEC a6881b  state byte, b7 = running
        BMI    loc_9E07                 ; 9DEF 2b16
        JSR    state_begin              ; 9DF1 bda504  first call
        LDA    #$08                     ; 9DF4 8608  8 calls
        STA    <$19,X                   ; 9DF6 a78819
        LDA    #$10                     ; 9DF9 8610  pose $10 = kneeling
        ORA    <<3,X                    ; 9DFB aa03
        STA    <<2,X                    ; 9DFD a702
        LDA    <$16,X                   ; 9DFF a68816  no hold
        ANDA   #$F9                     ; 9E02 84f9
        STA    <$16,X                   ; 9E04 a78816
loc_9E07
        LDY    <$41,X                   ; 9E07 10ae8841  the item wanted
        LDA    <$16,Y                   ; 9E0B a6a816  b7 of +$16 = somebody else has it
        BMI    pick_up_failed           ; 9E0E 2b38
        LDD    <<8,Y                    ; 9E10 ec28  height
        CMPD   <<8,X                    ; 9E12 10a308
        BNE    pick_up_failed           ; 9E15 2631  fell to another level: give up
        DEC    <$19,X                   ; 9E17 6a8819  calls left
        BNE    loc_9E47                 ; 9E1A 262b
        JSR    item_take                ; 9E1C bd9e53  got it
        LDY    <$41,X                   ; 9E1F 10ae8841
        LDA    ,Y                       ; 9E23 a6a4  record of the item freed meanwhile
        BPL    pick_up_done             ; 9E25 2a1b
        LDA    <<1,X                    ; 9E27 a601  only enemies: an item in the hand of a player still counts as lying around, so enemies do not throw another one (b5:694C)
        CMPA   #$02                     ; 9E29 8102
        BCS    pick_up_done             ; 9E2B 2515
        LDA    <$17,Y                   ; 9E2D a6a817
        ANDA   #$1F                     ; 9E30 841f  kind of the item
        CMPA   #$05                     ; 9E32 8105  kind 5
        BEQ    loc_9E3F                 ; 9E34 2709
        CMPA   #$06                     ; 9E36 8106  kind 6
        BNE    pick_up_done             ; 9E38 2608
        DEC    item6_free_n             ; 9E3A 7a0e37  one lying item of kind 6 less
        BRA    pick_up_done             ; 9E3D 2003
loc_9E3F
        DEC    item5_free_n             ; 9E3F 7a0e38  never executed: no enemy picks up kind 5, it is in none of the lists at b1:526C
pick_up_done
        LDA    #$00                     ; 9E42 8600  state 0
        STA    <$1B,X                   ; 9E44 a7881b
loc_9E47
        RTS                             ; 9E47 39
pick_up_failed
        LDD    #$0000                   ; 9E48 cc0000  forget the item
        STD    <$41,X                   ; 9E4B ed8841
        STA    <$21,X                   ; 9E4E a78821  hands stay empty
        BRA    pick_up_done             ; 9E51 20ef

* The object takes the item at +$41. In: X object. Out: +$21 = weapon code; item: +$1F = owner, b7 of +$16 = carried, state 0
item_take
        LDY    <$41,X                   ; 9E53 10ae8841
        LDA    ,Y                       ; 9E57 a6a4  b7 clear = the item is gone: nothing happens
        BPL    loc_9E77                 ; 9E59 2a1c
        STX    <$1F,Y                   ; 9E5B afa81f  owner
        LDA    <$16,Y                   ; 9E5E a6a816
        ORA    #$80                     ; 9E61 8a80  b7 of +$16 = carried
        STA    <$16,Y                   ; 9E63 a7a816
        LDA    #$00                     ; 9E66 8600  item state 0 = in the hand
        STA    <$1B,Y                   ; 9E68 a7a81b
        LDA    <$17,Y                   ; 9E6B a6a817  kind of the item
        LDY    #item_carry_code_tbl     ; 9E6E 108e9e78
        LDA    A,Y                      ; 9E72 a6a6
        STA    <$21,X                   ; 9E74 a78821  weapon code of the holder
loc_9E77
        RTS                             ; 9E77 39

* Weapon code for +$21, index = item kind 0-$0E; 0 = cannot be carried
item_carry_code_tbl
        FCB    $03,$00,$00,$06,$05,$04,$01,$02,$00,$00,$00,$00,$00,$00,$07 ; 9E78  kinds 0, 3 and 4 = heavy items: 3, 6, 5; kind 5 (explodes) = 4; kind 6 (thrown) = 1; kind 7 = 2; kind $0E = 7

* State $0A: X is held from behind by the partner at +$2D, who is in state 9 or a corresponding enemy state and invisible;
* the pose of X shows both. A held player loses 1 energy point in every 8 calls. +$2F = step of the grapple, b7 = step initialised.
* Steps: 0 grabbed, 1 struggle, 2 break free, 3 kick, 4 released (no code sets 4)
obj_state_grapple
        LDY    <$2D,X                   ; 9E87 10ae882d  partner = the holder
        LDA    <$1B,Y                   ; 9E8B a6a81b
        ANDA   #$7F                     ; 9E8E 847f  state of the holder
        CMPA   #$09                     ; 9E90 8109  state 9 = holds somebody
        BEQ    loc_9E9A                 ; 9E92 2706
        LDA    #$00                     ; 9E94 8600  not seen in the long runs: the held object normally ends the hold itself. Needs a holder that is hit or removed alone: X to state 0
        STA    <$1B,X                   ; 9E96 a7881b
        RTS                             ; 9E99 39
loc_9E9A
        LDA    <$1B,X                   ; 9E9A a6881b  state byte, b7 = running
        BMI    loc_9EF5                 ; 9E9D 2b56
        JSR    state_begin              ; 9E9F bda504  first call
        LDA    <$21,X                   ; 9EA2 a68821  X drops its weapon
        BEQ    loc_9EAF                 ; 9EA5 2708
        JSR    item_release             ; 9EA7 bd993f  both drop what they carry
        LDA    #$01                     ; 9EAA 8601  item state 1 = falls out of the hand
        STA    <$1B,Y                   ; 9EAC a7a81b
loc_9EAF
        LDY    <$2D,X                   ; 9EAF 10ae882d  the holder drops its weapon too
        PSHS   Y,X                      ; 9EB3 3430
        LDA    <$21,Y                   ; 9EB5 a6a821
        BEQ    loc_9EC4                 ; 9EB8 270a
        TFR    Y,X                      ; 9EBA 1f21
        JSR    item_release             ; 9EBC bd993f
        LDA    #$01                     ; 9EBF 8601
        STA    <$1B,Y                   ; 9EC1 a7a81b
loc_9EC4
        PULS   X,Y                      ; 9EC4 3530
        CLR    <$2F,X                   ; 9EC6 6f882f  +$2F = step of the grapple, b7 = step initialised
        LDA    <<1,X                    ; 9EC9 a601  only a held player
        CMPA   #$02                     ; 9ECB 8102
        BCC    loc_9ED7                 ; 9ECD 2408
        LDA    <$16,X                   ; 9ECF a68816
        ORA    #$04                     ; 9ED2 8a04  b2 of +$16: hit boxes = own pose with the type of the partner (b0:6A1F)
        STA    <$16,X                   ; 9ED4 a78816
loc_9ED7
        LDA    <$2F,X                   ; 9ED7 a6882f  step
        ANDA   #$7F                     ; 9EDA 847f
        BNE    loc_9EF5                 ; 9EDC 2617
        LDA    #$FF                     ; 9EDE 86ff  no reaction pending; a hit during the grapple writes a value below $80 here
        STA    <$22,X                   ; 9EE0 a78822
        CLR    <$25,X                   ; 9EE3 6f8825  no hits yet
        CLR    <$30,X                   ; 9EE6 6f8830  timer of the energy loss
        LDA    <<1,X                    ; 9EE9 a601
        CMPA   #$02                     ; 9EEB 8102
        BCC    loc_9EF5                 ; 9EED 2406
        LDA    <$45,X                   ; 9EEF a68845  keep the stick direction of the start
        STA    <$47,X                   ; 9EF2 a78847  last direction for the double tap test
loc_9EF5
        INC    <$30,X                   ; 9EF5 6c8830  every call
        LDA    <<1,X                    ; 9EF8 a601
        CMPA   #$02                     ; 9EFA 8102  enemies lose nothing
        BCC    loc_9F10                 ; 9EFC 2412
        LDA    <$30,X                   ; 9EFE a68830
        CMPA   #$08                     ; 9F01 8108  8 calls
        BCS    loc_9F10                 ; 9F03 250b
        CLR    <$30,X                   ; 9F05 6f8830  start again
        LDA    <$1F,X                   ; 9F08 a6881f
        BEQ    loc_9F10                 ; 9F0B 2703  empty already
        DEC    <$1F,X                   ; 9F0D 6a881f  1 point
loc_9F10
        LDA    <<1,X                    ; 9F10 a601
        CMPA   #$02                     ; 9F12 8102
        BCC    loc_9F3D                 ; 9F14 2427
        TST    <$1F,X                   ; 9F16 6d881f  energy left: go on
        BNE    loc_9F3D                 ; 9F19 2622
        LDA    #$04                     ; 9F1B 8604  out of energy: state 4, which leads to the death reaction
        STA    <$1B,X                   ; 9F1D a7881b
        LDA    #$00                     ; 9F20 8600  the holder is free
        STA    <$1B,Y                   ; 9F22 a7a81b
        LDA    <$16,X                   ; 9F25 a68816  clear the hold bits of both
        ANDA   #$F9                     ; 9F28 84f9
        STA    <$16,X                   ; 9F2A a78816
        LDA    <$16,Y                   ; 9F2D a6a816
        ANDA   #$F9                     ; 9F30 84f9
        STA    <$16,Y                   ; 9F32 a7a816
        LDA    #$7F                     ; 9F35 867f  both invisible for one call
        STA    <<2,X                    ; 9F37 a702
        STA    <<2,Y                    ; 9F39 a722
        BRA    loc_9F50                 ; 9F3B 2013
loc_9F3D
        LDA    <$22,X                   ; 9F3D a68822  reaction
        LBPL   loc_A1EF                 ; 9F40 102a02ab  b7 clear: X was hit while held
        LDA    <$2F,X                   ; 9F44 a6882f  step
        ANDA   #$7F                     ; 9F47 847f
        LDY    #grapple_step_tbl        ; 9F49 108e9f51
        LSLA                            ; 9F4D 48
        JMP    [A,Y]                    ; 9F4E 6eb6  the handler returns to the caller of the state
loc_9F50
        RTS                             ; 9F50 39

* Handlers by step +$2F
grapple_step_tbl
        FDB    grapple_start            ; 9F51  0: grabbed
        FDB    grapple_control          ; 9F53  1: struggle, wait for a decision
        FDB    held_break_free          ; 9F55  2: break free
        FDB    held_kick                ; 9F57  3: kick with both legs
        FDB    held_release             ; 9F59  4: released, never set

* Number of the fighter pair for the pose tables. In: X = the object that shows both, partner at +$2D. Out: B = 0-5, Y = partner.
* In state 6 and 8 X is the holder, in state $0A X is the held object
hold_pairing
        CLRB                            ; 9F5B 5f
        LDY    <$2D,X                   ; 9F5C 10ae882d  partner
        LDA    <<1,X                    ; 9F60 a601  type of X
        CMPA   #$02                     ; 9F62 8102  X is an enemy
        BCC    loc_9F7A                 ; 9F64 2414
        LDA    <<1,Y                    ; 9F66 a621  0 = X and the partner are players
        CMPA   #$02                     ; 9F68 8102
        BCS    loc_9F81                 ; 9F6A 2515
        INCB                            ; 9F6C 5c
        CMPA   #$03                     ; 9F6D 8103  1 = X player, partner type 3
        BEQ    loc_9F81                 ; 9F6F 2710
        INCB                            ; 9F71 5c
        CMPA   #$02                     ; 9F72 8102  2 = X player, partner any other type
        BNE    loc_9F81                 ; 9F74 260b
        LDB    #$05                     ; 9F76 c605  5 = X player, partner type 2; rare: the player must walk into that enemy while it is dazed
        BRA    loc_9F81                 ; 9F78 2007
loc_9F7A
        LDB    #$03                     ; 9F7A c603  3 = X is type 3
        CMPA   #$03                     ; 9F7C 8103
        BEQ    loc_9F81                 ; 9F7E 2701
        INCB                            ; 9F80 5c  4 = X is any other enemy
loc_9F81
        RTS                             ; 9F81 39

* Grapple step 0: two poses of 8 calls, then step 1. In: X held object.
grapple_start
        JSR    hold_pairing             ; 9F82 bd9f5b  B = pairing
        LDY    #held_grabbed_pose_tbl   ; 9F85 108ea27d
        LSLB                            ; 9F89 58  2 poses per pairing
        LEAY   B,Y                      ; 9F8A 31a5
        LDA    <$2F,X                   ; 9F8C a6882f  step, b7 = initialised
        BMI    loc_9FA1                 ; 9F8F 2b10
        ORA    #$80                     ; 9F91 8a80
        STA    <$2F,X                   ; 9F93 a7882f
        LDA    ,Y+                      ; 9F96 a6a0  first pose
        ORA    <<3,X                    ; 9F98 aa03
        STA    <<2,X                    ; 9F9A a702
        LDA    #$08                     ; 9F9C 8608  8 calls
        STA    <$19,X                   ; 9F9E a78819
loc_9FA1
        DEC    <$19,X                   ; 9FA1 6a8819  calls left in this pose
        BNE    loc_9FDA                 ; 9FA4 2634
        INC    <$18,X                   ; 9FA6 6c8818  next pose
        LDA    <$18,X                   ; 9FA9 a68818
        CMPA   #$02                     ; 9FAC 8102  two poses
        BCC    loc_9FBD                 ; 9FAE 240d
        LDB    A,Y                      ; 9FB0 e6a6  second pose
        ORB    <<3,X                    ; 9FB2 ea03
        STB    <<2,X                    ; 9FB4 e702
        LDB    #$08                     ; 9FB6 c608
        STB    <$19,X                   ; 9FB8 e78819
        BRA    loc_9FDA                 ; 9FBB 201d
loc_9FBD
        LDA    #$01                     ; 9FBD 8601  step 1 = struggle
        STA    <$2F,X                   ; 9FBF a7882f
        CLR    <$19,X                   ; 9FC2 6f8819  timer and pose index for the next step
        CLR    <$18,X                   ; 9FC5 6f8818
        LDY    <$2D,X                   ; 9FC8 10ae882d  holder
        LDA    <<1,Y                    ; 9FCC a621  the holder is a player: link it back to X
        CMPA   #$02                     ; 9FCE 8102
        BCC    loc_9FDA                 ; 9FD0 2408
        LDA    #$FF                     ; 9FD2 86ff  +$2F of the holder = $FF
        STA    <$2F,Y                   ; 9FD4 a7a82f
        STX    <$2D,Y                   ; 9FD7 afa82d
loc_9FDA
        RTS                             ; 9FDA 39

* Grapple step 1, continues to $A0FD: a held player breaks free with button 2 (step 2) or kicks forward with button 1 (step 3);
* a held enemy decides at $A047, only type 3 can do both. In: X held object.
grapple_control
        PSHS   U                        ; 9FDB 3440
        LDA    <<1,X                    ; 9FDD a601  type below 2 = player
        CMPA   #$02                     ; 9FDF 8102
        LBCC   loc_A047                 ; 9FE1 10240062  enemy
        LDA    <$43,X                   ; 9FE5 a68843  buttons held down
        ANDA   #$20                     ; 9FE8 8420  button 2
        BEQ    loc_A016                 ; 9FEA 272a
        LDA    #$02                     ; 9FEC 8602  step 2 = break free
        STA    <$2F,X                   ; 9FEE a7882f
        CLR    <$18,X                   ; 9FF1 6f8818  pose index
        LDA    #$05                     ; 9FF4 8605
        STA    <$1A,X                   ; 9FF6 a7881a  +$1A = 5, never read
        JSR    hold_pairing             ; 9FF9 bd9f5b  B = pairing
        LDY    #held_break_free_pose_tbl ; 9FFC 108ea287
