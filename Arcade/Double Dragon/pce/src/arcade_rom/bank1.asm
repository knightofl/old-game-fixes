; Bank 1 of the arcade ROM ($4000-$7FFF), HuCard banks 18-19. The game reads tables and data here at their old addresses; words are high byte first.
; The 6809 code between them is never run. It stays because some routines of the original read behind the end of a table.

        .segment "ARC1"

; 6809 code 4000-40AD, not run: v_draw_list_add, v_draw_list_send, v_floor_conveyor, v_floor_pit_4, v_floor_pit_6, v_floor_hazard_5, v_floor_probe,
; v_enemies_measure, v_enemies_rank, v_enemies_seek_items, v_enemy_state0_ai, v_enemy_state6_hold, v_enemy_state10_ambush, v_enemy_state11_leap,
; v_enemy_state12_climb, v_enemy_state17_shake, v_knockback_bounce, v_state19_boss_entry, v_enemy_frame_check, v_target_faces_enemy, v_heading_reverse,
; v_heading_to_target_x, v_ai_walk, v_climb_step_top, v_climb_step_bottom, v_climb_move, v_obj_move_commit, v_obj_move_collide, v_face_partner,
; v_autowalk_direction, v_enemy_unarmed_attack, v_energy_random_check, v_enemy_range_attack, v_enemy_state13_walk_in, v_enemy_state14_walk_in,
; v_enemy_state15_walk_in, v_react8_death, v_enemy_drop_behind, v_stub_61d4, v_enemy_load_target, v_drop_held_item, v_player_place_start,
; v_final_spawn, v_state1a_walk_to_edge, v_state1b_jump_down, v_intro_door_make_panels, v_clamp_y_mission_x0f, v_intro_door_open_step,
; v_player_double_tap, v_unused_4093, v_unused_4096, v_final_duel_check, v_demo_input_read, v_demo_input_write, v_react9_two_poses, v_unused_40a5,
; v_clamp_y_final, v_clamp_bottom_mission1
        .byte $7E,$41,$00,$7E,$41,$1E,$7E,$5C,$88,$7E,$5C,$EE,$7E,$5D,$D0,$7E
        .byte $5D,$DA,$7E,$5E,$19,$7E,$56,$F5,$7E,$57,$F6,$7E,$51,$9C,$7E,$43
        .byte $13,$7E,$4A,$F7,$7E,$4B,$7B,$7E,$4C,$0E,$7E,$4D,$90,$7E,$50,$61
        .byte $7E,$5E,$DE,$7E,$54,$FF,$7E,$5E,$91,$7E,$5B,$90,$7E,$51,$3E,$7E
        .byte $51,$2B,$7E,$44,$66,$7E,$4F,$7E,$7E,$4F,$FD,$7E,$4E,$4B,$7E,$53
        .byte $0A,$7E,$52,$9F,$7E,$51,$71,$7E,$5E,$55,$7E,$5F,$90,$7E,$60,$FB
        .byte $7E,$61,$69,$7E,$50,$A7,$7E,$50,$A7,$7E,$50,$A7,$7E,$42,$0B,$7E
        .byte $61,$BA,$7E,$61,$D4,$7E,$5B,$FD,$7E,$5C,$32,$7E,$61,$D5,$7E,$63
        .byte $76,$7E,$63,$DD,$7E,$64,$11,$7E,$62,$46,$7E,$64,$86,$7E,$62,$81
        .byte $7E,$63,$0D,$7E,$64,$AA,$7E,$64,$AA,$7E,$42,$79,$7E,$65,$01,$7E
        .byte $65,$26,$7E,$42,$D1,$7E,$64,$AA,$7E,$64,$AB,$7E,$64,$CD

; Rest of the vector table of an older build. The targets do not fit this ROM, nothing calls these.
stale_vectors:
        .byte $7E,$5D,$DC                ; 40AE
        .byte $7E,$72,$9C                ; 40B1
        .byte $7E,$72,$9D                ; 40B4
        .byte $7E,$6D,$63                ; 40B7
        .byte $7E,$6D,$D2                ; 40BA
        .byte $7E,$6E,$59                ; 40BD
        .byte $7E,$43,$C3                ; 40C0
        .byte $7E,$73,$5E                ; 40C3
        .byte $7E,$75,$39                ; 40C6
        .byte $7E,$75,$5F                ; 40C9
        .byte $7E,$75,$9C                ; 40CC
        .byte $7E,$66,$CC                ; 40CF
        .byte $7E,$77,$57                ; 40D2
        .byte $7E,$76,$74                ; 40D5  stale
        .byte $7E,$76,$2F                ; 40D8
        .byte $7E,$75,$A9                ; 40DB
        .byte $7E,$75,$EC                ; 40DE
        .byte $7E,$76,$B2                ; 40E1
        .byte $7E,$76,$FE                ; 40E4
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 40E7
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 40F1
        .byte $00,$00,$00,$00,$00        ; 40FB

; 6809 code 4100-42CC, not run: draw_list_add (code0/bank1_draw_list.asm), draw_list_send, react8_death (code1/bank1_reactions.asm), final_duel_check
; (code1/bank1_reactions.asm)
        .byte $34,$26,$10,$8E,$03,$81,$B6,$03,$A1,$81,$20,$24,$0F,$E6,$02,$C4
        .byte $7F,$C1,$7F,$27,$07,$AF,$A6,$8B,$02,$B7,$03,$A1,$35,$A6,$34,$40
        .byte $96,$3A,$8A,$10,$97,$3A,$B7,$38,$08,$B6,$38,$02,$84,$10,$26,$F9
        .byte $7F,$20,$00,$DC,$3C,$FD,$21,$F9,$DC,$3F,$FD,$21,$FB,$96,$2B,$B7
        .byte $21,$FE,$7F,$21,$FD,$7D,$03,$A1,$10,$27,$00,$A7,$10,$8E,$03,$81
        .byte $CE,$20,$01,$5F,$AE,$A5,$A6,$01,$A7,$C4,$A6,$02,$A7,$41,$A6,$04
        .byte $A7,$42,$A6,$05,$A7,$43,$A6,$06,$A7,$44,$A6,$07,$A7,$45,$A6,$08
        .byte $A7,$46,$A6,$09,$A7,$47,$A6,$88,$16,$84,$06,$27,$12,$AE,$88,$2D
        .byte $A6,$01,$A7,$C4,$A6,$88,$16,$84,$02,$27,$04,$A6,$02,$A7,$41,$AE
        .byte $A5,$A6,$88,$1B,$84,$3F,$81,$06,$27,$16,$81,$0A,$27,$12,$81,$08
        .byte $27,$0E,$81,$07,$26,$28,$A6,$01,$81,$04,$25,$22,$81,$08,$24,$1E
        .byte $A6,$01,$81,$02,$24,$09,$A6,$88,$16,$84,$06,$27,$11,$20,$03,$AE
        .byte $88,$2D,$A6,$01,$81,$00,$27,$06,$A6,$C4,$8A,$80,$A7,$C4,$A6,$01
        .byte $81,$02,$24,$0F,$AE,$88,$2D,$A6,$01,$81,$02,$24,$06,$A6,$C4,$84
        .byte $7F,$A7,$C4,$33,$48,$CB,$02,$F1,$03,$A1,$10,$25,$FF,$66,$1E,$03
        .byte $F7,$20,$00,$96,$3A,$84,$EF,$97,$3A,$B7,$38,$08,$B6,$38,$02,$84
        .byte $10,$27,$F9,$B7,$38,$0F,$7F,$03,$A1,$35,$C0,$34,$76,$10,$8E,$42
        .byte $CD,$A6,$88,$1B,$2B,$31,$A6,$88,$15,$85,$40,$10,$26,$00,$58,$BD
        .byte $FE,$64,$A6,$A4,$AA,$03,$A7,$02,$86,$08,$A7,$88,$19,$A6,$88,$21
        .byte $27,$08,$BD,$5C,$32,$86,$01,$A7,$A8,$1B,$A6,$88,$16,$84,$F9,$A7
        .byte $88,$16,$86,$97,$BD,$64,$77,$6A,$88,$19,$26,$15,$6C,$88,$18,$A6
        .byte $88,$18,$81,$04,$24,$0D,$E6,$A6,$EA,$03,$E7,$02,$C6,$08,$E7,$88
        .byte $19,$20,$14,$6F,$84,$A6,$88,$4C,$8A,$80,$6D,$88,$48,$26,$02,$8A
        .byte $20,$A7,$88,$4C,$BD,$42,$79,$35,$F6,$34,$30,$96,$36,$81,$03,$26
        .byte $48,$0D,$37,$27,$44,$0F,$2A,$FC,$0E,$5D,$27,$3D,$8C,$03,$A2,$27
        .byte $07,$0C,$2A,$8E,$03,$A2,$20,$03,$30,$88,$5E,$6D,$88,$4C,$2B,$29
        .byte $A6,$88,$1B,$84,$3F,$81,$0B,$27,$20,$81,$01,$26,$07,$A6,$88,$22
        .byte $81,$08,$27,$15,$A6,$88,$4C,$8A,$60,$A7,$88,$4C,$96,$2A,$4C,$88
        .byte $FF,$94,$29,$97,$29,$1A,$01,$20,$02,$1C,$FE,$35,$B0

; Death poses: falls on the knees, down, lies ($65 twice)
react8_poses:
        .byte $63,$64,$65,$65            ; 42CD

; 6809 code 42D1-430E, not run: react9_two_poses (code1/bank1_reactions.asm)
        .byte $34,$76,$10,$8E,$43,$0F,$A6,$88,$1B,$2B,$0E,$BD,$FE,$64,$A6,$A0
        .byte $AA,$03,$A7,$02,$A6,$A4,$A7,$88,$19,$6A,$88,$19,$26,$1E,$6C,$88
        .byte $18,$A6,$88,$18,$81,$02,$24,$0F,$48,$E6,$A6,$EA,$03,$E7,$02,$4C
        .byte $E6,$A6,$E7,$88,$19,$20,$05,$86,$00,$A7,$88,$1B,$35,$F6

; Pairs pose, number of calls
react9_poses:
        .byte $39,$03                    ; 430F
        .byte $38,$03                    ; 4311

; 6809 code 4313-43AF, not run: enemy_state0_ai (code2/bank1_enemy_ai.asm)
        .byte $A6,$88,$4B,$27,$01,$39,$BD,$FB,$8A,$25,$FA,$A6,$84,$85,$40,$27
        .byte $F4,$A6,$88,$1B,$2B,$6E,$BD,$FE,$64,$86,$07,$AA,$03,$A7,$02,$A6
        .byte $88,$15,$84,$BF,$A7,$88,$15,$A6,$84,$84,$F0,$8A,$01,$A7,$84,$96
        .byte $55,$48,$8B,$0E,$A7,$0E,$BD,$F9,$3C,$BD,$FC,$1E,$A6,$88,$13,$84
        .byte $DF,$A7,$88,$13,$A6,$88,$38,$84,$0F,$81,$0E,$27,$06,$81,$06,$27
        .byte $33,$26,$07,$A6,$88,$52,$81,$04,$25,$2A,$BD,$43,$D6,$25,$25,$A6
        .byte $88,$39,$84,$7F,$81,$06,$25,$02,$86,$05,$10,$8E,$43,$D0,$E6,$A6
        .byte $E7,$88,$38,$A6,$88,$17,$2A,$0C,$B5,$09,$F1,$2B,$07,$86,$09,$A7
        .byte $88,$38,$20,$0C,$B6,$09,$F2,$84,$C0,$27,$05,$86,$0C,$A7,$88,$38
        .byte $A6,$88,$38,$84,$0F,$48,$10,$8E,$43,$B0,$AD,$B6,$39

; AI modes. 0 approach, 1 get behind, 2 get in front, 3 fetch an item, 4 wait, 5 attack decision only, 6 circle round, 7 keep a distance by rank,
; 8 withdraw, 9 back to 0, $0A back to 0, $0B leave a lying target alone, $0C flee, $0D and $0E detour, $0F go to the ladder of mission 2.
; No code sets 5, $0A or $0D.
ai_mode_tbl:
        .dbyt $43F4                      ; 43B0  ai_mode0_approach
        .dbyt $4502                      ; 43B2  ai_mode1_get_behind
        .dbyt $4596                      ; 43B4  ai_mode2_get_in_front
        .dbyt $4621                      ; 43B6  ai_mode3_fetch_item
        .dbyt $469F                      ; 43B8  ai_mode4_wait
        .dbyt $46C9                      ; 43BA  ai_mode5_attack_only
        .dbyt $46D2                      ; 43BC  ai_mode6_circle
        .dbyt $485B                      ; 43BE  ai_mode7_keep_distance
        .dbyt $489B                      ; 43C0  ai_mode8_retreat
        .dbyt $48B6                      ; 43C2  ai_mode9_reset
        .dbyt $48B6                      ; 43C4  ai_mode9_reset
        .dbyt $48BA                      ; 43C6  ai_modeB_back_off
        .dbyt $48E8                      ; 43C8  ai_modeC_leave
        .dbyt $4A0E                      ; 43CA  ai_modeE_detour
        .dbyt $4A0E                      ; 43CC  ai_modeE_detour
        .dbyt $4A7A                      ; 43CE  ai_modeF_go_to_ladder

; AI mode by rank 0-5
ai_mode_by_rank:
        .byte $00,$06,$07,$07,$07,$08    ; 43D0  rank 0 approach, 1 circle, 2-4 distance, 5 withdraw

; 6809 code 43D6-44AF, not run: ai_rank1_flank (code2/bank1_enemy_ai.asm), ai_mode0_approach (code2/bank1_enemy_ai.asm), ai_walk
; (code2/bank1_enemy_ai.asm), ai_step (code2/bank1_enemy_ai.asm), ai_back_away (code2/bank1_enemy_ai.asm)
        .byte $A6,$88,$39,$84,$7F,$81,$01,$26,$12,$BD,$5B,$B6,$26,$0D,$BD,$5B
        .byte $90,$26,$08,$86,$06,$A7,$88,$38,$1A,$01,$39,$1C,$FE,$39,$BD,$59
        .byte $51,$25,$16,$BD,$5B,$07,$25,$11,$BD,$FB,$94,$BD,$5A,$36,$10,$25
        .byte $00,$80,$A6,$88,$38,$84,$0F,$27,$01,$39,$A6,$88,$38,$10,$2B,$00
        .byte $8F,$B6,$0E,$48,$81,$14,$10,$25,$00,$68,$B6,$0E,$49,$26,$10,$B6
        .byte $0E,$48,$81,$16,$10,$25,$00,$3F,$B6,$0E,$4A,$84,$01,$20,$29,$81
        .byte $02,$24,$02,$20,$F3,$B6,$0E,$48,$81,$34,$24,$15,$81,$24,$24,$07
        .byte $B6,$0E,$4A,$88,$01,$20,$0D,$B6,$0E,$4A,$84,$02,$44,$8B,$06,$20
        .byte $07,$B6,$0E,$4A,$84,$03,$8B,$02,$10,$8E,$44,$B0,$A6,$A6,$A7,$0D
        .byte $96,$55,$48,$8B,$0E,$A7,$0E,$BD,$53,$2C,$25,$15,$BD,$52,$9F,$BD
        .byte $F9,$3C,$BD,$FC,$1E,$BD,$44,$B8,$BD,$54,$86,$BD,$FB,$A8,$BD,$FB
        .byte $9E,$39,$BD,$51,$2B,$BD,$51,$3E,$96,$55,$48,$8B,$12,$A7,$0E,$BD
        .byte $53,$2C,$25,$15,$BD,$52,$9F,$BD,$F9,$3C,$BD,$FC,$1E,$BD,$44,$B8
        .byte $BD,$54,$86,$BD,$FB,$A8,$BD,$FB,$9E,$39

; Direction: $00 = +y, $40 = +x, $80 = -y, $C0 = -x. Index: b0 = target on the left, b1 = target at lower y, +2 diagonal, 6/7 vertical.
approach_directions:
        .byte $40,$C0                    ; 44B0
        .byte $20,$E0                    ; 44B2
        .byte $60,$A0                    ; 44B4
        .byte $00,$80                    ; 44B6

; 6809 code 44B8-44FD, not run: ai_wall_detour (code2/bank1_enemy_ai.asm)
        .byte $B6,$0B,$4B,$84,$0F,$27,$3E,$C6,$0E,$E7,$88,$38,$5F,$44,$25,$09
        .byte $5C,$44,$25,$05,$5C,$44,$25,$01,$5C,$10,$8E,$44,$FE,$A6,$A5,$A7
        .byte $0D,$E7,$88,$54,$10,$BE,$0E,$4B,$A6,$A8,$31,$84,$18,$27,$16,$B6
        .byte $0E,$4A,$C6,$3E,$84,$01,$27,$02,$C6,$C2,$E7,$0D,$49,$49,$84,$01
        .byte $88,$01,$A7,$88,$54,$39

; Direction away from the wall: blocked +x, +y, -x, -y
wall_detour_directions:
        .byte $C2,$80,$3E,$00            ; 44FE  left, down, right, up

; 6809 code 4502-469A, not run: ai_mode1_get_behind (code2/bank1_enemy_ai.asm), ai_mode2_get_in_front (code2/bank1_enemy_ai.asm), ai_mode3_fetch_item
; (code2/bank1_enemy_ai.asm)
        .byte $10,$BE,$0E,$4B,$A6,$A8,$1B,$84,$7F,$81,$06,$27,$10,$81,$08,$27
        .byte $0C,$81,$09,$27,$08,$81,$0C,$27,$04,$6F,$88,$38,$39,$A6,$88,$38
        .byte $2B,$0B,$BD,$51,$45,$A6,$88,$38,$8A,$80,$A7,$88,$38,$BD,$5B,$90
        .byte $27,$07,$B6,$0E,$48,$81,$08,$24,$1B,$B6,$0E,$49,$81,$10,$25,$0E
        .byte $BD,$51,$2B,$BD,$5B,$90,$27,$06,$A6,$0D,$88,$80,$A7,$0D,$BD,$44
        .byte $66,$7E,$45,$89,$B6,$0E,$49,$81,$02,$24,$0F,$A6,$88,$38,$84,$0F
        .byte $81,$06,$27,$03,$6F,$88,$38,$6F,$0E,$39,$C6,$40,$F0,$0E,$49,$B6
        .byte $0E,$4A,$85,$02,$27,$07,$50,$C4,$7F,$26,$02,$C6,$80,$85,$01,$26
        .byte $01,$50,$E7,$0D,$BD,$44,$66,$A6,$88,$16,$84,$20,$27,$05,$86,$02
        .byte $A7,$88,$38,$39,$A6,$88,$38,$2B,$0B,$BD,$51,$45,$A6,$88,$38,$8A
        .byte $80,$A7,$88,$38,$BD,$5B,$90,$26,$07,$B6,$0E,$48,$81,$08,$24,$21
        .byte $B6,$0E,$49,$81,$10,$25,$0E,$BD,$51,$2B,$BD,$5B,$90,$26,$06,$A6
        .byte $0D,$88,$80,$A7,$0D,$BD,$44,$66,$B6,$0B,$4B,$84,$0F,$27,$4F,$20
        .byte $4A,$B6,$0E,$49,$81,$02,$24,$18,$10,$BE,$0E,$4B,$A6,$A8,$1B,$C6
        .byte $04,$84,$0F,$81,$06,$27,$05,$81,$08,$27,$01,$5F,$E7,$88,$38,$39
        .byte $F6,$0E,$48,$C1,$40,$25,$02,$C6,$40,$D7,$00,$86,$40,$90,$00,$97
        .byte $00,$B6,$0E,$4A,$D6,$00,$85,$02,$27,$05,$C8,$FF,$5C,$C4,$7F,$85
        .byte $01,$26,$03,$C8,$FF,$5C,$E7,$0D,$BD,$44,$66,$6F,$88,$38,$39,$A6
        .byte $88,$38,$85,$10,$26,$13,$8A,$10,$A7,$88,$38,$EC,$88,$41,$DD,$00
        .byte $BD,$FB,$44,$A7,$0D,$84,$80,$A7,$03,$96,$55,$48,$8B,$18,$A7,$0E
        .byte $BD,$44,$6D,$EC,$88,$41,$DD,$00,$BD,$FB,$4E,$0D,$01,$26,$46,$0D
        .byte $03,$26,$42,$96,$02,$D6,$04,$81,$14,$24,$1D,$C1,$04,$24,$23,$10
        .byte $AE,$88,$41,$A6,$A8,$17,$84,$0F,$27,$08,$81,$04,$27,$04,$86,$0D
        .byte $20,$02,$86,$16,$A7,$88,$1B,$39,$C1,$04,$24,$19,$96,$00,$84,$01
        .byte $20,$07,$96,$00,$44,$84,$01,$8B,$02,$10,$8E,$46,$9B,$E6,$A6,$E7
        .byte $0D,$C4,$80,$E7,$03,$BD,$5D,$FC,$39

