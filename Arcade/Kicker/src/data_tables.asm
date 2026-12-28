* data_tables - starts at $BA3B

* Starting lives by DSW2 bits 0-1 (613C -> start_lives, copied to lives). Also shown by test mode (B6A8).
dsw_lives_tbl
        FCB    $02,$03,$05,$07          ; BA3B

* Bonus life settings, 4 records of 7 bytes, selected by DSW2 bits 3-4 (614B-6171).
* +0    flag -> extend_repeat_flag (non-zero: a repeating bonus exists, 7416)
* +1..3 first bonus score, BCD -> extend_first/4A/4B
* +4..6 repeat interval, BCD -> extend_step/47/48
* Scores are the upper bytes of the 4-byte BCD score: 00 03 00 is shown as 30000.
dsw_bonus_tbl
        FCB    $01,$00,$03,$00,$00,$07,$00 ; BA3F  first 30000, every 70000
        FCB    $01,$00,$04,$00,$00,$08,$00 ; BA46  first 40000, every 80000
        FCB    $00,$00,$04,$00,$00,$00,$00 ; BA4D  40000 only
        FCB    $00,$00,$05,$00,$00,$00,$00 ; BA54  50000 only

* Coinage for DSW1 low nibble (6120, test mode B637): 16 x (coins needed, credits given) -> coin1_rate/27.
* Used by the coin counter count_coin. Credits byte $FF (entry 15) = free play (6118 sets free_play).
coinage_a_tbl
        FCB    $01,$01                  ; BA5B
        FCB    $01,$02                  ; BA5D
        FCB    $01,$03                  ; BA5F
        FCB    $01,$04                  ; BA61
        FCB    $01,$05                  ; BA63
        FCB    $01,$06                  ; BA65
        FCB    $01,$07                  ; BA67
        FCB    $02,$01                  ; BA69
        FCB    $02,$03                  ; BA6B
        FCB    $02,$05                  ; BA6D
        FCB    $03,$01                  ; BA6F
        FCB    $03,$02                  ; BA71
        FCB    $03,$04                  ; BA73
        FCB    $04,$01                  ; BA75
        FCB    $04,$03                  ; BA77
        FCB    $01,$FF                  ; BA79  entry 15: free play

* Coinage for DSW1 high nibble (612E, B64D): same format as coinage_a_tbl -> coin2_rate/2C.
* Entry 15 ($FF,$00): test mode treats the negative first byte as a special case (B652 -> B680).
coinage_b_tbl
        FCB    $01,$01                  ; BA7B
        FCB    $01,$02                  ; BA7D
        FCB    $01,$03                  ; BA7F
        FCB    $01,$04                  ; BA81
        FCB    $01,$05                  ; BA83
        FCB    $01,$06                  ; BA85
        FCB    $01,$07                  ; BA87
        FCB    $02,$01                  ; BA89
        FCB    $02,$03                  ; BA8B
        FCB    $02,$05                  ; BA8D
        FCB    $03,$01                  ; BA8F
        FCB    $03,$02                  ; BA91
        FCB    $03,$04                  ; BA93
        FCB    $04,$01                  ; BA95
        FCB    $04,$03                  ; BA97
        FCB    $FF,$00                  ; BA99

* Starting difficulty level by DSW2 bits 5-6 (617C -> start_difficulty, copied to difficulty_level at game start).
dsw_rank_tbl
        FCB    $00,$04,$06,$0A          ; BA9B

* Main-loop task handlers, 15 entries. A task queue entry is (task number, argument in B).
* (00_common declares $30 bytes; the table is 30 decimal = $1E bytes and default_hiscores follows.)
task_table
        FDB    task_clear_screen        ; BA9F  task 0: clear screen
        FDB    task_print_string        ; BAA1  task 1: print message msg_ptr_tbl[B] (bit7 erase, bit6 deferred)
        FDB    task_set_text_attr       ; BAA3  task 2: set text_attr (message colour)
        FDB    task_set_digit_attr      ; BAA5  task 3: set digit_attr (number colour)
        FDB    task_add_score           ; BAA7  task 4: add a score award (B = index)
        FDB    task_reset_score         ; BAA9  task 5: clear scores (B selects which)
        FDB    task_draw_score          ; BAAB  task 6: draw scores (B selects which)
        FDB    task7_stray_terminator   ; BAAD  task 7: invalid: points into text data (byte $3F); no post of task 7 found
        FDB    task_draw_stage          ; BAAF  task 8: draw the whole stage map
        FDB    task_draw_lives          ; BAB1  task 9: draw remaining lives
        FDB    task_draw_credits        ; BAB3  task 10: draw credits / free play
        FDB    task_draw_lives          ; BAB5  task 11: draw remaining lives (same as task 9)
        FDB    task_draw_step_number    ; BAB7  task 12: draw stage number
        FDB    task_draw_ranking        ; BAB9  task 13: draw ranking table rows
        FDB    task_draw_bonus_info     ; BABB  task 14: draw bonus life information

* Default ranking table, 8 records of 8 bytes, copied to ranking_table at boot (60D3).
* +0..2 initials as tile codes (ASCII - $30; $11 = 'A')
* +3    step (stage) reached, 0-based (displayed +1 by draw_ranking_step)
* +4..7 score, 4 bytes BCD. The first record's score also seeds the high score (60EE).
default_hiscores
        FCB    $1D,$2C,$1F,$01,$00,$02,$58,$00 ; BABD  M.O 25800 (tile $2C is a full stop)
        FCB    $23,$2C,$1F,$01,$00,$02,$22,$00 ; BAC5  S.O 22200
        FCB    $1D,$2C,$1F,$00,$00,$01,$95,$00 ; BACD  M.O 19500
        FCB    $1D,$2C,$1E,$00,$00,$01,$38,$00 ; BAD5  M.N 13800
        FCB    $23,$2C,$22,$00,$00,$01,$30,$00 ; BADD  S.R 13000
        FCB    $29,$2C,$18,$00,$00,$01,$20,$00 ; BAE5  Y.H 12000
        FCB    $1E,$2C,$1B,$00,$00,$01,$10,$00 ; BAED  N.K 11000
        FCB    $29,$2C,$1F,$00,$00,$01,$00,$00 ; BAF5  Y.O 10000

* IRQ dispatch by main_state (623C): 0 = init, 1 = attract, 2 = game. (3 = test mode, handled earlier.)
main_state_tbl
        FDB    state_init               ; BAFD
        FDB    state_attract            ; BAFF
        FDB    state_game               ; BB01

* Attract mode dispatch by attract_state (6364).
attract_state_tbl
        FDB    attract_init             ; BB03
        FDB    attract_title            ; BB05
        FDB    attract_demo             ; BB07
        FDB    attract_ranking          ; BB09

* attract_state 1 steps by sub_state (63E0).
title_step_tbl
        FDB    title_clear_screen       ; BB0B
        FDB    title_draw_logo          ; BB0D
        FDB    title_prompt_coin        ; BB0F
        FDB    title_wait_check_secret  ; BB11
        FDB    title_press_start        ; BB13

* Title logo, 5 text rows of 28 raw tile codes ($10 = blank), drawn by draw_title_logo from video RAM $3FA4.
title_logo_tiles
        FCB    $10,$10,$32,$33,$34,$35,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$89,$8A,$8B,$8C,$10,$10,$10,$10,$10,$10,$10 ; BB15
        FCB    $10,$10,$42,$43,$44,$45,$36,$37,$38,$39,$10,$3B,$3C,$3D,$3E,$CB,$CC,$99,$9A,$9B,$9C,$9D,$9E,$9F,$C9,$10,$10,$10 ; BB31
        FCB    $10,$10,$62,$63,$64,$65,$46,$47,$48,$49,$4A,$4B,$4C,$4D,$4E,$DB,$DC,$A9,$AA,$AB,$AC,$AD,$AE,$AF,$D9,$10,$10,$10 ; BB4D
        FCB    $6A,$6A,$7A,$7B,$7C,$7D,$7E,$7F,$3A,$59,$5A,$5B,$5C,$5D,$5E,$EB,$EC,$B9,$BA,$BB,$BC,$BD,$BE,$BF,$E9,$CA,$DA,$EA ; BB69
        FCB    $10,$10,$10,$10,$67,$78,$79,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$8D,$8E,$8F,$10,$10,$10,$10,$10,$10 ; BB85

