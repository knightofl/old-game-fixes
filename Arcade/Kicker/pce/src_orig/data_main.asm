; data_main - banks 1-5 at $4000-$DFFF, starts at $C82E
        .segment "GAME"

; Starting lives by DSW2 bits 0-1 (613C -> start_lives, copied to lives). Also shown by test mode (B6A8).
dsw_lives_tbl:
        .byte $02,$03,$05,$07                ; C82E

; Bonus life settings, 4 records of 7 bytes, selected by DSW2 bits 3-4 (614B-6171).
; +0    flag -> extend_repeat_flag (non-zero: a repeating bonus exists, 7416)
; +1..3 first bonus score, BCD -> extend_first/4A/4B
; +4..6 repeat interval, BCD -> extend_step/47/48
; Scores are the upper bytes of the 4-byte BCD score: 00 03 00 is shown as 30000.
dsw_bonus_tbl:
        .byte $01,$00,$03,$00,$00,$07,$00    ; C832
        .byte $01,$00,$04,$00,$00,$08,$00    ; C839
        .byte $00,$00,$04,$00,$00,$00,$00    ; C840
        .byte $00,$00,$05,$00,$00,$00,$00    ; C847

; Coinage for DSW1 low nibble (6120, test mode B637): 16 x (coins needed, credits given) -> coin1_rate/27.
; Used by the coin counter count_coin. Credits byte $FF (entry 15) = free play (6118 sets free_play).
coinage_a_tbl:
        .byte $01,$01                        ; C84E
        .byte $01,$02                        ; C850
        .byte $01,$03                        ; C852
        .byte $01,$04                        ; C854
        .byte $01,$05                        ; C856
        .byte $01,$06                        ; C858
        .byte $01,$07                        ; C85A
        .byte $02,$01                        ; C85C
        .byte $02,$03                        ; C85E
        .byte $02,$05                        ; C860
        .byte $03,$01                        ; C862
        .byte $03,$02                        ; C864
        .byte $03,$04                        ; C866
        .byte $04,$01                        ; C868
        .byte $04,$03                        ; C86A
        .byte $01,$FF                        ; C86C

; Coinage for DSW1 high nibble (612E, B64D): same format as coinage_a_tbl -> coin2_rate/2C.
; Entry 15 ($FF,$00): test mode treats the negative first byte as a special case (B652 -> B680).
coinage_b_tbl:
        .byte $01,$01                        ; C86E
        .byte $01,$02                        ; C870
        .byte $01,$03                        ; C872
        .byte $01,$04                        ; C874
        .byte $01,$05                        ; C876
        .byte $01,$06                        ; C878
        .byte $01,$07                        ; C87A
        .byte $02,$01                        ; C87C
        .byte $02,$03                        ; C87E
        .byte $02,$05                        ; C880
        .byte $03,$01                        ; C882
        .byte $03,$02                        ; C884
        .byte $03,$04                        ; C886
        .byte $04,$01                        ; C888
        .byte $04,$03                        ; C88A
        .byte $FF,$00                        ; C88C

; Starting difficulty level by DSW2 bits 5-6 (617C -> start_difficulty, copied to difficulty_level at game start).
dsw_rank_tbl:
        .byte $00,$04,$06,$0A                ; C88E

; Main-loop task handlers, 15 entries. A task queue entry is (task number, argument in B).
; (00_common declares $30 bytes; the table is 30 decimal = $1E bytes and default_hiscores follows.)
task_table:
        .dbyt task_clear_screen              ; C892
        .dbyt task_print_string              ; C894
        .dbyt task_set_text_attr             ; C896
        .dbyt task_set_digit_attr            ; C898
        .dbyt task_add_score                 ; C89A
        .dbyt task_reset_score               ; C89C
        .dbyt task_draw_score                ; C89E
        .dbyt task7_stray_terminator         ; C8A0
        .dbyt task_draw_stage                ; C8A2
        .dbyt task_draw_lives                ; C8A4
        .dbyt task_draw_credits              ; C8A6
        .dbyt task_draw_lives                ; C8A8
        .dbyt task_draw_step_number          ; C8AA
        .dbyt task_draw_ranking              ; C8AC
        .dbyt task_draw_bonus_info           ; C8AE

; Default ranking table, 8 records of 8 bytes, copied to ranking_table at boot (60D3).
; +0..2 initials as tile codes (ASCII - $30; $11 = 'A')
; +3    step (stage) reached, 0-based (displayed +1 by draw_ranking_step)
; +4..7 score, 4 bytes BCD. The first record's score also seeds the high score (60EE).
default_hiscores:
        .byte $1D,$2C,$1F,$01,$00,$02,$58,$00 ; C8B0
        .byte $23,$2C,$1F,$01,$00,$02,$22,$00 ; C8B8
        .byte $1D,$2C,$1F,$00,$00,$01,$95,$00 ; C8C0
        .byte $1D,$2C,$1E,$00,$00,$01,$38,$00 ; C8C8
        .byte $23,$2C,$22,$00,$00,$01,$30,$00 ; C8D0
        .byte $29,$2C,$18,$00,$00,$01,$20,$00 ; C8D8
        .byte $1E,$2C,$1B,$00,$00,$01,$10,$00 ; C8E0
        .byte $29,$2C,$1F,$00,$00,$01,$00,$00 ; C8E8

; IRQ dispatch by main_state (623C): 0 = init, 1 = attract, 2 = game. (3 = test mode, handled earlier.)
main_state_tbl:
        .dbyt state_init                     ; C8F0
        .dbyt state_attract                  ; C8F2
        .dbyt state_game                     ; C8F4

; Attract mode dispatch by attract_state (6364).
attract_state_tbl:
        .dbyt attract_init                   ; C8F6
        .dbyt attract_title                  ; C8F8
        .dbyt attract_demo                   ; C8FA
        .dbyt attract_ranking                ; C8FC

; attract_state 1 steps by sub_state (63E0).
title_step_tbl:
        .dbyt title_clear_screen             ; C8FE
        .dbyt title_draw_logo                ; C900
        .dbyt title_prompt_coin              ; C902
        .dbyt title_wait_check_secret        ; C904
        .dbyt title_press_start              ; C906

; Title logo, 5 text rows of 28 raw tile codes ($10 = blank), drawn by draw_title_logo from video RAM $3FA4.
title_logo_tiles:
        .byte $10,$10,$32,$33,$34,$35,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$89,$8A,$8B,$8C,$10,$10,$10,$10,$10,$10,$10 ; C908
        .byte $10,$10,$42,$43,$44,$45,$36,$37,$38,$39,$10,$3B,$3C,$3D,$3E,$CB,$CC,$99,$9A,$9B,$9C,$9D,$9E,$9F,$C9,$10,$10,$10 ; C924
        .byte $10,$10,$62,$63,$64,$65,$46,$47,$48,$49,$4A,$4B,$4C,$4D,$4E,$DB,$DC,$A9,$AA,$AB,$AC,$AD,$AE,$AF,$D9,$10,$10,$10 ; C940
        .byte $6A,$6A,$7A,$7B,$7C,$7D,$7E,$7F,$3A,$59,$5A,$5B,$5C,$5D,$5E,$EB,$EC,$B9,$BA,$BB,$BC,$BD,$BE,$BF,$E9,$CA,$DA,$EA ; C95C
        .byte $10,$10,$10,$10,$67,$78,$79,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$8D,$8E,$8F,$10,$10,$10,$10,$10,$10 ; C978

; Colour RAM bytes for title_logo_tiles, same 5 x 28 layout (bit6 = tile code bit 8).
title_logo_attrs:
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$40,$40,$40,$40,$00,$00,$00,$00,$00,$00,$00 ; C994
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$00,$00,$00 ; C9B0
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$00,$00,$00 ; C9CC
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40 ; C9E8
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$40,$40,$40,$00,$00,$00,$00,$00,$00 ; CA04

; Task list for post_task_list: (task, argument) pairs, ended by $FF. Title screen (6405).
title_task_list:
        .byte $03,$00                        ; CA20
        .byte $0E,$00                        ; CA22
        .byte $02,$00                        ; CA24
        .byte $01,$07                        ; CA26
        .byte $01,$0A                        ; CA28
        .byte $03,$00                        ; CA2A
        .byte $0A,$00                        ; CA2C
        .byte $FF                            ; CA2E

; attract_state 2 steps by sub_state (6517): attract-mode demonstration play.
demo_step_tbl:
        .dbyt demo_clear_screen              ; CA2F
        .dbyt demo_setup                     ; CA31
        .dbyt game_stage_intro               ; CA33
        .dbyt game_round_init                ; CA35
        .dbyt game_play                      ; CA37
        .dbyt game_stage_clear               ; CA39
        .dbyt game_death                     ; CA3B
        .dbyt demo_end                       ; CA3D

; Recorded input for the demonstration (pointer set at 6533, consumed at 6E9B).
; Records of 2 bytes: (input bits in P1 port layout -> ctrl_play, duration in frames -> demo_input_timer).
; Bits: 0 left, 1 right, 2 up, 3 down, 4 button1, 5 button2 (MAME port layout).
demo_input_tbl:
        .byte $00,$1F                        ; CA3F
        .byte $01,$20                        ; CA41
        .byte $00,$1C                        ; CA43
        .byte $04,$10                        ; CA45
        .byte $00,$03                        ; CA47
        .byte $10,$13                        ; CA49
        .byte $00,$07                        ; CA4B
        .byte $02,$05                        ; CA4D
        .byte $22,$10                        ; CA4F
        .byte $02,$0E                        ; CA51
        .byte $22,$0A                        ; CA53
        .byte $32,$15                        ; CA55
        .byte $02,$13                        ; CA57
        .byte $00,$02                        ; CA59
        .byte $01,$04                        ; CA5B
        .byte $11,$0F                        ; CA5D
        .byte $01,$22                        ; CA5F
        .byte $00,$02                        ; CA61
        .byte $08,$1F                        ; CA63
        .byte $00,$01                        ; CA65
        .byte $01,$07                        ; CA67
        .byte $11,$0C                        ; CA69
        .byte $10,$03                        ; CA6B
        .byte $00,$02                        ; CA6D
        .byte $02,$18                        ; CA6F
        .byte $22,$12                        ; CA71
        .byte $02,$1C                        ; CA73
        .byte $00,$03                        ; CA75
        .byte $10,$11                        ; CA77
        .byte $00,$0E                        ; CA79
        .byte $04,$11                        ; CA7B
        .byte $00,$0B                        ; CA7D
        .byte $10,$14                        ; CA7F
        .byte $00,$18                        ; CA81
        .byte $04,$0B                        ; CA83
        .byte $00,$1E                        ; CA85
        .byte $08,$05                        ; CA87
        .byte $18,$11                        ; CA89
        .byte $08,$07                        ; CA8B
        .byte $00,$1A                        ; CA8D
        .byte $02,$09                        ; CA8F
        .byte $00,$06                        ; CA91
        .byte $01,$03                        ; CA93
        .byte $00,$03                        ; CA95
        .byte $02,$11                        ; CA97
        .byte $00,$01                        ; CA99
        .byte $08,$1B                        ; CA9B
        .byte $00,$03                        ; CA9D
        .byte $01,$27                        ; CA9F
        .byte $11,$0F                        ; CAA1
        .byte $01,$19                        ; CAA3
        .byte $00,$02                        ; CAA5
        .byte $04,$10                        ; CAA7
        .byte $00,$16                        ; CAA9
        .byte $01,$19                        ; CAAB
        .byte $00,$02                        ; CAAD
        .byte $04,$0B                        ; CAAF
        .byte $00,$1B                        ; CAB1
        .byte $08,$1B                        ; CAB3
        .byte $00,$01                        ; CAB5
        .byte $01,$34                        ; CAB7
        .byte $00,$18                        ; CAB9
        .byte $01,$18                        ; CABB
        .byte $00,$0B                        ; CABD
        .byte $02,$16                        ; CABF
        .byte $00,$03                        ; CAC1
        .byte $01,$17                        ; CAC3
        .byte $00,$20                        ; CAC5
        .byte $01,$04                        ; CAC7
        .byte $11,$0B                        ; CAC9
        .byte $10,$03                        ; CACB
        .byte $00,$06                        ; CACD
        .byte $02,$04                        ; CACF
        .byte $22,$16                        ; CAD1
        .byte $02,$24                        ; CAD3
        .byte $00,$0A                        ; CAD5
        .byte $01,$0D                        ; CAD7
        .byte $00,$0B                        ; CAD9
        .byte $02,$27                        ; CADB
        .byte $00,$10                        ; CADD
        .byte $08,$1E                        ; CADF
        .byte $00,$05                        ; CAE1
        .byte $01,$0D                        ; CAE3
        .byte $00,$14                        ; CAE5
        .byte $02,$3E                        ; CAE7
        .byte $00,$0E                        ; CAE9
        .byte $01,$0F                        ; CAEB
        .byte $00,$04                        ; CAED
        .byte $02,$22                        ; CAEF
        .byte $00,$02                        ; CAF1
        .byte $04,$37                        ; CAF3
        .byte $00,$0A                        ; CAF5
        .byte $01,$54                        ; CAF7
        .byte $00,$02                        ; CAF9
        .byte $08,$1C                        ; CAFB
        .byte $00,$02                        ; CAFD
        .byte $01,$35                        ; CAFF
        .byte $00,$10                        ; CB01
        .byte $02,$1D                        ; CB03
        .byte $12,$07                        ; CB05
        .byte $10,$05                        ; CB07
        .byte $11,$06                        ; CB09
        .byte $01,$21                        ; CB0B
        .byte $00,$2A                        ; CB0D
        .byte $01,$0E                        ; CB0F
        .byte $11,$12                        ; CB11
        .byte $00,$0C                        ; CB13
        .byte $02,$12                        ; CB15
        .byte $22,$11                        ; CB17
        .byte $02,$1D                        ; CB19
        .byte $12,$16                        ; CB1B
        .byte $02,$01                        ; CB1D
        .byte $00,$04                        ; CB1F
        .byte $01,$0B                        ; CB21
        .byte $00,$03                        ; CB23
        .byte $02,$16                        ; CB25
        .byte $00,$02                        ; CB27
        .byte $01,$0A                        ; CB29
        .byte $00,$24                        ; CB2B
        .byte $08,$28                        ; CB2D
        .byte $00,$05                        ; CB2F
        .byte $01,$08                        ; CB31
        .byte $21,$08                        ; CB33
        .byte $01,$11                        ; CB35
        .byte $11,$11                        ; CB37
        .byte $01,$08                        ; CB39
        .byte $00,$05                        ; CB3B
        .byte $02,$10                        ; CB3D
        .byte $22,$09                        ; CB3F
        .byte $02,$17                        ; CB41
        .byte $12,$13                        ; CB43
        .byte $02,$14                        ; CB45
        .byte $00,$19                        ; CB47
        .byte $01,$14                        ; CB49
        .byte $21,$0D                        ; CB4B
        .byte $01,$2E                        ; CB4D
        .byte $00,$03                        ; CB4F
        .byte $04,$21                        ; CB51
        .byte $00,$02                        ; CB53
        .byte $02,$08                        ; CB55
        .byte $00,$FF                        ; CB57

