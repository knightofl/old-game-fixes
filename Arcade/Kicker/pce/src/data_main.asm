; data_main - banks 1-5 at $4000-$DFFF, starts at $C825
        .segment "GAME"

; Starting lives by DSW2 bits 0-1 (613C -> start_lives, copied to lives). Also shown by test mode (B6A8).
dsw_lives_tbl:
        .byte $02,$03,$05,$07                ; C825

; Bonus life settings, 4 records of 7 bytes, selected by DSW2 bits 3-4 (614B-6171).
; +0    flag -> extend_repeat_flag (non-zero: a repeating bonus exists, 7416)
; +1..3 first bonus score, BCD -> extend_first/4A/4B
; +4..6 repeat interval, BCD -> extend_step/47/48
; Scores are the upper bytes of the 4-byte BCD score: 00 03 00 is shown as 30000.
dsw_bonus_tbl:
        .byte $01,$00,$03,$00,$00,$07,$00    ; C829
        .byte $01,$00,$04,$00,$00,$08,$00    ; C830
        .byte $00,$00,$04,$00,$00,$00,$00    ; C837
        .byte $00,$00,$05,$00,$00,$00,$00    ; C83E

; Coinage for DSW1 low nibble (6120, test mode B637): 16 x (coins needed, credits given) -> coin1_rate/27.
; Used by the coin counter count_coin. Credits byte $FF (entry 15) = free play (6118 sets free_play).
coinage_a_tbl:
        .byte $01,$01                        ; C845
        .byte $01,$02                        ; C847
        .byte $01,$03                        ; C849
        .byte $01,$04                        ; C84B
        .byte $01,$05                        ; C84D
        .byte $01,$06                        ; C84F
        .byte $01,$07                        ; C851
        .byte $02,$01                        ; C853
        .byte $02,$03                        ; C855
        .byte $02,$05                        ; C857
        .byte $03,$01                        ; C859
        .byte $03,$02                        ; C85B
        .byte $03,$04                        ; C85D
        .byte $04,$01                        ; C85F
        .byte $04,$03                        ; C861
        .byte $01,$FF                        ; C863

; Coinage for DSW1 high nibble (612E, B64D): same format as coinage_a_tbl -> coin2_rate/2C.
; Entry 15 ($FF,$00): test mode treats the negative first byte as a special case (B652 -> B680).
coinage_b_tbl:
        .byte $01,$01                        ; C865
        .byte $01,$02                        ; C867
        .byte $01,$03                        ; C869
        .byte $01,$04                        ; C86B
        .byte $01,$05                        ; C86D
        .byte $01,$06                        ; C86F
        .byte $01,$07                        ; C871
        .byte $02,$01                        ; C873
        .byte $02,$03                        ; C875
        .byte $02,$05                        ; C877
        .byte $03,$01                        ; C879
        .byte $03,$02                        ; C87B
        .byte $03,$04                        ; C87D
        .byte $04,$01                        ; C87F
        .byte $04,$03                        ; C881
        .byte $FF,$00                        ; C883

; Starting difficulty level by DSW2 bits 5-6 (617C -> start_difficulty, copied to difficulty_level at game start).
dsw_rank_tbl:
        .byte $00,$04,$06,$0A                ; C885

; Main-loop task handlers, 15 entries. A task queue entry is (task number, argument in B).
; (00_common declares $30 bytes; the table is 30 decimal = $1E bytes and default_hiscores follows.)
task_table:
        .dbyt task_clear_screen              ; C889
        .dbyt task_print_string              ; C88B
        .dbyt task_set_text_attr             ; C88D
        .dbyt task_set_digit_attr            ; C88F
        .dbyt task_add_score                 ; C891
        .dbyt task_reset_score               ; C893
        .dbyt task_draw_score                ; C895
        .dbyt task7_stray_terminator         ; C897
        .dbyt task_draw_stage                ; C899
        .dbyt task_draw_lives                ; C89B
        .dbyt task_draw_credits              ; C89D
        .dbyt task_draw_lives                ; C89F
        .dbyt task_draw_step_number          ; C8A1
        .dbyt task_draw_ranking              ; C8A3
        .dbyt task_draw_bonus_info           ; C8A5

; Default ranking table, 8 records of 8 bytes, copied to ranking_table at boot (60D3).
; +0..2 initials as tile codes (ASCII - $30; $11 = 'A')
; +3    step (stage) reached, 0-based (displayed +1 by draw_ranking_step)
; +4..7 score, 4 bytes BCD. The first record's score also seeds the high score (60EE).
default_hiscores:
        .byte $1D,$2C,$1F,$01,$00,$02,$58,$00 ; C8A7
        .byte $23,$2C,$1F,$01,$00,$02,$22,$00 ; C8AF
        .byte $1D,$2C,$1F,$00,$00,$01,$95,$00 ; C8B7
        .byte $1D,$2C,$1E,$00,$00,$01,$38,$00 ; C8BF
        .byte $23,$2C,$22,$00,$00,$01,$30,$00 ; C8C7
        .byte $29,$2C,$18,$00,$00,$01,$20,$00 ; C8CF
        .byte $1E,$2C,$1B,$00,$00,$01,$10,$00 ; C8D7
        .byte $29,$2C,$1F,$00,$00,$01,$00,$00 ; C8DF

; IRQ dispatch by main_state (623C): 0 = init, 1 = attract, 2 = game. (3 = test mode, handled earlier.)
main_state_tbl:
        .dbyt state_init                     ; C8E7
        .dbyt state_attract                  ; C8E9
        .dbyt state_game                     ; C8EB

; Attract mode dispatch by attract_state (6364).
attract_state_tbl:
        .dbyt attract_init                   ; C8ED
        .dbyt attract_title                  ; C8EF
        .dbyt attract_demo                   ; C8F1
        .dbyt attract_ranking                ; C8F3

; attract_state 1 steps by sub_state (63E0).
title_step_tbl:
        .dbyt title_clear_screen             ; C8F5
        .dbyt title_draw_logo                ; C8F7
        .dbyt title_prompt_coin              ; C8F9
        .dbyt title_wait_check_secret        ; C8FB
        .dbyt title_press_start              ; C8FD

; Title logo, 5 text rows of 28 raw tile codes ($10 = blank), drawn by draw_title_logo from video RAM $3FA4.
title_logo_tiles:
        .byte $10,$10,$32,$33,$34,$35,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$89,$8A,$8B,$8C,$10,$10,$10,$10,$10,$10,$10 ; C8FF
        .byte $10,$10,$42,$43,$44,$45,$36,$37,$38,$39,$10,$3B,$3C,$3D,$3E,$CB,$CC,$99,$9A,$9B,$9C,$9D,$9E,$9F,$C9,$10,$10,$10 ; C91B
        .byte $10,$10,$62,$63,$64,$65,$46,$47,$48,$49,$4A,$4B,$4C,$4D,$4E,$DB,$DC,$A9,$AA,$AB,$AC,$AD,$AE,$AF,$D9,$10,$10,$10 ; C937
        .byte $6A,$6A,$7A,$7B,$7C,$7D,$7E,$7F,$3A,$59,$5A,$5B,$5C,$5D,$5E,$EB,$EC,$B9,$BA,$BB,$BC,$BD,$BE,$BF,$E9,$CA,$DA,$EA ; C953
        .byte $10,$10,$10,$10,$67,$78,$79,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$8D,$8E,$8F,$10,$10,$10,$10,$10,$10 ; C96F

; Colour RAM bytes for title_logo_tiles, same 5 x 28 layout (bit6 = tile code bit 8).
title_logo_attrs:
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$40,$40,$40,$40,$00,$00,$00,$00,$00,$00,$00 ; C98B
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$00,$00,$00 ; C9A7
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$00,$00,$00 ; C9C3
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40 ; C9DF
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$40,$40,$40,$00,$00,$00,$00,$00,$00 ; C9FB

; Task list for post_task_list: (task, argument) pairs, ended by $FF. Title screen (6405).
title_task_list:
        .byte $03,$00                        ; CA17
        .byte $0E,$00                        ; CA19
        .byte $02,$00                        ; CA1B
        .byte $01,$07                        ; CA1D
        .byte $01,$0A                        ; CA1F
        .byte $03,$00                        ; CA21
        .byte $0A,$00                        ; CA23
        .byte $FF                            ; CA25

; attract_state 2 steps by sub_state (6517): attract-mode demonstration play.
demo_step_tbl:
        .dbyt demo_clear_screen              ; CA26
        .dbyt demo_setup                     ; CA28
        .dbyt game_stage_intro               ; CA2A
        .dbyt game_round_init                ; CA2C
        .dbyt game_play                      ; CA2E
        .dbyt game_stage_clear               ; CA30
        .dbyt game_death                     ; CA32
        .dbyt demo_end                       ; CA34

; Recorded input for the demonstration (pointer set at 6533, consumed at 6E9B).
; Records of 2 bytes: (input bits in P1 port layout -> ctrl_play, duration in frames -> demo_input_timer).
; Bits: 0 left, 1 right, 2 up, 3 down, 4 button1, 5 button2 (MAME port layout).
demo_input_tbl:
        .byte $00,$1F                        ; CA36
        .byte $01,$20                        ; CA38
        .byte $00,$1C                        ; CA3A
        .byte $04,$10                        ; CA3C
        .byte $00,$03                        ; CA3E
        .byte $10,$13                        ; CA40
        .byte $00,$07                        ; CA42
        .byte $02,$05                        ; CA44
        .byte $22,$10                        ; CA46
        .byte $02,$0E                        ; CA48
        .byte $22,$0A                        ; CA4A
        .byte $32,$15                        ; CA4C
        .byte $02,$13                        ; CA4E
        .byte $00,$02                        ; CA50
        .byte $01,$04                        ; CA52
        .byte $11,$0F                        ; CA54
        .byte $01,$22                        ; CA56
        .byte $00,$02                        ; CA58
        .byte $08,$1F                        ; CA5A
        .byte $00,$01                        ; CA5C
        .byte $01,$07                        ; CA5E
        .byte $11,$0C                        ; CA60
        .byte $10,$03                        ; CA62
        .byte $00,$02                        ; CA64
        .byte $02,$18                        ; CA66
        .byte $22,$12                        ; CA68
        .byte $02,$1C                        ; CA6A
        .byte $00,$03                        ; CA6C
        .byte $10,$11                        ; CA6E
        .byte $00,$0E                        ; CA70
        .byte $04,$11                        ; CA72
        .byte $00,$0B                        ; CA74
        .byte $10,$14                        ; CA76
        .byte $00,$18                        ; CA78
        .byte $04,$0B                        ; CA7A
        .byte $00,$1E                        ; CA7C
        .byte $08,$05                        ; CA7E
        .byte $18,$11                        ; CA80
        .byte $08,$07                        ; CA82
        .byte $00,$1A                        ; CA84
        .byte $02,$09                        ; CA86
        .byte $00,$06                        ; CA88
        .byte $01,$03                        ; CA8A
        .byte $00,$03                        ; CA8C
        .byte $02,$11                        ; CA8E
        .byte $00,$01                        ; CA90
        .byte $08,$1B                        ; CA92
        .byte $00,$03                        ; CA94
        .byte $01,$27                        ; CA96
        .byte $11,$0F                        ; CA98
        .byte $01,$19                        ; CA9A
        .byte $00,$02                        ; CA9C
        .byte $04,$10                        ; CA9E
        .byte $00,$16                        ; CAA0
        .byte $01,$19                        ; CAA2
        .byte $00,$02                        ; CAA4
        .byte $04,$0B                        ; CAA6
        .byte $00,$1B                        ; CAA8
        .byte $08,$1B                        ; CAAA
        .byte $00,$01                        ; CAAC
        .byte $01,$34                        ; CAAE
        .byte $00,$18                        ; CAB0
        .byte $01,$18                        ; CAB2
        .byte $00,$0B                        ; CAB4
        .byte $02,$16                        ; CAB6
        .byte $00,$03                        ; CAB8
        .byte $01,$17                        ; CABA
        .byte $00,$20                        ; CABC
        .byte $01,$04                        ; CABE
        .byte $11,$0B                        ; CAC0
        .byte $10,$03                        ; CAC2
        .byte $00,$06                        ; CAC4
        .byte $02,$04                        ; CAC6
        .byte $22,$16                        ; CAC8
        .byte $02,$24                        ; CACA
        .byte $00,$0A                        ; CACC
        .byte $01,$0D                        ; CACE
        .byte $00,$0B                        ; CAD0
        .byte $02,$27                        ; CAD2
        .byte $00,$10                        ; CAD4
        .byte $08,$1E                        ; CAD6
        .byte $00,$05                        ; CAD8
        .byte $01,$0D                        ; CADA
        .byte $00,$14                        ; CADC
        .byte $02,$3E                        ; CADE
        .byte $00,$0E                        ; CAE0
        .byte $01,$0F                        ; CAE2
        .byte $00,$04                        ; CAE4
        .byte $02,$22                        ; CAE6
        .byte $00,$02                        ; CAE8
        .byte $04,$37                        ; CAEA
        .byte $00,$0A                        ; CAEC
        .byte $01,$54                        ; CAEE
        .byte $00,$02                        ; CAF0
        .byte $08,$1C                        ; CAF2
        .byte $00,$02                        ; CAF4
        .byte $01,$35                        ; CAF6
        .byte $00,$10                        ; CAF8
        .byte $02,$1D                        ; CAFA
        .byte $12,$07                        ; CAFC
        .byte $10,$05                        ; CAFE
        .byte $11,$06                        ; CB00
        .byte $01,$21                        ; CB02
        .byte $00,$2A                        ; CB04
        .byte $01,$0E                        ; CB06
        .byte $11,$12                        ; CB08
        .byte $00,$0C                        ; CB0A
        .byte $02,$12                        ; CB0C
        .byte $22,$11                        ; CB0E
        .byte $02,$1D                        ; CB10
        .byte $12,$16                        ; CB12
        .byte $02,$01                        ; CB14
        .byte $00,$04                        ; CB16
        .byte $01,$0B                        ; CB18
        .byte $00,$03                        ; CB1A
        .byte $02,$16                        ; CB1C
        .byte $00,$02                        ; CB1E
        .byte $01,$0A                        ; CB20
        .byte $00,$24                        ; CB22
        .byte $08,$28                        ; CB24
        .byte $00,$05                        ; CB26
        .byte $01,$08                        ; CB28
        .byte $21,$08                        ; CB2A
        .byte $01,$11                        ; CB2C
        .byte $11,$11                        ; CB2E
        .byte $01,$08                        ; CB30
        .byte $00,$05                        ; CB32
        .byte $02,$10                        ; CB34
        .byte $22,$09                        ; CB36
        .byte $02,$17                        ; CB38
        .byte $12,$13                        ; CB3A
        .byte $02,$14                        ; CB3C
        .byte $00,$19                        ; CB3E
        .byte $01,$14                        ; CB40
        .byte $21,$0D                        ; CB42
        .byte $01,$2E                        ; CB44
        .byte $00,$03                        ; CB46
        .byte $04,$21                        ; CB48
        .byte $00,$02                        ; CB4A
        .byte $02,$08                        ; CB4C
        .byte $00,$FF                        ; CB4E

