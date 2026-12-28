* attract - starts at $6335

* ---- main_state 0: reset scroll and state variables, go to attract
state_init
        BSR    update_flip_screen       ; 6335 8d15
        LDD    #$38FF                   ; 6337 cc38ff
        STA    <camera_x_lo             ; 633A 97d1
        STB    <scroll_y                ; 633C d7d4
        STB    IO_SCROLL                ; 633E f72000
        CLR    <sub_state               ; 6341 0f08
        CLR    <sub_phase               ; 6343 0f0b
        CLR    <sub_step                ; 6345 0f0e
        CLR    <game_active             ; 6347 0f1e
        INC    <main_state              ; 6349 0c02
        RTS                             ; 634B 39

* ---- Unflipped screen, then apply the flip-screen DIP
update_flip_screen
        LDB    <ctrl_shadow             ; 634C d61a
        ANDB   #$FE                     ; 634E c4fe

* ---- B = control value: toggle flip bit if DSW3 bit 0, write IO_CTRL
apply_flip_dip
        LDA    <dsw3                    ; 6350 962f
        ANDA   #$01                     ; 6352 8401
        BEQ    loc_6358                 ; 6354 2702
        EORB   #$01                     ; 6356 c801
loc_6358
        STB    <ctrl_shadow             ; 6358 d71a
        STB    >IO_CTRL                 ; 635A f70000
        RTS                             ; 635D 39

* ---- main_state 1: run the attract sequence and accept the start buttons
state_attract
        LDA    <attract_state           ; 635E 9605
        LSLA                            ; 6360 48
        LDX    #attract_state_tbl       ; 6361 8ebb03  attract_state table: init, title, demo, ranking
        JSR    [A,X]                    ; 6364 ad96
        LDB    <credits                 ; 6366 d621  need a credit or free play
        ORB    <free_play               ; 6368 da41
        BEQ    loc_63B0                 ; 636A 2744
        LDA    <in_system               ; 636C 9630
        BITA   #$08                     ; 636E 8508
        BEQ    loc_6381                 ; 6370 270f
        LDD    #$0000                   ; 6372 cc0000
        TST    <free_play               ; 6375 0d41
        BNE    loc_6396                 ; 6377 261d
        TST    <credits                 ; 6379 0d21
        BEQ    loc_63B0                 ; 637B 2733
        DEC    <credits                 ; 637D 0a21
        BRA    loc_6396                 ; 637F 2015
loc_6381
        BITA   #$10                     ; 6381 8510  start 2 needs two credits
        BEQ    loc_63B0                 ; 6383 272b
        TST    <free_play               ; 6385 0d41
        BNE    loc_6393                 ; 6387 260a
        LDA    <credits                 ; 6389 9621
        CMPA   #$02                     ; 638B 8102
        BCS    loc_63B0                 ; 638D 2521
        SUBA   #$02                     ; 638F 8002
        STA    <credits                 ; 6391 9721
loc_6393
        LDD    #$0001                   ; 6393 cc0001
loc_6396
        STD    <cur_player              ; 6396 dd1c  cur_player = 0, two_player_game = 0 or 1
        LDA    #$01                     ; 6398 8601
        STA    <game_active             ; 639A 971e
        LDD    #$0501                   ; 639C cc0501  task 5: reset the two players' scores
        JSR    post_task                ; 639F bd65f2
        INCB                            ; 63A2 5c
        JSR    post_task                ; 63A3 bd65f2
        CLR    <attract_state           ; 63A6 0f05
        CLR    <sub_state               ; 63A8 0f08
        CLR    <sub_phase               ; 63AA 0f0b
        CLR    <sub_step                ; 63AC 0f0e
        INC    <main_state              ; 63AE 0c02  main_state 2: game
loc_63B0
        LDA    <credits                 ; 63B0 9621
        STA    <credits_prev            ; 63B2 9722
        RTS                             ; 63B4 39

* ---- attract_state 0
attract_init
        LDA    #$05                     ; 63B5 8605
        STA    IO_PALBANK               ; 63B7 b71800
        INC    <attract_state           ; 63BA 0c05
        RTS                             ; 63BC 39