; attract_state 3 steps by sub_state (65AD): ranking screen.
; Only 3 entries; the dispatch map declares 8, which makes the task list after it show as pointers.
ranking_step_tbl:
        .dbyt ranking_clear_screen           ; CB59
        .dbyt ranking_draw                   ; CB5B
        .dbyt ranking_wait                   ; CB5D

; Task list (task, argument), ended by $FF. Ranking screen (65CF).
ranking_task_list:
        .byte $02,$00                        ; CB5F
        .byte $01,$07                        ; CB61
        .byte $01,$0A                        ; CB63
        .byte $0D,$00                        ; CB65
        .byte $03,$00                        ; CB67
        .byte $0A,$00                        ; CB69
        .byte $FF                            ; CB6B

; main_state 2 (game) dispatch by sub_state (65F0):
; 0 game init, 1 player start, 2 stage intro, 3 get ready, 4 play, 5 stage clear, 6 life lost, 7 game over / name entry.
game_step_tbl:
        .dbyt game_setup                     ; CB6C
        .dbyt game_player_change             ; CB6E
        .dbyt game_stage_intro               ; CB70
        .dbyt game_round_init                ; CB72
        .dbyt game_play                      ; CB74
        .dbyt game_stage_clear               ; CB76
        .dbyt game_death                     ; CB78
        .dbyt game_after_death               ; CB7A

; One entry per object type (byte +4 of the object): pointer to that type's animation list table.
; Read by set_anim (6614). The type also selects the frame format:
; types 0-7 two sprites (4-byte frames), 8-9 one sprite (3-byte), 10-15 four sprites (6-byte).
anim_set_tbl:
        .dbyt anim_type0_tbl                 ; CB7C
        .dbyt anim_type1_tbl                 ; CB7E
        .dbyt anim_type2_tbl                 ; CB80
        .dbyt anim_type3_tbl                 ; CB82
        .dbyt anim_type4_tbl                 ; CB84
        .dbyt anim_type0_tbl                 ; CB86
        .dbyt anim_type0_tbl                 ; CB88
        .dbyt anim_type7_tbl                 ; CB8A
        .dbyt anim_type8_tbl                 ; CB8C
        .dbyt anim_type9_tbl                 ; CB8E
        .dbyt anim_type10_tbl                ; CB90
        .dbyt anim_type11_tbl                ; CB92
        .dbyt anim_type12_tbl                ; CB94
        .dbyt anim_type13_tbl                ; CB96
        .dbyt anim_type14_tbl                ; CB98
        .dbyt anim_type15_tbl                ; CB9A

; game_step 0 sub-steps by sub_phase (6707).
game_init_tbl:
        .dbyt setup_new_game_vars            ; CB9C
        .dbyt setup_clear_screen             ; CB9E
        .dbyt setup_start_jingle             ; CBA0

; game_step 1 sub-steps by sub_phase (6774).
player_start_tbl:
        .dbyt change_clear_screen            ; CBA2
        .dbyt change_set_orientation         ; CBA4
        .dbyt change_done                    ; CBA6

; game_step 2 sub-steps by sub_phase (67AC).
stage_intro_tbl:
        .dbyt intro_show_start               ; CBA8
        .dbyt intro_wait                     ; CBAA
        .dbyt intro_setup_stage              ; CBAC
        .dbyt intro_queue_stage_draw         ; CBAE
        .dbyt intro_wait_draw                ; CBB0

; Task list (task, argument), ended by $FF (67DA).
stage_intro_task_list:
        .byte $0B,$00                        ; CBB2
        .byte $02,$00                        ; CBB4
        .byte $FF                            ; CBB6

; Per stage (index stage_x2 = 2 * stage): sound request routine called by play_stage_music (6805).
stage_start_sound_tbl:
        .dbyt snd_music_0a                   ; CBB7
        .dbyt snd_music_0f                   ; CBB9
        .dbyt snd_music_0e                   ; CBBB
        .dbyt snd_music_0c                   ; CBBD
        .dbyt snd_music_01                   ; CBBF

; Palette bank per stage (681A -> IO_PALBANK), indexed by stage_in_loop (stage 0-4).
stage_palette_tbl:
        .byte $04,$03,$02,$01,$00            ; CBC1

; Task list (task, argument), ended by $FF (682E): stage map, lives, stage number.
stage_draw_task_list:
        .byte $08,$10                        ; CBC6
        .byte $0B,$00                        ; CBC8
        .byte $0C,$00                        ; CBCA
        .byte $FF                            ; CBCC

; Video RAM address (column 5 of one tilemap row) for each 8-pixel scroll step, index = camera_x_lo >> 3.
; Used by 69B8 and 6EAE; 6A21 reads it from entry 1 (label scroll_row_vram_next).
scroll_row_vram_tbl:
        .dbyt $3CE5                          ; CBCD
scroll_row_vram_next:
        .dbyt $3CC5                          ; CBCF
        .dbyt $3CA5                          ; CBD1
        .dbyt $3C85                          ; CBD3
        .dbyt $3C65                          ; CBD5
        .dbyt $3C45                          ; CBD7
        .dbyt $3C25                          ; CBD9
        .dbyt $3C05                          ; CBDB
        .dbyt $3FE5                          ; CBDD
        .dbyt $3FC5                          ; CBDF
        .dbyt $3FA5                          ; CBE1
        .dbyt $3F85                          ; CBE3
        .dbyt $3F65                          ; CBE5
        .dbyt $3F45                          ; CBE7
        .dbyt $3F25                          ; CBE9
        .dbyt $3F05                          ; CBEB

; game_step 5 sub-steps by sub_phase (6A43).
stage_clear_tbl:
        .dbyt clear_raise_difficulty         ; CBED
        .dbyt clear_wait_exit                ; CBEF
        .dbyt clear_pause                    ; CBF1
        .dbyt clear_next_stage               ; CBF3
        .dbyt clear_reset_wave               ; CBF5
        .dbyt clear_to_intro                 ; CBF7

; game_step 6 sub-steps by sub_phase (6AD0).
life_lost_tbl:
        .dbyt death_delay                    ; CBF9
        .dbyt death_wait_animation           ; CBFB
        .dbyt death_lose_life                ; CBFD
        .dbyt death_wait_end                 ; CBFF

; Message records for scrolled_addr_row60/6BE0: column offset byte, ASCII text, '?' ('@' = blank).
; The caller then prints with print_string_body, colour 0.
msg_player_one_life:
        .byte $0E                            ; CC01
        .byte $50,$4C,$41,$59,$45,$52,$40,$4F,$4E,$45,$3F ; CC02
msg_player_two_life:
        .byte $0E                            ; CC0D
        .byte $50,$4C,$41,$59,$45,$52,$40,$54,$57,$4F,$3F ; CC0E
msg_game_over_life:
        .byte $0C                            ; CC19
        .byte $47,$41,$4D,$45,$40,$40,$4F,$56,$45,$52,$3F ; CC1A

; No reference to this record was found ('<' and '>' would print as tiles $0C / $0E); purpose unknown.
msg_unused_bonus:
        .byte $0C                            ; CC25
        .byte $42,$4F,$4E,$55,$53,$40,$31,$30,$30,$40,$3D,$40,$30,$30,$3C,$33,$32,$40,$3E,$40,$30,$30,$30,$30,$3F ; CC26
msg_time_over:
        .byte $0A                            ; CC3F
        .byte $54,$49,$4D,$45,$40,$4F,$56,$45,$52,$3F ; CC40

; game_step 7 sub-steps by sub_phase (6C21).
game_over_tbl:
        .dbyt gameover_check_lives           ; CC4A
        .dbyt gameover_clear_screen          ; CC4C
        .dbyt check_high_score               ; CC4E
        .dbyt enter_initials                 ; CC50
        .dbyt entry_hold                     ; CC52
        .dbyt next_turn_or_end               ; CC54

; Three '?'-terminated headers printed one after another by print_string_attr_b (6EF5).
msg_score_headers:
        .byte $31,$50,$3F                    ; CC56
        .byte $48,$49,$3F                    ; CC59
        .byte $32,$50,$3F                    ; CC5C

; Messages for task 1 (task_print_string), 12 entries; B = index, bit7 = erase, bit6 = print deferred.
; Record: video RAM address (word), then characters; tile = ASCII - $30, '@' = blank, $00 = skip cell,
; '/' = a new address and text follow, '?' = end.
msg_ptr_tbl:
        .dbyt msg_player_one                 ; CC5F
        .dbyt msg_player_two                 ; CC61
        .dbyt msg_game_over                  ; CC63
        .dbyt msg_press_start                ; CC65
        .dbyt msg_one_player_only            ; CC67
        .dbyt msg_one_or_two_players         ; CC69
        .dbyt msg_deposit_coin               ; CC6B
        .dbyt msg_logo_konami                ; CC6D
        .dbyt msg_ram_check                  ; CC6F
        .dbyt msg_rom_check                  ; CC71
        .dbyt msg_copyright                  ; CC73
        .dbyt msg_start                      ; CC75
msg_player_one:
        .dbyt vram_3E8F                      ; CC77
        .byte $50,$4C,$41,$59,$45,$52,$40,$4F,$4E,$45,$3F ; CC79
msg_player_two:
        .dbyt vram_3E8F                      ; CC84
        .byte $50,$4C,$41,$59,$45,$52,$40,$54,$57,$4F,$3F ; CC86
msg_game_over:
        .dbyt vram_3E8D                      ; CC91
        .byte $47,$41,$4D,$45,$40,$40,$4F,$56,$45,$52,$3F ; CC93
msg_press_start:
        .dbyt vram_3E8E                      ; CC9E
        .byte $50,$52,$45,$53,$53,$40,$53,$54,$41,$52,$54,$3F ; CCA0
msg_one_player_only:
        .dbyt vram_3ED0                      ; CCAC
        .byte $4F,$4E,$45,$40,$50,$4C,$41,$59,$45,$52,$40,$4F,$4E,$4C,$59,$3F ; CCAE
msg_one_or_two_players:
        .dbyt vram_3EF0                      ; CCBE
        .byte $4F,$4E,$45,$40,$4F,$52,$40,$54,$57,$4F,$40,$50,$4C,$41,$59,$45,$52,$53,$3F ; CCC0
msg_deposit_coin:
        .dbyt vram_3EF1-$40                  ; CCD3
        .byte $50,$55,$53,$48,$40,$52,$55,$4E,$40,$42,$55,$54,$54,$4F,$4E,$3F ; CCD5
msg_logo_konami:
        .dbyt vram_3E7A                      ; CCE5
        .byte $90,$91,$40,$40,$40,$40,$96,$2F ; CCE7
        .dbyt vram_3E7B                      ; CCEF
        .byte $A0,$A1,$A2,$A3,$A4,$A5,$A6,$A7,$3F ; CCF1
msg_ram_check:
        .dbyt vram_3E89                      ; CCFA
        .byte $52,$41,$4D,$40,$43,$48,$45,$43,$4B,$2F ; CCFC
        .dbyt vram_3EEB                      ; CD06
        .byte $40,$40,$40,$40,$46,$31,$30,$40,$40,$4F,$4B,$2F ; CD08
        .dbyt vram_3EED                      ; CD14
        .byte $40,$40,$40,$40,$46,$31,$31,$40,$40,$4F,$4B,$2F ; CD16
        .dbyt vram_3EEF                      ; CD22
        .byte $40,$40,$40,$40,$48,$31,$32,$40,$40,$4F,$4B,$3F ; CD24
