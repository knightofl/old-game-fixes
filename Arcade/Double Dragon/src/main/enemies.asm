* enemies - starts at $B9B0

* One pass for the 9 enemy records ($55 bytes each, not $5E like the players). In mission play and during the stage exit.
* Even passes measure the distances; every 32 passes the ranks and the item seekers are chosen anew; then each enemy in turn
enemies_update
        LDA    <frame_count             ; B9B0 9651
        ANDA   #$01                     ; B9B2 8401
        BNE    loc_B9C8                 ; B9B4 2612  odd pass: no group decisions
        JSR    far_enemies_measure      ; B9B6 bdf99c  distance of every enemy to both players (b1:56F5)
        LDA    <frame_count             ; B9B9 9651
        ANDA   #$1E                     ; B9BB 841e
        BNE    loc_B9C8                 ; B9BD 2609  15 of 16 even passes: done
        JSR    far_rank_sort_all        ; B9BF bdf9a6  sort the distance lists (b5:6F7F)
        JSR    far_enemies_rank         ; B9C2 bdf9b0  give out the ranks: who attacks, who waits (b1:57F6)
        JSR    far_enemies_seek_items   ; B9C5 bdf9ba  send idle enemies to items on the floor (b1:519C)
loc_B9C8
        CLR    enemy_index              ; B9C8 7f09f0  first enemy
        LDX    #enemies                 ; B9CB 8e045e
loc_B9CE
        LDA    ,X                       ; B9CE a684
        LBPL   loc_BA82                 ; B9D0 102a00ae  b7 clear: record not in use
        JSR    enemy_target_load        ; B9D4 bdba9d  distance values of the player this enemy is after
        LDA    <$1B,X                   ; B9D7 a6881b
        ANDA   #$3F                     ; B9DA 843f
        CMPA   #$0B                     ; B9DC 810b  state $0B = falls out of the picture: updated on every pass, always
        BEQ    loc_BA07                 ; B9DE 2727
        LDA    <mission                 ; B9E0 9636
        CMPA   #$03                     ; B9E2 8103  mission 3 ...
        BNE    loc_B9EA                 ; B9E4 2604
        TST    <area_no                 ; B9E6 0d38  mission 3 with area_no set: no test of the screen position
        BNE    loc_BA00                 ; B9E8 2616  ... beyond area 0: the scripted entries of the last fight stand outside the picture
loc_B9EA
        LDD    <cam_x                   ; B9EA dc3c
        ADDD   #$0130                   ; B9EC c30130  $130 = 304 pixels, 48 beyond the right edge
        CMPD   <<4,X                    ; B9EF 10a304  not beyond that line
        LBCC   loc_BA00                 ; B9F2 1024000a  near enough: update
        LDA    stage_flags              ; B9F6 b609f2
        BPL    loc_BA73                 ; B9F9 2a78  b7 clear = the boss is still there: enemies far to the right are not updated, only checked for removal
        LDA    stage_ending             ; B9FB b60e52  boss gone, exit sequence not begun: let them come
        BNE    loc_BA73                 ; B9FE 2673
loc_BA00
        JSR    enemy_frame_gate         ; BA00 bdbb15  every enemy runs in every second pass (its number and the pass are of different parity)
        LBCC   loc_BA73                 ; BA03 1024006c  carry clear: not its turn
loc_BA07
        LDA    <$21,X                   ; BA07 a68821
        BEQ    loc_BA14                 ; BA0A 2708  empty hands
        LDY    <$41,X                   ; BA0C 10ae8841  +$41 = record of the carried item
        LDA    <<3,X                    ; BA10 a603  the item looks the same way
        STA    <<3,Y                    ; BA12 a723
loc_BA14
        LDY    #enemy_mission_tbl       ; BA14 108eba1d  update sequence of the mission
        LDA    <mission                 ; BA18 9636
        LSLA                            ; BA1A 48  2 bytes per pointer
        JMP    [A,Y]                    ; BA1B 6eb6

* enemy update by mission 0-3
enemy_mission_tbl
        FDB    enemy_update_m0          ; BA1D
        FDB    enemy_update_m1          ; BA1F
        FDB    enemy_update_m2          ; BA21
        FDB    enemy_update_m3          ; BA23

