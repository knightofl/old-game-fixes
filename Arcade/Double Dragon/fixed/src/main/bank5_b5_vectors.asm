* bank5_b5_vectors - starts at $4000

* Bank 5 entry points, called from the stubs in the fixed ROM after bank 5 was selected. Entries whose comment says "no caller"
* are left over: nothing in the program jumps to them.
v_enemy_attack_set
        JMP    enemy_attack_set         ; 4000 7e4100  no caller: b5:51BB calls the routine directly
v_enemy_attack_choose
        JMP    enemy_attack_choose      ; 4003 7e4257  no caller: b5:51BE calls the routine directly

v_enemy_attack_execute
        JMP    enemy_attack_execute     ; 4006 7e4dd9

v_enemy_attack_plan
        JMP    enemy_attack_plan        ; 4009 7e510f

v_chance_roll
        JMP    chance_roll              ; 400C 7e5217

v_walk_animate
        JMP    walk_animate             ; 400F 7e5277

v_players_place_start
        JMP    players_place_start      ; 4012 7e5321  only the stub at $FCA0, which has no caller itself

v_player_leave_screen
        JMP    player_leave_screen      ; 4015 7e5391

v_player_respawn_place
        JMP    player_respawn_place     ; 4018 7e53d6

v_stage_items_update
        JMP    stage_items_update       ; 401B 7e5829

v_item_lift
        JMP    item_lift                ; 401E 7e5c9c

v_item_loop_anim
        JMP    item_loop_anim           ; 4021 7e5da6
v_item_static
        JMP    item_static              ; 4024 7e5ddc  no caller

v_item_static_4027
        JMP    item_static              ; 4027 7e5ddc  item kind $0F, the bullet of enemy type 2: executed, but only a plain RTS (b5:5DDC); the bullet is moved elsewhere

v_item_wall_break
        JMP    item_wall_break          ; 402A 7e5ddd

v_item_trap
        JMP    item_trap                ; 402D 7e5e27

v_item_door
        JMP    item_door                ; 4030 7e5e71

v_item_lift_door
        JMP    item_lift_door           ; 4033 7e5eb4

v_item_ambusher
        JMP    item_ambusher            ; 4036 7e5f3b

v_b5_nop_55a8
        JMP    b5_nop_55a8              ; 4039 7e55a8

v_player_grab_from_behind
        JMP    player_grab_from_behind  ; 403C 7e55a9

v_item_static_403f
        JMP    item_static              ; 403F 7e5ddc  entry for item kind $10 at $BC27; the table at $BBEC stops kinds $10-$13 before

v_item_static_4042
        JMP    item_static              ; 4042 7e5ddc  item kind $11, same reason

v_text_print
        JMP    text_print               ; 4045 7e5fff

v_hud_draw
        JMP    hud_draw                 ; 4048 7e6084  prints text 0, clears the border columns and rows, prints the numbers (b5:6084)

v_text_put_char
        JMP    text_put_char            ; 404B 7e606b  no caller: writes one tile to the text layer (b5:606B)

v_hud_draw_marks
        JMP    hud_draw_marks           ; 404E 7e6094  no caller: 8 fixed tiles at $1F04 (b5:6094)

v_clock_init
        JMP    clock_init               ; 4051 7e651b  (b5:651B)

v_clock_update
        JMP    clock_update             ; 4054 7e6568  (b5:6568)

v_print_number
        JMP    print_number             ; 4057 7e6447  number A of the table at b5:64C7 (b5:6447)

v_hud_draw_lives
        JMP    hud_draw_lives           ; 405A 7e6608  (b5:6608)

v_hud_draw_energy
        JMP    hud_draw_energy          ; 405D 7e6664  both energy bars (b5:6664)

v_player_item_contact
        JMP    player_item_contact      ; 4060 7e6730  player touches an item: pick up, kick or get hurt (b5:6730)

v_enemy_item_contact
        JMP    enemy_item_contact       ; 4063 7e66f1  item flying or lying at an enemy (b5:66F1)

v_trap_choose
        JMP    trap_choose              ; 4066 7e5709

v_enemy_remove_far
        JMP    enemy_remove_far         ; 4069 7e68d0  (b5:68D0)

v_enemy_try_ladder
        JMP    enemy_try_ladder         ; 406C 7e6c1a  enemy on another level than its target starts state $12 (b5:6C1A)

v_enemy_throw_item
        JMP    enemy_throw_item         ; 406F 7e6945  enemy with item code 1 or 4 in the hand starts its attack move (b5:6945)

v_item_static_4072
        JMP    item_static              ; 4072 7e5ddc  item kind $12, same reason as b5:403F
v_item_static_4075
        JMP    item_static              ; 4075 7e5ddc  no caller

v_player_finish_stunned
        JMP    player_finish_stunned    ; 4078 7e56a5

v_rank_assign_both
        JMP    rank_assign_both         ; 407B 7e7103  (b5:7103)

v_rank_assign_both_407e
        JMP    rank_assign_both         ; 407E 7e7103  same target; its two stubs $F950 and $FD30 have no caller