* Colour RAM bytes for title_logo_tiles, same 5 x 28 layout (bit6 = tile code bit 8).
title_logo_attrs
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$40,$40,$40,$40,$00,$00,$00,$00,$00,$00,$00 ; BBA1
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$00,$00,$00 ; BBBD
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$00,$00,$00 ; BBD9
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40 ; BBF5
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$40,$40,$40,$00,$00,$00,$00,$00,$00 ; BC11

* Task list for post_task_list: (task, argument) pairs, ended by $FF. Title screen (6405).
title_task_list
        FCB    $03,$00                  ; BC2D
        FCB    $0E,$00                  ; BC2F
        FCB    $02,$00                  ; BC31
        FCB    $01,$07                  ; BC33
        FCB    $01,$0A                  ; BC35
        FCB    $03,$00                  ; BC37
        FCB    $0A,$00                  ; BC39
        FCB    $FF                      ; BC3B  end of list

* attract_state 2 steps by sub_state (6517): attract-mode demonstration play.
demo_step_tbl
        FDB    demo_clear_screen        ; BC3C
        FDB    demo_setup               ; BC3E
        FDB    game_stage_intro         ; BC40
        FDB    game_round_init          ; BC42
        FDB    game_play                ; BC44
        FDB    game_stage_clear         ; BC46
        FDB    game_death               ; BC48
        FDB    demo_end                 ; BC4A

* Recorded input for the demonstration (pointer set at 6533, consumed at 6E9B).
* Records of 2 bytes: (input bits in P1 port layout -> ctrl_play, duration in frames -> demo_input_timer).
* Bits: 0 left, 1 right, 2 up, 3 down, 4 button1, 5 button2 (MAME port layout).
demo_input_tbl
        FCB    $00,$1F                  ; BC4C
        FCB    $01,$20                  ; BC4E
        FCB    $00,$1C                  ; BC50
        FCB    $04,$10                  ; BC52
        FCB    $00,$03                  ; BC54
        FCB    $10,$13                  ; BC56
        FCB    $00,$07                  ; BC58
        FCB    $02,$05                  ; BC5A
        FCB    $22,$10                  ; BC5C
        FCB    $02,$0E                  ; BC5E
        FCB    $22,$0A                  ; BC60
        FCB    $32,$15                  ; BC62
        FCB    $02,$13                  ; BC64
        FCB    $00,$02                  ; BC66
        FCB    $01,$04                  ; BC68
        FCB    $11,$0F                  ; BC6A
        FCB    $01,$22                  ; BC6C
        FCB    $00,$02                  ; BC6E
        FCB    $08,$1F                  ; BC70
        FCB    $00,$01                  ; BC72
        FCB    $01,$07                  ; BC74
        FCB    $11,$0C                  ; BC76
        FCB    $10,$03                  ; BC78
        FCB    $00,$02                  ; BC7A
        FCB    $02,$18                  ; BC7C
        FCB    $22,$12                  ; BC7E
        FCB    $02,$1C                  ; BC80
        FCB    $00,$03                  ; BC82
        FCB    $10,$11                  ; BC84
        FCB    $00,$0E                  ; BC86
        FCB    $04,$11                  ; BC88
        FCB    $00,$0B                  ; BC8A
        FCB    $10,$14                  ; BC8C
        FCB    $00,$18                  ; BC8E
        FCB    $04,$0B                  ; BC90
        FCB    $00,$1E                  ; BC92
        FCB    $08,$05                  ; BC94
        FCB    $18,$11                  ; BC96
        FCB    $08,$07                  ; BC98
        FCB    $00,$1A                  ; BC9A
        FCB    $02,$09                  ; BC9C
        FCB    $00,$06                  ; BC9E
        FCB    $01,$03                  ; BCA0
        FCB    $00,$03                  ; BCA2
        FCB    $02,$11                  ; BCA4
        FCB    $00,$01                  ; BCA6
        FCB    $08,$1B                  ; BCA8
        FCB    $00,$03                  ; BCAA
        FCB    $01,$27                  ; BCAC
        FCB    $11,$0F                  ; BCAE
        FCB    $01,$19                  ; BCB0
        FCB    $00,$02                  ; BCB2
        FCB    $04,$10                  ; BCB4
        FCB    $00,$16                  ; BCB6
        FCB    $01,$19                  ; BCB8
        FCB    $00,$02                  ; BCBA
        FCB    $04,$0B                  ; BCBC
        FCB    $00,$1B                  ; BCBE
        FCB    $08,$1B                  ; BCC0
        FCB    $00,$01                  ; BCC2
        FCB    $01,$34                  ; BCC4
        FCB    $00,$18                  ; BCC6
        FCB    $01,$18                  ; BCC8
        FCB    $00,$0B                  ; BCCA
        FCB    $02,$16                  ; BCCC
        FCB    $00,$03                  ; BCCE
        FCB    $01,$17                  ; BCD0
        FCB    $00,$20                  ; BCD2
        FCB    $01,$04                  ; BCD4
        FCB    $11,$0B                  ; BCD6
        FCB    $10,$03                  ; BCD8
        FCB    $00,$06                  ; BCDA
        FCB    $02,$04                  ; BCDC
        FCB    $22,$16                  ; BCDE
        FCB    $02,$24                  ; BCE0
        FCB    $00,$0A                  ; BCE2
        FCB    $01,$0D                  ; BCE4
        FCB    $00,$0B                  ; BCE6
        FCB    $02,$27                  ; BCE8
        FCB    $00,$10                  ; BCEA
        FCB    $08,$1E                  ; BCEC
        FCB    $00,$05                  ; BCEE
        FCB    $01,$0D                  ; BCF0
        FCB    $00,$14                  ; BCF2
        FCB    $02,$3E                  ; BCF4
        FCB    $00,$0E                  ; BCF6
        FCB    $01,$0F                  ; BCF8
        FCB    $00,$04                  ; BCFA
        FCB    $02,$22                  ; BCFC
        FCB    $00,$02                  ; BCFE
        FCB    $04,$37                  ; BD00
        FCB    $00,$0A                  ; BD02
        FCB    $01,$54                  ; BD04
        FCB    $00,$02                  ; BD06
        FCB    $08,$1C                  ; BD08
        FCB    $00,$02                  ; BD0A
        FCB    $01,$35                  ; BD0C
        FCB    $00,$10                  ; BD0E
        FCB    $02,$1D                  ; BD10
        FCB    $12,$07                  ; BD12
        FCB    $10,$05                  ; BD14
        FCB    $11,$06                  ; BD16
        FCB    $01,$21                  ; BD18
        FCB    $00,$2A                  ; BD1A
        FCB    $01,$0E                  ; BD1C
        FCB    $11,$12                  ; BD1E
        FCB    $00,$0C                  ; BD20
        FCB    $02,$12                  ; BD22
        FCB    $22,$11                  ; BD24
        FCB    $02,$1D                  ; BD26
        FCB    $12,$16                  ; BD28
        FCB    $02,$01                  ; BD2A
        FCB    $00,$04                  ; BD2C
        FCB    $01,$0B                  ; BD2E
        FCB    $00,$03                  ; BD30
        FCB    $02,$16                  ; BD32
        FCB    $00,$02                  ; BD34
        FCB    $01,$0A                  ; BD36
        FCB    $00,$24                  ; BD38
        FCB    $08,$28                  ; BD3A
        FCB    $00,$05                  ; BD3C
        FCB    $01,$08                  ; BD3E
        FCB    $21,$08                  ; BD40
        FCB    $01,$11                  ; BD42
        FCB    $11,$11                  ; BD44
        FCB    $01,$08                  ; BD46
        FCB    $00,$05                  ; BD48
        FCB    $02,$10                  ; BD4A
        FCB    $22,$09                  ; BD4C
        FCB    $02,$17                  ; BD4E
        FCB    $12,$13                  ; BD50
        FCB    $02,$14                  ; BD52
        FCB    $00,$19                  ; BD54
        FCB    $01,$14                  ; BD56
        FCB    $21,$0D                  ; BD58
        FCB    $01,$2E                  ; BD5A
        FCB    $00,$03                  ; BD5C
        FCB    $04,$21                  ; BD5E
        FCB    $00,$02                  ; BD60
        FCB    $02,$08                  ; BD62
        FCB    $00,$FF                  ; BD64

* attract_state 3 steps by sub_state (65AD): ranking screen.
* Only 3 entries; the dispatch map declares 8, which makes the task list after it show as pointers.
ranking_step_tbl
        FDB    ranking_clear_screen     ; BD66
        FDB    ranking_draw             ; BD68
        FDB    ranking_wait             ; BD6A

