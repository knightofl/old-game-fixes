; CODE0: translated from the arcade code BA25 - BB6D

; Mission 0: thrown items that hit, state routine, throw a carried item
enemy_update_m0:
        ; BA25 JSR far_enemy_item_contact ; a moving item hits the enemy (b5:66F1)
        jsr far_enemy_item_contact
        ; BA28 JSR enemy_state_run
        jsr enemy_state_run
        ; BA2B JSR far_enemy_throw_item ; knife or dynamite in the hand: start the throw (b5:6945)
        jsr far_enemy_throw_item
        ; BA2E JMP loc_BA73
        jmp loc_BA73

; Mission 1: as mission 0, with removal of enemies left behind the lift, the conveyor belts and the pits at their ends
enemy_update_m1:
        ; BA31 JSR far_enemy_remove_mission1 ; removes X left of $600 once the lift is done (b5:6D61)
        jsr far_s_far_enemy_remove_mission1
        ; BA34 JSR enemy_state_run
        jsr enemy_state_run
        ; BA37 JSR far_floor_conveyor ; moving floor: carried 1 pixel to the right (b1:5C88)
        jsr far_floor_conveyor
        ; BA3A JSR far_enemy_item_contact
        jsr far_enemy_item_contact
        ; BA3D JSR far_floor_pit_4 ; hole: X falls (b1:5CEE)
        jsr far_floor_pit_4
        ; BA40 JSR far_enemy_throw_item
        jsr far_enemy_throw_item
        ; BA43 JMP loc_BA73
        jmp loc_BA73

; Mission 2: as mission 0, with removal of enemies left behind, the holes of the bridge and the water below
enemy_update_m2:
        ; BA46 JSR far_enemy_remove_mission2 ; b5:6E57
        jsr far_s_far_enemy_remove_mission2
        ; BA49 JSR far_enemy_item_contact
        jsr far_enemy_item_contact
        ; BA4C JSR enemy_state_run
        jsr enemy_state_run
        ; BA4F JSR far_floor_pit_4 ; holes in the bridge (b1:5CEE)
        jsr far_floor_pit_4
        ; BA52 JSR far_enemy_throw_item
        jsr far_enemy_throw_item
        ; BA55 JSR far_floor_hazard_5 ; water: X sinks (b1:5DDA)
        jsr far_floor_hazard_5
        ; BA58 JMP loc_BA73
        jmp loc_BA73

; One pass for the 9 enemy records ($55 bytes each, not $5E like the players). In mission play and during the stage exit.
; Even passes measure the distances; every 32 passes the ranks and the item seekers are chosen anew; then each enemy in turn
enemies_update:
        ; B9B0 LDA <frame_count
        lda z:frame_count
        ; B9B2 ANDA #$01
        and #$01
        ; B9B4 BNE loc_B9C8 ; odd pass: no group decisions
        bne loc_B9C8
        ; B9B6 JSR far_enemies_measure ; distance of every enemy to both players (b1:56F5)
        jsr far_enemies_measure
        ; B9B9 LDA <frame_count
        lda z:frame_count
        ; B9BB ANDA #$1E
        and #$1E
        ; B9BD BNE loc_B9C8 ; 15 of 16 even passes: done
        bne loc_B9C8
        ; B9BF JSR far_rank_sort_all ; sort the distance lists (b5:6F7F)
        jsr far_rank_sort_all
        ; B9C2 JSR far_enemies_rank ; give out the ranks: who attacks, who waits (b1:57F6)
        jsr far_enemies_rank
        ; B9C5 JSR far_enemies_seek_items ; send idle enemies to items on the floor (b1:519C)
        jsr far_enemies_seek_items
loc_B9C8:
        ; B9C8 CLR enemy_index ; first enemy
        stz a:enemy_index
        clc
        ; B9CB LDX #enemies
        ldx #<(enemies)
        stx z:rX
        ldx #>(enemies)
        stx z:rX+1
loc_B9CE:
        ; B9CE LDA ,X
        lda (rX)
        ; B9D0 LBPL loc_BA82 ; b7 clear: record not in use
        bmi *+5
        jmp loc_BA82
        ; B9D4 JSR enemy_target_load ; distance values of the player this enemy is after
        jsr enemy_target_load
        ; B9D7 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; B9DA ANDA #$3F
        and #$3F
        ; B9DC CMPA #$0B ; state $0B = falls out of the picture: updated on every pass, always
        cmp #$0B
        ; B9DE BEQ loc_BA07
        beq loc_BA07
        ; B9E0 LDA <mission
        lda z:mission
        ; B9E2 CMPA #$03 ; mission 3 ...
        cmp #$03
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; B9E4 BNE loc_B9EA
        bne loc_B9EA
        ; B9E6 TST <area_no ; mission 3 with area_no set: no test of the screen position
        ldx z:area_no
        ; B9E8 BNE loc_BA00 ; ... beyond area 0: the scripted entries of the last fight stand outside the picture
        bne loc_BA00