v_item_remove_offscreen
        JMP    item_remove_offscreen    ; 4081 7e6a1b  (b5:6A1B)

v_rank_assign_p1
        JMP    rank_assign_p1           ; 4084 7e7011  (b5:7011)

v_rank_assign_p2
        JMP    rank_assign_p2           ; 4087 7e708a  only when player 2 plays alone (b1:584F); not in the test runs (b5:708A)

v_type2_try_shot
        JMP    type2_try_shot           ; 408A 7e6abd  last boss (type 2) on his feet, target at least $39 away across, within 8 in depth and also standing: starts attack 4, the machine gun (b5:6ABD)

v_enemies_leave
        JMP    enemies_leave            ; 408D 7e6b2b  removes the enemies that are out of play once stage_flags b7 is set (b5:6B2B)

v_enemy_face_target
        JMP    enemy_face_target        ; 4090 7e6be1  (b5:6BE1)

v_sign_draw
        JMP    sign_draw                ; 4093 7e725a  4x4 tiles at $1AAC, A = 0 erases (b5:725A)

v_rank_add_p1
        JMP    rank_add_p1              ; 4096 7e6ed3  adds squared distance + enemy index to the list of player 1 (b5:6ED3)

v_rank_add_p2
        JMP    rank_add_p2              ; 4099 7e6f1a  only when player 2 plays alone (b1:5738); not in the test runs (b5:6F1A)

v_rank_add_nearer
        JMP    rank_add_nearer          ; 409C 7e6f61  picks the nearer player, then one of the two routines above (b5:6F61)

v_rank_sort_all
        JMP    rank_sort_all            ; 409F 7e6f7f  sorts the four distance lists (b5:6F7F)

v_enemy_mode_f_check
        JMP    enemy_mode_f_check       ; 40A2 7e6d17  mission 2, section 1 only: +$38 = $0F (b5:6D17)

v_sign_update
        JMP    sign_update              ; 40A5 7e7203  shows the 4x4 sign four times with sound $12 (b5:7203)
v_b5_unused_rts
        JMP    b5_unused_rts            ; 40A8 7e729a  no caller

v_object_bullet_contact
        JMP    object_bullet_contact    ; 40AB 7e68a2  (b5:68A2)

v_item_static_40ae
        JMP    item_static              ; 40AE 7e5ddc  item kind $13, same reason as b5:403F
v_b5_unused_rts_40b1
        JMP    b5_unused_rts            ; 40B1 7e729a  no caller

v_items_remove_behind
        JMP    items_remove_behind      ; 40B4 7e729b  by mission, for all 16 items (b5:729B)

v_enemy_remove_mission1
        JMP    enemy_remove_mission1    ; 40B7 7e6d61  (b5:6D61)

v_player_time_over
        JMP    player_time_over         ; 40BA 7e6dd0  kills the player when the timer has run out (b5:6DD0)

v_enemy_remove_mission2
        JMP    enemy_remove_mission2    ; 40BD 7e6e57  (b5:6E57)

v_enemy_type2_counter
        JMP    enemy_type2_counter      ; 40C0 7e43c3

v_attack_prepare
        JMP    attack_prepare           ; 40C3 7e735c  +$3F = delay by type, mission and move (b5:735C)

v_attack_wait
        JMP    attack_wait              ; 40C6 7e7537  carry set when the delay is over (b5:7537)
v_spawn_item8
        JMP    spawn_item8              ; 40C9 7e755d  no caller; bank 5 calls the routine directly: creates an item of kind 8 at the object (b5:755D)

v_item8_update
        JMP    item8_update             ; 40CC 7e759a  4 frames, then free (b5:759A)

v_damage_partner
        JMP    damage_partner           ; 40CF 7e66ca  A = energy taken from the partner +$2D (b5:66CA)

v_type2_attack_shoot
        JMP    type2_attack_shoot       ; 40D2 7e7755  poses $1F,$20, sound $96, creates a shot at x +/-$20 (b5:7755)

v_type2_attack_3
        JMP    type2_attack_3           ; 40D5 7e7672  attack 3 of the last boss: only started by the counter b5:43C3, not reached in play; poses $25, $26 (b5:7672)

v_type2_attack_2
        JMP    type2_attack_2           ; 40D8 7e762d  turns round, poses $27,$28 (b5:762D)

v_type2_attack_0
        JMP    type2_attack_0           ; 40DB 7e75a7  attack 0 of the last boss, not reached in the test runs: he was shot down or shot first; poses $21-$24 (b5:75A7)

v_type2_attack_1
        JMP    type2_attack_1           ; 40DE 7e75ea  attack 1 of the last boss, as attack 0; poses $24-$21 (b5:75EA)

v_enemy_attack_2c
        JMP    enemy_attack_2c          ; 40E1 7e76b0  poses $2C-$2E, not with item code 2 (b5:76B0)

v_enemy_attack_43
        JMP    enemy_attack_43          ; 40E4 7e76fc  poses $43-$46, speed by mission (b5:76FC)
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 40E7  unused
        FCB    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 40F7