* Task list (task, argument), ended by $FF. Ranking screen (65CF).
ranking_task_list
        FCB    $02,$00                  ; BD6C
        FCB    $01,$07                  ; BD6E
        FCB    $01,$0A                  ; BD70
        FCB    $0D,$00                  ; BD72
        FCB    $03,$00                  ; BD74
        FCB    $0A,$00                  ; BD76
        FCB    $FF                      ; BD78  end of list

* main_state 2 (game) dispatch by sub_state (65F0):
* 0 game init, 1 player start, 2 stage intro, 3 get ready, 4 play, 5 stage clear, 6 life lost, 7 game over / name entry.
game_step_tbl
        FDB    game_setup               ; BD79
        FDB    game_player_change       ; BD7B
        FDB    game_stage_intro         ; BD7D
        FDB    game_round_init          ; BD7F
        FDB    game_play                ; BD81
        FDB    game_stage_clear         ; BD83
        FDB    game_death               ; BD85
        FDB    game_after_death         ; BD87

* One entry per object type (byte +4 of the object): pointer to that type's animation list table.
* Read by set_anim (6614). The type also selects the frame format:
* types 0-7 two sprites (4-byte frames), 8-9 one sprite (3-byte), 10-15 four sprites (6-byte).
anim_set_tbl
        FDB    anim_type0_tbl           ; BD89  type 0
        FDB    anim_type1_tbl           ; BD8B  type 1
        FDB    anim_type2_tbl           ; BD8D  type 2
        FDB    anim_type3_tbl           ; BD8F  type 3
        FDB    anim_type4_tbl           ; BD91  type 4
        FDB    anim_type0_tbl           ; BD93  type 5
        FDB    anim_type0_tbl           ; BD95  type 6
        FDB    anim_type7_tbl           ; BD97  type 7
        FDB    anim_type8_tbl           ; BD99  type 8
        FDB    anim_type9_tbl           ; BD9B  type 9: rock carried by the bird
        FDB    anim_type10_tbl          ; BD9D  type 10
        FDB    anim_type11_tbl          ; BD9F  type 11
        FDB    anim_type12_tbl          ; BDA1  type 12
        FDB    anim_type13_tbl          ; BDA3  type 13
        FDB    anim_type14_tbl          ; BDA5  type 14
        FDB    anim_type15_tbl          ; BDA7  type 15

* game_step 0 sub-steps by sub_phase (6707).
game_init_tbl
        FDB    setup_new_game_vars      ; BDA9
        FDB    setup_clear_screen       ; BDAB
        FDB    setup_start_jingle       ; BDAD

* game_step 1 sub-steps by sub_phase (6774).
player_start_tbl
        FDB    change_clear_screen      ; BDAF
        FDB    change_set_orientation   ; BDB1
        FDB    change_done              ; BDB3

* game_step 2 sub-steps by sub_phase (67AC).
stage_intro_tbl
        FDB    intro_show_start         ; BDB5
        FDB    intro_wait               ; BDB7
        FDB    intro_setup_stage        ; BDB9
        FDB    intro_queue_stage_draw   ; BDBB
        FDB    intro_wait_draw          ; BDBD

* Task list (task, argument), ended by $FF (67DA).
stage_intro_task_list
        FCB    $0B,$00                  ; BDBF
        FCB    $02,$00                  ; BDC1
        FCB    $FF                      ; BDC3  end of list

* Per stage (index stage_x2 = 2 * stage): sound request routine called by play_stage_music (6805).
stage_start_sound_tbl
        FDB    snd_music_0a             ; BDC4
        FDB    snd_music_0f             ; BDC6
        FDB    snd_music_0e             ; BDC8
        FDB    snd_music_0c             ; BDCA
        FDB    snd_music_01             ; BDCC

* Palette bank per stage (681A -> IO_PALBANK), indexed by stage_in_loop (stage 0-4).
stage_palette_tbl
        FCB    $04,$03,$02,$01,$00      ; BDCE

* Task list (task, argument), ended by $FF (682E): stage map, lives, stage number.
stage_draw_task_list
        FCB    $08,$10                  ; BDD3
        FCB    $0B,$00                  ; BDD5
        FCB    $0C,$00                  ; BDD7
        FCB    $FF                      ; BDD9  end of list

* Video RAM address (column 5 of one tilemap row) for each 8-pixel scroll step, index = camera_x_lo >> 3.
* Used by 69B8 and 6EAE; 6A21 reads it from entry 1 (label scroll_row_vram_next).
scroll_row_vram_tbl
        FDB    $3CE5                    ; BDDA
scroll_row_vram_next
        FDB    $3CC5                    ; BDDC
        FDB    $3CA5                    ; BDDE
        FDB    $3C85                    ; BDE0
        FDB    $3C65                    ; BDE2
        FDB    $3C45                    ; BDE4
        FDB    $3C25                    ; BDE6
        FDB    $3C05                    ; BDE8
        FDB    $3FE5                    ; BDEA
        FDB    $3FC5                    ; BDEC
        FDB    $3FA5                    ; BDEE
        FDB    $3F85                    ; BDF0
        FDB    $3F65                    ; BDF2
        FDB    $3F45                    ; BDF4
        FDB    $3F25                    ; BDF6
        FDB    $3F05                    ; BDF8

* game_step 5 sub-steps by sub_phase (6A43).
stage_clear_tbl
        FDB    clear_raise_difficulty   ; BDFA
        FDB    clear_wait_exit          ; BDFC
        FDB    clear_pause              ; BDFE
        FDB    clear_next_stage         ; BE00
        FDB    clear_reset_wave         ; BE02
        FDB    clear_to_intro           ; BE04

* game_step 6 sub-steps by sub_phase (6AD0).
life_lost_tbl
        FDB    death_delay              ; BE06
        FDB    death_wait_animation     ; BE08
        FDB    death_lose_life          ; BE0A
        FDB    death_wait_end           ; BE0C

* Message records for scrolled_addr_row60/6BE0: column offset byte, ASCII text, '?' ('@' = blank).
* The caller then prints with print_string_body, colour 0.
msg_player_one_life
        FCB    $0E                      ; BE0E
        FCC    /PLAYER@ONE?/            ; BE0F  "PLAYER ONE"
msg_player_two_life
        FCB    $0E                      ; BE1A
        FCC    /PLAYER@TWO?/            ; BE1B  "PLAYER TWO"
msg_game_over_life
        FCB    $0C                      ; BE26
        FCC    /GAME@@OVER?/            ; BE27  "GAME  OVER"

* No reference to this record was found ('<' and '>' would print as tiles $0C / $0E); purpose unknown.
msg_unused_bonus
        FCB    $0C                      ; BE32
        FCC    /BONUS@100@=@00<32@>@0000?/ ; BE33  "BONUS 100 = 00<32 > 0000"
msg_time_over
        FCB    $0A                      ; BE4C
        FCC    /TIME@OVER?/             ; BE4D  "TIME OVER"

* game_step 7 sub-steps by sub_phase (6C21).
game_over_tbl
        FDB    gameover_check_lives     ; BE57
        FDB    gameover_clear_screen    ; BE59
        FDB    check_high_score         ; BE5B
        FDB    enter_initials           ; BE5D
        FDB    entry_hold               ; BE5F
        FDB    next_turn_or_end         ; BE61

* Three '?'-terminated headers printed one after another by print_string_attr_b (6EF5).
msg_score_headers
        FCC    /1P?/                    ; BE63  "1P"
        FCC    /HI?/                    ; BE66  "HI"
        FCC    /2P?/                    ; BE69  "2P"

* Messages for task 1 (task_print_string), 12 entries; B = index, bit7 = erase, bit6 = print deferred.
* Record: video RAM address (word), then characters; tile = ASCII - $30, '@' = blank, $00 = skip cell,
* '/' = a new address and text follow, '?' = end.
msg_ptr_tbl
        FDB    msg_player_one           ; BE6C  0
        FDB    msg_player_two           ; BE6E  1
        FDB    msg_game_over            ; BE70  2
        FDB    msg_press_start          ; BE72  3
        FDB    msg_one_player_only      ; BE74  4
        FDB    msg_one_or_two_players   ; BE76  5
        FDB    msg_deposit_coin         ; BE78  6
        FDB    msg_logo_konami          ; BE7A  7
        FDB    msg_ram_check            ; BE7C  8
        FDB    msg_rom_check            ; BE7E  9
        FDB    msg_copyright            ; BE80  10
        FDB    msg_start                ; BE82  11
