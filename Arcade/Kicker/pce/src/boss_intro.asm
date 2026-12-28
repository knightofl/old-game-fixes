; boss_intro - banks 1-5 at $4000-$DFFF, starts at $5815
        .segment "GAME"

; ---- run_boss_intro: first wave cleared -> bonus count, then the boss enters (index boss_intro_step)
run_boss_intro:
        ldx  #<(boss_intro_table-80)         ; 5815 A2 82                A620 LDU #boss_intro_table
        stx  rRU                             ; 5817 86 05
        ldx  #>(boss_intro_table-80)         ; 5819 A2 DA
        stx  rRU+1                           ; 581B 86 06
        lda  boss_intro_step                 ; 581D AD C9 2A             A623 LDA <boss_intro_step
        asl  a                               ; 5820 0A                   A625 LSLA
        clc                                  ; 5821 18                   A626 JMP [A,U]
        adc  #80                             ; 5822 69 50
        tay                                  ; 5824 A8
        lda  (rRU),y                         ; 5825 B1 05
        sta  rJ+1                            ; 5827 85 0C
        iny                                  ; 5829 C8
        lda  (rRU),y                         ; 582A B1 05
        sta  rJ                              ; 582C 85 0B
        jmp  (rJ+$2000)                      ; 582E 6C 0B 20
boss_intro_start:
        inc  boss_intro_step                 ; 5831 EE C9 2A             A632 INC <boss_intro_step
        rts                                  ; 5834 60                   A634 RTS
boss_intro_bonus:
        lda  pl_airborne                     ; 5835 AD 13 31             A635 LDA pl_airborne
        beq  loc_5846                        ; 5838 F0 0C                A638 BEQ loc_A646
        jsr  player_update                   ; 583A 20 B7 85             A63A JSR player_update
        jsr  update_enemies                  ; 583D 20 C9 5E             A63D JSR update_enemies
        jsr  scroll_camera                   ; 5840 20 D6 77             A640 JSR scroll_camera
        jmp  redraw_edge_column              ; 5843 4C 1F E8             A643 JMP redraw_edge_column
loc_5846:
        lda  clear_timer                     ; 5846 AD 31 30             A646 LDA clear_timer   ; bonus sequence runs until clear_timer has counted down to 1
        cmp  #$01                            ; 5849 C9 01                A649 CMPA #$01
        beq  loc_5850                        ; 584B F0 03                A64B BEQ loc_A650
        jmp  round_clear_sequence            ; 584D 4C 4C 8E             A64D JMP round_clear_sequence
loc_5850:
        ldx  #<(shot2_on-80)                 ; 5850 A2 30                A650 LDX #shot2_on
        stx  rRX                             ; 5852 86 01
        ldx  #>(shot2_on-80)                 ; 5854 A2 31
        stx  rRX+1                           ; 5856 86 02
        ldx  #<($0000-80)                    ; 5858 A2 B0                A653 LDU #$0000
        stx  rRU                             ; 585A 86 05
        ldx  #>($0000-80)                    ; 585C A2 FF
        stx  rRU+1                           ; 585E 86 06
loc_5860:
        ldy  #81                             ; 5860 A0 51                A656 STU ,X++   ; clear records $3180-$33FF
        clc                                  ; 5862 18
        lda  rRU                             ; 5863 A5 05
        adc  #80                             ; 5865 69 50
        sta  (rRX),y                         ; 5867 91 01
        dey                                  ; 5869 88
        lda  rRU+1                           ; 586A A5 06
        adc  #0                              ; 586C 69 00
        sta  (rRX),y                         ; 586E 91 01
        tax                                  ; 5870 AA
        clc                                  ; 5871 18
        lda  rRX                             ; 5872 A5 01
        adc  #2                              ; 5874 69 02
        sta  rRX                             ; 5876 85 01
        bcc  loc_587C                        ; 5878 90 02
        inc  rRX+1                           ; 587A E6 02
loc_587C:
        txa                                  ; 587C 8A
        ldx  rRX+1                           ; 587D A6 02                A658 CMPX #$3400
        cpx  #>($3400-80)                    ; 587F E0 33
        bne  loc_5887                        ; 5881 D0 04
        ldx  rRX                             ; 5883 A6 01
        cpx  #<($3400-80)                    ; 5885 E0 B0
loc_5887:
        bcc  loc_5860                        ; 5887 90 D7                A65B BCS loc_A656
        inc  boss_intro_step                 ; 5889 EE C9 2A             A65D INC <boss_intro_step
        cla                                  ; 588C 62                   A65F CLRA
        sta  pl_low_energy_done              ; 588D 8D 03 31             A660 STA pl_low_energy_done
        sta  clear_timer                     ; 5890 8D 31 30             A663 STA clear_timer
        sta  contact_lock                    ; 5893 8D 32 30             A666 STA contact_lock
        rts                                  ; 5896 60                   A669 RTS
boss_intro_clear_effects:
        stz  item_target_3176                ; 5897 9C 76 31             A66A CLR item_target_3176
        stz  popup_score_sprite              ; 589A 9C C0 33             A66D CLR popup_score_sprite
        stz  popup_fx_sprite                 ; 589D 9C E0 33             A670 CLR popup_fx_sprite
        inc  boss_intro_step                 ; 58A0 EE C9 2A             A673 INC <boss_intro_step
        rts                                  ; 58A3 60                   A675 RTS