* Mission 0: thrown items that hit, state routine, throw a carried item
enemy_update_m0
        JSR    far_enemy_item_contact   ; BA25 bdf992  a moving item hits the enemy (b5:66F1)
        JSR    enemy_state_run          ; BA28 bdbaa7
        JSR    far_enemy_throw_item     ; BA2B bdf96a  knife or dynamite in the hand: start the throw (b5:6945)
        JMP    loc_BA73                 ; BA2E 7eba73

* Mission 1: as mission 0, with removal of enemies left behind the lift, the conveyor belts and the pits at their ends
enemy_update_m1
        JSR    far_enemy_remove_mission1 ; BA31 bdfd3a  removes X left of $600 once the lift is done (b5:6D61)
        JSR    enemy_state_run          ; BA34 bdbaa7
        JSR    far_floor_conveyor       ; BA37 bdfbc0  moving floor: carried 1 pixel to the right (b1:5C88)
        JSR    far_enemy_item_contact   ; BA3A bdf992
        JSR    far_floor_pit_4          ; BA3D bdfbca  hole: X falls (b1:5CEE)
        JSR    far_enemy_throw_item     ; BA40 bdf96a
        JMP    loc_BA73                 ; BA43 7eba73

* Mission 2: as mission 0, with removal of enemies left behind, the holes of the bridge and the water below
enemy_update_m2
        JSR    far_enemy_remove_mission2 ; BA46 bdfd44  b5:6E57
        JSR    far_enemy_item_contact   ; BA49 bdf992
        JSR    enemy_state_run          ; BA4C bdbaa7
        JSR    far_floor_pit_4          ; BA4F bdfbca  holes in the bridge (b1:5CEE)
        JSR    far_enemy_throw_item     ; BA52 bdf96a
        JSR    far_floor_hazard_5       ; BA55 bdfbde  water: X sinks (b1:5DDA)
        JMP    loc_BA73                 ; BA58 7eba73

* Mission 3: as mission 0, with the reinforcement of the last fight, the boss's gun, and the drop at the front edge
enemy_update_m3
        JSR    far_enemy_item_contact   ; BA5B bdf992
        JSR    enemy_reinforce_m3       ; BA5E bdbb64  puts new enemies on the ledge in area 1 (b1:6376)
        JSR    enemy_state_run          ; BA61 bdbaa7
        JSR    far_enemy_throw_item     ; BA64 bdf96a
        JSR    far_type2_try_shot       ; BA67 bdf974  type 2, the last boss: fires when the target is in line (b5:6ABD)
        JSR    far_enemy_drop_behind    ; BA6A bdfbe8  removes enemies left behind X $1906 (b1:61BA)
        JSR    far_enemy_type2_counter  ; BA6D bdfbf2  type 2 answers move 8 of the player (b5:43C3)
        JSR    far_floor_pit_6          ; BA70 bdfbd4  the drop along the front edge (b1:5DD0)
loc_BA73
        LDA    ,X                       ; BA73 a684  may have been removed by now
        BPL    loc_BA82                 ; BA75 2a0b  gone
        JSR    far_enemy_remove_far     ; BA77 bdf960  sets b6 (in play) once it is inside the picture; removes a record only when b7 and b6 are both set and it is below the picture (b5:68D0)
        JSR    far_object_on_screen_fefb ; BA7A bdfefb  carry set = not on the screen
        BCS    loc_BA82                 ; BA7D 2503
        JSR    far_draw_list_add        ; BA7F bdff10  queue for drawing
loc_BA82
        LDA    <$34,X                   ; BA82 a68834
        ANDA   #$0C                     ; BA85 840c  drop the hit flags of this frame, keep b2 and b3
        STA    <$34,X                   ; BA87 a78834
        LDB    #$55                     ; BA8A c655  next record; this is also where unused records join
        ABX                             ; BA8C 3a
        INC    enemy_index              ; BA8D 7c09f0
        LDA    enemy_index              ; BA90 b609f0
        CMPA   #$09                     ; BA93 8109  nine enemies
        LBCS   loc_B9CE                 ; BA95 1025ff35  more records left
        JSR    far_enemies_leave        ; BA99 bdf97e  after the end of the boss: free the waiting enemies, the others drop what they carry (b5:6B2B)
        RTS                             ; BA9C 39