msg_player_one
        FDB    vram_3E8F                ; BE84
        FCC    /PLAYER@ONE?/            ; BE86  "PLAYER ONE"
msg_player_two
        FDB    vram_3E8F                ; BE91
        FCC    /PLAYER@TWO?/            ; BE93  "PLAYER TWO"
msg_game_over
        FDB    vram_3E8D                ; BE9E
        FCC    /GAME@@OVER?/            ; BEA0  "GAME  OVER"
msg_press_start
        FDB    vram_3E8E                ; BEAB
        FCC    /PRESS@START?/           ; BEAD  "PRESS START"
msg_one_player_only
        FDB    vram_3ED0                ; BEB9
        FCC    /ONE@PLAYER@ONLY?/       ; BEBB  "ONE PLAYER ONLY"
msg_one_or_two_players
        FDB    vram_3EF0                ; BECB
        FCC    /ONE@OR@TWO@PLAYERS?/    ; BECD  "ONE OR TWO PLAYERS"
msg_deposit_coin
        FDB    vram_3EF1                ; BEE0
        FCC    /PLEASE@DEPOSIT@COIN?/   ; BEE2  "PLEASE DEPOSIT COIN"
msg_logo_konami
        FDB    vram_3E7A                ; BEF6
        FCB    $90,$91,$40,$40,$40,$40,$96,$2F ; BEF8  raw tile codes (ASCII - $30)
        FDB    vram_3E7B                ; BF00
        FCB    $A0,$A1,$A2,$A3,$A4,$A5,$A6,$A7,$3F ; BF02  raw tile codes (ASCII - $30)
msg_ram_check
        FDB    vram_3E89                ; BF0B
        FCC    "RAM@CHECK/"             ; BF0D  "RAM CHECK"
        FDB    vram_3EEB                ; BF17
        FCC    "@@@@F10@@OK/"           ; BF19  "    F10  OK"
        FDB    vram_3EED                ; BF25
        FCC    "@@@@F11@@OK/"           ; BF27  "    F11  OK"
        FDB    vram_3EEF                ; BF33
        FCC    /@@@@H12@@OK?/           ; BF35  "    H12  OK"
msg_rom_check
        FDB    vram_3E89                ; BF41
        FCC    "ROM@CHECK/"             ; BF43  "ROM CHECK"
        FDB    vram_3E6B                ; BF4D
        FCC    "D9@@@OK/"               ; BF4F  "D9   OK"
        FDB    vram_3E6D                ; BF57
        FCC    "D10@@OK/"               ; BF59  "D10  OK"
        FDB    vram_3E6F                ; BF61
        FCC    /D11@@OK?/               ; BF63  "D11  OK"
msg_copyright
        FDB    vram_3EDD                ; BF6B
        FCC    /:@KONAMI@1985?/         ; BF6D  ": KONAMI 1985"
msg_start
        FDB    vram_3E4D                ; BF7B
        FCC    /START?/                 ; BF7D  "START"

* Task 4 (task_add_score): B indexes a pointer to the byte AFTER a 4-byte BCD value (read with ,-Y).
* Entry 0 points past a value held in RAM ($2AF4-$2AF7).
score_value_ptr_tbl
        FDB    variable_points_end      ; BF83
        FDB    score_end_1              ; BF85
        FDB    score_end_2              ; BF87
        FDB    score_end_3              ; BF89
        FDB    score_end_4              ; BF8B
        FDB    score_end_5              ; BF8D
        FDB    score_end_6              ; BF8F
        FDB    score_end_7              ; BF91
        FDB    score_end_8              ; BF93
        FDB    score_end_9              ; BF95
        FDB    score_end_10             ; BF97
        FDB    score_clear_tbl          ; BF99

* 11 score awards, 4 bytes BCD each.
score_values
        FCB    $00,$00,$01,$00          ; BF9B  award 1: 100
score_end_1
        FCB    $00,$00,$02,$00          ; BF9F  award 2: 200
score_end_2
        FCB    $00,$00,$03,$00          ; BFA3  award 3: 300
score_end_3
        FCB    $00,$00,$04,$00          ; BFA7  award 4: 400
score_end_4
        FCB    $00,$00,$05,$00          ; BFAB  award 5: 500
score_end_5
        FCB    $00,$00,$08,$00          ; BFAF  award 6: 800
score_end_6
        FCB    $00,$00,$10,$00          ; BFB3  award 7: 1000
score_end_7
        FCB    $00,$00,$20,$00          ; BFB7  award 8: 2000
score_end_8
        FCB    $00,$00,$30,$00          ; BFBB  award 9: 3000
score_end_9
        FCB    $00,$00,$50,$00          ; BFBF  award 10: 5000
score_end_10
        FCB    $00,$01,$00,$00          ; BFC3  award 11: 10000

* Task 5 (task_reset_score): 0 = all three scores, 1 = current player, 2 = other player, 3 = high score.
* The fourth word ($70F5 = reset_hi_score) lies outside the dispatch map's 3-entry table.
score_clear_tbl
        FDB    reset_all_scores         ; BFC7
        FDB    reset_current_score      ; BFC9
        FDB    reset_other_score        ; BFCB
        FDB    reset_hi_score           ; BFCD

* Powers of two 2^0..2^15 as 3-byte BCD, used by the binary-to-BCD conversion bin16_to_digits/71A0.
bcd_pow2_tbl
        FCB    $00,$00,$01              ; BFCF
        FCB    $00,$00,$02              ; BFD2
        FCB    $00,$00,$04              ; BFD5
        FCB    $00,$00,$08              ; BFD8
        FCB    $00,$00,$16              ; BFDB
        FCB    $00,$00,$32              ; BFDE
        FCB    $00,$00,$64              ; BFE1
        FCB    $00,$01,$28              ; BFE4
        FCB    $00,$02,$56              ; BFE7
        FCB    $00,$05,$12              ; BFEA
        FCB    $00,$10,$24              ; BFED
        FCB    $00,$20,$48              ; BFF0
        FCB    $00,$40,$96              ; BFF3
        FCB    $00,$81,$92              ; BFF6
        FCB    $01,$63,$84              ; BFF9
        FCB    $03,$27,$68              ; BFFC

* Messages for print_attr_string, 10 entries; B = index, bit7 = erase.
* Record: video RAM address (word), colour byte, characters ($00 = skip cell), '/' = next record follows,
* '?' = end. Entries may start in the middle of a longer chain.
* ($C000 is also the end address used by the ROM checksum at B9A5; that is not a use of this data.)
cmsg_ptr_tbl
        FDB    cmsg_credit              ; BFFF  0
        FDB    cmsg_rank_list           ; C001  1
        FDB    cmsg_step                ; C003  2
        FDB    cmsg_rank_list_3rd       ; C005  3
        FDB    cmsg_free_play           ; C007  4
        FDB    cmsg_score_ranking       ; C009  5
        FDB    cmsg_bonus_first         ; C00B  6
        FDB    cmsg_bonus_every         ; C00D  7
        FDB    cmsg_perfect             ; C00F  8
        FDB    cmsg_bonus               ; C011  9
cmsg_credit
        FDB    vram_3D9F                ; C013
        FCB    $00                      ; C015  colour
        FCC    /CREDIT?/                ; C016  "CREDIT"
cmsg_rank_list
        FDB    vram_3F0B                ; C01D
        FCB    $06                      ; C01F  colour
        FCC    "1ST/"                   ; C020  "1ST"
        FDB    vram_3F0D                ; C024
        FCB    $0C                      ; C026  colour
        FCC    "2ND/"                   ; C027  "2ND"
cmsg_rank_list_3rd
        FDB    vram_3F0F                ; C02B
        FCB    $0E                      ; C02D  colour
        FCC    "3RD/"                   ; C02E  "3RD"
        FDB    vram_3F11                ; C032
        FCB    $04                      ; C034  colour
        FCC    "4TH/"                   ; C035  "4TH"
        FDB    vram_3F13                ; C039
        FCB    $08                      ; C03B  colour
        FCC    "5TH/"                   ; C03C  "5TH"
        FDB    vram_3F15                ; C040
        FCB    $09                      ; C042  colour
        FCC    "6TH/"                   ; C043  "6TH"
        FDB    vram_3F17                ; C047
        FCB    $02                      ; C049  colour
        FCC    "7TH/"                   ; C04A  "7TH"
        FDB    vram_3F19                ; C04E
        FCB    $0A                      ; C050  colour
        FCC    "8TH/"                   ; C051  "8TH"
        FDB    vram_3F29                ; C055
        FCB    $00                      ; C057  colour
        FCC    /RANK@NAME@@STEP@@SCORE@?/ ; C058  "RANK NAME  STEP  SCORE "
