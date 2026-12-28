* data_actors - starts at $DF87

* ---- Enemy dispatch tables (code pointers), used by the per-enemy update around $90C0-$9910.
* Object fields are offsets from the slot pointer X.
* enemy_attack_state_tbl: index = state(-$0F,X) - $10 (states $10-$13)
enemy_attack_state_tbl
        FDB    pose_end_launch_object   ; DF87
        FDB    pose_end_turn            ; DF89
        FDB    pose_end_jump_kick       ; DF8B
        FDB    pose_end_flying_kick     ; DF8D

* enemy_attack_check_tbl: index = attack type (3,X) 0-6; carry set = attack started (from $9344)
enemy_attack_check_tbl
        FDB    attack_none              ; DF8F
        FDB    attack_jump_kick_level   ; DF91
        FDB    attack_flying_kick       ; DF93
        FDB    attack_jump_kick_any     ; DF95
        FDB    attack_flying_kick       ; DF97
        FDB    attack_charge            ; DF99
        FDB    attack_never             ; DF9B

* enemy_air_update_tbl: per attack type (3,X) 0-6, run while state = 3 (from $948F)
enemy_air_update_tbl
        FDB    air_rts                  ; DF9D
        FDB    air_jump_kick            ; DF9F
        FDB    air_flying_kick          ; DFA1
        FDB    air_jump_kick_deep       ; DFA3
        FDB    air_flying_kick          ; DFA5
        FDB    air_charge               ; DFA7
        FDB    air_jump_kick_alias      ; DFA9

* enemy_spin_frame_tbl: 4 sprite code / flip sets selected by phase 9,X (from $95CB)
enemy_spin_frame_tbl
        FDB    spin_frame_0             ; DFAB
        FDB    spin_frame_1             ; DFAD
        FDB    spin_frame_2             ; DFAF
        FDB    spin_frame_3             ; DFB1

* enemy_behaviour_remap: new behaviour = tbl[2,X & $0F] (values over 7 use entry 0); swaps 6 and 7 ($96F8)
enemy_behaviour_remap
        FCB    $00,$01,$02,$03,$04,$05,$07,$06 ; DFB3

* enemy_target_tbl: index = behaviour (2,X & $0F) 0-7; each sets the walk target 6,X / 7,X ($978C)
enemy_target_tbl
        FDB    target_player            ; DFBB
        FDB    target_route_1           ; DFBD
        FDB    target_route_2           ; DFBF
        FDB    target_route_3           ; DFC1
        FDB    target_route_4           ; DFC3
        FDB    target_route_5           ; DFC5
        FDB    target_beside_player_a   ; DFC7
        FDB    target_beside_player_b   ; DFC9

* ---- Waypoint lists for behaviours 1-5. Record = 2 bytes: target for field -$0C, target floor
* for field -$0A (copied to 6,X / 7,X at $97ED). Step = high nibble of 2,X, advanced before
* each load and wrapped below a limit, so entry 0 is used after a wrap. Each list holds one
* record more than the limit reaches (never used: the step is wrapped before it is read).
* enemy_path_1: 12 records reachable (limit $C0)
enemy_path_1
        FCB    $50,$60                  ; DFCB
        FCB    $10,$60                  ; DFCD
        FCB    $10,$20                  ; DFCF
        FCB    $50,$20                  ; DFD1
        FCB    $A0,$60                  ; DFD3
        FCB    $F0,$60                  ; DFD5
        FCB    $A0,$A0                  ; DFD7
        FCB    $50,$A0                  ; DFD9
        FCB    $10,$A0                  ; DFDB
        FCB    $50,$60                  ; DFDD
        FCB    $A0,$60                  ; DFDF
        FCB    $F0,$20                  ; DFE1
        FCB    $A0,$20                  ; DFE3