; Direction when level in one axis: right, left, up, down
fetch_directions:
        .byte $40,$C0,$00,$80            ; 469B

; 6809 code 469F-4707, not run: ai_mode4_wait (code2/bank1_enemy_ai.asm), ai_mode5_attack_only (code2/bank1_enemy_ai.asm), ai_mode6_circle
; (code2/bank1_enemy_ai.asm)
        .byte $10,$BE,$0E,$4B,$A6,$A8,$1B,$84,$3F,$81,$00,$27,$14,$81,$0A,$27
        .byte $10,$96,$29,$84,$03,$81,$03,$26,$10,$A6,$88,$14,$88,$40,$A7,$88
        .byte $14,$86,$00,$A7,$88,$38,$BD,$44,$6D,$39,$BD,$FB,$8A,$25,$03,$BD
        .byte $5B,$07,$39,$10,$BE,$0E,$4B,$A6,$A8,$1B,$84,$3F,$81,$0A,$26,$06
        .byte $BD,$59,$9A,$24,$01,$39,$A6,$88,$38,$2B,$12,$6F,$88,$4F,$6F,$88
        .byte $50,$A6,$88,$38,$8A,$80,$A7,$88,$38,$86,$10,$A7,$0E,$A6,$88,$50
        .byte $10,$8E,$47,$08,$84,$0F,$48,$6E,$B6

; Steps of mode 6
circle_step_tbl:
        .dbyt $4710                      ; 4708  circle_0_leave_row
        .dbyt $4777                      ; 470A  circle_1_to_target
        .dbyt $47CF                      ; 470C  circle_2_past_target
        .dbyt $4813                      ; 470E  circle_3_back_to_row

; 6809 code 4710-4882, not run: circle_0_leave_row (code2/bank1_enemy_ai.asm), move_is_blocked (code2/bank1_enemy_ai.asm), circle_1_to_target
; (code2/bank1_enemy_ai.asm), circle_2_past_target (code2/bank1_enemy_ai.asm), circle_3_back_to_row (code2/bank1_enemy_ai.asm), ai_mode7_keep_distance
; (code2/bank1_enemy_ai.asm)
        .byte $A6,$88,$50,$2B,$0E,$8A,$80,$A7,$88,$50,$BD,$51,$60,$A6,$0D,$88
        .byte $80,$A7,$0D,$86,$10,$A7,$0E,$6C,$88,$4F,$A6,$88,$4F,$81,$08,$25
        .byte $05,$86,$01,$A7,$88,$50,$BD,$52,$9F,$BD,$F9,$3C,$BD,$FC,$1E,$BD
        .byte $47,$5E,$24,$13,$BD,$53,$1E,$A6,$88,$50,$2B,$0C,$8A,$80,$A7,$88
        .byte $50,$A6,$0D,$88,$80,$A7,$0D,$39,$86,$01,$A7,$88,$50,$39,$B6,$0B
        .byte $4A,$26,$11,$B6,$0B,$4B,$84,$0F,$26,$0A,$B6,$0B,$4D,$84,$F0,$27
        .byte $03,$1C,$FE,$39,$1A,$01,$39,$A6,$88,$50,$2B,$17,$8A,$80,$A7,$88
        .byte $50,$BD,$51,$2B,$A6,$88,$38,$84,$30,$27,$08,$48,$48,$84,$80,$8A
        .byte $40,$A7,$0D,$86,$10,$A7,$0E,$BD,$52,$9F,$BD,$F9,$3C,$BD,$FC,$1E
        .byte $BD,$47,$5E,$24,$06,$6F,$88,$38,$BD,$53,$1E,$BD,$5B,$90,$27,$08
        .byte $BD,$5B,$B6,$27,$03,$6F,$88,$38,$B6,$0E,$48,$81,$05,$24,$05,$86
        .byte $02,$A7,$88,$50,$A6,$04,$81,$FF,$26,$04,$86,$40,$A7,$0D,$39,$32
        .byte $7F,$86,$10,$A7,$0E,$BD,$52,$9F,$BD,$F9,$3C,$BD,$FC,$1E,$BD,$47
        .byte $5E,$24,$03,$6F,$88,$38,$B6,$0E,$48,$81,$08,$25,$19,$BD,$5B,$90
        .byte $26,$08,$BD,$5B,$B6,$26,$03,$6F,$88,$38,$B6,$0E,$48,$81,$20,$25
        .byte $05,$86,$03,$A7,$88,$50,$A6,$04,$81,$FF,$26,$04,$86,$40,$A7,$0D
        .byte $32,$61,$39,$32,$7F,$BD,$59,$9A,$25,$3E,$A6,$88,$50,$2B,$08,$8A
        .byte $80,$A7,$88,$50,$BD,$51,$60,$86,$10,$A7,$0E,$BD,$52,$9F,$BD,$F9
        .byte $3C,$BD,$FC,$1E,$BD,$47,$5E,$24,$06,$6F,$88,$38,$BD,$53,$1E,$B6
        .byte $0E,$49,$81,$04,$24,$12,$BD,$5B,$90,$26,$03,$6F,$88,$38,$B6,$0E
        .byte $49,$81,$20,$25,$03,$6F,$88,$38,$32,$61,$39,$BD,$59,$EB,$24,$01
        .byte $39,$BD,$51,$2B,$A6,$88,$39,$84,$7F,$F6,$0E,$48,$10,$8E,$48,$83
        .byte $48,$48,$4C,$E1,$A6,$24,$08,$4C,$E1,$A6,$24,$06,$BD,$51,$3E,$7E
        .byte $44,$66,$39

; By rank 0-5, distances in pixels: not read, approach from this |dx| on, stand down to this |dx|, not read. Mode 7 uses the rows of ranks 2, 3 and 4.
keep_distance_tbl:
        .byte $60,$38,$28,$2C            ; 4883
        .byte $68,$40,$30,$30            ; 4887
        .byte $60,$38,$28,$2C            ; 488B  rank 2: 40 to 55 pixels
        .byte $68,$40,$30,$30            ; 488F  rank 3: 48 to 63
        .byte $70,$48,$38,$34            ; 4893  rank 4: 56 to 71
        .byte $78,$50,$40,$3C            ; 4897

; 6809 code 489B-49C2, not run: ai_mode8_retreat (code2/bank1_enemy_ai.asm), ai_mode9_reset (code2/bank1_enemy_ai.asm), ai_modeB_back_off
; (code2/bank1_enemy_ai.asm), ai_modeC_leave (code2/bank1_enemy_ai.asm)
        .byte $B6,$0E,$48,$81,$90,$24,$13,$BD,$51,$2B,$BD,$51,$3E,$96,$55,$48
        .byte $8B,$1A,$A7,$0E,$BD,$44,$6D,$BD,$44,$B8,$39,$6F,$88,$38,$39,$32
        .byte $7F,$10,$BE,$0E,$4B,$A6,$A8,$1B,$84,$3F,$81,$05,$26,$17,$BD,$51
        .byte $2B,$BD,$51,$3E,$BD,$44,$66,$B6,$09,$F0,$8B,$28,$97,$00,$B6,$0E
        .byte $48,$91,$00,$25,$05,$86,$04,$A7,$88,$38,$32,$61,$39,$96,$36,$81
        .byte $03,$27,$4E,$86,$80,$A7,$0D,$A6,$88,$16,$8A,$08,$A7,$88,$16,$96
        .byte $55,$48,$8B,$0E,$A7,$0E,$96,$36,$10,$8E,$49,$C3,$48,$EC,$A6,$10
        .byte $A3,$06,$25,$04,$86,$C0,$A7,$0D,$BD,$53,$2C,$25,$09,$BD,$52,$9F
        .byte $BD,$F9,$3C,$BD,$FC,$1E,$DC,$3C,$C3,$FF,$F0,$10,$A3,$04,$25,$10
        .byte $BD,$49,$C9,$6F,$84,$7A,$09,$EF,$A6,$88,$45,$27,$03,$7A,$0A,$B5
        .byte $39,$32,$7D,$B6,$0A,$EC,$85,$40,$26,$09,$85,$01,$26,$05,$8A,$80
        .byte $B7,$0A,$EC,$86,$10,$A7,$0E,$86,$40,$A7,$E4,$EC,$04,$10,$83,$1A
        .byte $D0,$25,$04,$86,$C0,$A7,$E4,$A6,$E4,$A7,$0D,$EC,$04,$83,$1A,$D0
        .byte $2A,$07,$ED,$E4,$CC,$00,$00,$A3,$E4,$10,$83,$00,$08,$24,$2C,$5F
        .byte $B6,$0A,$EC,$85,$40,$26,$06,$85,$01,$27,$02,$C6,$10,$E7,$0E,$86
        .byte $00,$A7,$0D,$EC,$06,$10,$83,$00,$A8,$25,$10,$BD,$49,$C9,$6F,$84
        .byte $7A,$09,$EF,$A6,$88,$45,$27,$03,$7A,$0A,$B5,$7D,$09,$EF,$26,$0C
        .byte $B6,$0A,$EC,$85,$01,$27,$05,$8A,$80,$B7,$0A,$EC,$BD,$FB,$58,$BD
        .byte $F9,$3C,$BD,$FC,$1E,$32,$63,$39

; y at which the enemies of missions 0-2 turn left
leave_y_tbl:
        .dbyt $0120                      ; 49C3
        .dbyt $0103                      ; 49C5
        .dbyt $00F0                      ; 49C7

; 6809 code 49C9-49FC, not run: held_item_remove (code2/bank1_enemy_ai.asm)
        .byte $34,$66,$A6,$88,$21,$27,$2B,$81,$07,$24,$16,$EE,$88,$41,$10,$8E
        .byte $49,$FD,$A6,$A6,$81,$FF,$27,$09,$10,$8E,$4A,$04,$10,$AE,$A6,$6A
        .byte $A4,$CC,$00,$00,$A7,$C4,$ED,$C8,$1F,$A7,$C8,$16,$ED,$88,$41,$A7
        .byte $88,$21,$35,$E6

; Offset into item_count_ptrs, $FF = not counted. Index at b1:49DB: item code +$21 (1 knife, 3 kind 0, 4 dynamite, 5 kind 4, 6 kind 3).
; b1:60BC uses the same table with the item kind +$17 as index, which fits only kinds 4 and 5. The correct table by kind is b5:734B.
item_count_offsets:
        .byte $FF,$00,$FF,$04,$06,$02,$08 ; 49FD  code 0 none, 1, 2 not counted, 3, 4, 5, 6

; Counters: item6_free_n, item5_free_n, item0_n, item4_n, item3_n
item_count_ptrs:
        .dbyt $0E37,$0E38,$0E39,$0E3A,$0E3B ; 4A04

; 6809 code 4A0E-4A75, not run: ai_modeE_detour (code2/bank1_enemy_ai.asm)
        .byte $A6,$88,$38,$2B,$33,$8A,$80,$A7,$88,$38,$6C,$88,$52,$A6,$88,$52
        .byte $81,$04,$25,$14,$6F,$88,$52,$BD,$FB,$76,$84,$8F,$1F,$89,$C4,$0F
        .byte $4D,$2A,$01,$50,$EB,$0D,$E7,$0D,$10,$8E,$4A,$76,$E6,$A6,$A7,$88
        .byte $54,$D6,$55,$58,$CB,$0E,$E7,$0E,$6A,$88,$54,$27,$0E,$B6,$0E,$48
        .byte $81,$14,$25,$07,$B6,$0E,$49,$81,$14,$25,$05,$86,$00,$A7,$88,$38
        .byte $BD,$53,$2C,$25,$12,$BD,$52,$9F,$BD,$F9,$3C,$BD,$FC,$1E,$BD,$54
        .byte $86,$BD,$FB,$A8,$BD,$FB,$9E,$39

; Never used, see b1:4A3A
detour_times:
        .byte $18,$10,$08,$02            ; 4A76

; 6809 code 4A7A-4B64, not run: ai_modeF_go_to_ladder (code2/bank1_enemy_ai.asm), enemy_state6_hold (code1/bank1_enemy_states.asm)
        .byte $32,$7E,$86,$40,$97,$00,$EC,$04,$10,$83,$10,$00,$25,$0A,$10,$83
        .byte $10,$20,$25,$17,$86,$C0,$97,$00,$96,$00,$A7,$0D,$86,$10,$A7,$0E
        .byte $BD,$52,$9F,$BD,$F9,$3C,$BD,$FC,$1E,$20,$42,$86,$80,$A7,$0D,$86
        .byte $10,$A7,$0E,$BD,$52,$9F,$BD,$F9,$3C,$BD,$FC,$1E,$B6,$0B,$4A,$81
        .byte $03,$27,$07,$B6,$0B,$4D,$84,$F0,$27,$23,$86,$03,$A7,$88,$37,$86
        .byte $12,$A7,$88,$1B,$A6,$88,$31,$8A,$10,$A7,$88,$31,$10,$8E,$03,$A2
        .byte $A6,$84,$84,$C0,$26,$03,$31,$A8,$5E,$10,$AF,$88,$2D,$B6,$03,$D3
        .byte $BA,$04,$31,$84,$08,$27,$03,$6F,$88,$38,$32,$62,$39,$10,$AE,$88
        .byte $2D,$A6,$88,$1B,$2B,$11,$A6,$88,$15,$84,$EF,$A7,$88,$15,$BD,$FE
        .byte $64,$BD,$51,$71,$6F,$A8,$25,$10,$8E,$4B,$65,$A6,$88,$18,$48,$4C
        .byte $E6,$88,$19,$E1,$A6,$25,$0D,$A6,$88,$18,$81,$02,$24,$06,$6C,$88
        .byte $18,$6F,$88,$19,$6C,$88,$19,$A6,$88,$18,$48,$E6,$A6,$EA,$03,$E7
        .byte $02,$6D,$88,$18,$27,$24,$A6,$88,$19,$81,$08,$25,$1D,$10,$8E,$4B
        .byte $6B,$96,$51,$44,$84,$01,$C6,$07,$3D,$31,$AB,$96,$51,$44,$84,$07
        .byte $A6,$A6,$A7,$88,$1E,$86,$08,$A7,$88,$1B,$39

; Pairs pose, number of calls. The last pair is not reached (b1:4B43).
enemy_hold_poses:
        .byte $79,$08                    ; 4B65
        .byte $7A,$08                    ; 4B67
        .byte $68,$F0                    ; 4B69

; Attack numbers. Index = 7 * (b1 of frame_count) + (b3-1 of frame_count); $11 and $12 come up equally often.
hold_attacks:
        .byte $12,$12,$12,$12,$11,$11,$11,$11 ; 4B6B
        .byte $11,$11,$11,$11,$12,$12,$12,$12 ; 4B73

; 6809 code 4B7B-4BC9, not run: enemy_state10_ambush (code1/bank1_enemy_states.asm)
        .byte $10,$8E,$4B,$CA,$96,$36,$48,$10,$AE,$A6,$A6,$88,$4B,$4A,$48,$48
        .byte $31,$A6,$A6,$88,$1B,$2B,$09,$BD,$FE,$64,$A6,$A4,$AA,$03,$A7,$02
        .byte $EC,$21,$10,$B3,$03,$A6,$24,$17,$EC,$08,$10,$B3,$03,$AA,$26,$04
        .byte $86,$04,$20,$07,$A6,$23,$A7,$88,$4E,$86,$11,$A7,$88,$1B,$39,$10
        .byte $B3,$04,$04,$24,$F9,$EC,$08,$10,$B3,$03,$AA,$26,$E7,$20,$E1

; List of entrances by mission
ambush_mission_tbl:
        .dbyt ambush_mission0            ; 4BCA
        .dbyt ambush_mission1            ; 4BCC
        .dbyt ambush_mission2            ; 4BCE
        .dbyt ambush_mission3            ; 4BD0

; 4 bytes per entrance: waiting pose, trigger x (word), kind of leap
ambush_mission0:
        .byte $67,$01,$88,$03            ; 4BD2  trigger x $0188
        .byte $67,$03,$80,$03            ; 4BD6  $0380
ambush_mission1:
        .byte $67,$05,$70,$03            ; 4BDA  $0570
        .byte $67,$05,$78,$03            ; 4BDE  $0578
        .byte $67,$07,$00,$03            ; 4BE2  the spawn records use only entrance 2: 1, 3 and 4 are spare
        .byte $67,$07,$80,$03            ; 4BE6
ambush_mission2:
        .byte $67,$0B,$00,$03            ; 4BEA  $0B00
        .byte $67,$0B,$60,$03            ; 4BEE
        .byte $67,$0B,$68,$03            ; 4BF2  entrance 3 is used by no record
        .byte $07,$0B,$B0,$03            ; 4BF6  the entrances 4 and 6 may throw from here (b5:696D)
        .byte $67,$0D,$F0,$03            ; 4BFA
        .byte $07,$0D,$F8,$03            ; 4BFE
        .byte $07,$13,$40,$03            ; 4C02
ambush_mission3:
        .byte $07,$1B,$40,$03            ; 4C06  no spawn record of mission 3 uses state $10
        .byte $07,$1B,$48,$03            ; 4C0A