; attract_state 3 steps by sub_state (65AD): ranking screen.
; Only 3 entries; the dispatch map declares 8, which makes the task list after it show as pointers.
ranking_step_tbl:
        .dbyt ranking_clear_screen           ; CB50
        .dbyt ranking_draw                   ; CB52
        .dbyt ranking_wait                   ; CB54

; Task list (task, argument), ended by $FF. Ranking screen (65CF).
ranking_task_list:
        .byte $02,$00                        ; CB56
        .byte $01,$07                        ; CB58
        .byte $01,$0A                        ; CB5A
        .byte $0D,$00                        ; CB5C
        .byte $03,$00                        ; CB5E
        .byte $0A,$00                        ; CB60
        .byte $FF                            ; CB62

; main_state 2 (game) dispatch by sub_state (65F0):
; 0 game init, 1 player start, 2 stage intro, 3 get ready, 4 play, 5 stage clear, 6 life lost, 7 game over / name entry.
game_step_tbl:
        .dbyt game_setup                     ; CB63
        .dbyt game_player_change             ; CB65
        .dbyt game_stage_intro               ; CB67
        .dbyt game_round_init                ; CB69
        .dbyt game_play                      ; CB6B
        .dbyt game_stage_clear               ; CB6D
        .dbyt game_death                     ; CB6F
        .dbyt game_after_death               ; CB71

; One entry per object type (byte +4 of the object): pointer to that type's animation list table.
; Read by set_anim (6614). The type also selects the frame format:
; types 0-7 two sprites (4-byte frames), 8-9 one sprite (3-byte), 10-15 four sprites (6-byte).
anim_set_tbl:
        .dbyt anim_type0_tbl                 ; CB73
        .dbyt anim_type1_tbl                 ; CB75
        .dbyt anim_type2_tbl                 ; CB77
        .dbyt anim_type3_tbl                 ; CB79
        .dbyt anim_type4_tbl                 ; CB7B
        .dbyt anim_type0_tbl                 ; CB7D
        .dbyt anim_type0_tbl                 ; CB7F
        .dbyt anim_type7_tbl                 ; CB81
        .dbyt anim_type8_tbl                 ; CB83
        .dbyt anim_type9_tbl                 ; CB85
        .dbyt anim_type10_tbl                ; CB87
        .dbyt anim_type11_tbl                ; CB89
        .dbyt anim_type12_tbl                ; CB8B
        .dbyt anim_type13_tbl                ; CB8D
        .dbyt anim_type14_tbl                ; CB8F
        .dbyt anim_type15_tbl                ; CB91

; game_step 0 sub-steps by sub_phase (6707).
game_init_tbl:
        .dbyt setup_new_game_vars            ; CB93
        .dbyt setup_clear_screen             ; CB95
        .dbyt setup_start_jingle             ; CB97

; game_step 1 sub-steps by sub_phase (6774).
player_start_tbl:
        .dbyt change_clear_screen            ; CB99
        .dbyt change_set_orientation         ; CB9B
        .dbyt change_done                    ; CB9D

; game_step 2 sub-steps by sub_phase (67AC).
stage_intro_tbl:
        .dbyt intro_show_start               ; CB9F
        .dbyt intro_wait                     ; CBA1
        .dbyt intro_setup_stage              ; CBA3
        .dbyt intro_queue_stage_draw         ; CBA5
        .dbyt intro_wait_draw                ; CBA7

; Task list (task, argument), ended by $FF (67DA).
stage_intro_task_list:
        .byte $0B,$00                        ; CBA9
        .byte $02,$00                        ; CBAB
        .byte $FF                            ; CBAD

; Per stage (index stage_x2 = 2 * stage): sound request routine called by play_stage_music (6805).
stage_start_sound_tbl:
        .dbyt snd_music_0a                   ; CBAE
        .dbyt snd_music_0f                   ; CBB0
        .dbyt snd_music_0e                   ; CBB2
        .dbyt snd_music_0c                   ; CBB4
        .dbyt snd_music_01                   ; CBB6

; Palette bank per stage (681A -> IO_PALBANK), indexed by stage_in_loop (stage 0-4).
stage_palette_tbl:
        .byte $04,$03,$02,$01,$00            ; CBB8

; Task list (task, argument), ended by $FF (682E): stage map, lives, stage number.
stage_draw_task_list:
        .byte $08,$10                        ; CBBD
        .byte $0B,$00                        ; CBBF
        .byte $0C,$00                        ; CBC1
        .byte $FF                            ; CBC3

; Video RAM address (column 5 of one tilemap row) for each 8-pixel scroll step, index = camera_x_lo >> 3.
; Used by 69B8 and 6EAE; 6A21 reads it from entry 1 (label scroll_row_vram_next).
scroll_row_vram_tbl:
        .dbyt $3CE5                          ; CBC4
scroll_row_vram_next:
        .dbyt $3CC5                          ; CBC6
        .dbyt $3CA5                          ; CBC8
        .dbyt $3C85                          ; CBCA
        .dbyt $3C65                          ; CBCC
        .dbyt $3C45                          ; CBCE
        .dbyt $3C25                          ; CBD0
        .dbyt $3C05                          ; CBD2
        .dbyt $3FE5                          ; CBD4
        .dbyt $3FC5                          ; CBD6
        .dbyt $3FA5                          ; CBD8
        .dbyt $3F85                          ; CBDA
        .dbyt $3F65                          ; CBDC
        .dbyt $3F45                          ; CBDE
        .dbyt $3F25                          ; CBE0
        .dbyt $3F05                          ; CBE2

; game_step 5 sub-steps by sub_phase (6A43).
stage_clear_tbl:
        .dbyt clear_raise_difficulty         ; CBE4
        .dbyt clear_wait_exit                ; CBE6
        .dbyt clear_pause                    ; CBE8
        .dbyt clear_next_stage               ; CBEA
        .dbyt clear_reset_wave               ; CBEC
        .dbyt clear_to_intro                 ; CBEE

; game_step 6 sub-steps by sub_phase (6AD0).
life_lost_tbl:
        .dbyt death_delay                    ; CBF0
        .dbyt death_wait_animation           ; CBF2
        .dbyt death_lose_life                ; CBF4
        .dbyt death_wait_end                 ; CBF6

; Message records for scrolled_addr_row60/6BE0: column offset byte, ASCII text, '?' ('@' = blank).
; The caller then prints with print_string_body, colour 0.
msg_player_one_life:
        .byte $0E                            ; CBF8
        .byte $50,$4C,$41,$59,$45,$52,$40,$4F,$4E,$45,$3F ; CBF9
msg_player_two_life:
        .byte $0E                            ; CC04
        .byte $50,$4C,$41,$59,$45,$52,$40,$54,$57,$4F,$3F ; CC05
msg_game_over_life:
        .byte $0C                            ; CC10
        .byte $47,$41,$4D,$45,$40,$40,$4F,$56,$45,$52,$3F ; CC11

; No reference to this record was found ('<' and '>' would print as tiles $0C / $0E); purpose unknown.
msg_unused_bonus:
        .byte $0C                            ; CC1C
        .byte $42,$4F,$4E,$55,$53,$40,$31,$30,$30,$40,$3D,$40,$30,$30,$3C,$33,$32,$40,$3E,$40,$30,$30,$30,$30,$3F ; CC1D
msg_time_over:
        .byte $0A                            ; CC36
        .byte $54,$49,$4D,$45,$40,$4F,$56,$45,$52,$3F ; CC37

; game_step 7 sub-steps by sub_phase (6C21).
game_over_tbl:
        .dbyt gameover_check_lives           ; CC41
        .dbyt gameover_clear_screen          ; CC43
        .dbyt check_high_score               ; CC45
        .dbyt enter_initials                 ; CC47
        .dbyt entry_hold                     ; CC49
        .dbyt next_turn_or_end               ; CC4B

; Three '?'-terminated headers printed one after another by print_string_attr_b (6EF5).
msg_score_headers:
        .byte $31,$50,$3F                    ; CC4D
        .byte $48,$49,$3F                    ; CC50
        .byte $32,$50,$3F                    ; CC53

; Messages for task 1 (task_print_string), 12 entries; B = index, bit7 = erase, bit6 = print deferred.
; Record: video RAM address (word), then characters; tile = ASCII - $30, '@' = blank, $00 = skip cell,
; '/' = a new address and text follow, '?' = end.
msg_ptr_tbl:
        .dbyt msg_player_one                 ; CC56
        .dbyt msg_player_two                 ; CC58
        .dbyt msg_game_over                  ; CC5A
        .dbyt msg_press_start                ; CC5C
        .dbyt msg_one_player_only            ; CC5E
        .dbyt msg_one_or_two_players         ; CC60
        .dbyt msg_deposit_coin               ; CC62
        .dbyt msg_logo_konami                ; CC64
        .dbyt msg_ram_check                  ; CC66
        .dbyt msg_rom_check                  ; CC68
        .dbyt msg_copyright                  ; CC6A
        .dbyt msg_start                      ; CC6C
msg_player_one:
        .dbyt vram_3E8F                      ; CC6E
        .byte $50,$4C,$41,$59,$45,$52,$40,$4F,$4E,$45,$3F ; CC70
msg_player_two:
        .dbyt vram_3E8F                      ; CC7B
        .byte $50,$4C,$41,$59,$45,$52,$40,$54,$57,$4F,$3F ; CC7D
msg_game_over:
        .dbyt vram_3E8D                      ; CC88
        .byte $47,$41,$4D,$45,$40,$40,$4F,$56,$45,$52,$3F ; CC8A
msg_press_start:
        .dbyt vram_3E8E                      ; CC95
        .byte $50,$52,$45,$53,$53,$40,$53,$54,$41,$52,$54,$3F ; CC97
msg_one_player_only:
        .dbyt vram_3ED0                      ; CCA3
        .byte $4F,$4E,$45,$40,$50,$4C,$41,$59,$45,$52,$40,$4F,$4E,$4C,$59,$3F ; CCA5
msg_one_or_two_players:
        .dbyt vram_3EF0                      ; CCB5
        .byte $4F,$4E,$45,$40,$4F,$52,$40,$54,$57,$4F,$40,$50,$4C,$41,$59,$45,$52,$53,$3F ; CCB7
msg_deposit_coin:
        .dbyt vram_3EF1-$40                  ; CCCA
        .byte $50,$55,$53,$48,$40,$52,$55,$4E,$40,$42,$55,$54,$54,$4F,$4E,$3F ; CCCC
msg_logo_konami:
        .dbyt vram_3E7A                      ; CCDC
        .byte $90,$91,$40,$40,$40,$40,$96,$2F ; CCDE
        .dbyt vram_3E7B                      ; CCE6
        .byte $A0,$A1,$A2,$A3,$A4,$A5,$A6,$A7,$3F ; CCE8
msg_ram_check:
        .dbyt vram_3E89                      ; CCF1
        .byte $52,$41,$4D,$40,$43,$48,$45,$43,$4B,$2F ; CCF3
        .dbyt vram_3EEB                      ; CCFD
        .byte $40,$40,$40,$40,$46,$31,$30,$40,$40,$4F,$4B,$2F ; CCFF
        .dbyt vram_3EED                      ; CD0B
        .byte $40,$40,$40,$40,$46,$31,$31,$40,$40,$4F,$4B,$2F ; CD0D
        .dbyt vram_3EEF                      ; CD19
        .byte $40,$40,$40,$40,$48,$31,$32,$40,$40,$4F,$4B,$3F ; CD1B