* enemy_path_2: 9 records reachable (limit $90)
enemy_path_2
        FCB    $A0,$60                  ; DFE5
        FCB    $F0,$60                  ; DFE7
        FCB    $F0,$20                  ; DFE9
        FCB    $10,$20                  ; DFEB
        FCB    $10,$60                  ; DFED
        FCB    $50,$60                  ; DFEF
        FCB    $10,$A0                  ; DFF1
        FCB    $50,$A0                  ; DFF3
        FCB    $A0,$A0                  ; DFF5
        FCB    $F0,$A0                  ; DFF7

* enemy_path_3: 13 records reachable (limit $D0)
enemy_path_3
        FCB    $50,$20                  ; DFF9
        FCB    $A0,$20                  ; DFFB
        FCB    $A0,$60                  ; DFFD
        FCB    $A0,$A0                  ; DFFF
        FCB    $F0,$A0                  ; E001
        FCB    $F0,$60                  ; E003
        FCB    $F0,$20                  ; E005
        FCB    $A0,$60                  ; E007
        FCB    $50,$60                  ; E009
        FCB    $10,$20                  ; E00B
        FCB    $10,$60                  ; E00D
        FCB    $10,$A0                  ; E00F
        FCB    $50,$A0                  ; E011
        FCB    $50,$60                  ; E013

* enemy_path_4: 13 records reachable (limit $D0)
enemy_path_4
        FCB    $10,$A0                  ; E015
        FCB    $50,$A0                  ; E017
        FCB    $A0,$A0                  ; E019
        FCB    $F0,$A0                  ; E01B
        FCB    $10,$60                  ; E01D
        FCB    $50,$60                  ; E01F
        FCB    $A0,$60                  ; E021
        FCB    $F0,$60                  ; E023
        FCB    $10,$20                  ; E025
        FCB    $F0,$20                  ; E027
        FCB    $F0,$60                  ; E029
        FCB    $A0,$60                  ; E02B
        FCB    $50,$60                  ; E02D
        FCB    $10,$60                  ; E02F

* enemy_path_5: 12 records reachable (limit $C0)
enemy_path_5
        FCB    $A0,$60                  ; E031
        FCB    $A0,$20                  ; E033
        FCB    $F0,$20                  ; E035
        FCB    $F0,$60                  ; E037
        FCB    $A0,$A0                  ; E039
        FCB    $A0,$60                  ; E03B
        FCB    $50,$A0                  ; E03D
        FCB    $50,$60                  ; E03F
        FCB    $10,$A0                  ; E041
        FCB    $10,$60                  ; E043
        FCB    $10,$20                  ; E045
        FCB    $50,$60                  ; E047
        FCB    $50,$20                  ; E049

* enemy_vert_speed_tbl: velocity stored to ,X (axis of field -$0A), indexed by direction -3,X 0-3 ($984F)
enemy_vert_speed_tbl
        FDB    $0000,$0280,$0000,$0580  ; E04B

* stage_tune_stub_tbl: sound request stub per stage (stage_in_loop 0-4). Its only reader is the
* routine at $9923, for which no caller is known.
stage_tune_stub_tbl
        FDB    snd_music_0a             ; E053
        FDB    snd_music_0f             ; E055
        FDB    snd_music_0e             ; E057
        FDB    snd_music_0c             ; E059
        FDB    snd_music_01             ; E05B

* boss_hit_check_tbl: hit test against the player, index = boss_state (boss_state) 0-6,
* +7 when boss_dir (facing) is non-zero; carry set = hit ($9A64)
boss_hit_check_tbl
        FDB    hitbox_body              ; E05D
        FDB    hitbox_body_or_limb      ; E05F
        FDB    hitbox_body              ; E061
        FDB    hitbox_wide              ; E063
        FDB    hitbox_body              ; E065
        FDB    hitbox_body_or_limb      ; E067
        FDB    hitbox_medium_wide       ; E069
        FDB    hitbox_one_side          ; E06B
        FDB    hitbox_body_or_limb      ; E06D
        FDB    hitbox_one_side          ; E06F
        FDB    hitbox_wide              ; E071
        FDB    hitbox_one_side          ; E073
        FDB    hitbox_body_or_limb      ; E075
        FDB    hitbox_long_side         ; E077