; 6809 code 4C0E-4D1C, not run: enemy_state11_leap (code2/bank1_enemy_states.asm)
        .byte $34,$7E,$10,$8E,$4D,$1D,$A6,$88,$4E,$1F,$89,$48,$10,$AE,$A6,$A6
        .byte $88,$1B,$10,$2B,$00,$96,$34,$20,$BD,$FE,$64,$CE,$4D,$2D,$1F,$98
        .byte $48,$EE,$C6,$C1,$02,$24,$0D,$34,$04,$EC,$06,$C3,$FF,$FD,$ED,$06
        .byte $35,$04,$20,$38,$C1,$02,$26,$19,$E6,$0D,$54,$54,$54,$54,$54,$C4
        .byte $07,$34,$44,$CE,$4D,$56,$58,$EC,$C5,$E3,$06,$ED,$06,$35,$44,$20
        .byte $1B,$96,$36,$48,$EE,$C6,$E6,$88,$4B,$5A,$10,$8E,$4D,$6A,$10,$AE
        .byte $A6,$34,$04,$58,$EC,$A5,$E3,$06,$ED,$06,$35,$04,$A6,$C5,$34,$02
        .byte $A6,$88,$13,$85,$40,$27,$04,$86,$05,$A7,$E4,$35,$02,$BD,$FB,$62
        .byte $35,$20,$A6,$84,$84,$F0,$8A,$02,$A7,$84,$A6,$A0,$AA,$03,$A7,$02
        .byte $A6,$A4,$A7,$88,$19,$A6,$88,$15,$8A,$40,$A7,$88,$15,$A6,$88,$13
        .byte $84,$BF,$A7,$88,$13,$6D,$03,$2A,$03,$BD,$FB,$6C,$6A,$88,$19,$26
        .byte $18,$A6,$88,$18,$81,$02,$24,$04,$4C,$A7,$88,$18,$48,$E6,$A6,$EA
        .byte $03,$E7,$02,$4C,$E6,$A6,$E7,$88,$19,$BD,$52,$9F,$BD,$53,$0A,$A6
        .byte $88,$11,$2A,$39,$B6,$0B,$4D,$84,$F0,$26,$1A,$B6,$0B,$4C,$84,$F0
        .byte $27,$2B,$B6,$0B,$4A,$81,$0A,$25,$0C,$81,$0D,$24,$08,$A6,$88,$13
        .byte $8A,$40,$A7,$88,$13,$86,$04,$A7,$88,$1B,$A6,$84,$84,$F0,$8A,$01
        .byte $A7,$84,$A6,$88,$15,$84,$BF,$A7,$88,$15,$6F,$88,$4B,$35,$FE

; Pose list by kind of leap: all the same
leap_pose_ptrs:
        .dbyt leap_poses                 ; 4D1D
        .dbyt leap_poses                 ; 4D1F
        .dbyt leap_poses                 ; 4D21
        .dbyt leap_poses                 ; 4D23

; Pairs pose, number of calls. The step index stops at 2, the last pair is not reached.
leap_poses:
        .byte $17,$08                    ; 4D25  $17 = crouch, $18 = in the air
        .byte $18,$08                    ; 4D27
        .byte $18,$08                    ; 4D29
        .byte $18,$08                    ; 4D2B

; Jump numbers by kind of leap
leap_jump_ptrs:
        .dbyt leap_jump_ledge            ; 4D2D
        .dbyt leap_jump_ledge            ; 4D2F
        .dbyt leap_jump_sector           ; 4D31
        .dbyt leap_jump_mission          ; 4D33

; Jump numbers (index of b0:482E): kind 0 = 3 (z speed 8, x speed 3), kind 1 = 2 (z speed 1, straight down)
leap_jump_ledge:
        .byte $03,$02                    ; 4D35

; Kind 2: jump number by direction sector: 6 = x speed 3, 2 = no x speed. Not used, see b1:4C46
leap_jump_sector:
        .byte $06,$06,$02,$02,$02,$02,$06,$06 ; 4D37

; Kind 3: list per mission, jump number by entrance
leap_jump_mission:
        .dbyt leap_jump_m0               ; 4D3F
        .dbyt leap_jump_m1               ; 4D41
        .dbyt leap_jump_m2               ; 4D43
        .dbyt leap_jump_m3               ; 4D45

; Jump 4 = z speed 1, no x speed: drops down. Jump 3 = the high leap, for entrances 4 and 6 of mission 2.
leap_jump_m0:
        .byte $04,$04                    ; 4D47
leap_jump_m1:
        .byte $04,$04,$04,$04            ; 4D49
leap_jump_m2:
        .byte $04,$04,$04,$03,$04,$03,$04 ; 4D4D
leap_jump_m3:
        .byte $04,$04                    ; 4D54

; Added to y at the start, all -16. Only 8 of the 10 words can be reached.
leap_dy_sector:
        .dbyt $FFF0,$FFF0,$FFF0,$FFF0,$FFF0,$FFF0,$FFF0,$FFF0 ; 4D56
        .dbyt $FFF0,$FFF0                ; 4D66

; Kind 3: y offsets by mission and entrance, all -16
leap_dy_mission:
        .dbyt leap_dy_m0                 ; 4D6A
        .dbyt leap_dy_m1                 ; 4D6C
        .dbyt leap_dy_m2                 ; 4D6E
        .dbyt leap_dy_m3                 ; 4D70
leap_dy_m0:
        .dbyt $FFF0,$FFF0                ; 4D72
leap_dy_m1:
        .dbyt $FFF0,$FFF0,$FFF0,$FFF0    ; 4D76
leap_dy_m2:
        .dbyt $FFF0,$FFF0,$FFF0,$FFF0,$FFF0,$FFF0,$FFF0 ; 4D7E
leap_dy_m3:
        .dbyt $FFF0,$FFF0                ; 4D8C

; 6809 code 4D90-4DAD, not run: enemy_state12_climb (code3/bank1_climb.asm)
        .byte $34,$7E,$6F,$03,$96,$36,$81,$01,$26,$06,$A6,$03,$88,$80,$A7,$03
        .byte $A6,$88,$37,$80,$02,$48,$10,$8E,$4D,$AE,$AD,$B6,$35,$FE

; Routine by phase, from 2 on
climb_phase_tbl:
        .dbyt $4DBE                      ; 4DAE  climb_enemy_follow
        .dbyt $4DBE                      ; 4DB0  climb_enemy_follow
        .dbyt $4DBE                      ; 4DB2  climb_enemy_follow
        .dbyt $4DBE                      ; 4DB4  climb_enemy_follow
        .dbyt $4DBE                      ; 4DB6  climb_enemy_follow
        .dbyt $4DBE                      ; 4DB8  climb_enemy_follow
        .dbyt $4F7E                      ; 4DBA  climb_step_top
        .dbyt $4FFD                      ; 4DBC  climb_step_bottom

; 6809 code 4DBE-4EAA, not run: climb_enemy_follow (code3/bank1_climb.asm), climb_move (code3/bank1_climb.asm)
        .byte $32,$7C,$6F,$0E,$10,$AE,$88,$2D,$A6,$A8,$37,$81,$04,$25,$04,$81
        .byte $08,$25,$19,$EC,$08,$10,$A3,$28,$25,$09,$86,$03,$A7,$88,$37,$86
        .byte $05,$20,$19,$86,$02,$A7,$88,$37,$86,$01,$20,$10,$10,$9F,$00,$BD
        .byte $FB,$44,$A7,$0D,$44,$44,$44,$44,$44,$84,$07,$4C,$97,$0F,$A6,$88
        .byte $31,$85,$08,$26,$0A,$CE,$50,$34,$96,$0F,$A6,$C6,$A7,$88,$37,$EE
        .byte $88,$2D,$A6,$C8,$1B,$84,$7F,$81,$00,$26,$2C,$A6,$C8,$37,$81,$02
        .byte $25,$25,$A6,$88,$38,$84,$0F,$27,$09,$B6,$0E,$48,$81,$30,$10,$25
        .byte $00,$18,$EC,$08,$A3,$28,$2A,$07,$DD,$00,$CC,$00,$00,$93,$00,$10
        .byte $83,$00,$30,$10,$25,$00,$03,$BD,$4E,$4B,$32,$64,$39,$32,$71,$A6
        .byte $88,$18,$E6,$02,$ED,$E4,$EC,$04,$ED,$62,$EC,$06,$ED,$64,$EC,$08
        .byte $ED,$66,$BD,$FC,$1E,$A6,$E4,$A1,$88,$18,$10,$27,$00,$3C,$10,$8E
        .byte $50,$3D,$96,$0F,$C6,$04,$3D,$31,$AB,$CE,$0B,$31,$EC,$62,$ED,$C4
        .byte $E3,$A4,$ED,$46,$ED,$04,$EC,$64,$ED,$42,$ED,$48,$EC,$66,$ED,$44
        .byte $E3,$22,$ED,$4A,$A6,$03,$A7,$4C,$BD,$FE,$20,$BD,$FB,$00,$A6,$88
        .byte $37,$80,$02,$48,$10,$8E,$4E,$AB,$6E,$B6,$32,$6F,$39

; What to do with the result, by phase 2-7
climb_move_tbl:
        .dbyt $4EB7                      ; 4EAB  climb_move_up
        .dbyt $4EE8                      ; 4EAD  climb_move_down
        .dbyt $4EB7                      ; 4EAF  climb_move_up
        .dbyt $4EE8                      ; 4EB1  climb_move_down
        .dbyt $4F33                      ; 4EB3  climb_move_side
        .dbyt $4F33                      ; 4EB5  climb_move_side

; 6809 code 4EB7-4F79, not run: climb_move_up (code3/bank1_climb.asm), climb_move_down (code3/bank1_climb.asm), climb_move_side
; (code3/bank1_climb.asm), climb_fall_off (code3/bank1_climb.asm)
        .byte $B6,$0B,$4B,$85,$0F,$10,$26,$00,$9C,$B6,$0B,$4D,$84,$0F,$27,$09
        .byte $EC,$66,$C3,$00,$0A,$ED,$08,$20,$15,$EC,$66,$C3,$00,$19,$ED,$08
        .byte $86,$08,$A7,$88,$37,$86,$26,$A7,$02,$86,$08,$A7,$88,$19,$7E,$4E
        .byte $A8,$B6,$0B,$4B,$85,$0F,$26,$6D,$B6,$0B,$4D,$84,$F0,$26,$29,$B6
        .byte $0B,$4C,$84,$F0,$27,$15,$B6,$0B,$4A,$81,$0A,$25,$1B,$81,$0D,$24
        .byte $17,$A6,$88,$13,$8A,$40,$A7,$88,$13,$20,$0D,$EC,$66,$C3,$FF,$F6
        .byte $ED,$08,$EC,$64,$ED,$06,$20,$11,$EC,$66,$C3,$FF,$F8,$ED,$08,$86
        .byte $09,$A7,$88,$37,$86,$08,$A7,$88,$19,$7E,$4E,$A8,$10,$8E,$0B,$4A
        .byte $EC,$24,$ED,$04,$EC,$26,$ED,$06,$EC,$28,$ED,$08,$A6,$A4,$81,$02
        .byte $27,$04,$81,$03,$26,$0F,$A6,$21,$84,$05,$27,$24,$EC,$E4,$A7,$88
        .byte $18,$E7,$02,$20,$1B,$86,$11,$A7,$88,$1B,$A6,$88,$37,$80,$06,$84
        .byte $01,$48,$10,$8E,$4F,$7A,$31,$A6,$A6,$A0,$A7,$0D,$A6,$A4,$A7,$03
        .byte $7E,$4E,$A8

; Pairs direction +$0D, facing +3
climb_fall_dirs:
        .byte $40,$00                    ; 4F7A
        .byte $C0,$80                    ; 4F7C

; 6809 code 4F7E-5033, not run: climb_step_top (code3/bank1_climb.asm), climb_end (code3/bank1_climb.asm), climb_step_bottom (code3/bank1_climb.asm)
        .byte $6A,$88,$19,$10,$26,$00,$77,$CE,$0B,$31,$EC,$04,$ED,$C4,$ED,$46
        .byte $EC,$06,$ED,$42,$C3,$00,$08,$ED,$48,$EC,$08,$ED,$44,$C3,$00,$07
        .byte $ED,$4A,$A6,$03,$A7,$4C,$BD,$FE,$20,$BD,$FB,$00,$FC,$0B,$50,$C3
        .byte $00,$01,$ED,$06,$FC,$0B,$52,$ED,$08,$A6,$01,$81,$02,$25,$2C,$A6
        .byte $88,$38,$84,$0F,$26,$0E,$CC,$00,$00,$FD,$0E,$0D,$B7,$0E,$0B,$ED
        .byte $88,$2D,$20,$17,$7A,$0E,$0C,$10,$8E,$0E,$0F,$AC,$A4,$26,$04,$EC
        .byte $22,$ED,$A4,$CC,$00,$00,$ED,$22,$ED,$88,$2D,$86,$00,$A7,$88,$1B
        .byte $A6,$88,$31,$84,$E7,$A7,$88,$31,$6F,$88,$38,$6F,$88,$37,$39,$6A
        .byte $88,$19,$26,$FA,$CE,$0B,$31,$EC,$04,$ED,$C4,$ED,$46,$EC,$06,$ED
        .byte $42,$C3,$FF,$FE,$ED,$48,$EC,$08,$ED,$44,$C3,$FF,$F8,$ED,$4A,$A6
        .byte $03,$A7,$4C,$BD,$FE,$20,$BD,$FB,$00,$FC,$0B,$50,$ED,$06,$FC,$0B
        .byte $52,$ED,$08,$7E,$4F,$B7

; Climbing phase by direction 0-8 (0 none, 1 up, clockwise): 4 up, 6 right, 5 down, 7 left. Only for an enemy on a fence, not reached (b1:4E03).
climb_phase_by_dir:
        .byte $04,$04,$04,$06,$05,$05,$05,$07,$04 ; 5034

; Look-ahead dx, dz in pixels by direction 0-8 (0 none, 1 up, clockwise). dx is the step itself, the vertical step is 10 (b1:4EC9, 4F14).
climb_steps:
        .dbyt $0000,$0000                ; 503D  none
        .dbyt $0000,$0020                ; 5041  up
        .dbyt $0004,$0020                ; 5045
        .dbyt $0004,$0000                ; 5049  right
        .dbyt $0004,$FFF0                ; 504D
        .dbyt $0000,$FFF0                ; 5051  down
        .dbyt $FFFC,$FFF0                ; 5055
        .dbyt $FFFC,$0000                ; 5059  left
        .dbyt $FFFC,$0020                ; 505D

; 6809 code 5061-50A4, not run: enemy_state17_shake (code1/bank1_climb.asm)
        .byte $10,$8E,$50,$A5,$A6,$88,$1B,$85,$40,$26,$2E,$4D,$2B,$0E,$BD,$FE
        .byte $64,$A6,$A0,$AA,$03,$A7,$02,$86,$08,$A7,$88,$19,$6A,$88,$19,$26
        .byte $17,$6C,$88,$18,$A6,$88,$18,$81,$04,$24,$0E,$84,$01,$A6,$A6,$AA
        .byte $03,$A7,$02,$86,$08,$A7,$88,$19,$39,$86,$00,$A7,$88,$1B,$86,$10
        .byte $A7,$88,$53,$39

state17_poses:
        .byte $20,$21                    ; 50A5  climbs through the hole

; 6809 code 50A7-50BE, not run: enemy_state13_walk_in (code0/bank1_climb.asm)
        .byte $A6,$88,$1B,$2B,$09,$BD,$FE,$64,$6F,$88,$1E,$6F,$88,$1D,$A6,$88
        .byte $1E,$10,$8E,$50,$BF,$48,$6E,$B6

walk_in_step_tbl:
        .dbyt $50C3                      ; 50BF  walk_in_wait
        .dbyt $50FD                      ; 50C1  walk_in_move

; 6809 code 50C3-50F2, not run: walk_in_wait (code5/bank1_climb.asm)
        .byte $A6,$88,$4B,$81,$04,$25,$08,$80,$04,$81,$05,$25,$02,$86,$04,$10
        .byte $8E,$50,$F3,$48,$EC,$A6,$10,$B3,$03,$A6,$25,$06,$10,$B3,$04,$04
        .byte $24,$0D,$86,$01,$A7,$88,$1E,$A6,$84,$84,$F0,$8A,$C1,$A7,$84,$39

; Trigger x by entrance
walk_in_x_tbl:
        .dbyt $1784,$17D0,$1784,$18CE,$18CE ; 50F3  $1784 for entrance 4, $17D0 for 5

; 6809 code 50FD-513B, not run: walk_in_move (code2/bank1_climb.asm), heading_to_target_x (code2/bank1_move.asm)
        .byte $A6,$88,$1E,$2B,$12,$8A,$80,$A7,$88,$1E,$86,$80,$A7,$0D,$86,$08
        .byte $A7,$88,$1D,$86,$10,$A7,$0E,$6A,$88,$1D,$26,$08,$86,$00,$A7,$88
        .byte $1B,$6F,$88,$4B,$BD,$FB,$58,$BD,$F9,$3C,$BD,$FC,$1E,$39,$34,$26
        .byte $B6,$0E,$4A,$10,$8E,$51,$3C,$84,$01,$A6,$A6,$A7,$0D,$35,$A6

heading_x_tbl:
        .byte $40,$C0                    ; 513C

; 6809 code 513E-516E, not run: heading_reverse (code2/bank1_move.asm), heading_to_middle (code2/bank1_move.asm), heading_to_target_y
; (code2/bank1_move.asm)
        .byte $A6,$0D,$88,$80,$A7,$0D,$39,$32,$7F,$6F,$E4,$EC,$06,$E3,$08,$93
        .byte $3F,$10,$83,$00,$80,$25,$04,$86,$80,$A7,$E4,$A6,$E4,$A7,$0D,$32
        .byte $61,$39,$B6,$0E,$4A,$84,$02,$44,$10,$8E,$51,$6F,$A6,$A6,$A7,$0D
        .byte $39

heading_y_tbl:
        .byte $00,$80                    ; 516F

; 6809 code 5171-5196, not run: face_partner (code1/bank1_move.asm)
        .byte $34,$40,$10,$AE,$88,$2D,$B6,$0E,$4A,$84,$01,$E6,$01,$C1,$02,$24
        .byte $02,$88,$01,$CE,$51,$97,$48,$E6,$C6,$E7,$03,$4C,$E6,$C6,$A6,$23
        .byte $88,$80,$A7,$03,$35,$C0

; Pairs facing, x offset (+$18, -$18), by side of the partner. The result is overwritten, so the table has no effect.
face_partner_tbl:
        .byte $80,$18                    ; 5197
        .byte $00,$E8                    ; 5199

; Unreached RTS
        .byte $39                        ; 519B

