; boss_intro - banks 1-5 at $4000-$DFFF, starts at $581D
        .segment "GAME"

; ---- run_boss_intro: first wave cleared -> bonus count, then the boss enters (index boss_intro_step)
run_boss_intro:
        ldx  #<(boss_intro_table-80)         ; 581D A2 87                A620 LDU #boss_intro_table
        stx  rRU                             ; 581F 86 05
        ldx  #>(boss_intro_table-80)         ; 5821 A2 DA
        stx  rRU+1                           ; 5823 86 06
        lda  boss_intro_step                 ; 5825 AD C9 2A             A623 LDA <boss_intro_step
        asl  a                               ; 5828 0A                   A625 LSLA
        clc                                  ; 5829 18                   A626 JMP [A,U]
        adc  #80                             ; 582A 69 50
        tay                                  ; 582C A8
        lda  (rRU),y                         ; 582D B1 05
        sta  rJ+1                            ; 582F 85 0C
        iny                                  ; 5831 C8
        lda  (rRU),y                         ; 5832 B1 05
        sta  rJ                              ; 5834 85 0B
        jmp  (rJ+$2000)                      ; 5836 6C 0B 20
boss_intro_start:
        inc  boss_intro_step                 ; 5839 EE C9 2A             A632 INC <boss_intro_step
        rts                                  ; 583C 60                   A634 RTS
boss_intro_bonus:
        lda  pl_airborne                     ; 583D AD 13 31             A635 LDA pl_airborne
        beq  loc_584E                        ; 5840 F0 0C                A638 BEQ loc_A646
        jsr  player_update                   ; 5842 20 BF 85             A63A JSR player_update
        jsr  update_enemies                  ; 5845 20 D1 5E             A63D JSR update_enemies
        jsr  scroll_camera                   ; 5848 20 DE 77             A640 JSR scroll_camera
        jmp  redraw_edge_column              ; 584B 4C 1F E8             A643 JMP redraw_edge_column
loc_584E:
        lda  clear_timer                     ; 584E AD 31 30             A646 LDA clear_timer   ; bonus sequence runs until clear_timer has counted down to 1
        cmp  #$01                            ; 5851 C9 01                A649 CMPA #$01
        beq  loc_5858                        ; 5853 F0 03                A64B BEQ loc_A650
        jmp  round_clear_sequence            ; 5855 4C 55 8E             A64D JMP round_clear_sequence
loc_5858:
        ldx  #<(shot2_on-80)                 ; 5858 A2 30                A650 LDX #shot2_on
        stx  rRX                             ; 585A 86 01
        ldx  #>(shot2_on-80)                 ; 585C A2 31
        stx  rRX+1                           ; 585E 86 02
        ldx  #<($0000-80)                    ; 5860 A2 B0                A653 LDU #$0000
        stx  rRU                             ; 5862 86 05
        ldx  #>($0000-80)                    ; 5864 A2 FF
        stx  rRU+1                           ; 5866 86 06
loc_5868:
        ldy  #81                             ; 5868 A0 51                A656 STU ,X++   ; clear records $3180-$33FF
        clc                                  ; 586A 18
        lda  rRU                             ; 586B A5 05
        adc  #80                             ; 586D 69 50
        sta  (rRX),y                         ; 586F 91 01
        dey                                  ; 5871 88
        lda  rRU+1                           ; 5872 A5 06
        adc  #0                              ; 5874 69 00
        sta  (rRX),y                         ; 5876 91 01
        tax                                  ; 5878 AA
        clc                                  ; 5879 18
        lda  rRX                             ; 587A A5 01
        adc  #2                              ; 587C 69 02
        sta  rRX                             ; 587E 85 01
        bcc  loc_5884                        ; 5880 90 02
        inc  rRX+1                           ; 5882 E6 02
loc_5884:
        txa                                  ; 5884 8A
        ldx  rRX+1                           ; 5885 A6 02                A658 CMPX #$3400
        cpx  #>($3400-80)                    ; 5887 E0 33
        bne  loc_588F                        ; 5889 D0 04
        ldx  rRX                             ; 588B A6 01
        cpx  #<($3400-80)                    ; 588D E0 B0
loc_588F:
        bcc  loc_5868                        ; 588F 90 D7                A65B BCS loc_A656
        inc  boss_intro_step                 ; 5891 EE C9 2A             A65D INC <boss_intro_step
        cla                                  ; 5894 62                   A65F CLRA
        sta  pl_low_energy_done              ; 5895 8D 03 31             A660 STA pl_low_energy_done
        sta  clear_timer                     ; 5898 8D 31 30             A663 STA clear_timer
        sta  contact_lock                    ; 589B 8D 32 30             A666 STA contact_lock
        rts                                  ; 589E 60                   A669 RTS
boss_intro_clear_effects:
        stz  item_target_3176                ; 589F 9C 76 31             A66A CLR item_target_3176
        stz  popup_score_sprite              ; 58A2 9C C0 33             A66D CLR popup_score_sprite
        stz  popup_fx_sprite                 ; 58A5 9C E0 33             A670 CLR popup_fx_sprite
        inc  boss_intro_step                 ; 58A8 EE C9 2A             A673 INC <boss_intro_step
        rts                                  ; 58AB 60                   A675 RTS