* orbit_quadrant_tbl: circular movement, one routine per quadrant 0D,X 0-3 ($9C55)
orbit_quadrant_tbl
        FDB    orbit_quadrant_0         ; E079
        FDB    orbit_quadrant_1         ; E07B
        FDB    orbit_quadrant_2         ; E07D
        FDB    orbit_quadrant_3         ; E07F

* sine_quadrant_tbl: oscillating movement, one routine per quadrant 7,X 0-3 ($9CFE)
sine_quadrant_tbl
        FDB    wave_quadrant_0          ; E081
        FDB    wave_quadrant_1          ; E083
        FDB    wave_quadrant_2          ; E085
        FDB    wave_quadrant_3          ; E087

* ---- difficulty_tbl: 7-byte records, index = difficulty_copy (difficulty) clamped to $1F ($9D4F).
* +0 formation of behaviour types (record number in formation_behaviour_tbl)
* +1 formation of attack types (record number in formation_attack_tbl)
* +3 attack wind-up count compared with 0D,X ($9330)
* +2, +4..+6 are zero in every record; no reader found
difficulty_tbl
        FCB    $00,$00,$00,$FF,$00,$00,$00 ; E089
        FCB    $00,$06,$00,$FF,$00,$00,$00 ; E090
        FCB    $00,$05,$00,$FF,$00,$00,$00 ; E097
        FCB    $00,$07,$00,$FF,$00,$00,$00 ; E09E
        FCB    $00,$06,$00,$FF,$00,$00,$00 ; E0A5
        FCB    $00,$07,$00,$7F,$00,$00,$00 ; E0AC
        FCB    $00,$08,$00,$3F,$00,$00,$00 ; E0B3
        FCB    $01,$09,$00,$1F,$00,$00,$00 ; E0BA
        FCB    $01,$0A,$00,$3F,$00,$00,$00 ; E0C1
        FCB    $01,$05,$00,$3F,$00,$00,$00 ; E0C8
        FCB    $02,$01,$00,$1F,$00,$00,$00 ; E0CF
        FCB    $02,$02,$00,$1F,$00,$00,$00 ; E0D6
        FCB    $02,$03,$00,$0F,$00,$00,$00 ; E0DD
        FCB    $03,$0A,$00,$0F,$00,$00,$00 ; E0E4
        FCB    $03,$06,$00,$0F,$00,$00,$00 ; E0EB
        FCB    $03,$07,$00,$0F,$00,$00,$00 ; E0F2
        FCB    $04,$08,$00,$0F,$00,$00,$00 ; E0F9
        FCB    $04,$09,$00,$0F,$00,$00,$00 ; E100
        FCB    $04,$0A,$00,$0F,$00,$00,$00 ; E107
        FCB    $05,$00,$00,$0F,$00,$00,$00 ; E10E
        FCB    $05,$07,$00,$0F,$00,$00,$00 ; E115
        FCB    $05,$08,$00,$07,$00,$00,$00 ; E11C
        FCB    $06,$09,$00,$07,$00,$00,$00 ; E123
        FCB    $06,$0A,$00,$07,$00,$00,$00 ; E12A
        FCB    $06,$00,$00,$07,$00,$00,$00 ; E131
        FCB    $07,$07,$00,$07,$00,$00,$00 ; E138
        FCB    $07,$08,$00,$0F,$00,$00,$00 ; E13F
        FCB    $07,$09,$00,$0F,$00,$00,$00 ; E146
        FCB    $08,$0A,$00,$07,$00,$00,$00 ; E14D
        FCB    $08,$07,$00,$07,$00,$00,$00 ; E154
        FCB    $08,$08,$00,$07,$00,$00,$00 ; E15B
        FCB    $09,$09,$00,$03,$00,$00,$00 ; E162

