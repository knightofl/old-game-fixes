; Bank 5 of the arcade ROM ($4000-$7FFF), HuCard banks 26-27. The game reads tables and data here at their old addresses; words are high byte first.
; The 6809 code between them is never run. It stays because some routines of the original read behind the end of a table.

        .segment "ARC5"

; 6809 code 4000-40E6, not run: v_enemy_attack_set, v_enemy_attack_choose, v_enemy_attack_execute, v_enemy_attack_plan, v_chance_roll, v_walk_animate,
; v_players_place_start, v_player_leave_screen, v_player_respawn_place, v_stage_items_update, v_item_lift, v_item_loop_anim, v_item_static,
; v_item_static_4027, v_item_wall_break, v_item_trap, v_item_door, v_item_lift_door, v_item_ambusher, v_b5_nop_55a8, v_player_grab_from_behind,
; v_item_static_403f, v_item_static_4042, v_text_print, v_hud_draw, v_text_put_char, v_hud_draw_marks, v_clock_init, v_clock_update, v_print_number,
; v_hud_draw_lives, v_hud_draw_energy, v_player_item_contact, v_enemy_item_contact, v_trap_choose, v_enemy_remove_far, v_enemy_try_ladder,
; v_enemy_throw_item, v_item_static_4072, v_item_static_4075, v_player_finish_stunned, v_rank_assign_both, v_rank_assign_both_407e,
; v_item_remove_offscreen, v_rank_assign_p1, v_rank_assign_p2, v_type2_try_shot, v_enemies_leave, v_enemy_face_target, v_sign_draw, v_rank_add_p1,
; v_rank_add_p2, v_rank_add_nearer, v_rank_sort_all, v_enemy_mode_f_check, v_sign_update, v_b5_unused_rts, v_object_bullet_contact, v_item_static_40ae,
; v_b5_unused_rts_40b1, v_items_remove_behind, v_enemy_remove_mission1, v_player_time_over, v_enemy_remove_mission2, v_enemy_type2_counter,
; v_attack_prepare, v_attack_wait, v_spawn_item8, v_item8_update, v_damage_partner, v_type2_attack_shoot, v_type2_attack_3, v_type2_attack_2,
; v_type2_attack_0, v_type2_attack_1, v_enemy_attack_2c, v_enemy_attack_43
        .byte $7E,$41,$00,$7E,$42,$57,$7E,$4D,$D9,$7E,$51,$0F,$7E,$52,$17,$7E
        .byte $52,$77,$7E,$53,$21,$7E,$53,$91,$7E,$53,$D6,$7E,$58,$29,$7E,$5C
        .byte $9C,$7E,$5D,$A6,$7E,$5D,$DC,$7E,$5D,$DC,$7E,$5D,$DD,$7E,$5E,$27
        .byte $7E,$5E,$71,$7E,$5E,$B4,$7E,$5F,$3B,$7E,$55,$A8,$7E,$55,$A9,$7E
        .byte $5D,$DC,$7E,$5D,$DC,$7E,$5F,$FF,$7E,$60,$84,$7E,$60,$6B,$7E,$60
        .byte $94,$7E,$65,$1B,$7E,$65,$68,$7E,$64,$47,$7E,$66,$08,$7E,$66,$64
        .byte $7E,$67,$30,$7E,$66,$F1,$7E,$57,$09,$7E,$68,$D0,$7E,$6C,$1A,$7E
        .byte $69,$45,$7E,$5D,$DC,$7E,$5D,$DC,$7E,$56,$A5,$7E,$71,$03,$7E,$71
        .byte $03,$7E,$6A,$1B,$7E,$70,$11,$7E,$70,$8A,$7E,$6A,$BD,$7E,$6B,$2B
        .byte $7E,$6B,$E1,$7E,$72,$5A,$7E,$6E,$D3,$7E,$6F,$1A,$7E,$6F,$61,$7E
        .byte $6F,$7F,$7E,$6D,$17,$7E,$72,$03,$7E,$72,$9A,$7E,$68,$A2,$7E,$5D
        .byte $DC,$7E,$72,$9A,$7E,$72,$9B,$7E,$6D,$61,$7E,$6D,$D0,$7E,$6E,$57
        .byte $7E,$43,$C3,$7E,$73,$5C,$7E,$75,$37,$7E,$75,$5D,$7E,$75,$9A,$7E
        .byte $66,$CA,$7E,$77,$55,$7E,$76,$72,$7E,$76,$2D,$7E,$75,$A7,$7E,$75
        .byte $EA,$7E,$76,$B0,$7E,$76,$FC

        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 40E7  unused
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 40F7

; 6809 code 4100-4120, not run: enemy_attack_set (code2/enemy_attack.asm)
        .byte $A6,$01,$81,$22,$25,$02,$80,$17,$80,$02,$48,$10,$8E,$41,$21,$10
        .byte $AE,$A6,$96,$36,$48,$48,$48,$31,$A6,$BD,$4D,$B3,$84,$07,$A6,$A6
        .byte $39

; By enemy type - 2 ($22 = 9, $23 = 10): 4 missions x 8 random columns -> table set. Types $22 and $23 use the tables of 8 and 9.
attack_set_tbl:
        .dbyt attack_set_type2           ; 4121  type 2
        .dbyt attack_set_type3           ; 4123  type 3
        .dbyt attack_set_type4           ; 4125  type 4
        .dbyt attack_set_type5           ; 4127  type 5
        .dbyt attack_set_type6           ; 4129  type 6
        .dbyt attack_set_type7           ; 412B  type 7
        .dbyt attack_set_type8           ; 412D  type 8
        .dbyt attack_set_type9           ; 412F  type 9
        .dbyt attack_set_type10          ; 4131  type $0A
        .dbyt attack_set_type8           ; 4133  type $22
        .dbyt attack_set_type9           ; 4135  type $23

; 4 missions x 8 random columns
attack_set_type2:
        .byte $00,$00,$00,$00,$00,$00,$00,$00 ; 4137
        .byte $01,$01,$01,$01,$01,$01,$01,$01 ; 413F
        .byte $02,$02,$02,$02,$02,$02,$02,$02 ; 4147
        .byte $02,$02,$02,$02,$02,$02,$02,$02 ; 414F
attack_set_type3:
        .byte $00,$00,$00,$00,$00,$00,$00,$00 ; 4157
        .byte $01,$01,$01,$01,$01,$01,$01,$01 ; 415F
        .byte $02,$02,$02,$02,$02,$02,$02,$02 ; 4167
        .byte $02,$02,$02,$02,$02,$02,$02,$02 ; 416F
attack_set_type4:
        .byte $00,$00,$00,$00,$00,$00,$00,$00 ; 4177
        .byte $01,$01,$01,$01,$01,$01,$01,$01 ; 417F
        .byte $02,$02,$02,$02,$02,$02,$02,$02 ; 4187
        .byte $02,$02,$02,$02,$02,$02,$02,$02 ; 418F
attack_set_type5:
        .byte $00,$00,$00,$00,$00,$00,$00,$00 ; 4197
        .byte $01,$01,$01,$01,$01,$01,$01,$01 ; 419F
        .byte $02,$02,$02,$02,$02,$02,$02,$02 ; 41A7
        .byte $02,$02,$02,$02,$02,$02,$02,$02 ; 41AF
attack_set_type6:
        .byte $00,$00,$00,$00,$00,$00,$00,$00 ; 41B7
        .byte $01,$01,$01,$01,$01,$01,$01,$01 ; 41BF
        .byte $02,$02,$02,$02,$02,$02,$02,$02 ; 41C7
        .byte $02,$02,$02,$02,$02,$02,$02,$02 ; 41CF
attack_set_type7:
        .byte $00,$00,$00,$00,$00,$00,$00,$00 ; 41D7
        .byte $01,$01,$01,$01,$01,$01,$01,$01 ; 41DF
        .byte $02,$02,$02,$02,$02,$02,$02,$02 ; 41E7
        .byte $02,$02,$02,$02,$02,$02,$02,$02 ; 41EF
attack_set_type8:
        .byte $00,$00,$00,$00,$00,$00,$00,$00 ; 41F7
        .byte $01,$01,$01,$01,$01,$01,$01,$01 ; 41FF
        .byte $02,$02,$02,$02,$02,$02,$02,$02 ; 4207
        .byte $02,$02,$02,$02,$02,$02,$02,$02 ; 420F
attack_set_type9:
        .byte $00,$00,$00,$00,$00,$00,$00,$00 ; 4217
        .byte $01,$01,$01,$01,$01,$01,$01,$01 ; 421F
        .byte $02,$02,$02,$02,$02,$02,$02,$02 ; 4227
        .byte $02,$02,$02,$02,$02,$02,$02,$02 ; 422F
attack_set_type10:
        .byte $00,$00,$00,$00,$00,$00,$00,$00 ; 4237
        .byte $01,$01,$01,$01,$01,$01,$01,$01 ; 423F
        .byte $02,$02,$02,$02,$02,$02,$02,$02 ; 4247
        .byte $02,$02,$02,$02,$02,$02,$02,$02 ; 424F

; 6809 code 4257-42BE, not run: enemy_attack_choose (code2/enemy_attack.asm), attack_adapt_to_weapon (code2/enemy_attack.asm)
        .byte $34,$40,$32,$7D,$E6,$01,$C1,$22,$25,$02,$C0,$17,$C0,$02,$10,$8E
        .byte $44,$F7,$58,$10,$AE,$A5,$48,$10,$AE,$A6,$10,$9F,$00,$10,$BE,$0E
        .byte $4B,$E6,$A8,$1B,$C4,$3F,$CE,$44,$E2,$A6,$C5,$26,$07,$BD,$FC,$00
        .byte $27,$02,$86,$10,$A7,$61,$BD,$4D,$B3,$84,$07,$AA,$61,$10,$9E,$00
        .byte $E6,$A6,$E7,$88,$1C,$BD,$43,$8E,$BD,$42,$B1,$BD,$43,$C3,$A6,$88
        .byte $13,$8A,$20,$A7,$88,$13,$32,$63,$35,$C0,$A6,$88,$21,$27,$08,$10
        .byte $8E,$42,$BF,$4A,$48,$6E,$B6,$39

; by item code 1-7. Codes come from the item kind through the table at $9E78
attack_weapon_tbl:
        .dbyt $42CD                      ; 42BF  attack_weapon_keep  1 knife
        .dbyt $42CE                      ; 42C1  attack_weapon_light  2 bat
        .dbyt $436B                      ; 42C3  attack_weapon_heavy  3 barrel
        .dbyt $42CD                      ; 42C5  attack_weapon_keep  4 dynamite
        .dbyt $436B                      ; 42C7  attack_weapon_heavy  5 crate
        .dbyt $436B                      ; 42C9  attack_weapon_heavy  6 boulder
        .dbyt $42CE                      ; 42CB  attack_weapon_light  7 whip

; 6809 code 42CD-432C, not run: attack_weapon_keep (code2/enemy_attack.asm), attack_weapon_light (code2/enemy_attack.asm)
        .byte $39,$10,$8E,$43,$51,$A6,$01,$81,$22,$25,$02,$80,$17,$48,$E6,$A6
        .byte $E1,$88,$1C,$26,$06,$4C,$A6,$A6,$A7,$88,$1C,$A6,$01,$81,$03,$26
        .byte $0C,$A6,$88,$1C,$81,$0A,$26,$05,$86,$03,$A7,$88,$1C,$10,$8E,$43
        .byte $2D,$5F,$A6,$01,$81,$22,$25,$02,$80,$17,$80,$02,$27,$21,$81,$01
        .byte $27,$08,$81,$06,$25,$19,$80,$05,$1F,$89,$86,$06,$3D,$31,$AB,$A6
        .byte $A0,$81,$FF,$27,$0A,$A1,$88,$1C,$26,$F5,$A6,$22,$A7,$88,$1C,$39

; One row per type 3, 8, 9, $0A, $22, $23: up to two moves and $FF, then their replacements and $FF. The new move is the swing of the type (table $A908).
attack_replace_rows:
        .byte $00,$0F,$FF,$04,$04,$FF    ; 432D  type 3: moves 0, $0F -> 4
        .byte $00,$04,$FF,$02,$02,$FF    ; 4333  type 8: 0, 4 -> 2 (swing)
        .byte $00,$FF,$FF,$01,$FF,$FF    ; 4339  type 9: 0 -> 1 (swing)
        .byte $00,$FF,$FF,$01,$FF,$FF    ; 433F  type $0A: 0 -> 1 (whip)
        .byte $00,$FF,$FF,$02,$FF,$FF    ; 4345  type $22: 0 -> 2
        .byte $00,$FF,$FF,$01,$FF,$FF    ; 434B  type $23: 0 -> 1

; By enemy type 0-$0C: move, replacement. $FF = no rule for this type.
attack_replace_one:
        .byte $FF,$00                    ; 4351
        .byte $FF,$00                    ; 4353
        .byte $FF,$00                    ; 4355
        .byte $0B,$00                    ; 4357  type 3: $0B (grab from behind) -> 0
        .byte $FF,$00                    ; 4359
        .byte $FF,$00                    ; 435B
        .byte $FF,$00                    ; 435D
        .byte $FF,$00                    ; 435F
        .byte $05,$00                    ; 4361  type 8: 5 (grab from behind) -> 0
        .byte $04,$00                    ; 4363  type 9: 4 (grab from behind) -> 0
        .byte $FF,$00                    ; 4365
        .byte $05,$00                    ; 4367  type $22: as 8
        .byte $04,$00                    ; 4369  type $23: as 9

; 6809 code 436B-4382, not run: attack_weapon_heavy (code2/enemy_attack.asm)
        .byte $A6,$01,$81,$22,$25,$02,$80,$17,$80,$02,$10,$8E,$43,$83,$A6,$A6
        .byte $81,$FF,$27,$03,$A7,$88,$1C,$39

; By enemy type - 2: move $0C of type 3, 3 of types 4, 5, 9 and $23, 4 of types 6 and 7 are all attack_hurl_item in the table $A908.
attack_heavy_move:
        .byte $FF,$0C,$03,$03,$04,$04,$FF,$03,$FF,$FF,$03 ; 4383

; 6809 code 438E-43BE, not run: attack_drop_if_unreachable (code2/enemy_attack.asm)
        .byte $A6,$88,$21,$26,$2B,$A6,$01,$81,$04,$25,$25,$81,$08,$24,$21,$10
        .byte $BE,$0E,$4B,$EC,$08,$10,$A3,$28,$26,$11,$A6,$A8,$1B,$84,$3F,$81
        .byte $04,$24,$08,$10,$8E,$43,$BF,$A6,$A6,$27,$05,$86,$00,$A7,$88,$1C
        .byte $39

; by state of the target 0-3; $FF = fall back to move 0
attack_reach_state:
        .byte $00,$FF,$00,$00            ; 43BF  state 1 = falls: $FF, so move 0

; 6809 code 43C3-44DF, not run: enemy_type2_counter (code2/enemy_attack.asm), enemy_kick_behind_unused, player_close_behind
        .byte $A6,$01,$81,$02,$26,$57,$A6,$88,$15,$85,$40,$26,$50,$A6,$88,$1B
        .byte $84,$3F,$81,$00,$26,$47,$10,$BE,$0E,$4B,$A6,$A8,$1B,$84,$3F,$81
        .byte $07,$26,$3A,$A6,$A8,$1E,$81,$08,$26,$33,$A6,$88,$15,$85,$40,$26
        .byte $2C,$BD,$4D,$B3,$84,$03,$27,$25,$A6,$88,$1B,$84,$3F,$81,$07,$26
        .byte $07,$A6,$88,$1E,$81,$03,$27,$15,$86,$07,$A7,$88,$1B,$86,$03,$A7
        .byte $88,$1E,$BD,$FC,$00,$27,$06,$A6,$03,$8A,$80,$A7,$03,$39,$A6,$88
        .byte $1B,$84,$3F,$81,$00,$26,$2D,$A6,$88,$15,$85,$40,$26,$26,$A6,$01
        .byte $81,$03,$27,$04,$81,$0A,$26,$1C,$86,$00,$BD,$44,$8B,$24,$15,$96
        .byte $51,$84,$0E,$26,$0F,$86,$04,$A7,$88,$1E,$86,$00,$A7,$88,$1D,$86
        .byte $07,$A7,$88,$1B,$39,$A6,$88,$1B,$84,$3F,$81,$00,$26,$29,$A6,$88
        .byte $15,$85,$40,$26,$22,$A6,$01,$81,$03,$26,$1C,$86,$01,$BD,$44,$8B
        .byte $24,$E2,$96,$51,$84,$0E,$26,$0F,$86,$13,$A7,$88,$1E,$86,$00,$A7
        .byte $88,$1D,$86,$07,$A7,$88,$1B,$39,$32,$7E,$A7,$61,$10,$8E,$44,$E0
        .byte $6F,$E4,$B6,$03,$A2,$2A,$0B,$A6,$88,$13,$84,$01,$E6,$03,$E1,$A6
        .byte $27,$12,$6C,$E4,$B6,$04,$00,$2A,$2F,$A6,$88,$14,$84,$01,$E6,$03
        .byte $E1,$A6,$26,$24,$31,$88,$3A,$A6,$E4,$48,$31,$A6,$A6,$21,$81,$04
        .byte $24,$16,$6D,$61,$26,$08,$A6,$A4,$81,$20,$24,$0C,$25,$06,$A6,$A4
        .byte $81,$14,$24,$04,$1A,$01,$20,$02,$1C,$FE,$32,$62,$39

; Facing that turns the back to a player: index 0 = player on the right, 1 = on the left
behind_facing_tbl:
        .byte $80,$00                    ; 44E0

; By state of the target (0-$14): offset of the row in the move tables. $00 = row 0 or 1 by the way it looks, $20 = holds somebody (6, 8),
; $30 = holds from behind (9) or is held ($0A), $40 = stunned (3).
attack_row_by_state:
        .byte $00,$00,$00,$40,$00,$00,$20,$00 ; 44E2
        .byte $20,$30,$30,$00,$00,$00,$00,$00 ; 44EA
        .byte $00,$00,$00,$00,$00        ; 44F2

; Move tables by enemy type - 2 -> three sets (mission 0, 1, 2 and 3) -> 5 rows of 16 bytes -> move number. The column is random, 0-7; the other 8 bytes
; of a row are never read. Rows: 0 target looks at the enemy, 1 looks away, 2 holds somebody, 3 holds from behind or is held, 4 stunned.
; The numbers are the attacks of the table at $A908.
attack_move_tbl:
        .dbyt attack_moves_type2         ; 44F7  type 2
        .dbyt attack_moves_type3         ; 44F9  type 3
        .dbyt attack_moves_type4         ; 44FB  type 4
        .dbyt attack_moves_type5         ; 44FD  type 5
        .dbyt attack_moves_type6         ; 44FF  type 6
        .dbyt attack_moves_type7         ; 4501  type 7
        .dbyt attack_moves_type8         ; 4503  type 8
        .dbyt attack_moves_type9         ; 4505  type 9
        .dbyt attack_moves_type10        ; 4507  type $0A
        .dbyt attack_moves_type8         ; 4509  type $22
        .dbyt attack_moves_type9         ; 450B  type $23

; Type 2: 0 pictures $21-$24, 1 the same backwards, 2 turns round and strikes. (3 is the counter b5:43C3, 4 the shot b5:6ABD.)
attack_moves_type2:
        .dbyt attack_moves_t2_s0         ; 450D
        .dbyt attack_moves_t2_s1         ; 450F
        .dbyt attack_moves_t2_s2         ; 4511

; rows: target idle, idle and turned away, state 6 or 8, state 9 or 10, state 3 (see b5:44E2)
attack_moves_t2_s0:
        .byte $00,$00,$00,$01,$01,$01,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 4513  target idle, looks at the enemy; mission 0
        .byte $00,$00,$00,$01,$01,$01,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 4523  target idle, looks away
        .byte $00,$00,$00,$00,$00,$00,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 4533  target holds somebody in front of it
        .byte $01,$01,$01,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4543  target holds from behind or is held
        .byte $00,$00,$01,$01,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4553  target stunned
attack_moves_t2_s1:
        .byte $01,$00,$00,$01,$01,$00,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 4563  target idle, looks at the enemy; mission 1
        .byte $01,$00,$00,$01,$01,$01,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 4573  target idle, looks away
        .byte $00,$00,$00,$01,$01,$00,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 4583  target holds somebody in front of it
        .byte $01,$01,$01,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4593  target holds from behind or is held
        .byte $00,$00,$01,$01,$01,$00,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 45A3  target stunned
attack_moves_t2_s2:
        .byte $01,$00,$00,$01,$01,$00,$00,$02,$00,$00,$00,$00,$00,$00,$00,$00 ; 45B3  target idle, looks at the enemy; missions 2 and 3
        .byte $00,$02,$02,$02,$02,$02,$02,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 45C3  target idle, looks away
        .byte $00,$00,$01,$01,$00,$00,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 45D3  target holds somebody in front of it
        .byte $01,$01,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 45E3  target holds from behind or is held
        .byte $00,$00,$01,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 45F3  target stunned

; Type 3: 0 punch, 1 blow, 2 jump, 3 jump kick, 4 kick, 8 low kick, $A grab from the front, $B grab from behind, $F finishing blow, $13 jump that turns.
attack_moves_type3:
        .dbyt attack_moves_t3_s0         ; 4603
        .dbyt attack_moves_t3_s1         ; 4605
        .dbyt attack_moves_t3_s2         ; 4607
attack_moves_t3_s0:
        .byte $08,$13,$00,$02,$02,$04,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4609  target idle, looks at the enemy; mission 0
        .byte $0B,$0B,$00,$00,$01,$0B,$01,$0F,$00,$00,$00,$00,$00,$00,$00,$00 ; 4619  target idle, looks away
        .byte $13,$04,$13,$04,$13,$04,$13,$04,$00,$00,$00,$00,$00,$00,$00,$00 ; 4629  target holds somebody in front of it
        .byte $13,$04,$13,$04,$13,$04,$13,$04,$00,$00,$00,$00,$00,$00,$00,$00 ; 4639  target holds from behind or is held
        .byte $0F,$13,$0A,$0A,$13,$0A,$13,$0F,$00,$00,$00,$00,$00,$00,$00,$00 ; 4649  target stunned
attack_moves_t3_s1:
        .byte $08,$13,$00,$00,$00,$04,$03,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4659  target idle, looks at the enemy; mission 1
        .byte $0B,$0B,$0B,$0B,$08,$0B,$0B,$08,$00,$00,$00,$00,$00,$00,$00,$00 ; 4669  target idle, looks away
        .byte $0F,$08,$0F,$08,$0F,$08,$0F,$08,$00,$00,$00,$00,$00,$00,$00,$00 ; 4679  target holds somebody in front of it
        .byte $0F,$08,$0F,$08,$0F,$08,$0F,$08,$00,$00,$00,$00,$00,$00,$00,$00 ; 4689  target holds from behind or is held
        .byte $0F,$0F,$0F,$0A,$0A,$13,$13,$13,$00,$00,$00,$00,$00,$00,$00,$00 ; 4699  target stunned
attack_moves_t3_s2:
        .byte $01,$01,$13,$03,$13,$04,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 46A9  target idle, looks at the enemy; missions 2 and 3
        .byte $0B,$0B,$0F,$0F,$08,$0B,$0B,$08,$00,$00,$00,$00,$00,$00,$00,$00 ; 46B9  target idle, looks away
        .byte $00,$01,$00,$01,$00,$01,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 46C9  target holds somebody in front of it
        .byte $00,$01,$00,$01,$00,$01,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 46D9  target holds from behind or is held
        .byte $0F,$0F,$0F,$0F,$13,$13,$0A,$0A,$00,$00,$00,$00,$00,$00,$00,$00 ; 46E9  target stunned