msg_rom_check:
        .dbyt vram_3E89                      ; CD30
        .byte $52,$4F,$4D,$40,$43,$48,$45,$43,$4B,$2F ; CD32
        .dbyt vram_3E6B                      ; CD3C
        .byte $44,$39,$40,$40,$40,$4F,$4B,$2F ; CD3E
        .dbyt vram_3E6D                      ; CD46
        .byte $44,$31,$30,$40,$40,$4F,$4B,$2F ; CD48
        .dbyt vram_3E6F                      ; CD50
        .byte $44,$31,$31,$40,$40,$4F,$4B,$3F ; CD52
msg_copyright:
        .dbyt vram_3EDD-1                    ; CD5A
        .byte $3A,$40,$4B,$4F,$4E,$41,$4D,$49,$40,$31,$39,$38,$35,$3F ; CD5C
msg_start:
        .dbyt vram_3E4D                      ; CD6A
        .byte $53,$54,$41,$52,$54,$3F        ; CD6C

; Task 4 (task_add_score): B indexes a pointer to the byte AFTER a 4-byte BCD value (read with ,-Y).
; Entry 0 points past a value held in RAM ($2AF4-$2AF7).
score_value_ptr_tbl:
        .dbyt variable_points_end            ; CD72
        .dbyt score_end_1                    ; CD74
        .dbyt score_end_2                    ; CD76
        .dbyt score_end_3                    ; CD78
        .dbyt score_end_4                    ; CD7A
        .dbyt score_end_5                    ; CD7C
        .dbyt score_end_6                    ; CD7E
        .dbyt score_end_7                    ; CD80
        .dbyt score_end_8                    ; CD82
        .dbyt score_end_9                    ; CD84
        .dbyt score_end_10                   ; CD86
        .dbyt score_clear_tbl                ; CD88

; 11 score awards, 4 bytes BCD each.
score_values:
        .byte $00,$00,$01,$00                ; CD8A
score_end_1:
        .byte $00,$00,$02,$00                ; CD8E
score_end_2:
        .byte $00,$00,$03,$00                ; CD92
score_end_3:
        .byte $00,$00,$04,$00                ; CD96
score_end_4:
        .byte $00,$00,$05,$00                ; CD9A
score_end_5:
        .byte $00,$00,$08,$00                ; CD9E
score_end_6:
        .byte $00,$00,$10,$00                ; CDA2
score_end_7:
        .byte $00,$00,$20,$00                ; CDA6
score_end_8:
        .byte $00,$00,$30,$00                ; CDAA
score_end_9:
        .byte $00,$00,$50,$00                ; CDAE
score_end_10:
        .byte $00,$01,$00,$00                ; CDB2

; Task 5 (task_reset_score): 0 = all three scores, 1 = current player, 2 = other player, 3 = high score.
; The fourth word ($70F5 = reset_hi_score) lies outside the dispatch map's 3-entry table.
score_clear_tbl:
        .dbyt reset_all_scores               ; CDB6
        .dbyt reset_current_score            ; CDB8
        .dbyt reset_other_score              ; CDBA
        .dbyt reset_hi_score                 ; CDBC

; Powers of two 2^0..2^15 as 3-byte BCD, used by the binary-to-BCD conversion bin16_to_digits/71A0.
bcd_pow2_tbl:
        .byte $00,$00,$01                    ; CDBE
        .byte $00,$00,$02                    ; CDC1
        .byte $00,$00,$04                    ; CDC4
        .byte $00,$00,$08                    ; CDC7
        .byte $00,$00,$16                    ; CDCA
        .byte $00,$00,$32                    ; CDCD
        .byte $00,$00,$64                    ; CDD0
        .byte $00,$01,$28                    ; CDD3
        .byte $00,$02,$56                    ; CDD6
        .byte $00,$05,$12                    ; CDD9
        .byte $00,$10,$24                    ; CDDC
        .byte $00,$20,$48                    ; CDDF
        .byte $00,$40,$96                    ; CDE2
        .byte $00,$81,$92                    ; CDE5
        .byte $01,$63,$84                    ; CDE8
        .byte $03,$27,$68                    ; CDEB

; Messages for print_attr_string, 10 entries; B = index, bit7 = erase.
; Record: video RAM address (word), colour byte, characters ($00 = skip cell), '/' = next record follows,
; '?' = end. Entries may start in the middle of a longer chain.
; ($C000 is also the end address used by the ROM checksum at B9A5; that is not a use of this data.)
cmsg_ptr_tbl:
        .dbyt cmsg_credit                    ; CDEE
        .dbyt cmsg_rank_list                 ; CDF0
        .dbyt cmsg_step                      ; CDF2
        .dbyt cmsg_rank_list_3rd             ; CDF4
        .dbyt cmsg_free_play                 ; CDF6
        .dbyt cmsg_score_ranking             ; CDF8
        .dbyt cmsg_bonus_first               ; CDFA
        .dbyt cmsg_bonus_every               ; CDFC
        .dbyt cmsg_perfect                   ; CDFE
        .dbyt cmsg_bonus                     ; CE00
cmsg_credit:
        .dbyt vram_3D9F                      ; CE02
        .byte $00                            ; CE04
        .byte $43,$52,$45,$44,$49,$54,$3F    ; CE05
cmsg_rank_list:
        .dbyt vram_3F0B                      ; CE0C
        .byte $06                            ; CE0E
        .byte $31,$53,$54,$2F                ; CE0F
        .dbyt vram_3F0D                      ; CE13
        .byte $0C                            ; CE15
        .byte $32,$4E,$44,$2F                ; CE16
cmsg_rank_list_3rd:
        .dbyt vram_3F0F                      ; CE1A
        .byte $0E                            ; CE1C
        .byte $33,$52,$44,$2F                ; CE1D
        .dbyt vram_3F11                      ; CE21
        .byte $04                            ; CE23
        .byte $34,$54,$48,$2F                ; CE24
        .dbyt vram_3F13                      ; CE28
        .byte $08                            ; CE2A
        .byte $35,$54,$48,$2F                ; CE2B
        .dbyt vram_3F15                      ; CE2F
        .byte $09                            ; CE31
        .byte $36,$54,$48,$2F                ; CE32
        .dbyt vram_3F17                      ; CE36
        .byte $02                            ; CE38
        .byte $37,$54,$48,$2F                ; CE39
        .dbyt vram_3F19                      ; CE3D
        .byte $0A                            ; CE3F
        .byte $38,$54,$48,$2F                ; CE40
        .dbyt vram_3F29                      ; CE44
        .byte $00                            ; CE46
        .byte $52,$41,$4E,$4B,$40,$4E,$41,$4D,$45,$40,$40,$53,$54,$45,$50,$40,$40,$53,$43,$4F,$52,$45,$40,$3F ; CE47
cmsg_step:
        .dbyt vram_3D21                      ; CE5F
        .byte $00                            ; CE61
        .byte $53,$54,$45,$50,$3F            ; CE62
task7_stray_terminator:
        .byte $3F                            ; CE67
cmsg_free_play:
        .dbyt vram_3D7F                      ; CE68
        .byte $00                            ; CE6A
        .byte $46,$52,$45,$45,$40,$50,$4C,$41,$59,$3F ; CE6B
cmsg_score_ranking:
        .dbyt vram_3EA6                      ; CE75
        .byte $0E                            ; CE77
        .byte $53,$43,$4F,$52,$45,$40,$40,$52,$41,$4E,$4B,$49,$4E,$47,$3F ; CE78
cmsg_perfect:
        .dbyt vram_3E8A                      ; CE87
        .byte $00                            ; CE89
        .byte $50,$45,$52,$46,$45,$43,$54,$2F ; CE8A
        .dbyt vram_3ECC                      ; CE92
        .byte $0E                            ; CE94
        .byte $42,$4F,$4E,$55,$53,$40,$40,$40,$40,$40,$40,$40,$40,$50,$54,$53,$3F ; CE95
cmsg_bonus:
        .dbyt vram_3E8C                      ; CEA6
        .byte $00                            ; CEA8
        .byte $42,$4F,$4E,$55,$53,$3F        ; CEA9

; Fixed HUD column: 9 raw tile codes written by draw_hud_column from video RAM $3D83,
; one every $20 bytes, colour 0.
status_column_tiles:
        .byte $69,$68,$52,$51,$50,$58,$57,$56,$55 ; CEAF

; Colour RAM byte used for the stage map, per stage (6A05, 726E). $40 = tile code bit 8.
stage_tile_attr_tbl:
        .byte $40,$40,$40,$00,$00            ; CEB8

; 8 rows of the ranking screen (task_draw_ranking), 5 bytes each: ranking record address (word, RAM),
; video RAM address (word), colour.
ranking_row_tbl:
        .byte $2B,$00,$3E,$6B,$06            ; CEBD
        .byte $2B,$08,$3E,$6D,$0C            ; CEC2
        .byte $2B,$10,$3E,$6F,$0E            ; CEC7
        .byte $2B,$18,$3E,$71,$04            ; CECC
        .byte $2B,$20,$3E,$73,$08            ; CED1
        .byte $2B,$28,$3E,$75,$09            ; CED6
        .byte $2B,$30,$3E,$77,$02            ; CEDB
        .byte $2B,$38,$3E,$79,$0A            ; CEE0

; cmsg_ptr_tbl entries 7 (bonus_every) and 6 (bonus_first). The first chain ends in '/' and runs
; into the second. task_draw_bonus_info also reads each leading address word and prints the BCD score 14 cells
; further on, into the run of $00 bytes.
cmsg_bonus_every:
        .dbyt vram_3F97                      ; CEE5
        .byte $0E                            ; CEE7
        .byte $41,$4E,$44,$40,$45,$56,$45,$52,$59,$40,$42,$4F,$4E,$55,$53 ; CEE8
        .byte $00,$00,$00,$00,$00,$00,$00,$00 ; CEF7
        .byte $50,$54,$53,$2F                ; CEFF
cmsg_bonus_first:
        .dbyt vram_3F94                      ; CF03
        .byte $0E                            ; CF05
        .byte $31,$53,$54,$40,$42,$4F,$4E,$55,$53,$40,$41,$46,$54,$45,$52 ; CF06
        .byte $00,$00,$00,$00,$00,$00,$00,$00 ; CF15
        .byte $50,$54,$53,$3F                ; CF1D

; Stage time: index min(enemies_left >> 2, 5); the byte is the high byte of the 16-bit countdown
; stage_timer (set_stage_timer, copied to stage_time_initial as well).
stage_time_tbl:
        .byte $19,$1C,$1F,$22,$25,$28        ; CF21

; Per stage (index stage_x2): setup routine called by init_stage_objects (749D).
stage_setup_tbl:
        .dbyt round_init_enemies             ; CF27
        .dbyt round_init_layout1             ; CF29
        .dbyt round_init_enemies             ; CF2B
        .dbyt round_init_enemies             ; CF2D
        .dbyt round_init_enemies             ; CF2F

; Start positions for up to 5 objects at enemy_ix (round_init_enemies): (byte for field -$0C, byte for field -$0A).
spawn_pos_tbl:
        .byte $20,$20                        ; CF31
        .byte $20,$A0                        ; CF33
        .byte $A0,$60                        ; CF35
        .byte $E0,$60                        ; CF37
        .byte $E0,$A0                        ; CF39

; 4 byte pairs stored in fields +6/+7 of a respawned object (enemy_slot_reset), cycled by spawn_dir_cycle & 3.
respawn_bytes_tbl:
        .byte $10,$20                        ; CF3B
        .byte $F0,$A0                        ; CF3D
        .byte $10,$A0                        ; CF3F
        .byte $F0,$20                        ; CF41

; Per stage (index stage_x2): the two door records at spawner_records / door1 (init_spawner_records).
stage_door_ptr_tbl:
        .dbyt stage0_doors                   ; CF43
        .dbyt stage1_doors                   ; CF45
        .dbyt stage2_doors                   ; CF47
        .dbyt stage3_doors                   ; CF49
        .dbyt stage4_doors                   ; CF4B

; Door records, two per stage, 5 bytes each: video RAM address (word), x position (record +6),
; y position (record +7), tile block width (record +8). Read by place_at_door and draw_tile_rect.
stage4_doors:
        .dbyt vram_3EB8                      ; CF4D
        .byte $84,$21,$04                    ; CF4F
        .dbyt vram_3D90                      ; CF52
        .byte $CC,$61,$04                    ; CF54
stage3_doors:
        .dbyt vram_3EB8                      ; CF57
        .byte $84,$21,$04                    ; CF59
        .dbyt vram_3D78                      ; CF5C
        .byte $D4,$21,$04                    ; CF5E
stage2_doors:
        .dbyt vram_3D6D                      ; CF61
        .byte $D4,$79,$04                    ; CF63
        .dbyt vram_3EED                      ; CF66
        .byte $74,$79,$04                    ; CF68
stage1_doors:
        .dbyt vram_3E8C                      ; CF6B
        .byte $8C,$81,$04                    ; CF6D
        .dbyt vram_3DCC                      ; CF70
        .byte $BC,$81,$04                    ; CF72