* 4 further records: not reachable through $9D4F (index capped at $1F); no other reader found
difficulty_tbl_unused
        FCB    $09,$0A,$00,$03,$00,$00,$00 ; E169
        FCB    $09,$01,$00,$03,$00,$00,$00 ; E170
        FCB    $09,$0A,$00,$03,$00,$00,$00 ; E177
        FCB    $09,$0A,$00,$03,$00,$00,$00 ; E17E

* ---- formation_behaviour_tbl: 8-byte records. Byte k = number of enemy slots given
* behaviour k (2,X) 0-7, filled in order until all 3 or 5 slots are used ($7538).
formation_behaviour_tbl
        FCB    $01,$01,$00,$01,$00,$01,$01,$0F ; E185
        FCB    $01,$01,$00,$00,$01,$01,$01,$0F ; E18D
        FCB    $01,$01,$00,$01,$00,$01,$01,$0F ; E195
        FCB    $01,$01,$00,$01,$00,$01,$01,$0F ; E19D
        FCB    $01,$01,$00,$01,$00,$01,$01,$0F ; E1A5
        FCB    $02,$01,$00,$01,$00,$01,$00,$0F ; E1AD
        FCB    $02,$01,$00,$01,$00,$01,$00,$0F ; E1B5
        FCB    $02,$01,$00,$01,$00,$01,$00,$0F ; E1BD
        FCB    $02,$01,$00,$00,$01,$01,$01,$0F ; E1C5
        FCB    $02,$01,$00,$00,$01,$01,$01,$0F ; E1CD

* ---- formation_attack_tbl: 7-byte records. Byte k = number of enemy slots given
* attack type k (3,X) 0-6, filled like formation_behaviour_tbl ($7577).
formation_attack_tbl
        FCB    $05,$00,$00,$00,$00,$00,$0F ; E1D5
        FCB    $00,$05,$00,$00,$00,$00,$0F ; E1DC
        FCB    $00,$00,$05,$00,$00,$00,$0F ; E1E3
        FCB    $00,$00,$00,$05,$00,$00,$0F ; E1EA
        FCB    $00,$00,$00,$00,$05,$00,$0F ; E1F1
        FCB    $00,$00,$00,$00,$00,$05,$0F ; E1F8
        FCB    $03,$00,$00,$00,$00,$02,$0F ; E1FF
        FCB    $01,$02,$00,$00,$00,$02,$0F ; E206
        FCB    $00,$03,$00,$00,$00,$02,$0F ; E20D
        FCB    $00,$01,$02,$00,$01,$01,$0F ; E214
        FCB    $00,$02,$03,$00,$01,$00,$0F ; E21B
        FCB    $00,$00,$00,$00,$00,$00,$0F ; E222
        FCB    $00,$00,$00,$00,$00,$00,$0F ; E229
        FCB    $00,$00,$00,$00,$00,$00,$0F ; E230
        FCB    $00,$00,$00,$00,$00,$00,$0F ; E237
        FCB    $00,$00,$00,$00,$00,$00,$0F ; E23E

* enemy_walk_speed_tbl: 16-bit speed per difficulty difficulty (+5 when 4,X >= $0A), capped at $1F ($985B)
enemy_walk_speed_tbl
        FDB    $0090,$00A0,$00B0,$00C0,$00B0,$00B0,$00C0,$00D0 ; E245
        FDB    $00F0,$00C0,$00D0,$00E0,$00F0,$0100,$00B0,$00C0 ; E255
        FDB    $00D0,$00E0,$0100,$0100,$0110,$0120,$0130,$0140 ; E265
        FDB    $0140,$0140,$0140,$0140,$0140,$0150,$0160,$0170 ; E275

* 4 words past the $1F cap: no reader found
enemy_walk_speed_unused
        FDB    $0180,$0190,$01A0,$01B0  ; E285