; Type 4: 0 punch, 2 the blow of b5:76FC.
attack_moves_type4:
        .dbyt attack_moves_t4_s0         ; 46F9
        .dbyt attack_moves_t4_s1         ; 46FB
        .dbyt attack_moves_t4_s2         ; 46FD
attack_moves_t4_s0:
        .byte $00,$00,$02,$00,$00,$02,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 46FF  target idle, looks at the enemy; mission 0
        .byte $00,$00,$02,$00,$00,$02,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 470F  target idle, looks away
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 471F  target holds somebody in front of it
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 472F  target holds from behind or is held
        .byte $00,$00,$00,$00,$00,$00,$02,$02,$00,$00,$00,$00,$00,$00,$00,$00 ; 473F  target stunned
attack_moves_t4_s1:
        .byte $00,$00,$02,$00,$00,$02,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 474F  target idle, looks at the enemy; mission 1
        .byte $00,$00,$02,$00,$00,$02,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 475F  target idle, looks away
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 476F  target holds somebody in front of it
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 477F  target holds from behind or is held
        .byte $00,$00,$00,$00,$00,$00,$02,$02,$00,$00,$00,$00,$00,$00,$00,$00 ; 478F  target stunned
attack_moves_t4_s2:
        .byte $00,$00,$02,$00,$00,$02,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 479F  target idle, looks at the enemy; missions 2 and 3
        .byte $00,$00,$02,$00,$00,$02,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 47AF  target idle, looks away
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 47BF  target holds somebody in front of it
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 47CF  target holds from behind or is held
        .byte $00,$00,$00,$00,$00,$00,$02,$02,$00,$00,$00,$00,$00,$00,$00,$00 ; 47DF  target stunned

; Type 5: 0 punch, 1 seize and throw, 2 the blow of b5:76FC.
attack_moves_type5:
        .dbyt attack_moves_t5_s0         ; 47EF
        .dbyt attack_moves_t5_s1         ; 47F1
        .dbyt attack_moves_t5_s2         ; 47F3
attack_moves_t5_s0:
        .byte $00,$01,$02,$00,$01,$02,$00,$02,$00,$00,$00,$00,$00,$00,$00,$00 ; 47F5  target idle, looks at the enemy; mission 0
        .byte $00,$01,$02,$00,$01,$02,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 4805  target idle, looks away
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4815  target holds somebody in front of it
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4825  target holds from behind or is held
        .byte $00,$00,$01,$01,$00,$00,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 4835  target stunned
attack_moves_t5_s1:
        .byte $00,$01,$02,$00,$01,$02,$00,$02,$00,$00,$00,$00,$00,$00,$00,$00 ; 4845  target idle, looks at the enemy; mission 1
        .byte $00,$01,$02,$00,$01,$02,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 4855  target idle, looks away
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4865  target holds somebody in front of it
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4875  target holds from behind or is held
        .byte $00,$00,$01,$01,$00,$00,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 4885  target stunned
attack_moves_t5_s2:
        .byte $00,$01,$02,$00,$01,$02,$00,$02,$00,$00,$00,$00,$00,$00,$00,$00 ; 4895  target idle, looks at the enemy; missions 2 and 3
        .byte $00,$01,$02,$00,$01,$02,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 48A5  target idle, looks away
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 48B5  target holds somebody in front of it
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 48C5  target holds from behind or is held
        .byte $00,$00,$01,$01,$00,$00,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 48D5  target stunned

; Type 6: 0 punch, 1 seize and throw, 2 the blow of b5:76FC, 3 kick.
attack_moves_type6:
        .dbyt attack_moves_t6_s0         ; 48E5
        .dbyt attack_moves_t6_s1         ; 48E7
        .dbyt attack_moves_t6_s2         ; 48E9
attack_moves_t6_s0:
        .byte $00,$00,$02,$03,$00,$00,$02,$03,$00,$00,$00,$00,$00,$00,$00,$00 ; 48EB  target idle, looks at the enemy; mission 0
        .byte $00,$00,$02,$03,$00,$00,$02,$03,$00,$00,$00,$00,$00,$00,$00,$00 ; 48FB  target idle, looks away
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 490B  target holds somebody in front of it
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 491B  target holds from behind or is held
        .byte $00,$00,$01,$01,$00,$00,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 492B  target stunned
attack_moves_t6_s1:
        .byte $00,$00,$02,$03,$00,$00,$02,$03,$00,$00,$00,$00,$00,$00,$00,$00 ; 493B  target idle, looks at the enemy; mission 1
        .byte $00,$00,$02,$03,$00,$00,$02,$03,$00,$00,$00,$00,$00,$00,$00,$00 ; 494B  target idle, looks away
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 495B  target holds somebody in front of it
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 496B  target holds from behind or is held
        .byte $00,$00,$01,$01,$00,$00,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 497B  target stunned
attack_moves_t6_s2:
        .byte $00,$00,$02,$03,$00,$00,$02,$03,$00,$00,$00,$00,$00,$00,$00,$00 ; 498B  target idle, looks at the enemy; missions 2 and 3
        .byte $00,$00,$02,$03,$00,$00,$02,$03,$00,$00,$00,$00,$00,$00,$00,$00 ; 499B  target idle, looks away
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 49AB  target holds somebody in front of it
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 49BB  target holds from behind or is held
        .byte $00,$00,$01,$01,$00,$00,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 49CB  target stunned

; Type 7: as type 6.
attack_moves_type7:
        .dbyt attack_moves_t7_s0         ; 49DB
        .dbyt attack_moves_t7_s1         ; 49DD
        .dbyt attack_moves_t7_s2         ; 49DF
attack_moves_t7_s0:
        .byte $00,$01,$02,$03,$00,$01,$02,$03,$00,$00,$00,$00,$00,$00,$00,$00 ; 49E1  target idle, looks at the enemy; mission 0
        .byte $00,$01,$02,$03,$00,$01,$02,$03,$00,$00,$00,$00,$00,$00,$00,$00 ; 49F1  target idle, looks away
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4A01  target holds somebody in front of it
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4A11  target holds from behind or is held
        .byte $00,$00,$01,$01,$00,$00,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 4A21  target stunned
attack_moves_t7_s1:
        .byte $00,$01,$02,$03,$00,$01,$02,$03,$00,$00,$00,$00,$00,$00,$00,$00 ; 4A31  target idle, looks at the enemy; mission 1
        .byte $00,$01,$02,$03,$00,$01,$02,$03,$00,$00,$00,$00,$00,$00,$00,$00 ; 4A41  target idle, looks away
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4A51  target holds somebody in front of it
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4A61  target holds from behind or is held
        .byte $00,$00,$01,$01,$00,$00,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 4A71  target stunned
attack_moves_t7_s2:
        .byte $00,$01,$02,$03,$00,$01,$02,$03,$00,$00,$00,$00,$00,$00,$00,$00 ; 4A81  target idle, looks at the enemy; missions 2 and 3
        .byte $00,$01,$02,$03,$00,$01,$02,$03,$00,$00,$00,$00,$00,$00,$00,$00 ; 4A91  target idle, looks away
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4AA1  target holds somebody in front of it
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4AB1  target holds from behind or is held
        .byte $00,$00,$01,$01,$00,$00,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 4AC1  target stunned

; Types 8 and $22: 0 punch, 1 jump kick, 4 the kick of b5:76B0, 5 grab from behind.
attack_moves_type8:
        .dbyt attack_moves_t8_s0         ; 4AD1
        .dbyt attack_moves_t8_s1         ; 4AD3
        .dbyt attack_moves_t8_s2         ; 4AD5
attack_moves_t8_s0:
        .byte $01,$00,$00,$00,$00,$00,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 4AD7  target idle, looks at the enemy; mission 0
        .byte $05,$05,$05,$05,$05,$05,$05,$05,$00,$00,$00,$00,$00,$00,$00,$00 ; 4AE7  target idle, looks away
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4AF7  target holds somebody in front of it
        .byte $04,$04,$04,$04,$04,$04,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4B07  target holds from behind or is held
        .byte $04,$04,$04,$04,$04,$04,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4B17  target stunned
attack_moves_t8_s1:
        .byte $01,$00,$00,$00,$00,$00,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 4B27  target idle, looks at the enemy; mission 1
        .byte $05,$05,$05,$05,$05,$05,$05,$05,$00,$00,$00,$00,$00,$00,$00,$00 ; 4B37  target idle, looks away
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4B47  target holds somebody in front of it
        .byte $04,$04,$04,$04,$04,$04,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4B57  target holds from behind or is held
        .byte $04,$04,$04,$04,$04,$04,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4B67  target stunned
attack_moves_t8_s2:
        .byte $01,$00,$00,$00,$01,$00,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 4B77  target idle, looks at the enemy; missions 2 and 3
        .byte $05,$05,$05,$05,$05,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4B87  target idle, looks away
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4B97  target holds somebody in front of it
        .byte $04,$04,$04,$04,$04,$04,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4BA7  target holds from behind or is held
        .byte $04,$04,$04,$04,$04,$04,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4BB7  target stunned

; Types 9 and $23: 0 punch, 4 grab from behind, 5 jump kick.
attack_moves_type9:
        .dbyt attack_moves_t9_s0         ; 4BC7
        .dbyt attack_moves_t9_s1         ; 4BC9
        .dbyt attack_moves_t9_s2         ; 4BCB
attack_moves_t9_s0:
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4BCD  target idle, looks at the enemy; mission 0
        .byte $04,$04,$04,$04,$04,$04,$04,$04,$00,$00,$00,$00,$00,$00,$00,$00 ; 4BDD  target idle, looks away
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4BED  target holds somebody in front of it
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4BFD  target holds from behind or is held
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4C0D  target stunned
attack_moves_t9_s1:
        .byte $00,$00,$00,$00,$00,$00,$00,$05,$00,$00,$00,$00,$00,$00,$00,$00 ; 4C1D  target idle, looks at the enemy; mission 1
        .byte $04,$04,$04,$04,$04,$04,$04,$04,$00,$00,$00,$00,$00,$00,$00,$00 ; 4C2D  target idle, looks away
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4C3D  target holds somebody in front of it
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4C4D  target holds from behind or is held
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4C5D  target stunned
attack_moves_t9_s2:
        .byte $05,$00,$00,$00,$00,$00,$00,$05,$00,$00,$00,$00,$00,$00,$00,$00 ; 4C6D  target idle, looks at the enemy; missions 2 and 3
        .byte $04,$04,$04,$04,$04,$04,$00,$05,$00,$00,$00,$00,$00,$00,$00,$00 ; 4C7D  target idle, looks away
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4C8D  target holds somebody in front of it
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4C9D  target holds from behind or is held
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4CAD  target stunned

; Type $0A: always 0, which becomes the whip (b5:432D) while it has one.
attack_moves_type10:
        .dbyt attack_moves_t10_s0        ; 4CBD
        .dbyt attack_moves_t10_s1        ; 4CBF
        .dbyt attack_moves_t10_s2        ; 4CC1
attack_moves_t10_s0:
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4CC3  target idle, looks at the enemy; mission 0
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4CD3  target idle, looks away
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4CE3  target holds somebody in front of it
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4CF3  target holds from behind or is held
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4D03  target stunned
attack_moves_t10_s1:
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4D13  target idle, looks at the enemy; mission 1
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4D23  target idle, looks away
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4D33  target holds somebody in front of it
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4D43  target holds from behind or is held
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4D53  target stunned
attack_moves_t10_s2:
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4D63  target idle, looks at the enemy; missions 2 and 3
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4D73  target idle, looks away
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4D83  target holds somebody in front of it
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4D93  target holds from behind or is held
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4DA3  target stunned

; 6809 code 4DB3-4EF7, not run: random_b5 (code2/enemy_attack.asm), enemy_attack_execute (code2/enemy_attack.asm), attack_exec_check_depth
; (code2/enemy_attack.asm), attack_exec_drop_plan (code2/enemy_attack.asm), attack_exec_no (code2/enemy_attack.asm)
        .byte $34,$0C,$4F,$1F,$8B,$C6,$04,$0C,$43,$0C,$45,$06,$44,$06,$45,$06
        .byte $46,$25,$06,$96,$45,$99,$43,$97,$45,$5A,$26,$EF,$96,$44,$99,$46
        .byte $97,$46,$99,$45,$35,$8C,$34,$40,$32,$7A,$A6,$88,$13,$84,$20,$10
        .byte $27,$01,$0C,$EC,$06,$10,$83,$00,$60,$25,$10,$EC,$04,$10,$83,$17
        .byte $60,$25,$08,$10,$83,$18,$F0,$10,$25,$00,$F4,$FE,$0E,$4B,$B6,$0E
        .byte $49,$81,$04,$25,$0F,$E6,$C8,$31,$C5,$18,$10,$27,$00,$E1,$81,$08
        .byte $10,$24,$00,$DB,$B6,$0E,$48,$81,$10,$10,$25,$00,$D2,$A6,$C8,$1B
        .byte $84,$3F,$10,$8E,$4E,$F8,$A6,$A6,$10,$2B,$00,$BB,$A7,$E4,$EC,$48
        .byte $A3,$08,$10,$2B,$00,$B9,$ED,$62,$A6,$88,$31,$84,$18,$10,$26,$00
        .byte $A6,$A6,$C8,$31,$84,$18,$27,$36,$6F,$64,$EC,$62,$10,$83,$00,$70
        .byte $10,$24,$00,$9B,$10,$83,$00,$10,$25,$02,$6C,$64,$10,$8E,$4F,$0D
        .byte $A6,$01,$81,$22,$25,$02,$80,$17,$80,$02,$C6,$0C,$3D,$31,$AB,$A6
        .byte $64,$C6,$06,$3D,$31,$AB,$A6,$88,$21,$A6,$A6,$A7,$88,$1C,$E6,$88
        .byte $1C,$10,$8E,$4F,$91,$A6,$01,$81,$22,$25,$02,$80,$17,$80,$02,$48
        .byte $10,$AE,$A6,$6D,$E4,$26,$07,$BD,$FC,$00,$27,$02,$6C,$E4,$E6,$E4
        .byte $58,$10,$AE,$A5,$E6,$88,$3A,$A6,$88,$14,$84,$40,$27,$03,$E6,$88
        .byte $3C,$A6,$88,$1C,$E1,$A6,$24,$37,$A7,$88,$1E,$81,$01,$26,$15,$A6
        .byte $01,$81,$04,$25,$0F,$81,$08,$24,$0B,$86,$0C,$A7,$C8,$1B,$AF,$C8
        .byte $2D,$EF,$88,$2D,$86,$07,$A7,$88,$1B,$A6,$88,$13,$84,$DF,$A7,$88
        .byte $13,$32,$66,$1A,$01,$35,$C0,$A6,$88,$13,$84,$DF,$A7,$88,$13,$32
        .byte $66,$1C,$FE,$35,$C0

; By state of the target 0-$14: row of the reach tables, $FF = leave it alone.
; 0 = free (0, 2, 7, $0D), 2 = stunned, 3 = holds somebody (6, 8, 9), 4 = held ($0A), 5 = states $13, $14, which only enemies have.
attack_state_row:
        .byte $00,$FF,$00,$02,$FF,$FF,$03,$00 ; 4EF8
        .byte $03,$03,$04,$FF,$FF,$00,$FF,$FF ; 4F00
        .byte $FF,$FF,$FF,$05,$05        ; 4F08

; Move against a target on a ladder. 11 enemy types x (height difference below $10, $10 and more) x item code 0-5 -> move.
attack_climber_move:
        .byte $01,$01,$01,$01,$01,$01    ; 4F0D  type 2: less than $10 higher
        .byte $01,$01,$01,$01,$01,$01    ; 4F13  $10 and more higher
        .byte $00,$00,$0E,$0C,$00,$0C    ; 4F19  type 3: less than $10 higher
        .byte $03,$03,$03,$0C,$03,$0C    ; 4F1F  $10 and more higher
        .byte $00,$00,$00,$00,$00,$00    ; 4F25  type 4: less than $10 higher
        .byte $00,$00,$00,$00,$00,$00    ; 4F2B  $10 and more higher
        .byte $00,$00,$00,$00,$00,$00    ; 4F31  type 5: less than $10 higher
        .byte $00,$00,$00,$00,$00,$00    ; 4F37  $10 and more higher
        .byte $00,$00,$00,$00,$00,$00    ; 4F3D  type 6: less than $10 higher
        .byte $00,$00,$00,$00,$00,$00    ; 4F43  $10 and more higher
        .byte $00,$00,$00,$00,$00,$00    ; 4F49  type 7: less than $10 higher
        .byte $00,$00,$00,$00,$00,$00    ; 4F4F  $10 and more higher
        .byte $00,$00,$02,$00,$00,$00    ; 4F55  type 8: less than $10 higher
        .byte $01,$01,$01,$01,$01,$01    ; 4F5B  $10 and more higher
        .byte $00,$00,$01,$03,$00,$03    ; 4F61  type 9: less than $10 higher
        .byte $05,$05,$01,$03,$05,$03    ; 4F67  $10 and more higher
        .byte $00,$00,$01,$02,$00,$02    ; 4F6D  type $0A: less than $10 higher
        .byte $00,$00,$01,$02,$00,$02    ; 4F73  $10 and more higher
        .byte $00,$00,$02,$00,$00,$00    ; 4F79  type $22: less than $10 higher
        .byte $01,$01,$01,$01,$01,$01    ; 4F7F  $10 and more higher
        .byte $00,$00,$01,$03,$00,$03    ; 4F85  type $23: less than $10 higher
        .byte $05,$05,$01,$03,$05,$03    ; 4F8B  $10 and more higher

; By enemy type - 2 -> 6 rows (b5:4EF8, row 1 = target turned away) -> reach across by move number. Every reach is $20.
; Some moves lie behind the end of their row and read the next row, which is $20 as well. In the last two rows of some types they would read pointer
; bytes ($4F-$FD), but row 5 never occurs and row 4 only with a heavy item (types 6 and 7, move 4: reach $50 instead of $20).
enemy_attack_reach_tbl:
        .dbyt attack_reach_type2         ; 4F91  type 2
        .dbyt attack_reach_type3         ; 4F93  type 3
        .dbyt attack_reach_type4         ; 4F95  type 4
        .dbyt attack_reach_type5         ; 4F97  type 5
        .dbyt attack_reach_type6         ; 4F99  type 6
        .dbyt attack_reach_type7         ; 4F9B  type 7
        .dbyt attack_reach_type8         ; 4F9D  type 8
        .dbyt attack_reach_type9         ; 4F9F  type 9
        .dbyt attack_reach_type10        ; 4FA1  type $0A
        .dbyt attack_reach_type8         ; 4FA3  type $22
        .dbyt attack_reach_type9         ; 4FA5  type $23
attack_reach_type2:
        .dbyt attack_reach_t2_r0         ; 4FA7
        .dbyt attack_reach_t2_r1         ; 4FA9
        .dbyt attack_reach_t2_r2         ; 4FAB
        .dbyt attack_reach_t2_r3         ; 4FAD
        .dbyt attack_reach_t2_r4         ; 4FAF
        .dbyt attack_reach_t2_r5         ; 4FB1
attack_reach_t2_r0:
        .byte $20,$20,$20,$20            ; 4FB3
attack_reach_t2_r1:
        .byte $20,$20,$20,$20            ; 4FB7
attack_reach_t2_r2:
        .byte $20,$20,$20,$20            ; 4FBB
attack_reach_t2_r3:
        .byte $20,$20,$20,$20            ; 4FBF
attack_reach_t2_r4:
        .byte $20,$20,$20,$20            ; 4FC3
attack_reach_t2_r5:
        .byte $20,$20,$20,$20            ; 4FC7
attack_reach_type3:
        .dbyt attack_reach_t3_r0         ; 4FCB
        .dbyt attack_reach_t3_r1         ; 4FCD
        .dbyt attack_reach_t3_r2         ; 4FCF
        .dbyt attack_reach_t3_r3         ; 4FD1
        .dbyt attack_reach_t3_r4         ; 4FD3
        .dbyt attack_reach_t3_r5         ; 4FD5
attack_reach_t3_r0:
        .byte $20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20 ; 4FD7
attack_reach_t3_r1:
        .byte $20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20 ; 4FE9
attack_reach_t3_r2:
        .byte $20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20 ; 4FFB
attack_reach_t3_r3:
        .byte $20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20 ; 500D
attack_reach_t3_r4:
        .byte $20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20 ; 501F
attack_reach_t3_r5:
        .byte $20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20 ; 5031
attack_reach_type4:
        .dbyt attack_reach_t4_r0         ; 5043
        .dbyt attack_reach_t4_r1         ; 5045
        .dbyt attack_reach_t4_r2         ; 5047
        .dbyt attack_reach_t4_r3         ; 5049
        .dbyt attack_reach_t4_r4         ; 504B
        .dbyt attack_reach_t4_r5         ; 504D
attack_reach_t4_r0:
        .byte $20,$20                    ; 504F
attack_reach_t4_r1:
        .byte $20,$20                    ; 5051
attack_reach_t4_r2:
        .byte $20,$20                    ; 5053
attack_reach_t4_r3:
        .byte $20,$20                    ; 5055
attack_reach_t4_r4:
        .byte $20,$20                    ; 5057
attack_reach_t4_r5:
        .byte $20,$20                    ; 5059
attack_reach_type5:
        .dbyt attack_reach_t5_r0         ; 505B
        .dbyt attack_reach_t5_r1         ; 505D
        .dbyt attack_reach_t5_r2         ; 505F
        .dbyt attack_reach_t5_r3         ; 5061
        .dbyt attack_reach_t5_r4         ; 5063
        .dbyt attack_reach_t5_r5         ; 5065
attack_reach_t5_r0:
        .byte $20,$20                    ; 5067
attack_reach_t5_r1:
        .byte $20,$20                    ; 5069
attack_reach_t5_r2:
        .byte $20,$20                    ; 506B
attack_reach_t5_r3:
        .byte $20,$20                    ; 506D
attack_reach_t5_r4:
        .byte $20,$20                    ; 506F
attack_reach_t5_r5:
        .byte $20,$20                    ; 5071
attack_reach_type6:
        .dbyt attack_reach_t6_r0         ; 5073
        .dbyt attack_reach_t6_r1         ; 5075
        .dbyt attack_reach_t6_r2         ; 5077
        .dbyt attack_reach_t6_r3         ; 5079
        .dbyt attack_reach_t6_r4         ; 507B
        .dbyt attack_reach_t6_r5         ; 507D
attack_reach_t6_r0:
        .byte $20,$20                    ; 507F
attack_reach_t6_r1:
        .byte $20,$20                    ; 5081
attack_reach_t6_r2:
        .byte $20,$20                    ; 5083
attack_reach_t6_r3:
        .byte $20,$20                    ; 5085
attack_reach_t6_r4:
        .byte $20,$20                    ; 5087
attack_reach_t6_r5:
        .byte $20,$20                    ; 5089
attack_reach_type7:
        .dbyt attack_reach_t7_r0         ; 508B
        .dbyt attack_reach_t7_r1         ; 508D
        .dbyt attack_reach_t7_r2         ; 508F
        .dbyt attack_reach_t7_r3         ; 5091
        .dbyt attack_reach_t7_r4         ; 5093
        .dbyt attack_reach_t7_r5         ; 5095
attack_reach_t7_r0:
        .byte $20,$20                    ; 5097
attack_reach_t7_r1:
        .byte $20,$20                    ; 5099
attack_reach_t7_r2:
        .byte $20,$20                    ; 509B
attack_reach_t7_r3:
        .byte $20,$20                    ; 509D
attack_reach_t7_r4:
        .byte $20,$20                    ; 509F
attack_reach_t7_r5:
        .byte $20,$20                    ; 50A1
attack_reach_type8:
        .dbyt attack_reach_t8_r0         ; 50A3
        .dbyt attack_reach_t8_r1         ; 50A5
        .dbyt attack_reach_t8_r2         ; 50A7
        .dbyt attack_reach_t8_r3         ; 50A9
        .dbyt attack_reach_t8_r4         ; 50AB
        .dbyt attack_reach_t8_r5         ; 50AD