* ---- attract_state 1: title and credit screens, stepped by sub_state
attract_title
        LBSR   refresh_credits_on_change ; 63BD 170122
        LDA    <credits                 ; 63C0 9621
        DECA                            ; 63C2 4a
        ORA    <free_play               ; 63C3 9a41
        BNE    loc_63D9                 ; 63C5 2612  special case only when the credit count is exactly 1 and not free play
        LDA    <credits_prev            ; 63C7 9622
        CMPA   <credits                 ; 63C9 9121
        LBCC   loc_63D9                 ; 63CB 1024000a
        CLR    <state_timer             ; 63CF 0f06
        LDA    <sub_state               ; 63D1 9608
        CMPA   #$04                     ; 63D3 8104  a first coin restarts the title sequence unless already on the start prompt
        LBNE   restart_title            ; 63D5 10260120
loc_63D9
        LDA    <sub_state               ; 63D9 9608
        LSLA                            ; 63DB 48
        LDY    #title_step_tbl          ; 63DC 108ebb0b
        JSR    [A,Y]                    ; 63E0 adb6
        JMP    update_sprites           ; 63E2 7e65af

title_clear_screen
        TST    <screen_busy             ; 63E5 0d6a
        BNE    loc_63FB                 ; 63E7 2612
        JSR    update_flip_screen       ; 63E9 bd634c
        JSR    clear_work_ram           ; 63EC bd6c0c
        LDA    #$01                     ; 63EF 8601
        STA    <screen_busy             ; 63F1 976a
        LDD    #$0000                   ; 63F3 cc0000
        JSR    post_task                ; 63F6 bd65f2
        INC    <sub_state               ; 63F9 0c08
loc_63FB
        RTS                             ; 63FB 39

title_draw_logo
        TST    <screen_busy             ; 63FC 0d6a
        BNE    loc_6416                 ; 63FE 2616
        LDA    #$05                     ; 6400 8605
        STA    IO_PALBANK               ; 6402 b71800
        LDX    #title_task_list         ; 6405 8ebc2d  task list: digit colour, bonus info, logo and copyright text, credits
        JSR    post_task_list           ; 6408 bd6605
        JSR    draw_title_logo          ; 640B bd642b
        LDA    <credits                 ; 640E 9621
        ORA    <free_play               ; 6410 9a41
        BNE    loc_6417                 ; 6412 2603  with credit go straight to the start prompt (sub_state 4)
        INC    <sub_state               ; 6414 0c08
loc_6416
        RTS                             ; 6416 39
loc_6417
        LDA    #$04                     ; 6417 8604
        STA    <sub_state               ; 6419 9708
        RTS                             ; 641B 39

* ---- Unreferenced: blank 28 cells from $3FA0
clear_row_unused
        LDU    #vram_3FA0               ; 641C ce3fa0
        LDD    #$1C10                   ; 641F cc1c10
loc_6422
        STB    ,U                       ; 6422 e7c4
        LEAU   <-$20,U                  ; 6424 33c8e0
        DECA                            ; 6427 4a
        BNE    loc_6422                 ; 6428 26f8
        RTS                             ; 642A 39

* ---- Draw the title logo: 5 rows of 28 tiles with per-cell attributes
draw_title_logo
        LDU    #title_logo_tiles        ; 642B cebb15
        LDY    #title_logo_attrs        ; 642E 108ebba1
        LDX    #vram_3FA4               ; 6432 8e3fa4
        LDA    #$05                     ; 6435 8605
        STA    <tmp_50                  ; 6437 9750
loc_6439
        LDB    #$1C                     ; 6439 c61c
loc_643B
        LDA    ,Y+                      ; 643B a6a0
        STA    >-$400,X                 ; 643D a789fc00
        LDA    ,U+                      ; 6441 a6c0
        STA    ,X                       ; 6443 a784
        LEAX   <-$20,X                  ; 6445 3088e0
        DECB                            ; 6448 5a
        BNE    loc_643B                 ; 6449 26f0
        LEAX   >$381,X                  ; 644B 30890381  back to the start of the next row
        DEC    <tmp_50                  ; 644F 0a50
        BNE    loc_6439                 ; 6451 26e6
        RTS                             ; 6453 39