msg_rom_check:
        .dbyt vram_3E89                      ; CD27
        .byte $52,$4F,$4D,$40,$43,$48,$45,$43,$4B,$2F ; CD29
        .dbyt vram_3E6B                      ; CD33
        .byte $44,$39,$40,$40,$40,$4F,$4B,$2F ; CD35
        .dbyt vram_3E6D                      ; CD3D
        .byte $44,$31,$30,$40,$40,$4F,$4B,$2F ; CD3F
        .dbyt vram_3E6F                      ; CD47
        .byte $44,$31,$31,$40,$40,$4F,$4B,$3F ; CD49
msg_copyright:
        .dbyt vram_3EDD-1                    ; CD51
        .byte $3A,$40,$4B,$4F,$4E,$41,$4D,$49,$40,$31,$39,$38,$35,$3F ; CD53
msg_start:
        .dbyt vram_3E4D                      ; CD61
        .byte $53,$54,$41,$52,$54,$3F        ; CD63

; Task 4 (task_add_score): B indexes a pointer to the byte AFTER a 4-byte BCD value (read with ,-Y).
; Entry 0 points past a value held in RAM ($2AF4-$2AF7).
score_value_ptr_tbl:
        .dbyt variable_points_end            ; CD69
        .dbyt score_end_1                    ; CD6B
        .dbyt score_end_2                    ; CD6D
        .dbyt score_end_3                    ; CD6F
        .dbyt score_end_4                    ; CD71
        .dbyt score_end_5                    ; CD73
        .dbyt score_end_6                    ; CD75
        .dbyt score_end_7                    ; CD77
        .dbyt score_end_8                    ; CD79
        .dbyt score_end_9                    ; CD7B
        .dbyt score_end_10                   ; CD7D
        .dbyt score_clear_tbl                ; CD7F

; 11 score awards, 4 bytes BCD each.
score_values:
        .byte $00,$00,$01,$00                ; CD81
score_end_1:
        .byte $00,$00,$02,$00                ; CD85
score_end_2:
        .byte $00,$00,$03,$00                ; CD89
score_end_3:
        .byte $00,$00,$04,$00                ; CD8D
score_end_4:
        .byte $00,$00,$05,$00                ; CD91
score_end_5:
        .byte $00,$00,$08,$00                ; CD95
score_end_6:
        .byte $00,$00,$10,$00                ; CD99
score_end_7:
        .byte $00,$00,$20,$00                ; CD9D
score_end_8:
        .byte $00,$00,$30,$00                ; CDA1
score_end_9:
        .byte $00,$00,$50,$00                ; CDA5
score_end_10:
        .byte $00,$01,$00,$00                ; CDA9

; Task 5 (task_reset_score): 0 = all three scores, 1 = current player, 2 = other player, 3 = high score.
; The fourth word ($70F5 = reset_hi_score) lies outside the dispatch map's 3-entry table.
score_clear_tbl:
        .dbyt reset_all_scores               ; CDAD
        .dbyt reset_current_score            ; CDAF
        .dbyt reset_other_score              ; CDB1
        .dbyt reset_hi_score                 ; CDB3

; Powers of two 2^0..2^15 as 3-byte BCD, used by the binary-to-BCD conversion bin16_to_digits/71A0.
bcd_pow2_tbl:
        .byte $00,$00,$01                    ; CDB5
        .byte $00,$00,$02                    ; CDB8
        .byte $00,$00,$04                    ; CDBB
        .byte $00,$00,$08                    ; CDBE
        .byte $00,$00,$16                    ; CDC1
        .byte $00,$00,$32                    ; CDC4
        .byte $00,$00,$64                    ; CDC7
        .byte $00,$01,$28                    ; CDCA
        .byte $00,$02,$56                    ; CDCD
        .byte $00,$05,$12                    ; CDD0
        .byte $00,$10,$24                    ; CDD3
        .byte $00,$20,$48                    ; CDD6
        .byte $00,$40,$96                    ; CDD9
        .byte $00,$81,$92                    ; CDDC
        .byte $01,$63,$84                    ; CDDF
        .byte $03,$27,$68                    ; CDE2

; Messages for print_attr_string, 10 entries; B = index, bit7 = erase.
; Record: video RAM address (word), colour byte, characters ($00 = skip cell), '/' = next record follows,
; '?' = end. Entries may start in the middle of a longer chain.
; ($C000 is also the end address used by the ROM checksum at B9A5; that is not a use of this data.)
cmsg_ptr_tbl:
        .dbyt cmsg_credit                    ; CDE5
        .dbyt cmsg_rank_list                 ; CDE7
        .dbyt cmsg_step                      ; CDE9
        .dbyt cmsg_rank_list_3rd             ; CDEB
        .dbyt cmsg_free_play                 ; CDED
        .dbyt cmsg_score_ranking             ; CDEF
        .dbyt cmsg_bonus_first               ; CDF1
        .dbyt cmsg_bonus_every               ; CDF3
        .dbyt cmsg_perfect                   ; CDF5
        .dbyt cmsg_bonus                     ; CDF7
cmsg_credit:
        .dbyt vram_3D9F                      ; CDF9
        .byte $00                            ; CDFB
        .byte $43,$52,$45,$44,$49,$54,$3F    ; CDFC
cmsg_rank_list:
        .dbyt vram_3F0B                      ; CE03
        .byte $06                            ; CE05
        .byte $31,$53,$54,$2F                ; CE06
        .dbyt vram_3F0D                      ; CE0A
        .byte $0C                            ; CE0C
        .byte $32,$4E,$44,$2F                ; CE0D
cmsg_rank_list_3rd:
        .dbyt vram_3F0F                      ; CE11
        .byte $0E                            ; CE13
        .byte $33,$52,$44,$2F                ; CE14
        .dbyt vram_3F11                      ; CE18
        .byte $04                            ; CE1A
        .byte $34,$54,$48,$2F                ; CE1B
        .dbyt vram_3F13                      ; CE1F
        .byte $08                            ; CE21
        .byte $35,$54,$48,$2F                ; CE22
        .dbyt vram_3F15                      ; CE26
        .byte $09                            ; CE28
        .byte $36,$54,$48,$2F                ; CE29
        .dbyt vram_3F17                      ; CE2D
        .byte $02                            ; CE2F
        .byte $37,$54,$48,$2F                ; CE30
        .dbyt vram_3F19                      ; CE34
        .byte $0A                            ; CE36
        .byte $38,$54,$48,$2F                ; CE37
        .dbyt vram_3F29                      ; CE3B
        .byte $00                            ; CE3D
        .byte $52,$41,$4E,$4B,$40,$4E,$41,$4D,$45,$40,$40,$53,$54,$45,$50,$40,$40,$53,$43,$4F,$52,$45,$40,$3F ; CE3E
cmsg_step:
        .dbyt vram_3D21                      ; CE56
        .byte $00                            ; CE58
        .byte $53,$54,$45,$50,$3F            ; CE59
task7_stray_terminator:
        .byte $3F                            ; CE5E
cmsg_free_play:
        .dbyt vram_3D7F                      ; CE5F
        .byte $00                            ; CE61
        .byte $46,$52,$45,$45,$40,$50,$4C,$41,$59,$3F ; CE62
cmsg_score_ranking:
        .dbyt vram_3EA6                      ; CE6C
        .byte $0E                            ; CE6E
        .byte $53,$43,$4F,$52,$45,$40,$40,$52,$41,$4E,$4B,$49,$4E,$47,$3F ; CE6F
cmsg_perfect:
        .dbyt vram_3E8A                      ; CE7E
        .byte $00                            ; CE80
        .byte $50,$45,$52,$46,$45,$43,$54,$2F ; CE81
        .dbyt vram_3ECC                      ; CE89
        .byte $0E                            ; CE8B
        .byte $42,$4F,$4E,$55,$53,$40,$40,$40,$40,$40,$40,$40,$40,$50,$54,$53,$3F ; CE8C
cmsg_bonus:
        .dbyt vram_3E8C                      ; CE9D
        .byte $00                            ; CE9F
        .byte $42,$4F,$4E,$55,$53,$3F        ; CEA0

; Fixed HUD column: 9 raw tile codes written by draw_hud_column from video RAM $3D83,
; one every $20 bytes, colour 0.
status_column_tiles:
        .byte $69,$68,$52,$51,$50,$58,$57,$56,$55 ; CEA6

; Colour RAM byte used for the stage map, per stage (6A05, 726E). $40 = tile code bit 8.
stage_tile_attr_tbl:
        .byte $40,$40,$40,$00,$00            ; CEAF

; 8 rows of the ranking screen (task_draw_ranking), 5 bytes each: ranking record address (word, RAM),
; video RAM address (word), colour.
ranking_row_tbl:
        .byte $2B,$00,$3E,$6B,$06            ; CEB4
        .byte $2B,$08,$3E,$6D,$0C            ; CEB9
        .byte $2B,$10,$3E,$6F,$0E            ; CEBE
        .byte $2B,$18,$3E,$71,$04            ; CEC3
        .byte $2B,$20,$3E,$73,$08            ; CEC8
        .byte $2B,$28,$3E,$75,$09            ; CECD
        .byte $2B,$30,$3E,$77,$02            ; CED2
        .byte $2B,$38,$3E,$79,$0A            ; CED7

; cmsg_ptr_tbl entries 7 (bonus_every) and 6 (bonus_first). The first chain ends in '/' and runs
; into the second. task_draw_bonus_info also reads each leading address word and prints the BCD score 14 cells
; further on, into the run of $00 bytes.
cmsg_bonus_every:
        .dbyt vram_3F97                      ; CEDC
        .byte $0E                            ; CEDE
        .byte $41,$4E,$44,$40,$45,$56,$45,$52,$59,$40,$42,$4F,$4E,$55,$53 ; CEDF
        .byte $00,$00,$00,$00,$00,$00,$00,$00 ; CEEE
        .byte $50,$54,$53,$2F                ; CEF6
cmsg_bonus_first:
        .dbyt vram_3F94                      ; CEFA
        .byte $0E                            ; CEFC
        .byte $31,$53,$54,$40,$42,$4F,$4E,$55,$53,$40,$41,$46,$54,$45,$52 ; CEFD
        .byte $00,$00,$00,$00,$00,$00,$00,$00 ; CF0C
        .byte $50,$54,$53,$3F                ; CF14

; Stage time: index min(enemies_left >> 2, 5); the byte is the high byte of the 16-bit countdown
; stage_timer (set_stage_timer, copied to stage_time_initial as well).
stage_time_tbl:
        .byte $19,$1C,$1F,$22,$25,$28        ; CF18

; Per stage (index stage_x2): setup routine called by init_stage_objects (749D).
stage_setup_tbl:
        .dbyt round_init_enemies             ; CF1E
        .dbyt round_init_layout1             ; CF20
        .dbyt round_init_enemies             ; CF22
        .dbyt round_init_enemies             ; CF24
        .dbyt round_init_enemies             ; CF26

; Start positions for up to 5 objects at enemy_ix (round_init_enemies): (byte for field -$0C, byte for field -$0A).
spawn_pos_tbl:
        .byte $20,$20                        ; CF28
        .byte $20,$A0                        ; CF2A
        .byte $A0,$60                        ; CF2C
        .byte $E0,$60                        ; CF2E
        .byte $E0,$A0                        ; CF30

; 4 byte pairs stored in fields +6/+7 of a respawned object (enemy_slot_reset), cycled by spawn_dir_cycle & 3.
respawn_bytes_tbl:
        .byte $10,$20                        ; CF32
        .byte $F0,$A0                        ; CF34
        .byte $10,$A0                        ; CF36
        .byte $F0,$20                        ; CF38

; Per stage (index stage_x2): the two door records at spawner_records / door1 (init_spawner_records).
stage_door_ptr_tbl:
        .dbyt stage0_doors                   ; CF3A
        .dbyt stage1_doors                   ; CF3C
        .dbyt stage2_doors                   ; CF3E
        .dbyt stage3_doors                   ; CF40
        .dbyt stage4_doors                   ; CF42

; Door records, two per stage, 5 bytes each: video RAM address (word), x position (record +6),
; y position (record +7), tile block width (record +8). Read by place_at_door and draw_tile_rect.
stage4_doors:
        .dbyt vram_3EB8                      ; CF44
        .byte $84,$21,$04                    ; CF46
        .dbyt vram_3D90                      ; CF49
        .byte $CC,$61,$04                    ; CF4B
stage3_doors:
        .dbyt vram_3EB8                      ; CF4E
        .byte $84,$21,$04                    ; CF50
        .dbyt vram_3D78                      ; CF53
        .byte $D4,$21,$04                    ; CF55
stage2_doors:
        .dbyt vram_3D6D                      ; CF58
        .byte $D4,$79,$04                    ; CF5A
        .dbyt vram_3EED                      ; CF5D
        .byte $74,$79,$04                    ; CF5F
stage1_doors:
        .dbyt vram_3E8C                      ; CF62
        .byte $8C,$81,$04                    ; CF64
        .dbyt vram_3DCC                      ; CF67
        .byte $BC,$81,$04                    ; CF69