attack_reach_t8_r0:
        .byte $20,$20,$20,$20,$20        ; 50AF
attack_reach_t8_r1:
        .byte $20,$20,$20,$20,$20        ; 50B4
attack_reach_t8_r2:
        .byte $20,$20,$20,$20,$20        ; 50B9
attack_reach_t8_r3:
        .byte $20,$20,$20,$20,$20        ; 50BE
attack_reach_t8_r4:
        .byte $20,$20,$20,$20,$20        ; 50C3
attack_reach_t8_r5:
        .byte $20,$20,$20,$20,$20        ; 50C8
attack_reach_type9:
        .dbyt attack_reach_t9_r0         ; 50CD
        .dbyt attack_reach_t9_r1         ; 50CF
        .dbyt attack_reach_t9_r2         ; 50D1
        .dbyt attack_reach_t9_r3         ; 50D3
        .dbyt attack_reach_t9_r4         ; 50D5
        .dbyt attack_reach_t9_r5         ; 50D7
attack_reach_t9_r0:
        .byte $20,$20,$20,$20            ; 50D9
attack_reach_t9_r1:
        .byte $20,$20,$20,$20            ; 50DD
attack_reach_t9_r2:
        .byte $20,$20,$20,$20            ; 50E1
attack_reach_t9_r3:
        .byte $20,$20,$20,$20            ; 50E5
attack_reach_t9_r4:
        .byte $20,$20,$20,$20            ; 50E9
attack_reach_t9_r5:
        .byte $20,$20,$20,$20            ; 50ED
attack_reach_type10:
        .dbyt attack_reach_t10_r0        ; 50F1
        .dbyt attack_reach_t10_r1        ; 50F3
        .dbyt attack_reach_t10_r2        ; 50F5
        .dbyt attack_reach_t10_r3        ; 50F7
        .dbyt attack_reach_t10_r4        ; 50F9
        .dbyt attack_reach_t10_r5        ; 50FB
attack_reach_t10_r0:
        .byte $20,$20,$20                ; 50FD
attack_reach_t10_r1:
        .byte $20,$20,$20                ; 5100
attack_reach_t10_r2:
        .byte $20,$20,$20                ; 5103
attack_reach_t10_r3:
        .byte $20,$20,$20                ; 5106
attack_reach_t10_r4:
        .byte $20,$20,$20                ; 5109
attack_reach_t10_r5:
        .byte $20,$20,$20                ; 510C

; 6809 code 510F-51D4, not run: enemy_attack_plan (code2/enemy_attack.asm), attack_plan_roll (code2/enemy_attack.asm), attack_plan_pause
; (code2/enemy_attack.asm), attack_plan_exit (code2/enemy_attack.asm)
        .byte $34,$76,$32,$7F,$10,$BE,$0E,$4B,$A6,$88,$13,$84,$20,$10,$26,$00
        .byte $B1,$A6,$88,$38,$84,$40,$10,$26,$00,$9A,$B6,$0E,$49,$81,$1C,$10
        .byte $24,$00,$9F,$B6,$0E,$48,$81,$3C,$10,$24,$00,$96,$A6,$01,$81,$22
        .byte $25,$02,$80,$17,$80,$02,$A7,$E4,$48,$48,$AB,$E4,$AB,$E4,$A7,$E4
        .byte $A6,$A8,$1B,$84,$3F,$81,$09,$26,$0D,$BD,$FC,$00,$27,$74,$A6,$E4
        .byte $8B,$02,$A7,$E4,$20,$39,$81,$0A,$26,$0D,$BD,$FC,$00,$26,$63,$A6
        .byte $E4,$8B,$03,$A7,$E4,$20,$28,$81,$06,$27,$04,$81,$08,$26,$0D,$BD
        .byte $FC,$00,$27,$4E,$A6,$E4,$8B,$04,$A7,$E4,$20,$13,$81,$03,$26,$08
        .byte $A6,$E4,$8B,$05,$A7,$E4,$20,$07,$BD,$FC,$00,$27,$02,$6C,$E4,$A6
        .byte $E4,$C6,$07,$D7,$00,$10,$8E,$51,$D5,$E6,$A6,$D7,$01,$BD,$52,$17
        .byte $26,$0A,$A6,$88,$38,$8A,$40,$A7,$88,$38,$20,$16,$BD,$41,$00,$BD
        .byte $42,$57,$20,$0E,$96,$51,$84,$0E,$26,$08,$A6,$88,$38,$84,$BF,$A7
        .byte $88,$38,$32,$61,$35,$F6

; 11 enemy types x 6 situations: level 0-7 for chance_roll, the difficulty 0-3 is added.
; Columns: target looks here, looks away, holds from behind (9), is held ($0A), holds in front (6, 8), stunned (3). With 5 and more it is certain on the highest difficulty.
attack_chance_tbl:
        .byte $06,$04,$05,$06,$05,$07    ; 51D5  type 2
        .byte $06,$04,$05,$06,$05,$07    ; 51DB  type 3
        .byte $06,$04,$05,$06,$05,$07    ; 51E1  type 4
        .byte $06,$04,$05,$06,$05,$07    ; 51E7  type 5
        .byte $06,$04,$05,$06,$05,$07    ; 51ED  type 6
        .byte $06,$04,$05,$06,$05,$07    ; 51F3  type 7
        .byte $04,$04,$04,$04,$04,$05    ; 51F9  type 8
        .byte $04,$04,$04,$04,$04,$05    ; 51FF  type 9
        .byte $04,$04,$04,$04,$04,$05    ; 5205  type $0A
        .byte $04,$04,$04,$04,$04,$05    ; 520B  type $22
        .byte $04,$04,$04,$04,$04,$05    ; 5211  type $23

; 6809 code 5217-5236, not run: chance_roll (code2/enemy_attack.asm)
        .byte $34,$3C,$96,$01,$9B,$55,$91,$00,$25,$02,$96,$00,$48,$48,$48,$97
        .byte $00,$BD,$4D,$B3,$84,$07,$9A,$00,$10,$8E,$52,$37,$A6,$A6,$35,$BC

; Level 0-7 x random column: $FF = yes. Level n has n + 1 of them.
chance_tbl:
        .byte $00,$00,$00,$00,$00,$00,$00,$FF ; 5237  level 0: 1 of 8
        .byte $00,$00,$00,$00,$00,$00,$FF,$FF ; 523F  level 1: 2 of 8
        .byte $00,$00,$00,$00,$00,$FF,$FF,$FF ; 5247  level 2: 3 of 8
        .byte $00,$00,$00,$00,$FF,$FF,$FF,$FF ; 524F  level 3: 4 of 8
        .byte $00,$00,$00,$FF,$FF,$FF,$FF,$FF ; 5257  level 4: 5 of 8
        .byte $00,$00,$FF,$FF,$FF,$FF,$FF,$FF ; 525F  level 5: 6 of 8
        .byte $00,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 5267  level 6: 7 of 8
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 526F  level 7: 8 of 8

; 6809 code 5277-52D0, not run: walk_animate (code2/enemy_attack.asm)
        .byte $A6,$02,$84,$7F,$81,$7F,$27,$51,$A6,$88,$37,$10,$8E,$52,$D1,$48
        .byte $10,$AE,$A6,$6A,$88,$19,$2A,$41,$A6,$88,$18,$E6,$88,$31,$C4,$18
        .byte $26,$04,$E6,$0E,$27,$01,$4C,$A1,$A4,$25,$01,$4F,$A7,$88,$18,$48
        .byte $4C,$E6,$A6,$EA,$03,$E7,$02,$E6,$88,$37,$C1,$02,$24,$15,$E6,$88
        .byte $21,$C1,$03,$27,$08,$C1,$05,$27,$04,$C1,$06,$26,$06,$E6,$02,$CB
        .byte $4A,$E7,$02,$4C,$E6,$A6,$E7,$88,$19,$39

; By +$37: count of pictures, then pairs pose, time - 1
walk_seq_tbl:
        .dbyt walk_seq_0                 ; 52D1
        .dbyt walk_seq_1                 ; 52D3
        .dbyt walk_seq_2                 ; 52D5
        .dbyt walk_seq_3                 ; 52D7
        .dbyt walk_seq_2                 ; 52D9
        .dbyt walk_seq_3                 ; 52DB
        .dbyt walk_seq_6                 ; 52DD
        .dbyt walk_seq_7                 ; 52DF
        .dbyt walk_seq_8                 ; 52E1
        .dbyt walk_seq_9                 ; 52E3
walk_seq_0:
        .byte $04                        ; 52E5  0: walks towards the viewer or level with its target
        .byte $04,$04                    ; 52E6
        .byte $05,$04                    ; 52E8
        .byte $06,$04                    ; 52EA
        .byte $07,$04                    ; 52EC
walk_seq_1:
        .byte $04                        ; 52EE  1: walks away from the viewer
        .byte $00,$04                    ; 52EF
        .byte $01,$04                    ; 52F1
        .byte $02,$04                    ; 52F3
        .byte $03,$04                    ; 52F5
walk_seq_2:
        .byte $04                        ; 52F7  2, 4: up a ladder
        .byte $22,$04                    ; 52F8
        .byte $23,$04                    ; 52FA
        .byte $24,$04                    ; 52FC
        .byte $25,$04                    ; 52FE
walk_seq_3:
        .byte $04                        ; 5300  3, 5: down a ladder, slower
        .byte $25,$0A                    ; 5301
        .byte $24,$0A                    ; 5303
        .byte $23,$0A                    ; 5305
        .byte $22,$0A                    ; 5307
walk_seq_6:
        .byte $03                        ; 5309  6: along a fence to the right
        .byte $27,$04                    ; 530A
        .byte $28,$04                    ; 530C
        .byte $29,$04                    ; 530E
walk_seq_7:
        .byte $03                        ; 5310  7: along a fence to the left
        .byte $29,$04                    ; 5311
        .byte $28,$04                    ; 5313
        .byte $27,$04                    ; 5315
walk_seq_8:
        .byte $02                        ; 5317  8, 9: steps off, one picture
        .byte $26,$08                    ; 5318
        .byte $26,$08                    ; 531A
walk_seq_9:
        .byte $02                        ; 531C
        .byte $26,$08                    ; 531D
        .byte $26,$08                    ; 531F

; 6809 code 5321-5378, not run: players_place_start, player_place_start_pos
        .byte $34,$7E,$D6,$36,$27,$04,$C1,$03,$26,$18,$96,$29,$85,$01,$27,$06
        .byte $8E,$03,$A2,$BD,$53,$45,$96,$29,$85,$02,$27,$06,$30,$88,$5E,$BD
        .byte $53,$45,$35,$FE,$10,$8E,$53,$79,$C4,$01,$86,$0C,$3D,$31,$AB,$8C
        .byte $03,$A2,$27,$02,$31,$26,$EC,$A1,$ED,$04,$EC,$A1,$ED,$06,$EC,$A1
        .byte $ED,$08,$A6,$84,$8A,$C0,$A7,$84,$86,$35,$A7,$88,$1F,$86,$00,$A7
        .byte $88,$1B,$86,$01,$A7,$88,$37,$39

; (mission 0, mission 3) x (player 1, player 2) x (x, y, z)
player_start_pos:
        .dbyt $0070,$0120,$0100          ; 5379
        .dbyt $0090,$0120,$0100          ; 537F
        .dbyt $0110,$0120,$0100          ; 5385
        .dbyt $0108,$0120,$0100          ; 538B

; 6809 code 5391-5433, not run: player_leave_screen (code0/player_place.asm), leave_screen_exit (code0/player_place.asm), leave_screen_lost
; (code0/player_place.asm), player_respawn_place (code5/player_place.asm)
        .byte $32,$7C,$EC,$08,$E3,$06,$ED,$E4,$DC,$3F,$C3,$00,$FF,$10,$A3,$E4
        .byte $24,$04,$A3,$06,$ED,$08,$DC,$3C,$C3,$FF,$E0,$2B,$19,$10,$A3,$04
        .byte $24,$17,$C3,$01,$40,$10,$A3,$04,$25,$0F,$EC,$08,$E3,$06,$C3,$00
        .byte $28,$10,$93,$3F,$25,$03,$32,$64,$39,$6F,$84,$A6,$88,$4C,$8A,$80
        .byte $A7,$88,$4C,$20,$F1,$BD,$66,$08,$A6,$84,$8A,$81,$A7,$84,$86,$04
        .byte $A7,$88,$1B,$86,$40,$A7,$88,$2C,$86,$35,$A7,$88,$1F,$6F,$88,$13
        .byte $6F,$88,$14,$6F,$88,$15,$6F,$88,$16,$A6,$88,$21,$27,$15,$10,$AE
        .byte $88,$41,$CC,$00,$00,$A7,$A4,$ED,$A8,$1F,$A7,$88,$16,$A7,$88,$21
        .byte $ED,$88,$41,$86,$80,$8C,$03,$A2,$27,$09,$B7,$09,$CE,$86,$01,$A7
        .byte $01,$20,$07,$B7,$09,$AD,$86,$00,$A7,$01,$96,$36,$48,$10,$8E,$54
        .byte $35,$6E,$B6

        .byte $39                        ; 5434  unreached RTS
player_respawn_tbl:
        .dbyt $543D                      ; 5435  player_respawn_m0
        .dbyt $5458                      ; 5437  player_respawn_m1
        .dbyt $54E6                      ; 5439  player_respawn_m2
        .dbyt $5576                      ; 543B  player_respawn_m3

; 6809 code 543D-54C9, not run: player_respawn_m0 (code5/player_place.asm), player_respawn_m1 (code5/player_place.asm)
        .byte $DC,$3C,$C3,$00,$80,$10,$83,$04,$00,$25,$03,$CC,$04,$40,$ED,$04
        .byte $CC,$01,$00,$ED,$08,$CC,$01,$20,$ED,$06,$39,$32,$7F,$6F,$E4,$DC
        .byte $3C,$10,$83,$05,$40,$25,$2C,$6C,$E4,$10,$83,$05,$AC,$25,$24,$6C
        .byte $E4,$10,$83,$06,$09,$25,$1C,$6C,$E4,$10,$83,$06,$58,$25,$14,$6C
        .byte $E4,$10,$83,$06,$84,$25,$0C,$6C,$E4,$DC,$3F,$10,$83,$02,$F0,$25
        .byte $02,$6C,$E4,$A6,$E4,$48,$48,$10,$8E,$54,$CA,$31,$A6,$DC,$3C,$C3
        .byte $00,$80,$ED,$04,$10,$83,$07,$05,$25,$18,$10,$83,$07,$26,$24,$07
        .byte $CC,$07,$26,$ED,$04,$20,$0B,$10,$83,$07,$95,$25,$05,$CC,$08,$15
        .byte $ED,$04,$EC,$A1,$ED,$06,$EC,$A4,$ED,$08,$32,$61,$39

; Depth y, height z by index: cam_x below $540, $5AC, $609, $658, $684; then cam_y below $2F0; the rest
respawn_m1_yz:
        .dbyt $013C,$0100                ; 54CA
        .dbyt $0147,$0130                ; 54CE
        .dbyt $0144,$0160                ; 54D2
        .dbyt $0144,$0174                ; 54D6
        .dbyt $0144,$01A4                ; 54DA
        .dbyt $0130,$01C0                ; 54DE
        .dbyt $013F,$0240                ; 54E2

; 6809 code 54E6-5561, not run: player_respawn_m2 (code5/player_place.asm)
        .byte $32,$7F,$6F,$E4,$DC,$3C,$10,$83,$0D,$B6,$25,$28,$6C,$E4,$10,$83
        .byte $10,$10,$25,$20,$6C,$E4,$10,$83,$10,$C5,$25,$18,$6C,$E4,$10,$83
        .byte $12,$02,$25,$10,$10,$83,$12,$D2,$24,$08,$DC,$3F,$10,$83,$01,$60
        .byte $25,$02,$6C,$E4,$A6,$E4,$48,$48,$10,$8E,$55,$62,$31,$A6,$DC,$3C
        .byte $C3,$00,$80,$ED,$04,$DC,$3C,$10,$83,$0C,$30,$25,$24,$10,$83,$0C
        .byte $80,$24,$07,$CC,$0C,$B0,$ED,$04,$20,$17,$10,$83,$0C,$B4,$24,$07
        .byte $CC,$0D,$34,$ED,$04,$20,$0A,$CC,$14,$30,$10,$A3,$04,$24,$02,$ED
        .byte $04,$EC,$A1,$ED,$06,$EC,$A4,$ED,$08,$32,$61,$39

; Depth y, height z by index: cam_x below $DB6, $1010, $10C5, $1202 (up to $12D1 while cam_y is below $160); the rest
respawn_m2_yz:
        .dbyt $00BC,$0100                ; 5562
        .dbyt $00A5,$0100                ; 5566
        .dbyt $00C9,$0100                ; 556A
        .dbyt $00D5,$0090                ; 556E
        .dbyt $00F5,$0130                ; 5572

; 6809 code 5576-559F, not run: player_respawn_m3 (code5/player_place.asm)
        .byte $32,$7F,$6F,$E4,$DC,$3C,$10,$83,$18,$70,$25,$02,$6C,$E4,$A6,$E4
        .byte $48,$48,$10,$8E,$55,$A0,$31,$A6,$DC,$3C,$C3,$00,$80,$ED,$04,$EC
        .byte $A1,$ED,$06,$EC,$A4,$ED,$08,$32,$61,$39

; Depth y, height z: camera left of $1870, the rest
respawn_m3_yz:
        .dbyt $0038,$0100                ; 55A0
        .dbyt $0055,$0100                ; 55A4

; 6809 code 55A8-5692, not run: b5_nop_55a8 (code0/player_place.asm), player_grab_from_behind (code0/player_grab.asm), grab_try
; (code4/player_grab.asm), grab_try_link (code4/player_grab.asm), grab_try_no (code4/player_grab.asm)
        .byte $39,$34,$40,$96,$29,$84,$03,$81,$03,$26,$1F,$EE,$88,$3C,$11,$83
        .byte $04,$5E,$25,$05,$BD,$55,$D4,$25,$11,$CE,$03,$A2,$96,$2A,$84,$01
        .byte $88,$01,$C6,$5E,$3D,$33,$CB,$BD,$55,$D4,$35,$C0,$34,$60,$32,$7A
        .byte $A6,$88,$1B,$84,$3F,$81,$08,$10,$24,$00,$AA,$10,$8E,$56,$93,$A6
        .byte $A6,$10,$26,$00,$A0,$A6,$C4,$84,$C0,$81,$C0,$10,$26,$00,$96,$10
        .byte $8E,$56,$EF,$A6,$41,$81,$02,$10,$25,$00,$8A,$81,$22,$25,$02,$80
        .byte $17,$80,$02,$A6,$A6,$26,$7E,$A6,$C8,$1B,$10,$8E,$56,$9B,$84,$3F
        .byte $81,$0A,$24,$71,$A6,$A6,$26,$6D,$EC,$48,$10,$A3,$08,$26,$66,$EC
        .byte $46,$A3,$06,$2A,$07,$ED,$E4,$CC,$00,$00,$A3,$E4,$10,$83,$00,$06
        .byte $24,$53,$6F,$62,$EC,$44,$A3,$04,$2A,$0B,$ED,$E4,$86,$80,$A7,$62
        .byte $CC,$00,$00,$A3,$E4,$10,$83,$00,$10,$24,$3A,$A6,$03,$A8,$43,$26
        .byte $34,$A6,$03,$A8,$62,$26,$2E,$A6,$C8,$1B,$84,$3F,$81,$09,$26,$11
        .byte $10,$AE,$C8,$2D,$86,$00,$A7,$A8,$1B,$A6,$A8,$16,$84,$F9,$A7,$A8
        .byte $16,$86,$09,$A7,$88,$1B,$86,$0A,$A7,$C8,$1B,$AF,$C8,$2D,$EF,$88
        .byte $2D,$1A,$01,$20,$02,$1C,$FE,$32,$66,$35,$E0

; By own state 0-7: 0 = may grab. Standing (0) and attacking (7).
grab_own_state:
        .byte $00,$FF,$FF,$FF,$FF,$FF,$FF,$00 ; 5693

; By state of the victim 0-9: 0 = can be grabbed. Idle, hit, stunned, holding from behind (0, 2, 3, 9).
grab_target_state:
        .byte $00,$FF,$00,$00,$FF,$FF,$FF,$FF,$FF,$00 ; 569B

; 6809 code 56A5-56EE, not run: player_finish_stunned (code5/player_grab.asm)
        .byte $34,$40,$A6,$84,$84,$C0,$81,$C0,$26,$3E,$10,$AE,$88,$3C,$10,$8C
        .byte $04,$5E,$25,$34,$A6,$A8,$1B,$84,$3F,$81,$03,$26,$2B,$96,$2A,$48
        .byte $1F,$23,$33,$C8,$3A,$A6,$C6,$81,$20,$24,$1D,$81,$08,$24,$19,$A6
        .byte $88,$1E,$81,$00,$26,$12,$86,$07,$A7,$88,$1B,$86,$07,$A7,$88,$1C
        .byte $A7,$88,$1E,$86,$00,$A7,$88,$1D,$35,$C0

; By enemy type - 2: 0 = can be held from behind (3, 8, 9, $22, $23), $FF = cannot (2, 4-7, $0A). The table stands here twice, the second copy is never read.
grab_type_tbl:
        .byte $FF,$00,$FF,$FF,$FF,$FF,$00,$00,$FF,$00,$00 ; 56EF
        .byte $00,$00,$FF,$FF,$FF,$FF,$00,$00,$FF,$00,$00 ; 56FA

; 6809 code 5705-5800, not run: trap_choose_exit (code0/stage_items.asm), trap_choose (code0/stage_items.asm), trap_choose_loop
; (code0/stage_items.asm), trap_choose_next (code0/stage_items.asm), trap_choose_exit_2 (code0/stage_items.asm)
        .byte $32,$6F,$35,$FE,$34,$7E,$32,$71,$96,$36,$81,$03,$26,$F2,$96,$51
        .byte $84,$1E,$26,$EC,$86,$07,$97,$00,$86,$04,$97,$01,$BD,$52,$17,$4D
        .byte $26,$DE,$CE,$0E,$21,$96,$2A,$A7,$61,$48,$AB,$61,$33,$C6,$EF,$6A
        .byte $33,$43,$86,$FF,$8E,$FF,$FF,$36,$12,$8E,$03,$A2,$0D,$2A,$27,$03
        .byte $30,$88,$5E,$A6,$84,$84,$C0,$81,$C0,$26,$B5,$EC,$04,$10,$83,$17
        .byte $58,$24,$AD,$10,$83,$15,$DE,$25,$A7,$6F,$68,$10,$83,$16,$4C,$25
        .byte $0A,$6C,$68,$10,$83,$16,$C8,$25,$02,$6C,$68,$A6,$68,$48,$48,$AB
        .byte $68,$AB,$68,$A7,$E4,$CE,$58,$01,$A6,$68,$48,$EE,$C6,$86,$06,$A7
        .byte $67,$EC,$C4,$A3,$04,$24,$23,$ED,$62,$CC,$00,$00,$A3,$62,$ED,$62
        .byte $10,$83,$00,$E0,$24,$14,$5F,$10,$AE,$6A,$A6,$63,$A1,$21,$27,$02
        .byte $24,$08,$A6,$E4,$A7,$A4,$A6,$63,$A7,$21,$33,$48,$6C,$E4,$6A,$67
        .byte $26,$CF,$10,$8E,$0E,$1F,$EE,$6A,$A6,$A4,$A7,$E4,$A6,$21,$A7,$61
        .byte $A6,$C4,$81,$FF,$27,$32,$1F,$89,$A6,$E4,$84,$C0,$27,$0A,$A6,$E4
        .byte $84,$1F,$A7,$63,$E1,$63,$27,$20,$A6,$61,$84,$C0,$27,$0A,$A6,$61
        .byte $84,$1F,$A7,$63,$E1,$63,$27,$10,$E7,$E4,$96,$2A,$E6,$A6,$C4,$C0
        .byte $26,$06,$CA,$80,$EA,$E4,$E7,$A6,$32,$6F,$35,$FE

