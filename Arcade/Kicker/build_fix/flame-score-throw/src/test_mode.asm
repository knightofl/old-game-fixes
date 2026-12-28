* test_mode - starts at $B453

* ---- test_mode_frame: IRQ handler body while main_state = 3.
* test_page = test page (table $F8E5), sub_step = step within the page (per-page tables).
* Start 1 skips to the page's exit step. Game variables are reused as scratch counters here.
test_mode_frame
        JSR    read_inputs              ; B453 bd626b
        LDA    >test_page               ; B456 b62a0d
        LSLA                            ; B459 48
        LDU    #test_page_tbl           ; B45A cef8e5
        JSR    [A,U]                    ; B45D add6
        RTS                             ; B45F 39

* ---- page 0: colour check
test_page_color
        LDU    #test_page0_step_tbl     ; B460 cef8f1
        LDB    #$02                     ; B463 c602

* ---- U = step table of the page, B = its exit step
run_test_page_step
        JSR    test_skip_on_start       ; B465 bdb729
        LDA    >sub_step                ; B468 b62a0e
        LSLA                            ; B46B 48
        JMP    [A,U]                    ; B46C 6ed6

color_page_draw
        JSR    clear_screen             ; B46E bdb7af
        LDU    #txt_colour_check        ; B471 cefc1f
        LDB    #$00                     ; B474 c600
        JSR    print_text_list          ; B476 bdb73b
        BSR    color_page_setup_sprites ; B479 8d18
        BSR    color_page_draw_blocks   ; B47B 8d48
        CLR    >test_page_timer         ; B47D 7f2a13
        INC    >sub_step                ; B480 7c2a0e
        CLRB                            ; B483 5f
        LDA    IO_DSW3                  ; B484 b60600  sprite_flip = 1 when the flip screen DIP is on
        COMA                            ; B487 43
        BITA   #$01                     ; B488 8501
        BEQ    color_page_flip_set      ; B48A 2701
        INCB                            ; B48C 5c
color_page_flip_set
        STB    >sprite_flip             ; B48D f72afa
        JMP    build_sprite_buffer      ; B490 7e8fa1

* ---- fill 24 object records from the table at $F909 (x, y, tile)
color_page_setup_sprites
        LDU    #test_colour_sprite_tbl  ; B493 cef909
        LDX    #pl_dead                 ; B496 8e3110
        LDA    #$18                     ; B499 8618
        STA    >attract_state           ; B49B b72a05
color_page_sprite_loop
        BSR    init_test_sprite         ; B49E 8d16
        LEAX   <$20,X                   ; B4A0 308820
        DEC    >attract_state           ; B4A3 7a2a05
        BNE    color_page_sprite_loop   ; B4A6 26f6
        LDA    IO_DSW3                  ; B4A8 b60600
        COMA                            ; B4AB 43
        BITA   #$01                     ; B4AC 8501
        BEQ    color_page_sprite_done   ; B4AE 2705
        LDB    #$42                     ; B4B0 c642
        STB    spr3180_x                ; B4B2 f73184
color_page_sprite_done
        RTS                             ; B4B5 39

init_test_sprite
        LDD    ,U++                     ; B4B6 ecc1
        STA    <<-$10,X                 ; B4B8 a710
        STA    <<-$0C,X                 ; B4BA a714
        STB    <<-$0A,X                 ; B4BC e716
        LDA    #$33                     ; B4BE 8633
        LDB    ,U+                      ; B4C0 e6c0
        STD    <<-8,X                   ; B4C2 ed18
        RTS                             ; B4C4 39

* ---- six 4x4 blocks of tile $FF, one per entry at $F8F7 (video address, colour)
color_page_draw_blocks
        LDU    #test_colour_block_tbl   ; B4C5 cef8f7
        LDA    #$06                     ; B4C8 8606
        STA    >attract_state           ; B4CA b72a05
color_page_block_loop
        BSR    draw_color_block         ; B4CD 8d08
        LEAU   <<3,U                    ; B4CF 3343
        DEC    >attract_state           ; B4D1 7a2a05
        BNE    color_page_block_loop    ; B4D4 26f7
        RTS                             ; B4D6 39