stage0_doors:
        .dbyt vram_3ED8                      ; CF6C
        .byte $7C,$21,$04                    ; CF6E
        .dbyt vram_3D70                      ; CF71
        .byte $D4,$61,$04                    ; CF73

; Per stage (stage_in_loop): sprite byte written to $32E8 when the fly-by bonus object is launched (768A).
stage_flyby_code_tbl:
        .byte $7E,$5E,$53,$7F,$54            ; CF76

; Per stage (index stage_x2): sound request routine called from player_energy_and_item (7707).
stage_event_sound_tbl:
        .dbyt snd_music_0a_tempo7            ; CF7B
        .dbyt snd_music_0f_tempo7            ; CF7D
        .dbyt snd_music_0e_tempo4            ; CF7F
        .dbyt snd_music_0c_tempo7            ; CF81
        .dbyt snd_music_01_tempo6            ; CF83

; Indexed by item_type (0 and 4 are replaced by 1 first); the byte goes to item_code (77C8).
item_code_tbl:
        .byte $38,$38,$39,$3A                ; CF85

; Byte for field +8 of popup_score_sprite, indexed by the score index chosen by hit_score_popup
; (1, 4 or 6; the score task is posted with index + 1). Sprite pictures: $5F = 200, $0D = 500, $51 = 1000. There is none for 3000 (index 8).
popup_code_tbl:
        .byte $5F,$5F,$5F,$5F,$0D,$5F,$51,$5F,$5F,$5F,$5F ; CF89

; damage_popup: sprite byte chosen by pl_damage, stored with $80 to spr33E0_code (7B19).
damage_popup_code_tbl:
        .byte $57,$57,$58,$59,$5A,$5B        ; CF94

; Indexed by clear_damage_saved (0-2); stored with $80 to spr3360_code at stage clear (7BF7).
clear_popup_code_tbl:
        .byte $47,$56,$46                    ; CF9A

; Player object state handlers, indexed by field +$0A (7FCD).
player_state_tbl:
        .dbyt act_idle_walk                  ; CF9D
        .dbyt act_floor_up                   ; CF9F
        .dbyt act_floor_down                 ; CFA1
        .dbyt act_jump                       ; CFA3
        .dbyt act_walk_right                 ; CFA5
        .dbyt act_walk_left                  ; CFA7
        .dbyt act_kick                       ; CFA9
        .dbyt act_jump                       ; CFAB
        .dbyt act_tumble                     ; CFAD
        .dbyt act_fall                       ; CFAF
        .dbyt act_hit_stagger                ; CFB1

; Player state handlers while a power-up item is held, same indexing (8801).
; Reached through player_step_with_item, taken when pl_item_timer is non-zero (7741).
player_state_alt_tbl:
        .dbyt itm_idle_walk                  ; CFB3
        .dbyt itm_floor_up                   ; CFB5
        .dbyt itm_floor_down                 ; CFB7
        .dbyt itm_jump                       ; CFB9
        .dbyt itm_walk_right                 ; CFBB
        .dbyt itm_walk_left                  ; CFBD
        .dbyt itm_swing                      ; CFBF
        .dbyt itm_jump                       ; CFC1
        .dbyt itm_tumble                     ; CFC3
        .dbyt itm_fall                       ; CFC5
        .dbyt itm_hit_stagger                ; CFC7

; Animation list table passed in U to start_anim_2sprite / start_anim_1sprite, B = index. 14 entries.
player_anim_tbl:
        .dbyt player_anim_0                  ; CFC9
        .dbyt player_anim_1                  ; CFCB
        .dbyt player_anim_2                  ; CFCD
        .dbyt player_anim_3                  ; CFCF
        .dbyt player_anim_4                  ; CFD1
        .dbyt player_anim_5                  ; CFD3
        .dbyt player_anim_6                  ; CFD5
        .dbyt player_anim_7                  ; CFD7
        .dbyt player_anim_8                  ; CFD9
        .dbyt player_anim_9                  ; CFDB
        .dbyt player_anim_10                 ; CFDD
        .dbyt player_anim_11                 ; CFDF
        .dbyt player_anim_12                 ; CFE1
        .dbyt player_anim_13                 ; CFE3

; ---- animation lists ($C1FF-$C62A) ----
; A list is a run of frames; each frame ends with its duration in ticks. When duration bit7 is set,
; a pointer to the next frame follows (loop). The frame size depends on the routine that plays it:
; one sprite   (start_anim_1sprite, step_anim_1sprite): code, attribute, duration
; two sprites  (start_anim_2sprite, step_anim_2sprite): code, attribute, code2, duration
; four sprites (start_anim_4sprite, step_anim_4sprite): code, attribute, code2, code3, code4, duration
; The first two bytes go to object fields -8/-7; codes 2-4 go to the following sprite slots at +$20 steps.
player_anim_0:
        .byte $08,$80,$00,$05                ; CFE5
        .byte $09,$80,$01,$85                ; CFE9
        .dbyt player_anim_0                  ; CFED

; No caller passing index 2 found; two-sprite format inferred from the data.
player_anim_2:
        .byte $08,$00,$00,$05                ; CFEF
        .byte $09,$00,$01,$85                ; CFF3
        .dbyt player_anim_2                  ; CFF7
player_anim_11:
        .byte $08,$80,$00,$05                ; CFF9
        .byte $09,$80,$01,$85                ; CFFD
        .dbyt player_anim_11                 ; D001
player_anim_12:
        .byte $08,$00,$00,$05                ; D003
        .byte $09,$00,$01,$85                ; D007
        .dbyt player_anim_12                 ; D00B

; No caller passing index 3 found; two-sprite format inferred from the data.
player_anim_3:
        .byte $0E,$80,$06,$05                ; D00D
        .byte $0F,$80,$07,$85                ; D011
        .dbyt player_anim_3                  ; D015
player_anim_1:
        .byte $0E,$80,$06,$05                ; D017
        .byte $0F,$80,$07,$85                ; D01B
        .dbyt player_anim_1                  ; D01F
player_anim_4:
        .byte $06,$40,$0E,$05                ; D021
        .byte $2F,$80,$27,$85                ; D025
        .dbyt player_anim_4                  ; D029
player_anim_5:
        .byte $24,$80,$05                    ; D02B
        .byte $2C,$80,$85                    ; D02E
        .dbyt player_anim_5                  ; D031
player_anim_6:
        .byte $24,$00,$04                    ; D033
        .byte $2C,$00,$84                    ; D036
        .dbyt player_anim_6                  ; D039
player_anim_7:
        .byte $13,$80,$14,$05                ; D03B
        .byte $1B,$80,$1C,$85                ; D03F
        .dbyt player_anim_7                  ; D043

; No caller passing index 8 found; two-sprite format inferred from the data.
player_anim_8:
        .byte $0E,$80,$0E,$05                ; D045
        .byte $0C,$80,$0C,$05                ; D049
        .byte $0E,$40,$0E,$05                ; D04D
        .byte $0C,$00,$0C,$85                ; D051
        .dbyt player_anim_8                  ; D055

; No caller passing index 9 found; two-sprite format inferred from the data.
player_anim_9:
        .byte $50,$40,$50,$12                ; D057
        .byte $48,$80,$48,$12                ; D05B
        .byte $49,$80,$49,$12                ; D05F
player_anim_9_loop:
        .byte $4A,$80,$4A,$08                ; D063
        .byte $4B,$80,$4B,$88                ; D067
        .dbyt player_anim_9_loop             ; D06B

; No caller passing index 10 found; one-sprite format inferred from the data (loops into itself).
player_anim_10:
        .byte $00,$80,$03                    ; D06D
        .byte $08,$80,$03                    ; D070
        .byte $06,$80,$03                    ; D073
        .byte $08,$00,$03                    ; D076
        .byte $00,$00,$03                    ; D079
        .byte $08,$40,$03                    ; D07C
        .byte $06,$40,$03                    ; D07F
        .byte $08,$C0,$83                    ; D082
        .dbyt player_anim_10                 ; D085
player_anim_13:
        .byte $06,$44,$0E,$05                ; D087
        .byte $2F,$84,$27,$85                ; D08B
        .dbyt player_anim_13                 ; D08F

; Put in field -6 by B14B and played by step_anim_1sprite (one sprite); used when object byte -3 is 0.
projectile_anim_dir0:
        .byte $30,$00,$06                    ; D091
        .byte $30,$80,$06                    ; D094
        .byte $30,$C0,$06                    ; D097
        .byte $30,$40,$86                    ; D09A
        .dbyt projectile_anim_dir0           ; D09D

; Same, used when object byte -3 is non-zero (B153).
projectile_anim_dir1:
        .byte $30,$80,$06                    ; D09F
        .byte $30,$00,$06                    ; D0A2
        .byte $30,$40,$06                    ; D0A5
        .byte $30,$C0,$86                    ; D0A8
        .dbyt projectile_anim_dir1           ; D0AB

; Set by B3FD (byte -3 = 0).
special_projectile_anim_dir0:
        .byte $23,$05,$05                    ; D0AD
        .byte $23,$86,$05                    ; D0B0
        .byte $23,$C5,$05                    ; D0B3
        .byte $23,$46,$85                    ; D0B6
        .dbyt special_projectile_anim_dir0   ; D0B9

; Set by B405 (byte -3 non-zero).
special_projectile_anim_dir1:
        .byte $23,$85,$05                    ; D0BB
        .byte $23,$06,$05                    ; D0BE
        .byte $23,$45,$05                    ; D0C1
        .byte $23,$C6,$85                    ; D0C4
        .dbyt special_projectile_anim_dir1   ; D0C7

; No reference found; one-sprite format inferred from the data.
unused_anim_a:
        .byte $BB,$80,$0A                    ; D0C9
        .byte $BE,$80,$0A                    ; D0CC
        .byte $BC,$80,$9A                    ; D0CF
        .dbyt unused_anim_a                  ; D0D2

; No reference found; one-sprite format inferred from the data.
unused_anim_b:
        .byte $BB,$00,$0A                    ; D0D4
        .byte $BE,$00,$0A                    ; D0D7
        .byte $BC,$00,$9A                    ; D0DA
        .dbyt unused_anim_b                  ; D0DD

; Animation lists of object types 0, 5 and 6 (anim_set_tbl).
anim_type0_tbl:
        .dbyt anim_type0_0                   ; D0DF
        .dbyt anim_type0_1                   ; D0E1
        .dbyt anim_type0_2                   ; D0E3
        .dbyt anim_type0_1                   ; D0E5
        .dbyt anim_type0_4                   ; D0E7
anim_type0_0:
        .byte $89,$80,$81,$06                ; D0E9
        .byte $8A,$80,$82,$06                ; D0ED
        .byte $8B,$80,$83,$06                ; D0F1
        .byte $8A,$80,$82,$86                ; D0F5
        .dbyt anim_type0_0                   ; D0F9
anim_type0_1:
        .byte $5B,$00,$5A,$0D                ; D0FB
        .byte $8D,$00,$85,$FF                ; D0FF
        .dbyt anim_type0_1                   ; D103
anim_type0_2:
        .byte $89,$00,$81,$06                ; D105
        .byte $8A,$00,$82,$06                ; D109
        .byte $8B,$00,$83,$06                ; D10D
        .byte $8A,$00,$82,$86                ; D111
        .dbyt anim_type0_2                   ; D115
anim_type0_4:
        .byte $8D,$00,$85,$86                ; D117
        .dbyt anim_type0_4                   ; D11B

; Animation lists of object type 7 (anim_set_tbl).
anim_type7_tbl:
        .dbyt anim_type7_0                   ; D11D
        .dbyt anim_type7_1                   ; D11F
        .dbyt anim_type7_2                   ; D121
        .dbyt anim_type7_1                   ; D123
        .dbyt anim_type7_4                   ; D125
anim_type7_0:
        .byte $89,$81,$81,$06                ; D127
        .byte $8A,$81,$82,$06                ; D12B
        .byte $8B,$81,$83,$06                ; D12F
        .byte $8A,$81,$82,$86                ; D133
        .dbyt anim_type7_0                   ; D137
anim_type7_1:
        .byte $5B,$01,$5A,$0D                ; D139
        .byte $8D,$01,$85,$FF                ; D13D
        .dbyt anim_type7_1                   ; D141
anim_type7_2:
        .byte $89,$01,$81,$06                ; D143
        .byte $8A,$01,$82,$06                ; D147
        .byte $8B,$01,$83,$06                ; D14B
        .byte $8A,$01,$82,$86                ; D14F
        .dbyt anim_type7_2                   ; D153
anim_type7_4:
        .byte $8D,$00,$85,$86                ; D155
        .dbyt anim_type7_4                   ; D159

; Animation lists of object type 1 (anim_set_tbl).
anim_type1_tbl:
        .dbyt anim_type1_0                   ; D15B
        .dbyt anim_type1_0                   ; D15D
        .dbyt anim_type1_2                   ; D15F
        .dbyt anim_type1_2                   ; D161
anim_type1_0:
        .byte $8C,$80,$84,$86                ; D163
        .dbyt anim_type1_0                   ; D167
anim_type1_2:
        .byte $8C,$00,$84,$86                ; D169
        .dbyt anim_type1_2                   ; D16D

; Animation lists of object type 2 (anim_set_tbl).
anim_type2_tbl:
        .dbyt anim_type2_0                   ; D16F
        .dbyt anim_type2_0                   ; D171
        .dbyt anim_type2_2                   ; D173
        .dbyt anim_type2_2                   ; D175