trap_group_tbl:
        .dbyt trap_items                 ; 5801
        .dbyt trap_items_g1              ; 5803
        .dbyt trap_items_g2              ; 5805

; 6809 code 5807-5831, not run: item_find_free (code3/stage_items.asm), stage_items_update (code0/stage_items.asm)
        .byte $34,$6E,$32,$7F,$8E,$07,$5B,$6F,$E4,$A6,$84,$2B,$04,$1A,$01,$20
        .byte $0D,$C6,$21,$3A,$6C,$E4,$A6,$E4,$81,$10,$25,$ED,$1C,$FE,$32,$61
        .byte $35,$EE,$96,$36,$48,$10,$8E,$58,$32,$6E,$B6

stage_items_tbl:
        .dbyt $583A                      ; 5832  stage_items_m0
        .dbyt $584A                      ; 5834  stage_items_m1
        .dbyt $5854                      ; 5836  stage_items_m2
        .dbyt $585B                      ; 5838  stage_items_m3

; 6809 code 583A-58CF, not run: stage_items_m0 (code3/stage_items.asm), stage_items_m1 (code0/stage_items.asm), stage_items_m2 (code3/stage_items.asm),
; stage_items_m3 (code3/stage_items.asm), wall_break_spawn (code3/stage_items.asm)
        .byte $7F,$0E,$19,$BD,$58,$80,$7C,$0E,$19,$BD,$58,$80,$BD,$59,$DB,$39
        .byte $BD,$5A,$44,$BD,$5A,$8D,$BD,$5A,$C4,$39,$BD,$59,$DB,$BD,$5B,$8B
        .byte $39,$7F,$0E,$19,$BD,$58,$80,$7C,$0E,$19,$BD,$58,$80,$BD,$59,$DB
        .byte $7F,$0E,$1E,$BD,$59,$00,$7C,$0E,$1E,$BD,$59,$00,$BD,$5B,$06,$BD
        .byte $5C,$01,$BD,$5C,$69,$39,$32,$7C,$96,$36,$27,$04,$81,$03,$26,$43
        .byte $BD,$58,$07,$24,$3E,$10,$8E,$0E,$13,$B6,$0E,$19,$A6,$A6,$85,$80
        .byte $27,$31,$F6,$0E,$19,$84,$7F,$8A,$40,$A7,$A5,$A7,$62,$10,$8E,$58
        .byte $D0,$84,$0F,$A7,$88,$1E,$48,$48,$48,$31,$A6,$BD,$5B,$DF,$6F,$88
        .byte $18,$10,$8E,$5E,$23,$A6,$A4,$A7,$02,$86,$04,$A7,$88,$19,$86,$87
        .byte $BD,$66,$E2,$32,$64,$39

; Item records: x, y, z, type (+1, picture set), kind (+$17). Walls 0 and 1 belong to mission 0, 2-5 to mission 3.
wall_break_items:
        .dbyt $0255,$0146,$0178          ; 58D0  wall 0, never requested
        .byte $1E,$0A                    ; 58D6
        .dbyt $02E5,$0140,$0100          ; 58D8  wall 1
        .byte $1E,$0A                    ; 58DE
        .dbyt $1938,$0054,$010B          ; 58E0  walls 2-5: the row of brick walls in mission 3
        .byte $1E,$0A                    ; 58E6
        .dbyt $1968,$0054,$010B          ; 58E8
        .byte $1E,$0A                    ; 58EE
        .dbyt $1998,$0054,$010B          ; 58F0
        .byte $1E,$0A                    ; 58F6
        .dbyt $19C8,$0054,$010B          ; 58F8
        .byte $1E,$0A                    ; 58FE

; 6809 code 5900-594A, not run: trap_spawn (code3/stage_items.asm)
        .byte $96,$36,$81,$03,$26,$0B,$B6,$0E,$1E,$10,$8E,$0E,$1F,$E6,$A6,$2B
        .byte $01,$39,$32,$7F,$E7,$E4,$BD,$58,$07,$24,$2D,$E6,$E4,$C4,$1F,$CA
        .byte $40,$E7,$A6,$C4,$1F,$E7,$88,$1E,$10,$8E,$59,$4B,$58,$58,$58,$4F
        .byte $31,$AB,$BD,$5B,$DF,$86,$02,$A7,$02,$86,$02,$A7,$88,$19,$6F,$88
        .byte $18,$6F,$03,$86,$8B,$BD,$66,$E2,$32,$61,$39

; 18 stone blocks in three groups of 6: x, y, z, type, kind. High and low ones in turn (z about $140 and $128).
trap_items:
        .dbyt $15E7,$0033,$0144          ; 594B  group 0, player x $15DE-$164B
        .byte $1B,$0B                    ; 5951
        .dbyt $15F7,$0035,$012A          ; 5953
        .byte $1B,$0B                    ; 5959
        .dbyt $15FF,$0034,$0143          ; 595B
        .byte $1B,$0B                    ; 5961
        .dbyt $160F,$0036,$0129          ; 5963
        .byte $1B,$0B                    ; 5969
        .dbyt $1617,$0035,$0142          ; 596B
        .byte $1B,$0B                    ; 5971
        .dbyt $1627,$0037,$0128          ; 5973
        .byte $1B,$0B                    ; 5979
trap_items_g1:
        .dbyt $1657,$0036,$0141          ; 597B  group 1, player x $164C-$16C7
        .byte $1B,$0B                    ; 5981
        .dbyt $1667,$0038,$0127          ; 5983
        .byte $1B,$0B                    ; 5989
        .dbyt $166F,$0037,$0140          ; 598B
        .byte $1B,$0B                    ; 5991
        .dbyt $167F,$0039,$0126          ; 5993
        .byte $1B,$0B                    ; 5999
        .dbyt $1687,$0038,$013F          ; 599B
        .byte $1B,$0B                    ; 59A1
        .dbyt $1697,$003A,$0125          ; 59A3
        .byte $1B,$0B                    ; 59A9
trap_items_g2:
        .dbyt $16C7,$0039,$013E          ; 59AB  group 2, player x $16C8-$1757
        .byte $1B,$0B                    ; 59B1
        .dbyt $16D7,$003B,$0124          ; 59B3
        .byte $1B,$0B                    ; 59B9
        .dbyt $16DF,$003A,$013D          ; 59BB
        .byte $1B,$0B                    ; 59C1
        .dbyt $16EF,$003C,$0123          ; 59C3
        .byte $1B,$0B                    ; 59C9
        .dbyt $16F7,$003B,$013C          ; 59CB
        .byte $1B,$0B                    ; 59D1
        .dbyt $1707,$003D,$0122          ; 59D3
        .byte $1B,$0B                    ; 59D9

; 6809 code 59DB-5A33, not run: door_spawn (code3/stage_items.asm), door_spawn_create (code3/stage_items.asm)
        .byte $B6,$0E,$17,$2B,$05,$85,$40,$26,$13,$39,$BD,$58,$07,$24,$FA,$A6
        .byte $88,$16,$84,$7F,$A7,$88,$16,$6F,$88,$18,$20,$12,$BD,$58,$07,$24
        .byte $E8,$A6,$88,$16,$8A,$80,$A7,$88,$16,$86,$01,$A7,$88,$18,$A6,$88
        .byte $18,$48,$10,$8E,$5E,$B0,$E6,$A6,$E7,$02,$4C,$E6,$A6,$E7,$88,$19
        .byte $B6,$0E,$17,$84,$0F,$1F,$89,$8A,$20,$B7,$0E,$17,$10,$8E,$5A,$34
        .byte $58,$58,$58,$31,$A5,$BD,$5B,$DF,$39

door_items:
        .dbyt $0236,$0140,$00FF          ; 5A34  garage door of mission 0
        .byte $19,$0C                    ; 5A3A
        .dbyt $09B7,$00DF,$0100          ; 5A3C  door of the hut in mission 2
        .byte $19,$0C                    ; 5A42

; 6809 code 5A44-5A84, not run: lift_door_spawn (code0/stage_items.asm)
        .byte $96,$36,$81,$01,$26,$3A,$96,$38,$27,$36,$DC,$3C,$10,$83,$06,$80
        .byte $25,$2E,$B6,$0E,$33,$85,$08,$26,$27,$BD,$58,$07,$24,$22,$6F,$88
        .byte $18,$10,$8E,$5A,$85,$BD,$5B,$DF,$10,$8E,$5F,$36,$A6,$88,$18,$C6
        .byte $00,$E7,$02,$C6,$04,$E7,$88,$19,$B6,$0E,$33,$8A,$08,$B7,$0E,$33
        .byte $39

lift_door_item:
        .dbyt $07E7,$013E,$01C3          ; 5A85
        .byte $1C,$0D                    ; 5A8B

; 6809 code 5A8D-5ABB, not run: lift_spawn (code0/stage_items.asm)
        .byte $96,$36,$81,$01,$26,$09,$96,$38,$27,$05,$B6,$0E,$1A,$2A,$01,$39
        .byte $BD,$58,$07,$24,$FA,$B6,$0E,$1A,$8A,$80,$B7,$0E,$1A,$BF,$0E,$1B
        .byte $10,$8E,$5A,$BC,$BD,$5B,$DF,$86,$00,$A7,$02,$6F,$88,$1B,$39

lift_item_init:
        .dbyt $084D,$0102,$0100          ; 5ABC
        .byte $14,$01                    ; 5AC2

; 6809 code 5AC4-5AFD, not run: loop_anim_spawn (code0/stage_items.asm)
        .byte $96,$36,$81,$01,$26,$11,$96,$38,$27,$0D,$B6,$0E,$1D,$2B,$08,$DC
        .byte $3C,$10,$83,$05,$80,$24,$01,$39,$BD,$58,$07,$24,$FA,$B6,$0E,$1D
        .byte $8A,$80,$B7,$0E,$1D,$10,$8E,$5A,$FE,$BD,$5B,$DF,$86,$00,$A7,$02
        .byte $6F,$88,$18,$6F,$88,$19,$6F,$88,$1B,$39

; Roller of the conveyor belt: x, y, z, type, kind
loop_anim_item:
        .dbyt $083F,$0124,$01C3          ; 5AFE
        .byte $15,$02                    ; 5B04

; 6809 code 5B06-5B66, not run: ambusher_spawn (code3/stage_items.asm), ambusher_spawn_exit (code3/stage_items.asm)
        .byte $32,$7F,$96,$36,$81,$03,$26,$08,$DC,$3C,$10,$83,$16,$10,$24,$03
        .byte $32,$61,$39,$B6,$0E,$32,$84,$07,$81,$07,$27,$F4,$5F,$44,$24,$05
        .byte $5C,$44,$24,$01,$5C,$E7,$E4,$10,$8E,$5B,$6D,$58,$58,$58,$EB,$E4
        .byte $EB,$E4,$31,$A5,$EC,$A1,$10,$93,$3C,$24,$23,$BD,$58,$07,$24,$1E
        .byte $BD,$5B,$DF,$6F,$88,$1B,$10,$8E,$5B,$67,$E6,$E4,$A6,$A5,$A7,$03
        .byte $8A,$00,$A7,$02,$B6,$0E,$32,$31,$A5,$AA,$23,$B7,$0E,$32,$32,$61
        .byte $39

; facing of the three items, then their bits in ambusher_spawned
ambusher_facing:
        .byte $00,$80,$00                ; 5B67
        .byte $01,$02,$04                ; 5B6A

; camera x, then the item init record
ambusher_items:
        .dbyt $1660,$1768,$0035,$017A    ; 5B6D  camera x $1661: statue at $1768, looks right
        .byte $17,$09                    ; 5B75
        .dbyt $1700,$1808,$0035,$017A    ; 5B77  camera x $1701: statue at $1808, looks left
        .byte $17,$09                    ; 5B7F
        .dbyt $1780,$18A8,$0035,$017A    ; 5B81  camera x $1781: statue at $18A8, looks right
        .byte $17,$09                    ; 5B89

; 6809 code 5B8B-5BCA, not run: item11_spawn (code3/stage_items.asm)
        .byte $32,$7F,$86,$80,$A7,$E4,$96,$36,$81,$02,$26,$31,$B6,$0E,$33,$84
        .byte $C0,$81,$C0,$27,$28,$10,$8E,$5B,$CB,$48,$24,$06,$31,$2A,$86,$40
        .byte $A7,$E4,$DC,$3C,$10,$A3,$A1,$25,$14,$BD,$58,$07,$24,$0F,$BD,$5B
        .byte $DF,$86,$03,$A7,$02,$B6,$0E,$33,$AA,$E4,$B7,$0E,$33,$32,$61,$39

; camera x, then the item init record
item11_items:
        .dbyt $0B31,$0C51,$00B0,$0108    ; 5BCB
        .byte $16,$11                    ; 5BD3
        .dbyt $0C47,$0D67,$00B0,$0108    ; 5BD5
        .byte $16,$11                    ; 5BDD

; 6809 code 5BDF-5C4B, not run: item_init (code3/stage_items.asm), item12_spawn_exit (code3/stage_items.asm), item12_spawn (code3/stage_items.asm)
        .byte $EC,$A1,$ED,$04,$EC,$A1,$ED,$06,$EC,$A1,$ED,$08,$A6,$A0,$A7,$01
        .byte $A6,$A4,$A7,$88,$17,$A6,$84,$8A,$80,$A7,$84,$6F,$88,$1B,$39,$32
        .byte $61,$39,$32,$7F,$96,$36,$81,$03,$26,$F5,$B6,$0E,$36,$84,$03,$81
        .byte $03,$27,$EC,$5F,$44,$24,$01,$5C,$E7,$E4,$10,$8E,$5C,$55,$58,$58
        .byte $58,$EB,$E4,$EB,$E4,$31,$A5,$EC,$A1,$10,$93,$3C,$24,$D1,$BD,$58
        .byte $07,$24,$CC,$BD,$5B,$DF,$10,$8E,$5C,$4C,$E6,$E4,$A6,$A5,$A7,$02
        .byte $B6,$0E,$36,$31,$A5,$AA,$22,$B7,$0E,$36,$32,$61,$39

; poses of the two items, then bit masks for item12_spawned (only the first two are used)
item12_pose:
        .byte $01,$00                    ; 5C4C
        .byte $01,$02,$04,$08,$10,$20,$40 ; 5C4E

; camera x, then the item init record
item12_items:
        .dbyt $1A00,$1B00,$00B0,$0120    ; 5C55
        .byte $1A,$12                    ; 5C5D
        .dbyt $1A00,$1B50,$00B0,$0120    ; 5C5F
        .byte $1A,$12                    ; 5C67

; 6809 code 5C69-5C93, not run: boss_stand_in_spawn (code3/stage_items.asm)
        .byte $B6,$0E,$33,$85,$10,$26,$23,$DC,$3C,$10,$83,$1A,$70,$25,$1B,$BD
        .byte $58,$07,$24,$16,$B6,$0E,$33,$8A,$10,$B7,$0E,$33,$10,$8E,$5C,$94
        .byte $BD,$5B,$DF,$86,$5C,$A7,$02,$BF,$0E,$53,$39

boss_stand_in_item:
        .dbyt $1B8A,$00E0,$0150          ; 5C94
        .byte $02,$13                    ; 5C9A

; 6809 code 5C9C-5CA7, not run: item_lift (code3/stage_item_code.asm)
        .byte $10,$8E,$5C,$A8,$A6,$88,$1B,$84,$7F,$48,$6E,$B6

item_lift_tbl:
        .dbyt $5CB2                      ; 5CA8  lift_wait_call
        .dbyt $5CBF                      ; 5CAA  lift_go_up
        .dbyt $5D2D                      ; 5CAC  lift_wait_players
        .dbyt $5D50                      ; 5CAE  lift_go_down
        .dbyt $5D90                      ; 5CB0  lift_free

; 6809 code 5CB2-5DD8, not run: lift_wait_call (code3/stage_item_code.asm), lift_go_up (code3/stage_item_code.asm), lift_wait_players
; (code3/stage_item_code.asm), lift_go_down (code3/stage_item_code.asm), lift_carry_players (code3/stage_item_code.asm), lift_free
; (code3/stage_item_code.asm), item_loop_anim (code1/stage_item_code.asm)
        .byte $B6,$0A,$EC,$84,$04,$27,$05,$86,$01,$A7,$88,$1B,$39,$34,$40,$CE
        .byte $04,$5E,$C6,$08,$86,$55,$3D,$33,$CB,$86,$83,$A7,$42,$86,$80,$A7
        .byte $43,$A6,$88,$1B,$2B,$0A,$8A,$80,$A7,$88,$1B,$86,$10,$B7,$38,$0E
        .byte $EC,$08,$C3,$00,$02,$ED,$08,$10,$83,$01,$C0,$25,$10,$CC,$01,$C0
        .byte $ED,$08,$86,$02,$A7,$88,$1B,$A6,$C4,$8A,$40,$A7,$C4,$A6,$C4,$8A
        .byte $81,$A7,$C4,$EC,$04,$C3,$00,$00,$ED,$44,$EC,$06,$C3,$FF,$FC,$ED
        .byte $46,$EC,$08,$C3,$00,$00,$ED,$48,$A6,$88,$1B,$81,$02,$26,$0A,$C6
        .byte $FF,$5A,$26,$FD,$86,$FE,$B7,$38,$0E,$35,$C0,$A6,$88,$1B,$2B,$0F
        .byte $8A,$80,$A7,$88,$1B,$C6,$FF,$5A,$26,$FD,$86,$03,$BD,$66,$E2,$B6
        .byte $0E,$1A,$84,$03,$81,$03,$26,$05,$86,$03,$A7,$88,$1B,$39,$A6,$88
        .byte $1B,$2B,$0A,$8A,$80,$A7,$88,$1B,$86,$10,$BD,$66,$E2,$EC,$08,$83
        .byte $00,$02,$ED,$08,$10,$83,$01,$00,$24,$1B,$CC,$01,$00,$ED,$08,$86
        .byte $04,$A7,$88,$1B,$B6,$0E,$1A,$8A,$04,$B7,$0E,$1A,$86,$FE,$BD,$66
        .byte $E2,$86,$02,$97,$4B,$EC,$08,$FD,$03,$AA,$FD,$04,$08,$39,$EC,$04
        .byte $C3,$00,$40,$10,$93,$3C,$24,$0B,$CC,$00,$00,$A7,$84,$B7,$0E,$1A
        .byte $FD,$0E,$1B,$39,$10,$8E,$5D,$D9,$A6,$88,$1B,$2B,$03,$BD,$FE,$64
        .byte $A6,$88,$18,$A6,$A6,$A7,$02,$6C,$88,$19,$A6,$88,$19,$81,$08,$25
        .byte $0D,$6C,$88,$18,$A6,$88,$18,$81,$03,$25,$03,$6F,$88,$18,$96,$36
        .byte $81,$01,$27,$02,$6F,$84,$39

loop_anim_pose:
        .byte $00,$01,$02                ; 5DD9

; 6809 code 5DDC-5E1C, not run: item_static (code0/stage_item_code.asm), item_wall_break (code5/stage_item_code.asm)
        .byte $39,$6A,$88,$19,$26,$3A,$10,$8E,$5E,$23,$6C,$88,$18,$A6,$88,$18
        .byte $81,$04,$25,$23,$10,$8E,$0E,$13,$A6,$A4,$84,$0F,$A1,$88,$1E,$27
        .byte $04,$A6,$A4,$84,$0F,$A7,$A4,$10,$8E,$5E,$1D,$F6,$0E,$15,$EA,$A6
        .byte $F7,$0E,$15,$6F,$84,$20,$09,$A6,$A6,$A7,$02,$86,$04,$A7,$88,$19
        .byte $39

; by wall number
wall_broken_bit:
        .byte $01,$02,$01,$02,$04,$08    ; 5E1D  walls 0, 1 of mission 0 and 2-5 of mission 3

; Pictures of the breaking wall
wall_break_pose:
        .byte $00,$01,$02,$03            ; 5E23

; 6809 code 5E27-5E5A, not run: item_trap (code5/stage_item_code.asm)
        .byte $6A,$88,$19,$26,$2E,$6C,$88,$18,$A6,$88,$18,$81,$0B,$25,$15,$6F
        .byte $84,$10,$8E,$0E,$1F,$A6,$A4,$84,$1F,$A1,$88,$1E,$27,$02,$31,$21
        .byte $6F,$A4,$20,$0F,$10,$8E,$5E,$5B,$48,$E6,$A6,$E7,$02,$4C,$E6,$A6
        .byte $E7,$88,$19,$39

; Pose, time in updates (2 frames). Pose 6 = fully out, $7F = invisible
trap_steps:
        .byte $02,$04                    ; 5E5B
        .byte $03,$04                    ; 5E5D
        .byte $04,$04                    ; 5E5F
        .byte $05,$04                    ; 5E61
        .byte $06,$02                    ; 5E63
        .byte $05,$02                    ; 5E65
        .byte $04,$02                    ; 5E67
        .byte $03,$02                    ; 5E69
        .byte $02,$02                    ; 5E6B
        .byte $7F,$02                    ; 5E6D
        .byte $7F,$02                    ; 5E6F

; 6809 code 5E71-5EAF, not run: item_door (code5/stage_item_code.asm), door_show_step (code5/stage_item_code.asm)
        .byte $6A,$88,$19,$26,$26,$A6,$88,$16,$2B,$0C,$6C,$88,$18,$A6,$88,$18
        .byte $81,$02,$25,$18,$24,$05,$6A,$88,$18,$2A,$11,$6F,$84,$A6,$88,$16
        .byte $2A,$04,$7F,$0E,$18,$39,$86,$01,$B7,$0E,$18,$39,$10,$8E,$5E,$B0
        .byte $A6,$88,$18,$48,$E6,$A6,$E7,$02,$4C,$E6,$A6,$E7,$88,$19,$39

; Pose, time in updates
door_steps:
        .byte $00,$04                    ; 5EB0
        .byte $01,$04                    ; 5EB2

; 6809 code 5EB4-5F35, not run: item_lift_door (code3/stage_item_code.asm), lift_door_step (code3/stage_item_code.asm), lift_door_show_step
; (code3/stage_item_code.asm)
        .byte $B6,$0E,$16,$1F,$89,$84,$20,$26,$2F,$C5,$18,$27,$2A,$B6,$0E,$16
        .byte $85,$10,$27,$0A,$A6,$88,$16,$84,$7F,$A7,$88,$16,$20,$08,$A6,$88
        .byte $16,$8A,$80,$A7,$88,$16,$B6,$0E,$16,$84,$C7,$8A,$20,$B7,$0E,$16
        .byte $86,$11,$BD,$66,$E2,$20,$01,$39,$6A,$88,$19,$26,$FA,$A6,$88,$16
        .byte $2B,$1D,$A6,$88,$18,$81,$04,$27,$28,$6C,$88,$18,$A6,$88,$18,$81
        .byte $04,$25,$1E,$B6,$0E,$16,$84,$07,$8A,$80,$B7,$0E,$16,$20,$12,$A6
        .byte $88,$18,$27,$0D,$6A,$88,$18,$26,$08,$B6,$0E,$16,$84,$07,$B7,$0E
        .byte $16,$10,$8E,$5F,$36,$A6,$88,$18,$E6,$A6,$E7,$02,$C6,$04,$E7,$88
        .byte $19,$39

; Pose by step 0-4; $7F = invisible, the open door shows the background
lift_door_pose:
        .byte $00,$01,$02,$03,$7F        ; 5F36