title_prompt_coin
        LDD    #$0106                   ; 6454 cc0106  task 1 string 6: "PLEASE DEPOSIT COIN"
        JSR    post_task                ; 6457 bd65f2
        LDA    #$80                     ; 645A 8680
        STA    <state_timer             ; 645C 9706
        INC    <sub_state               ; 645E 0c08
        RTS                             ; 6460 39

* ---- Wait on the title; a hidden input combination entered twice prints a Konami ownership message
* Confirmed at runtime: on the title screen with P1 up + P2 down held, the second press of start 1 prints
* "THIS SOFTWARE IS / AN ORIGINAL PRODUCT / OF KONAMI".
title_wait_check_secret
        LDA    <in_system_old           ; 6461 9633
        COMA                            ; 6463 43
        ANDA   <in_system               ; 6464 9430
        CMPA   #$08                     ; 6466 8108  start 1 newly pressed
        BNE    loc_6492                 ; 6468 2628
        LDA    <in_p1                   ; 646A 9631
        CMPA   #$04                     ; 646C 8104  player 1 holds up
        BNE    loc_6492                 ; 646E 2622
        LDA    <in_p2                   ; 6470 9632
        CMPA   #$08                     ; 6472 8108  player 2 holds down
        BNE    loc_6492                 ; 6474 261c
        INC    secret_combo_count       ; 6476 7c3033
        LDA    secret_combo_count       ; 6479 b63033
        CMPA   #$02                     ; 647C 8102
        BNE    loc_6492                 ; 647E 2612
        LDU    #msg_this_software       ; 6480 ce66cb
        JSR    print_hidden_message     ; 6483 bd66b3
        LDU    #msg_original_product    ; 6486 ce66de
        JSR    print_hidden_message     ; 6489 bd66b3
        LDU    #msg_of_konami           ; 648C ce66f4
        JSR    print_hidden_message     ; 648F bd66b3
loc_6492
        DEC    <state_timer             ; 6492 0a06  timeout: go on to the demo
        BNE    loc_649A                 ; 6494 2604
        INC    <attract_state           ; 6496 0c05
        CLR    <sub_state               ; 6498 0f08
loc_649A
        LDA    <state_timer             ; 649A 9606
        CMPA   #$38                     ; 649C 8138  compare result is unused (branch target is the next instruction)
        BCS    loc_64A0                 ; 649E 2500
loc_64A0
        RTS                             ; 64A0 39

* ---- Credit screen: blink "PRESS START" and the player-count prompt until the timer expires
title_press_start
        DEC    <state_timer             ; 64A1 0a06
        BEQ    loc_64D9                 ; 64A3 2734
        LDD    #$0200                   ; 64A5 cc0200
        JSR    post_task                ; 64A8 bd65f2
        LDD    #$0103                   ; 64AB cc0103  string 3: "PRESS START"
        JSR    post_task                ; 64AE bd65f2
        LDA    <blink_count             ; 64B1 9607
        INC    <blink_count             ; 64B3 0c07
        ANDA   #$3F                     ; 64B5 843f
        BEQ    loc_64C4                 ; 64B7 270b
        CMPA   #$28                     ; 64B9 8128
        BNE    loc_64C3                 ; 64BB 2606
        LDD    #$0185                   ; 64BD cc0185  erase string 5
        JSR    post_task                ; 64C0 bd65f2
loc_64C3
        RTS                             ; 64C3 39
loc_64C4
        LDA    <credits                 ; 64C4 9621
        DECA                            ; 64C6 4a
        ORA    <free_play               ; 64C7 9a41
        BNE    loc_64D2                 ; 64C9 2607
        LDD    #$0104                   ; 64CB cc0104  string 4: "ONE PLAYER ONLY"
        JSR    post_task                ; 64CE bd65f2
        RTS                             ; 64D1 39