* attack_rate_mask_tbl: mask ANDed with frame counter frame_count_lo; the launch routine acts only on 0.
* Index capped at $1F. $B373 (boss) indexes it with the difficulty (difficulty); $B095 (enemies)
* indexes it with boss_state (boss_state) after testing difficulty >= 6 (probably meant difficulty). At runtime this is the 5th enemy slot state when no boss is present.
attack_rate_mask_tbl
        FCB    $FF,$FF,$7F,$7F,$3F,$7F,$3F,$3F,$1F,$1F,$3F,$3F,$3F,$1F,$1F,$3F ; E28D
        FCB    $1F,$1F,$1F,$0F,$3F,$1F,$0F,$1F,$0F,$0F,$0F,$07,$07,$07,$07,$03 ; E29D

* ---- Boss state tables (code pointers). X = boss_ctl_ix; state = -$0F,X, step = -$0D,X.
* boss_state_tbl: states 0-11 ($9D74)
boss_state_tbl
        FDB    boss_idle                ; E2AD
        FDB    boss_st_approach         ; E2AF
        FDB    boss_st_dodge            ; E2B1
        FDB    boss_st_strike_a         ; E2B3
        FDB    boss_st_jump_up          ; E2B5
        FDB    boss_st_jump_kick        ; E2B7
        FDB    boss_st_strike_b         ; E2B9
        FDB    boss_idle                ; E2BB
        FDB    boss_st_defeated         ; E2BD
        FDB    boss_st_weapon_a         ; E2BF
        FDB    boss_st_long_jump        ; E2C1
        FDB    boss_st_weapon_b         ; E2C3

* boss_st1_step_tbl: steps of state 1
boss_st1_step_tbl
        FDB    approach_init            ; E2C5
        FDB    approach_walk            ; E2C7
        FDB    approach_recover         ; E2C9

* boss_st2_step_tbl: steps of state 2
boss_st2_step_tbl
        FDB    dodge_init               ; E2CB
        FDB    dodge_move               ; E2CD

* boss_st3_step_tbl: steps of state 3
boss_st3_step_tbl
        FDB    strike_a_init            ; E2CF
        FDB    strike_a_wait            ; E2D1

* boss_st4_step_tbl: steps of state 4
boss_st4_step_tbl
        FDB    boss_jump_init           ; E2D3
        FDB    boss_jump_fall           ; E2D5

* boss_st5_step_tbl: steps of state 5
boss_st5_step_tbl
        FDB    jump_kick_init           ; E2D7
        FDB    jump_kick_fly            ; E2D9

* boss_st6_step_tbl: steps of state 6
boss_st6_step_tbl
        FDB    strike_b_init            ; E2DB
        FDB    strike_b_wait            ; E2DD

* boss_st7_step_tbl: steps of the handler entered from $919F when boss_state = 7
boss_st7_step_tbl
        FDB    hurt_init                ; E2DF
        FDB    hurt_slide               ; E2E1
        FDB    hurt_shake               ; E2E3

* boss_st8_step_tbl: steps of state 8
boss_st8_step_tbl
        FDB    defeated_init            ; E2E5
        FDB    defeated_fly             ; E2E7

* boss_st9_step_tbl: steps of state 9
boss_st9_step_tbl
        FDB    weapon_a_frame0          ; E2E9
        FDB    weapon_a_frame1          ; E2EB
        FDB    weapon_a_frame2          ; E2ED
        FDB    weapon_a_end             ; E2EF

* boss_part_attr_tbl: per stage (stage_in_loop), ORed into the attribute of the parts from boss_st9_parts / boss_st11_parts; all zero
boss_part_attr_tbl
        FCB    $00,$00,$00,$00,$00      ; E2F1

* ---- boss_st9_parts: 3 records x 3 bytes = sprite codes of 3 extra parts (boss flame), 0 = part off.
* Record B*3 is read at $A0C0. $A0EC and $A100 pass B = 1 and 2; the first pass ($A065 after
* $A061) does not load Y, so record 0 is never addressed through this label (original slip).
boss_st9_parts
        FCB    $65,$00,$00              ; E2F6
        FCB    $76,$77,$00              ; E2F9
        FCB    $76,$2B,$77              ; E2FC