boss_intro_set_delay:
        lda  #$30                            ; 58A4 A9 30                A676 LDA #$30
        sta  midstage_timer                  ; 58A6 8D C8 2A             A678 STA <midstage_timer
        inc  boss_intro_step                 ; 58A9 EE C9 2A             A67A INC <boss_intro_step
        rts                                  ; 58AC 60                   A67C RTS
boss_intro_setup:
        dec  midstage_timer                  ; 58AD CE C8 2A             A67D DEC <midstage_timer
        beq  loc_58B5                        ; 58B0 F0 03                A67F BNE loc_A6CF
        jmp  loc_5937                        ; 58B2 4C 37 59
loc_58B5:
        stz  pl_damage                       ; 58B5 9C 01 31             A681 CLR pl_damage
        jsr  draw_hud_column                 ; 58B8 20 1F B9             A684 JSR draw_hud_column
        lda  #$15                            ; 58BB A9 15                A687 LDA #$15   ; $15 enemies accompany the boss
        sta  enemies_left                    ; 58BD 8D 87 2A             A689 STA <enemies_left
        jsr  compact_enemy_slots             ; 58C0 20 40 44             A68B JSR compact_enemy_slots
        jsr  init_boss                       ; 58C3 20 E1 44             A68E JSR init_boss
        lda  #$03                            ; 58C6 A9 03                A691 LDA #$03
        sta  spawn_pending                   ; 58C8 8D 66 30             A693 STA spawn_pending
        jsr  draw_enemies_left               ; 58CB 20 61 5E             A696 JSR draw_enemies_left
        inc  assign_all_slots                ; 58CE EE 3F 30             A699 INC assign_all_slots
        jsr  assign_enemy_attr2              ; 58D1 20 D3 83             A69C JSR assign_enemy_attr2
        jsr  assign_enemy_types              ; 58D4 20 51 83             A69F JSR assign_enemy_types
        stz  assign_all_slots                ; 58D7 9C 3F 30             A6A2 CLR assign_all_slots
        inc  stage_phase                     ; 58DA EE 9A 2A             A6A5 INC <stage_phase   ; boss phase: the next time enemies_left reaches 0 the round can end
        stz  boss_intro_step                 ; 58DD 9C C9 2A             A6A7 CLR <boss_intro_step
        jsr  play_stage_music                ; 58E0 20 6E 76             A6A9 JSR play_stage_music
        ldx  #<($0F07)                       ; 58E3 A2 07                A6AC LDD #$0F07
        stx  rB                              ; 58E5 86 00
        lda  #>($0F07)                       ; 58E7 A9 0F
        sta  pl_body_code                    ; 58E9 8D 08 31             A6AF STA pl_body_code
        ldx  rB                              ; 58EC A6 00                A6B2 STB pl_upper_code
        stx  pl_upper_code                   ; 58EE 8E 28 31
        cla                                  ; 58F1 62                   A6B5 CLRA
        sta  pl_item_timer                   ; 58F2 8D 02 31             A6B6 STA pl_item_timer
        sta  item_phase                      ; 58F5 8D 0F 31             A6B9 STA item_phase
        sta  pl_facing                       ; 58F8 8D 0D 31             A6BC STA pl_facing
        ldx  #<(pl_limb_on-80)               ; 58FB A2 F0                A6BF LDX #pl_limb_on
        stx  rRX                             ; 58FD 86 01
        ldx  #>(pl_limb_on-80)               ; 58FF A2 30
        stx  rRX+1                           ; 5901 86 02
        ldx  #<($0000-80)                    ; 5903 A2 B0                A6C2 LDU #$0000
        stx  rRU                             ; 5905 86 05
        ldx  #>($0000-80)                    ; 5907 A2 FF
        stx  rRU+1                           ; 5909 86 06
loc_590B:
        ldy  #81                             ; 590B A0 51                A6C5 STU ,X++
        clc                                  ; 590D 18
        lda  rRU                             ; 590E A5 05
        adc  #80                             ; 5910 69 50
        sta  (rRX),y                         ; 5912 91 01
        dey                                  ; 5914 88
        lda  rRU+1                           ; 5915 A5 06
        adc  #0                              ; 5917 69 00
        sta  (rRX),y                         ; 5919 91 01
        tax                                  ; 591B AA
        clc                                  ; 591C 18
        lda  rRX                             ; 591D A5 01
        adc  #2                              ; 591F 69 02
        sta  rRX                             ; 5921 85 01
        bcc  loc_5927                        ; 5923 90 02
        inc  rRX+1                           ; 5925 E6 02
loc_5927:
        txa                                  ; 5927 8A
        ldx  rRX+1                           ; 5928 A6 02                A6C7 CMPX #$31A0
        cpx  #>($31A0-80)                    ; 592A E0 31
        bne  loc_5932                        ; 592C D0 04
        ldx  rRX                             ; 592E A6 01
        cpx  #<($31A0-80)                    ; 5930 E0 50
loc_5932:
        bcc  loc_590B                        ; 5932 90 D7                A6CA BCS loc_A6C5
        jsr  set_stage_timer                 ; 5934 20 02 BD             A6CC JSR set_stage_timer
loc_5937:
        rts                                  ; 5937 60                   A6CF RTS