draw_color_block
        LDX    ,U                       ; B4D7 aec4
        LDA    #$04                     ; B4D9 8604
        STA    >state_timer             ; B4DB b72a06
color_block_row
        LDA    #$04                     ; B4DE 8604
        STA    >blink_count             ; B4E0 b72a07
        LDA    #$FF                     ; B4E3 86ff
        CLRB                            ; B4E5 5f
        ORB    <<2,U                    ; B4E6 ea42
color_block_cell
        STB    >-$400,X                 ; B4E8 e789fc00
        STA    ,X+                      ; B4EC a780
        DEC    >blink_count             ; B4EE 7a2a07
        BNE    color_block_cell         ; B4F1 26f5
        LEAX   <$1C,X                   ; B4F3 30881c
        DEC    >state_timer             ; B4F6 7a2a06
        BNE    color_block_row          ; B4F9 26e3
        RTS                             ; B4FB 39

color_page_wait
        RTS                             ; B4FC 39

color_page_leave
        CLRA                            ; B4FD 4f
        CLRB                            ; B4FE 5f
        LDX    #sprite_buffer           ; B4FF 8e30a0
color_page_clear_sprites
        STD    ,X++                     ; B502 ed81
        CMPX   #$3100                   ; B504 8c3100
        BCS    color_page_clear_sprites ; B507 25f9
        INC    >test_page               ; B509 7c2a0d
        CLR    >sub_step                ; B50C 7f2a0e
        RTS                             ; B50F 39

* ---- page 1: input test
test_page_inputs
        LDU    #test_page1_step_tbl     ; B510 cef951
        LDB    #$02                     ; B513 c602
        JMP    run_test_page_step       ; B515 7eb465

inputs_page_draw
        JSR    clear_screen             ; B518 bdb7af
        LDU    #txt_io_test_inputs      ; B51B cef9e5
        LDB    #$00                     ; B51E c600
        JSR    print_text_list          ; B520 bdb73b
        INC    >sub_step                ; B523 7c2a0e
        RTS                             ; B526 39

* ---- write 0/1 beside each switch name: P1, P2, then system inputs
inputs_page_show
        LDX    #vram_3E25               ; B527 8e3e25
        LDA    >in_p1                   ; B52A b62a31
        LDB    #$06                     ; B52D c606
        BSR    show_switch_bits         ; B52F 8d1c
        LDX    #vram_3C85               ; B531 8e3c85
        LDA    >in_p2                   ; B534 b62a32
        LDB    #$06                     ; B537 c606
        BSR    show_switch_bits         ; B539 8d12
        LDX    #vram_3D74               ; B53B 8e3d74
        LDA    >in_system               ; B53E b62a30
        LDB    #$05                     ; B541 c605
        BSR    show_switch_bits         ; B543 8d08
        RTS                             ; B545 39

test_next_page
        INC    >test_page               ; B546 7c2a0d
        CLR    >sub_step                ; B549 7f2a0e
        RTS                             ; B54C 39

* ---- A = switch bits, B = count, X = video address
show_switch_bits
        STB    >attract_state           ; B54D f72a05
show_switch_bit_loop
        LDB    #$01                     ; B550 c601
        LSRA                            ; B552 44
        BCS    show_switch_bit_store    ; B553 2502
        LDB    #$00                     ; B555 c600
show_switch_bit_store
        STB    ,X                       ; B557 e784
        LEAX   <<2,X                    ; B559 3002
        DEC    >attract_state           ; B55B 7a2a05
        BNE    show_switch_bit_loop     ; B55E 26f0
        RTS                             ; B560 39

* ---- page 2: coin counter 1 test
test_page_coin_counter1
        LDU    #test_page2_step_tbl     ; B561 cef957
        LDB    #$03                     ; B564 c603
        JMP    run_test_page_step       ; B566 7eb465

* ---- page 3: coin counter 2 test
test_page_coin_counter2
        LDU    #test_page3_step_tbl     ; B569 cef95f
        LDB    #$03                     ; B56C c603
        JMP    run_test_page_step       ; B56E 7eb465