stage0_doors:
        .dbyt vram_3ED8                      ; CF75
        .byte $7C,$21,$04                    ; CF77
        .dbyt vram_3D70                      ; CF7A
        .byte $D4,$61,$04                    ; CF7C

; Per stage (stage_in_loop): sprite byte written to $32E8 when the fly-by bonus object is launched (768A).
stage_flyby_code_tbl:
        .byte $7E,$5E,$53,$7F,$54            ; CF7F

; Per stage (index stage_x2): sound request routine called from player_energy_and_item (7707).
stage_event_sound_tbl:
        .dbyt snd_music_0a_tempo7            ; CF84
        .dbyt snd_music_0f_tempo7            ; CF86
        .dbyt snd_music_0e_tempo4            ; CF88
        .dbyt snd_music_0c_tempo7            ; CF8A
        .dbyt snd_music_01_tempo6            ; CF8C

; Indexed by item_type (0 and 4 are replaced by 1 first); the byte goes to item_code (77C8).
item_code_tbl:
        .byte $38,$38,$39,$3A                ; CF8E

; Byte for field +8 of popup_score_sprite, indexed by the score index chosen by hit_score_popup
; (1, 4 or 6; the score task is posted with index + 1). Sprite pictures: $5F = 200, $0D = 500, $51 = 1000. There is none for 3000 (index 8).
popup_code_tbl:
        .byte $5F,$5F,$5F,$5F,$0D,$5F,$51,$5F,$5F,$5F,$5F ; CF92

; damage_popup: sprite byte chosen by pl_damage, stored with $80 to spr33E0_code (7B19).
damage_popup_code_tbl:
        .byte $57,$57,$58,$59,$5A,$5B        ; CF9D

; Indexed by clear_damage_saved (0-2); stored with $80 to spr3360_code at stage clear (7BF7).
clear_popup_code_tbl:
        .byte $47,$56,$46                    ; CFA3

; Player object state handlers, indexed by field +$0A (7FCD).
player_state_tbl:
        .dbyt act_idle_walk                  ; CFA6
        .dbyt act_floor_up                   ; CFA8
        .dbyt act_floor_down                 ; CFAA
        .dbyt act_jump                       ; CFAC
        .dbyt act_walk_right                 ; CFAE
        .dbyt act_walk_left                  ; CFB0
        .dbyt act_kick                       ; CFB2
        .dbyt act_jump                       ; CFB4
        .dbyt act_tumble                     ; CFB6
        .dbyt act_fall                       ; CFB8
        .dbyt act_hit_stagger                ; CFBA

; Player state handlers while a power-up item is held, same indexing (8801).
; Reached through player_step_with_item, taken when pl_item_timer is non-zero (7741).
player_state_alt_tbl:
        .dbyt itm_idle_walk                  ; CFBC
        .dbyt itm_floor_up                   ; CFBE
        .dbyt itm_floor_down                 ; CFC0
        .dbyt itm_jump                       ; CFC2
        .dbyt itm_walk_right                 ; CFC4
        .dbyt itm_walk_left                  ; CFC6
        .dbyt itm_swing                      ; CFC8
        .dbyt itm_jump                       ; CFCA
        .dbyt itm_tumble                     ; CFCC
        .dbyt itm_fall                       ; CFCE
        .dbyt itm_hit_stagger                ; CFD0

; Animation list table passed in U to start_anim_2sprite / start_anim_1sprite, B = index. 14 entries.
player_anim_tbl:
        .dbyt player_anim_0                  ; CFD2
        .dbyt player_anim_1                  ; CFD4
        .dbyt player_anim_2                  ; CFD6
        .dbyt player_anim_3                  ; CFD8
        .dbyt player_anim_4                  ; CFDA
        .dbyt player_anim_5                  ; CFDC
        .dbyt player_anim_6                  ; CFDE
        .dbyt player_anim_7                  ; CFE0
        .dbyt player_anim_8                  ; CFE2
        .dbyt player_anim_9                  ; CFE4
        .dbyt player_anim_10                 ; CFE6
        .dbyt player_anim_11                 ; CFE8
        .dbyt player_anim_12                 ; CFEA
        .dbyt player_anim_13                 ; CFEC

; ---- animation lists ($C1FF-$C62A) ----
; A list is a run of frames; each frame ends with its duration in ticks. When duration bit7 is set,
; a pointer to the next frame follows (loop). The frame size depends on the routine that plays it:
; one sprite   (start_anim_1sprite, step_anim_1sprite): code, attribute, duration
; two sprites  (start_anim_2sprite, step_anim_2sprite): code, attribute, code2, duration
; four sprites (start_anim_4sprite, step_anim_4sprite): code, attribute, code2, code3, code4, duration
; The first two bytes go to object fields -8/-7; codes 2-4 go to the following sprite slots at +$20 steps.
player_anim_0:
        .byte $08,$80,$00,$05                ; CFEE
        .byte $09,$80,$01,$85                ; CFF2
        .dbyt player_anim_0                  ; CFF6

; No caller passing index 2 found; two-sprite format inferred from the data.
player_anim_2:
        .byte $08,$00,$00,$05                ; CFF8
        .byte $09,$00,$01,$85                ; CFFC
        .dbyt player_anim_2                  ; D000
player_anim_11:
        .byte $08,$80,$00,$05                ; D002
        .byte $09,$80,$01,$85                ; D006
        .dbyt player_anim_11                 ; D00A
player_anim_12:
        .byte $08,$00,$00,$05                ; D00C
        .byte $09,$00,$01,$85                ; D010
        .dbyt player_anim_12                 ; D014

; No caller passing index 3 found; two-sprite format inferred from the data.
player_anim_3:
        .byte $0E,$80,$06,$05                ; D016
        .byte $0F,$80,$07,$85                ; D01A
        .dbyt player_anim_3                  ; D01E
player_anim_1:
        .byte $0E,$80,$06,$05                ; D020
        .byte $0F,$80,$07,$85                ; D024
        .dbyt player_anim_1                  ; D028
player_anim_4:
        .byte $06,$40,$0E,$05                ; D02A
        .byte $2F,$80,$27,$85                ; D02E
        .dbyt player_anim_4                  ; D032
player_anim_5:
        .byte $24,$80,$05                    ; D034
        .byte $2C,$80,$85                    ; D037
        .dbyt player_anim_5                  ; D03A
player_anim_6:
        .byte $24,$00,$04                    ; D03C
        .byte $2C,$00,$84                    ; D03F
        .dbyt player_anim_6                  ; D042
player_anim_7:
        .byte $13,$80,$14,$05                ; D044
        .byte $1B,$80,$1C,$85                ; D048
        .dbyt player_anim_7                  ; D04C

; No caller passing index 8 found; two-sprite format inferred from the data.
player_anim_8:
        .byte $0E,$80,$0E,$05                ; D04E
        .byte $0C,$80,$0C,$05                ; D052
        .byte $0E,$40,$0E,$05                ; D056
        .byte $0C,$00,$0C,$85                ; D05A
        .dbyt player_anim_8                  ; D05E

; No caller passing index 9 found; two-sprite format inferred from the data.
player_anim_9:
        .byte $50,$40,$50,$12                ; D060
        .byte $48,$80,$48,$12                ; D064
        .byte $49,$80,$49,$12                ; D068
player_anim_9_loop:
        .byte $4A,$80,$4A,$08                ; D06C
        .byte $4B,$80,$4B,$88                ; D070
        .dbyt player_anim_9_loop             ; D074

; No caller passing index 10 found; one-sprite format inferred from the data (loops into itself).
player_anim_10:
        .byte $00,$80,$03                    ; D076
        .byte $08,$80,$03                    ; D079
        .byte $06,$80,$03                    ; D07C
        .byte $08,$00,$03                    ; D07F
        .byte $00,$00,$03                    ; D082
        .byte $08,$40,$03                    ; D085
        .byte $06,$40,$03                    ; D088
        .byte $08,$C0,$83                    ; D08B
        .dbyt player_anim_10                 ; D08E
player_anim_13:
        .byte $06,$44,$0E,$05                ; D090
        .byte $2F,$84,$27,$85                ; D094
        .dbyt player_anim_13                 ; D098

; Put in field -6 by B14B and played by step_anim_1sprite (one sprite); used when object byte -3 is 0.
projectile_anim_dir0:
        .byte $30,$00,$06                    ; D09A
        .byte $30,$80,$06                    ; D09D
        .byte $30,$C0,$06                    ; D0A0
        .byte $30,$40,$86                    ; D0A3
        .dbyt projectile_anim_dir0           ; D0A6

; Same, used when object byte -3 is non-zero (B153).
projectile_anim_dir1:
        .byte $30,$80,$06                    ; D0A8
        .byte $30,$00,$06                    ; D0AB
        .byte $30,$40,$06                    ; D0AE
        .byte $30,$C0,$86                    ; D0B1
        .dbyt projectile_anim_dir1           ; D0B4

; Set by B3FD (byte -3 = 0).
special_projectile_anim_dir0:
        .byte $23,$05,$05                    ; D0B6
        .byte $23,$86,$05                    ; D0B9
        .byte $23,$C5,$05                    ; D0BC
        .byte $23,$46,$85                    ; D0BF
        .dbyt special_projectile_anim_dir0   ; D0C2

; Set by B405 (byte -3 non-zero).
special_projectile_anim_dir1:
        .byte $23,$85,$05                    ; D0C4
        .byte $23,$06,$05                    ; D0C7
        .byte $23,$45,$05                    ; D0CA
        .byte $23,$C6,$85                    ; D0CD
        .dbyt special_projectile_anim_dir1   ; D0D0

; No reference found; one-sprite format inferred from the data.
unused_anim_a:
        .byte $BB,$80,$0A                    ; D0D2
        .byte $BE,$80,$0A                    ; D0D5
        .byte $BC,$80,$9A                    ; D0D8
        .dbyt unused_anim_a                  ; D0DB

; No reference found; one-sprite format inferred from the data.
unused_anim_b:
        .byte $BB,$00,$0A                    ; D0DD
        .byte $BE,$00,$0A                    ; D0E0
        .byte $BC,$00,$9A                    ; D0E3
        .dbyt unused_anim_b                  ; D0E6

; Animation lists of object types 0, 5 and 6 (anim_set_tbl).
anim_type0_tbl:
        .dbyt anim_type0_0                   ; D0E8
        .dbyt anim_type0_1                   ; D0EA
        .dbyt anim_type0_2                   ; D0EC
        .dbyt anim_type0_1                   ; D0EE
        .dbyt anim_type0_4                   ; D0F0
anim_type0_0:
        .byte $89,$80,$81,$06                ; D0F2
        .byte $8A,$80,$82,$06                ; D0F6
        .byte $8B,$80,$83,$06                ; D0FA
        .byte $8A,$80,$82,$86                ; D0FE
        .dbyt anim_type0_0                   ; D102
anim_type0_1:
        .byte $5B,$00,$5A,$0D                ; D104
        .byte $8D,$00,$85,$FF                ; D108
        .dbyt anim_type0_1                   ; D10C
anim_type0_2:
        .byte $89,$00,$81,$06                ; D10E
        .byte $8A,$00,$82,$06                ; D112
        .byte $8B,$00,$83,$06                ; D116
        .byte $8A,$00,$82,$86                ; D11A
        .dbyt anim_type0_2                   ; D11E
anim_type0_4:
        .byte $8D,$00,$85,$86                ; D120
        .dbyt anim_type0_4                   ; D124

; Animation lists of object type 7 (anim_set_tbl).
anim_type7_tbl:
        .dbyt anim_type7_0                   ; D126
        .dbyt anim_type7_1                   ; D128
        .dbyt anim_type7_2                   ; D12A
        .dbyt anim_type7_1                   ; D12C
        .dbyt anim_type7_4                   ; D12E
anim_type7_0:
        .byte $89,$81,$81,$06                ; D130
        .byte $8A,$81,$82,$06                ; D134
        .byte $8B,$81,$83,$06                ; D138
        .byte $8A,$81,$82,$86                ; D13C
        .dbyt anim_type7_0                   ; D140
anim_type7_1:
        .byte $5B,$01,$5A,$0D                ; D142
        .byte $8D,$01,$85,$FF                ; D146
        .dbyt anim_type7_1                   ; D14A
anim_type7_2:
        .byte $89,$01,$81,$06                ; D14C
        .byte $8A,$01,$82,$06                ; D150
        .byte $8B,$01,$83,$06                ; D154
        .byte $8A,$01,$82,$86                ; D158
        .dbyt anim_type7_2                   ; D15C
anim_type7_4:
        .byte $8D,$00,$85,$86                ; D15E
        .dbyt anim_type7_4                   ; D162

; Animation lists of object type 1 (anim_set_tbl).
anim_type1_tbl:
        .dbyt anim_type1_0                   ; D164
        .dbyt anim_type1_0                   ; D166
        .dbyt anim_type1_2                   ; D168
        .dbyt anim_type1_2                   ; D16A
anim_type1_0:
        .byte $8C,$80,$84,$86                ; D16C
        .dbyt anim_type1_0                   ; D170
anim_type1_2:
        .byte $8C,$00,$84,$86                ; D172
        .dbyt anim_type1_2                   ; D176

; Animation lists of object type 2 (anim_set_tbl).
anim_type2_tbl:
        .dbyt anim_type2_0                   ; D178
        .dbyt anim_type2_0                   ; D17A
        .dbyt anim_type2_2                   ; D17C
        .dbyt anim_type2_2                   ; D17E
