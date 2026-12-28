run_boss_intro:
        ; A620 LDU #boss_intro_table
        ldx #<(boss_intro_table-80)
        stx rRU
        ldx #>(boss_intro_table-80)
        stx rRU+1
        ; A623 LDA <boss_intro_step
        lda boss_intro_step
        ; A625 LSLA 
        asl a
        ; A626 JMP [A,U]
        clc
        adc #80
        tay
        lda (rRU),y
        sta rJ+1
        iny
        lda (rRU),y
        sta rJ
        jmp (rJ+$2000)
boss_intro_start:
        ; A632 INC <boss_intro_step
        inc boss_intro_step
        ; A634 RTS 
        rts
boss_intro_bonus:
        ; A635 LDA pl_airborne
        lda pl_airborne
        ; A638 BEQ loc_A646
        beq loc_A646
        ; A63A JSR player_update
        jsr player_update
        ; A63D JSR update_enemies
        jsr update_enemies
        ; A640 JSR scroll_camera
        jsr scroll_camera
        ; A643 JMP redraw_edge_column
        jmp redraw_edge_column
loc_A646:
        ; A646 LDA clear_timer
        lda clear_timer
        ; A649 CMPA #$01
        cmp #<($01)
        ; A64B BEQ loc_A650
        beq loc_A650
        ; A64D JMP round_clear_sequence
        jmp round_clear_sequence
loc_A650:
        ; A650 LDX #shot2_on
        ldx #<(shot2_on-80)
        stx rRX
        ldx #>(shot2_on-80)
        stx rRX+1
        ; A653 LDU #$0000
        ldx #<($0000-80)
        stx rRU
        ldx #>($0000-80)
        stx rRU+1
loc_A656:
        ; A656 STU ,X++
        ldy #81
        clc
        lda rRU
        adc #80
        sta (rRX),y
        dey
        lda rRU+1
        adc #0
        sta (rRX),y
        tax
        clc
        lda rRX
        adc #2
        sta rRX
        bcc L266_
        inc rRX+1
L266_:
        txa
        ; A658 CMPX #$3400
        ldx rRX+1
        cpx #>($3400-80)
        bne L267_
        ldx rRX
        cpx #<($3400-80)
L267_:
        ; A65B BCS loc_A656
        bcc loc_A656
        ; A65D INC <boss_intro_step
        inc boss_intro_step
        ; A65F CLRA 
        cla
        ; A660 STA pl_low_energy_done
        sta pl_low_energy_done
        ; A663 STA clear_timer
        sta clear_timer
        ; A666 STA contact_lock
        sta contact_lock
        ; A669 RTS 
        rts
boss_intro_clear_effects:
        ; A66A CLR item_target_3176
        stz item_target_3176
        ; A66D CLR popup_score_sprite
        stz popup_score_sprite
        ; A670 CLR popup_fx_sprite
        stz popup_fx_sprite
        ; A673 INC <boss_intro_step
        inc boss_intro_step
        ; A675 RTS 
        rts
boss_intro_set_delay:
        ; A676 LDA #$30
        lda #<($30)
        ; A678 STA <midstage_timer
        sta midstage_timer
        ; A67A INC <boss_intro_step
        inc boss_intro_step
        ; A67C RTS 
        rts
boss_intro_setup:
        ; A67D DEC <midstage_timer
        dec midstage_timer
        ; A67F BNE loc_A6CF
        jne loc_A6CF
        ; A681 CLR pl_damage
        stz pl_damage
        ; A684 JSR draw_hud_column
        jsr draw_hud_column
        ; A687 LDA #$15
        lda #<($15)
        ; A689 STA <enemies_left
        sta enemies_left
        ; A68B JSR compact_enemy_slots
        jsr compact_enemy_slots
        ; A68E JSR init_boss
        jsr init_boss
        ; A691 LDA #$03
        lda #<($03)
        ; A693 STA spawn_pending
        sta spawn_pending
        ; A696 JSR draw_enemies_left
        jsr draw_enemies_left
        ; A699 INC assign_all_slots
        inc assign_all_slots
        ; A69C JSR assign_enemy_attr2
        jsr assign_enemy_attr2
        ; A69F JSR assign_enemy_types
        jsr assign_enemy_types
        ; A6A2 CLR assign_all_slots
        stz assign_all_slots
        ; A6A5 INC <stage_phase
        inc stage_phase
        ; A6A7 CLR <boss_intro_step
        stz boss_intro_step
        ; A6A9 JSR play_stage_music
        jsr play_stage_music
        ; A6AC LDD #$0F07
        ldx #<($0F07)
        stx rB
        lda #>($0F07)
        ; A6AF STA pl_body_code
        sta pl_body_code
        ; A6B2 STB pl_upper_code
        ldx rB
        stx pl_upper_code
        ; A6B5 CLRA 
        cla
        ; A6B6 STA pl_item_timer
        sta pl_item_timer
        ; A6B9 STA item_phase
        sta item_phase
        ; A6BC STA pl_facing
        sta pl_facing
        ; A6BF LDX #pl_limb_on
        ldx #<(pl_limb_on-80)
        stx rRX
        ldx #>(pl_limb_on-80)
        stx rRX+1
        ; A6C2 LDU #$0000
        ldx #<($0000-80)
        stx rRU
        ldx #>($0000-80)
        stx rRU+1
loc_A6C5:
        ; A6C5 STU ,X++
        ldy #81
        clc
        lda rRU
        adc #80
        sta (rRX),y
        dey
        lda rRU+1
        adc #0
        sta (rRX),y
        tax
        clc
        lda rRX
        adc #2
        sta rRX
        bcc L268_
        inc rRX+1
L268_:
        txa
        ; A6C7 CMPX #$31A0
        ldx rRX+1
        cpx #>($31A0-80)
        bne L269_
        ldx rRX
        cpx #<($31A0-80)
L269_:
        ; A6CA BCS loc_A6C5
        bcc loc_A6C5
        ; A6CC JSR set_stage_timer
        jsr set_stage_timer
loc_A6CF:
        ; A6CF RTS 
        rts