loc_64D2
        LDD    #$0105                   ; 64D2 cc0105  string 5: "ONE OR TWO PLAYERS"
        JSR    post_task                ; 64D5 bd65f2
        RTS                             ; 64D8 39
loc_64D9
        INC    <attract_state           ; 64D9 0c05
        CLR    <sub_state               ; 64DB 0f08
        CLR    <state_timer             ; 64DD 0f06
        CLR    <blink_count             ; 64DF 0f07
        RTS                             ; 64E1 39

* ---- If the credit count changed, restart the timer and redraw the credit line
refresh_credits_on_change
        LDA    <credits                 ; 64E2 9621
        CMPA   <credits_prev            ; 64E4 9122
        BEQ    loc_64F8                 ; 64E6 2710
        LDA    #$F0                     ; 64E8 86f0
        STA    <state_timer             ; 64EA 9706
        LDD    #$0300                   ; 64EC cc0300
        JSR    post_task                ; 64EF bd65f2
        LDD    #$0A00                   ; 64F2 cc0a00
        JMP    post_task                ; 64F5 7e65f2
loc_64F8
        RTS                             ; 64F8 39
restart_title
        CLR    <blink_count             ; 64F9 0f07
        CLR    <sub_state               ; 64FB 0f08
        CLR    <sub_phase               ; 64FD 0f0b
        CLR    <sub_step                ; 64FF 0f0e
        LDA    #$01                     ; 6501 8601
        STA    <attract_state           ; 6503 9705
        LDA    #$FF                     ; 6505 86ff
        STA    <state_timer             ; 6507 9706
        RTS                             ; 6509 39

* ---- attract_state 2: self-playing demo using the game handlers; a new coin returns to the title
attract_demo
        LDA    <credits_prev            ; 650A 9622
        CMPA   <credits                 ; 650C 9121
        BCS    restart_title            ; 650E 25e9
        LDA    <sub_state               ; 6510 9608
        LSLA                            ; 6512 48
        LDY    #demo_step_tbl           ; 6513 108ebc3c
        JMP    [A,Y]                    ; 6517 6eb6

demo_clear_screen
        TST    <screen_busy             ; 6519 0d6a
        BNE    loc_652E                 ; 651B 2611
        INC    <sub_state               ; 651D 0c08
        JSR    clear_work_ram           ; 651F bd6c0c
        CLR    <stage_phase             ; 6522 0f9a
        CLR    <boss_round              ; 6524 0f98
        INC    <screen_busy             ; 6526 0c6a
        LDD    #$0000                   ; 6528 cc0000
        JMP    post_task                ; 652B 7e65f2
loc_652E
        RTS                             ; 652E 39

* ---- Set up demo variables and point the input player at the recorded script
demo_setup
        TST    <screen_busy             ; 652F 0d6a
        BNE    loc_658E                 ; 6531 265b
        LDX    #demo_input_tbl          ; 6533 8ebc4c
        STX    <demo_input_ptr          ; 6536 9f3b
        JSR    update_flip_screen       ; 6538 bd634c
        LDD    #$0000                   ; 653B cc0000
        STA    <two_player_game         ; 653E 971d
        STA    <cur_player              ; 6540 971c
        STD    <stage_in_loop           ; 6542 dd79
        STA    <stage_x2                ; 6544 97b9
        STD    <difficulty_level        ; 6546 dd7b
        LDD    #$0038                   ; 6548 cc0038
        STD    <camera_x                ; 654B ddd0
        LDD    #$80FF                   ; 654D cc80ff  camera target $80, scroll register $FF
        STA    <camera_target_x         ; 6550 97d2
        STB    IO_SCROLL                ; 6552 f72000
        STB    <scroll_y                ; 6555 d7d4
        LDX    #hit_dir_unused          ; 6557 8e2a88
        LDD    #$0009                   ; 655A cc0009