; 6809 code 519C-526B, not run: enemies_seek_items (code3/bank1_move.asm)
        .byte $34,$7E,$8E,$07,$5B,$0F,$01,$A6,$84,$10,$2A,$00,$B4,$A6,$88,$17
        .byte $27,$10,$81,$0E,$27,$0C,$81,$03,$10,$25,$00,$A5,$81,$08,$10,$24
        .byte $00,$9F,$A6,$88,$1B,$84,$3F,$81,$05,$10,$26,$00,$94,$A6,$88,$16
        .byte $10,$2B,$00,$8D,$DC,$3C,$10,$A3,$04,$10,$24,$00,$84,$C3,$01,$00
        .byte $10,$A3,$04,$25,$7C,$10,$8E,$04,$5E,$0F,$00,$A6,$A8,$17,$85,$20
        .byte $26,$64,$4D,$2B,$61,$A6,$A8,$1B,$84,$3F,$81,$00,$26,$58,$A6,$A8
        .byte $38,$84,$0F,$81,$03,$27,$4F,$A6,$A8,$37,$81,$02,$24,$48,$A6,$A8
        .byte $21,$26,$43,$A6,$A4,$84,$C0,$81,$C0,$26,$3B,$A6,$21,$81,$22,$25
        .byte $02,$80,$17,$80,$02,$CE,$52,$6C,$48,$EE,$C6,$A6,$C4,$81,$FF,$27
        .byte $25,$A6,$88,$17,$84,$1F,$A1,$C0,$26,$F1,$A6,$A8,$1B,$84,$3F,$81
        .byte $00,$26,$13,$EC,$28,$10,$A3,$08,$26,$0C,$86,$0D,$AF,$A8,$41,$86
        .byte $03,$A7,$A8,$38,$20,$0B,$31,$A8,$55,$0C,$00,$96,$00,$81,$09,$25
        .byte $8A,$C6,$21,$3A,$0C,$01,$96,$01,$81,$10,$10,$25,$FF,$39,$35,$FE

; Usable item kinds by enemy type 2-$0A, $22, $23, as pointers. Lists end with $FF. Kinds: 5 dynamite, 6 knife, $0E whip.
item_kinds_tbl:
        .dbyt item_kinds_none            ; 526C  type 2: nothing
        .dbyt item_kinds_none            ; 526E  type 3: nothing
        .dbyt item_kinds_a               ; 5270  types 4-7: heavy items
        .dbyt item_kinds_b               ; 5272
        .dbyt item_kinds_c               ; 5274
        .dbyt item_kinds_d               ; 5276
        .dbyt item_kinds_f               ; 5278  type 8
        .dbyt item_kinds_e               ; 527A  type 9
        .dbyt item_kinds_g               ; 527C  type $0A: whip only
        .dbyt item_kinds_f               ; 527E  type $22 like 8
        .dbyt item_kinds_e               ; 5280  type $23 like 9
item_kinds_none:
        .byte $FF                        ; 5282
item_kinds_a:
        .byte $00,$03,$04,$FF            ; 5283
item_kinds_b:
        .byte $00,$03,$04,$FF            ; 5287
item_kinds_c:
        .byte $00,$03,$04,$FF            ; 528B
item_kinds_d:
        .byte $00,$03,$04,$FF            ; 528F
item_kinds_e:
        .byte $00,$03,$04,$06,$07,$FF    ; 5293
item_kinds_f:
        .byte $06,$07,$FF                ; 5299
item_kinds_g:
        .byte $0E,$FF                    ; 529C

; Unreached RTS
        .byte $39                        ; 529E

; 6809 code 529F-543A, not run: obj_move_collide (code0/bank1_move.asm), obj_move_commit (code2/bank1_move.asm), obj_move_undo (code2/bank1_move.asm),
; look_ahead_skip (code2/bank1_move.asm), enemy_look_ahead (code2/bank1_move.asm), look_ahead_none (code2/bank1_move.asm), look_ahead_exit
; (code2/bank1_move.asm), col_probe_ahead (code2/bank1_move.asm)
        .byte $34,$7E,$B6,$09,$F2,$2B,$03,$BD,$60,$33,$CE,$0B,$31,$10,$8E,$0D
        .byte $FB,$EC,$04,$ED,$C1,$ED,$A1,$EC,$06,$ED,$C1,$ED,$A1,$EC,$08,$ED
        .byte $C1,$ED,$A1,$BD,$FB,$58,$BD,$64,$86,$BD,$64,$AB,$CC,$00,$20,$10
        .byte $A3,$04,$25,$0E,$ED,$04,$A6,$88,$15,$85,$40,$27,$05,$CC,$00,$00
        .byte $ED,$0F,$EC,$04,$ED,$C1,$EC,$06,$ED,$C1,$EC,$08,$ED,$C1,$A6,$03
        .byte $84,$80,$A7,$C0,$BD,$FE,$20,$BD,$FB,$00,$CE,$0D,$F5,$8E,$0B,$54
        .byte $EC,$83,$36,$06,$8C,$0B,$4A,$26,$F7,$35,$FE,$34,$7E,$10,$8E,$0D
        .byte $EF,$EC,$A1,$ED,$04,$EC,$A1,$ED,$06,$EC,$A1,$ED,$08,$35,$FE,$34
        .byte $7E,$10,$8E,$0D,$FB,$20,$EA,$32,$64,$1C,$FE,$35,$FE,$34,$7E,$32
        .byte $7C,$A6,$88,$21,$81,$03,$27,$EF,$81,$05,$27,$EB,$81,$06,$27,$E7
        .byte $A6,$01,$CE,$54,$7B,$81,$22,$25,$02,$80,$17,$80,$02,$A6,$C6,$26
        .byte $D6,$A6,$88,$21,$81,$03,$25,$04,$81,$05,$26,$CB,$A6,$88,$53,$27
        .byte $05,$6A,$88,$53,$20,$C1,$10,$BE,$0E,$4B,$CE,$0B,$31,$4F,$BD,$54
        .byte $09,$EC,$08,$10,$A3,$28,$26,$12,$EC,$46,$A3,$C4,$2A,$07,$ED,$61
        .byte $CC,$00,$00,$A3,$61,$F1,$0E,$48,$24,$9D,$A6,$88,$15,$84,$40,$26
        .byte $73,$EC,$06,$ED,$42,$ED,$48,$EC,$08,$ED,$44,$ED,$4A,$A6,$0D,$84
        .byte $80,$A7,$4C,$BD,$FE,$20,$BD,$FB,$00,$B6,$0B,$4B,$84,$05,$27,$54
        .byte $4F,$BD,$54,$09,$EC,$08,$ED,$44,$C3,$00,$30,$ED,$4A,$A6,$03,$84
        .byte $80,$A7,$4C,$BD,$FE,$20,$BD,$FB,$00,$B6,$0B,$4B,$84,$05,$26,$15
        .byte $EC,$06,$10,$A3,$26,$25,$2D,$86,$11,$A7,$88,$1B,$86,$00,$A7,$88
        .byte $4E,$1A,$01,$20,$21,$B6,$0E,$4A,$84,$01,$27,$06,$6D,$0D,$2A,$14
        .byte $20,$04,$6D,$0D,$2B,$0E,$A6,$88,$1B,$84,$3F,$81,$12,$27,$05,$86
        .byte $0E,$A7,$88,$38,$1C,$FE,$32,$64,$35,$FE,$34,$22,$EC,$04,$ED,$C4
        .byte $10,$8E,$54,$3B,$6D,$E4,$27,$04,$10,$8E,$54,$5B,$A6,$0D,$44,$44
        .byte $44,$84,$1C,$31,$A6,$EC,$A1,$E3,$04,$81,$FF,$26,$03,$CC,$00,$00
        .byte $ED,$46,$EC,$06,$ED,$42,$E3,$A1,$ED,$48,$35,$A2

; dx,dy per direction sector ($00 = +y, $40 = +x, $80 = -y, $C0 = -x)
probe_step_short:
        .dbyt $0010,$0000                ; 543B
        .dbyt $0010,$0000                ; 543F
        .dbyt $0010,$0000                ; 5443
        .dbyt $0010,$0000                ; 5447
        .dbyt $FFF0,$0000                ; 544B
        .dbyt $FFF0,$0000                ; 544F
        .dbyt $FFF0,$0000                ; 5453
        .dbyt $FFF0,$0000                ; 5457

; Same with 64 pixels in x and 8 in y. Both callers pass A = 0, so this table is not used by them.
probe_step_long:
        .dbyt $0040,$0008                ; 545B
        .dbyt $0040,$0008                ; 545F
        .dbyt $0040,$0000                ; 5463
        .dbyt $0040,$FFF8                ; 5467
        .dbyt $FFC0,$FFF8                ; 546B
        .dbyt $FFC0,$FFF8                ; 546F
        .dbyt $FFC0,$0000                ; 5473
        .dbyt $FFC0,$0008                ; 5477

; By enemy type (2-$C, $22 and up folded to $B and up): not 0 = this type does no look-ahead at b1:532C
probe_type_skip:
        .byte $FF,$00,$FF,$FF,$FF,$FF,$00,$00,$FF,$00,$00 ; 547B

; 6809 code 5486-54F3, not run: enemy_wall_react (code2/bank1_move.asm), wall_turn_round (code2/bank1_move.asm), wall_step_back (code2/bank1_move.asm),
; wall_accept (code2/bank1_move.asm)
        .byte $34,$7E,$FE,$0E,$4B,$B6,$0B,$4D,$84,$F0,$26,$5D,$B6,$0B,$4C,$84
        .byte $F0,$26,$56,$A6,$88,$21,$81,$03,$27,$36,$81,$05,$27,$32,$81,$06
        .byte $27,$2E,$A6,$01,$81,$22,$25,$02,$80,$17,$80,$02,$10,$8E,$54,$F4
        .byte $A6,$A6,$26,$1C,$EC,$48,$10,$A3,$08,$27,$15,$24,$13,$A6,$C8,$15
        .byte $85,$40,$26,$0C,$86,$11,$A7,$88,$1B,$86,$01,$A7,$88,$4E,$20,$19
        .byte $A6,$88,$38,$84,$0F,$81,$0E,$27,$0B,$86,$0E,$A7,$88,$38,$A6,$0D
        .byte $8B,$80,$A7,$0D,$BD,$53,$1E,$20,$03,$BD,$53,$0A,$35,$FE

; By enemy type 2-$C: not 0 = never jumps down from an edge (type 2 = the last boss, type 10)
wall_react_type_tbl:
        .byte $FF,$00,$00,$00,$00,$00,$00,$00,$FF,$00,$00 ; 54F4

; 6809 code 54FF-5515, not run: state19_boss_entry (code2/bank1_move.asm)
        .byte $A6,$88,$1B,$2B,$06,$BD,$FE,$64,$7F,$0E,$55,$B6,$0E,$55,$84,$0F
        .byte $48,$10,$8E,$55,$17,$6E,$B6

; Unreached RTS behind the JMP
        .byte $39                        ; 5516
intro_step_tbl:
        .dbyt $5525                      ; 5517  intro_wait  0 waits, changes pose at random
        .dbyt $557B                      ; 5519  intro_get_up  1 turns away
        .dbyt $55B6                      ; 551B  intro_walk_right  2 walks off to the right
        .dbyt $55F7                      ; 551D  intro_hidden_1  3 out of sight
        .dbyt $5635                      ; 551F  intro_walk_left  4 seen again on floor level, walking to the left
        .dbyt $567B                      ; 5521  intro_hidden_2  5 out of sight behind the gate, asks for the gate
        .dbyt $56B8                      ; 5523  intro_finish  6 gate is open: comes out

; 6809 code 5525-5570, not run: intro_wait (code2/bank1_move.asm)
        .byte $10,$8E,$55,$71,$B6,$0E,$55,$2B,$0F,$8A,$80,$B7,$0E,$55,$6F,$88
        .byte $18,$86,$10,$A7,$88,$19,$A6,$A4,$6A,$88,$19,$26,$22,$6C,$88,$18
        .byte $A6,$88,$18,$81,$02,$25,$04,$6F,$88,$18,$4F,$A6,$A6,$AA,$03,$A7
        .byte $02,$BD,$FB,$76,$84,$07,$10,$8E,$55,$73,$A6,$A6,$A7,$88,$19,$B6
        .byte $0B,$22,$81,$03,$25,$05,$86,$01,$B7,$0E,$55,$39

intro_wait_poses:
        .byte $1D,$1E                    ; 5571

; Calls per pose, 8 random choices
intro_wait_times:
        .byte $20,$18,$10,$08,$10,$18,$20,$08 ; 5573

; 6809 code 557B-5678, not run: intro_get_up (code2/bank1_move.asm), intro_walk_right (code2/bank1_move.asm), intro_hidden_1 (code2/bank1_move.asm),
; intro_walk_left (code2/bank1_move.asm)
        .byte $B6,$0E,$55,$2B,$17,$8A,$80,$B7,$0E,$55,$6F,$88,$18,$86,$19,$A7
        .byte $02,$86,$08,$A7,$88,$19,$10,$BE,$0E,$53,$6F,$A4,$6A,$88,$19,$26
        .byte $13,$6C,$88,$18,$A6,$88,$18,$81,$02,$24,$0A,$86,$1A,$A7,$02,$86
        .byte $08,$A7,$88,$19,$39,$86,$02,$B7,$0E,$55,$39,$B6,$0E,$55,$2B,$28
        .byte $8A,$80,$B7,$0E,$55,$6F,$88,$18,$86,$00,$A7,$88,$37,$A7,$03,$86
        .byte $00,$AA,$03,$A7,$02,$86,$01,$A7,$88,$19,$86,$40,$A7,$0D,$86,$10
        .byte $A7,$0E,$10,$BE,$0E,$53,$6F,$A4,$BD,$FB,$58,$EC,$04,$10,$83,$1B
        .byte $C0,$25,$05,$86,$03,$B7,$0E,$55,$BD,$FC,$1E,$39,$B6,$0E,$55,$2B
        .byte $2E,$8A,$80,$B7,$0E,$55,$CC,$1B,$4E,$ED,$04,$CC,$00,$B0,$ED,$06
        .byte $CC,$01,$00,$ED,$08,$86,$C0,$A7,$0D,$86,$7F,$A7,$02,$86,$30,$A7
        .byte $88,$19,$86,$00,$A7,$88,$37,$6F,$0E,$10,$BE,$0E,$53,$6F,$A4,$6A
        .byte $88,$19,$26,$05,$86,$04,$B7,$0E,$55,$39,$10,$8E,$56,$79,$B6,$0E
        .byte $55,$2B,$0E,$8A,$80,$B7,$0E,$55,$86,$10,$A7,$0E,$86,$10,$A7,$88
        .byte $19,$6A,$88,$19,$26,$17,$6C,$88,$18,$A6,$88,$18,$81,$02,$25,$04
        .byte $6F,$88,$18,$4F,$A6,$A6,$A7,$02,$86,$10,$A7,$88,$19,$BD,$FB,$58
        .byte $EC,$04,$10,$83,$1A,$FE,$24,$05,$86,$05,$B7,$0E,$55,$39

intro_walk_poses:
        .byte $5A,$5B                    ; 5679

; 6809 code 567B-5723, not run: intro_hidden_2 (code2/bank1_move.asm), intro_finish (code2/bank1_move.asm), enemies_measure (code0/bank1_move.asm)
        .byte $B6,$0E,$55,$2B,$28,$8A,$80,$B7,$0E,$55,$CC,$1A,$D4,$ED,$04,$CC
        .byte $00,$A5,$ED,$06,$CC,$01,$00,$ED,$08,$86,$C0,$A7,$0D,$86,$7F,$A7
        .byte $02,$86,$30,$A7,$88,$19,$86,$00,$A7,$88,$37,$6F,$0E,$6A,$88,$19
        .byte $26,$0A,$86,$06,$B7,$0E,$55,$86,$80,$B7,$0A,$EC,$39,$B6,$0A,$EC
        .byte $85,$01,$27,$35,$B6,$0E,$55,$2B,$16,$8A,$80,$B7,$0E,$55,$86,$08
        .byte $A7,$0E,$86,$01,$A7,$88,$19,$6F,$88,$18,$6F,$03,$6F,$88,$37,$BD
        .byte $FC,$1E,$BD,$FB,$58,$86,$07,$A7,$02,$B6,$0A,$EC,$8A,$80,$B7,$0A
        .byte $EC,$86,$00,$A7,$88,$1B,$7F,$0E,$55,$39,$8E,$04,$5E,$7F,$09,$F0
        .byte $0F,$80,$0F,$93,$0F,$A6,$0F,$B9,$A6,$84,$84,$C0,$81,$C0,$26,$0B
        .byte $10,$8E,$57,$24,$96,$29,$84,$03,$48,$AD,$B6,$C6,$55,$3A,$7C,$09
        .byte $F0,$B6,$09,$F0,$81,$09,$25,$E0,$39

; Index = player_mask b1-b0
measure_mask_tbl:
        .dbyt $572C                      ; 5724  measure_none
        .dbyt $572D                      ; 5726  measure_p1
        .dbyt $5738                      ; 5728  measure_p2
        .dbyt $5743                      ; 572A  measure_both

; 6809 code 572C-5819, not run: measure_none (code0/bank1_move.asm), measure_p1 (code2/bank1_move.asm), measure_p2 (code0/bank1_move.asm), measure_both
; (code2/bank1_move.asm), enemy_measure_player (code2/bank1_move.asm), enemies_rank (code2/bank1_move.asm)
        .byte $39,$10,$8E,$03,$A2,$BD,$57,$55,$BD,$F9,$00,$39,$10,$8E,$04,$00
        .byte $BD,$57,$55,$BD,$F9,$0A,$39,$10,$8E,$03,$A2,$BD,$57,$55,$10,$8E
        .byte $04,$00,$BD,$57,$55,$BD,$F9,$14,$39,$32,$71,$EC,$24,$ED,$E4,$EC
        .byte $04,$ED,$62,$A6,$A8,$1B,$84,$7F,$81,$05,$26,$0E,$CC,$00,$10,$6D
        .byte $23,$2A,$03,$CC,$FF,$F0,$E3,$24,$ED,$24,$A6,$88,$1B,$84,$0F,$81
        .byte $05,$26,$0E,$CC,$00,$10,$6D,$03,$2A,$03,$CC,$FF,$F0,$E3,$04,$ED
        .byte $04,$10,$9F,$00,$BD,$FB,$4E,$10,$8C,$03,$A2,$26,$2A,$A6,$88,$13
        .byte $84,$FC,$9A,$00,$A7,$88,$13,$DC,$01,$0D,$01,$27,$04,$86,$FF,$97
        .byte $02,$96,$02,$A7,$88,$3A,$DC,$03,$0D,$03,$27,$04,$86,$FF,$97,$04
        .byte $96,$04,$A7,$88,$3B,$20,$28,$A6,$88,$14,$84,$FC,$9A,$00,$A7,$88
        .byte $14,$DC,$01,$0D,$01,$27,$04,$86,$FF,$97,$02,$96,$02,$A7,$88,$3C
        .byte $DC,$03,$0D,$03,$27,$04,$86,$FF,$97,$04,$96,$04,$A7,$88,$3D,$EC
        .byte $E4,$ED,$24,$EC,$62,$ED,$04,$32,$6F,$39,$34,$7E,$CC,$00,$00,$B7
        .byte $03,$E1,$B7,$04,$3F,$B7,$03,$E0,$B7,$04,$3E,$FD,$03,$DE,$FD,$04
        .byte $3C,$96,$29,$84,$03,$48,$10,$8E,$58,$1A,$AD,$B6,$35,$FE

rank_mask_tbl:
        .dbyt $5822                      ; 581A  rank_none
        .dbyt $5823                      ; 581C  rank_p1
        .dbyt $584F                      ; 581E  rank_p2
        .dbyt $587B                      ; 5820  rank_both