; 6809 code 5F3B-5F46, not run: item_ambusher (code2/stage_item_code.asm)
        .byte $10,$8E,$5F,$48,$A6,$88,$1B,$84,$01,$48,$6E,$B6

        .byte $39                        ; 5F47  unreached RTS
item_ambusher_tbl:
        .dbyt $5F4C                      ; 5F48  ambusher_wait
        .dbyt $5FBF                      ; 5F4A  ambusher_strike

; 6809 code 5F4C-5FF6, not run: ambusher_wait (code2/stage_item_code.asm), ambusher_roll (code2/stage_item_code.asm), ambusher_wait_exit
; (code2/stage_item_code.asm), ambusher_strike (code2/stage_item_code.asm)
        .byte $32,$71,$6F,$62,$6F,$65,$DC,$3C,$10,$83,$16,$3E,$25,$62,$10,$83
        .byte $18,$72,$24,$5C,$EC,$04,$B3,$03,$A6,$ED,$E4,$2A,$0B,$CC,$00,$00
        .byte $A3,$E4,$ED,$E4,$86,$80,$A7,$62,$EC,$04,$B3,$04,$04,$ED,$63,$2A
        .byte $0B,$CC,$00,$00,$A3,$63,$ED,$63,$86,$80,$A7,$65,$B6,$03,$A2,$2A
        .byte $10,$A6,$03,$A8,$62,$26,$0A,$EC,$E4,$10,$83,$00,$80,$24,$02,$25
        .byte $13,$B6,$04,$00,$2A,$1A,$A6,$03,$A8,$65,$26,$14,$EC,$63,$10,$83
        .byte $00,$80,$24,$0C,$BD,$4D,$B3,$84,$1B,$26,$05,$86,$01,$A7,$88,$1B
        .byte $32,$6F,$39,$10,$8E,$5F,$F7,$A6,$88,$1B,$2B,$0E,$BD,$FE,$64,$A6
        .byte $A0,$AA,$03,$A7,$02,$A6,$A4,$A7,$88,$19,$6A,$88,$19,$26,$17,$6C
        .byte $88,$18,$A6,$88,$18,$81,$04,$24,$0E,$48,$E6,$A6,$EA,$03,$E7,$02
        .byte $4C,$E6,$A6,$E7,$88,$19,$39,$6F,$88,$1B,$39

; Pose, time in updates. Pose 1 and 2 = spear out
ambusher_steps:
        .byte $00,$04                    ; 5FF7
        .byte $01,$04                    ; 5FF9
        .byte $02,$04                    ; 5FFB
        .byte $00,$04                    ; 5FFD

; 6809 code 5FFF-60C4, not run: text_print (code0/text.asm), text_put_char (code0/text.asm), hud_draw (code2/text.asm), hud_draw_marks (code2/text.asm)
        .byte $34,$7F,$32,$71,$1F,$43,$A7,$47,$84,$3F,$48,$8E,$61,$04,$10,$AE
        .byte $86,$6F,$42,$6F,$4C,$6F,$4D,$5F,$A6,$A0,$46,$46,$46,$46,$84,$E0
        .byte $A7,$48,$5D,$26,$02,$AE,$A1,$E6,$A0,$C1,$00,$27,$3B,$C1,$01,$27
        .byte $F4,$C1,$03,$26,$04,$C6,$01,$20,$DF,$C1,$02,$26,$08,$1F,$10,$E3
        .byte $A1,$1F,$01,$20,$E2,$C1,$05,$26,$04,$6F,$42,$20,$DA,$C1,$04,$26
        .byte $08,$63,$42,$E6,$A0,$E7,$45,$20,$CE,$C1,$06,$26,$06,$EC,$A1,$ED
        .byte $4C,$20,$C4,$BD,$60,$6B,$20,$BF,$32,$6F,$35,$FF,$A6,$47,$2A,$02
        .byte $C6,$20,$C0,$20,$4F,$E3,$4C,$AA,$48,$ED,$81,$6D,$42,$2A,$05,$A6
        .byte $45,$BD,$FE,$23,$39,$86,$00,$17,$FF,$76,$17,$00,$41,$BD,$64,$47
        .byte $4C,$81,$02,$25,$F8,$8E,$1F,$04,$10,$8E,$60,$C5,$86,$42,$E6,$A0
        .byte $ED,$88,$28,$E6,$A0,$ED,$81,$E6,$A0,$ED,$88,$28,$E6,$A0,$ED,$81
        .byte $30,$88,$3C,$E6,$A0,$ED,$88,$28,$E6,$A0,$ED,$81,$E6,$A0,$ED,$88
        .byte $28,$E6,$A0,$ED,$84,$39

hud_mark_tiles:
        .byte $D9,$D7,$DA,$D8,$DD,$DB,$DE,$DC ; 60C5  low bytes of the tiles: player 2, 1, 2, 1 of the upper row, then the lower row

; 6809 code 60CD-6103, not run: fg_fill_border (code2/text.asm)
        .byte $32,$7F,$C6,$20,$E7,$E4,$8E,$18,$42,$10,$8E,$1F,$82,$CC,$00,$62
        .byte $ED,$81,$ED,$A1,$6A,$E4,$26,$F5,$8E,$18,$00,$10,$8E,$18,$3E,$C6
        .byte $20,$E7,$E4,$CC,$00,$62,$ED,$84,$ED,$A4,$30,$88,$40,$31,$A8,$40
        .byte $6A,$E4,$26,$EF,$32,$61,$39

; Text messages, index = b5-0 of A in the call of $5FFF. Screen: 32 x 32 cells of 8 pixels, one word per cell, address = $1800 + row * 64 + column * 2.
; A message: colour 0-7 (goes to b7-5 of the first byte of the cell), address word, then characters and control codes:
; 00 end, 01 new address follows (same colour), 02 word added to the address, 03 new colour, address goes on, 04 n wait n frames after every
; character, 05 wait off, 06 word added to the tile codes. Only 00, 01 and 04 occur in the messages below.
; Calls from the fixed ROM go through $FEB0 or $FC50, from bank 3 through $FFC9. "row, column" below are the position of the first character.
text_table:
        .dbyt text_hud_labels            ; 6104  $00 labels of the score line, by hud_draw at the start of a mission
        .dbyt text_credit                ; 6106  $01 CREDIT, credit_draw $8431: start page and opening scenes
        .dbyt text_push_start            ; 6108  $02 PUSH START BUTTON, start page $8197
        .dbyt text_one_player_only       ; 610A  $03 1 PLAYER ONLY, start page $81AB with one credit
        .dbyt text_one_or_two            ; 610C  $04 ONE OR TWO PLAYERS, start page $81B4 with more credits
        .dbyt text_start                 ; 610E  $05 START, never printed
        .dbyt text_copyright             ; 6110  $06 copyright line, title page $8106
        .dbyt text_insert_coin           ; 6112  $07 INSERT COIN, title page $8110
        .dbyt text_get_ready             ; 6114  $08 GET READY!, never printed
        .dbyt text_game_over_p1          ; 6116  $09 GAME OVER left, $882F blinking and $88AB
        .dbyt text_game_over_p2          ; 6118  $0A GAME OVER right, $8832 blinking and $88B4
        .dbyt text_insert_coin_p1        ; 611A  $0B INSERT COIN left, $8830 blinking; with b7 it is also the eraser for GAME OVER and CONTINUE
        .dbyt text_insert_coin_p2        ; 611C  $0C INSERT COIN right, $8833 blinking, also the eraser
        .dbyt text_player1               ; 611E  $0D PLAYER1, never printed
        .dbyt text_player2               ; 6120  $0E PLAYER2, never printed
        .dbyt text_lets_fight            ; 6122  $0F LET'S FIGHT, exit_m3_2p_step1 $B08D before the final duel
        .dbyt text_mission1              ; 6124  $10 MISSION 1, opening scene $B3AA, erased by $854A
        .dbyt text_mission2              ; 6126  $11 MISSION 2, end of the mission before, $AF34
        .dbyt text_mission3              ; 6128  $12 MISSION 3, on the way to the lift, $AFAB
        .dbyt text_mission4              ; 612A  $13 MISSION 4, end of mission 3 $AF34 and opening scene $B3AA
        .dbyt text_bonus_point           ; 612C  $14 BONUS POINT, stage_end $8597
        .dbyt text_bonus_3000            ; 612E  $15 bonus after mission 1, $8594
        .dbyt text_bonus_5000            ; 6130  $16 bonus after mission 2
        .dbyt text_bonus_8000            ; 6132  $17 bonus after mission 3
        .dbyt text_push_1p               ; 6134  $18 PUSH 1P, $8831 blinking when a credit is there
        .dbyt text_push_2p               ; 6136  $19 PUSH 2P, $8834 and $8835 blinking when a credit is there
        .dbyt text_invade_base           ; 6138  $1A INVADE THE ENEMYS BASE., mission 3 between its two sections, $AF30
        .dbyt text_name_p1               ; 613A  $1B NAME left, name entry b3:6C7F
        .dbyt text_name_p2               ; 613C  $1C NAME right, name entry b3:6C86
        .dbyt text_rank_zeros            ; 613E  $1D last digits of the score table, never printed
        .dbyt text_ending                ; 6140  $1E MAY YOU LIVE HAPPILY FOREVER., last page of the staff roll b3:7403
        .dbyt text_time_over             ; 6142  $1F TIME OVER, clock_update b5:657F
        .dbyt text_japan_only            ; 6144  $20 THIS GAME IS FOR USE IN JAPAN ONLY, never printed by this ROM
        .dbyt text_continue_p1           ; 6146  $21 CONTINUE left, continue_blink $8948
        .dbyt text_continue_p2           ; 6148  $22 CONTINUE right, continue_blink $894C

; Score line in row 2: 1P 000000 HI 000000 2P 000000. The single zeros are the last digits; print_number writes over them.
text_hud_labels:
        .byte $00                        ; 614A
        .dbyt $1884                      ; 614B  row 2, column 2
        .byte "1P"                       ; 614D
        .byte $01                        ; 614F
        .dbyt $1894                      ; 6150  column 10, last digit of the score of player 1
        .byte "0"                        ; 6152
        .byte $01                        ; 6153
        .dbyt $1898                      ; 6154  column 12
        .byte "HI"                       ; 6156
        .byte $01                        ; 6158
        .dbyt $18A6                      ; 6159  column 19, last digit of the high score
        .byte "0"                        ; 615B
        .byte $01                        ; 615C
        .dbyt $18AA                      ; 615D  column 21
        .byte "2P"                       ; 615F
        .byte $01                        ; 6161
        .dbyt $18BA                      ; 6162  column 29, last digit of the score of player 2
        .byte "0"                        ; 6164
        .byte $00                        ; 6165
text_credit:
        .byte $00                        ; 6166
        .dbyt $1F56                      ; 6167  row 29, column 11; the number (field 4) follows in column 18
        .byte "CREDIT"                   ; 6169
        .byte $00                        ; 616F
text_push_start:
        .byte $00                        ; 6170
        .dbyt $1ED0                      ; 6171  row 27, column 8; blinks in turn with message $03 or $04
        .byte "PUSH START BUTTON"        ; 6173
        .byte $00                        ; 6184
text_one_player_only:
        .byte $00                        ; 6185
        .dbyt $1ED0                      ; 6186  row 27, column 8
        .byte "1 PLAYER ONLY"            ; 6188
        .byte $00                        ; 6195
text_one_or_two:
        .byte $00                        ; 6196
        .dbyt $1ED0                      ; 6197  row 27, column 8
        .byte "ONE OR TWO PLAYERS"       ; 6199
        .byte $00                        ; 61AB
text_start:
        .byte $00                        ; 61AC
        .dbyt $1B26                      ; 61AD  row 12, column 19
        .byte "START"                    ; 61AF
        .byte $00                        ; 61B4
text_copyright:
        .byte $00                        ; 61B5
        .dbyt $1F46                      ; 61B6  row 29, column 3
        .byte $87                        ; 61B8  code $87 = copyright sign
        .byte " 1987 TAITO CORPORATION"  ; 61B9
        .byte $00                        ; 61D0
text_insert_coin:
        .byte $00                        ; 61D1
        .dbyt $1ED6                      ; 61D2  row 27, column 11
        .byte " PUSH RUN! "              ; 61D4  (arcade: "INSERT COIN")
        .byte $00                        ; 61DF
text_get_ready:
        .byte $00                        ; 61E0
        .dbyt $1B1A                      ; 61E1  row 12, column 13
        .byte "GET READY!"               ; 61E3
        .byte $00                        ; 61ED
text_game_over_p1:
        .byte $00                        ; 61EE
        .dbyt $1904                      ; 61EF  row 4, column 2: below the score of player 1
        .byte "GAME OVER"                ; 61F1
        .byte $00                        ; 61FA
text_game_over_p2:
        .byte $00                        ; 61FB
        .dbyt $1928                      ; 61FC  row 4, column 20: below the score of player 2
        .byte "GAME OVER"                ; 61FE
        .byte $00                        ; 6207
text_insert_coin_p1:
        .byte $00                        ; 6208
        .dbyt $1904                      ; 6209  row 4, column 2, the longest text of this place, therefore used to erase the others
        .byte "INSERT COIN"              ; 620B
        .byte $00                        ; 6216
text_insert_coin_p2:
        .byte $00                        ; 6217
        .dbyt $1928                      ; 6218  row 4, column 20
        .byte "INSERT COIN"              ; 621A
        .byte $00                        ; 6225
text_player1:
        .byte $00                        ; 6226
        .dbyt $1B0A                      ; 6227  row 12, column 5
        .byte "PLAYER1"                  ; 6229
        .byte $00                        ; 6230
text_player2:
        .byte $00                        ; 6231
        .dbyt $1B0A                      ; 6232  row 12, column 5
        .byte "PLAYER2"                  ; 6234
        .byte $00                        ; 623B
text_lets_fight:
        .byte $00                        ; 623C
        .dbyt $1A4A                      ; 623D  row 9, column 5
        .byte "LET'S  FIGHT"             ; 623F
        .byte $01                        ; 624B
        .dbyt $1B0A                      ; 624C  row 12, column 5
        .byte "1PLAYER  VS  2PLAYER"     ; 624E
        .byte $00                        ; 6262
text_mission1:
        .byte $00                        ; 6263
        .dbyt $1B12                      ; 6264  row 12, column 9, like all MISSION texts: one eraser fits all
        .byte "MISSION 1"                ; 6266
        .byte $00                        ; 626F
text_mission2:
        .byte $00                        ; 6270
        .dbyt $1B12                      ; 6271  row 12, column 9
        .byte "MISSION 2"                ; 6273
        .byte $00                        ; 627C
text_mission3:
        .byte $00                        ; 627D
        .dbyt $1B12                      ; 627E  row 12, column 9
        .byte "MISSION 3"                ; 6280
        .byte $00                        ; 6289
text_mission4:
        .byte $00                        ; 628A
        .dbyt $1B12                      ; 628B  row 12, column 9
        .byte "MISSION 4"                ; 628D
        .byte $00                        ; 6296
text_bonus_point:
        .byte $00                        ; 6297
        .dbyt $1B0A                      ; 6298  row 12, column 5; the value stands behind it
        .byte "BONUS POINT"              ; 629A
        .byte $00                        ; 62A5
text_bonus_3000:
        .byte $00                        ; 62A6
        .dbyt $1B24                      ; 62A7  row 12, column 18
        .byte "3000!!"                   ; 62A9
        .byte $00                        ; 62AF
text_bonus_5000:
        .byte $00                        ; 62B0
        .dbyt $1B24                      ; 62B1  row 12, column 18
        .byte "5000!!"                   ; 62B3
        .byte $00                        ; 62B9
text_bonus_8000:
        .byte $00                        ; 62BA
        .dbyt $1B24                      ; 62BB  row 12, column 18
        .byte "8000!!"                   ; 62BD
        .byte $00                        ; 62C3
text_push_1p:
        .byte $00                        ; 62C4
        .dbyt $1904                      ; 62C5  row 4, column 2
        .byte "PUSH 1P"                  ; 62C7
        .byte $00                        ; 62CE
text_push_2p:
        .byte $00                        ; 62CF
        .dbyt $1928                      ; 62D0  row 4, column 20
        .byte "PUSH 2P"                  ; 62D2
        .byte $00                        ; 62D9
text_invade_base:
        .byte $00                        ; 62DA
        .dbyt $1A4A                      ; 62DB  row 9, column 5
        .byte "INVADE THE ENEMYS BASE."  ; 62DD
        .byte $00                        ; 62F4
text_name_p1:
        .byte $05                        ; 62F5  colour 5
        .dbyt $1904                      ; 62F6  row 4, column 2; the letters follow from column 7 (b3:6D62)
        .byte "NAME"                     ; 62F8
        .byte $00                        ; 62FC
text_name_p2:
        .byte $05                        ; 62FD
        .dbyt $192C                      ; 62FE  row 4, column 22; the letters follow from column 27
        .byte "NAME"                     ; 6300
        .byte $00                        ; 6304

; A 0 behind each score of the table of the best five (number fields 9-13). Not used: the scores are stored with their last digit.
text_rank_zeros:
        .byte $00                        ; 6305
        .dbyt $1AF2                      ; 6306  row 11, column 25
        .byte "0"                        ; 6308
        .byte $01                        ; 6309
        .dbyt $1BF2                      ; 630A  row 15
        .byte "0"                        ; 630C
        .byte $01                        ; 630D
        .dbyt $1CF2                      ; 630E  row 19
        .byte "0"                        ; 6310
        .byte $01                        ; 6311
        .dbyt $1DF2                      ; 6312  row 23
        .byte "0"                        ; 6314
        .byte $01                        ; 6315
        .dbyt $1EF2                      ; 6316  row 27
        .byte "0"                        ; 6318
        .byte $00                        ; 6319
text_ending:
        .byte $00                        ; 631A
        .dbyt $1A86                      ; 631B  row 10, column 3
        .byte $04,$04                    ; 631D  wait 4 frames per character
        .byte "MAY YOU LIVE"             ; 631F
        .byte $01                        ; 632B
        .dbyt $1C18                      ; 632C  row 16, column 12
        .byte "HAPPILY FOREVER."         ; 632E
        .byte $00                        ; 633E

; TIME OVER in letters of two tiles height: not text but tile numbers + $20
text_time_over:
        .byte $00                        ; 633F
        .dbyt $1BD4                      ; 6340  row 15, column 10: upper halves
        .byte $A4,$A5,$A6,$A7,$A8,$A9,$AA,$AB,$AC,$AD,$AE,$AF,$BC ; 6342
        .byte $01                        ; 634F
        .dbyt $1C14                      ; 6350  row 16: lower halves
        .byte $B0,$B1,$B2,$B3,$B4,$B5,$B6,$B7,$B8,$B9,$BA,$BB,$BD ; 6352
        .byte $00                        ; 635F
text_japan_only:
        .byte $00                        ; 6360
        .dbyt $198A                      ; 6361  row 6, column 5
        .byte "THIS GAME IS FOR USE"     ; 6363
        .byte $01                        ; 6377
        .dbyt $1A0A                      ; 6378  row 8, column 5, every second row from here
        .byte "IN JAPAN ONLY."           ; 637A
        .byte $01                        ; 6388
        .dbyt $1A8A                      ; 6389
        .byte "SALES,EXPORT,OR"          ; 638B
        .byte $01                        ; 639A
        .dbyt $1B0A                      ; 639B
        .byte "OPERATION OUTSIDE"        ; 639D
        .byte $01                        ; 63AE
        .dbyt $1B8A                      ; 63AF
        .byte "THIS TERRITORY MAY"       ; 63B1
        .byte $01                        ; 63C3
        .dbyt $1C0A                      ; 63C4
        .byte "VIOLATE INTERNATIONAL"    ; 63C6
        .byte $01                        ; 63DB
        .dbyt $1C8A                      ; 63DC
        .byte "COPYRIGHT AND TRADEMARK"  ; 63DE
        .byte $01                        ; 63F5
        .dbyt $1D0A                      ; 63F6
        .byte "LAWS AND THE VIOLATOR"    ; 63F8
        .byte $01                        ; 640D
        .dbyt $1D8A                      ; 640E
        .byte "SUBJECT TO SEVERE"        ; 6410
        .byte $01                        ; 6421
        .dbyt $1E0A                      ; 6422
        .byte "PENALTIES."               ; 6424
        .byte $00                        ; 642E
text_continue_p1:
        .byte $00                        ; 642F
        .dbyt $1904                      ; 6430  row 4, column 2
        .byte "CONTINUE"                 ; 6432
        .byte $00                        ; 643A
text_continue_p2:
        .byte $00                        ; 643B
        .dbyt $1928                      ; 643C  row 4, column 20
        .byte "CONTINUE"                 ; 643E
        .byte $00                        ; 6446

; 6809 code 6447-64C6, not run: print_number (code0/b5_hud.asm), print_digit (code0/b5_hud.asm)
        .byte $34,$7F,$32,$71,$1F,$43,$A7,$47,$6F,$42,$6F,$4C,$6F,$4D,$C6,$06
        .byte $3D,$C3,$64,$C7,$1F,$02,$AE,$A1,$A6,$A0,$A7,$4A,$6A,$4A,$44,$34
        .byte $01,$89,$00,$A7,$4B,$6F,$4E,$34,$10,$AE,$A1,$A6,$A4,$84,$07,$A7
        .byte $C4,$46,$46,$46,$46,$84,$E0,$A7,$48,$1F,$12,$35,$10,$4F,$35,$01
        .byte $24,$01,$43,$A7,$49,$A6,$4E,$E6,$A6,$6D,$49,$2B,$0A,$1F,$98,$54
        .byte $54,$54,$54,$8D,$12,$1F,$89,$8D,$0E,$6F,$49,$6C,$4E,$A6,$4E,$A1
        .byte $4B,$25,$E2,$32,$6F,$35,$FF,$34,$02,$C4,$0F,$CB,$30,$C1,$30,$27
        .byte $02,$6F,$4A,$A6,$4A,$27,$04,$6A,$4A,$C6,$20,$BD,$60,$6B,$35,$82

; BCD numbers for print_number, 6 bytes each: VRAM address word, digit count, address word of the number, colour
number_fields:
        .byte $18,$8A,$06,$03,$EB,$00    ; 64C7  field 0: score of player 1 ($03EB), row 2, column 5
        .byte $18,$9C,$06,$00,$23,$00    ; 64CD  field 1: high score ($0023), row 2, column 14
        .byte $1F,$BA,$02,$00,$48,$00    ; 64D3  field 2: two digits from $0048, row 30, column 29; never printed, $0048 is not used either
        .byte $1A,$E2,$02,$00,$28,$00    ; 64D9  field 3: two digits from $0028, row 11, column 17; never printed
        .byte $1F,$64,$02,$00,$21,$00    ; 64DF  field 4: credits, row 29, column 18
        .byte $18,$B0,$06,$04,$49,$00    ; 64E5  field 5: score of player 2 ($0449), row 2, column 24
        .byte $19,$0C,$02,$0E,$60,$00    ; 64EB  field 6: two digits from $0E60, row 4, column 6; never printed, from an older clock like fields 7 and 8
        .byte $19,$12,$01,$0E,$61,$00    ; 64F1  field 7: clock, tens ($0E61), row 4, column 9; never printed, clock_draw does it with large digits
        .byte $19,$14,$01,$0E,$62,$00    ; 64F7  field 8: clock, units ($0E62), row 4, column 10; never printed
        .byte $1A,$E6,$06,$0E,$73,$00    ; 64FD  fields 9-13: the best five scores, by hiscore_scores b3:6F7E; rows 11, 15, 19, 23, 27, column 19
        .byte $1B,$E6,$06,$0E,$79,$00    ; 6503  field 10
        .byte $1C,$E6,$06,$0E,$7F,$00    ; 6509  field 11
        .byte $1D,$E6,$06,$0E,$85,$00    ; 650F  field 12
        .byte $1E,$E6,$06,$0E,$8B,$00    ; 6515  field 13