* boss_st10_step_tbl: steps of state 10
boss_st10_step_tbl
        FDB    long_jump_init           ; E2FF
        FDB    long_jump_fly            ; E301

* boss_st11_step_tbl: steps of state 11
boss_st11_step_tbl
        FDB    weapon_b_frame0          ; E303
        FDB    weapon_b_frame1          ; E305
        FDB    weapon_b_frame2          ; E307
        FDB    weapon_b_end             ; E309

* boss_st11_parts: same record format as boss_st9_parts, records 0-2 ($A187, $A20A, $A21E)
boss_st11_parts
        FCB    $4F,$00,$00              ; E30B
        FCB    $52,$4F,$00              ; E30E
        FCB    $52,$52,$4F              ; E311

* ---- boss_pose_ptr_tbl: one pose set per boss, index = (4,Y & $7F) - $0A ($A24D).
* Pose set: 5 poses (3,X 0-4) x 12 bytes = two 6-byte records (second used when -3,X is
* non-zero). Record: +0..+4 sprite codes stored to -8,X  $18,X  -8,Y  $18,Y  $38,X
* ($33 = blank, that part is switched off); +5 offset added to -$0C,X giving $30,X / $34,X.
boss_pose_ptr_tbl
        FDB    boss_pose_set_0          ; E314
        FDB    boss_pose_set_1          ; E316
        FDB    boss_pose_set_2          ; E318
        FDB    boss_pose_set_3          ; E31A
        FDB    boss_pose_set_4          ; E31C

* boss_pose_set_0: stage_in_loop 0
boss_pose_set_0
        FCB    $B9,$B1,$B8,$B0,$33,$10  ; E31E
        FCB    $B8,$B0,$B9,$B1,$33,$E0  ; E324
        FCB    $BD,$B5,$BC,$B4,$B6,$10  ; E32A
        FCB    $BC,$B4,$BD,$B5,$B6,$E0  ; E330
        FCB    $BF,$33,$BE,$33,$33,$10  ; E336
        FCB    $BE,$33,$BF,$33,$33,$10  ; E33C
        FCB    $A9,$A1,$A8,$A0,$33,$10  ; E342
        FCB    $A8,$A0,$A9,$A1,$33,$E0  ; E348
        FCB    $BB,$B3,$BA,$B2,$33,$10  ; E34E
        FCB    $BA,$B2,$BB,$B3,$33,$E0  ; E354

* boss_pose_set_1: stage_in_loop 1
boss_pose_set_1
        FCB    $9B,$93,$9A,$92,$33,$10  ; E35A
        FCB    $9A,$92,$9B,$93,$33,$E0  ; E360
        FCB    $C9,$C1,$C8,$C0,$C2,$10  ; E366
        FCB    $C8,$C0,$C9,$C1,$C2,$E0  ; E36C
        FCB    $CB,$33,$CA,$33,$33,$10  ; E372
        FCB    $CA,$33,$CB,$33,$33,$10  ; E378
        FCB    $9F,$97,$9E,$96,$33,$10  ; E37E
        FCB    $9E,$96,$9F,$97,$33,$E0  ; E384
        FCB    $9D,$95,$9C,$94,$33,$10  ; E38A
        FCB    $9C,$94,$9D,$95,$33,$E0  ; E390

* boss_pose_set_2: stage_in_loop 2
boss_pose_set_2
        FCB    $DB,$D3,$DA,$D2,$33,$10  ; E396
        FCB    $DA,$D2,$DB,$D3,$33,$E0  ; E39C
        FCB    $DF,$D7,$DE,$D6,$C3,$10  ; E3A2
        FCB    $DE,$D6,$DF,$D7,$C3,$E0  ; E3A8
        FCB    $F1,$33,$F0,$33,$33,$10  ; E3AE
        FCB    $F0,$33,$F1,$33,$33,$10  ; E3B4
        FCB    $E9,$E1,$E8,$E0,$33,$10  ; E3BA
        FCB    $E8,$E0,$E9,$E1,$33,$E0  ; E3C0
        FCB    $DD,$D5,$DC,$D4,$33,$10  ; E3C6
        FCB    $DC,$D4,$DD,$D5,$33,$E0  ; E3CC