cmsg_step
        FDB    vram_3D21                ; C070
        FCB    $00                      ; C072  colour
        FCC    /STEP?/                  ; C073  "STEP"
task7_stray_terminator
        FCB    $3F                      ; C078  extra '?' after cmsg_step; also the (unused) target of task 7
cmsg_free_play
        FDB    vram_3D7F                ; C079
        FCB    $00                      ; C07B  colour
        FCC    /FREE@PLAY?/             ; C07C  "FREE PLAY"
cmsg_score_ranking
        FDB    vram_3EA6                ; C086
        FCB    $0E                      ; C088  colour
        FCC    /SCORE@@RANKING?/        ; C089  "SCORE  RANKING"
cmsg_perfect
        FDB    vram_3E8A                ; C098
        FCB    $00                      ; C09A  colour
        FCC    "PERFECT/"               ; C09B  "PERFECT"
        FDB    vram_3ECC                ; C0A3
        FCB    $0E                      ; C0A5  colour
        FCC    /BONUS@@@@@@@@PTS?/      ; C0A6  "BONUS        PTS"
cmsg_bonus
        FDB    vram_3E8C                ; C0B7
        FCB    $00                      ; C0B9  colour
        FCC    /BONUS?/                 ; C0BA  "BONUS"

* Fixed HUD column: 9 raw tile codes written by draw_hud_column from video RAM $3D83,
* one every $20 bytes, colour 0.
status_column_tiles
        FCB    $69,$68,$52,$51,$50,$58,$57,$56,$55 ; C0C0

* Colour RAM byte used for the stage map, per stage (6A05, 726E). $40 = tile code bit 8.
stage_tile_attr_tbl
        FCB    $40,$40,$40,$00,$00      ; C0C9

* 8 rows of the ranking screen (task_draw_ranking), 5 bytes each: ranking record address (word, RAM),
* video RAM address (word), colour.
ranking_row_tbl
        FCB    $2B,$00,$3E,$6B,$06      ; C0CE  1st
        FCB    $2B,$08,$3E,$6D,$0C      ; C0D3  2nd
        FCB    $2B,$10,$3E,$6F,$0E      ; C0D8  3rd
        FCB    $2B,$18,$3E,$71,$04      ; C0DD  4th
        FCB    $2B,$20,$3E,$73,$08      ; C0E2  5th
        FCB    $2B,$28,$3E,$75,$09      ; C0E7  6th
        FCB    $2B,$30,$3E,$77,$02      ; C0EC  7th
        FCB    $2B,$38,$3E,$79,$0A      ; C0F1  8th

* cmsg_ptr_tbl entries 7 (bonus_every) and 6 (bonus_first). The first chain ends in '/' and runs
* into the second. task_draw_bonus_info also reads each leading address word and prints the BCD score 14 cells
* further on, into the run of $00 bytes.
cmsg_bonus_every
        FDB    vram_3F97                ; C0F6
        FCB    $0E                      ; C0F8  colour
        FCC    /AND@EVERY@BONUS/        ; C0F9  "AND EVERY BONUS"
        FCB    $00,$00,$00,$00,$00,$00,$00,$00 ; C108  skip 8 cells
        FCC    "PTS/"                   ; C110  "PTS"
cmsg_bonus_first
        FDB    vram_3F94                ; C114
        FCB    $0E                      ; C116  colour
        FCC    /1ST@BONUS@AFTER/        ; C117  "1ST BONUS AFTER"
        FCB    $00,$00,$00,$00,$00,$00,$00,$00 ; C126  skip 8 cells
        FCC    /PTS?/                   ; C12E  "PTS"

* Stage time: index min(enemies_left >> 2, 5); the byte is the high byte of the 16-bit countdown
* stage_timer (set_stage_timer, copied to stage_time_initial as well).
stage_time_tbl
        FCB    $19,$1C,$1F,$22,$25,$28  ; C132

* Per stage (index stage_x2): setup routine called by init_stage_objects (749D).
stage_setup_tbl
        FDB    round_init_enemies       ; C138
        FDB    round_init_layout1       ; C13A
        FDB    round_init_enemies       ; C13C
        FDB    round_init_enemies       ; C13E
        FDB    round_init_enemies       ; C140

* Start positions for up to 5 objects at enemy_ix (round_init_enemies): (byte for field -$0C, byte for field -$0A).
spawn_pos_tbl
        FCB    $20,$20                  ; C142
        FCB    $20,$A0                  ; C144
        FCB    $A0,$60                  ; C146
        FCB    $E0,$60                  ; C148
        FCB    $E0,$A0                  ; C14A

* 4 byte pairs stored in fields +6/+7 of a respawned object (enemy_slot_reset), cycled by spawn_dir_cycle & 3.
respawn_bytes_tbl
        FCB    $10,$20                  ; C14C
        FCB    $F0,$A0                  ; C14E
        FCB    $10,$A0                  ; C150
        FCB    $F0,$20                  ; C152

* Per stage (index stage_x2): the two door records at spawner_records / door1 (init_spawner_records).
stage_door_ptr_tbl
        FDB    stage0_doors             ; C154
        FDB    stage1_doors             ; C156
        FDB    stage2_doors             ; C158
        FDB    stage3_doors             ; C15A
        FDB    stage4_doors             ; C15C

* Door records, two per stage, 5 bytes each: video RAM address (word), x position (record +6),
* y position (record +7), tile block width (record +8). Read by place_at_door and draw_tile_rect.
stage4_doors
        FDB    vram_3EB8                ; C15E
        FCB    $84,$21,$04              ; C160
        FDB    vram_3D90                ; C163
        FCB    $CC,$61,$04              ; C165
stage3_doors
        FDB    vram_3EB8                ; C168
        FCB    $84,$21,$04              ; C16A
        FDB    vram_3D78                ; C16D
        FCB    $D4,$21,$04              ; C16F
stage2_doors
        FDB    vram_3D6D                ; C172
        FCB    $D4,$79,$04              ; C174
        FDB    vram_3EED                ; C177
        FCB    $74,$79,$04              ; C179
stage1_doors
        FDB    vram_3E8C                ; C17C
        FCB    $8C,$81,$04              ; C17E
        FDB    vram_3DCC                ; C181
        FCB    $BC,$81,$04              ; C183
stage0_doors
        FDB    vram_3ED8                ; C186
        FCB    $7C,$21,$04              ; C188
        FDB    vram_3D70                ; C18B
        FCB    $D4,$61,$04              ; C18D

* Per stage (stage_in_loop): sprite byte written to $32E8 when the fly-by bonus object is launched (768A).
stage_flyby_code_tbl
        FCB    $7E,$5E,$53,$7F,$54      ; C190

* Per stage (index stage_x2): sound request routine called from player_energy_and_item (7707).
stage_event_sound_tbl
        FDB    snd_music_0a_tempo7      ; C195
        FDB    snd_music_0f_tempo7      ; C197
        FDB    snd_music_0e_tempo4      ; C199
        FDB    snd_music_0c_tempo7      ; C19B
        FDB    snd_music_01_tempo6      ; C19D

* Indexed by item_type (0 and 4 are replaced by 1 first); the byte goes to item_code (77C8).
item_code_tbl
        FCB    $38,$38,$39,$3A          ; C19F

* Byte for field +8 of popup_score_sprite, indexed by the score index chosen by hit_score_popup
* (1, 4 or 6; the score task is posted with index + 1). Sprite pictures: $5F = 200, $0D = 500, $51 = 1000. There is none for 3000 (index 8).
popup_code_tbl
        FCB    $5F,$5F,$5F,$5F,$0D,$5F,$51,$5F,$5F,$5F,$5F ; C1A3

* damage_popup: sprite byte chosen by pl_damage, stored with $80 to spr33E0_code (7B19).
damage_popup_code_tbl
        FCB    $57,$57,$58,$59,$5A,$5B  ; C1AE

* Indexed by clear_damage_saved (0-2); stored with $80 to spr3360_code at stage clear (7BF7).
clear_popup_code_tbl
        FCB    $47,$56,$46              ; C1B4

* Player object state handlers, indexed by field +$0A (7FCD).
player_state_tbl
        FDB    act_idle_walk            ; C1B7
        FDB    act_floor_up             ; C1B9
        FDB    act_floor_down           ; C1BB
        FDB    act_jump                 ; C1BD
        FDB    act_walk_right           ; C1BF
        FDB    act_walk_left            ; C1C1
        FDB    act_kick                 ; C1C3
        FDB    act_jump                 ; C1C5
        FDB    act_tumble               ; C1C7
        FDB    act_fall                 ; C1C9
        FDB    act_hit_stagger          ; C1CB