; 6809 code 651B-6562, not run: clock_init (code5/b5_hud.asm)
        .byte $34,$36,$10,$8E,$65,$63,$96,$36,$81,$03,$26,$06,$0D,$37,$27,$02
        .byte $86,$04,$E6,$A6,$4F,$FD,$0E,$5D,$7F,$0E,$5F,$10,$8E,$66,$46,$86
        .byte $00,$8E,$19,$1A,$E6,$A0,$C1,$FF,$27,$04,$ED,$81,$20,$F6,$8E,$19
        .byte $5A,$E6,$A0,$C1,$FF,$27,$04,$ED,$81,$20,$F6,$BD,$65,$8B,$7F,$0E
        .byte $63,$86,$9F,$BD,$5F,$FF,$35,$B6

; Counts (BCD) for missions 0-3 and for mission 3 from section 1 on (the final duel)
clock_start_values:
        .byte $70,$70,$90,$90,$30        ; 6563  70, 70, 90, 90 and 30 counts

; 6809 code 6568-6641, not run: clock_update (code0/b5_hud.asm), clock_draw (code0/b5_hud.asm), clock_tick (code0/b5_hud.asm), hud_draw_lives
; (code5/b5_hud.asm)
        .byte $B6,$09,$F2,$2B,$5B,$B6,$0E,$63,$2B,$56,$BD,$65,$C9,$24,$0D,$B6
        .byte $0E,$63,$8A,$80,$B7,$0E,$63,$86,$1F,$BD,$5F,$FF,$B6,$0E,$5F,$10
        .byte $26,$00,$3D,$B6,$0E,$5E,$1F,$89,$44,$44,$44,$44,$84,$0F,$B7,$0E
        .byte $61,$C4,$0F,$F7,$0E,$62,$B6,$0E,$61,$8E,$66,$50,$48,$30,$86,$86
        .byte $00,$E6,$80,$FD,$19,$22,$E6,$80,$FD,$19,$62,$B6,$0E,$62,$48,$8E
        .byte $66,$50,$30,$86,$86,$00,$E6,$80,$FD,$19,$24,$E6,$80,$FD,$19,$64
        .byte $39,$96,$51,$84,$01,$27,$36,$7C,$0E,$5F,$96,$55,$10,$8E,$66,$42
        .byte $E6,$A6,$F1,$0E,$5F,$24,$1E,$7F,$0E,$5F,$B6,$0E,$5E,$8B,$99,$19
        .byte $B7,$0E,$5E,$81,$99,$26,$0E,$86,$59,$B7,$0E,$5E,$B6,$0E,$5D,$8B
        .byte $99,$19,$B7,$0E,$5D,$FC,$0E,$5D,$26,$03,$1A,$01,$39,$1C,$FE,$39
        .byte $34,$10,$B6,$03,$EA,$81,$09,$25,$02,$86,$09,$8E,$66,$50,$48,$30
        .byte $86,$86,$00,$E6,$80,$FD,$1F,$08,$E6,$80,$FD,$1F,$48,$B6,$04,$48
        .byte $81,$09,$25,$02,$86,$09,$8E,$66,$50,$48,$30,$86,$86,$00,$E6,$80
        .byte $FD,$1F,$30,$E6,$80,$FD,$1F,$70,$35,$90

; Ticks (of 2 passes) per count, minus 1, by difficulty 0-3: the clock is faster on harder settings
clock_rates:
        .byte $A0,$90,$78,$60            ; 6642  easy, normal, hard, hardest

; Tiles of the caption TIME, upper and lower row, each ended by $FF
clock_caption:
        .byte $63,$64,$65,$66,$FF        ; 6646  upper row
        .byte $6C,$6D,$6E,$6F,$FF        ; 664B  lower row

; Tiles of the digits 0-9: upper half, lower half
tall_digits:
        .byte $70,$7A                    ; 6650
        .byte $71,$7B                    ; 6652
        .byte $72,$7C                    ; 6654
        .byte $73,$7D                    ; 6656
        .byte $74,$7E                    ; 6658
        .byte $75,$7F                    ; 665A
        .byte $76,$80                    ; 665C
        .byte $77,$81                    ; 665E
        .byte $78,$82                    ; 6660
        .byte $79,$83                    ; 6662

; 6809 code 6664-6880, not run: hud_draw_energy (code0/b5_hud.asm), energy_bar_draw (code0/b5_hud.asm), energy_to_segments (code0/b5_hud.asm),
; damage_partner (code1/b5_hud.asm), sound_play_b5 (code3/b5_hud.asm), enemy_item_contact (code0/b5_item_contact.asm), player_item_contact
; (code0/b5_item_contact.asm), item_hit (code0/b5_item_contact.asm)
        .byte $B6,$03,$C1,$97,$00,$86,$C0,$97,$03,$CC,$1F,$4A,$DD,$01,$BD,$66
        .byte $87,$B6,$04,$1F,$97,$00,$86,$00,$97,$03,$CC,$1F,$72,$DD,$01,$BD
        .byte $66,$87,$39,$34,$50,$32,$7E,$96,$00,$BD,$66,$B8,$E7,$E4,$DE,$01
        .byte $86,$05,$A7,$61,$96,$03,$6D,$E4,$27,$0E,$C6,$61,$ED,$C1,$6A,$61
        .byte $6A,$E4,$26,$F8,$6D,$61,$27,$08,$C6,$60,$ED,$C1,$6A,$61,$26,$FA
        .byte $32,$62,$35,$D0,$5F,$4D,$27,$0D,$5C,$C1,$05,$25,$04,$C6,$05,$20
        .byte $04,$80,$0A,$2A,$F3,$39,$34,$02,$10,$AE,$88,$2D,$A6,$A8,$1F,$27
        .byte $08,$A0,$E4,$24,$01,$4F,$A7,$A8,$1F,$BD,$66,$64,$35,$82,$D6,$26
        .byte $26,$07,$F6,$38,$04,$C4,$04,$27,$03,$B7,$38,$0E,$39,$34,$40,$10
        .byte $AE,$88,$35,$A6,$A8,$16,$2B,$32,$A6,$88,$34,$2A,$2D,$E6,$A8,$17
        .byte $C1,$09,$26,$03,$BD,$75,$5D,$85,$02,$27,$1F,$32,$7E,$6F,$E4,$A6
        .byte $A8,$17,$81,$07,$27,$12,$81,$0E,$27,$0E,$81,$05,$27,$0A,$A6,$A8
        .byte $34,$85,$08,$26,$03,$7E,$67,$F4,$32,$62,$35,$C0,$34,$40,$A6,$88
        .byte $1B,$84,$3F,$81,$01,$26,$07,$A6,$88,$22,$81,$08,$27,$EC,$A6,$88
        .byte $34,$2A,$E7,$EE,$88,$35,$E6,$C8,$16,$2B,$DF,$E6,$C8,$17,$C1,$09
        .byte $26,$03,$BD,$75,$5D,$85,$02,$26,$54,$A6,$88,$43,$85,$40,$26,$1D
        .byte $85,$10,$27,$C6,$10,$8E,$68,$81,$A6,$C8,$17,$A6,$A6,$81,$16,$26
        .byte $B9,$86,$07,$A7,$88,$1B,$86,$09,$A7,$88,$1E,$20,$AD,$A6,$88,$21
        .byte $26,$A8,$A6,$88,$1B,$84,$3F,$81,$0D,$27,$9F,$81,$16,$27,$9B,$10
        .byte $AE,$88,$35,$A6,$A8,$17,$CE,$68,$81,$A6,$C6,$81,$FF,$27,$8B,$A7
        .byte $88,$1B,$10,$AF,$88,$41,$7E,$68,$7F,$32,$62,$35,$C0,$32,$7E,$A6
        .byte $88,$1B,$84,$3F,$81,$07,$26,$08,$A6,$02,$84,$7F,$81,$52,$27,$E9
        .byte $6F,$E4,$10,$AE,$88,$35,$A6,$A8,$17,$81,$07,$27,$DC,$81,$0E,$27
        .byte $D8,$81,$05,$27,$D4,$E6,$A8,$34,$C5,$01,$27,$CD,$C5,$04,$27,$10
        .byte $A6,$01,$4C,$46,$46,$46,$46,$A8,$A8,$34,$84,$60,$10,$26,$00,$89
        .byte $A6,$A8,$34,$84,$93,$A7,$A8,$34,$EC,$24,$A3,$04,$2A,$04,$86,$80
        .byte $A7,$E4,$6F,$61,$A6,$03,$A8,$E4,$27,$02,$6C,$61,$A6,$0F,$A8,$E4
        .byte $26,$06,$A6,$61,$88,$01,$A7,$61,$86,$01,$A7,$88,$1B,$A6,$61,$A7
        .byte $88,$22,$A6,$88,$1F,$A0,$88,$20,$24,$01,$4F,$A7,$88,$1F,$CE,$68
        .byte $90,$E6,$A8,$17,$C4,$3F,$A6,$01,$81,$02,$25,$1A,$A6,$C5,$81,$FF
        .byte $27,$14,$34,$34,$E6,$A8,$34,$8E,$03,$A2,$C5,$20,$27,$03,$30,$88
        .byte $5E,$BD,$F9,$46,$35,$34,$C1,$06,$26,$1F,$86,$11,$A7,$A8,$1B,$A6
        .byte $A8,$16,$2A,$15,$EE,$A8,$1F,$CC,$00,$00,$A7,$88,$16,$ED,$A8,$1F
        .byte $ED,$C8,$41,$A7,$C8,$21,$7A,$0E,$37,$32,$62,$35,$C0

; Player state that picks up item kind 0-$0E: $16 = lift with both hands (kinds 0, 3, 4), $0D = bend down (5, 6, 7, $0E), $FF = cannot be taken
item_pickup_states:
        .byte $16,$FF,$FF,$16,$16,$0D,$0D,$0D,$FF,$FF,$FF,$FF,$FF,$FF,$0D ; 6881

; Index into score_tbl for hitting an enemy with item kind 0-$11, $FF = none: $0B = 200, $0E = 500, $11 = 800 points
item_hit_scores:
        .byte $0B,$FF,$FF,$0B,$0B,$11,$0E,$FF,$FF ; 6890
        .byte $FF,$FF,$FF,$FF,$FF,$0B,$FF,$FF,$FF ; 6899

; 6809 code 68A2-69D5, not run: object_bullet_contact (code0/b5_item_contact.asm), enemy_remove_far (code0/b5_enemy_control.asm), enemy_throw_item
; (code0/b5_enemy_control.asm), enemy_too_close_to_throw (code0/b5_enemy_control.asm)
        .byte $A6,$88,$34,$2A,$28,$10,$AE,$88,$35,$A6,$A8,$17,$84,$7F,$81,$0F
        .byte $26,$1B,$86,$01,$A7,$88,$1B,$86,$01,$A7,$88,$22,$A6,$88,$1F,$A0
        .byte $88,$20,$24,$01,$4F,$A7,$88,$1F,$86,$02,$A7,$A8,$31,$39,$32,$7C
        .byte $B6,$0E,$2D,$26,$6B,$A6,$84,$84,$C0,$81,$C0,$26,$63,$EC,$06,$E3
        .byte $08,$ED,$E4,$DC,$3F,$C3,$01,$80,$10,$A3,$E4,$25,$16,$EC,$E4,$C3
        .byte $00,$40,$81,$FF,$27,$16,$10,$93,$3F,$25,$11,$A6,$84,$8A,$40,$A7
        .byte $84,$20,$3D,$A6,$88,$15,$85,$40,$26,$36,$20,$34,$6F,$84,$6D,$88
        .byte $17,$2A,$08,$B6,$09,$F2,$8A,$80,$B7,$09,$F2,$7A,$09,$EF,$A6,$88
        .byte $45,$27,$03,$7A,$0A,$B5,$A6,$88,$21,$27,$15,$10,$AE,$88,$41,$6F
        .byte $A4,$6F,$A8,$16,$6F,$A8,$1F,$6F,$A8,$20,$6F,$88,$21,$6F,$88,$42
        .byte $32,$64,$39,$A6,$88,$21,$81,$01,$26,$09,$B6,$0E,$37,$81,$01,$24
        .byte $6C,$25,$0B,$81,$04,$26,$66,$B6,$0E,$38,$81,$01,$24,$5F,$A6,$88
        .byte $1B,$84,$3F,$81,$00,$27,$0F,$81,$10,$26,$52,$A6,$88,$4B,$81,$04
        .byte $27,$04,$81,$06,$26,$47,$B6,$0E,$49,$81,$08,$24,$40,$B6,$0E,$48
        .byte $81,$E0,$24,$39,$81,$30,$25,$36,$BD,$FC,$00,$26,$30,$10,$8E,$69
        .byte $D6,$A6,$88,$1B,$84,$3F,$81,$07,$27,$07,$86,$07,$A7,$88,$1B,$20
        .byte $0F,$A6,$88,$1E,$E6,$01,$C1,$22,$25,$02,$C0,$17,$A1,$A5,$27,$0D
        .byte $A6,$01,$81,$22,$25,$02,$80,$17,$A6,$A6,$A7,$88,$1E,$39,$A6,$88
        .byte $4B,$81,$04,$27,$04,$81,$06,$26,$0A,$86,$11,$A7,$88,$1B,$86,$03
        .byte $A7,$88,$4E,$39

; Attack number of the throw by type 0-$0A, $22, $23 (index as above); $FF = this type never carries one
enemy_throw_attacks:
        .byte $0C,$0C,$FF,$0D,$FF,$FF,$FF,$FF,$03,$02,$FF,$03,$02 ; 69D6  types 0, 1 (not used), 3: $0D; 8 and $22: 3; 9 and $23: 2

; X range of the world in which items off the screen are kept, by mission. Then by area_no: highest X, lowest X
item_keep_ranges:
        .dbyt item_keep_mission0         ; 69E3
        .dbyt item_keep_mission1         ; 69E5
        .dbyt item_keep_mission2         ; 69E7
        .dbyt item_keep_mission3         ; 69E9
item_keep_mission0:
        .dbyt $01D4,$0020                ; 69EB  mission 0, areas 0-2
        .dbyt $03C8,$01D8                ; 69EF
        .dbyt $04F0,$0380                ; 69F3
item_keep_mission1:
        .dbyt $071E,$0510                ; 69F7  mission 1, areas 0-1
        .dbyt $08A0,$071E                ; 69FB
item_keep_mission2:
        .dbyt $0A09,$0800                ; 69FF  mission 2, areas 0-4
        .dbyt $0C10,$0A10                ; 6A03
        .dbyt $0F29,$0C10                ; 6A07
        .dbyt $1122,$0F30                ; 6A0B
        .dbyt $1430,$1126                ; 6A0F
item_keep_mission3:
        .dbyt $1A00,$1510                ; 6A13  mission 3, areas 0-1
        .dbyt $1BF0,$1510                ; 6A17

; 6809 code 6A1B-6B22, not run: item_remove_offscreen (code0/b5_enemy_control.asm), type2_try_shot (code2/b5_enemy_control.asm)
        .byte $B6,$09,$F2,$10,$2B,$00,$9A,$EC,$04,$C3,$00,$40,$10,$93,$3C,$25
        .byte $35,$96,$36,$10,$8E,$69,$E3,$48,$10,$AE,$A6,$96,$38,$48,$48,$31
        .byte $A6,$A6,$04,$81,$FF,$27,$1F,$DC,$3C,$10,$A3,$04,$24,$11,$EC,$A4
        .byte $10,$A3,$04,$25,$11,$DC,$3C,$C3,$01,$20,$10,$A3,$04,$24,$62,$EC
        .byte $22,$10,$A3,$04,$25,$5B,$A6,$88,$16,$2A,$0F,$10,$AE,$88,$1F,$A6
        .byte $A4,$2A,$07,$A6,$A8,$21,$27,$02,$20,$47,$A6,$88,$1B,$84,$3F,$E6
        .byte $88,$17,$C1,$05,$27,$0A,$C1,$06,$26,$0E,$81,$03,$27,$33,$26,$08
        .byte $81,$04,$27,$2D,$81,$10,$27,$29,$CC,$00,$00,$A7,$84,$ED,$88,$1F
        .byte $A7,$88,$16,$A6,$88,$17,$81,$07,$24,$17,$10,$8E,$73,$4B,$A6,$A6
        .byte $81,$FF,$27,$0D,$10,$8E,$73,$52,$10,$AE,$A6,$6D,$A4,$27,$02,$6A
        .byte $A4,$39,$34,$40,$32,$7D,$96,$38,$27,$5A,$A6,$01,$81,$02,$26,$54
        .byte $A6,$88,$15,$85,$40,$26,$4D,$A6,$88,$1B,$84,$3F,$81,$00,$26,$44
        .byte $FE,$0E,$4B,$A6,$C8,$1B,$84,$3F,$81,$05,$27,$38,$81,$01,$27,$34
        .byte $81,$04,$27,$30,$B6,$0E,$49,$81,$08,$24,$29,$B6,$0E,$48,$81,$39
        .byte $25,$22,$BD,$4D,$B3,$1F,$89,$84,$07,$10,$8E,$6B,$23,$A6,$A6,$2B
        .byte $13,$86,$07,$A7,$88,$1B,$86,$04,$A7,$88,$1E,$B6,$0E,$4A,$46,$46
        .byte $84,$80,$A7,$03,$32,$63,$35,$C0

type2_shot_chance:
        .byte $00,$00,$00,$00,$00,$00,$00,$00 ; 6B23  chance table of 8 entries: always shoot

; 6809 code 6B2B-6C3D, not run: enemies_leave (code0/b5_enemy_control.asm), drop_item (code5/b5_enemy_control.asm), enemy_face_target
; (code2/b5_enemy_control.asm), enemy_try_ladder (code2/b5_enemy_control.asm)
        .byte $32,$7F,$B6,$09,$F2,$2A,$37,$B6,$0E,$2D,$26,$32,$8E,$04,$5E,$6F
        .byte $E4,$A6,$84,$84,$C0,$81,$80,$26,$0D,$6F,$84,$7A,$09,$EF,$A6,$88
        .byte $45,$27,$03,$7A,$0A,$B5,$A6,$88,$21,$27,$08,$BD,$6B,$6C,$86,$01
        .byte $A7,$A8,$1B,$C6,$55,$3A,$6C,$E4,$A6,$E4,$81,$09,$25,$D3,$32,$61
        .byte $39,$34,$16,$10,$AE,$88,$41,$CC,$00,$00,$ED,$88,$41,$A7,$88,$40
        .byte $ED,$A8,$1F,$A7,$A8,$16,$6F,$88,$21,$86,$02,$A7,$A8,$1B,$A6,$03
        .byte $A7,$23,$A6,$A8,$34,$84,$93,$A7,$A8,$34,$A6,$01,$81,$02,$24,$0F
        .byte $C6,$44,$4D,$27,$02,$C6,$24,$AA,$A8,$34,$A7,$A8,$34,$20,$35,$A6
        .byte $A8,$34,$8A,$08,$A7,$A8,$34,$A6,$A8,$17,$84,$1F,$81,$05,$27,$15
        .byte $81,$06,$26,$20,$7C,$0E,$37,$B6,$0E,$37,$81,$02,$25,$16,$7A,$0E
        .byte $37,$6F,$A4,$20,$0F,$7C,$0E,$38,$B6,$0E,$38,$81,$02,$25,$05,$7A
        .byte $0E,$38,$6F,$A4,$35,$96,$32,$7D,$6F,$88,$37,$B6,$0E,$4A,$85,$02
        .byte $26,$15,$10,$BE,$0E,$4B,$A6,$A8,$31,$84,$18,$26,$07,$B6,$0E,$49
        .byte $81,$08,$25,$03,$6C,$88,$37,$A6,$88,$38,$84,$0F,$81,$03,$27,$0C
        .byte $5F,$B6,$0E,$4A,$85,$01,$27,$02,$CA,$80,$E7,$03,$32,$63,$39,$34
        .byte $7E,$10,$8E,$6C,$3E,$A6,$01,$81,$22,$25,$02,$80,$17,$A6,$A6,$26
        .byte $10,$10,$BE,$0E,$4B,$A6,$88,$1B,$84,$3F,$81,$12,$27,$03,$BD,$6C
        .byte $4B,$35,$FE

; 0 = the type can climb: 0 and 1 (not used), 3, 8, 9, $22, $23. $FF for types 2, 4-7 and $0A. Also used at $6D3B
ladder_types:
        .byte $00,$00,$FF,$00,$FF,$FF,$FF,$FF,$00,$00,$FF,$00,$00 ; 6C3E  index: type 0-$0A, $22, $23