counter1_page_draw
        JSR    clear_screen             ; B571 bdb7af
        LDU    #txt_io_test_coin1       ; B574 cef98f
counter_page_print
        LDB    #$00                     ; B577 c600
        JSR    print_text_list          ; B579 bdb73b
        LDD    #$0800                   ; B57C cc0800  8 pulses
        STD    >attract_state           ; B57F fd2a05
        INC    >sub_step                ; B582 7c2a0e
        RTS                             ; B585 39

counter2_page_draw
        JSR    clear_screen             ; B586 bdb7af
        LDU    #txt_io_test_coin2       ; B589 cef9ba
        BRA    counter_page_print       ; B58C 20e9

counter1_pulse
        LDA    #$01                     ; B58E 8601
        LDA    >ctrl_shadow             ; B590 b62a1a
        LDB    >state_timer             ; B593 f62a06
        BEQ    counter1_pulse_on        ; B596 2708
        CMPB   #$20                     ; B598 c120
        BNE    counter1_pulse_count     ; B59A 260b
        ANDA   #$F7                     ; B59C 84f7  coin counter 1 = bit 3 of the control latch
        BRA    counter1_pulse_write     ; B59E 2002
counter1_pulse_on
        ORA    #$08                     ; B5A0 8a08
counter1_pulse_write
        STA    >ctrl_shadow             ; B5A2 b72a1a
        STA    <test_ctrl_copy          ; B5A5 9700  with DP = $2A this writes test_ctrl_copy, not the $0000 latch (the IRQ exit writes ctrl_shadow)
counter1_pulse_count
        INC    >state_timer             ; B5A7 7c2a06
        LDA    >state_timer             ; B5AA b62a06
        ANDA   #$3F                     ; B5AD 843f
        BNE    counter1_pulse_end       ; B5AF 2610
        CLR    >state_timer             ; B5B1 7f2a06
        DEC    >attract_state           ; B5B4 7a2a05
        BNE    counter1_pulse_end       ; B5B7 2608
        LDA    #$40                     ; B5B9 8640
        STA    >task_wr                 ; B5BB b72a12
        INC    >sub_step                ; B5BE 7c2a0e
counter1_pulse_end
        RTS                             ; B5C1 39

counter_page_pause
        DEC    >task_wr                 ; B5C2 7a2a12
        BNE    counter_page_pause_end   ; B5C5 2606
        INC    >sub_step                ; B5C7 7c2a0e
        CLR    >task_wr                 ; B5CA 7f2a12
counter_page_pause_end
        RTS                             ; B5CD 39

counter_page_leave
        INC    >test_page               ; B5CE 7c2a0d
        CLR    >sub_step                ; B5D1 7f2a0e
        CLR    >task_wr                 ; B5D4 7f2a12
        RTS                             ; B5D7 39

counter2_pulse
        LDA    >ctrl_shadow             ; B5D8 b62a1a
        LDB    >state_timer             ; B5DB f62a06
        BEQ    counter2_pulse_on        ; B5DE 2708
        CMPB   #$20                     ; B5E0 c120
        BNE    counter2_pulse_count     ; B5E2 260b
        ANDA   #$EF                     ; B5E4 84ef  coin counter 2 = bit 4
        BRA    counter2_pulse_write     ; B5E6 2002
counter2_pulse_on
        ORA    #$10                     ; B5E8 8a10
counter2_pulse_write
        STA    >ctrl_shadow             ; B5EA b72a1a
        STA    <test_ctrl_copy          ; B5ED 9700
counter2_pulse_count
        INC    >state_timer             ; B5EF 7c2a06
        LDA    >state_timer             ; B5F2 b62a06
        ANDA   #$3F                     ; B5F5 843f
        BNE    counter2_pulse_end       ; B5F7 2610
        CLR    >state_timer             ; B5F9 7f2a06
        DEC    >attract_state           ; B5FC 7a2a05
        BNE    counter2_pulse_end       ; B5FF 2608
        LDA    #$40                     ; B601 8640
        STA    >task_wr                 ; B603 b72a12
        INC    >sub_step                ; B606 7c2a0e
counter2_pulse_end
        RTS                             ; B609 39