* Bank 1 $5BFD: target of enemy X: pointer in $0E4B, distances in $0E48/$0E49, side in $0E4A
enemy_target_load
        JSR    bank1_or                 ; BA9D bdbb40
        JSR    v_enemy_load_target      ; BAA0 bd4075
        JSR    bank0_select_cc          ; BAA3 bdbb4d
        RTS                             ; BAA6 39

* Take the damage, start a new decision if idle, run the state routine of enemy X, then probe the floor for the pit checks of the caller
enemy_state_run
        LDA    ,X                       ; BAA7 a684
        BPL    loc_BADC                 ; BAA9 2a31  record free
        BITA   #$40                     ; BAAB 8540  flag b6 = in play; without it no decisions are made
        BEQ    loc_BACD                 ; BAAD 271e
        JSR    far_damage_apply         ; BAAF bdfed4  carry out a pending hit (b0:675D): may set the reaction state
        LDA    <$39,X                   ; BAB2 a68839
        BMI    loc_BACD                 ; BAB5 2b16  b7 of +$39 = this rank has been acted on; the ranking clears it every 32 passes
        LDA    <$1B,X                   ; BAB7 a6881b
        ANDA   #$3F                     ; BABA 843f
        CMPA   #$00                     ; BABC 8100
        BNE    loc_BAC5                 ; BABE 2605  busy: only state 0 (idle) can be left for a new decision
        LDA    #$00                     ; BAC0 8600  b7 of the state cleared: state 0 starts again and decides anew
        STA    <$1B,X                   ; BAC2 a7881b
loc_BAC5
        LDA    <$39,X                   ; BAC5 a68839
        ORA    #$80                     ; BAC8 8a80  acted on
        STA    <$39,X                   ; BACA a78839
loc_BACD
        LDA    <$1B,X                   ; BACD a6881b  state number
        ANDA   #$3F                     ; BAD0 843f
        LSLA                            ; BAD2 48
        LDY    #enemy_state_tbl         ; BAD3 108ebadd
        JSR    [A,Y]                    ; BAD7 adb6  the state routine may free the record
        JSR    far_floor_probe          ; BAD9 bdf988  kind of floor below X (b1:5E19)
loc_BADC
        RTS                             ; BADC 39

* enemy states 0-$1B; the FE40-FE67 entries jump into the fixed ROM, most of them to routines of the player table at $8B30
enemy_state_tbl
        FDB    far_enemy_state0_ai      ; BADD  states 0-3: idle and AI, knocked down, hit, dazed
        FDB    far_obj_state_knocked    ; BADF
        FDB    far_obj_state_hit        ; BAE1
        FDB    far_obj_state_dazed      ; BAE3
        FDB    far_obj_state_get_up     ; BAE5  states 4-7: get up, lying, holds a player, attack
        FDB    far_obj_state_lying      ; BAE7
        FDB    far_enemy_state6_hold    ; BAE9
        FDB    far_enemy_state7_attack  ; BAEB
        FDB    far_enemy_state8_attack  ; BAED  states 8-$0B: attack, held, grapple, falls out of the picture
        FDB    far_obj_state_partner_hidden ; BAEF
        FDB    far_obj_state_grapple    ; BAF1
        FDB    far_obj_state_fall_out   ; BAF3
        FDB    far_obj_state_partner_hidden ; BAF5  states $0C-$0F: hidden in a pair, picks up an item; $0E and $0F: no code sets them
        FDB    far_obj_state_pick_up    ; BAF7
        FDB    far_obj_state_partner_hidden ; BAF9
        FDB    far_obj_state_partner_hidden ; BAFB
        FDB    far_enemy_state10_ambush ; BAFD  states $10-$13: ambush, leap, ladder or fence, walk in
        FDB    far_enemy_state11_leap   ; BAFF
        FDB    enemy_state12            ; BB01
        FDB    far_enemy_state13_walk_in ; BB03
        FDB    far_enemy_state13_walk_in_fd58 ; BB05  states $14-$17: walk in (two more), lifts a heavy item, shakes
        FDB    far_enemy_state13_walk_in_fd62 ; BB07
        FDB    far_obj_state_lift_item  ; BB09
        FDB    enemy_state17            ; BB0B
        FDB    far_obj_state_removed_by_terrain ; BB0D  states $18-$1B: sinks in water, entry of the last boss, two of the reinforcement
        FDB    enemy_state19            ; BB0F
        FDB    enemy_state1a            ; BB11
        FDB    enemy_state1b            ; BB13