; 6809 code 6C4B-7257, not run: enemy_ladder_start (code2/b5_enemy_control.asm), enemy_mode_f_check (code2/b5_enemy_control.asm), enemy_remove_mission1
; (code5/b5_enemy_control.asm), player_time_over (code0/b5_enemy_control.asm), enemy_remove_mission2 (code5/b5_enemy_control.asm), enemy_remove
; (code5/b5_enemy_control.asm), rank_add_p1 (code2/b5_enemy_ranking.asm), rank_add_p2 (code2/b5_enemy_ranking.asm), rank_add_nearer
; (code2/b5_enemy_ranking.asm), rank_sort_all (code2/b5_enemy_ranking.asm), rank_sort (code2/b5_enemy_ranking.asm), rank_assign_p1
; (code2/b5_enemy_ranking.asm), rank_assign_p2 (code2/b5_enemy_ranking.asm), rank_assign_both (code2/b5_enemy_ranking.asm), enemy_ptr_from_index
; (code2/b5_enemy_ranking.asm), sign_update (code0/b5_scroll_sign_items.asm)
        .byte $34,$20,$32,$7C,$86,$02,$A7,$E4,$EC,$28,$A3,$08,$10,$27,$00,$B8
        .byte $2A,$15,$ED,$61,$CC,$00,$00,$A3,$61,$10,$83,$00,$60,$10,$25,$00
        .byte $A7,$86,$03,$A7,$E4,$20,$08,$10,$83,$00,$38,$10,$25,$00,$99,$B6
        .byte $0B,$4D,$84,$0F,$10,$27,$00,$90,$A6,$88,$21,$27,$17,$A6,$01,$81
        .byte $02,$10,$25,$00,$83,$A6,$88,$21,$81,$03,$25,$08,$81,$04,$27,$04
        .byte $81,$07,$26,$74,$A6,$88,$32,$84,$BF,$A7,$88,$32,$5F,$B6,$0B,$4A
        .byte $81,$01,$27,$2E,$81,$02,$26,$1C,$EC,$08,$10,$83,$01,$10,$25,$22
        .byte $10,$83,$01,$60,$24,$1C,$10,$8E,$0D,$FB,$EC,$A1,$ED,$04,$EC,$A1
        .byte $ED,$06,$25,$44,$81,$03,$27,$0A,$E6,$88,$32,$CA,$40,$E7,$88,$32
        .byte $C6,$80,$E7,$61,$C4,$0F,$1F,$98,$4C,$A7,$62,$10,$8E,$0E,$0B,$A6
        .byte $A5,$A1,$62,$24,$23,$6C,$A5,$A6,$61,$A7,$88,$38,$A6,$E4,$A7,$88
        .byte $37,$86,$12,$A7,$88,$1B,$A6,$88,$31,$8A,$10,$5D,$26,$02,$8A,$08
        .byte $A7,$88,$31,$EC,$64,$ED,$88,$2D,$32,$64,$35,$A0,$96,$36,$D6,$37
        .byte $10,$83,$02,$01,$26,$3F,$DC,$3C,$10,$83,$11,$00,$25,$37,$DC,$3F
        .byte $10,$83,$01,$20,$24,$2F,$B6,$03,$D3,$BA,$04,$31,$84,$08,$26,$25
        .byte $10,$8E,$6C,$3E,$A6,$01,$81,$22,$25,$02,$80,$17,$A6,$A6,$26,$15
        .byte $A6,$88,$38,$84,$0F,$81,$0F,$27,$0C,$A6,$88,$31,$85,$08,$27,$05
        .byte $86,$0F,$A7,$88,$38,$39,$34,$40,$96,$36,$81,$01,$26,$65,$DC,$3C
        .byte $10,$83,$06,$18,$25,$5D,$CC,$06,$00,$10,$A3,$04,$25,$55,$6F,$84
        .byte $6F,$88,$13,$6F,$88,$15,$7A,$09,$EF,$A6,$88,$45,$27,$03,$7A,$0A
        .byte $B5,$A6,$88,$17,$2A,$08,$B6,$09,$F2,$8A,$80,$B7,$09,$F2,$A6,$88
        .byte $21,$27,$30,$10,$AE,$88,$41,$CC,$00,$00,$A7,$A4,$A7,$88,$21,$ED
        .byte $88,$41,$ED,$A8,$1F,$A7,$A8,$16,$A6,$A8,$17,$81,$07,$24,$14,$CE
        .byte $73,$4B,$A6,$C6,$81,$FF,$27,$0B,$CE,$73,$52,$EE,$C6,$6D,$C4,$27
        .byte $02,$6A,$C4,$35,$C0,$34,$20,$FC,$0E,$5D,$10,$26,$00,$7C,$A6,$88
        .byte $1B,$84,$7F,$81,$01,$27,$73,$81,$00,$26,$13,$A6,$88,$37,$81,$02
        .byte $25,$53,$86,$01,$A7,$88,$1B,$86,$01,$A7,$88,$22,$20,$5C,$E6,$88
        .byte $15,$C5,$40,$26,$55,$84,$F7,$A7,$88,$4C,$A6,$88,$1B,$84,$3F,$81
        .byte $06,$27,$0C,$81,$08,$27,$08,$81,$09,$27,$04,$86,$0A,$26,$26,$10
        .byte $AE,$88,$2D,$A6,$A8,$16,$84,$F9,$A7,$A8,$16,$A6,$21,$81,$02,$24
        .byte $0F,$86,$01,$A7,$A8,$1B,$86,$08,$A7,$A8,$22,$6F,$A8,$1F,$20,$05
        .byte $86,$00,$A7,$A8,$1B,$86,$01,$A7,$88,$1B,$86,$08,$A7,$88,$22,$6F
        .byte $88,$1F,$A6,$88,$16,$84,$F9,$A7,$88,$16,$35,$A0,$34,$40,$0D,$37
        .byte $27,$6B,$DC,$3F,$10,$83,$01,$70,$25,$61,$EC,$08,$E3,$06,$C3,$00
        .byte $10,$10,$93,$3F,$24,$55,$6F,$84,$6F,$88,$13,$6F,$88,$15,$7A,$09
        .byte $EF,$A6,$88,$45,$27,$03,$7A,$0A,$B5,$A6,$88,$17,$2A,$08,$B6,$09
        .byte $F2,$8A,$80,$B7,$09,$F2,$A6,$88,$21,$27,$30,$10,$AE,$88,$41,$CC
        .byte $00,$00,$A7,$A4,$A7,$88,$21,$A7,$A8,$16,$ED,$88,$41,$ED,$A8,$1F
        .byte $A6,$A8,$17,$81,$07,$24,$14,$CE,$73,$4B,$A6,$C6,$81,$FF,$27,$0B
        .byte $CE,$73,$52,$EE,$C6,$6D,$C4,$27,$02,$6A,$C4,$35,$C0,$CC,$11,$20
        .byte $10,$A3,$04,$24,$F6,$7E,$6E,$71,$A6,$88,$3A,$81,$40,$24,$27,$1F
        .byte $89,$3D,$34,$06,$A6,$88,$3B,$1F,$89,$3D,$E3,$E4,$34,$02,$10,$8E
        .byte $00,$81,$96,$80,$C6,$02,$3D,$31,$AB,$35,$02,$A7,$A0,$B6,$09,$F0
        .byte $A7,$A4,$0C,$80,$35,$86,$34,$02,$10,$8E,$00,$94,$96,$93,$C6,$02
        .byte $3D,$31,$AB,$35,$02,$A7,$A0,$B6,$09,$F0,$A7,$A4,$0C,$93,$39,$A6
        .byte $88,$3C,$81,$40,$24,$27,$1F,$89,$3D,$34,$06,$A6,$88,$3D,$1F,$89
        .byte $3D,$E3,$E4,$34,$02,$10,$8E,$00,$A7,$96,$A6,$C6,$02,$3D,$31,$AB
        .byte $35,$02,$A7,$A0,$B6,$09,$F0,$A7,$A4,$0C,$A6,$35,$86,$34,$02,$10
        .byte $8E,$00,$BA,$96,$B9,$C6,$02,$3D,$31,$AB,$35,$02,$A7,$A0,$B6,$09
        .byte $F0,$A7,$A4,$0C,$B9,$39,$A6,$88,$3A,$A1,$88,$3C,$27,$08,$10,$25
        .byte $FF,$66,$10,$24,$FF,$A9,$A6,$88,$3B,$A1,$88,$3D,$10,$25,$FF,$58
        .byte $10,$24,$FF,$9B,$10,$8E,$00,$81,$96,$80,$5F,$BD,$6F,$AA,$10,$8E
        .byte $00,$94,$96,$93,$5F,$BD,$6F,$AA,$10,$8E,$00,$A7,$96,$A6,$C6,$01
        .byte $BD,$6F,$AA,$10,$8E,$00,$BA,$96,$B9,$C6,$01,$BD,$6F,$AA,$39,$34
        .byte $70,$4D,$27,$60,$97,$00,$D7,$05,$10,$9F,$01,$9E,$01,$31,$02,$0F
        .byte $03,$0F,$04,$96,$03,$4C,$91,$00,$24,$46,$0C,$03,$A6,$A1,$A1,$81
        .byte $25,$2E,$26,$3A,$A6,$3F,$97,$0F,$BD,$71,$F3,$DE,$0E,$E6,$C8,$3B
        .byte $0D,$05,$27,$03,$E6,$C8,$3D,$A6,$1F,$97,$0F,$BD,$71,$F3,$DE,$0E
        .byte $0D,$05,$27,$07,$E1,$C8,$3D,$24,$15,$25,$05,$E1,$C8,$3B,$24,$0E
        .byte $EC,$1E,$34,$06,$EC,$3E,$ED,$1E,$35,$06,$ED,$3E,$0C,$04,$20,$B3
        .byte $96,$04,$26,$A7,$35,$F0,$A6,$A1,$97,$0F,$BD,$71,$F3,$9E,$0E,$A6
        .byte $88,$14,$84,$BF,$A7,$88,$14,$A6,$88,$39,$84,$7F,$91,$00,$27,$24
        .byte $E6,$88,$17,$2A,$08,$4D,$27,$54,$6F,$88,$39,$20,$4F,$A6,$88,$38
        .byte $84,$7F,$81,$06,$27,$0E,$A6,$88,$1B,$84,$3F,$81,$05,$27,$05,$96
        .byte $00,$A7,$88,$39,$EC,$08,$10,$B3,$03,$AA,$27,$07,$86,$80,$A7,$88
        .byte $39,$20,$29,$A6,$88,$39,$84,$7F,$26,$03,$BF,$03,$DE,$81,$03,$24
        .byte $07,$8E,$03,$F6,$E6,$3E,$E7,$86,$A6,$88,$38,$84,$7F,$81,$06,$27
        .byte $0B,$A6,$88,$1B,$84,$3F,$81,$05,$27,$02,$0C,$00,$0C,$01,$39,$A6
        .byte $A1,$97,$0F,$BD,$71,$F3,$9E,$0E,$A6,$88,$14,$8A,$40,$A7,$88,$14
        .byte $A6,$88,$39,$84,$7F,$91,$00,$27,$24,$E6,$88,$17,$2A,$08,$4D,$27
        .byte $54,$6F,$88,$39,$20,$4F,$A6,$88,$38,$84,$7F,$81,$06,$27,$0E,$A6
        .byte $88,$1B,$84,$3F,$81,$05,$27,$05,$96,$00,$A7,$88,$39,$EC,$08,$10
        .byte $B3,$04,$08,$27,$07,$86,$80,$A7,$88,$39,$20,$29,$A6,$88,$39,$84
        .byte $7F,$26,$03,$BF,$04,$3C,$81,$03,$24,$07,$8E,$04,$54,$E6,$3E,$E7
        .byte $86,$A6,$88,$38,$84,$7F,$81,$06,$27,$0B,$A6,$88,$1B,$84,$3F,$81
        .byte $05,$27,$02,$0C,$00,$0C,$01,$39,$A6,$A1,$97,$0F,$BD,$71,$F3,$9E
        .byte $0E,$96,$04,$26,$73,$A6,$88,$14,$84,$BF,$A7,$88,$14,$A6,$88,$39
        .byte $84,$7F,$91,$00,$27,$27,$E6,$88,$17,$2A,$0B,$4D,$10,$27,$00,$C5
        .byte $6F,$88,$39,$7E,$71,$F0,$A6,$88,$38,$84,$7F,$81,$06,$27,$0E,$A6
        .byte $88,$1B,$84,$3F,$81,$05,$27,$05,$96,$00,$A7,$88,$39,$EC,$08,$10
        .byte $B3,$03,$AA,$27,$08,$86,$80,$A7,$88,$39,$7E,$71,$F0,$A6,$88,$39
        .byte $84,$7F,$26,$03,$BF,$03,$DE,$81,$03,$24,$07,$8E,$03,$F6,$E6,$3E
        .byte $E7,$86,$A6,$88,$38,$84,$7F,$81,$06,$27,$7A,$A6,$88,$1B,$84,$3F
        .byte $81,$05,$27,$71,$0C,$00,$20,$6D,$A6,$88,$14,$8A,$40,$A7,$88,$14
        .byte $A6,$88,$39,$84,$7F,$91,$01,$27,$24,$E6,$88,$17,$2A,$08,$4D,$27
        .byte $54,$6F,$88,$39,$20,$4F,$A6,$88,$38,$84,$7F,$81,$06,$27,$0E,$A6
        .byte $88,$1B,$84,$3F,$81,$05,$27,$05,$96,$01,$A7,$88,$39,$EC,$08,$10
        .byte $B3,$04,$08,$27,$07,$86,$80,$A7,$88,$39,$20,$29,$A6,$88,$39,$84
        .byte $7F,$26,$03,$BF,$04,$3C,$81,$03,$24,$07,$8E,$04,$54,$E6,$3E,$E7
        .byte $86,$A6,$88,$38,$84,$7F,$81,$06,$27,$0B,$A6,$88,$1B,$84,$3F,$81
        .byte $05,$27,$02,$0C,$01,$0C,$05,$39,$34,$36,$8E,$04,$5E,$96,$0F,$C6
        .byte $55,$3D,$30,$8B,$9F,$0E,$35,$B6,$7D,$0E,$3F,$27,$4F,$B6,$0E,$3F
        .byte $2B,$0E,$8A,$80,$B7,$0E,$3F,$CC,$00,$00,$B7,$0E,$40,$FD,$0E,$41
        .byte $7C,$0E,$41,$F6,$0E,$41,$10,$8E,$72,$58,$B6,$0E,$40,$E1,$A6,$25
        .byte $2B,$B6,$0E,$40,$88,$01,$B7,$0E,$40,$7F,$0E,$41,$4D,$27,$0C,$7C
        .byte $0E,$42,$34,$02,$86,$12,$BD,$66,$E2,$35,$02,$BD,$72,$5A,$B6,$0E
        .byte $42,$81,$04,$25,$07,$7F,$0E,$3F,$4F,$BD,$72,$5A,$39

; Passes per phase: dark, lit
sign_times:
        .byte $10,$20                    ; 7258

; 6809 code 725A-7289, not run: sign_draw (code5/b5_scroll_sign_items.asm)
        .byte $34,$40,$32,$7C,$A7,$E4,$86,$04,$A7,$61,$10,$8E,$72,$8A,$CE,$1A
        .byte $AC,$86,$04,$A7,$62,$86,$63,$E6,$A0,$6D,$E4,$26,$02,$5F,$4F,$ED
        .byte $C1,$6A,$62,$26,$F2,$33,$C8,$38,$6A,$61,$26,$E5,$32,$64,$35,$C0

sign_tiles:
        .byte $7A,$7B,$7C,$7D            ; 728A  low bytes of the tiles, one row of the sign per line
        .byte $81,$82,$83,$84            ; 728E
        .byte $85,$86,$87,$88            ; 7292
        .byte $89,$8A,$8B,$8C            ; 7296

; 6809 code 729A-72A3, not run: b5_unused_rts, items_remove_behind (code4/b5_scroll_sign_items.asm)
        .byte $39,$96,$36,$48,$10,$8E,$72,$A5,$6E,$B6

        .byte $39                        ; 72A4  unreached RTS behind the jump
items_remove_tbl:
        .dbyt $72AD                      ; 72A5  items_remove_left  mission 0: leaves to the right
        .dbyt $72F9                      ; 72A7  items_remove_above  mission 1: leaves upwards
        .dbyt $72AD                      ; 72A9  items_remove_left  mission 2
        .dbyt $72AD                      ; 72AB  items_remove_left  mission 3

; 6809 code 72AD-734A, not run: items_remove_left (code4/b5_scroll_sign_items.asm), items_remove_above (code4/b5_scroll_sign_items.asm)
        .byte $32,$7F,$8E,$07,$5B,$6F,$E4,$A6,$84,$2A,$33,$A6,$88,$16,$2A,$08
        .byte $10,$AE,$88,$1F,$A6,$A4,$2B,$26,$EC,$04,$C3,$00,$10,$10,$93,$3C
        .byte $24,$1C,$6F,$84,$A6,$88,$17,$81,$07,$24,$13,$10,$8E,$73,$4B,$A6
        .byte $A6,$81,$FF,$27,$09,$10,$8E,$73,$52,$10,$AE,$A6,$6A,$A4,$C6,$21
        .byte $3A,$6C,$E4,$A6,$E4,$81,$10,$25,$BE,$32,$61,$39,$32,$7C,$8E,$07
        .byte $5B,$6F,$E4,$A6,$84,$2A,$39,$A6,$88,$16,$2A,$08,$10,$AE,$88,$1F
        .byte $A6,$A4,$2B,$2C,$EC,$08,$E3,$06,$ED,$61,$DC,$3F,$C3,$01,$10,$10
        .byte $A3,$61,$24,$1C,$6F,$84,$A6,$88,$17,$81,$07,$24,$13,$10,$8E,$73
        .byte $4B,$A6,$A6,$81,$FF,$27,$09,$10,$8E,$73,$52,$10,$AE,$A6,$6A,$A4
        .byte $C6,$21,$3A,$6C,$E4,$A6,$E4,$81,$10,$25,$B8,$32,$64,$39

; Offset into item_counter_ptrs by item kind 0-6, $FF = not counted
item_counter_index:
        .byte $04,$FF,$FF,$08,$06,$02,$00 ; 734B

; Addresses of the item counters: kind 6, 5, 0, 4, 3
item_counter_ptrs:
        .dbyt $0E37                      ; 7352  offset 0: kind 6 (knife)
        .dbyt $0E38                      ; 7354  offset 2: kind 5 (dynamite)
        .dbyt $0E39                      ; 7356  offset 4: kind 0
        .dbyt $0E3A                      ; 7358  offset 6: kind 4
        .dbyt $0E3B                      ; 735A  offset 8: kind 3

; 6809 code 735C-73A8, not run: attack_prepare (code1/b5_attacks.asm)
        .byte $34,$36,$10,$8E,$73,$A9,$A6,$01,$81,$22,$25,$02,$80,$17,$80,$02
        .byte $48,$10,$AE,$A6,$96,$36,$48,$10,$AE,$A6,$A6,$88,$1E,$A6,$A6,$A7
        .byte $88,$3F,$A6,$88,$3E,$8A,$80,$A7,$88,$3E,$A6,$01,$81,$03,$27,$04
        .byte $81,$0A,$26,$17,$A6,$88,$1E,$81,$04,$27,$04,$81,$13,$26,$0C,$A6
        .byte $03,$88,$80,$A7,$03,$A6,$02,$88,$80,$A7,$02,$35,$B6

; Calls (one per 2 passes) to wait before an attack starts: enemy type (2-$0A, then $22 and $23) -> mission 0-3 -> attack number +$1E.
; 1 = no delay. Only two attacks wait: attack 1 of type 8 and attack 5 of type 9, both the jump kick.
attack_delay_types:
        .dbyt attack_delays_02           ; 73A9  enemy type $02
        .dbyt attack_delays_03           ; 73AB  enemy type $03
        .dbyt attack_delays_04           ; 73AD  enemy type $04
        .dbyt attack_delays_05           ; 73AF  enemy type $05
        .dbyt attack_delays_06           ; 73B1  enemy type $06
        .dbyt attack_delays_07           ; 73B3  enemy type $07
        .dbyt attack_delays_08           ; 73B5  enemy type $08
        .dbyt attack_delays_09           ; 73B7  enemy type $09
        .dbyt attack_delays_0a           ; 73B9  enemy type $0A
        .dbyt attack_delays_22           ; 73BB  enemy type $22
        .dbyt attack_delays_23           ; 73BD  enemy type $23
attack_delays_02:
        .dbyt attack_delays_02_m0        ; 73BF
        .dbyt attack_delays_02_m1        ; 73C1
        .dbyt attack_delays_02_m2        ; 73C3
        .dbyt attack_delays_02_m3        ; 73C5
attack_delays_03:
        .dbyt attack_delays_03_m0        ; 73C7
        .dbyt attack_delays_03_m1        ; 73C9
        .dbyt attack_delays_03_m2        ; 73CB
        .dbyt attack_delays_03_m3        ; 73CD
attack_delays_04:
        .dbyt attack_delays_04_m0        ; 73CF
        .dbyt attack_delays_04_m1        ; 73D1
        .dbyt attack_delays_04_m2        ; 73D3
        .dbyt attack_delays_04_m3        ; 73D5
attack_delays_05:
        .dbyt attack_delays_05_m0        ; 73D7
        .dbyt attack_delays_05_m1        ; 73D9
        .dbyt attack_delays_05_m2        ; 73DB
        .dbyt attack_delays_05_m3        ; 73DD
attack_delays_06:
        .dbyt attack_delays_06_m0        ; 73DF
        .dbyt attack_delays_06_m1        ; 73E1
        .dbyt attack_delays_06_m2        ; 73E3
        .dbyt attack_delays_06_m3        ; 73E5
attack_delays_07:
        .dbyt attack_delays_07_m0        ; 73E7
        .dbyt attack_delays_07_m1        ; 73E9
        .dbyt attack_delays_07_m2        ; 73EB
        .dbyt attack_delays_07_m3        ; 73ED
attack_delays_08:
        .dbyt attack_delays_08_m0        ; 73EF
        .dbyt attack_delays_08_m1        ; 73F1
        .dbyt attack_delays_08_m2        ; 73F3
        .dbyt attack_delays_08_m3        ; 73F5
attack_delays_09:
        .dbyt attack_delays_09_m0        ; 73F7
        .dbyt attack_delays_09_m1        ; 73F9
        .dbyt attack_delays_09_m2        ; 73FB
        .dbyt attack_delays_09_m3        ; 73FD
attack_delays_0a:
        .dbyt attack_delays_0a_m0        ; 73FF
        .dbyt attack_delays_0a_m1        ; 7401
        .dbyt attack_delays_0a_m2        ; 7403
        .dbyt attack_delays_0a_m3        ; 7405
attack_delays_22:
        .dbyt attack_delays_22_m0        ; 7407
        .dbyt attack_delays_22_m1        ; 7409
        .dbyt attack_delays_22_m2        ; 740B
        .dbyt attack_delays_22_m3        ; 740D
attack_delays_23:
        .dbyt attack_delays_23_m0        ; 740F
        .dbyt attack_delays_23_m1        ; 7411
        .dbyt attack_delays_23_m2        ; 7413
        .dbyt attack_delays_23_m3        ; 7415
attack_delays_02_m0:
        .byte $01,$01,$01,$01,$01        ; 7417
attack_delays_02_m1:
        .byte $01,$01,$01,$01,$01        ; 741C
attack_delays_02_m2:
        .byte $01,$01,$01,$01,$01        ; 7421
attack_delays_02_m3:
        .byte $01,$01,$01,$01,$01        ; 7426
attack_delays_03_m0:
        .byte $01,$01,$01,$01,$01,$01,$01,$01,$01,$01 ; 742B
        .byte $01,$01,$01,$01,$01,$01,$01,$01,$01,$01 ; 7435
attack_delays_03_m1:
        .byte $01,$01,$01,$01,$01,$01,$01,$01,$01,$01 ; 743F
        .byte $01,$01,$01,$01,$01,$01,$01,$01,$01,$01 ; 7449
attack_delays_03_m2:
        .byte $01,$01,$01,$01,$01,$01,$01,$01,$01,$01 ; 7453
        .byte $01,$01,$01,$01,$01,$01,$01,$01,$01,$01 ; 745D
attack_delays_03_m3:
        .byte $01,$01,$01,$01,$01,$01,$01,$01,$01,$01 ; 7467
        .byte $01,$01,$01,$01,$01,$01,$01,$01,$01,$01 ; 7471
attack_delays_04_m0:
        .byte $01,$01,$01,$01            ; 747B
attack_delays_04_m1:
        .byte $01,$01,$01,$01            ; 747F
attack_delays_04_m2:
        .byte $01,$01,$01,$01            ; 7483
attack_delays_04_m3:
        .byte $01,$01,$01,$01            ; 7487
attack_delays_05_m0:
        .byte $01,$01,$01,$01            ; 748B
attack_delays_05_m1:
        .byte $01,$01,$01,$01            ; 748F
attack_delays_05_m2:
        .byte $01,$01,$01,$01            ; 7493
attack_delays_05_m3:
        .byte $01,$01,$01,$01            ; 7497
attack_delays_06_m0:
        .byte $01,$01,$01,$01,$01        ; 749B
attack_delays_06_m1:
        .byte $01,$01,$01,$01,$01        ; 74A0
attack_delays_06_m2:
        .byte $01,$01,$01,$01,$01        ; 74A5
attack_delays_06_m3:
        .byte $01,$01,$01,$01,$01        ; 74AA
attack_delays_07_m0:
        .byte $01,$01,$01,$01,$01        ; 74AF
attack_delays_07_m1:
        .byte $01,$01,$01,$01,$01        ; 74B4
attack_delays_07_m2:
        .byte $01,$01,$01,$01,$01        ; 74B9
attack_delays_07_m3:
        .byte $01,$01,$01,$01,$01        ; 74BE
attack_delays_08_m0:
        .byte $01,$10,$01,$01,$01,$01    ; 74C3  attack 1 (jump kick) waits 16 calls
attack_delays_08_m1:
        .byte $01,$10,$01,$01,$01,$01    ; 74C9  16 calls
attack_delays_08_m2:
        .byte $01,$0C,$01,$01,$01,$01    ; 74CF  12 calls
attack_delays_08_m3:
        .byte $01,$01,$01,$01,$01,$01    ; 74D5  no delay in the last mission
attack_delays_09_m0:
        .byte $01,$01,$01,$01,$01,$10    ; 74DB  attack 5 (jump kick) waits 16 calls
attack_delays_09_m1:
        .byte $01,$01,$01,$01,$01,$10    ; 74E1  16 calls
attack_delays_09_m2:
        .byte $01,$01,$01,$01,$01,$0C    ; 74E7  12 calls
attack_delays_09_m3:
        .byte $01,$01,$01,$01,$01,$01    ; 74ED  no delay in the last mission