anim_type2_0:
        .byte $87,$80,$8F,$86                ; D177
        .dbyt anim_type2_0                   ; D17B
anim_type2_2:
        .byte $87,$00,$8F,$86                ; D17D
        .dbyt anim_type2_2                   ; D181

; Animation lists of object type 3 (anim_set_tbl).
anim_type3_tbl:
        .dbyt anim_type3_0                   ; D183
        .dbyt anim_type3_0                   ; D185
        .dbyt anim_type3_2                   ; D187
        .dbyt anim_type3_2                   ; D189
anim_type3_0:
        .byte $8C,$81,$84,$86                ; D18B
        .dbyt anim_type3_0                   ; D18F
anim_type3_2:
        .byte $8C,$01,$84,$86                ; D191
        .dbyt anim_type3_2                   ; D195

; Animation lists of object type 4 (anim_set_tbl).
anim_type4_tbl:
        .dbyt anim_type4_0                   ; D197
        .dbyt anim_type4_0                   ; D199
        .dbyt anim_type4_2                   ; D19B
        .dbyt anim_type4_2                   ; D19D
anim_type4_0:
        .byte $87,$81,$8F,$86                ; D19F
        .dbyt anim_type4_0                   ; D1A3
anim_type4_2:
        .byte $87,$01,$8F,$86                ; D1A5
        .dbyt anim_type4_2                   ; D1A9

; Throwing pose of the enemy that launches a projectile, played by start_anim_2sprite from B19B:
; index = direction (byte -3), +2 for the enemy slot at enemy_ix; entry 4 has no known user.
enemy_throw_anim_tbl:
        .dbyt enemy_throw_anim_0             ; D1AB
        .dbyt enemy_throw_anim_1             ; D1AD
        .dbyt enemy_throw_anim_2             ; D1AF
        .dbyt enemy_throw_anim_3             ; D1B1
        .dbyt enemy_throw_anim_2             ; D1B3
enemy_throw_anim_0:
        .byte $8E,$80,$86,$0A                ; D1B5
        .byte $99,$80,$91,$8F                ; D1B9
        .dbyt enemy_throw_anim_0             ; D1BD
enemy_throw_anim_1:
        .byte $8E,$00,$86,$0A                ; D1BF
        .byte $99,$00,$91,$8F                ; D1C3
        .dbyt enemy_throw_anim_1             ; D1C7
enemy_throw_anim_2:
        .byte $8E,$81,$86,$0A                ; D1C9
        .byte $99,$81,$91,$8F                ; D1CD
        .dbyt enemy_throw_anim_2             ; D1D1
enemy_throw_anim_3:
        .byte $8E,$01,$86,$0A                ; D1D3
        .byte $99,$01,$91,$8F                ; D1D7
        .dbyt enemy_throw_anim_2             ; D1DB

; Boss throwing pose, object type 10, index = direction (byte -3).
; Selected through the pointer table at $F89B (B447, types 10 and up only).
boss_throw_anim_type10_tbl:
        .dbyt boss_throw_anim_type10_0       ; D1DD
        .dbyt boss_throw_anim_type10_1       ; D1DF
boss_throw_anim_type10_0:
        .byte $B8,$80,$B0,$B9,$B1,$0B        ; D1E1
        .byte $A8,$80,$A0,$A9,$A1,$90        ; D1E7
        .dbyt boss_throw_anim_type10_0       ; D1ED
boss_throw_anim_type10_1:
        .byte $B9,$00,$B1,$B8,$B0,$0B        ; D1EF
        .byte $A9,$00,$A1,$A8,$A0,$90        ; D1F5
        .dbyt boss_throw_anim_type10_1       ; D1FB

; Boss throwing pose, object type 11, index = direction (byte -3).
; Selected through the pointer table at $F89B (B447, types 10 and up only).
boss_throw_anim_type11_tbl:
        .dbyt boss_throw_anim_type11_0       ; D1FD
        .dbyt boss_throw_anim_type11_1       ; D1FF
boss_throw_anim_type11_0:
        .byte $9A,$80,$92,$9B,$93,$0B        ; D201
        .byte $9E,$80,$96,$9F,$97,$90        ; D207
        .dbyt boss_throw_anim_type11_0       ; D20D
boss_throw_anim_type11_1:
        .byte $9B,$00,$93,$9A,$92,$0B        ; D20F
        .byte $9F,$00,$97,$9E,$96,$90        ; D215
        .dbyt boss_throw_anim_type11_1       ; D21B

; Boss throwing pose, object type 12, index = direction (byte -3).
; Selected through the pointer table at $F89B (B447, types 10 and up only).
boss_throw_anim_type12_tbl:
        .dbyt boss_throw_anim_type12_0       ; D21D
        .dbyt boss_throw_anim_type12_1       ; D21F
boss_throw_anim_type12_0:
        .byte $DA,$80,$D2,$DB,$D3,$0B        ; D221
        .byte $DE,$80,$D6,$DF,$D7,$90        ; D227
        .dbyt boss_throw_anim_type12_0       ; D22D
boss_throw_anim_type12_1:
        .byte $DB,$00,$D3,$DA,$D2,$0B        ; D22F
        .byte $DF,$00,$D7,$DE,$D6,$90        ; D235
        .dbyt boss_throw_anim_type12_1       ; D23B

; Boss throwing pose, object type 13, index = direction (byte -3).
; Selected through the pointer table at $F89B (B447, types 10 and up only).
boss_throw_anim_type13_tbl:
        .dbyt boss_throw_anim_type13_0       ; D23D
        .dbyt boss_throw_anim_type13_1       ; D23F
boss_throw_anim_type13_0:
        .byte $FA,$80,$F2,$FB,$F3,$0B        ; D241
        .byte $FE,$80,$F6,$FF,$F7,$90        ; D247
        .dbyt boss_throw_anim_type13_0       ; D24D
boss_throw_anim_type13_1:
        .byte $FB,$00,$F3,$FA,$F2,$0B        ; D24F
        .byte $FF,$00,$F7,$FE,$F6,$90        ; D255
        .dbyt boss_throw_anim_type13_1       ; D25B

; Boss throwing pose, object type 14, index = direction (byte -3).
; Selected through the pointer table at $F89B (B447, types 10 and up only).
boss_throw_anim_type14_tbl:
        .dbyt boss_throw_anim_type14_0       ; D25D
        .dbyt boss_throw_anim_type14_1       ; D25F
boss_throw_anim_type14_0:
        .byte $68,$80,$60,$69,$61,$0B        ; D261
        .byte $7C,$80,$74,$7D,$75,$90        ; D267
        .dbyt boss_throw_anim_type14_0       ; D26D
boss_throw_anim_type14_1:
        .byte $69,$00,$61,$68,$60,$0B        ; D26F
        .byte $7D,$00,$75,$7C,$74,$90        ; D275
        .dbyt boss_throw_anim_type14_1       ; D27B

; Animation lists of object type 10 (anim_set_tbl).
anim_type10_tbl:
        .dbyt anim_type10_0                  ; D27D
        .dbyt anim_type10_1                  ; D27F
        .dbyt anim_type10_2                  ; D281
        .dbyt anim_type10_1                  ; D283
anim_type10_0:
        .byte $AA,$80,$A2,$AB,$A3,$06        ; D285
        .byte $AC,$80,$A4,$AD,$A5,$06        ; D28B
        .byte $AE,$80,$A6,$AF,$A7,$06        ; D291
        .byte $AC,$80,$A4,$AD,$A5,$86        ; D297
        .dbyt anim_type10_0                  ; D29D
anim_type10_1:
        .byte $BA,$80,$B2,$BB,$B3,$86        ; D29F
        .dbyt anim_type10_1                  ; D2A5
anim_type10_2:
        .byte $AB,$00,$A3,$AA,$A2,$06        ; D2A7
        .byte $AD,$00,$A5,$AC,$A4,$06        ; D2AD
        .byte $AF,$00,$A7,$AE,$A6,$06        ; D2B3
        .byte $AD,$00,$A5,$AC,$A4,$86        ; D2B9
        .dbyt anim_type10_2                  ; D2BF

; Animation lists of object type 11 (anim_set_tbl).
anim_type11_tbl:
        .dbyt anim_type11_0                  ; D2C1
        .dbyt anim_type11_1                  ; D2C3
        .dbyt anim_type11_2                  ; D2C5
        .dbyt anim_type11_1                  ; D2C7
anim_type11_0:
        .byte $CC,$80,$C4,$CD,$C5,$06        ; D2C9
        .byte $CE,$80,$C6,$CF,$C7,$06        ; D2CF
        .byte $D8,$80,$D0,$D9,$D1,$06        ; D2D5
        .byte $CE,$80,$C6,$CF,$C7,$86        ; D2DB
        .dbyt anim_type11_0                  ; D2E1
anim_type11_1:
        .byte $9C,$80,$94,$9D,$95,$86        ; D2E3
        .dbyt anim_type11_1                  ; D2E9
anim_type11_2:
        .byte $CD,$00,$C5,$CC,$C4,$06        ; D2EB
        .byte $CF,$00,$C7,$CE,$C6,$06        ; D2F1
        .byte $D9,$00,$D1,$D8,$D0,$06        ; D2F7
        .byte $CF,$00,$C7,$CE,$C6,$86        ; D2FD
        .dbyt anim_type11_2                  ; D303

; Animation lists of object type 12 (anim_set_tbl).
anim_type12_tbl:
        .dbyt anim_type12_0                  ; D305
        .dbyt anim_type12_1                  ; D307
        .dbyt anim_type12_2                  ; D309
        .dbyt anim_type12_1                  ; D30B
anim_type12_0:
        .byte $EA,$80,$E2,$EB,$E3,$06        ; D30D
        .byte $EC,$80,$E4,$ED,$E5,$06        ; D313
        .byte $EE,$80,$E6,$EF,$E7,$06        ; D319
        .byte $EC,$80,$E4,$ED,$E5,$86        ; D31F
        .dbyt anim_type12_0                  ; D325
anim_type12_1:
        .byte $DC,$80,$D4,$DD,$D5,$86        ; D327
        .dbyt anim_type12_1                  ; D32D
anim_type12_2:
        .byte $EB,$00,$E3,$EA,$E2,$06        ; D32F
        .byte $ED,$00,$E5,$EC,$E4,$06        ; D335
        .byte $EF,$00,$E7,$EE,$E6,$06        ; D33B
        .byte $ED,$00,$E5,$EC,$E4,$86        ; D341
        .dbyt anim_type12_2                  ; D347

; Animation lists of object type 13 (anim_set_tbl).
anim_type13_tbl:
        .dbyt anim_type13_0                  ; D349
        .dbyt anim_type13_1                  ; D34B
        .dbyt anim_type13_2                  ; D34D
        .dbyt anim_type13_1                  ; D34F
anim_type13_0:
        .byte $4A,$80,$42,$4B,$43,$06        ; D351
        .byte $4C,$80,$44,$4D,$45,$86        ; D357
        .dbyt anim_type13_0                  ; D35D
anim_type13_1:
        .byte $FC,$80,$F4,$FD,$F5,$86        ; D35F
        .dbyt anim_type13_1                  ; D365
anim_type13_2:
        .byte $4B,$00,$43,$4A,$42,$06        ; D367
        .byte $4D,$00,$45,$4C,$44,$86        ; D36D
        .dbyt anim_type13_2                  ; D373

; Animation lists of object type 14 (anim_set_tbl).
anim_type14_tbl:
        .dbyt anim_type14_0                  ; D375
        .dbyt anim_type14_1                  ; D377
        .dbyt anim_type14_2                  ; D379
        .dbyt anim_type14_1                  ; D37B
anim_type14_0:
        .byte $78,$80,$70,$79,$71,$06        ; D37D
        .byte $7A,$80,$72,$7B,$73,$86        ; D383
        .dbyt anim_type14_0                  ; D389
anim_type14_1:
        .byte $6E,$80,$66,$6F,$67,$86        ; D38B
        .dbyt anim_type14_1                  ; D391
anim_type14_2:
        .byte $79,$00,$71,$78,$70,$06        ; D393
        .byte $7B,$00,$73,$7A,$72,$86        ; D399
        .dbyt anim_type14_2                  ; D39F

; Animation lists of object type 15 (anim_set_tbl).
anim_type15_tbl:
        .dbyt anim_type15_0                  ; D3A1
        .dbyt anim_type15_1                  ; D3A3
        .dbyt anim_type15_2                  ; D3A5
        .dbyt anim_type15_1                  ; D3A7
anim_type15_0:
        .byte $CC,$80,$C4,$CD,$C5,$06        ; D3A9
        .byte $CE,$80,$C6,$CF,$C7,$06        ; D3AF
        .byte $D8,$80,$D0,$D9,$D1,$06        ; D3B5
        .byte $CE,$80,$C6,$CF,$C7,$86        ; D3BB
        .dbyt anim_type15_0                  ; D3C1
anim_type15_1:
        .byte $9C,$80,$94,$9D,$95,$86        ; D3C3
        .dbyt anim_type15_1                  ; D3C9