* Player state handlers while a power-up item is held, same indexing (8801).
* Reached through player_step_with_item, taken when pl_item_timer is non-zero (7741).
player_state_alt_tbl
        FDB    itm_idle_walk            ; C1CD
        FDB    itm_floor_up             ; C1CF
        FDB    itm_floor_down           ; C1D1
        FDB    itm_jump                 ; C1D3
        FDB    itm_walk_right           ; C1D5
        FDB    itm_walk_left            ; C1D7
        FDB    itm_swing                ; C1D9
        FDB    itm_jump                 ; C1DB
        FDB    itm_tumble               ; C1DD
        FDB    itm_fall                 ; C1DF
        FDB    itm_hit_stagger          ; C1E1

* Animation list table passed in U to start_anim_2sprite / start_anim_1sprite, B = index. 14 entries.
player_anim_tbl
        FDB    player_anim_0            ; C1E3  0
        FDB    player_anim_1            ; C1E5  1
        FDB    player_anim_2            ; C1E7  2
        FDB    player_anim_3            ; C1E9  3
        FDB    player_anim_4            ; C1EB  4
        FDB    player_anim_5            ; C1ED  5
        FDB    player_anim_6            ; C1EF  6
        FDB    player_anim_7            ; C1F1  7
        FDB    player_anim_8            ; C1F3  8
        FDB    player_anim_9            ; C1F5  9
        FDB    player_anim_10           ; C1F7  10
        FDB    player_anim_11           ; C1F9  11
        FDB    player_anim_12           ; C1FB  12
        FDB    player_anim_13           ; C1FD  13

* ---- animation lists ($C1FF-$C62A) ----
* A list is a run of frames; each frame ends with its duration in ticks. When duration bit7 is set,
* a pointer to the next frame follows (loop). The frame size depends on the routine that plays it:
* one sprite   (start_anim_1sprite, step_anim_1sprite): code, attribute, duration
* two sprites  (start_anim_2sprite, step_anim_2sprite): code, attribute, code2, duration
* four sprites (start_anim_4sprite, step_anim_4sprite): code, attribute, code2, code3, code4, duration
* The first two bytes go to object fields -8/-7; codes 2-4 go to the following sprite slots at +$20 steps.
player_anim_0
        FCB    $08,$80,$00,$05          ; C1FF
        FCB    $09,$80,$01,$85          ; C203
        FDB    player_anim_0            ; C207

* No caller passing index 2 found; two-sprite format inferred from the data.
player_anim_2
        FCB    $08,$00,$00,$05          ; C209
        FCB    $09,$00,$01,$85          ; C20D
        FDB    player_anim_2            ; C211
player_anim_11
        FCB    $08,$80,$00,$05          ; C213
        FCB    $09,$80,$01,$85          ; C217
        FDB    player_anim_11           ; C21B
player_anim_12
        FCB    $08,$00,$00,$05          ; C21D
        FCB    $09,$00,$01,$85          ; C221
        FDB    player_anim_12           ; C225

* No caller passing index 3 found; two-sprite format inferred from the data.
player_anim_3
        FCB    $0E,$80,$06,$05          ; C227
        FCB    $0F,$80,$07,$85          ; C22B
        FDB    player_anim_3            ; C22F
player_anim_1
        FCB    $0E,$80,$06,$05          ; C231
        FCB    $0F,$80,$07,$85          ; C235
        FDB    player_anim_1            ; C239
player_anim_4
        FCB    $06,$40,$0E,$05          ; C23B
        FCB    $2F,$80,$27,$85          ; C23F
        FDB    player_anim_4            ; C243
player_anim_5
        FCB    $24,$80,$05              ; C245
        FCB    $2C,$80,$85              ; C248
        FDB    player_anim_5            ; C24B
player_anim_6
        FCB    $24,$00,$04              ; C24D
        FCB    $2C,$00,$84              ; C250
        FDB    player_anim_6            ; C253
player_anim_7
        FCB    $13,$80,$14,$05          ; C255
        FCB    $1B,$80,$1C,$85          ; C259
        FDB    player_anim_7            ; C25D

* No caller passing index 8 found; two-sprite format inferred from the data.
player_anim_8
        FCB    $0E,$80,$0E,$05          ; C25F
        FCB    $0C,$80,$0C,$05          ; C263
        FCB    $0E,$40,$0E,$05          ; C267
        FCB    $0C,$00,$0C,$85          ; C26B
        FDB    player_anim_8            ; C26F

* No caller passing index 9 found; two-sprite format inferred from the data.
player_anim_9
        FCB    $50,$40,$50,$12          ; C271
        FCB    $48,$80,$48,$12          ; C275
        FCB    $49,$80,$49,$12          ; C279
player_anim_9_loop
        FCB    $4A,$80,$4A,$08          ; C27D
        FCB    $4B,$80,$4B,$88          ; C281
        FDB    player_anim_9_loop       ; C285

* No caller passing index 10 found; one-sprite format inferred from the data (loops into itself).
player_anim_10
        FCB    $00,$80,$03              ; C287
        FCB    $08,$80,$03              ; C28A
        FCB    $06,$80,$03              ; C28D
        FCB    $08,$00,$03              ; C290
        FCB    $00,$00,$03              ; C293
        FCB    $08,$40,$03              ; C296
        FCB    $06,$40,$03              ; C299
        FCB    $08,$C0,$83              ; C29C
        FDB    player_anim_10           ; C29F
player_anim_13
        FCB    $06,$44,$0E,$05          ; C2A1
        FCB    $2F,$84,$27,$85          ; C2A5
        FDB    player_anim_13           ; C2A9

* Put in field -6 by B14B and played by step_anim_1sprite (one sprite); used when object byte -3 is 0.
projectile_anim_dir0
        FCB    $30,$00,$06              ; C2AB
        FCB    $30,$80,$06              ; C2AE
        FCB    $30,$C0,$06              ; C2B1
        FCB    $30,$40,$86              ; C2B4
        FDB    projectile_anim_dir0     ; C2B7

* Same, used when object byte -3 is non-zero (B153).
projectile_anim_dir1
        FCB    $30,$80,$06              ; C2B9
        FCB    $30,$00,$06              ; C2BC
        FCB    $30,$40,$06              ; C2BF
        FCB    $30,$C0,$86              ; C2C2
        FDB    projectile_anim_dir1     ; C2C5

* Set by B3FD (byte -3 = 0).
special_projectile_anim_dir0
        FCB    $23,$05,$05              ; C2C7
        FCB    $23,$86,$05              ; C2CA
        FCB    $23,$C5,$05              ; C2CD
        FCB    $23,$46,$85              ; C2D0
        FDB    special_projectile_anim_dir0 ; C2D3

* Set by B405 (byte -3 non-zero).
special_projectile_anim_dir1
        FCB    $23,$85,$05              ; C2D5
        FCB    $23,$06,$05              ; C2D8
        FCB    $23,$45,$05              ; C2DB
        FCB    $23,$C6,$85              ; C2DE
        FDB    special_projectile_anim_dir1 ; C2E1

* No reference found; one-sprite format inferred from the data.
unused_anim_a
        FCB    $BB,$80,$0A              ; C2E3
        FCB    $BE,$80,$0A              ; C2E6
        FCB    $BC,$80,$9A              ; C2E9
        FDB    unused_anim_a            ; C2EC

* No reference found; one-sprite format inferred from the data.
unused_anim_b
        FCB    $BB,$00,$0A              ; C2EE
        FCB    $BE,$00,$0A              ; C2F1
        FCB    $BC,$00,$9A              ; C2F4
        FDB    unused_anim_b            ; C2F7

* Animation lists of object types 0, 5 and 6 (anim_set_tbl).
anim_type0_tbl
        FDB    anim_type0_0             ; C2F9
        FDB    anim_type0_1             ; C2FB
        FDB    anim_type0_2             ; C2FD
        FDB    anim_type0_1             ; C2FF
        FDB    anim_type0_4             ; C301
anim_type0_0
        FCB    $89,$80,$81,$06          ; C303
        FCB    $8A,$80,$82,$06          ; C307
        FCB    $8B,$80,$83,$06          ; C30B
        FCB    $8A,$80,$82,$86          ; C30F
        FDB    anim_type0_0             ; C313