anim_type2_0:
        .byte $87,$80,$8F,$86                ; D180
        .dbyt anim_type2_0                   ; D184
anim_type2_2:
        .byte $87,$00,$8F,$86                ; D186
        .dbyt anim_type2_2                   ; D18A

; Animation lists of object type 3 (anim_set_tbl).
anim_type3_tbl:
        .dbyt anim_type3_0                   ; D18C
        .dbyt anim_type3_0                   ; D18E
        .dbyt anim_type3_2                   ; D190
        .dbyt anim_type3_2                   ; D192
anim_type3_0:
        .byte $8C,$81,$84,$86                ; D194
        .dbyt anim_type3_0                   ; D198
anim_type3_2:
        .byte $8C,$01,$84,$86                ; D19A
        .dbyt anim_type3_2                   ; D19E

; Animation lists of object type 4 (anim_set_tbl).
anim_type4_tbl:
        .dbyt anim_type4_0                   ; D1A0
        .dbyt anim_type4_0                   ; D1A2
        .dbyt anim_type4_2                   ; D1A4
        .dbyt anim_type4_2                   ; D1A6
anim_type4_0:
        .byte $87,$81,$8F,$86                ; D1A8
        .dbyt anim_type4_0                   ; D1AC
anim_type4_2:
        .byte $87,$01,$8F,$86                ; D1AE
        .dbyt anim_type4_2                   ; D1B2

; Throwing pose of the enemy that launches a projectile, played by start_anim_2sprite from B19B:
; index = direction (byte -3), +2 for the enemy slot at enemy_ix; entry 4 has no known user.
enemy_throw_anim_tbl:
        .dbyt enemy_throw_anim_0             ; D1B4
        .dbyt enemy_throw_anim_1             ; D1B6
        .dbyt enemy_throw_anim_2             ; D1B8
        .dbyt enemy_throw_anim_3             ; D1BA
        .dbyt enemy_throw_anim_2             ; D1BC
enemy_throw_anim_0:
        .byte $8E,$80,$86,$0A                ; D1BE
        .byte $99,$80,$91,$8F                ; D1C2
        .dbyt enemy_throw_anim_0             ; D1C6
enemy_throw_anim_1:
        .byte $8E,$00,$86,$0A                ; D1C8
        .byte $99,$00,$91,$8F                ; D1CC
        .dbyt enemy_throw_anim_1             ; D1D0
enemy_throw_anim_2:
        .byte $8E,$81,$86,$0A                ; D1D2
        .byte $99,$81,$91,$8F                ; D1D6
        .dbyt enemy_throw_anim_2             ; D1DA
enemy_throw_anim_3:
        .byte $8E,$01,$86,$0A                ; D1DC
        .byte $99,$01,$91,$8F                ; D1E0
        .dbyt enemy_throw_anim_2             ; D1E4

; Boss throwing pose, object type 10, index = direction (byte -3).
; Selected through the pointer table at $F89B (B447, types 10 and up only).
boss_throw_anim_type10_tbl:
        .dbyt boss_throw_anim_type10_0       ; D1E6
        .dbyt boss_throw_anim_type10_1       ; D1E8
boss_throw_anim_type10_0:
        .byte $B8,$80,$B0,$B9,$B1,$0B        ; D1EA
        .byte $A8,$80,$A0,$A9,$A1,$90        ; D1F0
        .dbyt boss_throw_anim_type10_0       ; D1F6
boss_throw_anim_type10_1:
        .byte $B9,$00,$B1,$B8,$B0,$0B        ; D1F8
        .byte $A9,$00,$A1,$A8,$A0,$90        ; D1FE
        .dbyt boss_throw_anim_type10_1       ; D204

; Boss throwing pose, object type 11, index = direction (byte -3).
; Selected through the pointer table at $F89B (B447, types 10 and up only).
boss_throw_anim_type11_tbl:
        .dbyt boss_throw_anim_type11_0       ; D206
        .dbyt boss_throw_anim_type11_1       ; D208
boss_throw_anim_type11_0:
        .byte $9A,$80,$92,$9B,$93,$0B        ; D20A
        .byte $9E,$80,$96,$9F,$97,$90        ; D210
        .dbyt boss_throw_anim_type11_0       ; D216
boss_throw_anim_type11_1:
        .byte $9B,$00,$93,$9A,$92,$0B        ; D218
        .byte $9F,$00,$97,$9E,$96,$90        ; D21E
        .dbyt boss_throw_anim_type11_1       ; D224

; Boss throwing pose, object type 12, index = direction (byte -3).
; Selected through the pointer table at $F89B (B447, types 10 and up only).
boss_throw_anim_type12_tbl:
        .dbyt boss_throw_anim_type12_0       ; D226
        .dbyt boss_throw_anim_type12_1       ; D228
boss_throw_anim_type12_0:
        .byte $DA,$80,$D2,$DB,$D3,$0B        ; D22A
        .byte $DE,$80,$D6,$DF,$D7,$90        ; D230
        .dbyt boss_throw_anim_type12_0       ; D236
boss_throw_anim_type12_1:
        .byte $DB,$00,$D3,$DA,$D2,$0B        ; D238
        .byte $DF,$00,$D7,$DE,$D6,$90        ; D23E
        .dbyt boss_throw_anim_type12_1       ; D244

; Boss throwing pose, object type 13, index = direction (byte -3).
; Selected through the pointer table at $F89B (B447, types 10 and up only).
boss_throw_anim_type13_tbl:
        .dbyt boss_throw_anim_type13_0       ; D246
        .dbyt boss_throw_anim_type13_1       ; D248
boss_throw_anim_type13_0:
        .byte $FA,$80,$F2,$FB,$F3,$0B        ; D24A
        .byte $FE,$80,$F6,$FF,$F7,$90        ; D250
        .dbyt boss_throw_anim_type13_0       ; D256
boss_throw_anim_type13_1:
        .byte $FB,$00,$F3,$FA,$F2,$0B        ; D258
        .byte $FF,$00,$F7,$FE,$F6,$90        ; D25E
        .dbyt boss_throw_anim_type13_1       ; D264

; Boss throwing pose, object type 14, index = direction (byte -3).
; Selected through the pointer table at $F89B (B447, types 10 and up only).
boss_throw_anim_type14_tbl:
        .dbyt boss_throw_anim_type14_0       ; D266
        .dbyt boss_throw_anim_type14_1       ; D268
boss_throw_anim_type14_0:
        .byte $68,$80,$60,$69,$61,$0B        ; D26A
        .byte $7C,$80,$74,$7D,$75,$90        ; D270
        .dbyt boss_throw_anim_type14_0       ; D276
boss_throw_anim_type14_1:
        .byte $69,$00,$61,$68,$60,$0B        ; D278
        .byte $7D,$00,$75,$7C,$74,$90        ; D27E
        .dbyt boss_throw_anim_type14_1       ; D284

; Animation lists of object type 10 (anim_set_tbl).
anim_type10_tbl:
        .dbyt anim_type10_0                  ; D286
        .dbyt anim_type10_1                  ; D288
        .dbyt anim_type10_2                  ; D28A
        .dbyt anim_type10_1                  ; D28C
anim_type10_0:
        .byte $AA,$80,$A2,$AB,$A3,$06        ; D28E
        .byte $AC,$80,$A4,$AD,$A5,$06        ; D294
        .byte $AE,$80,$A6,$AF,$A7,$06        ; D29A
        .byte $AC,$80,$A4,$AD,$A5,$86        ; D2A0
        .dbyt anim_type10_0                  ; D2A6
anim_type10_1:
        .byte $BA,$80,$B2,$BB,$B3,$86        ; D2A8
        .dbyt anim_type10_1                  ; D2AE
anim_type10_2:
        .byte $AB,$00,$A3,$AA,$A2,$06        ; D2B0
        .byte $AD,$00,$A5,$AC,$A4,$06        ; D2B6
        .byte $AF,$00,$A7,$AE,$A6,$06        ; D2BC
        .byte $AD,$00,$A5,$AC,$A4,$86        ; D2C2
        .dbyt anim_type10_2                  ; D2C8

; Animation lists of object type 11 (anim_set_tbl).
anim_type11_tbl:
        .dbyt anim_type11_0                  ; D2CA
        .dbyt anim_type11_1                  ; D2CC
        .dbyt anim_type11_2                  ; D2CE
        .dbyt anim_type11_1                  ; D2D0
anim_type11_0:
        .byte $CC,$80,$C4,$CD,$C5,$06        ; D2D2
        .byte $CE,$80,$C6,$CF,$C7,$06        ; D2D8
        .byte $D8,$80,$D0,$D9,$D1,$06        ; D2DE
        .byte $CE,$80,$C6,$CF,$C7,$86        ; D2E4
        .dbyt anim_type11_0                  ; D2EA
anim_type11_1:
        .byte $9C,$80,$94,$9D,$95,$86        ; D2EC
        .dbyt anim_type11_1                  ; D2F2
anim_type11_2:
        .byte $CD,$00,$C5,$CC,$C4,$06        ; D2F4
        .byte $CF,$00,$C7,$CE,$C6,$06        ; D2FA
        .byte $D9,$00,$D1,$D8,$D0,$06        ; D300
        .byte $CF,$00,$C7,$CE,$C6,$86        ; D306
        .dbyt anim_type11_2                  ; D30C

; Animation lists of object type 12 (anim_set_tbl).
anim_type12_tbl:
        .dbyt anim_type12_0                  ; D30E
        .dbyt anim_type12_1                  ; D310
        .dbyt anim_type12_2                  ; D312
        .dbyt anim_type12_1                  ; D314
anim_type12_0:
        .byte $EA,$80,$E2,$EB,$E3,$06        ; D316
        .byte $EC,$80,$E4,$ED,$E5,$06        ; D31C
        .byte $EE,$80,$E6,$EF,$E7,$06        ; D322
        .byte $EC,$80,$E4,$ED,$E5,$86        ; D328
        .dbyt anim_type12_0                  ; D32E
anim_type12_1:
        .byte $DC,$80,$D4,$DD,$D5,$86        ; D330
        .dbyt anim_type12_1                  ; D336
anim_type12_2:
        .byte $EB,$00,$E3,$EA,$E2,$06        ; D338
        .byte $ED,$00,$E5,$EC,$E4,$06        ; D33E
        .byte $EF,$00,$E7,$EE,$E6,$06        ; D344
        .byte $ED,$00,$E5,$EC,$E4,$86        ; D34A
        .dbyt anim_type12_2                  ; D350

; Animation lists of object type 13 (anim_set_tbl).
anim_type13_tbl:
        .dbyt anim_type13_0                  ; D352
        .dbyt anim_type13_1                  ; D354
        .dbyt anim_type13_2                  ; D356
        .dbyt anim_type13_1                  ; D358
anim_type13_0:
        .byte $4A,$80,$42,$4B,$43,$06        ; D35A
        .byte $4C,$80,$44,$4D,$45,$86        ; D360
        .dbyt anim_type13_0                  ; D366
anim_type13_1:
        .byte $FC,$80,$F4,$FD,$F5,$86        ; D368
        .dbyt anim_type13_1                  ; D36E
anim_type13_2:
        .byte $4B,$00,$43,$4A,$42,$06        ; D370
        .byte $4D,$00,$45,$4C,$44,$86        ; D376
        .dbyt anim_type13_2                  ; D37C

; Animation lists of object type 14 (anim_set_tbl).
anim_type14_tbl:
        .dbyt anim_type14_0                  ; D37E
        .dbyt anim_type14_1                  ; D380
        .dbyt anim_type14_2                  ; D382
        .dbyt anim_type14_1                  ; D384
anim_type14_0:
        .byte $78,$80,$70,$79,$71,$06        ; D386
        .byte $7A,$80,$72,$7B,$73,$86        ; D38C
        .dbyt anim_type14_0                  ; D392
anim_type14_1:
        .byte $6E,$80,$66,$6F,$67,$86        ; D394
        .dbyt anim_type14_1                  ; D39A
anim_type14_2:
        .byte $79,$00,$71,$78,$70,$06        ; D39C
        .byte $7B,$00,$73,$7A,$72,$86        ; D3A2
        .dbyt anim_type14_2                  ; D3A8

; Animation lists of object type 15 (anim_set_tbl).
anim_type15_tbl:
        .dbyt anim_type15_0                  ; D3AA
        .dbyt anim_type15_1                  ; D3AC
        .dbyt anim_type15_2                  ; D3AE
        .dbyt anim_type15_1                  ; D3B0
anim_type15_0:
        .byte $CC,$80,$C4,$CD,$C5,$06        ; D3B2
        .byte $CE,$80,$C6,$CF,$C7,$06        ; D3B8
        .byte $D8,$80,$D0,$D9,$D1,$06        ; D3BE
        .byte $CE,$80,$C6,$CF,$C7,$86        ; D3C4
        .dbyt anim_type15_0                  ; D3CA
anim_type15_1:
        .byte $9C,$80,$94,$9D,$95,$86        ; D3CC
        .dbyt anim_type15_1                  ; D3D2