boss_intro_set_delay:
        lda  #$30                            ; 58AC A9 30                A676 LDA #$30
        sta  midstage_timer                  ; 58AE 8D C8 2A             A678 STA <midstage_timer
        inc  boss_intro_step                 ; 58B1 EE C9 2A             A67A INC <boss_intro_step
        rts                                  ; 58B4 60                   A67C RTS
boss_intro_setup:
        dec  midstage_timer                  ; 58B5 CE C8 2A             A67D DEC <midstage_timer
        beq  loc_58BD                        ; 58B8 F0 03                A67F BNE loc_A6CF
        jmp  loc_593F                        ; 58BA 4C 3F 59
loc_58BD:
        stz  pl_damage                       ; 58BD 9C 01 31             A681 CLR pl_damage
        jsr  draw_hud_column                 ; 58C0 20 28 B9             A684 JSR draw_hud_column
        lda  #$15                            ; 58C3 A9 15                A687 LDA #$15   ; $15 enemies accompany the boss
        sta  enemies_left                    ; 58C5 8D 87 2A             A689 STA <enemies_left
        jsr  compact_enemy_slots             ; 58C8 20 40 44             A68B JSR compact_enemy_slots
        jsr  init_boss                       ; 58CB 20 E1 44             A68E JSR init_boss
        lda  #$03                            ; 58CE A9 03                A691 LDA #$03
        sta  spawn_pending                   ; 58D0 8D 66 30             A693 STA spawn_pending
        jsr  draw_enemies_left               ; 58D3 20 69 5E             A696 JSR draw_enemies_left
        inc  assign_all_slots                ; 58D6 EE 3F 30             A699 INC assign_all_slots
        jsr  assign_enemy_attr2              ; 58D9 20 DB 83             A69C JSR assign_enemy_attr2
        jsr  assign_enemy_types              ; 58DC 20 59 83             A69F JSR assign_enemy_types
        stz  assign_all_slots                ; 58DF 9C 3F 30             A6A2 CLR assign_all_slots
        inc  stage_phase                     ; 58E2 EE 9A 2A             A6A5 INC <stage_phase   ; boss phase: the next time enemies_left reaches 0 the round can end
        stz  boss_intro_step                 ; 58E5 9C C9 2A             A6A7 CLR <boss_intro_step
        jsr  play_stage_music                ; 58E8 20 76 76             A6A9 JSR play_stage_music
        ldx  #<($0F07)                       ; 58EB A2 07                A6AC LDD #$0F07
        stx  rB                              ; 58ED 86 00
        lda  #>($0F07)                       ; 58EF A9 0F
        sta  pl_body_code                    ; 58F1 8D 08 31             A6AF STA pl_body_code
        ldx  rB                              ; 58F4 A6 00                A6B2 STB pl_upper_code
        stx  pl_upper_code                   ; 58F6 8E 28 31
        cla                                  ; 58F9 62                   A6B5 CLRA
        sta  pl_item_timer                   ; 58FA 8D 02 31             A6B6 STA pl_item_timer
        sta  item_phase                      ; 58FD 8D 0F 31             A6B9 STA item_phase
        sta  pl_facing                       ; 5900 8D 0D 31             A6BC STA pl_facing
        ldx  #<(pl_limb_on-80)               ; 5903 A2 F0                A6BF LDX #pl_limb_on
        stx  rRX                             ; 5905 86 01
        ldx  #>(pl_limb_on-80)               ; 5907 A2 30
        stx  rRX+1                           ; 5909 86 02
        ldx  #<($0000-80)                    ; 590B A2 B0                A6C2 LDU #$0000
        stx  rRU                             ; 590D 86 05
        ldx  #>($0000-80)                    ; 590F A2 FF
        stx  rRU+1                           ; 5911 86 06
loc_5913:
        ldy  #81                             ; 5913 A0 51                A6C5 STU ,X++
        clc                                  ; 5915 18
        lda  rRU                             ; 5916 A5 05
        adc  #80                             ; 5918 69 50
        sta  (rRX),y                         ; 591A 91 01
        dey                                  ; 591C 88
        lda  rRU+1                           ; 591D A5 06
        adc  #0                              ; 591F 69 00
        sta  (rRX),y                         ; 5921 91 01
        tax                                  ; 5923 AA
        clc                                  ; 5924 18
        lda  rRX                             ; 5925 A5 01
        adc  #2                              ; 5927 69 02
        sta  rRX                             ; 5929 85 01
        bcc  loc_592F                        ; 592B 90 02
        inc  rRX+1                           ; 592D E6 02
loc_592F:
        txa                                  ; 592F 8A
        ldx  rRX+1                           ; 5930 A6 02                A6C7 CMPX #$31A0
        cpx  #>($31A0-80)                    ; 5932 E0 31
        bne  loc_593A                        ; 5934 D0 04
        ldx  rRX                             ; 5936 A6 01
        cpx  #<($31A0-80)                    ; 5938 E0 50
loc_593A:
        bcc  loc_5913                        ; 593A 90 D7                A6CA BCS loc_A6C5
        jsr  set_stage_timer                 ; 593C 20 0B BD             A6CC JSR set_stage_timer
loc_593F:
        rts                                  ; 593F 60                   A6CF RTS