; 6809 code 5822-5ACB, not run: rank_none (code2/bank1_move.asm), rank_p1 (code2/bank1_move.asm), rank_p2 (code2/bank1_move.asm), rank_both
; (code2/bank1_move.asm), enemy_record_ptr (code2/bank1_move.asm), ai_check_player_hold (code2/bank1_move.asm), ai_hold_followup
; (code2/bank1_move.asm), ai_rank2_attack (code2/bank1_move.asm), ai_evade_attack (code2/bank1_move.asm), evade_reach_check (code2/bank1_move.asm),
; evade_end (code2/bank1_move.asm), evade_no (code2/bank1_move.asm)
        .byte $39,$0F,$00,$96,$80,$27,$12,$B7,$03,$E1,$10,$8E,$00,$82,$0F,$01
        .byte $BD,$F9,$1E,$96,$01,$91,$80,$25,$F7,$96,$93,$27,$0F,$10,$8E,$00
        .byte $95,$0F,$01,$BD,$F9,$1E,$96,$01,$91,$93,$25,$F7,$39,$0F,$00,$96
        .byte $A6,$27,$12,$B7,$04,$3F,$10,$8E,$00,$A8,$0F,$01,$BD,$F9,$28,$96
        .byte $01,$91,$A6,$25,$F7,$96,$B9,$27,$0F,$10,$8E,$00,$BB,$0F,$01,$BD
        .byte $F9,$28,$96,$01,$91,$B9,$25,$F7,$39,$B6,$03,$A2,$10,$2A,$FF,$CD
        .byte $B6,$04,$00,$10,$2A,$FF,$9A,$34,$7E,$0F,$02,$0F,$03,$0F,$04,$96
        .byte $80,$26,$06,$96,$A6,$27,$42,$0C,$04,$96,$80,$97,$00,$96,$A6,$97
        .byte $01,$CE,$09,$F9,$8E,$00,$81,$10,$8E,$00,$A7,$0D,$04,$27,$0C,$1F
        .byte $10,$1F,$21,$1F,$02,$DC,$00,$97,$01,$D7,$00,$0D,$00,$27,$08,$EC
        .byte $81,$ED,$C1,$0C,$02,$0A,$00,$0D,$01,$27,$08,$EC,$A1,$ED,$C1,$0C
        .byte $02,$0A,$01,$96,$00,$9A,$01,$26,$E2,$CE,$0A,$1D,$8E,$00,$94,$10
        .byte $8E,$00,$BA,$96,$93,$D6,$B9,$DD,$00,$0D,$00,$27,$08,$EC,$81,$ED
        .byte $C1,$0C,$03,$0A,$00,$0D,$01,$27,$08,$EC,$A1,$ED,$C1,$0C,$03,$0A
        .byte $01,$96,$00,$9A,$01,$26,$E2,$0F,$00,$0F,$01,$96,$02,$27,$15,$10
        .byte $8E,$09,$FA,$0F,$05,$BD,$F9,$32,$96,$04,$88,$01,$97,$04,$96,$05
        .byte $91,$02,$25,$F1,$10,$8E,$0A,$1E,$0F,$05,$96,$03,$27,$0F,$BD,$F9
        .byte $32,$96,$04,$88,$01,$97,$04,$96,$05,$91,$03,$25,$F1,$35,$FE,$34
        .byte $36,$8E,$04,$5E,$96,$0F,$C6,$55,$3D,$30,$8B,$9F,$0E,$35,$B6,$34
        .byte $3E,$10,$BE,$0E,$4B,$A6,$A8,$1B,$84,$7F,$81,$0A,$26,$09,$BD,$5B
        .byte $90,$27,$31,$86,$06,$26,$26,$81,$09,$27,$08,$81,$06,$27,$04,$81
        .byte $08,$26,$09,$BD,$5B,$90,$26,$1C,$86,$06,$20,$11,$81,$0C,$27,$F8
        .byte $81,$05,$26,$10,$B6,$0E,$48,$81,$2C,$24,$09,$86,$0B,$A7,$88,$38
        .byte $1A,$01,$35,$BE,$1C,$FE,$35,$BE,$34,$3E,$10,$BE,$0E,$4B,$A6,$A8
        .byte $1B,$84,$3F,$81,$0A,$26,$0E,$BD,$5B,$90,$27,$31,$BD,$5B,$F7,$26
        .byte $34,$86,$02,$26,$29,$81,$09,$27,$08,$81,$06,$27,$04,$81,$08,$26
        .byte $0E,$BD,$5B,$90,$26,$17,$BD,$5B,$F7,$26,$1A,$86,$01,$26,$0F,$B6
        .byte $0E,$49,$81,$04,$24,$0F,$B6,$0E,$48,$81,$24,$24,$08,$4F,$A7,$88
        .byte $38,$1A,$01,$35,$BE,$1C,$FE,$35,$BE,$34,$36,$A6,$88,$39,$81,$02
        .byte $26,$3E,$10,$BE,$0E,$4B,$A6,$A8,$54,$97,$0F,$BD,$59,$41,$10,$9E
        .byte $0E,$A6,$A8,$1B,$84,$3F,$81,$0C,$26,$26,$BD,$5B,$F1,$27,$21,$10
        .byte $BE,$0E,$4B,$A6,$A8,$1B,$84,$3F,$81,$0A,$26,$07,$BD,$5B,$90,$27
        .byte $07,$26,$0D,$BD,$5B,$90,$27,$08,$4F,$A7,$88,$38,$1A,$01,$35,$B6
        .byte $1C,$FE,$35,$B6,$34,$7E,$A6,$88,$38,$84,$20,$26,$47,$10,$BE,$0E
        .byte $4B,$A6,$A8,$1B,$84,$3F,$81,$07,$10,$26,$00,$7A,$96,$51,$84,$0E
        .byte $10,$26,$00,$72,$A6,$A8,$1E,$84,$7F,$81,$09,$26,$07,$BD,$5B,$90
        .byte $26,$64,$27,$05,$BD,$5B,$90,$26,$5D,$E6,$01,$C1,$22,$25,$02,$C0
        .byte $17,$C0,$02,$86,$07,$97,$00,$10,$8E,$5A,$CC,$A6,$A5,$97,$01,$BD
        .byte $FC,$0A,$27,$42,$10,$BE,$0E,$4B,$A6,$A8,$1E,$84,$7F,$48,$10,$8E
        .byte $5A,$D7,$31,$A6,$A6,$A0,$2B,$26,$B1,$0E,$48,$24,$0E,$A6,$A0,$B1
        .byte $0E,$48,$24,$07,$86,$04,$A7,$88,$38,$20,$13,$A6,$88,$38,$8A,$20
        .byte $A7,$88,$38,$B6,$0E,$49,$81,$0C,$24,$0C,$1A,$01,$20,$0A,$A6,$88
        .byte $38,$84,$DF,$A7,$88,$38,$1C,$FE,$35,$FE

; Level for the chance by enemy type 2-$C; without effect, see b1:5A84
evade_chance_tbl:
        .byte $02,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03 ; 5ACC

; By attack number +$1E of the target, 0-$17: two distances in pixels. The retreat goes on while |dx| is not above either of them, so only the larger one counts.
; Number $FF (no attack yet) gives index -2: the two bytes $03 $03 in front of the table are read (see bugs/b1b.md).
attack_reach_tbl:
        .byte $24,$2C                    ; 5AD7  attack 0: punches
        .byte $24,$2C                    ; 5AD9  1: strike with poses $1E
        .byte $24,$2E                    ; 5ADB  2: jump kick
        .byte $24,$2C                    ; 5ADD
        .byte $24,$2C                    ; 5ADF
        .byte $24,$2C                    ; 5AE1
        .byte $24,$2E                    ; 5AE3  6: jump kick with a turn
        .byte $24,$2C                    ; 5AE5
        .byte $24,$2E                    ; 5AE7
        .byte $24,$2C                    ; 5AE9  9: kicks an item
        .byte $24,$2C                    ; 5AEB
        .byte $24,$2C                    ; 5AED
        .byte $24,$2C                    ; 5AEF
        .byte $24,$2C                    ; 5AF1
        .byte $24,$2E                    ; 5AF3
        .byte $24,$2E                    ; 5AF5
        .byte $24,$2C                    ; 5AF7
        .byte $24,$2C                    ; 5AF9
        .byte $24,$2C                    ; 5AFB
        .byte $24,$2C                    ; 5AFD
        .byte $FF,$FF                    ; 5AFF  $14 and $15: from inside a hold
        .byte $FF,$FF                    ; 5B01
        .byte $FF,$FF                    ; 5B03  $16 and $17: do not exist
        .byte $FF,$FF                    ; 5B05

; 6809 code 5B07-5B84, not run: ai_try_state4 (code2/bank1_move.asm), duck_no (code2/bank1_move.asm)
        .byte $32,$7C,$A6,$88,$21,$81,$03,$25,$0A,$81,$04,$27,$06,$81,$06,$10
        .byte $26,$00,$66,$96,$51,$84,$06,$26,$60,$10,$BE,$0E,$4B,$EC,$28,$A3
        .byte $08,$2B,$56,$10,$83,$00,$50,$24,$50,$B6,$0E,$49,$81,$04,$24,$49
        .byte $B6,$0E,$48,$81,$24,$24,$42,$A6,$A8,$1B,$84,$3F,$81,$07,$26,$39
        .byte $A6,$A8,$1E,$84,$7F,$81,$01,$27,$04,$81,$02,$26,$2C,$E6,$01,$6D
        .byte $88,$17,$2A,$01,$5F,$C1,$22,$25,$02,$C0,$17,$C0,$02,$86,$07,$97
        .byte $00,$10,$8E,$5B,$85,$A6,$A5,$97,$01,$BD,$FC,$0A,$4D,$26,$0A,$C6
        .byte $04,$E7,$88,$1B,$32,$64,$1A,$01,$39,$32,$64,$1C,$FE,$39

; Level by enemy type 2-$C. Chance to duck = (7 - level - difficulty) / 8
state4_level_tbl:
        .byte $02,$02,$02,$02,$02,$02,$05,$02,$04,$05,$02 ; 5B85

; 6809 code 5B90-5BA3, not run: target_faces_enemy (code2/bank1_move.asm)
        .byte $34,$76,$FE,$0E,$4B,$B6,$0E,$4A,$84,$01,$10,$8E,$5B,$A4,$E6,$43
        .byte $E1,$A6,$35,$F6

; Facing that looks at the enemy, by side: target on the right, on the left
facing_to_enemy_tbl:
        .byte $80,$00                    ; 5BA4  $80 = looks left

; Unreached code, decodes as LDA target_side / ANDA #1 / LDY #$5BB4 / LDB A,Y / CMPB $0D,X / RTS and its table 40 C0
        .byte $B6,$0E,$4A,$84,$01,$10,$8E,$5B,$B4,$E6,$A6,$E1,$0D,$39 ; 5BA6
        .byte $40,$C0                    ; 5BB4

; 6809 code 5BB6-5BEA, not run: rank0_same_side (code2/bank1_move.asm), rank_n_same_side (code2/bank1_move.asm)
        .byte $34,$36,$4F,$10,$8E,$03,$F6,$E6,$88,$14,$C5,$40,$27,$04,$10,$8E
        .byte $04,$54,$E6,$A6,$D7,$0F,$BD,$59,$41,$10,$9E,$0E,$A6,$88,$14,$85
        .byte $40,$26,$08,$A6,$88,$13,$A8,$A8,$13,$20,$06,$A6,$88,$14,$A8,$A8
        .byte $14,$84,$01,$35,$B6

; Unreached code: RTS / ANDCC #$FE / PULS A,B,X,Y,PC / RTS
        .byte $39,$1C,$FE,$35,$B6,$39    ; 5BEB

; 6809 code 5BF1-5DBC, not run: rank1_same_side (code2/bank1_move.asm), rank2_same_side (code2/bank1_move.asm), enemy_load_target
; (code0/bank1_move.asm), drop_held_item (code1/bank1_move.asm), floor_conveyor (code0/bank1_move.asm), belt_noise_off (code0/bank1_move.asm),
; floor_pit_4 (code0/bank1_move.asm), floor_pit_common (code0/bank1_move.asm), pit_fall_pair (code0/bank1_move.asm), pit_fall (code0/bank1_move.asm),
; floor_effect_no (code0/bank1_move.asm), floor_effect_blocked (code5/bank1_move.asm), fall_adjust_x (code5/bank1_move.asm)
        .byte $34,$36,$86,$01,$20,$C2,$34,$36,$86,$02,$20,$BC,$CC,$03,$A2,$FD
        .byte $0E,$4B,$A6,$88,$3A,$B7,$0E,$48,$A6,$88,$3B,$B7,$0E,$49,$A6,$88
        .byte $13,$B7,$0E,$4A,$A6,$88,$14,$85,$40,$27,$15,$B7,$0E,$4A,$CC,$04
        .byte $00,$FD,$0E,$4B,$A6,$88,$3C,$B7,$0E,$48,$A6,$88,$3D,$B7,$0E,$49
        .byte $39,$34,$16,$10,$AE,$88,$41,$CC,$00,$00,$ED,$88,$41,$ED,$A8,$1F
        .byte $A7,$A8,$16,$A7,$88,$21,$86,$02,$A7,$A8,$1B,$A6,$03,$A7,$23,$A6
        .byte $01,$A7,$A8,$1E,$81,$02,$25,$2D,$A6,$A8,$17,$84,$1F,$81,$05,$27
        .byte $15,$81,$06,$26,$20,$7C,$0E,$37,$B6,$0E,$37,$81,$02,$25,$16,$7A
        .byte $0E,$37,$6F,$A4,$20,$0F,$7C,$0E,$38,$B6,$0E,$38,$81,$02,$25,$05
        .byte $7A,$0E,$38,$6F,$A4,$35,$96,$96,$36,$81,$01,$26,$5F,$B6,$0A,$56
        .byte $81,$03,$26,$58,$B6,$0B,$4C,$84,$F0,$27,$34,$B6,$0B,$4A,$81,$09
        .byte $26,$2D,$EC,$06,$10,$83,$01,$25,$25,$05,$CC,$01,$25,$ED,$06,$EC
        .byte $04,$C3,$00,$01,$ED,$04,$B6,$0E,$16,$85,$20,$26,$2F,$B6,$0A,$EC
        .byte $84,$04,$26,$28,$B6,$09,$F2,$2B,$23,$86,$0F,$BD,$64,$77,$39,$B6
        .byte $0E,$16,$85,$20,$26,$16,$B6,$0A,$EC,$84,$04,$26,$0F,$B6,$09,$F2
        .byte $2B,$0A,$B6,$0E,$3F,$26,$05,$86,$FE,$B7,$38,$0E,$39,$B6,$0B,$4A
        .byte $81,$04,$10,$26,$00,$7A,$A6,$88,$4B,$81,$04,$27,$73,$81,$06,$27
        .byte $6F,$7F,$0B,$4A,$BD,$5D,$74,$25,$67,$96,$36,$81,$02,$26,$1D,$A6
        .byte $01,$81,$02,$25,$17,$A6,$88,$1B,$84,$3F,$81,$00,$26,$0E,$86,$00
        .byte $A7,$88,$38,$86,$00,$A7,$0D,$BD,$53,$1E,$20,$44,$A6,$88,$1B,$84
        .byte $3F,$81,$0B,$27,$38,$81,$09,$27,$10,$81,$0A,$27,$0C,$81,$06,$27
        .byte $08,$81,$08,$27,$04,$81,$0C,$26,$1C,$10,$AE,$88,$2D,$A6,$88,$16
        .byte $84,$F9,$A7,$88,$16,$A6,$A8,$16,$84,$F9,$A7,$A8,$16,$86,$0B,$A7
        .byte $A8,$1B,$BD,$5D,$8A,$86,$0B,$A7,$88,$1B,$BD,$5D,$8A,$1A,$01,$39
        .byte $1C,$FE,$39,$A6,$88,$1B,$84,$3F,$81,$01,$26,$07,$B6,$0B,$4D,$85
        .byte $80,$26,$03,$1C,$FE,$39,$1A,$01,$39,$10,$8E,$5D,$BD,$5F,$A6,$02
        .byte $84,$7F,$97,$00,$A6,$A5,$81,$FF,$27,$21,$91,$00,$27,$03,$5C,$20
        .byte $F3,$10,$8E,$5D,$C4,$58,$EC,$A5,$6D,$02,$2A,$09,$DD,$00,$CC,$00
        .byte $00,$93,$00,$DD,$00,$DC,$00,$E3,$04,$ED,$04,$39

; Poses of a knocked down body, end with $FF
fall_poses:
        .byte $0A,$0B,$0C,$0D,$35,$0E,$FF ; 5DBD

; Sideways offset of the first probe point in these poses: -28 for $0A and $0B, 16 for the others
fall_shift_tbl:
        .dbyt $FFE4,$FFE4,$0010,$0010,$0010,$0010 ; 5DC4

; 6809 code 5DD0-5F7B, not run: floor_pit_6 (code0/bank1_move.asm), floor_hazard_5 (code0/bank1_move.asm), target_item_check (code2/bank1_move.asm),
; floor_probe (code0/bank1_move.asm), autowalk_direction (code1/bank1_move.asm), enemy_frame_check (code0/bank1_move.asm), frame_check_yes
; (code0/bank1_move.asm), frame_check_no (code0/bank1_move.asm), knockback_bounce (code2/bank1_move.asm), bounce_floor_test (code2/bank1_move.asm),
; bounce_up (code2/bank1_move.asm), bounce_lie_down (code2/bank1_move.asm)
        .byte $B6,$0B,$4A,$81,$06,$26,$9A,$7E,$5D,$02,$B6,$0B,$4A,$81,$05,$26
        .byte $90,$7F,$0B,$4A,$BD,$5D,$74,$25,$88,$A6,$88,$1B,$84,$3F,$81,$18
        .byte $10,$27,$FF,$7D,$86,$18,$A7,$88,$1B,$1A,$01,$39,$10,$AE,$88,$41
        .byte $A6,$A8,$16,$2B,$07,$EC,$28,$10,$A3,$08,$27,$0C,$CC,$00,$00,$ED
        .byte $88,$41,$A7,$88,$21,$A7,$88,$38,$39,$10,$8E,$0B,$31,$EC,$04,$ED
        .byte $A4,$ED,$26,$EC,$06,$ED,$22,$ED,$28,$EC,$08,$ED,$24,$83,$00,$02
        .byte $ED,$2A,$A6,$03,$A7,$2C,$BD,$FE,$20,$BD,$FB,$00,$B6,$0B,$4A,$81
        .byte $09,$26,$11,$FC,$0B,$50,$10,$83,$01,$25,$10,$25,$00,$06,$CC,$01
        .byte $25,$FD,$0B,$50,$39,$A6,$A4,$26,$17,$6F,$03,$86,$40,$A7,$0D,$EC
        .byte $21,$10,$A3,$04,$24,$1B,$86,$C0,$A7,$0D,$86,$80,$A7,$03,$20,$20
        .byte $6F,$03,$86,$80,$A7,$0D,$EC,$21,$10,$A3,$06,$25,$04,$86,$00,$A7
        .byte $0D,$96,$36,$81,$03,$26,$09,$0D,$38,$26,$05,$86,$90,$B7,$03,$AF
        .byte $39,$96,$51,$B8,$09,$F0,$84,$01,$27,$41,$A6,$84,$84,$C0,$81,$C0
        .byte $26,$23,$B6,$03,$A2,$BA,$04,$00,$84,$C0,$26,$16,$7D,$0E,$63,$2A
        .byte $11,$A6,$88,$1B,$84,$3F,$81,$00,$27,$0B,$81,$19,$25,$04,$81,$1B
        .byte $25,$03,$1A,$01,$39,$6D,$84,$2A,$12,$96,$36,$81,$03,$26,$0C,$0D
        .byte $38,$27,$08,$A6,$84,$8A,$C0,$A7,$84,$20,$E7,$1C,$FE,$39,$34,$7E
        .byte $BD,$53,$0A,$B6,$0B,$4B,$84,$0F,$27,$2B,$6D,$0F,$2A,$0F,$85,$01
        .byte $26,$23,$85,$04,$26,$16,$CC,$FF,$FF,$ED,$0F,$20,$18,$85,$04,$26
        .byte $14,$85,$01,$26,$07,$CC,$00,$00,$ED,$0F,$20,$09,$CC,$00,$00,$A3
        .byte $0F,$ED,$0F,$20,$00,$B6,$0B,$4D,$84,$F0,$27,$06,$85,$80,$26,$55
        .byte $20,$12,$B6,$0B,$4C,$84,$F0,$27,$51,$B6,$0B,$4A,$81,$0A,$25,$45
        .byte $81,$0D,$24,$41,$DC,$3C,$C3,$00,$31,$10,$A3,$04,$24,$37,$C3,$00
        .byte $8E,$10,$A3,$04,$25,$2F,$A6,$88,$15,$8A,$40,$A7,$88,$15,$A6,$84
        .byte $84,$F0,$8A,$02,$A7,$84,$10,$8E,$5F,$7C,$A6,$88,$22,$48,$EC,$A6
        .byte $ED,$88,$11,$EC,$0F,$DD,$00,$CC,$02,$00,$ED,$0F,$0D,$00,$2A,$0A
        .byte $BD,$FB,$6C,$20,$05,$86,$05,$A7,$88,$1B,$35,$FE

