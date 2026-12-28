* sprites_timers - starts at $8F92

* ---- get_sprite_flip: sprite_flip = cocktail_flag AND cur_player, inverted if DSW3 bit0
get_sprite_flip
        LDB    <cocktail_flag           ; 8F92 d643
        ANDB   <cur_player              ; 8F94 d41c
        LDA    <dsw3                    ; 8F96 962f
        ANDA   #$01                     ; 8F98 8401
        BEQ    loc_8F9E                 ; 8F9A 2702
        EORB   #$01                     ; 8F9C c801
loc_8F9E
        STB    <sprite_flip             ; 8F9E d7fa
sprites_rts
        RTS                             ; 8FA0 39

* ---- build_sprite_buffer: 24 records of $20 bytes ($33E0 down to $3100) to sprite_buffer
* Record: +0 active, +4 x, +6 height, +8 code, +9 colour/flip. Inactive records are skipped,
* so the list is packed; the unused tail gets its sy byte cleared (below the screen).
* x is horizontal and height vertical on the rotated screen (inferred from the hardware map).
build_sprite_buffer
        LDU    #sprite_buffer           ; 8FA1 ce30a0
        LDA    #$18                     ; 8FA4 8618
        LDX    #spr33E0_ix              ; 8FA6 8e33f0
        STA    <tmp_50                  ; 8FA9 9750
loc_8FAB
        JSR    emit_sprite              ; 8FAB bd8fc2
        LEAX   <-$20,X                  ; 8FAE 3088e0  next lower record
        DEC    <tmp_50                  ; 8FB1 0a50
        BNE    loc_8FAB                 ; 8FB3 26f6
        CLRA                            ; 8FB5 4f
clear_unused_sprites
        CMPU   #$3100                   ; 8FB6 11833100
        BCC    sprites_rts              ; 8FBA 24e4
        STA    <<1,U                    ; 8FBC a741
        LEAU   <<4,U                    ; 8FBE 3344
        BRA    clear_unused_sprites     ; 8FC0 20f4

* ---- emit_sprite: append the record at X-$10 to the list at U, if active
emit_sprite
        LDB    <sprite_flip             ; 8FC2 d6fa
        BEQ    emit_sprite_upright      ; 8FC4 2718
        LDB    <<-$10,X                 ; 8FC6 e610
        BEQ    loc_8FF5                 ; 8FC8 272b
        LDA    <<-7,X                   ; 8FCA a619
        EORA   #$C0                     ; 8FCC 88c0  flipped screen: toggle both sprite flip bits
        STA    ,U+                      ; 8FCE a7c0
        LDA    <<-$0C,X                 ; 8FD0 a614
        COMA                            ; 8FD2 43
        SUBA   #$07                     ; 8FD3 8007
        LDB    <<-$0A,X                 ; 8FD5 e616
        STD    ,U++                     ; 8FD7 edc1
        LDA    <<-8,X                   ; 8FD9 a618
        STA    ,U+                      ; 8FDB a7c0
        RTS                             ; 8FDD 39
emit_sprite_upright
        LDB    <<-$10,X                 ; 8FDE e610
        BEQ    loc_8FF5                 ; 8FE0 2713
        LDA    <<-7,X                   ; 8FE2 a619
        STA    ,U+                      ; 8FE4 a7c0
        LDA    <<-$0C,X                 ; 8FE6 a614
        SUBA   #$07                     ; 8FE8 8007
        LDB    <<-$0A,X                 ; 8FEA e616
        COMB                            ; 8FEC 53
        SUBB   #$0F                     ; 8FED c00f
        STD    ,U++                     ; 8FEF edc1
        LDB    <<-8,X                   ; 8FF1 e618
        STB    ,U+                      ; 8FF3 e7c0
loc_8FF5
        RTS                             ; 8FF5 39

* ---- update_round_timers: warning banner, player-lost check, bonus life,
* enemies-left icons, then effect timers
update_round_timers
        JSR    update_time_warning      ; 8FF6 bda579
        BSR    check_player_lost        ; 8FF9 8d07
        BSR    check_bonus_life         ; 8FFB 8d0d
        JSR    draw_enemies_left        ; 8FFD bda5e8
        BRA    tick_effect_timers       ; 9000 2040

check_player_lost
        LDB    <round_end_flag          ; 9002 d6c2
        BEQ    loc_9009                 ; 9004 2703
        JSR    start_player_death       ; 9006 bd68ce
loc_9009
        RTS                             ; 9009 39