* ---- page 4: DIP switch display
test_page_dipsw
        LDU    #test_page4_step_tbl     ; B60A cef967
        LDB    #$02                     ; B60D c602
        JMP    run_test_page_step       ; B60F 7eb465

dipsw_page_draw
        JSR    clear_screen             ; B612 bdb7af
        LDB    #$00                     ; B615 c600
        LDU    #txt_dipsw_labels        ; B617 cefaaa
        JSR    print_text_list          ; B61A bdb73b
        INC    >sub_step                ; B61D 7c2a0e
        RTS                             ; B620 39

dipsw_page_show
        BSR    show_coinage             ; B621 8d0d
        BSR    show_dsw2_settings       ; B623 8d63
        RTS                             ; B625 39

dipsw_page_leave
        INC    >test_page               ; B626 7c2a0d
        CLR    >sub_step                ; B629 7f2a0e
        CLR    >task_wr                 ; B62C 7f2a12
        RTS                             ; B62F 39

* ---- coin A / coin B settings from DSW1; (coins, credits) pairs at $BA5B / $BA7B
show_coinage
        LDA    IO_DSW1                  ; B630 b60703
        COMA                            ; B633 43
        ANDA   #$0F                     ; B634 840f
        LSLA                            ; B636 48
        LDU    #coinage_a_tbl           ; B637 ceba5b
        LDD    A,U                      ; B63A ecc6
        TSTB                            ; B63C 5d  credits $FF = free play
        BMI    show_free_play           ; B63D 2b39
        LDX    #vram_3E86               ; B63F 8e3e86
        BSR    show_coin_ratio          ; B642 8d13
        LDA    IO_DSW1                  ; B644 b60703
        COMA                            ; B647 43
        ANDA   #$F0                     ; B648 84f0
        LSRA                            ; B64A 44
        LSRA                            ; B64B 44
        LSRA                            ; B64C 44
        LDU    #coinage_b_tbl           ; B64D ceba7b
        LDD    A,U                      ; B650 ecc6
        BMI    show_coin2_invalid       ; B652 2b2c  coins $FF = coin B invalid
        LDX    #vram_3E88               ; B654 8e3e88

show_coin_ratio
        STA    ,X                       ; B657 a784
        LDA    #$00                     ; B659 8600
        STA    >-$400,X                 ; B65B a789fc00
        LEAX   >-$120,X                 ; B65F 3089fee0
        STB    ,X                       ; B663 e784
        STA    >-$400,X                 ; B665 a789fc00
        LDU    #txt_coin1_setting       ; B669 cefb72
        LDB    #$00                     ; B66C c600
        JSR    print_text_list          ; B66E bdb73b
        LDU    #txt_coin2_setting       ; B671 cefb90
        JSR    print_text_list          ; B674 bdb73b
        RTS                             ; B677 39
show_free_play
        LDU    #txt_free_play           ; B678 cefb24
        LDB    #$00                     ; B67B c600
        JMP    print_text_list          ; B67D 7eb73b
show_coin2_invalid
        LDU    #txt_coin2_invalid       ; B680 cefb58
        LDB    #$00                     ; B683 c600
        JMP    print_text_list          ; B685 7eb73b

* ---- difficulty, lives, cabinet, demo sound and bonus score from DSW2
show_dsw2_settings
        LDA    IO_DSW2                  ; B688 b60500
        COMA                            ; B68B 43
        STA    >intro_timer             ; B68C b72a09
        ANDA   #$60                     ; B68F 8460  difficulty
        LSRA                            ; B691 44
        LSRA                            ; B692 44
        LSRA                            ; B693 44
        LSRA                            ; B694 44
        LSRA                            ; B695 44
        LDU    #txt_difficulty          ; B696 cefbd5
        LDB    #$0F                     ; B699 c60f
        MUL                             ; B69B 3d
        LEAU   B,U                      ; B69C 33c5
        LDB    #$00                     ; B69E c600
        JSR    print_text_list          ; B6A0 bdb73b
        LDA    >intro_timer             ; B6A3 b62a09  lives
        ANDA   #$03                     ; B6A6 8403
        LDU    #dsw_lives_tbl           ; B6A8 ceba3b
        LDA    A,U                      ; B6AB a6c6
        LDX    #vram_3DB6               ; B6AD 8e3db6
        STA    ,X                       ; B6B0 a784
        LDA    #$00                     ; B6B2 8600
        STA    >-$400,X                 ; B6B4 a789fc00
        LDA    >intro_timer             ; B6B8 b62a09
        LDU    #txt_cabinet_table       ; B6BB cefb0e
        BITA   #$04                     ; B6BE 8504  cabinet type
        BEQ    show_cabinet_text        ; B6C0 2703
        LDU    #txt_cabinet_upright     ; B6C2 cefb19