; Speed upwards for the bounce by kind of fall +$22 (0-9), 1/256 pixel per step: 4, but 2 for kind 1 (falls backward)
bounce_z_speed:
        .dbyt $0400,$0200,$0400,$0400,$0400 ; 5F7C
        .dbyt $0400,$0400,$0400,$0400,$0400 ; 5F86

; 6809 code 5F90-6012, not run: enemy_unarmed_attack (code2/bank1_move.asm)
        .byte $34,$76,$32,$7C,$A6,$88,$21,$26,$74,$FE,$0E,$4B,$EC,$48,$A3,$08
        .byte $2B,$6B,$4D,$26,$68,$E7,$62,$A6,$01,$81,$04,$25,$60,$81,$08,$24
        .byte $5C,$B6,$0E,$49,$81,$05,$24,$55,$B6,$0E,$48,$81,$24,$24,$4E,$A6
        .byte $62,$81,$10,$24,$48,$10,$8E,$60,$13,$A6,$01,$80,$04,$48,$48,$48
        .byte $34,$02,$BD,$FB,$76,$84,$07,$AA,$E4,$E6,$A6,$35,$02,$E7,$88,$1E
        .byte $86,$07,$A7,$88,$1B,$86,$00,$A7,$88,$1D,$C1,$01,$26,$1B,$A6,$C8
        .byte $1B,$84,$3F,$81,$0C,$26,$07,$86,$00,$A7,$88,$1E,$20,$0B,$86,$0C
        .byte $A7,$C8,$1B,$EF,$88,$2D,$AF,$C8,$2D,$1A,$01,$20,$02,$1C,$FE,$32
        .byte $64,$35,$F6

; Rows: types 4-7, 8 random choices each: 0 = punch, 1 = grab. Grab with 4, 5, 6 and 6 of 8
unarmed_attack_tbl:
        .byte $00,$00,$00,$00,$01,$01,$01,$01 ; 6013
        .byte $00,$00,$00,$01,$01,$01,$01,$01 ; 601B
        .byte $00,$00,$01,$01,$01,$01,$01,$01 ; 6023
        .byte $00,$00,$01,$01,$01,$01,$01,$01 ; 602B

; 6809 code 6033-60F8, not run: enemy_offscreen (code3/bank1_move.asm), offscreen_distance (code3/bank1_move.asm), offscreen_far_test
; (code3/bank1_move.asm), enemy_remove_offscreen (code3/bank1_move.asm), enemy_send_back (code3/bank1_move.asm), offscreen_exit (code3/bank1_move.asm)
        .byte $34,$40,$32,$71,$6F,$E4,$A6,$04,$81,$FF,$10,$27,$00,$8E,$DC,$3C
        .byte $10,$A3,$04,$24,$0C,$6C,$E4,$C3,$01,$00,$10,$A3,$04,$10,$24,$00
        .byte $A1,$DC,$3C,$6D,$E4,$27,$03,$C3,$01,$00,$A3,$04,$2A,$07,$ED,$61
        .byte $CC,$00,$00,$A3,$61,$10,$83,$00,$40,$25,$61,$96,$36,$81,$03,$26
        .byte $04,$0D,$38,$26,$57,$6F,$84,$6F,$88,$13,$6F,$88,$15,$7A,$09,$EF
        .byte $A6,$88,$45,$27,$03,$7A,$0A,$B5,$A6,$88,$17,$2A,$08,$B6,$09,$F2
        .byte $8A,$80,$B7,$09,$F2,$A6,$88,$21,$27,$58,$10,$AE,$88,$41,$CC,$00
        .byte $00,$A7,$A4,$A7,$88,$21,$A7,$A8,$16,$ED,$A8,$1F,$ED,$88,$41,$A6
        .byte $A8,$17,$81,$07,$24,$3C,$CE,$49,$FD,$A6,$C6,$81,$FF,$27,$33,$CE
        .byte $4A,$04,$EE,$C6,$6D,$C4,$27,$2A,$6A,$C4,$20,$26,$A6,$88,$15,$85
        .byte $40,$26,$1F,$A6,$84,$84,$0F,$81,$01,$26,$17,$10,$8E,$60,$F9,$A6
        .byte $E4,$A6,$A6,$A7,$0D,$86,$00,$A7,$88,$38,$A6,$0E,$26,$04,$86,$0E
        .byte $A7,$0E,$32,$6F,$35,$C0

; Direction back into the screen from the left, from the right
return_direction_tbl:
        .byte $40,$C0                    ; 60F9

; 6809 code 60FB-6118, not run: energy_random_check (code1/bank1_move.asm)
        .byte $34,$36,$32,$7F,$BD,$FB,$76,$84,$0F,$A7,$E4,$A6,$88,$1F,$84,$F0
        .byte $AA,$E4,$10,$8E,$61,$19,$C6,$10,$E1,$A6,$32,$61,$35,$B6

; Rows: energy $0x-$4x, 16 random columns, $20 = yes: 2, 6, 12, 15 and 0 of 16
energy_chance_tbl:
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$20,$20 ; 6119
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$20,$20,$20,$20,$20,$20 ; 6129
        .byte $00,$00,$00,$00,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20 ; 6139
        .byte $00,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20 ; 6149
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 6159

; 6809 code 6169-61A0, not run: enemy_range_attack
        .byte $32,$7D,$B6,$0E,$49,$81,$04,$24,$2A,$B6,$0E,$48,$81,$04,$25,$23
        .byte $81,$34,$24,$1F,$10,$BE,$0E,$4B,$A6,$A8,$1B,$84,$3F,$10,$8E,$61
        .byte $A1,$A6,$A6,$26,$0E,$A6,$88,$19,$27,$09,$86,$07,$A7,$88,$1B,$1A
        .byte $01,$20,$02,$1C,$FE,$32,$63,$39

; By state of the target 0-$18: not 0 = no attack: 5 lying, $0F fall, $13-$15 walk-in, $18 sinks
range_attack_state_tbl:
        .byte $00,$00,$00,$00,$00,$FF,$00,$00,$00,$00,$00,$00,$00,$00,$00,$FF ; 61A1
        .byte $00,$00,$00,$FF,$FF,$FF,$00,$00,$FF ; 61B1

; 6809 code 61BA-6239, not run: enemy_drop_behind (code3/bank1_move.asm), b1_stub_61d4, player_place_start (code4/bank1_move.asm)
        .byte $34,$40,$32,$71,$DC,$3C,$10,$83,$19,$06,$25,$0B,$EC,$04,$10,$83
        .byte $19,$06,$24,$03,$7E,$60,$6E,$7E,$60,$F5,$39,$32,$7C,$0D,$36,$27
        .byte $04,$6D,$84,$2A,$58,$86,$C1,$A7,$84,$96,$2A,$A7,$01,$86,$40,$A7
        .byte $88,$1F,$6F,$88,$1B,$6F,$88,$37,$6F,$0E,$6F,$03,$6F,$88,$13,$6F
        .byte $88,$14,$6F,$88,$15,$6F,$88,$16,$86,$07,$A7,$02,$10,$8E,$62,$3A
        .byte $96,$36,$84,$02,$A7,$E4,$48,$AB,$E4,$31,$A6,$EC,$A1,$ED,$E4,$96
        .byte $36,$26,$0B,$0D,$2A,$27,$07,$EC,$E4,$C3,$00,$30,$ED,$E4,$EC,$E4
        .byte $ED,$04,$EC,$A1,$ED,$06,$EC,$A1,$ED,$08,$7F,$0E,$30,$32,$64,$39

; Start x, y, z
start_pos_tbl:
        .dbyt $0028,$0141,$0100          ; 623A  missions 0 (and 1, not used): in front of the garage
        .dbyt $155E,$0050,$0100          ; 6240  mission 3: entrance of the base

; 6809 code 6246-62B7, not run: intro_door_make_panels (code4/bank1_move.asm), intro_door_open_step (code4/bank1_move.asm)
        .byte $32,$7F,$8E,$07,$5B,$86,$05,$A7,$E4,$86,$80,$A7,$84,$86,$14,$A7
        .byte $01,$86,$01,$A7,$02,$6F,$88,$1B,$CC,$00,$3E,$ED,$04,$CC,$01,$40
        .byte $ED,$06,$A6,$E4,$C6,$10,$3D,$C3,$00,$F0,$ED,$08,$C6,$21,$3A,$6A
        .byte $E4,$26,$D6,$32,$61,$86,$10,$B7,$0E,$31,$39,$B6,$0E,$2F,$81,$05
        .byte $24,$2F,$B6,$0E,$31,$32,$7F,$86,$04,$A7,$E4,$10,$8E,$62,$B8,$8E
        .byte $07,$5B,$A6,$84,$2A,$12,$B6,$0E,$31,$26,$0A,$B6,$0E,$2F,$A1,$E4
        .byte $26,$03,$BD,$62,$C8,$BD,$41,$00,$C6,$21,$3A,$6A,$E4,$2A,$E3,$32
        .byte $61,$39

; Poses 2-5 of an opening panel; the first one is read by LDA ,Y
intro_door_poses:
        .byte $02,$03,$04,$05            ; 62B8

; Same words as the table at $B406; no reference to this copy
        .dbyt $0120,$0060,$0080,$001F,$1560,$1580 ; 62BC

; 6809 code 62C8-636D, not run: intro_door_piece_anim (code4/bank1_move.asm), player_double_tap (code0/bank1_move.asm), double_tap_no
; (code0/bank1_move.asm), double_tap_first (code0/bank1_move.asm)
        .byte $A6,$88,$1B,$2B,$21,$BD,$FE,$64,$A6,$A4,$A7,$02,$86,$04,$A7,$88
        .byte $19,$B6,$0E,$2F,$26,$07,$86,$95,$BD,$64,$77,$20,$09,$81,$03,$26
        .byte $05,$86,$94,$BD,$64,$77,$6A,$88,$19,$26,$13,$6C,$88,$18,$A6,$88
        .byte $18,$81,$04,$24,$0A,$E6,$A6,$E7,$02,$C6,$04,$E7,$88,$19,$39,$6F
        .byte $84,$7C,$0E,$2F,$39,$10,$8E,$63,$6E,$A6,$88,$21,$81,$07,$24,$04
        .byte $A6,$A6,$27,$0D,$A6,$88,$45,$26,$0B,$A6,$88,$17,$2B,$03,$6C,$88
        .byte $17,$1C,$FE,$39,$A1,$88,$47,$26,$35,$A7,$88,$47,$81,$03,$27,$04
        .byte $81,$07,$26,$2D,$A6,$88,$17,$27,$E8,$81,$08,$24,$24,$5F,$A6,$88
        .byte $45,$81,$03,$27,$02,$C6,$80,$E7,$03,$86,$07,$A7,$88,$1B,$86,$0B
        .byte $A7,$88,$1E,$86,$00,$A7,$88,$1D,$6F,$88,$17,$1A,$01,$39,$A7,$88
        .byte $47,$6F,$88,$17,$20,$BB

; By item code +$21: 0 = no double tap attack with this item
double_tap_item_tbl:
        .byte $FF,$FF,$FF,$00,$FF,$00,$00,$FF ; 636E  by code: nothing, knife, kind 7 yes; 3, 5, 6 = heavy items no; 4 = dynamite yes; 7 yes

; 6809 code 6376-6547, not run: final_spawn (code5/bank1_move.asm), state1a_walk_to_edge (code2/bank1_move.asm), state1b_jump_down
; (code2/bank1_move.asm), b1_sound_play (code4/bank1_move.asm), clamp_y_mission_x0f (code0/bank1_move.asm), b1_stub_64aa, clamp_y_final
; (code0/bank1_move.asm), clamp_bottom_mission1 (code0/bank1_move.asm), demo_input_read (code5/bank1_move.asm), demo_input_write
        .byte $34,$36,$B6,$0B,$22,$81,$03,$24,$5C,$96,$36,$81,$03,$26,$56,$96
        .byte $38,$81,$01,$26,$50,$B6,$09,$EF,$81,$04,$24,$49,$8E,$04,$5E,$5F
        .byte $A6,$84,$2B,$39,$86,$C1,$A7,$84,$86,$1A,$A7,$88,$1B,$CC,$1B,$B0
        .byte $ED,$04,$CC,$00,$88,$ED,$06,$CC,$01,$60,$ED,$08,$86,$03,$A7,$01
        .byte $86,$80,$A7,$03,$86,$40,$A7,$88,$1F,$CC,$00,$00,$ED,$88,$41,$ED
        .byte $88,$13,$ED,$88,$15,$7C,$0B,$22,$7C,$09,$EF,$20,$08,$30,$88,$55
        .byte $5C,$C1,$09,$25,$BB,$35,$B6,$A6,$88,$1B,$2B,$1B,$8A,$80,$A7,$88
        .byte $1B,$A6,$84,$84,$F0,$8A,$01,$A7,$84,$86,$10,$A7,$0E,$86,$C0,$A7
        .byte $0D,$6F,$88,$19,$6F,$88,$18,$BD,$FB,$58,$BD,$FC,$1E,$EC,$04,$10
        .byte $83,$1B,$80,$24,$05,$86,$1B,$A7,$88,$1B,$39,$A6,$88,$1B,$2B,$23
        .byte $8A,$80,$A7,$88,$1B,$A6,$84,$84,$F0,$8A,$02,$A7,$84,$CC,$FE,$00
        .byte $ED,$0F,$CC,$04,$00,$ED,$88,$11,$CC,$00,$80,$ED,$0D,$6F,$88,$19
        .byte $6F,$88,$18,$BD,$FB,$58,$86,$97,$AB,$88,$18,$A7,$02,$6C,$88,$19
        .byte $A6,$88,$19,$81,$10,$25,$0B,$6F,$88,$19,$A6,$88,$18,$26,$03,$6C
        .byte $88,$18,$EC,$08,$10,$83,$01,$00,$24,$16,$CC,$01,$00,$ED,$08,$86
        .byte $04,$A7,$88,$1B,$DC,$3C,$C3,$01,$10,$10,$A3,$04,$24,$02,$ED,$04
        .byte $39,$D6,$26,$26,$07,$F6,$38,$04,$C4,$04,$27,$03,$B7,$38,$0E,$39
        .byte $DC,$3C,$10,$83,$0F,$00,$25,$1B,$10,$83,$10,$00,$24,$15,$DC,$3F
        .byte $10,$83,$01,$6C,$25,$0D,$EC,$06,$10,$83,$00,$88,$24,$05,$CC,$00
        .byte $88,$ED,$06,$39,$39,$96,$36,$81,$03,$26,$1B,$96,$38,$81,$01,$26
        .byte $15,$EC,$04,$10,$83,$1A,$10,$24,$0D,$EC,$06,$10,$83,$00,$55,$25
        .byte $05,$CC,$00,$55,$ED,$06,$39,$32,$7E,$96,$36,$81,$01,$26,$29,$DC
        .byte $3C,$10,$83,$06,$E0,$25,$21,$DC,$3F,$10,$83,$02,$B5,$25,$19,$EC
        .byte $06,$E3,$08,$ED,$E4,$DC,$3F,$C3,$00,$04,$10,$A3,$E4,$25,$09,$DC
        .byte $3F,$C3,$00,$04,$A3,$08,$ED,$06,$32,$62,$39,$10,$8E,$70,$00,$8C
        .byte $03,$A2,$27,$04,$10,$8E,$78,$00,$E6,$88,$5D,$A6,$88,$33,$58,$49
        .byte $31,$AB,$A6,$A4,$A7,$88,$5A,$A6,$21,$A7,$88,$5C,$6C,$88,$5D,$39
        .byte $10,$8E,$70,$00,$8C,$03,$A2,$27,$04,$10,$8E,$78,$00,$E6,$88,$5D
        .byte $A6,$88,$33,$58,$49,$31,$AB,$A6,$88,$5B,$A7,$A0,$A6,$88,$5C,$A7
        .byte $A4,$39