anim_type15_2:
        .byte $CD,$00,$C5,$CC,$C4,$06        ; D3CB
        .byte $CF,$00,$C7,$CE,$C6,$06        ; D3D1
        .byte $D9,$00,$D1,$D8,$D0,$06        ; D3D7
        .byte $CF,$00,$C7,$CE,$C6,$86        ; D3DD
        .dbyt anim_type15_2                  ; D3E3

; Animation lists of object type 8 (anim_set_tbl).
anim_type8_tbl:
        .dbyt anim_type8_0                   ; D3E5
        .dbyt anim_type8_0                   ; D3E7
        .dbyt anim_type8_2                   ; D3E9
        .dbyt anim_type8_0                   ; D3EB
        .dbyt anim_type8_0                   ; D3ED
anim_type8_0:
        .byte $21,$80,$06                    ; D3EF
        .byte $29,$80,$86                    ; D3F2
        .dbyt anim_type8_0                   ; D3F5
anim_type8_2:
        .byte $21,$00,$06                    ; D3F7
        .byte $29,$00,$86                    ; D3FA
        .dbyt anim_type8_2                   ; D3FD

; Animation lists of object type 9 (anim_set_tbl).
anim_type9_tbl:
        .dbyt anim_type9_0                   ; D3FF
        .dbyt anim_type9_0                   ; D401
        .dbyt anim_type9_0                   ; D403
        .dbyt anim_type9_0                   ; D405
        .dbyt anim_type9_0                   ; D407
anim_type9_0:
        .byte $2E,$80,$03                    ; D409
        .byte $2E,$00,$83                    ; D40C
        .dbyt anim_type9_0                   ; D40F

; ---- Enemy dispatch tables (code pointers), used by the per-enemy update around $90C0-$9910.
; Object fields are offsets from the slot pointer X.
; enemy_attack_state_tbl: index = state(-$0F,X) - $10 (states $10-$13)
enemy_attack_state_tbl:
        .dbyt pose_end_launch_object         ; D411
        .dbyt pose_end_turn                  ; D413
        .dbyt pose_end_jump_kick             ; D415
        .dbyt pose_end_flying_kick           ; D417

; enemy_attack_check_tbl: index = attack type (3,X) 0-6; carry set = attack started (from $9344)
enemy_attack_check_tbl:
        .dbyt attack_none                    ; D419
        .dbyt attack_jump_kick_level         ; D41B
        .dbyt attack_flying_kick             ; D41D
        .dbyt attack_jump_kick_any           ; D41F
        .dbyt attack_flying_kick             ; D421
        .dbyt attack_charge                  ; D423
        .dbyt attack_never                   ; D425

; enemy_air_update_tbl: per attack type (3,X) 0-6, run while state = 3 (from $948F)
enemy_air_update_tbl:
        .dbyt air_rts                        ; D427
        .dbyt air_jump_kick                  ; D429
        .dbyt air_flying_kick                ; D42B
        .dbyt air_jump_kick_deep             ; D42D
        .dbyt air_flying_kick                ; D42F
        .dbyt air_charge                     ; D431
        .dbyt air_jump_kick_alias            ; D433

; enemy_spin_frame_tbl: 4 sprite code / flip sets selected by phase 9,X (from $95CB)
enemy_spin_frame_tbl:
        .dbyt spin_frame_0                   ; D435
        .dbyt spin_frame_1                   ; D437
        .dbyt spin_frame_2                   ; D439
        .dbyt spin_frame_3                   ; D43B

; enemy_behaviour_remap: new behaviour = tbl[2,X & $0F] (values over 7 use entry 0); swaps 6 and 7 ($96F8)
enemy_behaviour_remap:
        .byte $00,$01,$02,$03,$04,$05,$07,$06 ; D43D

; enemy_target_tbl: index = behaviour (2,X & $0F) 0-7; each sets the walk target 6,X / 7,X ($978C)
enemy_target_tbl:
        .dbyt target_player                  ; D445
        .dbyt target_route_1                 ; D447
        .dbyt target_route_2                 ; D449
        .dbyt target_route_3                 ; D44B
        .dbyt target_route_4                 ; D44D
        .dbyt target_route_5                 ; D44F
        .dbyt target_beside_player_a         ; D451
        .dbyt target_beside_player_b         ; D453

; ---- Waypoint lists for behaviours 1-5. Record = 2 bytes: target for field -$0C, target floor
; for field -$0A (copied to 6,X / 7,X at $97ED). Step = high nibble of 2,X, advanced before
; each load and wrapped below a limit, so entry 0 is used after a wrap. Each list holds one
; record more than the limit reaches (never used: the step is wrapped before it is read).
; enemy_path_1: 12 records reachable (limit $C0)
enemy_path_1:
        .byte $50,$60                        ; D455
        .byte $10,$60                        ; D457
        .byte $10,$20                        ; D459
        .byte $50,$20                        ; D45B
        .byte $A0,$60                        ; D45D
        .byte $F0,$60                        ; D45F
        .byte $A0,$A0                        ; D461
        .byte $50,$A0                        ; D463
        .byte $10,$A0                        ; D465
        .byte $50,$60                        ; D467
        .byte $A0,$60                        ; D469
        .byte $F0,$20                        ; D46B
        .byte $A0,$20                        ; D46D

; enemy_path_2: 9 records reachable (limit $90)
enemy_path_2:
        .byte $A0,$60                        ; D46F
        .byte $F0,$60                        ; D471
        .byte $F0,$20                        ; D473
        .byte $10,$20                        ; D475
        .byte $10,$60                        ; D477
        .byte $50,$60                        ; D479
        .byte $10,$A0                        ; D47B
        .byte $50,$A0                        ; D47D
        .byte $A0,$A0                        ; D47F
        .byte $F0,$A0                        ; D481

; enemy_path_3: 13 records reachable (limit $D0)
enemy_path_3:
        .byte $50,$20                        ; D483
        .byte $A0,$20                        ; D485
        .byte $A0,$60                        ; D487
        .byte $A0,$A0                        ; D489
        .byte $F0,$A0                        ; D48B
        .byte $F0,$60                        ; D48D
        .byte $F0,$20                        ; D48F
        .byte $A0,$60                        ; D491
        .byte $50,$60                        ; D493
        .byte $10,$20                        ; D495
        .byte $10,$60                        ; D497
        .byte $10,$A0                        ; D499
        .byte $50,$A0                        ; D49B
        .byte $50,$60                        ; D49D

; enemy_path_4: 13 records reachable (limit $D0)
enemy_path_4:
        .byte $10,$A0                        ; D49F
        .byte $50,$A0                        ; D4A1
        .byte $A0,$A0                        ; D4A3
        .byte $F0,$A0                        ; D4A5
        .byte $10,$60                        ; D4A7
        .byte $50,$60                        ; D4A9
        .byte $A0,$60                        ; D4AB
        .byte $F0,$60                        ; D4AD
        .byte $10,$20                        ; D4AF
        .byte $F0,$20                        ; D4B1
        .byte $F0,$60                        ; D4B3
        .byte $A0,$60                        ; D4B5
        .byte $50,$60                        ; D4B7
        .byte $10,$60                        ; D4B9

; enemy_path_5: 12 records reachable (limit $C0)
enemy_path_5:
        .byte $A0,$60                        ; D4BB
        .byte $A0,$20                        ; D4BD
        .byte $F0,$20                        ; D4BF
        .byte $F0,$60                        ; D4C1
        .byte $A0,$A0                        ; D4C3
        .byte $A0,$60                        ; D4C5
        .byte $50,$A0                        ; D4C7
        .byte $50,$60                        ; D4C9
        .byte $10,$A0                        ; D4CB
        .byte $10,$60                        ; D4CD
        .byte $10,$20                        ; D4CF
        .byte $50,$60                        ; D4D1
        .byte $50,$20                        ; D4D3

; enemy_vert_speed_tbl: velocity stored to ,X (axis of field -$0A), indexed by direction -3,X 0-3 ($984F)
enemy_vert_speed_tbl:
        .dbyt $0000,$0280,$0000,$0580        ; D4D5

; stage_tune_stub_tbl: sound request stub per stage (stage_in_loop 0-4). Its only reader is the
; routine at $9923, for which no caller is known.
stage_tune_stub_tbl:
        .dbyt snd_music_0a                   ; D4DD
        .dbyt snd_music_0f                   ; D4DF
        .dbyt snd_music_0e                   ; D4E1
        .dbyt snd_music_0c                   ; D4E3
        .dbyt snd_music_01                   ; D4E5

; boss_hit_check_tbl: hit test against the player, index = boss_state (boss_state) 0-6,
; +7 when boss_dir (facing) is non-zero; carry set = hit ($9A64)
boss_hit_check_tbl:
        .dbyt hitbox_body                    ; D4E7
        .dbyt hitbox_body_or_limb            ; D4E9
        .dbyt hitbox_body                    ; D4EB
        .dbyt hitbox_wide                    ; D4ED
        .dbyt hitbox_body                    ; D4EF
        .dbyt hitbox_body_or_limb            ; D4F1
        .dbyt hitbox_medium_wide             ; D4F3
        .dbyt hitbox_one_side                ; D4F5
        .dbyt hitbox_body_or_limb            ; D4F7
        .dbyt hitbox_one_side                ; D4F9
        .dbyt hitbox_wide                    ; D4FB
        .dbyt hitbox_one_side                ; D4FD
        .dbyt hitbox_body_or_limb            ; D4FF
        .dbyt hitbox_long_side               ; D501

; orbit_quadrant_tbl: circular movement, one routine per quadrant 0D,X 0-3 ($9C55)
orbit_quadrant_tbl:
        .dbyt orbit_quadrant_0               ; D503
        .dbyt orbit_quadrant_1               ; D505
        .dbyt orbit_quadrant_2               ; D507
        .dbyt orbit_quadrant_3               ; D509

; sine_quadrant_tbl: oscillating movement, one routine per quadrant 7,X 0-3 ($9CFE)
sine_quadrant_tbl:
        .dbyt wave_quadrant_0                ; D50B
        .dbyt wave_quadrant_1                ; D50D
        .dbyt wave_quadrant_2                ; D50F
        .dbyt wave_quadrant_3                ; D511

; ---- difficulty_tbl: 7-byte records, index = difficulty_copy (difficulty) clamped to $1F ($9D4F).
; +0 formation of behaviour types (record number in formation_behaviour_tbl)
; +1 formation of attack types (record number in formation_attack_tbl)
; +3 attack wind-up count compared with 0D,X ($9330)
; +2, +4..+6 are zero in every record; no reader found
difficulty_tbl:
        .byte $00,$00,$00,$FF,$00,$00,$00    ; D513
        .byte $00,$06,$00,$FF,$00,$00,$00    ; D51A
        .byte $00,$05,$00,$FF,$00,$00,$00    ; D521
        .byte $00,$07,$00,$FF,$00,$00,$00    ; D528
        .byte $00,$06,$00,$FF,$00,$00,$00    ; D52F
        .byte $00,$07,$00,$7F,$00,$00,$00    ; D536
        .byte $00,$08,$00,$3F,$00,$00,$00    ; D53D
        .byte $01,$09,$00,$1F,$00,$00,$00    ; D544
        .byte $01,$0A,$00,$3F,$00,$00,$00    ; D54B
        .byte $01,$05,$00,$3F,$00,$00,$00    ; D552
        .byte $02,$01,$00,$1F,$00,$00,$00    ; D559
        .byte $02,$02,$00,$1F,$00,$00,$00    ; D560
        .byte $02,$03,$00,$0F,$00,$00,$00    ; D567
        .byte $03,$0A,$00,$0F,$00,$00,$00    ; D56E
        .byte $03,$06,$00,$0F,$00,$00,$00    ; D575
        .byte $03,$07,$00,$0F,$00,$00,$00    ; D57C
        .byte $04,$08,$00,$0F,$00,$00,$00    ; D583
        .byte $04,$09,$00,$0F,$00,$00,$00    ; D58A
        .byte $04,$0A,$00,$0F,$00,$00,$00    ; D591
        .byte $05,$00,$00,$0F,$00,$00,$00    ; D598
        .byte $05,$07,$00,$0F,$00,$00,$00    ; D59F
        .byte $05,$08,$00,$07,$00,$00,$00    ; D5A6
        .byte $06,$09,$00,$07,$00,$00,$00    ; D5AD
        .byte $06,$0A,$00,$07,$00,$00,$00    ; D5B4
        .byte $06,$00,$00,$07,$00,$00,$00    ; D5BB
        .byte $07,$07,$00,$07,$00,$00,$00    ; D5C2
        .byte $07,$08,$00,$0F,$00,$00,$00    ; D5C9
        .byte $07,$09,$00,$0F,$00,$00,$00    ; D5D0
        .byte $08,$0A,$00,$07,$00,$00,$00    ; D5D7
        .byte $08,$07,$00,$07,$00,$00,$00    ; D5DE
        .byte $08,$08,$00,$07,$00,$00,$00    ; D5E5
        .byte $09,$09,$00,$03,$00,$00,$00    ; D5EC

; 4 further records: not reachable through $9D4F (index capped at $1F); no other reader found
difficulty_tbl_unused:
        .byte $09,$0A,$00,$03,$00,$00,$00    ; D5F3
        .byte $09,$01,$00,$03,$00,$00,$00    ; D5FA
        .byte $09,$0A,$00,$03,$00,$00,$00    ; D601
        .byte $09,$0A,$00,$03,$00,$00,$00    ; D608