* boss_pose_set_4: stage_in_loop 4
boss_pose_set_4
        FCB    $69,$61,$68,$60,$33,$10  ; E3D2
        FCB    $68,$60,$69,$61,$33,$E0  ; E3D8
        FCB    $6B,$63,$6A,$62,$64,$10  ; E3DE
        FCB    $6A,$62,$6B,$63,$64,$E0  ; E3E4
        FCB    $6D,$33,$6C,$33,$33,$10  ; E3EA
        FCB    $6C,$33,$6D,$33,$33,$10  ; E3F0
        FCB    $7D,$75,$7C,$74,$33,$10  ; E3F6
        FCB    $7C,$74,$7D,$75,$33,$E0  ; E3FC
        FCB    $6F,$67,$6E,$66,$33,$10  ; E402
        FCB    $6E,$66,$6F,$67,$33,$E0  ; E408

* boss_pose_set_3: stage_in_loop 3
boss_pose_set_3
        FCB    $FB,$F3,$FA,$F2,$33,$10  ; E40E
        FCB    $FA,$F2,$FB,$F3,$33,$E0  ; E414
        FCB    $49,$41,$48,$40,$B7,$10  ; E41A
        FCB    $48,$40,$49,$41,$B7,$E0  ; E420
        FCB    $F9,$33,$F8,$33,$33,$10  ; E426
        FCB    $F8,$33,$F9,$33,$33,$10  ; E42C
        FCB    $FF,$F7,$FE,$F6,$33,$10  ; E432
        FCB    $FE,$F6,$FF,$F7,$33,$E0  ; E438
        FCB    $FD,$F5,$FC,$F4,$33,$10  ; E43E
        FCB    $FC,$F4,$FD,$F5,$33,$E0  ; E444

* boss_action_range_tbl: 6 records {min, max, new state}; chosen by |boss - player| along -$0C ($A381)
boss_action_range_tbl
        FCB    $01,$14,$06              ; E44A
        FCB    $15,$24,$01              ; E44D
        FCB    $25,$29,$09              ; E450
        FCB    $2A,$31,$05              ; E453
        FCB    $32,$36,$09              ; E456
        FCB    $37,$40,$05              ; E459

* boss_counter_range_tbl: 3 records {min, max, state}; the record whose state (2,3,4) matches
* the request picked from pl_action is taken if the distance is in range ($A34B)
boss_counter_range_tbl
        FCB    $27,$2C,$02              ; E45C
        FCB    $2D,$34,$03              ; E45F
        FCB    $35,$3F,$04              ; E462

* door_state_tbl: handler per state byte ,U of the two objects at spawner_records ($A452)
door_state_tbl
        FDB    door_idle                ; E465
        FDB    door_open                ; E467
        FDB    door_wait_slot           ; E469
        FDB    door_blink               ; E46B
        FDB    door_close               ; E46D
        FDB    door_cooldown            ; E46F

* door_gfx_b_ptr_tbl: per stage (stage_x2 = stage*2); drawn at $A52B after the enemy has come out (closed door)
door_gfx_b_ptr_tbl
        FDB    door_gfx_b_0             ; E471
        FDB    door_gfx_b_1             ; E473
        FDB    door_gfx_b_2             ; E475
        FDB    door_gfx_b_3             ; E477
        FDB    door_gfx_b_4             ; E479

* ---- Door tile blocks: rows of tile codes (row width = 8,U), ended by a 0 byte ($A560)
door_gfx_b_4
        FCB    $96,$A6,$B6,$C6          ; E47B
        FCB    $86,$F9,$F9,$F9          ; E47F
        FCB    $96,$A6,$B6,$C6          ; E483
        FCB    $00                      ; E487