; $6548-$6FFF: stale code and data of an older build, never executed.
        .byte $48,$20,$F6,$8E,$19,$5A,$E6,$A0,$C1,$FF,$27,$04,$ED,$81,$20,$F6 ; 6548
        .byte $BD,$65,$8D,$7F,$0E,$63,$86,$9F,$BD,$5F,$FF,$35,$B6,$70,$70,$90 ; 6558
        .byte $90,$30,$B6,$09,$F2,$2B,$5B,$B6,$0E,$63,$2B,$56,$BD,$65,$CB,$24 ; 6568
        .byte $0D,$B6,$0E,$63,$8A,$80,$B7,$0E,$63,$86,$1F,$BD,$5F,$FF,$B6,$0E ; 6578
        .byte $5F,$10,$26,$00,$3D,$B6,$0E,$5E,$1F,$89,$44,$44,$44,$44,$84,$0F ; 6588
        .byte $B7,$0E,$61,$C4,$0F,$F7,$0E,$62,$B6,$0E,$61,$8E,$66,$52,$48,$30 ; 6598
        .byte $86,$86,$00,$E6,$80,$FD,$19,$22,$E6,$80,$FD,$19,$62,$B6,$0E,$62 ; 65A8
        .byte $48,$8E,$66,$52,$30,$86,$86,$00,$E6,$80,$FD,$19,$24,$E6,$80,$FD ; 65B8
        .byte $19,$64,$39,$96,$51,$84,$01,$27,$36,$7C,$0E,$5F,$96,$55,$10,$8E ; 65C8
        .byte $66,$44,$E6,$A6,$F1,$0E,$5F,$24,$1E,$7F,$0E,$5F,$B6,$0E,$5E,$8B ; 65D8
        .byte $99,$19,$B7,$0E,$5E,$81,$99,$26,$0E,$86,$59,$B7,$0E,$5E,$B6,$0E ; 65E8
        .byte $5D,$8B,$99,$19,$B7,$0E,$5D,$FC,$0E,$5D,$26,$03,$1A,$01,$39,$1C ; 65F8
        .byte $FE,$39,$34,$10,$B6,$03,$EA,$81,$09,$25,$02,$86,$09,$8E,$66,$52 ; 6608
        .byte $48,$30,$86,$86,$00,$E6,$80,$FD,$1F,$08,$E6,$80,$FD,$1F,$48,$B6 ; 6618
        .byte $04,$48,$81,$09,$25,$02,$86,$09,$8E,$66,$52,$48,$30,$86,$86,$00 ; 6628
        .byte $E6,$80,$FD,$1F,$30,$E6,$80,$FD,$1F,$70,$35,$90,$A0,$90,$78,$60 ; 6638
        .byte $63,$64,$65,$66,$FF,$6C,$6D,$6E,$6F,$FF,$70,$7A,$71,$7B,$72,$7C ; 6648
        .byte $73,$7D,$74,$7E,$75,$7F,$76,$80,$77,$81,$78,$82,$79,$83,$B6,$03 ; 6658
        .byte $C1,$97,$00,$86,$C0,$97,$03,$CC,$1F,$4A,$DD,$01,$BD,$66,$89,$B6 ; 6668
        .byte $04,$1F,$97,$00,$86,$00,$97,$03,$CC,$1F,$72,$DD,$01,$BD,$66,$89 ; 6678
        .byte $39,$34,$50,$32,$7E,$96,$00,$BD,$66,$BA,$E7,$E4,$DE,$01,$86,$05 ; 6688
        .byte $A7,$61,$96,$03,$6D,$E4,$27,$0E,$C6,$61,$ED,$C1,$6A,$61,$6A,$E4 ; 6698
        .byte $26,$F8,$6D,$61,$27,$08,$C6,$60,$ED,$C1,$6A,$61,$26,$FA,$32,$62 ; 66A8
        .byte $35,$D0,$5F,$4D,$27,$0D,$5C,$C1,$05,$25,$04,$C6,$05,$20,$04,$80 ; 66B8
        .byte $0A,$2A,$F3,$39,$34,$02,$10,$AE,$88,$2D,$A6,$A8,$1F,$27,$08,$A0 ; 66C8
        .byte $E4,$24,$01,$4F,$A7,$A8,$1F,$BD,$66,$66,$35,$82,$D6,$26,$26,$07 ; 66D8
        .byte $F6,$38,$04,$C4,$04,$27,$03,$B7,$38,$0E,$39,$34,$40,$10,$AE,$88 ; 66E8
        .byte $35,$A6,$A8,$16,$2B,$32,$A6,$88,$34,$2A,$2D,$E6,$A8,$17,$C1,$09 ; 66F8
        .byte $26,$03,$BD,$75,$5F,$85,$02,$27,$1F,$32,$7E,$6F,$E4,$A6,$A8,$17 ; 6708
        .byte $81,$07,$27,$12,$81,$0E,$27,$0E,$81,$05,$27,$0A,$A6,$A8,$34,$85 ; 6718
        .byte $08,$26,$03,$7E,$67,$F6,$32,$62,$35,$C0,$34,$40,$A6,$88,$1B,$84 ; 6728
        .byte $3F,$81,$01,$26,$07,$A6,$88,$22,$81,$08,$27,$EC,$A6,$88,$34,$2A ; 6738
        .byte $E7,$EE,$88,$35,$E6,$C8,$16,$2B,$DF,$E6,$C8,$17,$C1,$09,$26,$03 ; 6748
        .byte $BD,$75,$5F,$85,$02,$26,$54,$A6,$88,$43,$85,$40,$26,$1D,$85,$10 ; 6758
        .byte $27,$C6,$10,$8E,$68,$83,$A6,$C8,$17,$A6,$A6,$81,$16,$26,$B9,$86 ; 6768
        .byte $07,$A7,$88,$1B,$86,$09,$A7,$88,$1E,$20,$AD,$A6,$88,$21,$26,$A8 ; 6778
        .byte $A6,$88,$1B,$84,$3F,$81,$0D,$27,$9F,$81,$16,$27,$9B,$10,$AE,$88 ; 6788
        .byte $35,$A6,$A8,$17,$CE,$68,$83,$A6,$C6,$81,$FF,$27,$8B,$A7,$88,$1B ; 6798
        .byte $10,$AF,$88,$41,$7E,$68,$81,$32,$62,$35,$C0,$32,$7E,$A6,$88,$1B ; 67A8
        .byte $84,$3F,$81,$07,$26,$08,$A6,$02,$84,$7F,$81,$52,$27,$E9,$6F,$E4 ; 67B8
        .byte $10,$AE,$88,$35,$A6,$A8,$17,$81,$07,$27,$DC,$81,$0E,$27,$D8,$81 ; 67C8
        .byte $05,$27,$D4,$E6,$A8,$34,$C5,$01,$27,$CD,$C5,$04,$27,$10,$A6,$01 ; 67D8
        .byte $4C,$46,$46,$46,$46,$A8,$A8,$34,$84,$60,$10,$26,$00,$89,$A6,$A8 ; 67E8
        .byte $34,$84,$93,$A7,$A8,$34,$EC,$24,$A3,$04,$2A,$04,$86,$80,$A7,$E4 ; 67F8
        .byte $6F,$61,$A6,$03,$A8,$E4,$27,$02,$6C,$61,$A6,$0F,$A8,$E4,$26,$06 ; 6808
        .byte $A6,$61,$88,$01,$A7,$61,$86,$01,$A7,$88,$1B,$A6,$61,$A7,$88,$22 ; 6818
        .byte $A6,$88,$1F,$A0,$88,$20,$24,$01,$4F,$A7,$88,$1F,$CE,$68,$92,$E6 ; 6828
        .byte $A8,$17,$C4,$3F,$A6,$01,$81,$02,$25,$1A,$A6,$C5,$81,$FF,$27,$14 ; 6838
        .byte $34,$34,$E6,$A8,$34,$8E,$03,$A2,$C5,$20,$27,$03,$30,$88,$5E,$BD ; 6848
        .byte $F9,$46,$35,$34,$C1,$06,$26,$1F,$86,$11,$A7,$A8,$1B,$A6,$A8,$16 ; 6858
        .byte $2A,$15,$EE,$A8,$1F,$CC,$00,$00,$A7,$88,$16,$ED,$A8,$1F,$ED,$C8 ; 6868
        .byte $41,$A7,$C8,$21,$7A,$0E,$37,$32,$62,$35,$C0,$16,$FF,$FF,$16,$16 ; 6878
        .byte $0D,$0D,$0D,$FF,$FF,$FF,$FF,$FF,$FF,$0D,$0B,$FF,$FF,$0B,$0B,$11 ; 6888
        .byte $0E,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$0B,$FF,$FF,$FF,$A6,$88,$34,$2A ; 6898
        .byte $28,$10,$AE,$88,$35,$A6,$A8,$17,$84,$7F,$81,$0F,$26,$1B,$86,$01 ; 68A8
        .byte $A7,$88,$1B,$86,$01,$A7,$88,$22,$A6,$88,$1F,$A0,$88,$20,$24,$01 ; 68B8
        .byte $4F,$A7,$88,$1F,$86,$02,$A7,$A8,$31,$39,$32,$7C,$B6,$0E,$2D,$26 ; 68C8
        .byte $6B,$A6,$84,$84,$C0,$81,$C0,$26,$63,$EC,$06,$E3,$08,$ED,$E4,$DC ; 68D8
        .byte $3F,$C3,$01,$80,$10,$A3,$E4,$25,$16,$EC,$E4,$C3,$00,$40,$81,$FF ; 68E8
        .byte $27,$16,$10,$93,$3F,$25,$11,$A6,$84,$8A,$40,$A7,$84,$20,$3D,$A6 ; 68F8
        .byte $88,$15,$85,$40,$26,$36,$20,$34,$6F,$84,$6D,$88,$17,$2A,$08,$B6 ; 6908
        .byte $09,$F2,$8A,$80,$B7,$09,$F2,$7A,$09,$EF,$A6,$88,$45,$27,$03,$7A ; 6918
        .byte $0A,$B5,$A6,$88,$21,$27,$15,$10,$AE,$88,$41,$6F,$A4,$6F,$A8,$16 ; 6928
        .byte $6F,$A8,$1F,$6F,$A8,$20,$6F,$88,$21,$6F,$88,$42,$32,$64,$39,$A6 ; 6938
        .byte $88,$21,$81,$01,$26,$09,$B6,$0E,$37,$81,$01,$24,$6C,$25,$0B,$81 ; 6948
        .byte $04,$26,$66,$B6,$0E,$38,$81,$01,$24,$5F,$A6,$88,$1B,$84,$3F,$81 ; 6958
        .byte $00,$27,$0F,$81,$10,$26,$52,$A6,$88,$4B,$81,$04,$27,$04,$81,$06 ; 6968
        .byte $26,$47,$B6,$0E,$49,$81,$08,$24,$40,$B6,$0E,$48,$81,$E0,$24,$39 ; 6978
        .byte $81,$30,$25,$36,$BD,$FC,$00,$26,$30,$10,$8E,$69,$D8,$A6,$88,$1B ; 6988
        .byte $84,$3F,$81,$07,$27,$07,$86,$07,$A7,$88,$1B,$20,$0F,$A6,$88,$1E ; 6998
        .byte $E6,$01,$C1,$22,$25,$02,$C0,$17,$A1,$A5,$27,$0D,$A6,$01,$81,$22 ; 69A8
        .byte $25,$02,$80,$17,$A6,$A6,$A7,$88,$1E,$39,$A6,$88,$4B,$81,$04,$27 ; 69B8
        .byte $04,$81,$06,$26,$0A,$86,$11,$A7,$88,$1B,$86,$03,$A7,$88,$4E,$39 ; 69C8
        .byte $0C,$0C,$FF,$0D,$FF,$FF,$FF,$FF,$03,$02,$FF,$03,$02,$69,$ED,$69 ; 69D8
        .byte $F9,$6A,$01,$6A,$15,$01,$D4,$00,$20,$03,$C8,$01,$D8,$04,$F0,$03 ; 69E8
        .byte $80,$07,$1E,$05,$10,$08,$A0,$07,$1E,$0A,$09,$08,$00,$0C,$10,$0A ; 69F8
        .byte $10,$0F,$29,$0C,$10,$11,$22,$0F,$30,$14,$30,$11,$26,$1A,$00,$15 ; 6A08
        .byte $10,$1B,$F0,$15,$10,$B6,$09,$F2,$10,$2B,$00,$9A,$EC,$04,$C3,$00 ; 6A18
        .byte $40,$10,$93,$3C,$25,$35,$96,$36,$10,$8E,$69,$E5,$48,$10,$AE,$A6 ; 6A28
        .byte $96,$38,$48,$48,$31,$A6,$A6,$04,$81,$FF,$27,$1F,$DC,$3C,$10,$A3 ; 6A38
        .byte $04,$24,$11,$EC,$A4,$10,$A3,$04,$25,$11,$DC,$3C,$C3,$01,$20,$10 ; 6A48
        .byte $A3,$04,$24,$62,$EC,$22,$10,$A3,$04,$25,$5B,$A6,$88,$16,$2A,$0F ; 6A58
        .byte $10,$AE,$88,$1F,$A6,$A4,$2A,$07,$A6,$A8,$21,$27,$02,$20,$47,$A6 ; 6A68
        .byte $88,$1B,$84,$3F,$E6,$88,$17,$C1,$05,$27,$0A,$C1,$06,$26,$0E,$81 ; 6A78
        .byte $03,$27,$33,$26,$08,$81,$04,$27,$2D,$81,$10,$27,$29,$CC,$00,$00 ; 6A88
        .byte $A7,$84,$ED,$88,$1F,$A7,$88,$16,$A6,$88,$17,$81,$07,$24,$17,$10 ; 6A98
        .byte $8E,$73,$4D,$A6,$A6,$81,$FF,$27,$0D,$10,$8E,$73,$54,$10,$AE,$A6 ; 6AA8
        .byte $6D,$A4,$27,$02,$6A,$A4,$39,$34,$40,$32,$7D,$96,$38,$27,$5A,$A6 ; 6AB8
        .byte $01,$81,$02,$26,$54,$A6,$88,$15,$85,$40,$26,$4D,$A6,$88,$1B,$84 ; 6AC8
        .byte $3F,$81,$00,$26,$44,$FE,$0E,$4B,$A6,$C8,$1B,$84,$3F,$81,$05,$27 ; 6AD8
        .byte $38,$81,$01,$27,$34,$81,$04,$27,$30,$B6,$0E,$49,$81,$08,$24,$29 ; 6AE8
        .byte $B6,$0E,$48,$81,$39,$25,$22,$BD,$4D,$B3,$1F,$89,$84,$07,$10,$8E ; 6AF8
        .byte $6B,$25,$A6,$A6,$2B,$13,$86,$07,$A7,$88,$1B,$86,$04,$A7,$88,$1E ; 6B08
        .byte $B6,$0E,$4A,$46,$46,$84,$80,$A7,$03,$32,$63,$35,$C0,$00,$00,$00 ; 6B18
        .byte $00,$00,$00,$00,$00,$32,$7F,$B6,$09,$F2,$2A,$37,$B6,$0E,$2D,$26 ; 6B28
        .byte $32,$8E,$04,$5E,$6F,$E4,$A6,$84,$84,$C0,$81,$80,$26,$0D,$6F,$84 ; 6B38
        .byte $7A,$09,$EF,$A6,$88,$45,$27,$03,$7A,$0A,$B5,$A6,$88,$21,$27,$08 ; 6B48
        .byte $BD,$6B,$6E,$86,$01,$A7,$A8,$1B,$C6,$55,$3A,$6C,$E4,$A6,$E4,$81 ; 6B58
        .byte $09,$25,$D3,$32,$61,$39,$34,$16,$10,$AE,$88,$41,$CC,$00,$00,$ED ; 6B68
        .byte $88,$41,$A7,$88,$40,$ED,$A8,$1F,$A7,$A8,$16,$6F,$88,$21,$86,$02 ; 6B78
        .byte $A7,$A8,$1B,$A6,$03,$A7,$23,$A6,$A8,$34,$84,$93,$A7,$A8,$34,$A6 ; 6B88
        .byte $01,$81,$02,$24,$0F,$C6,$44,$4D,$27,$02,$C6,$24,$AA,$A8,$34,$A7 ; 6B98
        .byte $A8,$34,$20,$35,$A6,$A8,$34,$8A,$08,$A7,$A8,$34,$A6,$A8,$17,$84 ; 6BA8
        .byte $1F,$81,$05,$27,$15,$81,$06,$26,$20,$7C,$0E,$37,$B6,$0E,$37,$81 ; 6BB8
        .byte $02,$25,$16,$7A,$0E,$37,$6F,$A4,$20,$0F,$7C,$0E,$38,$B6,$0E,$38 ; 6BC8
        .byte $81,$02,$25,$05,$7A,$0E,$38,$6F,$A4,$35,$96,$32,$7D,$6F,$88,$37 ; 6BD8
        .byte $B6,$0E,$4A,$85,$02,$26,$15,$10,$BE,$0E,$4B,$A6,$A8,$31,$84,$18 ; 6BE8
        .byte $26,$07,$B6,$0E,$49,$81,$08,$25,$03,$6C,$88,$37,$A6,$88,$38,$84 ; 6BF8
        .byte $0F,$81,$03,$27,$0C,$5F,$B6,$0E,$4A,$85,$01,$27,$02,$CA,$80,$E7 ; 6C08
        .byte $03,$32,$63,$39,$34,$7E,$10,$8E,$6C,$40,$A6,$01,$81,$22,$25,$02 ; 6C18
        .byte $80,$17,$A6,$A6,$26,$10,$10,$BE,$0E,$4B,$A6,$88,$1B,$84,$3F,$81 ; 6C28
        .byte $12,$27,$03,$BD,$6C,$4D,$35,$FE,$00,$00,$FF,$00,$FF,$FF,$FF,$FF ; 6C38
        .byte $00,$00,$FF,$00,$00,$34,$20,$32,$7C,$86,$02,$A7,$E4,$EC,$28,$A3 ; 6C48
        .byte $08,$10,$27,$00,$B8,$2A,$15,$ED,$61,$CC,$00,$00,$A3,$61,$10,$83 ; 6C58
        .byte $00,$60,$10,$25,$00,$A7,$86,$03,$A7,$E4,$20,$08,$10,$83,$00,$38 ; 6C68
        .byte $10,$25,$00,$99,$B6,$0B,$4D,$84,$0F,$10,$27,$00,$90,$A6,$88,$21 ; 6C78
        .byte $27,$17,$A6,$01,$81,$02,$10,$25,$00,$83,$A6,$88,$21,$81,$03,$25 ; 6C88
        .byte $08,$81,$04,$27,$04,$81,$07,$26,$74,$A6,$88,$32,$84,$BF,$A7,$88 ; 6C98
        .byte $32,$5F,$B6,$0B,$4A,$81,$01,$27,$2E,$81,$02,$26,$1C,$EC,$08,$10 ; 6CA8
        .byte $83,$01,$10,$25,$22,$10,$83,$01,$60,$24,$1C,$10,$8E,$0D,$FB,$EC ; 6CB8
        .byte $A1,$ED,$04,$EC,$A1,$ED,$06,$25,$44,$81,$03,$27,$0A,$E6,$88,$32 ; 6CC8
        .byte $CA,$40,$E7,$88,$32,$C6,$80,$E7,$61,$C4,$0F,$1F,$98,$4C,$A7,$62 ; 6CD8
        .byte $10,$8E,$0E,$0B,$A6,$A5,$A1,$62,$24,$23,$6C,$A5,$A6,$61,$A7,$88 ; 6CE8
        .byte $38,$A6,$E4,$A7,$88,$37,$86,$12,$A7,$88,$1B,$A6,$88,$31,$8A,$10 ; 6CF8
        .byte $5D,$26,$02,$8A,$08,$A7,$88,$31,$EC,$64,$ED,$88,$2D,$32,$64,$35 ; 6D08
        .byte $A0,$96,$36,$D6,$37,$10,$83,$02,$01,$26,$3F,$DC,$3C,$10,$83,$11 ; 6D18
        .byte $00,$25,$37,$DC,$3F,$10,$83,$01,$20,$24,$2F,$B6,$03,$D3,$BA,$04 ; 6D28
        .byte $31,$84,$08,$26,$25,$10,$8E,$6C,$40,$A6,$01,$81,$22,$25,$02,$80 ; 6D38
        .byte $17,$A6,$A6,$26,$15,$A6,$88,$38,$84,$0F,$81,$0F,$27,$0C,$A6,$88 ; 6D48
        .byte $31,$85,$08,$27,$05,$86,$0F,$A7,$88,$38,$39,$34,$40,$96,$36,$81 ; 6D58
        .byte $01,$26,$65,$DC,$3C,$10,$83,$06,$18,$25,$5D,$CC,$06,$00,$10,$A3 ; 6D68
        .byte $04,$25,$55,$6F,$84,$6F,$88,$13,$6F,$88,$15,$7A,$09,$EF,$A6,$88 ; 6D78
        .byte $45,$27,$03,$7A,$0A,$B5,$A6,$88,$17,$2A,$08,$B6,$09,$F2,$8A,$80 ; 6D88
        .byte $B7,$09,$F2,$A6,$88,$21,$27,$30,$10,$AE,$88,$41,$CC,$00,$00,$A7 ; 6D98
        .byte $A4,$A7,$88,$21,$ED,$88,$41,$ED,$A8,$1F,$A7,$A8,$16,$A6,$A8,$17 ; 6DA8
        .byte $81,$07,$24,$14,$CE,$73,$4D,$A6,$C6,$81,$FF,$27,$0B,$CE,$73,$54 ; 6DB8
        .byte $EE,$C6,$6D,$C4,$27,$02,$6A,$C4,$35,$C0,$34,$20,$FC,$0E,$5D,$10 ; 6DC8
        .byte $26,$00,$7C,$A6,$88,$1B,$84,$7F,$81,$01,$27,$73,$81,$00,$26,$13 ; 6DD8
        .byte $A6,$88,$37,$81,$02,$25,$53,$86,$01,$A7,$88,$1B,$86,$01,$A7,$88 ; 6DE8
        .byte $22,$20,$5C,$E6,$88,$15,$C5,$40,$26,$55,$84,$F7,$A7,$88,$4C,$A6 ; 6DF8
        .byte $88,$1B,$84,$3F,$81,$06,$27,$0C,$81,$08,$27,$08,$81,$09,$27,$04 ; 6E08
        .byte $86,$0A,$26,$26,$10,$AE,$88,$2D,$A6,$A8,$16,$84,$F9,$A7,$A8,$16 ; 6E18
        .byte $A6,$21,$81,$02,$24,$0F,$86,$01,$A7,$A8,$1B,$86,$08,$A7,$A8,$22 ; 6E28
        .byte $6F,$A8,$1F,$20,$05,$86,$00,$A7,$A8,$1B,$86,$01,$A7,$88,$1B,$86 ; 6E38
        .byte $08,$A7,$88,$22,$6F,$88,$1F,$A6,$88,$16,$84,$F9,$A7,$88,$16,$35 ; 6E48
        .byte $A0,$34,$40,$0D,$37,$27,$6B,$DC,$3F,$10,$83,$01,$70,$25,$61,$EC ; 6E58
        .byte $08,$E3,$06,$C3,$00,$10,$10,$93,$3F,$24,$55,$6F,$84,$6F,$88,$13 ; 6E68
        .byte $6F,$88,$15,$7A,$09,$EF,$A6,$88,$45,$27,$03,$7A,$0A,$B5,$A6,$88 ; 6E78
        .byte $17,$2A,$08,$B6,$09,$F2,$8A,$80,$B7,$09,$F2,$A6,$88,$21,$27,$30 ; 6E88
        .byte $10,$AE,$88,$41,$CC,$00,$00,$A7,$A4,$A7,$88,$21,$A7,$A8,$16,$ED ; 6E98
        .byte $88,$41,$ED,$A8,$1F,$A6,$A8,$17,$81,$07,$24,$14,$CE,$73,$4D,$A6 ; 6EA8
        .byte $C6,$81,$FF,$27,$0B,$CE,$73,$54,$EE,$C6,$6D,$C4,$27,$02,$6A,$C4 ; 6EB8
        .byte $35,$C0,$CC,$11,$20,$10,$A3,$04,$24,$F6,$7E,$6E,$73,$A6,$88,$3A ; 6EC8
        .byte $81,$40,$24,$27,$1F,$89,$3D,$34,$06,$A6,$88,$3B,$1F,$89,$3D,$E3 ; 6ED8
        .byte $E4,$34,$02,$10,$8E,$00,$81,$96,$80,$C6,$02,$3D,$31,$AB,$35,$02 ; 6EE8
        .byte $A7,$A0,$B6,$09,$F0,$A7,$A4,$0C,$80,$35,$86,$34,$02,$10,$8E,$00 ; 6EF8
        .byte $94,$96,$93,$C6,$02,$3D,$31,$AB,$35,$02,$A7,$A0,$B6,$09,$F0,$A7 ; 6F08
        .byte $A4,$0C,$93,$39,$A6,$88,$3C,$81,$40,$24,$27,$1F,$89,$3D,$34,$06 ; 6F18
        .byte $A6,$88,$3D,$1F,$89,$3D,$E3,$E4,$34,$02,$10,$8E,$00,$A7,$96,$A6 ; 6F28
        .byte $C6,$02,$3D,$31,$AB,$35,$02,$A7,$A0,$B6,$09,$F0,$A7,$A4,$0C,$A6 ; 6F38
        .byte $35,$86,$34,$02,$10,$8E,$00,$BA,$96,$B9,$C6,$02,$3D,$31,$AB,$35 ; 6F48
        .byte $02,$A7,$A0,$B6,$09,$F0,$A7,$A4,$0C,$B9,$39,$A6,$88,$3A,$A1,$88 ; 6F58
        .byte $3C,$27,$08,$10,$25,$FF,$66,$10,$24,$FF,$A9,$A6,$88,$3B,$A1,$88 ; 6F68
        .byte $3D,$10,$25,$FF,$58,$10,$24,$FF,$9B,$10,$8E,$00,$81,$96,$80,$5F ; 6F78
        .byte $BD,$6F,$AC,$10,$8E,$00,$94,$96,$93,$5F,$BD,$6F,$AC,$10,$8E,$00 ; 6F88
        .byte $A7,$96,$A6,$C6,$01,$BD,$6F,$AC,$10,$8E,$00,$BA,$96,$B9,$C6,$01 ; 6F98
        .byte $BD,$6F,$AC,$39,$34,$70,$4D,$27,$60,$97,$00,$D7,$05,$10,$9F,$01 ; 6FA8
        .byte $9E,$01,$31,$02,$0F,$03,$0F,$04,$96,$03,$4C,$91,$00,$24,$46,$0C ; 6FB8
        .byte $03,$A6,$A1,$A1,$81,$25,$2E,$26,$3A,$A6,$3F,$97,$0F,$BD,$71,$F5 ; 6FC8
        .byte $DE,$0E,$E6,$C8,$3B,$0D,$05,$27,$03,$E6,$C8,$3D,$A6,$1F,$97,$0F ; 6FD8
        .byte $BD,$71,$F5,$DE,$0E,$0D,$05,$27,$07,$E1,$C8,$3D,$24,$15,$25,$05 ; 6FE8
        .byte $E1,$C8,$3B,$24,$0E,$EC,$1E,$34 ; 6FF8