; ---- formation_behaviour_tbl: 8-byte records. Byte k = number of enemy slots given
; behaviour k (2,X) 0-7, filled in order until all 3 or 5 slots are used ($7538).
formation_behaviour_tbl:
        .byte $01,$01,$00,$01,$00,$01,$01,$0F ; D60F
        .byte $01,$01,$00,$00,$01,$01,$01,$0F ; D617
        .byte $01,$01,$00,$01,$00,$01,$01,$0F ; D61F
        .byte $01,$01,$00,$01,$00,$01,$01,$0F ; D627
        .byte $01,$01,$00,$01,$00,$01,$01,$0F ; D62F
        .byte $02,$01,$00,$01,$00,$01,$00,$0F ; D637
        .byte $02,$01,$00,$01,$00,$01,$00,$0F ; D63F
        .byte $02,$01,$00,$01,$00,$01,$00,$0F ; D647
        .byte $02,$01,$00,$00,$01,$01,$01,$0F ; D64F
        .byte $02,$01,$00,$00,$01,$01,$01,$0F ; D657

; ---- formation_attack_tbl: 7-byte records. Byte k = number of enemy slots given
; attack type k (3,X) 0-6, filled like formation_behaviour_tbl ($7577).
formation_attack_tbl:
        .byte $05,$00,$00,$00,$00,$00,$0F    ; D65F
        .byte $00,$05,$00,$00,$00,$00,$0F    ; D666
        .byte $00,$00,$05,$00,$00,$00,$0F    ; D66D
        .byte $00,$00,$00,$05,$00,$00,$0F    ; D674
        .byte $00,$00,$00,$00,$05,$00,$0F    ; D67B
        .byte $00,$00,$00,$00,$00,$05,$0F    ; D682
        .byte $03,$00,$00,$00,$00,$02,$0F    ; D689
        .byte $01,$02,$00,$00,$00,$02,$0F    ; D690
        .byte $00,$03,$00,$00,$00,$02,$0F    ; D697
        .byte $00,$01,$02,$00,$01,$01,$0F    ; D69E
        .byte $00,$02,$03,$00,$01,$00,$0F    ; D6A5
        .byte $00,$00,$00,$00,$00,$00,$0F    ; D6AC
        .byte $00,$00,$00,$00,$00,$00,$0F    ; D6B3
        .byte $00,$00,$00,$00,$00,$00,$0F    ; D6BA
        .byte $00,$00,$00,$00,$00,$00,$0F    ; D6C1
        .byte $00,$00,$00,$00,$00,$00,$0F    ; D6C8

; enemy_walk_speed_tbl: 16-bit speed per difficulty difficulty (+5 when 4,X >= $0A), capped at $1F ($985B)
enemy_walk_speed_tbl:
        .dbyt $0090,$00A0,$00B0,$00C0,$00B0,$00B0,$00C0,$00D0 ; D6CF
        .dbyt $00F0,$00C0,$00D0,$00E0,$00F0,$0100,$00B0,$00C0 ; D6DF
        .dbyt $00D0,$00E0,$0100,$0100,$0110,$0120,$0130,$0140 ; D6EF
        .dbyt $0140,$0140,$0140,$0140,$0140,$0150,$0160,$0170 ; D6FF

; 4 words past the $1F cap: no reader found
enemy_walk_speed_unused:
        .dbyt $0180,$0190,$01A0,$01B0        ; D70F

; attack_rate_mask_tbl: mask ANDed with frame counter frame_count_lo; the launch routine acts only on 0.
; Index capped at $1F. $B373 (boss) indexes it with the difficulty (difficulty); $B095 (enemies)
; indexes it with boss_state (boss_state) after testing difficulty >= 6 (probably meant difficulty). At runtime this is the 5th enemy slot state when no boss is present.
attack_rate_mask_tbl:
        .byte $FF,$FF,$7F,$7F,$3F,$7F,$3F,$3F,$1F,$1F,$3F,$3F,$3F,$1F,$1F,$3F ; D717
        .byte $1F,$1F,$1F,$0F,$3F,$1F,$0F,$1F,$0F,$0F,$0F,$07,$07,$07,$07,$03 ; D727

; ---- Boss state tables (code pointers). X = boss_ctl_ix; state = -$0F,X, step = -$0D,X.
; boss_state_tbl: states 0-11 ($9D74)
boss_state_tbl:
        .dbyt boss_idle                      ; D737
        .dbyt boss_st_approach               ; D739
        .dbyt boss_st_dodge                  ; D73B
        .dbyt boss_st_strike_a               ; D73D
        .dbyt boss_st_jump_up                ; D73F
        .dbyt boss_st_jump_kick              ; D741
        .dbyt boss_st_strike_b               ; D743
        .dbyt boss_idle                      ; D745
        .dbyt boss_st_defeated               ; D747
        .dbyt boss_st_weapon_a               ; D749
        .dbyt boss_st_long_jump              ; D74B
        .dbyt boss_st_weapon_b               ; D74D

; boss_st1_step_tbl: steps of state 1
boss_st1_step_tbl:
        .dbyt approach_init                  ; D74F
        .dbyt approach_walk                  ; D751
        .dbyt approach_recover               ; D753

; boss_st2_step_tbl: steps of state 2
boss_st2_step_tbl:
        .dbyt dodge_init                     ; D755
        .dbyt dodge_move                     ; D757

; boss_st3_step_tbl: steps of state 3
boss_st3_step_tbl:
        .dbyt strike_a_init                  ; D759
        .dbyt strike_a_wait                  ; D75B

; boss_st4_step_tbl: steps of state 4
boss_st4_step_tbl:
        .dbyt boss_jump_init                 ; D75D
        .dbyt boss_jump_fall                 ; D75F

; boss_st5_step_tbl: steps of state 5
boss_st5_step_tbl:
        .dbyt jump_kick_init                 ; D761
        .dbyt jump_kick_fly                  ; D763

; boss_st6_step_tbl: steps of state 6
boss_st6_step_tbl:
        .dbyt strike_b_init                  ; D765
        .dbyt strike_b_wait                  ; D767

; boss_st7_step_tbl: steps of the handler entered from $919F when boss_state = 7
boss_st7_step_tbl:
        .dbyt hurt_init                      ; D769
        .dbyt hurt_slide                     ; D76B
        .dbyt hurt_shake                     ; D76D

; boss_st8_step_tbl: steps of state 8
boss_st8_step_tbl:
        .dbyt defeated_init                  ; D76F
        .dbyt defeated_fly                   ; D771

; boss_st9_step_tbl: steps of state 9
boss_st9_step_tbl:
        .dbyt weapon_a_frame0                ; D773
        .dbyt weapon_a_frame1                ; D775
        .dbyt weapon_a_frame2                ; D777
        .dbyt weapon_a_end                   ; D779

; boss_part_attr_tbl: per stage (stage_in_loop), ORed into the attribute of the parts from boss_st9_parts / boss_st11_parts; all zero
boss_part_attr_tbl:
        .byte $00,$00,$00,$00,$00            ; D77B

; ---- boss_st9_parts: 3 records x 3 bytes = sprite codes of 3 extra parts (boss flame), 0 = part off.
; Record B*3 is read at $A0C0. $A0EC and $A100 pass B = 1 and 2; the first pass ($A065 after
; $A061) does not load Y, so record 0 is never addressed through this label (original slip).
boss_st9_parts:
        .byte $65,$00,$00                    ; D780
        .byte $76,$77,$00                    ; D783
        .byte $76,$2B,$77                    ; D786

; boss_st10_step_tbl: steps of state 10
boss_st10_step_tbl:
        .dbyt long_jump_init                 ; D789
        .dbyt long_jump_fly                  ; D78B

; boss_st11_step_tbl: steps of state 11
boss_st11_step_tbl:
        .dbyt weapon_b_frame0                ; D78D
        .dbyt weapon_b_frame1                ; D78F
        .dbyt weapon_b_frame2                ; D791
        .dbyt weapon_b_end                   ; D793

; boss_st11_parts: same record format as boss_st9_parts, records 0-2 ($A187, $A20A, $A21E)
boss_st11_parts:
        .byte $4F,$00,$00                    ; D795
        .byte $52,$4F,$00                    ; D798
        .byte $52,$52,$4F                    ; D79B

; ---- boss_pose_ptr_tbl: one pose set per boss, index = (4,Y & $7F) - $0A ($A24D).
; Pose set: 5 poses (3,X 0-4) x 12 bytes = two 6-byte records (second used when -3,X is
; non-zero). Record: +0..+4 sprite codes stored to -8,X  $18,X  -8,Y  $18,Y  $38,X
; ($33 = blank, that part is switched off); +5 offset added to -$0C,X giving $30,X / $34,X.
boss_pose_ptr_tbl:
        .dbyt boss_pose_set_0                ; D79E
        .dbyt boss_pose_set_1                ; D7A0
        .dbyt boss_pose_set_2                ; D7A2
        .dbyt boss_pose_set_3                ; D7A4
        .dbyt boss_pose_set_4                ; D7A6

; boss_pose_set_0: stage_in_loop 0
boss_pose_set_0:
        .byte $B9,$B1,$B8,$B0,$33,$10        ; D7A8
        .byte $B8,$B0,$B9,$B1,$33,$E0        ; D7AE
        .byte $BD,$B5,$BC,$B4,$B6,$10        ; D7B4
        .byte $BC,$B4,$BD,$B5,$B6,$E0        ; D7BA
        .byte $BF,$33,$BE,$33,$33,$10        ; D7C0
        .byte $BE,$33,$BF,$33,$33,$10        ; D7C6
        .byte $A9,$A1,$A8,$A0,$33,$10        ; D7CC
        .byte $A8,$A0,$A9,$A1,$33,$E0        ; D7D2
        .byte $BB,$B3,$BA,$B2,$33,$10        ; D7D8
        .byte $BA,$B2,$BB,$B3,$33,$E0        ; D7DE

; boss_pose_set_1: stage_in_loop 1
boss_pose_set_1:
        .byte $9B,$93,$9A,$92,$33,$10        ; D7E4
        .byte $9A,$92,$9B,$93,$33,$E0        ; D7EA
        .byte $C9,$C1,$C8,$C0,$C2,$10        ; D7F0
        .byte $C8,$C0,$C9,$C1,$C2,$E0        ; D7F6
        .byte $CB,$33,$CA,$33,$33,$10        ; D7FC
        .byte $CA,$33,$CB,$33,$33,$10        ; D802
        .byte $9F,$97,$9E,$96,$33,$10        ; D808
        .byte $9E,$96,$9F,$97,$33,$E0        ; D80E
        .byte $9D,$95,$9C,$94,$33,$10        ; D814
        .byte $9C,$94,$9D,$95,$33,$E0        ; D81A

; boss_pose_set_2: stage_in_loop 2
boss_pose_set_2:
        .byte $DB,$D3,$DA,$D2,$33,$10        ; D820
        .byte $DA,$D2,$DB,$D3,$33,$E0        ; D826
        .byte $DF,$D7,$DE,$D6,$C3,$10        ; D82C
        .byte $DE,$D6,$DF,$D7,$C3,$E0        ; D832
        .byte $F1,$33,$F0,$33,$33,$10        ; D838
        .byte $F0,$33,$F1,$33,$33,$10        ; D83E
        .byte $E9,$E1,$E8,$E0,$33,$10        ; D844
        .byte $E8,$E0,$E9,$E1,$33,$E0        ; D84A
        .byte $DD,$D5,$DC,$D4,$33,$10        ; D850
        .byte $DC,$D4,$DD,$D5,$33,$E0        ; D856

; boss_pose_set_4: stage_in_loop 4
boss_pose_set_4:
        .byte $69,$61,$68,$60,$33,$10        ; D85C
        .byte $68,$60,$69,$61,$33,$E0        ; D862
        .byte $6B,$63,$6A,$62,$64,$10        ; D868
        .byte $6A,$62,$6B,$63,$64,$E0        ; D86E
        .byte $6D,$33,$6C,$33,$33,$10        ; D874
        .byte $6C,$33,$6D,$33,$33,$10        ; D87A
        .byte $7D,$75,$7C,$74,$33,$10        ; D880
        .byte $7C,$74,$7D,$75,$33,$E0        ; D886
        .byte $6F,$67,$6E,$66,$33,$10        ; D88C
        .byte $6E,$66,$6F,$67,$33,$E0        ; D892

; boss_pose_set_3: stage_in_loop 3
boss_pose_set_3:
        .byte $FB,$F3,$FA,$F2,$33,$10        ; D898
        .byte $FA,$F2,$FB,$F3,$33,$E0        ; D89E
        .byte $49,$41,$48,$40,$B7,$10        ; D8A4
        .byte $48,$40,$49,$41,$B7,$E0        ; D8AA
        .byte $F9,$33,$F8,$33,$33,$10        ; D8B0
        .byte $F8,$33,$F9,$33,$33,$10        ; D8B6
        .byte $FF,$F7,$FE,$F6,$33,$10        ; D8BC
        .byte $FE,$F6,$FF,$F7,$33,$E0        ; D8C2
        .byte $FD,$F5,$FC,$F4,$33,$10        ; D8C8
        .byte $FC,$F4,$FD,$F5,$33,$E0        ; D8CE

