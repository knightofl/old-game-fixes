* boss_intro - starts at $A620

* ---- run_boss_intro: first wave cleared -> bonus count, then the boss enters (index boss_intro_step)
run_boss_intro
        LDU    #boss_intro_table        ; A620 cea628
        LDA    <boss_intro_step         ; A623 96c9
        LSLA                            ; A625 48
        JMP    [A,U]                    ; A626 6ed6
boss_intro_table
        FDB    boss_intro_start         ; A628
        FDB    boss_intro_bonus         ; A62A
        FDB    boss_intro_clear_effects ; A62C
        FDB    boss_intro_set_delay     ; A62E
        FDB    boss_intro_setup         ; A630

boss_intro_start
        INC    <boss_intro_step         ; A632 0cc9
        RTS                             ; A634 39

boss_intro_bonus
        LDA    pl_airborne              ; A635 b63113
        BEQ    loc_A646                 ; A638 270c
        JSR    player_update            ; A63A bd761c
        JSR    update_enemies           ; A63D bd90af
        JSR    scroll_camera            ; A640 bd68df
        JMP    redraw_edge_column       ; A643 7e69ae
loc_A646
        LDA    clear_timer              ; A646 b63031  bonus sequence runs until clear_timer has counted down to 1
        CMPA   #$01                     ; A649 8101
        BEQ    loc_A650                 ; A64B 2703
        JMP    round_clear_sequence     ; A64D 7e7b38
loc_A650
        LDX    #shot2_on                ; A650 8e3180
        LDU    #$0000                   ; A653 ce0000
loc_A656
        STU    ,X++                     ; A656 ef81  clear records $3180-$33FF
        CMPX   #$3400                   ; A658 8c3400
        BCS    loc_A656                 ; A65B 25f9
        INC    <boss_intro_step         ; A65D 0cc9
        CLRA                            ; A65F 4f
        STA    pl_low_energy_done       ; A660 b73103
        STA    clear_timer              ; A663 b73031
        STA    contact_lock             ; A666 b73032
        RTS                             ; A669 39

boss_intro_clear_effects
        CLR    item_target_3176         ; A66A 7f3176
        CLR    popup_score_sprite       ; A66D 7f33c0
        CLR    popup_fx_sprite          ; A670 7f33e0
        INC    <boss_intro_step         ; A673 0cc9
        RTS                             ; A675 39

boss_intro_set_delay
        LDA    #$30                     ; A676 8630
        STA    <midstage_timer          ; A678 97c8
        INC    <boss_intro_step         ; A67A 0cc9
        RTS                             ; A67C 39

boss_intro_setup
        DEC    <midstage_timer          ; A67D 0ac8
        BNE    loc_A6CF                 ; A67F 264e
        CLR    pl_damage                ; A681 7f3101
        JSR    draw_hud_column          ; A684 bd724c
        LDA    #$15                     ; A687 8615  $15 enemies accompany the boss
        STA    <enemies_left            ; A689 9787
        JSR    compact_enemy_slots      ; A68B bd9b60
        JSR    init_boss                ; A68E bd9b99
        LDA    #$03                     ; A691 8603
        STA    spawn_pending            ; A693 b73066
        JSR    draw_enemies_left        ; A696 bda5e8
        INC    assign_all_slots         ; A699 7c303f
        JSR    assign_enemy_attr2       ; A69C bd7577
        JSR    assign_enemy_types       ; A69F bd7538
        CLR    assign_all_slots         ; A6A2 7f303f
        INC    <stage_phase             ; A6A5 0c9a  boss phase: the next time enemies_left reaches 0 the round can end
        CLR    <boss_intro_step         ; A6A7 0fc9
        JSR    play_stage_music         ; A6A9 bd67fb
        LDD    #$0F07                   ; A6AC cc0f07
        STA    pl_body_code             ; A6AF b73108
        STB    pl_upper_code            ; A6B2 f73128
        CLRA                            ; A6B5 4f
        STA    pl_item_timer            ; A6B6 b73102
        STA    item_phase               ; A6B9 b7310f
        STA    pl_facing                ; A6BC b7310d
        LDX    #pl_limb_on              ; A6BF 8e3140
        LDU    #$0000                   ; A6C2 ce0000
loc_A6C5
        STU    ,X++                     ; A6C5 ef81
        CMPX   #$31A0                   ; A6C7 8c31a0
        BCS    loc_A6C5                 ; A6CA 25f9
        JSR    set_stage_timer          ; A6CC bd749f
loc_A6CF
        RTS                             ; A6CF 39
sound_stop_all
        CLRA                            ; A6D0 4f
        CLRB                            ; A6D1 5f
        STD    snd_sfx_active           ; A6D2 fd2838
        STD    snd_music_active         ; A6D5 fd283a
        JSR    silence_sfx_channels     ; A6D8 bda866  silence both PSGs
        JSR    silence_music_channels   ; A6DB bda884
        JMP    sound_cmd_rts            ; A6DE 7ea75b