anim_type15_2:
        .byte $CD,$00,$C5,$CC,$C4,$06        ; D3D4
        .byte $CF,$00,$C7,$CE,$C6,$06        ; D3DA
        .byte $D9,$00,$D1,$D8,$D0,$06        ; D3E0
        .byte $CF,$00,$C7,$CE,$C6,$86        ; D3E6
        .dbyt anim_type15_2                  ; D3EC

; Animation lists of object type 8 (anim_set_tbl).
anim_type8_tbl:
        .dbyt anim_type8_0                   ; D3EE
        .dbyt anim_type8_0                   ; D3F0
        .dbyt anim_type8_2                   ; D3F2
        .dbyt anim_type8_0                   ; D3F4
        .dbyt anim_type8_0                   ; D3F6
anim_type8_0:
        .byte $21,$80,$06                    ; D3F8
        .byte $29,$80,$86                    ; D3FB
        .dbyt anim_type8_0                   ; D3FE
anim_type8_2:
        .byte $21,$00,$06                    ; D400
        .byte $29,$00,$86                    ; D403
        .dbyt anim_type8_2                   ; D406

; Animation lists of object type 9 (anim_set_tbl).
anim_type9_tbl:
        .dbyt anim_type9_0                   ; D408
        .dbyt anim_type9_0                   ; D40A
        .dbyt anim_type9_0                   ; D40C
        .dbyt anim_type9_0                   ; D40E
        .dbyt anim_type9_0                   ; D410
anim_type9_0:
        .byte $2E,$80,$03                    ; D412
        .byte $2E,$00,$83                    ; D415
        .dbyt anim_type9_0                   ; D418

; ---- Enemy dispatch tables (code pointers), used by the per-enemy update around $90C0-$9910.
; Object fields are offsets from the slot pointer X.
; enemy_attack_state_tbl: index = state(-$0F,X) - $10 (states $10-$13)
enemy_attack_state_tbl:
        .dbyt pose_end_launch_object         ; D41A
        .dbyt pose_end_turn                  ; D41C
        .dbyt pose_end_jump_kick             ; D41E
        .dbyt pose_end_flying_kick           ; D420

; enemy_attack_check_tbl: index = attack type (3,X) 0-6; carry set = attack started (from $9344)
enemy_attack_check_tbl:
        .dbyt attack_none                    ; D422
        .dbyt attack_jump_kick_level         ; D424
        .dbyt attack_flying_kick             ; D426
        .dbyt attack_jump_kick_any           ; D428
        .dbyt attack_flying_kick             ; D42A
        .dbyt attack_charge                  ; D42C
        .dbyt attack_never                   ; D42E

; enemy_air_update_tbl: per attack type (3,X) 0-6, run while state = 3 (from $948F)
enemy_air_update_tbl:
        .dbyt air_rts                        ; D430
        .dbyt air_jump_kick                  ; D432
        .dbyt air_flying_kick                ; D434
        .dbyt air_jump_kick_deep             ; D436
        .dbyt air_flying_kick                ; D438
        .dbyt air_charge                     ; D43A
        .dbyt air_jump_kick_alias            ; D43C

; enemy_spin_frame_tbl: 4 sprite code / flip sets selected by phase 9,X (from $95CB)
enemy_spin_frame_tbl:
        .dbyt spin_frame_0                   ; D43E
        .dbyt spin_frame_1                   ; D440
        .dbyt spin_frame_2                   ; D442
        .dbyt spin_frame_3                   ; D444

; enemy_behaviour_remap: new behaviour = tbl[2,X & $0F] (values over 7 use entry 0); swaps 6 and 7 ($96F8)
enemy_behaviour_remap:
        .byte $00,$01,$02,$03,$04,$05,$07,$06 ; D446

; enemy_target_tbl: index = behaviour (2,X & $0F) 0-7; each sets the walk target 6,X / 7,X ($978C)
enemy_target_tbl:
        .dbyt target_player                  ; D44E
        .dbyt target_route_1                 ; D450
        .dbyt target_route_2                 ; D452
        .dbyt target_route_3                 ; D454
        .dbyt target_route_4                 ; D456
        .dbyt target_route_5                 ; D458
        .dbyt target_beside_player_a         ; D45A
        .dbyt target_beside_player_b         ; D45C

; ---- Waypoint lists for behaviours 1-5. Record = 2 bytes: target for field -$0C, target floor
; for field -$0A (copied to 6,X / 7,X at $97ED). Step = high nibble of 2,X, advanced before
; each load and wrapped below a limit, so entry 0 is used after a wrap. Each list holds one
; record more than the limit reaches (never used: the step is wrapped before it is read).
; enemy_path_1: 12 records reachable (limit $C0)
enemy_path_1:
        .byte $50,$60                        ; D45E
        .byte $10,$60                        ; D460
        .byte $10,$20                        ; D462
        .byte $50,$20                        ; D464
        .byte $A0,$60                        ; D466
        .byte $F0,$60                        ; D468
        .byte $A0,$A0                        ; D46A
        .byte $50,$A0                        ; D46C
        .byte $10,$A0                        ; D46E
        .byte $50,$60                        ; D470
        .byte $A0,$60                        ; D472
        .byte $F0,$20                        ; D474
        .byte $A0,$20                        ; D476

; enemy_path_2: 9 records reachable (limit $90)
enemy_path_2:
        .byte $A0,$60                        ; D478
        .byte $F0,$60                        ; D47A
        .byte $F0,$20                        ; D47C
        .byte $10,$20                        ; D47E
        .byte $10,$60                        ; D480
        .byte $50,$60                        ; D482
        .byte $10,$A0                        ; D484
        .byte $50,$A0                        ; D486
        .byte $A0,$A0                        ; D488
        .byte $F0,$A0                        ; D48A

; enemy_path_3: 13 records reachable (limit $D0)
enemy_path_3:
        .byte $50,$20                        ; D48C
        .byte $A0,$20                        ; D48E
        .byte $A0,$60                        ; D490
        .byte $A0,$A0                        ; D492
        .byte $F0,$A0                        ; D494
        .byte $F0,$60                        ; D496
        .byte $F0,$20                        ; D498
        .byte $A0,$60                        ; D49A
        .byte $50,$60                        ; D49C
        .byte $10,$20                        ; D49E
        .byte $10,$60                        ; D4A0
        .byte $10,$A0                        ; D4A2
        .byte $50,$A0                        ; D4A4
        .byte $50,$60                        ; D4A6

; enemy_path_4: 13 records reachable (limit $D0)
enemy_path_4:
        .byte $10,$A0                        ; D4A8
        .byte $50,$A0                        ; D4AA
        .byte $A0,$A0                        ; D4AC
        .byte $F0,$A0                        ; D4AE
        .byte $10,$60                        ; D4B0
        .byte $50,$60                        ; D4B2
        .byte $A0,$60                        ; D4B4
        .byte $F0,$60                        ; D4B6
        .byte $10,$20                        ; D4B8
        .byte $F0,$20                        ; D4BA
        .byte $F0,$60                        ; D4BC
        .byte $A0,$60                        ; D4BE
        .byte $50,$60                        ; D4C0
        .byte $10,$60                        ; D4C2

; enemy_path_5: 12 records reachable (limit $C0)
enemy_path_5:
        .byte $A0,$60                        ; D4C4
        .byte $A0,$20                        ; D4C6
        .byte $F0,$20                        ; D4C8
        .byte $F0,$60                        ; D4CA
        .byte $A0,$A0                        ; D4CC
        .byte $A0,$60                        ; D4CE
        .byte $50,$A0                        ; D4D0
        .byte $50,$60                        ; D4D2
        .byte $10,$A0                        ; D4D4
        .byte $10,$60                        ; D4D6
        .byte $10,$20                        ; D4D8
        .byte $50,$60                        ; D4DA
        .byte $50,$20                        ; D4DC

; enemy_vert_speed_tbl: velocity stored to ,X (axis of field -$0A), indexed by direction -3,X 0-3 ($984F)
enemy_vert_speed_tbl:
        .dbyt $0000,$0280,$0000,$0580        ; D4DE

; stage_tune_stub_tbl: sound request stub per stage (stage_in_loop 0-4). Its only reader is the
; routine at $9923, for which no caller is known.
stage_tune_stub_tbl:
        .dbyt snd_music_0a                   ; D4E6
        .dbyt snd_music_0f                   ; D4E8
        .dbyt snd_music_0e                   ; D4EA
        .dbyt snd_music_0c                   ; D4EC
        .dbyt snd_music_01                   ; D4EE

; boss_hit_check_tbl: hit test against the player, index = boss_state (boss_state) 0-6,
; +7 when boss_dir (facing) is non-zero; carry set = hit ($9A64)
boss_hit_check_tbl:
        .dbyt hitbox_body                    ; D4F0
        .dbyt hitbox_body_or_limb            ; D4F2
        .dbyt hitbox_body                    ; D4F4
        .dbyt hitbox_wide                    ; D4F6
        .dbyt hitbox_body                    ; D4F8
        .dbyt hitbox_body_or_limb            ; D4FA
        .dbyt hitbox_medium_wide             ; D4FC
        .dbyt hitbox_one_side                ; D4FE
        .dbyt hitbox_body_or_limb            ; D500
        .dbyt hitbox_one_side                ; D502
        .dbyt hitbox_wide                    ; D504
        .dbyt hitbox_one_side                ; D506
        .dbyt hitbox_body_or_limb            ; D508
        .dbyt hitbox_long_side               ; D50A

; orbit_quadrant_tbl: circular movement, one routine per quadrant 0D,X 0-3 ($9C55)
orbit_quadrant_tbl:
        .dbyt orbit_quadrant_0               ; D50C
        .dbyt orbit_quadrant_1               ; D50E
        .dbyt orbit_quadrant_2               ; D510
        .dbyt orbit_quadrant_3               ; D512

; sine_quadrant_tbl: oscillating movement, one routine per quadrant 7,X 0-3 ($9CFE)
sine_quadrant_tbl:
        .dbyt wave_quadrant_0                ; D514
        .dbyt wave_quadrant_1                ; D516
        .dbyt wave_quadrant_2                ; D518
        .dbyt wave_quadrant_3                ; D51A

; ---- difficulty_tbl: 7-byte records, index = difficulty_copy (difficulty) clamped to $1F ($9D4F).
; +0 formation of behaviour types (record number in formation_behaviour_tbl)
; +1 formation of attack types (record number in formation_attack_tbl)
; +3 attack wind-up count compared with 0D,X ($9330)
; +2, +4..+6 are zero in every record; no reader found
difficulty_tbl:
        .byte $00,$00,$00,$FF,$00,$00,$00    ; D51C
        .byte $00,$06,$00,$FF,$00,$00,$00    ; D523
        .byte $00,$05,$00,$FF,$00,$00,$00    ; D52A
        .byte $00,$07,$00,$FF,$00,$00,$00    ; D531
        .byte $00,$06,$00,$FF,$00,$00,$00    ; D538
        .byte $00,$07,$00,$7F,$00,$00,$00    ; D53F
        .byte $00,$08,$00,$3F,$00,$00,$00    ; D546
        .byte $01,$09,$00,$1F,$00,$00,$00    ; D54D
        .byte $01,$0A,$00,$3F,$00,$00,$00    ; D554
        .byte $01,$05,$00,$3F,$00,$00,$00    ; D55B
        .byte $02,$01,$00,$1F,$00,$00,$00    ; D562
        .byte $02,$02,$00,$1F,$00,$00,$00    ; D569
        .byte $02,$03,$00,$0F,$00,$00,$00    ; D570
        .byte $03,$0A,$00,$0F,$00,$00,$00    ; D577
        .byte $03,$06,$00,$0F,$00,$00,$00    ; D57E
        .byte $03,$07,$00,$0F,$00,$00,$00    ; D585
        .byte $04,$08,$00,$0F,$00,$00,$00    ; D58C
        .byte $04,$09,$00,$0F,$00,$00,$00    ; D593
        .byte $04,$0A,$00,$0F,$00,$00,$00    ; D59A
        .byte $05,$00,$00,$0F,$00,$00,$00    ; D5A1
        .byte $05,$07,$00,$0F,$00,$00,$00    ; D5A8
        .byte $05,$08,$00,$07,$00,$00,$00    ; D5AF
        .byte $06,$09,$00,$07,$00,$00,$00    ; D5B6
        .byte $06,$0A,$00,$07,$00,$00,$00    ; D5BD
        .byte $06,$00,$00,$07,$00,$00,$00    ; D5C4
        .byte $07,$07,$00,$07,$00,$00,$00    ; D5CB
        .byte $07,$08,$00,$0F,$00,$00,$00    ; D5D2
        .byte $07,$09,$00,$0F,$00,$00,$00    ; D5D9
        .byte $08,$0A,$00,$07,$00,$00,$00    ; D5E0
        .byte $08,$07,$00,$07,$00,$00,$00    ; D5E7
        .byte $08,$08,$00,$07,$00,$00,$00    ; D5EE
        .byte $09,$09,$00,$03,$00,$00,$00    ; D5F5

; 4 further records: not reachable through $9D4F (index capped at $1F); no other reader found
difficulty_tbl_unused:
        .byte $09,$0A,$00,$03,$00,$00,$00    ; D5FC
        .byte $09,$01,$00,$03,$00,$00,$00    ; D603
        .byte $09,$0A,$00,$03,$00,$00,$00    ; D60A
        .byte $09,$0A,$00,$03,$00,$00,$00    ; D611