; Live data, not stale: attract mode input of player 1, pairs of buttons (format of +$5A, b0:445E) and extra frames.
; demo_input_read reaches the first 256 pairs; the recording goes on to about $727D.
demo_input_p1:
        .byte $00,$00,$08,$0A,$28,$18,$08,$63,$0A,$0C,$12,$04,$02,$02,$04,$01 ; 7000
        .byte $14,$04,$04,$03,$14,$02,$04,$02,$14,$01,$04,$03,$14,$03,$04,$01 ; 7010
        .byte $14,$04,$04,$03,$14,$03,$04,$02,$14,$04,$04,$00,$00,$03,$10,$03 ; 7020
        .byte $00,$03,$10,$04,$00,$03,$10,$03,$00,$03,$10,$04,$00,$03,$10,$04 ; 7030
        .byte $00,$02,$10,$01,$00,$01,$10,$02,$00,$01,$10,$01,$00,$06,$08,$1F ; 7040
        .byte $09,$0C,$08,$13,$48,$02,$68,$12,$08,$02,$48,$01,$08,$00,$48,$01 ; 7050
        .byte $08,$01,$48,$02,$08,$01,$48,$01,$08,$00,$48,$01,$08,$00,$00,$00 ; 7060
        .byte $40,$00,$00,$2B,$04,$0A,$05,$05,$04,$00,$14,$02,$00,$03,$10,$04 ; 7070
        .byte $00,$02,$10,$02,$00,$01,$10,$04,$00,$01,$10,$01,$00,$02,$10,$02 ; 7080
        .byte $00,$02,$10,$02,$00,$01,$10,$01,$00,$02,$10,$02,$00,$02,$10,$02 ; 7090
        .byte $00,$01,$10,$02,$00,$02,$10,$01,$00,$02,$10,$02,$00,$03,$10,$01 ; 70A0
        .byte $00,$07,$01,$06,$09,$00,$18,$02,$08,$02,$18,$01,$08,$02,$18,$01 ; 70B0
        .byte $08,$03,$18,$01,$08,$02,$18,$03,$08,$04,$10,$02,$00,$02,$10,$02 ; 70C0
        .byte $00,$01,$10,$02,$00,$02,$10,$02,$00,$02,$10,$02,$00,$02,$10,$02 ; 70D0
        .byte $00,$01,$10,$02,$00,$03,$10,$02,$00,$02,$10,$03,$00,$1D,$30,$2A ; 70E0
        .byte $20,$00,$00,$0B,$08,$07,$0A,$25,$08,$01,$00,$00,$01,$0D,$21,$03 ; 70F0
        .byte $68,$12,$60,$09,$40,$01,$00,$15,$30,$2C,$20,$00,$00,$2F,$04,$09 ; 7100
        .byte $00,$01,$30,$19,$20,$06,$00,$09,$08,$06,$00,$18,$20,$07,$00,$06 ; 7110
        .byte $20,$00,$30,$1D,$20,$02,$00,$03,$04,$03,$14,$01,$10,$00,$00,$02 ; 7120
        .byte $10,$03,$00,$03,$10,$04,$00,$03,$10,$04,$00,$04,$10,$03,$00,$03 ; 7130
        .byte $10,$03,$00,$01,$10,$03,$00,$0C,$08,$17,$00,$03,$04,$06,$10,$04 ; 7140
        .byte $00,$04,$10,$03,$00,$02,$10,$04,$00,$02,$10,$03,$00,$04,$10,$02 ; 7150
        .byte $00,$03,$10,$04,$00,$02,$10,$03,$00,$03,$10,$03,$00,$02,$10,$03 ; 7160
        .byte $00,$01,$10,$04,$00,$01,$10,$03,$00,$02,$10,$03,$00,$02,$10,$03 ; 7170
        .byte $00,$03,$10,$03,$00,$01,$10,$03,$00,$02,$10,$03,$00,$03,$10,$02 ; 7180
        .byte $00,$03,$10,$03,$00,$03,$10,$03,$00,$02,$10,$03,$00,$02,$10,$02 ; 7190
        .byte $00,$02,$10,$03,$00,$06,$20,$04,$08,$08,$28,$03,$08,$02,$28,$04 ; 71A0
        .byte $08,$02,$28,$03,$08,$03,$28,$04,$08,$0F,$0A,$4B,$08,$23,$09,$0A ; 71B0
        .byte $08,$81,$28,$09,$68,$20,$08,$01,$00,$03,$04,$05,$14,$00,$10,$02 ; 71C0
        .byte $00,$03,$10,$01,$18,$01,$08,$08,$18,$01,$08,$0E,$28,$05,$2A,$03 ; 71D0
        .byte $6A,$23,$42,$01,$02,$08,$06,$01,$14,$03,$04,$04,$14,$03,$04,$02 ; 71E0
        .byte $00,$00,$10,$04,$00,$01,$10,$03,$00,$04,$10,$03,$00,$04,$10,$03 ; 71F0
        .byte $00,$02,$40,$17,$48,$00,$08,$02,$48,$06,$40,$0A,$00,$02,$04,$08 ; 7200
        .byte $44,$02,$00,$01,$40,$02,$00,$01,$40,$02,$00,$01,$40,$04,$00,$04 ; 7210
        .byte $08,$10,$09,$12,$28,$07,$68,$1F,$08,$10,$29,$07,$28,$00,$68,$0A ; 7220
        .byte $69,$00,$61,$00,$01,$1C,$09,$00,$08,$00,$28,$04,$68,$0E,$48,$00 ; 7230
        .byte $08,$02,$48,$01,$08,$02,$48,$01,$08,$02,$48,$01,$08,$02,$48,$02 ; 7240
        .byte $08,$01,$48,$02,$08,$01,$48,$01,$40,$00,$00,$01,$40,$02,$00,$01 ; 7250
        .byte $40,$02,$00,$00,$40,$02,$00,$01,$40,$01,$00,$02,$40,$01,$00,$01 ; 7260
        .byte $40,$01,$00,$00,$40,$02,$00,$01,$40,$01,$00,$00,$00,$00,$00,$00 ; 7270
        .res 1408,$00                    ; 7280

; Same for player 2; the recording goes on to $7AA0.
demo_input_p2:
        .byte $00,$04,$01,$0A,$09,$04,$08,$33,$18,$08,$08,$03,$18,$04,$08,$01 ; 7800
        .byte $18,$02,$08,$05,$10,$08,$00,$1F,$20,$06,$00,$23,$08,$57,$0A,$06 ; 7810
        .byte $48,$02,$08,$00,$48,$01,$40,$00,$00,$00,$40,$02,$00,$00,$40,$01 ; 7820
        .byte $00,$01,$40,$01,$00,$01,$40,$01,$00,$01,$40,$00,$00,$01,$40,$01 ; 7830
        .byte $00,$00,$40,$02,$00,$01,$40,$02,$00,$01,$40,$01,$00,$02,$40,$01 ; 7840
        .byte $00,$03,$04,$1F,$06,$0A,$04,$07,$44,$01,$04,$03,$44,$02,$04,$01 ; 7850
        .byte $44,$02,$40,$00,$00,$01,$40,$02,$00,$00,$40,$01,$00,$01,$40,$01 ; 7860
        .byte $00,$01,$40,$01,$00,$00,$40,$02,$00,$00,$40,$01,$00,$03,$01,$04 ; 7870
        .byte $09,$03,$49,$00,$48,$00,$08,$02,$48,$01,$08,$00,$48,$02,$08,$01 ; 7880
        .byte $48,$01,$08,$02,$48,$00,$40,$02,$00,$01,$40,$02,$00,$01,$40,$02 ; 7890
        .byte $00,$01,$40,$02,$00,$00,$40,$01,$00,$01,$40,$01,$00,$03,$40,$01 ; 78A0
        .byte $00,$00,$40,$01,$00,$01,$40,$01,$00,$01,$40,$00,$49,$02,$09,$02 ; 78B0
        .byte $01,$09,$41,$01,$01,$02,$41,$01,$01,$01,$09,$00,$49,$02,$09,$01 ; 78C0
        .byte $41,$02,$01,$19,$09,$03,$08,$00,$48,$03,$08,$01,$48,$02,$40,$01 ; 78D0
        .byte $00,$01,$40,$02,$00,$02,$40,$01,$00,$02,$44,$00,$04,$03,$44,$03 ; 78E0
        .byte $04,$01,$44,$02,$04,$02,$44,$02,$04,$00,$44,$03,$00,$05,$40,$01 ; 78F0
        .byte $00,$01,$40,$02,$00,$01,$40,$02,$00,$01,$40,$01,$00,$01,$40,$01 ; 7900
        .byte $00,$02,$40,$02,$00,$01,$40,$01,$00,$05,$08,$03,$48,$03,$08,$02 ; 7910
        .byte $48,$01,$00,$01,$40,$02,$00,$01,$40,$01,$00,$01,$40,$01,$00,$01 ; 7920
        .byte $40,$01,$00,$01,$40,$02,$00,$45,$08,$02,$48,$01,$00,$01,$40,$01 ; 7930
        .byte $00,$02,$40,$02,$00,$01,$40,$01,$00,$00,$08,$14,$00,$03,$04,$01 ; 7940
        .byte $44,$01,$04,$06,$44,$01,$04,$01,$44,$00,$40,$00,$00,$02,$40,$02 ; 7950
        .byte $00,$02,$40,$00,$00,$01,$40,$02,$00,$02,$08,$0A,$48,$02,$08,$03 ; 7960
        .byte $48,$01,$08,$02,$48,$02,$08,$02,$48,$03,$08,$00,$00,$00,$40,$02 ; 7970
        .byte $00,$00,$40,$02,$00,$01,$40,$01,$00,$02,$40,$04,$00,$02,$40,$02 ; 7980
        .byte $00,$03,$40,$02,$00,$03,$40,$03,$00,$02,$40,$02,$00,$02,$40,$02 ; 7990
        .byte $00,$01,$40,$02,$00,$02,$40,$01,$00,$01,$08,$33,$48,$03,$08,$01 ; 79A0
        .byte $48,$00,$40,$01,$00,$02,$40,$00,$00,$02,$40,$01,$00,$02,$40,$02 ; 79B0
        .byte $00,$03,$40,$03,$00,$04,$40,$02,$00,$03,$40,$03,$00,$03,$40,$03 ; 79C0
        .byte $00,$02,$40,$04,$00,$03,$40,$03,$00,$03,$40,$01,$00,$01,$40,$03 ; 79D0
        .byte $00,$03,$40,$03,$00,$0B,$40,$03,$00,$12,$08,$43,$00,$02,$04,$9C ; 79E0
        .byte $00,$18,$08,$37,$28,$06,$68,$06,$48,$27,$08,$18,$00,$00,$02,$0E ; 79F0
        .byte $42,$00,$40,$01,$48,$02,$08,$0A,$00,$56,$08,$00,$09,$1E,$08,$71 ; 7A00
        .byte $18,$03,$08,$04,$18,$03,$08,$03,$18,$01,$08,$02,$10,$02,$00,$01 ; 7A10
        .byte $10,$03,$00,$05,$10,$04,$00,$02,$10,$03,$00,$01,$10,$03,$00,$07 ; 7A20
        .byte $10,$02,$00,$02,$10,$04,$00,$02,$10,$03,$00,$02,$10,$01,$00,$02 ; 7A30
        .byte $10,$03,$00,$03,$10,$01,$00,$04,$08,$01,$0A,$1C,$08,$04,$09,$05 ; 7A40
        .byte $08,$0A,$00,$02,$10,$02,$00,$02,$10,$02,$00,$03,$10,$01,$00,$02 ; 7A50
        .byte $10,$02,$00,$01,$10,$05,$00,$01,$10,$01,$00,$02,$10,$03,$00,$03 ; 7A60
        .byte $10,$02,$00,$01,$10,$02,$00,$00,$10,$04,$00,$01,$10,$02,$00,$02 ; 7A70
        .byte $10,$03,$00,$02,$10,$01,$00,$13,$02,$06,$06,$00,$04,$13,$14,$02 ; 7A80
        .byte $04,$06,$00,$11,$08,$35,$09,$0A,$08,$02,$0A,$03,$2A,$03,$6A,$02 ; 7A90
        .byte $4A,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7AA0
        .res 1360,$00                    ; 7AB0