show_cabinet_text
        LDB    #$00                     ; B6C5 c600
        JSR    print_text_list          ; B6C7 bdb73b
        LDU    #txt_demo_sound_off      ; B6CA cefbb4
        LDA    >intro_timer             ; B6CD b62a09
        BITA   #$80                     ; B6D0 8580  demo sounds
        BEQ    show_demo_sound_text     ; B6D2 2703
        LDU    #txt_demo_sound_on       ; B6D4 cefbae
show_demo_sound_text
        LDB    #$00                     ; B6D7 c600
        JSR    print_text_list          ; B6D9 bdb73b
        LDA    >intro_timer             ; B6DC b62a09
        ANDA   #$18                     ; B6DF 8418  bonus setting, 7 byte records at $F96D
        LSRA                            ; B6E1 44
        LSRA                            ; B6E2 44
        LSRA                            ; B6E3 44
        LDB    #$07                     ; B6E4 c607
        MUL                             ; B6E6 3d
        LDU    #bonus_setting_tbl       ; B6E7 cef96d
        LEAU   B,U                      ; B6EA 33c5
        LEAY   <<1,U                    ; B6EC 3141
        LDX    #vram_3DAE               ; B6EE 8e3dae
        BSR    draw_3_digits            ; B6F1 8d17
        TST    ,U                       ; B6F3 6dc4
        BEQ    show_bonus_no_repeat     ; B6F5 270c
        LDX    #vram_3DB2               ; B6F7 8e3db2
        BSR    draw_3_digits            ; B6FA 8d0e
        LDU    #txt_every_points        ; B6FC cefbba
        LDB    #$00                     ; B6FF c600
        BRA    print_text_list          ; B701 2038
show_bonus_no_repeat
        LDB    #$15                     ; B703 c615
        LDX    #vram_3ED2               ; B705 8e3ed2
        BRA    blank_cells              ; B708 2014

draw_3_digits
        LDB    #$03                     ; B70A c603
draw_3_digits_loop
        LDA    ,Y+                      ; B70C a6a0
        STA    ,X                       ; B70E a784
        LDA    #$00                     ; B710 8600
        STA    >-$400,X                 ; B712 a789fc00
        LEAX   <-$20,X                  ; B716 3088e0
        CLRA                            ; B719 4f
        DECB                            ; B71A 5a
        BNE    draw_3_digits_loop       ; B71B 26ef
        RTS                             ; B71D 39
blank_cells
        LDA    #$10                     ; B71E 8610
blank_cells_loop
        STA    ,X                       ; B720 a784
        LEAX   <-$20,X                  ; B722 3088e0
        DECB                            ; B725 5a
        BNE    blank_cells_loop         ; B726 26f8
        RTS                             ; B728 39

* ---- on a new press of start 1: step = B and return to the caller's caller
test_skip_on_start
        LDA    >in_system_old           ; B729 b62a33
        EORA   #$08                     ; B72C 8808
        ANDA   >in_system               ; B72E b42a30
        ANDA   #$08                     ; B731 8408
        BNE    test_skip_taken          ; B733 2601
        RTS                             ; B735 39
test_skip_taken
        STB    >sub_step                ; B736 f72a0e
        PULS   X,PC                     ; B739 3590

* ---- entries at U: video address, chars (code = byte - $30), '/' = next entry, '?' = end.
* B = colour. Text advances by -$20 per character (rotated screen).
print_text_list
        LDX    ,U++                     ; B73B aec1