attack_delays_0a_m0:
        .byte $01,$01,$01,$01,$01        ; 74F3
attack_delays_0a_m1:
        .byte $01,$01,$01,$01,$01        ; 74F8
attack_delays_0a_m2:
        .byte $01,$01,$01,$01,$01        ; 74FD
attack_delays_0a_m3:
        .byte $01,$01,$01,$01,$01        ; 7502
attack_delays_22_m0:
        .byte $01,$01,$01,$01,$01,$01    ; 7507
attack_delays_22_m1:
        .byte $01,$01,$01,$01,$01,$01    ; 750D
attack_delays_22_m2:
        .byte $01,$01,$01,$01,$01,$01    ; 7513
attack_delays_22_m3:
        .byte $01,$01,$01,$01,$01,$01    ; 7519
attack_delays_23_m0:
        .byte $01,$01,$01,$01,$01,$01    ; 751F
attack_delays_23_m1:
        .byte $01,$01,$01,$01,$01,$01    ; 7525
attack_delays_23_m2:
        .byte $01,$01,$01,$01,$01,$01    ; 752B
attack_delays_23_m3:
        .byte $01,$01,$01,$01,$01,$01    ; 7531

; 6809 code 7537-75E1, not run: attack_wait (code1/b5_attacks.asm), spawn_item8 (code5/b5_attacks.asm), item8_update (code4/b5_attacks.asm),
; type2_attack_0 (code1/b5_attacks.asm)
        .byte $6A,$88,$3F,$27,$1B,$6F,$0E,$B6,$0E,$49,$81,$06,$24,$07,$B6,$0E
        .byte $48,$81,$2C,$25,$08,$86,$00,$A7,$88,$1B,$6F,$88,$38,$1C,$FE,$39
        .byte $6F,$88,$3E,$1A,$01,$39,$34,$7E,$5F,$10,$8E,$07,$5B,$A6,$A4,$2B
        .byte $28,$86,$80,$A7,$A4,$86,$08,$A7,$A8,$17,$86,$20,$A7,$21,$86,$02
        .byte $A7,$22,$EC,$04,$83,$00,$10,$ED,$24,$EC,$06,$ED,$26,$EC,$08,$C3
        .byte $00,$20,$ED,$28,$6F,$A8,$19,$20,$08,$31,$A8,$21,$5C,$C1,$10,$25
        .byte $CC,$35,$FE,$6C,$88,$19,$A6,$88,$19,$81,$04,$25,$02,$6F,$84,$39
        .byte $10,$8E,$75,$E2,$A6,$88,$1B,$2B,$0E,$BD,$FE,$64,$A6,$A0,$AA,$03
        .byte $A7,$02,$A6,$A4,$A7,$88,$19,$6A,$88,$19,$26,$1E,$6C,$88,$18,$A6
        .byte $88,$18,$81,$04,$24,$0F,$48,$E6,$A6,$EA,$03,$E7,$02,$4C,$E6,$A6
        .byte $E7,$88,$19,$20,$05,$86,$00,$A7,$88,$1B,$39

; pose, calls
type2_attack_0_steps:
        .byte $21,$03                    ; 75E2  pose, frames
        .byte $22,$03                    ; 75E4
        .byte $23,$03                    ; 75E6
        .byte $24,$03                    ; 75E8

; 6809 code 75EA-7624, not run: type2_attack_1 (code1/b5_attacks.asm)
        .byte $10,$8E,$76,$25,$A6,$88,$1B,$2B,$0E,$BD,$FE,$64,$A6,$A0,$AA,$03
        .byte $A7,$02,$A6,$A4,$A7,$88,$19,$6A,$88,$19,$26,$1E,$6C,$88,$18,$A6
        .byte $88,$18,$81,$04,$24,$0F,$48,$E6,$A6,$EA,$03,$E7,$02,$4C,$E6,$A6
        .byte $E7,$88,$19,$20,$05,$86,$00,$A7,$88,$1B,$39

; pose, calls
type2_attack_1_steps:
        .byte $24,$03                    ; 7625  pose, frames
        .byte $23,$03                    ; 7627
        .byte $22,$03                    ; 7629
        .byte $21,$03                    ; 762B

; 6809 code 762D-766D, not run: type2_attack_2 (code1/b5_attacks.asm)
        .byte $10,$8E,$76,$6E,$A6,$88,$1B,$2B,$14,$BD,$FE,$64,$A6,$03,$88,$80
        .byte $A7,$03,$A6,$A0,$AA,$03,$A7,$02,$A6,$A4,$A7,$88,$19,$6A,$88,$19
        .byte $26,$1E,$6C,$88,$18,$A6,$88,$18,$81,$02,$24,$0F,$48,$E6,$A6,$EA
        .byte $03,$E7,$02,$4C,$E6,$A6,$E7,$88,$19,$20,$05,$86,$00,$A7,$88,$1B
        .byte $39

; pose, calls
type2_attack_2_steps:
        .byte $27,$03                    ; 766E  pose, frames
        .byte $28,$03                    ; 7670

; 6809 code 7672-76AB, not run: type2_attack_3 (code1/b5_attacks.asm)
        .byte $10,$8E,$76,$AC,$A6,$88,$1B,$2B,$0E,$BD,$FE,$64,$A6,$A0,$AA,$03
        .byte $A7,$02,$A6,$A4,$A7,$88,$19,$6A,$88,$19,$26,$17,$6C,$88,$18,$A6
        .byte $88,$18,$81,$02,$24,$0E,$48,$E6,$A6,$EA,$03,$E7,$02,$4C,$E6,$A6
        .byte $E7,$88,$19,$39,$86,$00,$A7,$88,$1B,$39

; pose, calls
type2_attack_3_steps:
        .byte $25,$02                    ; 76AC  pose, frames
        .byte $26,$0F                    ; 76AE

; 6809 code 76B0-76F5, not run: enemy_attack_2c (code1/b5_attacks.asm)
        .byte $34,$40,$CE,$76,$F9,$10,$8E,$76,$F6,$A6,$88,$1B,$2B,$15,$BD,$FE
        .byte $64,$A6,$88,$21,$81,$02,$27,$27,$A6,$A4,$AA,$03,$A7,$02,$A6,$C4
        .byte $A7,$88,$19,$6A,$88,$19,$26,$1C,$6C,$88,$18,$A6,$88,$18,$81,$03
        .byte $24,$0D,$E6,$A6,$EA,$03,$E7,$02,$E6,$C6,$E7,$88,$19,$20,$05,$86
        .byte $00,$A7,$88,$1B,$35,$C0

enemy_attack_2c_poses:
        .byte $2C,$2D,$2E                ; 76F6

; calls per pose
enemy_attack_2c_times:
        .byte $03,$03,$08                ; 76F9

; 6809 code 76FC-7740, not run: enemy_attack_43 (code1/b5_attacks.asm)
        .byte $34,$40,$CE,$77,$45,$96,$36,$48,$48,$33,$C6,$10,$8E,$77,$41,$A6
        .byte $88,$1B,$2B,$0E,$BD,$FE,$64,$A6,$A0,$AA,$03,$A7,$02,$A6,$C4,$A7
        .byte $88,$19,$6A,$88,$19,$26,$1C,$6C,$88,$18,$A6,$88,$18,$81,$04,$24
        .byte $0D,$E6,$A6,$EA,$03,$E7,$02,$E6,$C6,$E7,$88,$19,$20,$05,$86,$00
        .byte $A7,$88,$1B,$35,$C0

enemy_attack_43_poses:
        .byte $43,$44,$45,$46            ; 7741

; calls per pose, one row per mission
enemy_attack_43_times:
        .byte $04,$04,$04,$05            ; 7745  mission 0
        .byte $03,$03,$03,$04            ; 7749  mission 1
        .byte $02,$02,$02,$03            ; 774D  mission 2
        .byte $02,$02,$02,$02            ; 7751  mission 3

; 6809 code 7755-77F8, not run: type2_attack_shoot (code1/b5_attacks.asm)
        .byte $10,$BE,$0E,$4B,$A6,$A8,$1B,$84,$3F,$81,$05,$10,$27,$00,$8C,$B6
        .byte $0E,$4A,$46,$46,$84,$80,$A7,$03,$10,$8E,$77,$F9,$A6,$88,$1B,$2B
        .byte $41,$BD,$FE,$64,$A6,$A0,$AA,$03,$A7,$02,$86,$02,$A7,$88,$19,$6F
        .byte $0E,$CC,$00,$20,$6D,$03,$27,$03,$CC,$FF,$E0,$E3,$04,$DD,$00,$EC
        .byte $06,$DD,$02,$EC,$08,$C3,$00,$29,$DD,$04,$86,$40,$AA,$03,$97,$06
        .byte $BD,$FD,$C8,$A6,$88,$31,$26,$0A,$86,$96,$BD,$66,$E2,$86,$01,$A7
        .byte $88,$31,$6A,$88,$19,$26,$3C,$6C,$88,$18,$A6,$88,$18,$81,$02,$24
        .byte $0D,$E6,$A6,$EA,$03,$E7,$02,$C6,$02,$E7,$88,$19,$20,$25,$B6,$0E
        .byte $49,$81,$0C,$24,$16,$DC,$3C,$C3,$00,$10,$10,$A3,$04,$24,$0C,$C3
        .byte $00,$E0,$10,$A3,$04,$25,$04,$86,$07,$20,$05,$6F,$88,$31,$86,$00
        .byte $A7,$88,$1B,$39

; poses of a shot: gun fires, recoil
type2_attack_shoot_poses:
        .byte $1F,$20                    ; 77F9

; $77FB-$7FFF is not part of the game: nothing refers to it and it is Z80 code. It is the memory of the development computer that was behind the
; program when the ROM was made: the top of a 32 KB CP/M 2.2 system (calls to $6C06 = BDOS), at the same addresses as in that computer.
; Rest of the BDOS up to $79FF, the BIOS with its jump table at $7A00, its tables and its work RAM.
; Table formats: CP/M 2.2 manual, section 6, http://www.cpm.z80.de/manuals/archive/cpm22htm/ch6.htm
b5_unused_cpm:
        .byte $FB,$7B,$9E,$DA,$06,$78,$73,$2B,$70,$2B,$71,$CD,$2D,$73,$C3,$E4 ; 77FB  end of the BDOS code
        .byte $77,$E1,$C9,$2A,$43,$6F,$11,$20,$00,$CD,$A5,$77,$21,$21,$00,$19 ; 780B
        .byte $71,$23,$70,$23,$77,$C9,$2A,$AF,$79,$3A,$42,$6F,$4F,$CD,$EA,$70 ; 781B
        .byte $E5,$EB,$CD,$59,$6F,$E1,$CC,$47,$6F,$7D,$1F,$D8,$2A,$AF,$79,$4D ; 782B
        .byte $44,$CD,$0B,$71,$22,$AF,$79,$C3,$A3,$72,$3A,$D6,$79,$21,$42,$6F ; 783B
        .byte $BE,$C8,$77,$C3,$21,$78,$3E,$FF,$32,$DE,$79,$2A,$43,$6F,$7E,$E6 ; 784B
        .byte $1F,$3D,$32,$D6,$79,$FE,$1E,$D2,$75,$78,$3A,$42,$6F,$32,$DF,$79 ; 785B
        .byte $7E,$32,$E0,$79,$E6,$E0,$77,$CD,$45,$78,$3A,$41,$6F,$2A,$43,$6F ; 786B
        .byte $B6,$77,$C9,$3E,$22,$C3,$01,$6F,$21,$00,$00,$22,$AD,$79,$22,$AF ; 787B
        .byte $79,$AF,$32,$42,$6F,$21,$80,$00,$22,$B1,$79,$CD,$DA,$71,$C3,$21 ; 788B
        .byte $78,$CD,$72,$71,$CD,$51,$78,$C3,$51,$74,$CD,$51,$78,$C3,$A2,$74 ; 789B
        .byte $0E,$00,$EB,$7E,$FE,$3F,$CA,$C2,$78,$CD,$A6,$70,$7E,$FE,$3F,$C4 ; 78AB
        .byte $72,$71,$CD,$51,$78,$0E,$0F,$CD,$18,$73,$C3,$E9,$71,$2A,$D9,$79 ; 78BB
        .byte $22,$43,$6F,$CD,$51,$78,$CD,$2D,$73,$C3,$E9,$71,$CD,$51,$78,$CD ; 78CB
        .byte $9C,$73,$C3,$01,$73,$CD,$51,$78,$C3,$BC,$75,$CD,$51,$78,$C3,$FE ; 78DB
        .byte $75,$CD,$72,$71,$CD,$51,$78,$C3,$24,$75,$CD,$51,$78,$CD,$16,$74 ; 78EB
        .byte $C3,$01,$73,$2A,$AF,$79,$C3,$29,$79,$3A,$42,$6F,$C3,$01,$6F,$EB ; 78FB
        .byte $22,$B1,$79,$C3,$DA,$71,$2A,$BF,$79,$C3,$29,$79,$2A,$AD,$79,$C3 ; 790B
        .byte $29,$79,$CD,$51,$78,$CD,$3B,$74,$C3,$01,$73,$2A,$BB,$79,$22,$45 ; 791B
        .byte $6F,$C9,$3A,$D6,$79,$FE,$FF,$C2,$3B,$79,$3A,$41,$6F,$C3,$01,$6F ; 792B
        .byte $E6,$1F,$32,$41,$6F,$C9,$CD,$51,$78,$C3,$93,$77,$CD,$51,$78,$C3 ; 793B
        .byte $9C,$77,$CD,$51,$78,$C3,$D2,$77,$2A,$43,$6F,$7D,$2F,$5F,$7C,$2F ; 794B
        .byte $2A,$AF,$79,$A4,$57,$7D,$A3,$5F,$2A,$AD,$79,$EB,$22,$AF,$79,$7D ; 795B
        .byte $A3,$6F,$7C,$A2,$67,$22,$AD,$79,$C9,$3A,$DE,$79,$B7,$CA,$91,$79 ; 796B
        .byte $2A,$43,$6F,$36,$00,$3A,$E0,$79,$B7,$CA,$91,$79,$77,$3A,$DF,$79 ; 797B
        .byte $32,$D6,$79,$CD,$45,$78,$2A,$0F,$6F,$F9,$2A,$45,$6F,$7D,$44,$C9 ; 798B
        .byte $CD,$51,$78,$3E,$02,$32,$D5,$79,$0E,$00,$CD,$07,$77,$CC,$03,$76 ; 799B
        .byte $C9,$E5,$00,$00,$01,$00,$80,$00,$35,$7A,$37,$7A,$39,$7A,$02,$7C ; 79AB
        .byte $8D,$7A,$FE,$7C,$82,$7C,$1A,$00,$03,$07,$00,$F2,$00,$3F,$00,$C0 ; 79BB
        .byte $00,$10,$00,$02,$00,$73,$7A,$00,$FF,$00,$01,$FF,$00,$0F,$CD,$6B ; 79CB
        .byte $00,$00,$FF,$00,$00,$00,$4C,$00,$4C,$00,$4B,$02,$48,$02,$00,$0C ; 79DB
        .byte $00,$03,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 79EB
        .byte $00,$00,$00,$00,$00        ; 79FB

; BIOS jump table, 17 entries of C3 lo hi (Z80 JP)
b5_unused_cpm_bios:
        .byte $C3,$9C,$7A                ; 7A00  BOOT, cold start
        .byte $C3,$F1,$7A                ; 7A03  WBOOT, warm start
        .byte $C3,$5C,$7B                ; 7A06  CONST, key pressed
        .byte $C3,$61,$7B                ; 7A09  CONIN, read a key
        .byte $C3,$72,$7B                ; 7A0C  CONOUT, print a character
        .byte $C3,$7E,$7B                ; 7A0F  LIST, printer
        .byte $C3,$8E,$7B                ; 7A12  PUNCH
        .byte $C3,$9A,$7B                ; 7A15  READER
        .byte $C3,$A5,$7B                ; 7A18  HOME, track 0
        .byte $C3,$AE,$7B                ; 7A1B  SELDSK, choose the drive
        .byte $C3,$CA,$7B                ; 7A1E  SETTRK
        .byte $C3,$D2,$7B                ; 7A21  SETSEC
        .byte $C3,$E0,$7B                ; 7A24  SETDMA
        .byte $C3,$EC,$7B                ; 7A27  READ
        .byte $C3,$F2,$7B                ; 7A2A  WRITE
        .byte $C3,$8A,$7B                ; 7A2D  LISTST, printer ready
        .byte $C3,$DA,$7B                ; 7A30  SECTRAN, sector number translation

; Disk parameter headers of 4 drives, 16 bytes each, words low byte first: sector table $7A73, 3 work words, directory buffer $7C02, parameters $7A8D, ...
        .byte $73,$7A,$11,$00,$16,$00,$3C,$02,$02,$7C,$8D,$7A,$FE,$7C,$82,$7C ; 7A33  drive A
        .byte $73,$7A,$00,$00,$00,$00,$00,$00,$02,$7C,$8D,$7A,$0E,$7D,$A1,$7C ; 7A43  drive B
        .byte $73,$7A,$00,$00,$00,$00,$00,$00,$02,$7C,$8D,$7A,$1E,$7D,$C0,$7C ; 7A53  drive C
        .byte $73,$7A,$00,$00,$00,$00,$00,$00,$02,$7C,$8D,$7A,$2E,$7D,$DF,$7C ; 7A63  drive D

; Order of the 26 sectors of a track, every sixth one (standard 8 inch disk)
        .byte $01,$07,$0D,$13,$19,$05,$0B,$11,$17,$03,$09,$0F,$15 ; 7A73
        .byte $02,$08,$0E,$14,$1A,$06,$0C,$12,$18,$04,$0A,$10,$16 ; 7A80

; Disk parameters: 26 sectors per track, blocks of 1 KB, 243 blocks, 64 directory entries, 2 system tracks
        .byte $1A,$00,$03,$07,$00,$F2,$00,$3F,$00,$C0,$00,$10,$00,$02,$00 ; 7A8D
        .byte $AF,$32,$04,$00,$21,$B1,$7A,$7E,$B7,$CA,$3A,$7B,$E5,$4F,$CD,$72 ; 7A9C  code of BOOT: prints the texts below, then starts the system
        .byte $7B,$E1,$23,$18,$F2        ; 7AAC
        .byte "SYS-80 System starter CP/M Version 2.2" ; 7AB1  "SYS-80 System starter CP/M Version 2.2"
        .byte $0D,$0A,$00                ; 7AD7
        .byte "RDBIOS VERSION 00.00"     ; 7ADA
        .byte $0D,$0A,$00,$31,$80,$00,$0E,$00,$CD,$AE,$7B,$CD,$A5,$7B,$06,$2C ; 7AEE  rest of the BIOS code, from $7AF1 on WBOOT
        .byte $0E,$00,$16,$02,$21,$00,$64,$C5,$D5,$E5,$4A,$CD,$D2,$7B,$C1,$C5 ; 7AFE
        .byte $CD,$E0,$7B,$CD,$EC,$7B,$FE,$00,$C2,$F1,$7A,$E1,$11,$80,$00,$19 ; 7B0E
        .byte $D1,$C1,$05,$CA,$3A,$7B,$14,$7A,$FE,$1B,$DA,$05,$7B,$16,$01,$0C ; 7B1E
        .byte $C5,$D5,$E5,$CD,$CA,$7B,$E1,$D1,$C1,$C3,$05,$7B,$3E,$C3,$32,$00 ; 7B2E
        .byte $00,$21,$03,$7A,$22,$01,$00,$32,$05,$00,$21,$06,$6C,$22,$06,$00 ; 7B3E
        .byte $01,$80,$00,$CD,$E0,$7B,$FB,$3A,$04,$00,$4F,$C3,$00,$64,$CD,$06 ; 7B4E
        .byte $F8,$A7,$C9,$CD,$5C,$7B,$CA,$61,$7B,$CD,$03,$F8,$E6,$7F,$FE,$7F ; 7B5E
        .byte $C0,$3E,$08,$C9,$CD,$0C,$F8,$A7,$CA,$72,$7B,$79,$CD,$09,$F8,$C9 ; 7B6E
        .byte $CD,$8A,$7B,$A7,$CA,$7E,$7B,$79,$CD,$1B,$F8,$C9,$CD,$1E,$F8,$C9 ; 7B7E
        .byte $CD,$18,$F8,$A7,$CA,$8E,$7B,$79,$CD,$15,$F8,$C9,$CD,$12,$F8,$A7 ; 7B8E
        .byte $CA,$9A,$7B,$CD,$0F,$F8,$C9,$0E,$00,$32,$FB,$7B,$CD,$39,$F8,$C9 ; 7B9E
        .byte $21,$00,$00,$79,$32,$01,$7C,$FE,$01,$D0,$CD,$33,$F8,$3A,$01,$7C ; 7BAE
        .byte $6F,$26,$00,$29,$29,$29,$29,$11,$33,$7A,$19,$C9,$79,$32,$FB,$7B ; 7BBE
        .byte $CD,$3C,$F8,$C9,$79,$32,$FD,$7B,$CD,$3F,$F8,$C9,$EB,$09,$6E,$26 ; 7BCE
        .byte $00,$C9,$D5,$69,$60,$22,$FF,$7B,$EB,$CD,$4B,$F8,$D1,$C9,$CD,$45 ; 7BDE
        .byte $F8,$E6,$98,$C9,$CD,$48,$F8,$E6,$98,$C9,$3E,$01,$C9,$18,$3E,$0E ; 7BEE
        .byte $06,$80,$00,$00            ; 7BFE

; Directory buffer with 4 entries of the disk: user number, name and type, then extent, 2 bytes, number of records, then the block numbers
b5_unused_cpm_dir:
        .byte $00                        ; 7C02
        .byte "SYSTEM  COM"              ; 7C03
        .byte $00,$00,$00,$4C            ; 7C0E
        .byte $40,$41,$42,$43,$44,$45,$46,$47,$48,$49,$00,$00,$00,$00,$00,$00 ; 7C12
        .byte $00                        ; 7C22
        .byte "WBOOT   COM"              ; 7C23
        .byte $00,$00,$00,$44            ; 7C2E
        .byte $4A,$4B,$4C,$4D,$4E,$4F,$50,$51,$52,$00,$00,$00,$00,$00,$00,$00 ; 7C32
        .byte $00                        ; 7C42
        .byte "INIT    COM"              ; 7C43
        .byte $00,$00,$00,$0D            ; 7C4E
        .byte $53,$54,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7C52
        .byte $00                        ; 7C62
        .byte "ZSID    COM"              ; 7C63
        .byte $00,$00,$00,$50            ; 7C6E
        .byte $55,$56,$57,$58,$59,$5A,$5B,$5C,$5D,$5E,$00,$00,$00,$00,$00,$00 ; 7C72
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$F8,$00,$00,$00 ; 7C82  block map of drive A; the maps of B, C and D and the directory checksums follow. Behind them memory that was never written
        .res 108,$00                     ; 7C92
        .byte $44,$D1,$A0,$78,$49,$80,$80,$80,$80,$80,$80,$80,$80,$80,$80,$80 ; 7CFE
        .res 130,$00                     ; 7D0E
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7D90
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$40 ; 7DA0
        .byte $2D,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7DB0
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7DC0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7DD0
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7DE0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7DF0
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7E00
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7E10
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$40 ; 7E20
        .byte $7D,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7E30
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7E40
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7E50
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7E60
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7E70
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7E80
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7E90
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$40 ; 7EA0
        .byte $2D,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7EB0
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7EC0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7ED0
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7EE0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7EF0
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7F00
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7F10
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$40 ; 7F20
        .byte $2D,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7F30
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7F40
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7F50
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7F60
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7F70
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7F80
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7F90
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$40 ; 7FA0
        .byte $2D,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7FB0
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7FC0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7FD0
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7FE0
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 7FF0