anim_type0_1
        FCB    $5B,$00,$5A,$0D          ; C315
        FCB    $8D,$00,$85,$FF          ; C319
        FDB    anim_type0_1             ; C31D
anim_type0_2
        FCB    $89,$00,$81,$06          ; C31F
        FCB    $8A,$00,$82,$06          ; C323
        FCB    $8B,$00,$83,$06          ; C327
        FCB    $8A,$00,$82,$86          ; C32B
        FDB    anim_type0_2             ; C32F
anim_type0_4
        FCB    $8D,$00,$85,$86          ; C331
        FDB    anim_type0_4             ; C335

* Animation lists of object type 7 (anim_set_tbl).
anim_type7_tbl
        FDB    anim_type7_0             ; C337
        FDB    anim_type7_1             ; C339
        FDB    anim_type7_2             ; C33B
        FDB    anim_type7_1             ; C33D
        FDB    anim_type7_4             ; C33F
anim_type7_0
        FCB    $89,$81,$81,$06          ; C341
        FCB    $8A,$81,$82,$06          ; C345
        FCB    $8B,$81,$83,$06          ; C349
        FCB    $8A,$81,$82,$86          ; C34D
        FDB    anim_type7_0             ; C351
anim_type7_1
        FCB    $5B,$01,$5A,$0D          ; C353
        FCB    $8D,$01,$85,$FF          ; C357
        FDB    anim_type7_1             ; C35B
anim_type7_2
        FCB    $89,$01,$81,$06          ; C35D
        FCB    $8A,$01,$82,$06          ; C361
        FCB    $8B,$01,$83,$06          ; C365
        FCB    $8A,$01,$82,$86          ; C369
        FDB    anim_type7_2             ; C36D
anim_type7_4
        FCB    $8D,$00,$85,$86          ; C36F
        FDB    anim_type7_4             ; C373

* Animation lists of object type 1 (anim_set_tbl).
anim_type1_tbl
        FDB    anim_type1_0             ; C375
        FDB    anim_type1_0             ; C377
        FDB    anim_type1_2             ; C379
        FDB    anim_type1_2             ; C37B
anim_type1_0
        FCB    $8C,$80,$84,$86          ; C37D
        FDB    anim_type1_0             ; C381
anim_type1_2
        FCB    $8C,$00,$84,$86          ; C383
        FDB    anim_type1_2             ; C387

* Animation lists of object type 2 (anim_set_tbl).
anim_type2_tbl
        FDB    anim_type2_0             ; C389
        FDB    anim_type2_0             ; C38B
        FDB    anim_type2_2             ; C38D
        FDB    anim_type2_2             ; C38F
anim_type2_0
        FCB    $87,$80,$8F,$86          ; C391
        FDB    anim_type2_0             ; C395
anim_type2_2
        FCB    $87,$00,$8F,$86          ; C397
        FDB    anim_type2_2             ; C39B

* Animation lists of object type 3 (anim_set_tbl).
anim_type3_tbl
        FDB    anim_type3_0             ; C39D
        FDB    anim_type3_0             ; C39F
        FDB    anim_type3_2             ; C3A1
        FDB    anim_type3_2             ; C3A3
anim_type3_0
        FCB    $8C,$81,$84,$86          ; C3A5
        FDB    anim_type3_0             ; C3A9
anim_type3_2
        FCB    $8C,$01,$84,$86          ; C3AB
        FDB    anim_type3_2             ; C3AF

* Animation lists of object type 4 (anim_set_tbl).
anim_type4_tbl
        FDB    anim_type4_0             ; C3B1
        FDB    anim_type4_0             ; C3B3
        FDB    anim_type4_2             ; C3B5
        FDB    anim_type4_2             ; C3B7
anim_type4_0
        FCB    $87,$81,$8F,$86          ; C3B9
        FDB    anim_type4_0             ; C3BD
anim_type4_2
        FCB    $87,$01,$8F,$86          ; C3BF
        FDB    anim_type4_2             ; C3C3

* Throwing pose of the enemy that launches a projectile, played by start_anim_2sprite from B19B:
* index = direction (byte -3), +2 for the enemy slot at enemy_ix; entry 4 has no known user.
enemy_throw_anim_tbl
        FDB    enemy_throw_anim_0       ; C3C5
        FDB    enemy_throw_anim_1       ; C3C7
        FDB    enemy_throw_anim_2       ; C3C9
        FDB    enemy_throw_anim_3       ; C3CB
        FDB    enemy_throw_anim_2       ; C3CD
enemy_throw_anim_0
        FCB    $8E,$80,$86,$0A          ; C3CF
        FCB    $99,$80,$91,$8F          ; C3D3
        FDB    enemy_throw_anim_0       ; C3D7
enemy_throw_anim_1
        FCB    $8E,$00,$86,$0A          ; C3D9
        FCB    $99,$00,$91,$8F          ; C3DD
        FDB    enemy_throw_anim_1       ; C3E1
enemy_throw_anim_2
        FCB    $8E,$81,$86,$0A          ; C3E3
        FCB    $99,$81,$91,$8F          ; C3E7
        FDB    enemy_throw_anim_2       ; C3EB
enemy_throw_anim_3
        FCB    $8E,$01,$86,$0A          ; C3ED
        FCB    $99,$01,$91,$8F          ; C3F1
        FDB    enemy_throw_anim_2       ; C3F5

* Boss throwing pose, object type 10, index = direction (byte -3).
* Selected through the pointer table at $F89B (B447, types 10 and up only).
boss_throw_anim_type10_tbl
        FDB    boss_throw_anim_type10_0 ; C3F7
        FDB    boss_throw_anim_type10_1 ; C3F9
boss_throw_anim_type10_0
        FCB    $B8,$80,$B0,$B9,$B1,$0B  ; C3FB
        FCB    $A8,$80,$A0,$A9,$A1,$90  ; C401
        FDB    boss_throw_anim_type10_0 ; C407
boss_throw_anim_type10_1
        FCB    $B9,$00,$B1,$B8,$B0,$0B  ; C409
        FCB    $A9,$00,$A1,$A8,$A0,$90  ; C40F
        FDB    boss_throw_anim_type10_1 ; C415

* Boss throwing pose, object type 11, index = direction (byte -3).
* Selected through the pointer table at $F89B (B447, types 10 and up only).
boss_throw_anim_type11_tbl
        FDB    boss_throw_anim_type11_0 ; C417
        FDB    boss_throw_anim_type11_1 ; C419
boss_throw_anim_type11_0
        FCB    $9A,$80,$92,$9B,$93,$0B  ; C41B
        FCB    $9E,$80,$96,$9F,$97,$90  ; C421
        FDB    boss_throw_anim_type11_0 ; C427
boss_throw_anim_type11_1
        FCB    $9B,$00,$93,$9A,$92,$0B  ; C429
        FCB    $9F,$00,$97,$9E,$96,$90  ; C42F
        FDB    boss_throw_anim_type11_1 ; C435

* Boss throwing pose, object type 12, index = direction (byte -3).
* Selected through the pointer table at $F89B (B447, types 10 and up only).
boss_throw_anim_type12_tbl
        FDB    boss_throw_anim_type12_0 ; C437
        FDB    boss_throw_anim_type12_1 ; C439
boss_throw_anim_type12_0
        FCB    $DA,$80,$D2,$DB,$D3,$0B  ; C43B
        FCB    $DE,$80,$D6,$DF,$D7,$90  ; C441
        FDB    boss_throw_anim_type12_0 ; C447
boss_throw_anim_type12_1
        FCB    $DB,$00,$D3,$DA,$D2,$0B  ; C449
        FCB    $DF,$00,$D7,$DE,$D6,$90  ; C44F
        FDB    boss_throw_anim_type12_1 ; C455

* Boss throwing pose, object type 13, index = direction (byte -3).
* Selected through the pointer table at $F89B (B447, types 10 and up only).
boss_throw_anim_type13_tbl
        FDB    boss_throw_anim_type13_0 ; C457
        FDB    boss_throw_anim_type13_1 ; C459
boss_throw_anim_type13_0
        FCB    $FA,$80,$F2,$FB,$F3,$0B  ; C45B
        FCB    $FE,$80,$F6,$FF,$F7,$90  ; C461
        FDB    boss_throw_anim_type13_0 ; C467
boss_throw_anim_type13_1
        FCB    $FB,$00,$F3,$FA,$F2,$0B  ; C469
        FCB    $FF,$00,$F7,$FE,$F6,$90  ; C46F
        FDB    boss_throw_anim_type13_1 ; C475