* ---- check_bonus_life: score (score) against next_extend_score
check_bonus_life
        LDA    <game_active             ; 900A 961e
        BEQ    loc_9041                 ; 900C 2733
        LDX    #score                   ; 900E 8e2a81
        LDD    ,X                       ; 9011 ec84
        CMPD   <next_extend_score       ; 9013 10937e
        BCS    loc_9041                 ; 9016 2529
        LDA    <extend_repeat_flag      ; 9018 9645
        BNE    loc_9020                 ; 901A 2604
        LDA    <first_extend_done       ; 901C 967d
        BNE    loc_9041                 ; 901E 2621
loc_9020
        LDA    #$01                     ; 9020 8601
        STA    <first_extend_done       ; 9022 977d
        JSR    snd_sfx_0c               ; 9024 bdaf2f
        INC    <lives                   ; 9027 0c78  one more life
        LDD    #$0B00                   ; 9029 cc0b00
        JSR    post_task                ; 902C bd65f2  task $0B: redraw the spare lives
        LDA    <extend_repeat_flag      ; 902F 9645  no repeat step: award only once
        BEQ    loc_9041                 ; 9031 270e
        LDA    <next_extend_score_1     ; 9033 967f  next threshold += step (extend_step/extend_step_1, BCD)
        ADDA   <extend_step_1           ; 9035 9b47
        DAA                             ; 9037 19
        STA    <next_extend_score_1     ; 9038 977f
        LDA    <next_extend_score       ; 903A 967e
        ADCA   <extend_step             ; 903C 9946
        DAA                             ; 903E 19
        STA    <next_extend_score       ; 903F 977e
loc_9041
        RTS                             ; 9041 39
tick_effect_timers
        LDA    <frame_count_lo          ; 9042 9620
        ANDA   #$01                     ; 9044 8401
        BNE    loc_905C                 ; 9046 2614
        LDA    pl_item_timer            ; 9048 b63102  player byte +2 is a countdown (every other frame)
        BEQ    loc_905C                 ; 904B 270f
        DEC    pl_item_timer            ; 904D 7a3102
        LDA    pl_item_timer            ; 9050 b63102
        CMPA   #$01                     ; 9053 8101
        BNE    loc_905C                 ; 9055 2605
        LDA    #$03                     ; 9057 8603  held item expires: it leaves the player
        STA    item_phase               ; 9059 b7310f
loc_905C
        LDU    #popup_fx_sprite         ; 905C ce33e0  hit spark record: timer at +$12
        LDA    ,U                       ; 905F a6c4
        BEQ    loc_906A                 ; 9061 2707
        DEC    <$12,U                   ; 9063 6ac812
        BNE    loc_906A                 ; 9066 2602
        CLR    ,U                       ; 9068 6fc4
loc_906A
        LDA    pl_hit_grace             ; 906A b63158  lock timer after a hit; on expiry clear contact_lock
        BEQ    loc_9077                 ; 906D 2708
        DEC    pl_hit_grace             ; 906F 7a3158
        BNE    loc_9077                 ; 9072 2603
        CLR    contact_lock             ; 9074 7f3032
loc_9077
        LDA    <frame_count_lo          ; 9077 9620
        ANDA   #$01                     ; 9079 8401
        BNE    loc_9085                 ; 907B 2608
        LDA    item_throw_timer         ; 907D b63159
        BEQ    loc_9085                 ; 9080 2703
        DEC    item_throw_timer         ; 9082 7a3159
loc_9085
        LDA    combo_timer              ; 9085 b63130  window for chained hits; on expiry clear the chain flag
        BEQ    loc_908F                 ; 9088 2705
        DEC    combo_timer              ; 908A 7a3130
        BNE    loc_9092                 ; 908D 2603
loc_908F
        CLR    combo_hit                ; 908F 7f3131
loc_9092
        LDA    hurry_active             ; 9092 b63068  the banner reuses the popup records, so skip popups while it runs
        BNE    loc_90AE                 ; 9095 2617
        LDU    #popup_score_sprite      ; 9097 ce33c0
        LDB    #$02                     ; 909A c602
loc_909C
        LDA    <$12,U                   ; 909C a6c812
        BEQ    loc_90A8                 ; 909F 2707
        DEC    <$12,U                   ; 90A1 6ac812
        BNE    loc_90A8                 ; 90A4 2602
        CLR    ,U                       ; 90A6 6fc4
loc_90A8
        LEAU   <$20,U                   ; 90A8 33c820
        DECB                            ; 90AB 5a
        BNE    loc_909C                 ; 90AC 26ee
loc_90AE
        RTS                             ; 90AE 39