* Bank 1 $5E91: carry set when enemy X is updated in this frame
enemy_frame_gate
        JSR    bank1_or                 ; BB15 bdbb40
        JSR    v_enemy_frame_check      ; BB18 bd4036
        PSHS   CC                       ; BB1B 3401  carry = result
        JSR    bank0_select_cc          ; BB1D bdbb4d
        PULS   CC,PC                    ; BB20 3581

* State $12, bank 1 $4D90: on a ladder or fence, phase in +$37
enemy_state12
        JSR    bank1_or                 ; BB22 bdbb40
        JSR    v_enemy_state12_climb    ; BB25 bd402a
        JSR    bank0_select_cc          ; BB28 bdbb4d
        RTS                             ; BB2B 39

* State $17, bank 1 $5061: entrance pause: poses $20/$21 in turn, 8 calls each, then state 0. Seen at the enemies that break out of walls; the boss of mission 2 goes through it without showing the poses
enemy_state17
        JSR    bank1_or                 ; BB2C bdbb40
        JSR    v_enemy_state17_shake    ; BB2F bd402d
        JSR    bank0_select_cc          ; BB32 bdbb4d
        RTS                             ; BB35 39

* State $19, bank 1 $54FF: entrance of the last boss in 7 steps
enemy_state19
        JSR    bank1_or                 ; BB36 bdbb40
        JSR    v_state19_boss_entry     ; BB39 bd4033
        JSR    bank0_select_cc          ; BB3C bdbb4d
        RTS                             ; BB3F 39

* Select bank 1; A kept
bank1_or
        PSHS   A                        ; BB40 3402
        LDA    <bank_shadow             ; BB42 963a
        ORA    #$20                     ; BB44 8a20  b5 = bank 1, only right when bank 0 was selected
        STA    <bank_shadow             ; BB46 973a
        STA    IO_BANKSWITCH            ; BB48 b73808
        PULS   A,PC                     ; BB4B 3582

* Select bank 0; A and the flags kept
bank0_select_cc
        PSHS   A,CC                     ; BB4D 3403
        LDA    <bank_shadow             ; BB4F 963a
        ANDA   #$1F                     ; BB51 841f  clears b7-b5 = bank 0
        STA    <bank_shadow             ; BB53 973a
        STA    IO_BANKSWITCH            ; BB55 b73808
        PULS   CC,A,PC                  ; BB58 3583

* Bank 1 $61D4, which is only an RTS. No caller: left over
b1_nop_61d4
        JSR    bank1_or                 ; BB5A bdbb40  no code refers to this routine
        JSR    v_stub_61d4              ; BB5D bd4072
        JSR    bank0_select_cc          ; BB60 bdbb4d
        RTS                             ; BB63 39

* Bank 1 $6376: mission 3 with area_no 1: put a new enemy into a free record, in state $1A
enemy_reinforce_m3
        JSR    bank1_or                 ; BB64 bdbb40
        JSR    v_final_spawn            ; BB67 bd407e
        JSR    bank0_select_cc          ; BB6A bdbb4d
        RTS                             ; BB6D 39

* State $1A, bank 1 $63DD: reinforcement of the last fight walks along the ledge to X $1B80, then state $1B
enemy_state1a
        JSR    bank1_or                 ; BB6E bdbb40
        JSR    v_state1a_walk_to_edge   ; BB71 bd4081
        JSR    bank0_select_cc          ; BB74 bdbb4d
        RTS                             ; BB77 39

* State $1B, bank 1 $6411: jumps down from the ledge
enemy_state1b
        JSR    bank1_or                 ; BB78 bdbb40
        JSR    v_state1b_jump_down      ; BB7B bd4084
        JSR    bank0_select_cc          ; BB7E bdbb4d
        RTS                             ; BB81 39