* Boss throwing pose, object type 14, index = direction (byte -3).
* Selected through the pointer table at $F89B (B447, types 10 and up only).
boss_throw_anim_type14_tbl
        FDB    boss_throw_anim_type14_0 ; C477
        FDB    boss_throw_anim_type14_1 ; C479
boss_throw_anim_type14_0
        FCB    $68,$80,$60,$69,$61,$0B  ; C47B
        FCB    $7C,$80,$74,$7D,$75,$90  ; C481
        FDB    boss_throw_anim_type14_0 ; C487
boss_throw_anim_type14_1
        FCB    $69,$00,$61,$68,$60,$0B  ; C489
        FCB    $7D,$00,$75,$7C,$74,$90  ; C48F
        FDB    boss_throw_anim_type14_1 ; C495

* Animation lists of object type 10 (anim_set_tbl).
anim_type10_tbl
        FDB    anim_type10_0            ; C497
        FDB    anim_type10_1            ; C499
        FDB    anim_type10_2            ; C49B
        FDB    anim_type10_1            ; C49D
anim_type10_0
        FCB    $AA,$80,$A2,$AB,$A3,$06  ; C49F
        FCB    $AC,$80,$A4,$AD,$A5,$06  ; C4A5
        FCB    $AE,$80,$A6,$AF,$A7,$06  ; C4AB
        FCB    $AC,$80,$A4,$AD,$A5,$86  ; C4B1
        FDB    anim_type10_0            ; C4B7
anim_type10_1
        FCB    $BA,$80,$B2,$BB,$B3,$86  ; C4B9
        FDB    anim_type10_1            ; C4BF
anim_type10_2
        FCB    $AB,$00,$A3,$AA,$A2,$06  ; C4C1
        FCB    $AD,$00,$A5,$AC,$A4,$06  ; C4C7
        FCB    $AF,$00,$A7,$AE,$A6,$06  ; C4CD
        FCB    $AD,$00,$A5,$AC,$A4,$86  ; C4D3
        FDB    anim_type10_2            ; C4D9

* Animation lists of object type 11 (anim_set_tbl).
anim_type11_tbl
        FDB    anim_type11_0            ; C4DB
        FDB    anim_type11_1            ; C4DD
        FDB    anim_type11_2            ; C4DF
        FDB    anim_type11_1            ; C4E1
anim_type11_0
        FCB    $CC,$80,$C4,$CD,$C5,$06  ; C4E3
        FCB    $CE,$80,$C6,$CF,$C7,$06  ; C4E9
        FCB    $D8,$80,$D0,$D9,$D1,$06  ; C4EF
        FCB    $CE,$80,$C6,$CF,$C7,$86  ; C4F5
        FDB    anim_type11_0            ; C4FB
anim_type11_1
        FCB    $9C,$80,$94,$9D,$95,$86  ; C4FD
        FDB    anim_type11_1            ; C503
anim_type11_2
        FCB    $CD,$00,$C5,$CC,$C4,$06  ; C505
        FCB    $CF,$00,$C7,$CE,$C6,$06  ; C50B
        FCB    $D9,$00,$D1,$D8,$D0,$06  ; C511
        FCB    $CF,$00,$C7,$CE,$C6,$86  ; C517
        FDB    anim_type11_2            ; C51D

* Animation lists of object type 12 (anim_set_tbl).
anim_type12_tbl
        FDB    anim_type12_0            ; C51F
        FDB    anim_type12_1            ; C521
        FDB    anim_type12_2            ; C523
        FDB    anim_type12_1            ; C525
anim_type12_0
        FCB    $EA,$80,$E2,$EB,$E3,$06  ; C527
        FCB    $EC,$80,$E4,$ED,$E5,$06  ; C52D
        FCB    $EE,$80,$E6,$EF,$E7,$06  ; C533
        FCB    $EC,$80,$E4,$ED,$E5,$86  ; C539
        FDB    anim_type12_0            ; C53F
anim_type12_1
        FCB    $DC,$80,$D4,$DD,$D5,$86  ; C541
        FDB    anim_type12_1            ; C547
anim_type12_2
        FCB    $EB,$00,$E3,$EA,$E2,$06  ; C549
        FCB    $ED,$00,$E5,$EC,$E4,$06  ; C54F
        FCB    $EF,$00,$E7,$EE,$E6,$06  ; C555
        FCB    $ED,$00,$E5,$EC,$E4,$86  ; C55B
        FDB    anim_type12_2            ; C561

* Animation lists of object type 13 (anim_set_tbl).
anim_type13_tbl
        FDB    anim_type13_0            ; C563
        FDB    anim_type13_1            ; C565
        FDB    anim_type13_2            ; C567
        FDB    anim_type13_1            ; C569
anim_type13_0
        FCB    $4A,$80,$42,$4B,$43,$06  ; C56B
        FCB    $4C,$80,$44,$4D,$45,$86  ; C571
        FDB    anim_type13_0            ; C577
anim_type13_1
        FCB    $FC,$80,$F4,$FD,$F5,$86  ; C579
        FDB    anim_type13_1            ; C57F
anim_type13_2
        FCB    $4B,$00,$43,$4A,$42,$06  ; C581
        FCB    $4D,$00,$45,$4C,$44,$86  ; C587
        FDB    anim_type13_2            ; C58D

* Animation lists of object type 14 (anim_set_tbl).
anim_type14_tbl
        FDB    anim_type14_0            ; C58F
        FDB    anim_type14_1            ; C591
        FDB    anim_type14_2            ; C593
        FDB    anim_type14_1            ; C595
anim_type14_0
        FCB    $78,$80,$70,$79,$71,$06  ; C597
        FCB    $7A,$80,$72,$7B,$73,$86  ; C59D
        FDB    anim_type14_0            ; C5A3
anim_type14_1
        FCB    $6E,$80,$66,$6F,$67,$86  ; C5A5
        FDB    anim_type14_1            ; C5AB
anim_type14_2
        FCB    $79,$00,$71,$78,$70,$06  ; C5AD
        FCB    $7B,$00,$73,$7A,$72,$86  ; C5B3
        FDB    anim_type14_2            ; C5B9

* Animation lists of object type 15 (anim_set_tbl).
anim_type15_tbl
        FDB    anim_type15_0            ; C5BB
        FDB    anim_type15_1            ; C5BD
        FDB    anim_type15_2            ; C5BF
        FDB    anim_type15_1            ; C5C1
anim_type15_0
        FCB    $CC,$80,$C4,$CD,$C5,$06  ; C5C3
        FCB    $CE,$80,$C6,$CF,$C7,$06  ; C5C9
        FCB    $D8,$80,$D0,$D9,$D1,$06  ; C5CF
        FCB    $CE,$80,$C6,$CF,$C7,$86  ; C5D5
        FDB    anim_type15_0            ; C5DB
anim_type15_1
        FCB    $9C,$80,$94,$9D,$95,$86  ; C5DD
        FDB    anim_type15_1            ; C5E3
anim_type15_2
        FCB    $CD,$00,$C5,$CC,$C4,$06  ; C5E5
        FCB    $CF,$00,$C7,$CE,$C6,$06  ; C5EB
        FCB    $D9,$00,$D1,$D8,$D0,$06  ; C5F1
        FCB    $CF,$00,$C7,$CE,$C6,$86  ; C5F7
        FDB    anim_type15_2            ; C5FD

* Animation lists of object type 8 (anim_set_tbl).
anim_type8_tbl
        FDB    anim_type8_0             ; C5FF
        FDB    anim_type8_0             ; C601
        FDB    anim_type8_2             ; C603
        FDB    anim_type8_0             ; C605
        FDB    anim_type8_0             ; C607
anim_type8_0
        FCB    $21,$80,$06              ; C609
        FCB    $29,$80,$86              ; C60C
        FDB    anim_type8_0             ; C60F
anim_type8_2
        FCB    $21,$00,$06              ; C611
        FCB    $29,$00,$86              ; C614
        FDB    anim_type8_2             ; C617

* Animation lists of object type 9 (anim_set_tbl).
anim_type9_tbl
        FDB    anim_type9_0             ; C619
        FDB    anim_type9_0             ; C61B
        FDB    anim_type9_0             ; C61D
        FDB    anim_type9_0             ; C61F
        FDB    anim_type9_0             ; C621
anim_type9_0
        FCB    $2E,$80,$03              ; C623
        FCB    $2E,$00,$83              ; C626
        FDB    anim_type9_0             ; C629