loc_655D
        STA    ,X+                      ; 655D a780
        DECB                            ; 655F 5a
        BNE    loc_655D                 ; 6560 26fb
        LDA    #$01                     ; 6562 8601
        STA    <demo_input_timer        ; 6564 973a
        LDA    <start_lives             ; 6566 9640
        STA    <lives                   ; 6568 9778
        LDD    #$0B00                   ; 656A cc0b00
        JSR    post_task                ; 656D bd65f2
        LDX    #stage_timer             ; 6570 8e2a85
        LDD    #$0020                   ; 6573 cc0020
loc_6576
        STA    ,X+                      ; 6576 a780
        DECB                            ; 6578 5a
        BNE    loc_6576                 ; 6579 26fb
        LDA    #$01                     ; 657B 8601
        STA    <stage_phase             ; 657D 979a
        STA    <boss_round              ; 657F 9798
        LDA    #$15                     ; 6581 8615
        STA    <enemies_left            ; 6583 9787
        LDD    #$0101                   ; 6585 cc0101  enter the stage intro at its wait phase with a 1-frame timer
        STA    <sub_phase               ; 6588 970b
        STB    <state_timer             ; 658A d706
        INC    <sub_state               ; 658C 0c08
loc_658E
        RTS                             ; 658E 39

demo_end
        CLR    <round_end_flag          ; 658F 0fc2
        CLR    <stage_phase             ; 6591 0f9a
        CLR    <boss_round              ; 6593 0f98
        INC    <attract_state           ; 6595 0c05
        CLR    <sub_state               ; 6597 0f08
        CLR    <sub_phase               ; 6599 0f0b
        CLR    <sub_step                ; 659B 0f0e
        RTS                             ; 659D 39

* ---- attract_state 3: show the score ranking, then loop back to attract_state 0
attract_ranking
        LDA    <credits_prev            ; 659E 9622
        CMPA   <credits                 ; 65A0 9121
        LBCS   restart_title            ; 65A2 1025ff53
        LDA    <sub_state               ; 65A6 9608
        LDY    #ranking_step_tbl        ; 65A8 108ebd66
        LSLA                            ; 65AC 48
        JSR    [A,Y]                    ; 65AD adb6
update_sprites
        JSR    get_sprite_flip          ; 65AF bd8f92  sprite list build (routines at $8F92 / $8FA1)
        JMP    build_sprite_buffer      ; 65B2 7e8fa1

ranking_clear_screen
        TST    <screen_busy             ; 65B5 0d6a
        BNE    loc_65C5                 ; 65B7 260c
        LDA    #$01                     ; 65B9 8601
        STA    <screen_busy             ; 65BB 976a
        LDD    #$0000                   ; 65BD cc0000
        JSR    post_task                ; 65C0 bd65f2
        INC    <sub_state               ; 65C3 0c08
loc_65C5
        RTS                             ; 65C5 39

ranking_draw
        TST    <screen_busy             ; 65C6 0d6a
        BNE    loc_65DB                 ; 65C8 2611
        LDA    #$05                     ; 65CA 8605
        STA    IO_PALBANK               ; 65CC b71800
        LDX    #ranking_task_list       ; 65CF 8ebd6c
        JSR    post_task_list           ; 65D2 bd6605
        LDA    #$C0                     ; 65D5 86c0
        STA    <state_timer             ; 65D7 9706
        INC    <sub_state               ; 65D9 0c08
loc_65DB
        RTS                             ; 65DB 39

ranking_wait
        DEC    <state_timer             ; 65DC 0a06
        BNE    loc_65E9                 ; 65DE 2609
        JSR    clear_work_ram           ; 65E0 bd6c0c
        CLR    <sub_state               ; 65E3 0f08
        CLR    <sub_phase               ; 65E5 0f0b
        CLR    <attract_state           ; 65E7 0f05
loc_65E9
        RTS                             ; 65E9 39

* ---- main_state 2: dispatch on sub_state 0..7 (setup, player change, intro, round init, play, clear, death, game over)
state_game
        LDA    <sub_state               ; 65EA 9608
        LSLA                            ; 65EC 48
        LDX    #game_step_tbl           ; 65ED 8ebd79  the table at $BD79 has 8 entries; the last one is $6C1A
        JMP    [A,X]                    ; 65F0 6e96