; boss_action_range_tbl: 6 records {min, max, new state}; chosen by |boss - player| along -$0C ($A381)
boss_action_range_tbl:
        .byte $01,$14,$06                    ; D8D4
        .byte $15,$24,$01                    ; D8D7
        .byte $25,$29,$09                    ; D8DA
        .byte $2A,$31,$05                    ; D8DD
        .byte $32,$36,$09                    ; D8E0
        .byte $37,$40,$05                    ; D8E3

; boss_counter_range_tbl: 3 records {min, max, state}; the record whose state (2,3,4) matches
; the request picked from pl_action is taken if the distance is in range ($A34B)
boss_counter_range_tbl:
        .byte $27,$2C,$02                    ; D8E6
        .byte $2D,$34,$03                    ; D8E9
        .byte $35,$3F,$04                    ; D8EC

; door_state_tbl: handler per state byte ,U of the two objects at spawner_records ($A452)
door_state_tbl:
        .dbyt door_idle                      ; D8EF
        .dbyt door_open                      ; D8F1
        .dbyt door_wait_slot                 ; D8F3
        .dbyt door_blink                     ; D8F5
        .dbyt door_close                     ; D8F7
        .dbyt door_cooldown                  ; D8F9

; door_gfx_b_ptr_tbl: per stage (stage_x2 = stage*2); drawn at $A52B after the enemy has come out (closed door)
door_gfx_b_ptr_tbl:
        .dbyt door_gfx_b_0                   ; D8FB
        .dbyt door_gfx_b_1                   ; D8FD
        .dbyt door_gfx_b_2                   ; D8FF
        .dbyt door_gfx_b_3                   ; D901
        .dbyt door_gfx_b_4                   ; D903

; ---- Door tile blocks: rows of tile codes (row width = 8,U), ended by a 0 byte ($A560)
door_gfx_b_4:
        .byte $96,$A6,$B6,$C6                ; D905
        .byte $86,$F9,$F9,$F9                ; D909
        .byte $96,$A6,$B6,$C6                ; D90D
        .byte $00                            ; D911
door_gfx_b_3:
        .byte $8D,$9D,$9D,$9D                ; D912
        .byte $8E,$9E,$AE,$9E                ; D916
        .byte $8D,$9D,$9D,$9D                ; D91A
        .byte $00                            ; D91E
door_gfx_b_2:
        .byte $88,$88,$88,$98                ; D91F
        .byte $A8,$A8,$A8,$A8                ; D923
        .byte $88,$88,$88,$98                ; D927
        .byte $00                            ; D92B
door_gfx_b_1:
        .byte $32,$0E,$1E,$2F                ; D92C
        .byte $32,$0F,$1F,$3F                ; D930
        .byte $32,$0E,$1E,$2F                ; D934
        .byte $00                            ; D938
door_gfx_b_0:
        .byte $83,$93,$93,$B3                ; D939
        .byte $84,$94,$A4,$B4                ; D93D
        .byte $83,$93,$93,$B3                ; D941
        .byte $00                            ; D945

; door_gfx_a_ptr_tbl: per stage; drawn at $A45B before the enemy comes out (open door)
door_gfx_a_ptr_tbl:
        .dbyt door_gfx_a_0                   ; D946
        .dbyt door_gfx_a_1                   ; D948
        .dbyt door_gfx_a_2                   ; D94A
        .dbyt door_gfx_a_3                   ; D94C
        .dbyt door_gfx_a_4                   ; D94E
door_gfx_a_4:
        .byte $C8,$D8,$E8,$F8                ; D950
        .byte $B8,$10,$10,$10                ; D954
        .byte $C8,$D8,$E8,$F8                ; D958
        .byte $00                            ; D95C
door_gfx_a_3:
        .byte $EC,$FC,$FC,$FC                ; D95D
        .byte $DD,$10,$10,$10                ; D961
        .byte $EC,$FC,$FC,$FC                ; D965
        .byte $00                            ; D969
door_gfx_a_2:
        .byte $B8,$B8,$B8,$C8                ; D96A
        .byte $FF,$FF,$FF,$FF                ; D96E
        .byte $B8,$B8,$B8,$C8                ; D972
        .byte $00                            ; D976
door_gfx_a_1:
        .byte $32,$0D,$1D,$2F                ; D977
        .byte $32,$FF,$FF,$FF                ; D97B
        .byte $32,$0D,$1D,$2F                ; D97F
        .byte $00                            ; D983
door_gfx_a_0:
        .byte $86,$96,$96,$97                ; D984
        .byte $87,$FF,$FF,$FF                ; D988
        .byte $86,$96,$96,$97                ; D98C
        .byte $00                            ; D990

; time_warning_state_tbl: handlers indexed by time_warning_step ($A588); enabled by hurry_active when the stage timer stage_timer reaches $0280 (time warning)
time_warning_state_tbl:
        .dbyt warning_init                   ; D991
        .dbyt warning_enter                  ; D993
        .dbyt warning_leave                  ; D995

; time_warning_init_tbl: 2 records {value for -$10, -$0C and 4,X ; value for -8,X} ($A58A)
time_warning_init_tbl:
        .byte $F7,$22                        ; D997
        .byte $07,$2A                        ; D999

; time_warning_tune_tbl: per stage (stage_x2) tune request stub, called when a game is active ($A5B2)
time_warning_tune_tbl:
        .dbyt snd_music_0a_tempo7            ; D99B
        .dbyt snd_music_0f_tempo7            ; D99D
        .dbyt snd_music_0e_tempo4            ; D99F
        .dbyt snd_music_0c_tempo7            ; D9A1
        .dbyt snd_music_01_tempo6            ; D9A3

; enemy_count_tile_tbl: tile for the remainder (enemies_left mod 3) of the enemy count display (enemies left) ($A5FD)
enemy_count_tile_tbl:
        .byte $10,$6F,$5F                    ; D9A5

; ---- Sound request strings: request bytes queued in order by snd_request ($AE6E);
; bit 7 marks the last one and is stripped. Request values: see sfx_stream_table.
sreq_stop:
        .byte $80                            ; D9A8
sreq_sfx_05:
        .byte $85                            ; D9A9
sreq_sfx_12:
        .byte $92                            ; D9AA
sreq_sfx_07:
        .byte $87                            ; D9AB
sreq_stop_sfx_01:
        .byte $00,$81                        ; D9AC
sreq_sfx_03:
        .byte $83                            ; D9AE
sreq_stop_sfx_02:
        .byte $00,$82                        ; D9AF
sreq_sfx_0a:
        .byte $8A                            ; D9B1
sreq_sfx_06:
        .byte $86                            ; D9B2
sreq_sfx_09:
        .byte $89                            ; D9B3
sreq_sfx_10:
        .byte $90                            ; D9B4
sreq_sfx_0b:
        .byte $8B                            ; D9B5
sreq_sfx_07_b:
        .byte $87                            ; D9B6
sreq_sfx_0e:
        .byte $8E                            ; D9B7
sreq_sfx_15:
        .byte $95                            ; D9B8
sreq_sfx_16:
        .byte $96                            ; D9B9
sreq_sfx_08:
        .byte $88                            ; D9BA
sreq_sfx_0d:
        .byte $8D                            ; D9BB
sreq_sfx_04:
        .byte $84                            ; D9BC
sreq_sfx_0c:
        .byte $8C                            ; D9BD
sreq_sfx_14:
        .byte $94                            ; D9BE
sreq_sfx_0f:
        .byte $8F                            ; D9BF
sreq_sfx_17:
        .byte $97                            ; D9C0
sreq_stop_song_6:
        .byte $00,$C6                        ; D9C1
sreq_stop_song_8:
        .byte $00,$C8                        ; D9C3
sreq_song_4:
        .byte $C4                            ; D9C5
sreq_song_d:
        .byte $CD                            ; D9C6
sreq_song_9:
        .byte $C9                            ; D9C7
sreq_song_a:
        .byte $CA                            ; D9C8
sreq_song_f:
        .byte $CF                            ; D9C9
sreq_song_e:
        .byte $CE                            ; D9CA
sreq_song_c:
        .byte $CC                            ; D9CB
sreq_song_1:
        .byte $C1                            ; D9CC
sreq_song_a_tick7:
        .byte $4A,$A7                        ; D9CD
sreq_song_f_tick7:
        .byte $4F,$A7                        ; D9CF
sreq_song_e_tick4:
        .byte $4E,$A4                        ; D9D1
sreq_song_c_tick7:
        .byte $4C,$A7                        ; D9D3
sreq_song_1_tick6:
        .byte $41,$A6                        ; D9D5

; ---- floor_seg_ptr_tbl: per stage (stage_x2 = stage*2), read by the floor test at $AFDC.
; List: 5-byte records {floor height, left (16 bit), right (16 bit)}, height 0 ends the list.
; left/right are compared with the object position (field -$0C) plus scroll camera_x; a record
; matches when the height is 0..$0C above field -$0A minus 1.
floor_seg_ptr_tbl:
        .dbyt floor_segs_stage0              ; D9D7
        .dbyt floor_segs_stage1              ; D9D9
        .dbyt floor_segs_stage2              ; D9DB
        .dbyt floor_segs_stage3              ; D9DD
        .dbyt floor_segs_stage4              ; D9DF
floor_segs_stage4:
        .byte $A0,$00,$00,$00,$8B            ; D9E1
        .byte $A0,$00,$AD,$01,$5F            ; D9E6
        .byte $60,$00,$00,$00,$23            ; D9EB
        .byte $60,$00,$3D,$01,$5F            ; D9F0
        .byte $20,$00,$01,$01,$5F            ; D9F5
        .byte $00                            ; D9FA
floor_segs_stage3:
        .byte $A0,$00,$01,$00,$7A            ; D9FB
        .byte $A0,$00,$A2,$01,$5F            ; DA00
        .byte $60,$00,$01,$01,$5F            ; DA05
        .byte $20,$00,$01,$01,$5F            ; DA0A
        .byte $00                            ; DA0F
floor_segs_stage2:
        .byte $A0,$00,$42,$01,$06            ; DA10
        .byte $60,$00,$01,$00,$8B            ; DA15
        .byte $60,$00,$BD,$01,$5F            ; DA1A
        .byte $20,$00,$01,$01,$5F            ; DA1F
        .byte $00                            ; DA24
floor_segs_stage1:
        .byte $A0,$00,$1A,$00,$E4            ; DA25
        .byte $60,$00,$0A,$00,$F7            ; DA2A
        .byte $60,$01,$0C,$01,$5F            ; DA2F
        .byte $20,$00,$01,$01,$5F            ; DA34
        .byte $00                            ; DA39
floor_segs_stage0:
        .byte $A0,$00,$01,$00,$3A            ; DA3A
        .byte $A0,$00,$56,$01,$5F            ; DA3F
        .byte $60,$00,$01,$01,$5F            ; DA44
        .byte $20,$00,$01,$01,$5F            ; DA49
        .byte $00                            ; DA4E

; boss_throw_anim_ptr_tbl: index = 4,X - $0A, data passed to $664E when the boss launches the
; object at $33A0 (animation list, one entry per side) ($B43B)
boss_throw_anim_ptr_tbl:
        .dbyt boss_throw_anim_type10_tbl     ; DA4F
        .dbyt boss_throw_anim_type11_tbl     ; DA51
        .dbyt boss_throw_anim_type12_tbl     ; DA53
        .dbyt boss_throw_anim_type13_tbl     ; DA55
        .dbyt boss_throw_anim_type14_tbl     ; DA57

; sine_tbl: quarter wave, 64 entries 0..$FF. Code uses tbl[a] and tbl[$3F-a] as the two axes.
sine_tbl:
        .byte $00,$01,$06,$0D,$13,$19,$1F,$26,$2C,$32,$38,$3E,$44,$4A,$50,$56 ; DA59
        .byte $5C,$62,$68,$6D,$73,$79,$7E,$84,$89,$8E,$93,$99,$9E,$A2,$A7,$AC ; DA69
        .byte $B1,$B5,$B9,$BE,$C2,$C6,$CA,$CE,$D1,$D5,$D8,$DC,$DF,$E2,$E5,$E7 ; DA79
        .byte $EA,$ED,$EF,$F1,$F3,$F5,$F7,$F8,$FA,$FB,$FC,$FD,$FE,$FF,$FF,$FF ; DA89
msg_this_software:
        .dbyt $3F0A                          ; DA99
        .byte $54,$48,$49,$53,$40,$53,$4F,$46,$54,$57,$41,$52,$45,$40,$49,$53,$3F ; DA9B
msg_original_product:
        .dbyt $3F2C                          ; DAAC
        .byte $41,$4E,$40,$4F,$52,$49,$47,$49,$4E,$41,$4C,$40,$50,$52,$4F,$44,$55,$43,$54,$3F ; DAAE
msg_of_konami:
        .dbyt $3E8E                          ; DAC2
        .byte $4F,$46,$40,$4B,$4F,$4E,$41,$4D,$49,$3F ; DAC4
        .byte $FF,$FF,$FF,$FF                ; DACE
boss_intro_table:
        .dbyt boss_intro_start               ; DAD2
        .dbyt boss_intro_bonus               ; DAD4
        .dbyt boss_intro_clear_effects       ; DAD6
        .dbyt boss_intro_set_delay           ; DAD8
        .dbyt boss_intro_setup               ; DADA