loc_B9EA:
        ; B9EA LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; B9EC ADDD #$0130 ; $130 = 304 pixels, 48 beyond the right edge
        tax
        clc
        lda z:rB
        adc #$30
        sta z:rB
        txa
        adc #$01
        ; B9EF CMPD <<4,X ; not beyond that line
        ldy #4
        cmp (rX),y
        bne L828_
        tax
        lda z:rB
        iny
        cmp (rX),y
        sax
L828_:
        rol a
        eor #1
        ror a
        ; B9F2 LBCC loc_BA00 ; near enough: update
        bcc loc_BA00
        ; B9F6 LDA stage_flags
        lda a:stage_flags
        ; B9F9 BPL loc_BA73 ; b7 clear = the boss is still there: enemies far to the right are not updated, only checked for removal
        bpl loc_BA73
        ; B9FB LDA stage_ending ; boss gone, exit sequence not begun: let them come
        lda a:stage_ending
        ; B9FE BNE loc_BA73
        bne loc_BA73
loc_BA00:
        ; BA00 JSR enemy_frame_gate ; every enemy runs in every second pass (its number and the pass are of different parity)
        jsr enemy_frame_gate
        ; BA03 LBCC loc_BA73 ; carry clear: not its turn
        bcc loc_BA73
loc_BA07:
        ; BA07 LDA <$21,X
        ldy #33
        lda (rX),y
        ; BA0A BEQ loc_BA14 ; empty hands
        beq loc_BA14
        ; BA0C LDY <$41,X ; +$41 = record of the carried item
        ldy #65
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; BA10 LDA <<3,X ; the item looks the same way
        ldy #3
        lda (rX),y
        ; BA12 STA <<3,Y
        ldy #3
        sta (rY),y
loc_BA14:
        ; BA14 LDY #enemy_mission_tbl ; update sequence of the mission
        ldx #<(enemy_mission_tbl)
        stx z:rY
        ldx #>(enemy_mission_tbl)
        stx z:rY+1
        ; BA18 LDA <mission
        lda z:mission
        ; BA1A LSLA  ; 2 bytes per pointer
        asl a
        ; BA1B JMP [A,Y]
        tax
        jmp (T_BA1B,x)

; Mission 3: as mission 0, with the reinforcement of the last fight, the boss's gun, and the drop at the front edge
enemy_update_m3:
        ; BA5B JSR far_enemy_item_contact
        jsr far_enemy_item_contact
        ; BA5E JSR enemy_reinforce_m3 ; puts new enemies on the ledge in area 1 (b1:6376)
        jsr enemy_reinforce_m3
        ; BA61 JSR enemy_state_run
        jsr enemy_state_run
        ; BA64 JSR far_enemy_throw_item
        jsr far_enemy_throw_item
        ; BA67 JSR far_type2_try_shot ; type 2, the last boss: fires when the target is in line (b5:6ABD)
        jsr far_type2_try_shot
        ; BA6A JSR far_enemy_drop_behind ; removes enemies left behind X $1906 (b1:61BA)
        jsr far_enemy_drop_behind
        ; BA6D JSR far_enemy_type2_counter ; type 2 answers move 8 of the player (b5:43C3)
        jsr far_enemy_type2_counter
        ; BA70 JSR far_floor_pit_6 ; the drop along the front edge (b1:5DD0)
        jsr far_floor_pit_6
loc_BA73:
        ; BA73 LDA ,X ; may have been removed by now
        lda (rX)
        ; BA75 BPL loc_BA82 ; gone
        bpl loc_BA82
        ; BA77 JSR far_enemy_remove_far ; sets b6 (in play) once it is inside the picture; removes a record only when b7 and b6 are both set and it is below the picture (b5:68D0)
        jsr far_enemy_remove_far
        ; BA7A JSR far_object_on_screen_fefb ; carry set = not on the screen
        jsr object_on_screen
        ; BA7D BCS loc_BA82
        bcs loc_BA82
        ; BA7F JSR far_draw_list_add ; queue for drawing
        jsr far_draw_list_add
loc_BA82:
        ; BA82 LDA <$34,X
        ldy #52
        lda (rX),y
        ; BA85 ANDA #$0C ; drop the hit flags of this frame, keep b2 and b3
        and #$0C
        ; BA87 STA <$34,X
        ldy #52
        sta (rX),y
        ; BA8A LDB #$55 ; next record; this is also where unused records join
        ldx #$55
        stx z:rB
        ; BA8C ABX
        tax
        clc
        lda z:rX
        adc z:rB
        sta z:rX
        bcc L829_
        inc z:rX+1