; ---- formation_behaviour_tbl: 8-byte records. Byte k = number of enemy slots given
; behaviour k (2,X) 0-7, filled in order until all 3 or 5 slots are used ($7538).
formation_behaviour_tbl:
        .byte $01,$01,$00,$01,$00,$01,$01,$0F ; D618
        .byte $01,$01,$00,$00,$01,$01,$01,$0F ; D620
        .byte $01,$01,$00,$01,$00,$01,$01,$0F ; D628
        .byte $01,$01,$00,$01,$00,$01,$01,$0F ; D630
        .byte $01,$01,$00,$01,$00,$01,$01,$0F ; D638
        .byte $02,$01,$00,$01,$00,$01,$00,$0F ; D640
        .byte $02,$01,$00,$01,$00,$01,$00,$0F ; D648
        .byte $02,$01,$00,$01,$00,$01,$00,$0F ; D650
        .byte $02,$01,$00,$00,$01,$01,$01,$0F ; D658
        .byte $02,$01,$00,$00,$01,$01,$01,$0F ; D660

; ---- formation_attack_tbl: 7-byte records. Byte k = number of enemy slots given
; attack type k (3,X) 0-6, filled like formation_behaviour_tbl ($7577).
formation_attack_tbl:
        .byte $05,$00,$00,$00,$00,$00,$0F    ; D668
        .byte $00,$05,$00,$00,$00,$00,$0F    ; D66F
        .byte $00,$00,$05,$00,$00,$00,$0F    ; D676
        .byte $00,$00,$00,$05,$00,$00,$0F    ; D67D
        .byte $00,$00,$00,$00,$05,$00,$0F    ; D684
        .byte $00,$00,$00,$00,$00,$05,$0F    ; D68B
        .byte $03,$00,$00,$00,$00,$02,$0F    ; D692
        .byte $01,$02,$00,$00,$00,$02,$0F    ; D699
        .byte $00,$03,$00,$00,$00,$02,$0F    ; D6A0
        .byte $00,$01,$02,$00,$01,$01,$0F    ; D6A7
        .byte $00,$02,$03,$00,$01,$00,$0F    ; D6AE
        .byte $00,$00,$00,$00,$00,$00,$0F    ; D6B5
        .byte $00,$00,$00,$00,$00,$00,$0F    ; D6BC
        .byte $00,$00,$00,$00,$00,$00,$0F    ; D6C3
        .byte $00,$00,$00,$00,$00,$00,$0F    ; D6CA
        .byte $00,$00,$00,$00,$00,$00,$0F    ; D6D1

; enemy_walk_speed_tbl: 16-bit speed per difficulty difficulty (+5 when 4,X >= $0A), capped at $1F ($985B)
enemy_walk_speed_tbl:
        .dbyt $0090,$00A0,$00B0,$00C0,$00B0,$00B0,$00C0,$00D0 ; D6D8
        .dbyt $00F0,$00C0,$00D0,$00E0,$00F0,$0100,$00B0,$00C0 ; D6E8
        .dbyt $00D0,$00E0,$0100,$0100,$0110,$0120,$0130,$0140 ; D6F8
        .dbyt $0140,$0140,$0140,$0140,$0140,$0150,$0160,$0170 ; D708

; 4 words past the $1F cap: no reader found
enemy_walk_speed_unused:
        .dbyt $0180,$0190,$01A0,$01B0        ; D718

; attack_rate_mask_tbl: mask ANDed with frame counter frame_count_lo; the launch routine acts only on 0.
; Index capped at $1F. $B373 (boss) indexes it with the difficulty (difficulty); $B095 (enemies)
; indexes it with boss_state (boss_state) after testing difficulty >= 6 (probably meant difficulty). At runtime this is the 5th enemy slot state when no boss is present.
attack_rate_mask_tbl:
        .byte $FF,$FF,$7F,$7F,$3F,$7F,$3F,$3F,$1F,$1F,$3F,$3F,$3F,$1F,$1F,$3F ; D720
        .byte $1F,$1F,$1F,$0F,$3F,$1F,$0F,$1F,$0F,$0F,$0F,$07,$07,$07,$07,$03 ; D730

; ---- Boss state tables (code pointers). X = boss_ctl_ix; state = -$0F,X, step = -$0D,X.
; boss_state_tbl: states 0-11 ($9D74)
boss_state_tbl:
        .dbyt boss_idle                      ; D740
        .dbyt boss_st_approach               ; D742
        .dbyt boss_st_dodge                  ; D744
        .dbyt boss_st_strike_a               ; D746
        .dbyt boss_st_jump_up                ; D748
        .dbyt boss_st_jump_kick              ; D74A
        .dbyt boss_st_strike_b               ; D74C
        .dbyt boss_idle                      ; D74E
        .dbyt boss_st_defeated               ; D750
        .dbyt boss_st_weapon_a               ; D752
        .dbyt boss_st_long_jump              ; D754
        .dbyt boss_st_weapon_b               ; D756

; boss_st1_step_tbl: steps of state 1
boss_st1_step_tbl:
        .dbyt approach_init                  ; D758
        .dbyt approach_walk                  ; D75A
        .dbyt approach_recover               ; D75C

; boss_st2_step_tbl: steps of state 2
boss_st2_step_tbl:
        .dbyt dodge_init                     ; D75E
        .dbyt dodge_move                     ; D760

; boss_st3_step_tbl: steps of state 3
boss_st3_step_tbl:
        .dbyt strike_a_init                  ; D762
        .dbyt strike_a_wait                  ; D764

; boss_st4_step_tbl: steps of state 4
boss_st4_step_tbl:
        .dbyt boss_jump_init                 ; D766
        .dbyt boss_jump_fall                 ; D768

; boss_st5_step_tbl: steps of state 5
boss_st5_step_tbl:
        .dbyt jump_kick_init                 ; D76A
        .dbyt jump_kick_fly                  ; D76C

; boss_st6_step_tbl: steps of state 6
boss_st6_step_tbl:
        .dbyt strike_b_init                  ; D76E
        .dbyt strike_b_wait                  ; D770

; boss_st7_step_tbl: steps of the handler entered from $919F when boss_state = 7
boss_st7_step_tbl:
        .dbyt hurt_init                      ; D772
        .dbyt hurt_slide                     ; D774
        .dbyt hurt_shake                     ; D776

; boss_st8_step_tbl: steps of state 8
boss_st8_step_tbl:
        .dbyt defeated_init                  ; D778
        .dbyt defeated_fly                   ; D77A

; boss_st9_step_tbl: steps of state 9
boss_st9_step_tbl:
        .dbyt weapon_a_frame0                ; D77C
        .dbyt weapon_a_frame1                ; D77E
        .dbyt weapon_a_frame2                ; D780
        .dbyt weapon_a_end                   ; D782

; boss_part_attr_tbl: per stage (stage_in_loop), ORed into the attribute of the parts from boss_st9_parts / boss_st11_parts; all zero
boss_part_attr_tbl:
        .byte $00,$00,$00,$00,$00            ; D784

; ---- boss_st9_parts: 3 records x 3 bytes = sprite codes of 3 extra parts (boss flame), 0 = part off.
; Record B*3 is read at $A0C0. $A0EC and $A100 pass B = 1 and 2; the first pass ($A065 after
; $A061) does not load Y, so record 0 is never addressed through this label (original slip).
boss_st9_parts:
        .byte $65,$00,$00                    ; D789
        .byte $76,$77,$00                    ; D78C
        .byte $76,$2B,$77                    ; D78F

; boss_st10_step_tbl: steps of state 10
boss_st10_step_tbl:
        .dbyt long_jump_init                 ; D792
        .dbyt long_jump_fly                  ; D794

; boss_st11_step_tbl: steps of state 11
boss_st11_step_tbl:
        .dbyt weapon_b_frame0                ; D796
        .dbyt weapon_b_frame1                ; D798
        .dbyt weapon_b_frame2                ; D79A
        .dbyt weapon_b_end                   ; D79C

; boss_st11_parts: same record format as boss_st9_parts, records 0-2 ($A187, $A20A, $A21E)
boss_st11_parts:
        .byte $4F,$00,$00                    ; D79E
        .byte $52,$4F,$00                    ; D7A1
        .byte $52,$52,$4F                    ; D7A4

; ---- boss_pose_ptr_tbl: one pose set per boss, index = (4,Y & $7F) - $0A ($A24D).
; Pose set: 5 poses (3,X 0-4) x 12 bytes = two 6-byte records (second used when -3,X is
; non-zero). Record: +0..+4 sprite codes stored to -8,X  $18,X  -8,Y  $18,Y  $38,X
; ($33 = blank, that part is switched off); +5 offset added to -$0C,X giving $30,X / $34,X.
boss_pose_ptr_tbl:
        .dbyt boss_pose_set_0                ; D7A7
        .dbyt boss_pose_set_1                ; D7A9
        .dbyt boss_pose_set_2                ; D7AB
        .dbyt boss_pose_set_3                ; D7AD
        .dbyt boss_pose_set_4                ; D7AF

; boss_pose_set_0: stage_in_loop 0
boss_pose_set_0:
        .byte $B9,$B1,$B8,$B0,$33,$10        ; D7B1
        .byte $B8,$B0,$B9,$B1,$33,$E0        ; D7B7
        .byte $BD,$B5,$BC,$B4,$B6,$10        ; D7BD
        .byte $BC,$B4,$BD,$B5,$B6,$E0        ; D7C3
        .byte $BF,$33,$BE,$33,$33,$10        ; D7C9
        .byte $BE,$33,$BF,$33,$33,$10        ; D7CF
        .byte $A9,$A1,$A8,$A0,$33,$10        ; D7D5
        .byte $A8,$A0,$A9,$A1,$33,$E0        ; D7DB
        .byte $BB,$B3,$BA,$B2,$33,$10        ; D7E1
        .byte $BA,$B2,$BB,$B3,$33,$E0        ; D7E7

; boss_pose_set_1: stage_in_loop 1
boss_pose_set_1:
        .byte $9B,$93,$9A,$92,$33,$10        ; D7ED
        .byte $9A,$92,$9B,$93,$33,$E0        ; D7F3
        .byte $C9,$C1,$C8,$C0,$C2,$10        ; D7F9
        .byte $C8,$C0,$C9,$C1,$C2,$E0        ; D7FF
        .byte $CB,$33,$CA,$33,$33,$10        ; D805
        .byte $CA,$33,$CB,$33,$33,$10        ; D80B
        .byte $9F,$97,$9E,$96,$33,$10        ; D811
        .byte $9E,$96,$9F,$97,$33,$E0        ; D817
        .byte $9D,$95,$9C,$94,$33,$10        ; D81D
        .byte $9C,$94,$9D,$95,$33,$E0        ; D823

; boss_pose_set_2: stage_in_loop 2
boss_pose_set_2:
        .byte $DB,$D3,$DA,$D2,$33,$10        ; D829
        .byte $DA,$D2,$DB,$D3,$33,$E0        ; D82F
        .byte $DF,$D7,$DE,$D6,$C3,$10        ; D835
        .byte $DE,$D6,$DF,$D7,$C3,$E0        ; D83B
        .byte $F1,$33,$F0,$33,$33,$10        ; D841
        .byte $F0,$33,$F1,$33,$33,$10        ; D847
        .byte $E9,$E1,$E8,$E0,$33,$10        ; D84D
        .byte $E8,$E0,$E9,$E1,$33,$E0        ; D853
        .byte $DD,$D5,$DC,$D4,$33,$10        ; D859
        .byte $DC,$D4,$DD,$D5,$33,$E0        ; D85F

; boss_pose_set_4: stage_in_loop 4
boss_pose_set_4:
        .byte $69,$61,$68,$60,$33,$10        ; D865
        .byte $68,$60,$69,$61,$33,$E0        ; D86B
        .byte $6B,$63,$6A,$62,$64,$10        ; D871
        .byte $6A,$62,$6B,$63,$64,$E0        ; D877
        .byte $6D,$33,$6C,$33,$33,$10        ; D87D
        .byte $6C,$33,$6D,$33,$33,$10        ; D883
        .byte $7D,$75,$7C,$74,$33,$10        ; D889
        .byte $7C,$74,$7D,$75,$33,$E0        ; D88F
        .byte $6F,$67,$6E,$66,$33,$10        ; D895
        .byte $6E,$66,$6F,$67,$33,$E0        ; D89B

; boss_pose_set_3: stage_in_loop 3
boss_pose_set_3:
        .byte $FB,$F3,$FA,$F2,$33,$10        ; D8A1
        .byte $FA,$F2,$FB,$F3,$33,$E0        ; D8A7
        .byte $49,$41,$48,$40,$B7,$10        ; D8AD
        .byte $48,$40,$49,$41,$B7,$E0        ; D8B3
        .byte $F9,$33,$F8,$33,$33,$10        ; D8B9
        .byte $F8,$33,$F9,$33,$33,$10        ; D8BF
        .byte $FF,$F7,$FE,$F6,$33,$10        ; D8C5
        .byte $FE,$F6,$FF,$F7,$33,$E0        ; D8CB
        .byte $FD,$F5,$FC,$F4,$33,$10        ; D8D1
        .byte $FC,$F4,$FD,$F5,$33,$E0        ; D8D7