door_gfx_b_3
        FCB    $8D,$9D,$9D,$9D          ; E488
        FCB    $8E,$9E,$AE,$9E          ; E48C
        FCB    $8D,$9D,$9D,$9D          ; E490
        FCB    $00                      ; E494
door_gfx_b_2
        FCB    $88,$88,$88,$98          ; E495
        FCB    $A8,$A8,$A8,$A8          ; E499
        FCB    $88,$88,$88,$98          ; E49D
        FCB    $00                      ; E4A1
door_gfx_b_1
        FCB    $32,$0E,$1E,$2F          ; E4A2
        FCB    $32,$0F,$1F,$3F          ; E4A6
        FCB    $32,$0E,$1E,$2F          ; E4AA
        FCB    $00                      ; E4AE
door_gfx_b_0
        FCB    $83,$93,$93,$B3          ; E4AF
        FCB    $84,$94,$A4,$B4          ; E4B3
        FCB    $83,$93,$93,$B3          ; E4B7
        FCB    $00                      ; E4BB

* door_gfx_a_ptr_tbl: per stage; drawn at $A45B before the enemy comes out (open door)
door_gfx_a_ptr_tbl
        FDB    door_gfx_a_0             ; E4BC
        FDB    door_gfx_a_1             ; E4BE
        FDB    door_gfx_a_2             ; E4C0
        FDB    door_gfx_a_3             ; E4C2
        FDB    door_gfx_a_4             ; E4C4
door_gfx_a_4
        FCB    $C8,$D8,$E8,$F8          ; E4C6
        FCB    $B8,$10,$10,$10          ; E4CA
        FCB    $C8,$D8,$E8,$F8          ; E4CE
        FCB    $00                      ; E4D2
door_gfx_a_3
        FCB    $EC,$FC,$FC,$FC          ; E4D3
        FCB    $DD,$10,$10,$10          ; E4D7
        FCB    $EC,$FC,$FC,$FC          ; E4DB
        FCB    $00                      ; E4DF
door_gfx_a_2
        FCB    $B8,$B8,$B8,$C8          ; E4E0
        FCB    $FF,$FF,$FF,$FF          ; E4E4
        FCB    $B8,$B8,$B8,$C8          ; E4E8
        FCB    $00                      ; E4EC
door_gfx_a_1
        FCB    $32,$0D,$1D,$2F          ; E4ED
        FCB    $32,$FF,$FF,$FF          ; E4F1
        FCB    $32,$0D,$1D,$2F          ; E4F5
        FCB    $00                      ; E4F9
door_gfx_a_0
        FCB    $86,$96,$96,$97          ; E4FA
        FCB    $87,$FF,$FF,$FF          ; E4FE
        FCB    $86,$96,$96,$97          ; E502
        FCB    $00                      ; E506

* time_warning_state_tbl: handlers indexed by time_warning_step ($A588); enabled by hurry_active when the stage timer stage_timer reaches $0280 (time warning)
time_warning_state_tbl
        FDB    warning_init             ; E507
        FDB    warning_enter            ; E509
        FDB    warning_leave            ; E50B

* time_warning_init_tbl: 2 records {value for -$10, -$0C and 4,X ; value for -8,X} ($A58A)
time_warning_init_tbl
        FCB    $F7,$22                  ; E50D
        FCB    $07,$2A                  ; E50F

* time_warning_tune_tbl: per stage (stage_x2) tune request stub, called when a game is active ($A5B2)
time_warning_tune_tbl
        FDB    snd_music_0a_tempo7      ; E511
        FDB    snd_music_0f_tempo7      ; E513
        FDB    snd_music_0e_tempo4      ; E515
        FDB    snd_music_0c_tempo7      ; E517
        FDB    snd_music_01_tempo6      ; E519

* enemy_count_tile_tbl: tile for the remainder (enemies_left mod 3) of the enemy count display (enemies left) ($A5FD)
enemy_count_tile_tbl
        FCB    $10,$6F,$5F              ; E51B