L829_:
        txa
        ; BA8D INC enemy_index
        inc a:enemy_index
        ; BA90 LDA enemy_index
        lda a:enemy_index
        ; BA93 CMPA #$09 ; nine enemies
        cmp #$09
        rol a
        eor #1
        ror a
        ; BA95 LBCS loc_B9CE ; more records left
        bcc *+5
        jmp loc_B9CE
        ; BA99 JSR far_enemies_leave ; after the end of the boss: free the waiting enemies, the others drop what they carry (b5:6B2B)
        jsr far_enemies_leave
        ; BA9C RTS
        rts

; Bank 1 $5BFD: target of enemy X: pointer in $0E4B, distances in $0E48/$0E49, side in $0E4A
enemy_target_load:
        ; BA9D JSR bank1_or
        jsr bank1_or
        ; BAA0 JSR v_enemy_load_target
        jsr enemy_load_target
        ; BAA3 JSR bank0_select_cc
        jsr bank0_select_cc
        ; BAA6 RTS
        rts

; Take the damage, start a new decision if idle, run the state routine of enemy X, then probe the floor for the pit checks of the caller
enemy_state_run:
        ; BAA7 LDA ,X
        lda (rX)
        ; BAA9 BPL loc_BADC ; record free
        bpl loc_BADC
        ; BAAB BITA #$40 ; flag b6 = in play; without it no decisions are made
        bit #$40
        ; BAAD BEQ loc_BACD
        beq loc_BACD
        ; BAAF JSR far_damage_apply ; carry out a pending hit (b0:675D): may set the reaction state
        jsr damage_apply
        ; BAB2 LDA <$39,X
        ldy #57
        lda (rX),y
        ; BAB5 BMI loc_BACD ; b7 of +$39 = this rank has been acted on; the ranking clears it every 32 passes
        bmi loc_BACD
        ; BAB7 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; BABA ANDA #$3F
        and #$3F
        ; BABC CMPA #$00
        cmp #$00
        ; BABE BNE loc_BAC5 ; busy: only state 0 (idle) can be left for a new decision
        bne loc_BAC5
        ; BAC0 LDA #$00 ; b7 of the state cleared: state 0 starts again and decides anew
        lda #$00
        ; BAC2 STA <$1B,X
        ldy #27
        sta (rX),y
loc_BAC5:
        ; BAC5 LDA <$39,X
        ldy #57
        lda (rX),y
        ; BAC8 ORA #$80 ; acted on
        ora #$80
        ; BACA STA <$39,X
        ldy #57
        sta (rX),y
loc_BACD:
        ; BACD LDA <$1B,X ; state number
        ldy #27
        lda (rX),y
        ; BAD0 ANDA #$3F
        and #$3F
        ; BAD2 LSLA
        asl a
        ; BAD3 LDY #enemy_state_tbl
        ldx #<(enemy_state_tbl)
        stx z:rY
        ldx #>(enemy_state_tbl)
        stx z:rY+1
        ; BAD7 JSR [A,Y] ; the state routine may free the record
        tax
        jsr JT_BAD7
        ; BAD9 JSR far_floor_probe ; kind of floor below X (b1:5E19)
        jsr far_floor_probe
loc_BADC:
        ; BADC RTS
        rts

; Bank 1 $5E91: carry set when enemy X is updated in this frame
enemy_frame_gate:
        ; BB15 JSR bank1_or
        jsr bank1_or
        ; BB18 JSR v_enemy_frame_check
        jsr enemy_frame_check
        ; BB1B PSHS CC ; carry = result
        php
        ; BB1D JSR bank0_select_cc
        jsr bank0_select_cc
        ; BB20 PULS CC,PC
        plp
        rts

; Select bank 1; A kept
bank1_or:
        ; BB40 PSHS A
        pha
        ; BB42 LDA <bank_shadow
        lda z:bank_shadow
        ; BB44 ORA #$20 ; b5 = bank 1, only right when bank 0 was selected
        ora #$20
        ; BB46 STA <bank_shadow
        sta z:bank_shadow
        ; BB48 STA IO_BANKSWITCH
        jsr setbank
        ; BB4B PULS A,PC
        pla
        rts

; Select bank 0; A and the flags kept
bank0_select_cc:
        ; BB4D PSHS A,CC
        pha
        php
        ; BB4F LDA <bank_shadow
        lda z:bank_shadow
        ; BB51 ANDA #$1F ; clears b7-b5 = bank 0
        and #$1F
        ; BB53 STA <bank_shadow
        sta z:bank_shadow
        ; BB55 STA IO_BANKSWITCH
        jsr setbank
        ; BB58 PULS CC,A,PC
        ply
        sty z:rT
        pla
        ldy z:rT
        phy
        plp
        rts

; Bank 1 $6376: mission 3 with area_no 1: put a new enemy into a free record, in state $1A
enemy_reinforce_m3:
        ; BB64 JSR bank1_or
        jsr bank1_or
        ; BB67 JSR v_final_spawn
        jsr far_s_final_spawn
        ; BB6A JSR bank0_select_cc
        jsr bank0_select_cc
        ; BB6D RTS
        rts