; boss_action_range_tbl: 6 records {min, max, new state}; chosen by |boss - player| along -$0C ($A381)
boss_action_range_tbl:
        .byte $01,$14,$06                    ; D8DD
        .byte $15,$24,$01                    ; D8E0
        .byte $25,$29,$09                    ; D8E3
        .byte $2A,$31,$05                    ; D8E6
        .byte $32,$36,$09                    ; D8E9
        .byte $37,$40,$05                    ; D8EC

; boss_counter_range_tbl: 3 records {min, max, state}; the record whose state (2,3,4) matches
; the request picked from pl_action is taken if the distance is in range ($A34B)
boss_counter_range_tbl:
        .byte $27,$2C,$02                    ; D8EF
        .byte $2D,$34,$03                    ; D8F2
        .byte $35,$3F,$04                    ; D8F5

; door_state_tbl: handler per state byte ,U of the two objects at spawner_records ($A452)
door_state_tbl:
        .dbyt door_idle                      ; D8F8
        .dbyt door_open                      ; D8FA
        .dbyt door_wait_slot                 ; D8FC
        .dbyt door_blink                     ; D8FE
        .dbyt door_close                     ; D900
        .dbyt door_cooldown                  ; D902

; door_gfx_b_ptr_tbl: per stage (stage_x2 = stage*2); drawn at $A52B after the enemy has come out (closed door)
door_gfx_b_ptr_tbl:
        .dbyt door_gfx_b_0                   ; D904
        .dbyt door_gfx_b_1                   ; D906
        .dbyt door_gfx_b_2                   ; D908
        .dbyt door_gfx_b_3                   ; D90A
        .dbyt door_gfx_b_4                   ; D90C

; ---- Door tile blocks: rows of tile codes (row width = 8,U), ended by a 0 byte ($A560)
door_gfx_b_4:
        .byte $96,$A6,$B6,$C6                ; D90E
        .byte $86,$F9,$F9,$F9                ; D912
        .byte $96,$A6,$B6,$C6                ; D916
        .byte $00                            ; D91A
door_gfx_b_3:
        .byte $8D,$9D,$9D,$9D                ; D91B
        .byte $8E,$9E,$AE,$9E                ; D91F
        .byte $8D,$9D,$9D,$9D                ; D923
        .byte $00                            ; D927
door_gfx_b_2:
        .byte $88,$88,$88,$98                ; D928
        .byte $A8,$A8,$A8,$A8                ; D92C
        .byte $88,$88,$88,$98                ; D930
        .byte $00                            ; D934
door_gfx_b_1:
        .byte $32,$0E,$1E,$2F                ; D935
        .byte $32,$0F,$1F,$3F                ; D939
        .byte $32,$0E,$1E,$2F                ; D93D
        .byte $00                            ; D941
door_gfx_b_0:
        .byte $83,$93,$93,$B3                ; D942
        .byte $84,$94,$A4,$B4                ; D946
        .byte $83,$93,$93,$B3                ; D94A
        .byte $00                            ; D94E

; door_gfx_a_ptr_tbl: per stage; drawn at $A45B before the enemy comes out (open door)
door_gfx_a_ptr_tbl:
        .dbyt door_gfx_a_0                   ; D94F
        .dbyt door_gfx_a_1                   ; D951
        .dbyt door_gfx_a_2                   ; D953
        .dbyt door_gfx_a_3                   ; D955
        .dbyt door_gfx_a_4                   ; D957
door_gfx_a_4:
        .byte $C8,$D8,$E8,$F8                ; D959
        .byte $B8,$10,$10,$10                ; D95D
        .byte $C8,$D8,$E8,$F8                ; D961
        .byte $00                            ; D965
door_gfx_a_3:
        .byte $EC,$FC,$FC,$FC                ; D966
        .byte $DD,$10,$10,$10                ; D96A
        .byte $EC,$FC,$FC,$FC                ; D96E
        .byte $00                            ; D972
door_gfx_a_2:
        .byte $B8,$B8,$B8,$C8                ; D973
        .byte $FF,$FF,$FF,$FF                ; D977
        .byte $B8,$B8,$B8,$C8                ; D97B
        .byte $00                            ; D97F
door_gfx_a_1:
        .byte $32,$0D,$1D,$2F                ; D980
        .byte $32,$FF,$FF,$FF                ; D984
        .byte $32,$0D,$1D,$2F                ; D988
        .byte $00                            ; D98C
door_gfx_a_0:
        .byte $86,$96,$96,$97                ; D98D
        .byte $87,$FF,$FF,$FF                ; D991
        .byte $86,$96,$96,$97                ; D995
        .byte $00                            ; D999

; time_warning_state_tbl: handlers indexed by time_warning_step ($A588); enabled by hurry_active when the stage timer stage_timer reaches $0280 (time warning)
time_warning_state_tbl:
        .dbyt warning_init                   ; D99A
        .dbyt warning_enter                  ; D99C
        .dbyt warning_leave                  ; D99E

; time_warning_init_tbl: 2 records {value for -$10, -$0C and 4,X ; value for -8,X} ($A58A)
time_warning_init_tbl:
        .byte $F7,$22                        ; D9A0
        .byte $07,$2A                        ; D9A2

; time_warning_tune_tbl: per stage (stage_x2) tune request stub, called when a game is active ($A5B2)
time_warning_tune_tbl:
        .dbyt snd_music_0a_tempo7            ; D9A4
        .dbyt snd_music_0f_tempo7            ; D9A6
        .dbyt snd_music_0e_tempo4            ; D9A8
        .dbyt snd_music_0c_tempo7            ; D9AA
        .dbyt snd_music_01_tempo6            ; D9AC

; enemy_count_tile_tbl: tile for the remainder (enemies_left mod 3) of the enemy count display (enemies left) ($A5FD)
enemy_count_tile_tbl:
        .byte $10,$6F,$5F                    ; D9AE

; ---- Sound request strings: request bytes queued in order by snd_request ($AE6E);
; bit 7 marks the last one and is stripped. Request values: see sfx_stream_table.
sreq_stop:
        .byte $80                            ; D9B1
sreq_sfx_05:
        .byte $85                            ; D9B2
sreq_sfx_12:
        .byte $92                            ; D9B3
sreq_sfx_07:
        .byte $87                            ; D9B4
sreq_stop_sfx_01:
        .byte $00,$81                        ; D9B5
sreq_sfx_03:
        .byte $83                            ; D9B7
sreq_stop_sfx_02:
        .byte $00,$82                        ; D9B8
sreq_sfx_0a:
        .byte $8A                            ; D9BA
sreq_sfx_06:
        .byte $86                            ; D9BB
sreq_sfx_09:
        .byte $89                            ; D9BC
sreq_sfx_10:
        .byte $90                            ; D9BD
sreq_sfx_0b:
        .byte $8B                            ; D9BE
sreq_sfx_07_b:
        .byte $87                            ; D9BF
sreq_sfx_0e:
        .byte $8E                            ; D9C0
sreq_sfx_15:
        .byte $95                            ; D9C1
sreq_sfx_16:
        .byte $96                            ; D9C2
sreq_sfx_08:
        .byte $88                            ; D9C3
sreq_sfx_0d:
        .byte $8D                            ; D9C4
sreq_sfx_04:
        .byte $84                            ; D9C5
sreq_sfx_0c:
        .byte $8C                            ; D9C6
sreq_sfx_14:
        .byte $94                            ; D9C7
sreq_sfx_0f:
        .byte $8F                            ; D9C8
sreq_sfx_17:
        .byte $97                            ; D9C9
sreq_stop_song_6:
        .byte $00,$C6                        ; D9CA
sreq_stop_song_8:
        .byte $00,$C8                        ; D9CC
sreq_song_4:
        .byte $C4                            ; D9CE
sreq_song_d:
        .byte $CD                            ; D9CF
sreq_song_9:
        .byte $C9                            ; D9D0
sreq_song_a:
        .byte $CA                            ; D9D1
sreq_song_f:
        .byte $CF                            ; D9D2
sreq_song_e:
        .byte $CE                            ; D9D3
sreq_song_c:
        .byte $CC                            ; D9D4
sreq_song_1:
        .byte $C1                            ; D9D5
sreq_song_a_tick7:
        .byte $4A,$A7                        ; D9D6
sreq_song_f_tick7:
        .byte $4F,$A7                        ; D9D8
sreq_song_e_tick4:
        .byte $4E,$A4                        ; D9DA
sreq_song_c_tick7:
        .byte $4C,$A7                        ; D9DC
sreq_song_1_tick6:
        .byte $41,$A6                        ; D9DE

; ---- floor_seg_ptr_tbl: per stage (stage_x2 = stage*2), read by the floor test at $AFDC.
; List: 5-byte records {floor height, left (16 bit), right (16 bit)}, height 0 ends the list.
; left/right are compared with the object position (field -$0C) plus scroll camera_x; a record
; matches when the height is 0..$0C above field -$0A minus 1.
floor_seg_ptr_tbl:
        .dbyt floor_segs_stage0              ; D9E0
        .dbyt floor_segs_stage1              ; D9E2
        .dbyt floor_segs_stage2              ; D9E4
        .dbyt floor_segs_stage3              ; D9E6
        .dbyt floor_segs_stage4              ; D9E8
floor_segs_stage4:
        .byte $A0,$00,$00,$00,$8B            ; D9EA
        .byte $A0,$00,$AD,$01,$5F            ; D9EF
        .byte $60,$00,$00,$00,$23            ; D9F4
        .byte $60,$00,$3D,$01,$5F            ; D9F9
        .byte $20,$00,$01,$01,$5F            ; D9FE
        .byte $00                            ; DA03
floor_segs_stage3:
        .byte $A0,$00,$01,$00,$7A            ; DA04
        .byte $A0,$00,$A2,$01,$5F            ; DA09
        .byte $60,$00,$01,$01,$5F            ; DA0E
        .byte $20,$00,$01,$01,$5F            ; DA13
        .byte $00                            ; DA18
floor_segs_stage2:
        .byte $A0,$00,$42,$01,$06            ; DA19
        .byte $60,$00,$01,$00,$8B            ; DA1E
        .byte $60,$00,$BD,$01,$5F            ; DA23
        .byte $20,$00,$01,$01,$5F            ; DA28
        .byte $00                            ; DA2D
floor_segs_stage1:
        .byte $A0,$00,$1A,$00,$E4            ; DA2E
        .byte $60,$00,$0A,$00,$F7            ; DA33
        .byte $60,$01,$0C,$01,$5F            ; DA38
        .byte $20,$00,$01,$01,$5F            ; DA3D
        .byte $00                            ; DA42
floor_segs_stage0:
        .byte $A0,$00,$01,$00,$3A            ; DA43
        .byte $A0,$00,$56,$01,$5F            ; DA48
        .byte $60,$00,$01,$01,$5F            ; DA4D
        .byte $20,$00,$01,$01,$5F            ; DA52
        .byte $00                            ; DA57

; boss_throw_anim_ptr_tbl: index = 4,X - $0A, data passed to $664E when the boss launches the
; object at $33A0 (animation list, one entry per side) ($B43B)
boss_throw_anim_ptr_tbl:
        .dbyt boss_throw_anim_type10_tbl     ; DA58
        .dbyt boss_throw_anim_type11_tbl     ; DA5A
        .dbyt boss_throw_anim_type12_tbl     ; DA5C
        .dbyt boss_throw_anim_type13_tbl     ; DA5E
        .dbyt boss_throw_anim_type14_tbl     ; DA60

; sine_tbl: quarter wave, 64 entries 0..$FF. Code uses tbl[a] and tbl[$3F-a] as the two axes.
sine_tbl:
        .byte $00,$01,$06,$0D,$13,$19,$1F,$26,$2C,$32,$38,$3E,$44,$4A,$50,$56 ; DA62
        .byte $5C,$62,$68,$6D,$73,$79,$7E,$84,$89,$8E,$93,$99,$9E,$A2,$A7,$AC ; DA72
        .byte $B1,$B5,$B9,$BE,$C2,$C6,$CA,$CE,$D1,$D5,$D8,$DC,$DF,$E2,$E5,$E7 ; DA82
        .byte $EA,$ED,$EF,$F1,$F3,$F5,$F7,$F8,$FA,$FB,$FC,$FD,$FE,$FF,$FF,$FF ; DA92
msg_this_software:
        .dbyt $3F0A                          ; DAA2
        .byte $54,$48,$49,$53,$40,$53,$4F,$46,$54,$57,$41,$52,$45,$40,$49,$53,$3F ; DAA4
msg_original_product:
        .dbyt $3F2C                          ; DAB5
        .byte $41,$4E,$40,$4F,$52,$49,$47,$49,$4E,$41,$4C,$40,$50,$52,$4F,$44,$55,$43,$54,$3F ; DAB7
msg_of_konami:
        .dbyt $3E8E                          ; DACB
        .byte $4F,$46,$40,$4B,$4F,$4E,$41,$4D,$49,$3F ; DACD
boss_intro_table:
        .dbyt boss_intro_start               ; DAD7
        .dbyt boss_intro_bonus               ; DAD9
        .dbyt boss_intro_clear_effects       ; DADB
        .dbyt boss_intro_set_delay           ; DADD
        .dbyt boss_intro_setup               ; DADF