print_text_char
        LDA    ,U+                      ; B73D a6c0
        CMPA   #$2F                     ; B73F 812f
        BEQ    print_text_list          ; B741 27f8
        CMPA   #$3F                     ; B743 813f
        BEQ    print_text_end           ; B745 270d
        SUBA   #$30                     ; B747 8030
        STA    ,X                       ; B749 a784
        STB    >-$400,X                 ; B74B e789fc00
        LEAX   <-$20,X                  ; B74F 3088e0
        BRA    print_text_char          ; B752 20e9
print_text_end
        RTS                             ; B754 39

* ---- page 5: sound check, plays every request stub in turn
test_page_sound
        LDU    #test_page5_step_tbl     ; B755 cef989
        LDB    #$02                     ; B758 c602
        JMP    run_test_page_step       ; B75A 7eb465

sound_page_draw
        JSR    clear_screen             ; B75D bdb7af
        LDU    #txt_sound_check         ; B760 cefc11
        LDB    #$00                     ; B763 c600
        JSR    print_text_list          ; B765 bdb73b
        LDU    #snd_sfx_05              ; B768 ceaec3  first stub
        STU    >sound_test_ptr          ; B76B ff2a10
        LDA    #$10                     ; B76E 8610
        STA    >test_page_timer         ; B770 b72a13
        INC    >sub_step                ; B773 7c2a0e
        RTS                             ; B776 39

sound_page_play_next
        DEC    >test_page_timer         ; B777 7a2a13
        BNE    sound_page_end           ; B77A 2625
        JSR    snd_stop_all             ; B77C bdaebd
        JSR    [sound_test_ptr]         ; B77F ad9f2a10
        LDU    >sound_test_ptr          ; B783 fe2a10
        LEAU   <<6,U                    ; B786 3346  stubs are 6 bytes apart
        CMPU   #snd_music_01_tempo6     ; B788 1183af9b
        BLS    sound_page_store_next    ; B78C 2303
        INC    >sub_step                ; B78E 7c2a0e
sound_page_store_next
        STU    >sound_test_ptr          ; B791 ff2a10
        LDA    #$60                     ; B794 8660  both branches load $60 frames
        CMPU   #snd_music_09            ; B796 1183af47
        BCS    sound_page_set_delay     ; B79A 2502
        LDA    #$60                     ; B79C 8660
sound_page_set_delay
        STA    >test_page_timer         ; B79E b72a13
sound_page_end
        RTS                             ; B7A1 39

test_restart_pages
        JSR    snd_stop_all             ; B7A2 bdaebd
        LDD    #$0000                   ; B7A5 cc0000
        STD    >test_page               ; B7A8 fd2a0d
        STD    >task_wr                 ; B7AB fd2a12
        RTS                             ; B7AE 39

* ---- fill video RAM with blank tile $10 and colour RAM with 0, reset column scroll
clear_screen
        LDA    #$01                     ; B7AF 8601
        LDB    <test_ctrl_copy          ; B7B1 d600  test_ctrl_copy (not the I/O latch): see the note at $B5A5
        ANDB   #$01                     ; B7B3 c401
        BNE    clear_screen_fill        ; B7B5 2602
        EORA   #$01                     ; B7B7 8801
clear_screen_fill
        STA    <test_ctrl_copy          ; B7B9 9700
        LDA    #$FF                     ; B7BB 86ff
        STA    IO_SCROLL                ; B7BD b72000
        LDU    #$1010                   ; B7C0 ce1010
        LDX    #VIDEORAM                ; B7C3 8e3c00
clear_screen_tiles
        STU    ,X++                     ; B7C6 ef81
        CMPX   #$4000                   ; B7C8 8c4000
        BCS    clear_screen_tiles       ; B7CB 25f9
        STA    IO_WATCHDOG              ; B7CD b70100
        LDX    #COLORRAM                ; B7D0 8e3800
        LDU    #$0000                   ; B7D3 ce0000
clear_screen_colors
        STU    ,X++                     ; B7D6 ef81
        CMPX   #$3C00                   ; B7D8 8c3c00
        BCS    clear_screen_colors      ; B7DB 25f9
        STA    IO_WATCHDOG              ; B7DD b70100
        RTS                             ; B7E0 39
