; enemies - banks 1-5 at $4000-$DFFF, starts at $5EC9
        .segment "GAME"

; ---- update_enemies: contacts, hazards, boss attack, then each actor slot
; Slot = two $20-byte sprites; offsets from slot base (X = base+$10):
; +0 active, +1 state, +3 boss sub-state, +4/5 x, +6/7 height, +8 code, +9 colour,
; +D facing/direction (0 right, 1 down-hop, 2 left, 3 high jump), +E x speed, +10 y speed,
; +12 AI route, +13 attack style (boss: $0A+stage), +14 type, +15 floor height,
; +16/17 walk target (x, level), +18 hit flags, +19 spin frame / target x, +1A timer,
; +1C saved state. +$20.. is the second sprite; +$38 is a second hit-flag byte.
; States: 0 walk, 1 jump, 2 fall, 3 attack in air, 4/5 knocked out, 6 slide, 7 emerging,
; $10-$13 short timed poses.
update_enemies:
        jsr  check_enemy_player_hits         ; 5EC9 20 02 71             90AF JSR check_enemy_player_hits
        jsr  update_hazards                  ; 5ECC 20 21 61             90B2 JSR update_hazards
        lda  boss_round                      ; 5ECF AD 98 2A             90B5 LDA <boss_round
        cmp  #$01                            ; 5ED2 C9 01                90B7 CMPA #$01   ; boss fight only: test boss attack against the player
        bne  loc_5ED9                        ; 5ED4 D0 03                90B9 BNE loc_90BE
        jsr  check_boss_attack_hit           ; 5ED6 20 DF 72             90BB JSR check_boss_attack_hit
loc_5ED9:
        ldx  #<(enemy_ix-80)                 ; 5ED9 A2 60                90BE LDX #enemy_ix
        stx  rRX                             ; 5EDB 86 01
        ldx  #>(enemy_ix-80)                 ; 5EDD A2 31
        stx  rRX+1                           ; 5EDF 86 02
        ldx  #$04                            ; 5EE1 A2 04                90C1 LDB #$04
        stx  rB                              ; 5EE3 86 00
        lda  boss_round                      ; 5EE5 AD 98 2A             90C3 LDA <boss_round
        bne  enemy_update_loop               ; 5EE8 D0 04                90C5 BNE enemy_update_loop
        ldx  #$05                            ; 5EEA A2 05                90C7 LDB #$05   ; 5 slots normally, 4 in a boss fight (the 4th is the boss body)
        stx  rB                              ; 5EEC 86 00
enemy_update_loop:
        ldy  #64                             ; 5EEE A0 40                90C9 LDA <<-$10,X
        lda  (rRX),y                         ; 5EF0 B1 01
        beq  enemy_update_next               ; 5EF2 F0 52                90CB BEQ enemy_update_next
        ldy  #65                             ; 5EF4 A0 41                90CD LDA <<-$0F,X
        lda  (rRX),y                         ; 5EF6 B1 01
        cmp  #$04                            ; 5EF8 C9 04                90CF CMPA #$04   ; state 4: knocked flying
        bne  loc_5F0B                        ; 5EFA D0 0F                90D1 BNE loc_90DC
        ldx  rB                              ; 5EFC A6 00                90D3 STB <slot_loop_count
        stx  slot_loop_count                 ; 5EFE 8E 5F 2A
        jsr  actor_knocked_out               ; 5F01 20 83 68             90D5 JSR actor_knocked_out
        ldx  slot_loop_count                 ; 5F04 AE 5F 2A             90D8 LDB <slot_loop_count
        stx  rB                              ; 5F07 86 00
        bra  enemy_update_next               ; 5F09 80 3B                90DA BRA enemy_update_next
loc_5F0B:
        cmp  #$10                            ; 5F0B C9 10                90DC CMPA #$10   ; states $10+ are timed poses
        bcs  enemy_timed_pose                ; 5F0D B0 49                90DE BCC enemy_timed_pose
        cmp  #$07                            ; 5F0F C9 07                90E0 CMPA #$07   ; states 7-$0F are not updated here
        bcs  enemy_update_next               ; 5F11 B0 33                90E2 BCC enemy_update_next
        cmp  #$05                            ; 5F13 C9 05                90E4 CMPA #$05   ; state 5: knocked in an arc
        bne  loc_5F26                        ; 5F15 D0 0F                90E6 BNE loc_90F1
        ldx  rB                              ; 5F17 A6 00                90E8 STB <slot_loop_count
        stx  slot_loop_count                 ; 5F19 8E 5F 2A
        jsr  actor_knocked_out               ; 5F1C 20 83 68             90EA JSR actor_knocked_out
        ldx  slot_loop_count                 ; 5F1F AE 5F 2A             90ED LDB <slot_loop_count
        stx  rB                              ; 5F22 86 00
        bra  enemy_update_next               ; 5F24 80 20                90EF BRA enemy_update_next
loc_5F26:
        cmp  #$06                            ; 5F26 C9 06                90F1 CMPA #$06   ; state 6
        bne  loc_5F39                        ; 5F28 D0 0F                90F3 BNE loc_90FE
        ldx  rB                              ; 5F2A A6 00                90F5 STB <slot_loop_count
        stx  slot_loop_count                 ; 5F2C 8E 5F 2A
        jsr  actor_slide                     ; 5F2F 20 86 6B             90F7 JSR actor_slide
        ldx  slot_loop_count                 ; 5F32 AE 5F 2A             90FA LDB <slot_loop_count
        stx  rB                              ; 5F35 86 00
        bra  enemy_update_next               ; 5F37 80 0D                90FC BRA enemy_update_next
loc_5F39:
        ldx  rB                              ; 5F39 A6 00                90FE STB <slot_loop_count
        stx  slot_loop_count                 ; 5F3B 8E 5F 2A
        jsr  update_actor                    ; 5F3E 20 4F 60             9100 JSR update_actor
        ldx  slot_loop_count                 ; 5F41 AE 5F 2A             9103 LDB <slot_loop_count
        stx  rB                              ; 5F44 86 00
enemy_update_next:
        tax                                  ; 5F46 AA                   9105 LEAX <$40,X
        clc                                  ; 5F47 18
        lda  rRX                             ; 5F48 A5 01
        adc  #64                             ; 5F4A 69 40
        sta  rRX                             ; 5F4C 85 01
        bcc  loc_5F52                        ; 5F4E 90 02
        inc  rRX+1                           ; 5F50 E6 02
loc_5F52:
        txa                                  ; 5F52 8A
        dec  rB                              ; 5F53 C6 00                9108 DECB
        bne  enemy_update_loop               ; 5F55 D0 97                9109 LBNE enemy_update_loop
loc_5F57:
        rts                                  ; 5F57 60                   910D RTS
enemy_timed_pose:
        ldx  rB                              ; 5F58 A6 00                910E PSHS B
        phx                                  ; 5F5A DA
        ldy  #88                             ; 5F5B A0 58                9110 LDA <<8,X
        lda  (rRX),y                         ; 5F5D B1 01
        and  #$C0                            ; 5F5F 29 C0                9112 ANDA #$C0
        bne  loc_5F6C                        ; 5F61 D0 09                9114 BNE loc_911A   ; a hit ends the pose immediately
        ldy  #90                             ; 5F63 A0 5A                9116 DEC <<$0A,X
        lda  (rRX),y                         ; 5F65 B1 01
        dec  a                               ; 5F67 3A
        sta  (rRX),y                         ; 5F68 91 01
        bne  loc_5F94                        ; 5F6A D0 28                9118 BNE loc_9128
loc_5F6C:
        ldy  #65                             ; 5F6C A0 41                911A LDA <<-$0F,X
        lda  (rRX),y                         ; 5F6E B1 01
        sec                                  ; 5F70 38                   911C SUBA #$10
        sbc  #$10                            ; 5F71 E9 10
        asl  a                               ; 5F73 0A                   911E LSLA
        ldx  #<(enemy_attack_state_tbl-80)   ; 5F74 A2 C1                911F LDU #enemy_attack_state_tbl   ; table of pose-end handlers for states $10-$13
        stx  rRU                             ; 5F76 86 05
        ldx  #>(enemy_attack_state_tbl-80)   ; 5F78 A2 D3
        stx  rRU+1                           ; 5F7A 86 06
        clc                                  ; 5F7C 18                   9122 JSR [A,U]
        adc  #80                             ; 5F7D 69 50
        tay                                  ; 5F7F A8
        lda  (rRU),y                         ; 5F80 B1 05
        sta  rJ+1                            ; 5F82 85 0C
        iny                                  ; 5F84 C8
        lda  (rRU),y                         ; 5F85 B1 05
        sta  rJ                              ; 5F87 85 0B
        jsr  rcall_J                         ; 5F89 20 98 E2
        ldy  #92                             ; 5F8C A0 5C                9124 LDA <<$0C,X   ; restore the saved state
        lda  (rRX),y                         ; 5F8E B1 01
        ldy  #65                             ; 5F90 A0 41                9126 STA <<-$0F,X
        sta  (rRX),y                         ; 5F92 91 01
loc_5F94:
        ldy  #65                             ; 5F94 A0 41                9128 LDA <<-$0F,X
        lda  (rRX),y                         ; 5F96 B1 01
        cmp  #$10                            ; 5F98 C9 10                912A CMPA #$10   ; only state $10 animates while waiting
        bne  loc_5FAC                        ; 5F9A D0 10                912C BNE loc_913C
        ldy  #84                             ; 5F9C A0 54                912E LDA <<4,X
        lda  (rRX),y                         ; 5F9E B1 01
        cmp  #$0A                            ; 5FA0 C9 0A                9130 CMPA #$0A   ; types $0A+ are bosses (4-sprite animation)
        bcs  loc_5FA9                        ; 5FA2 B0 05                9132 BCC loc_9139
        jsr  step_anim_2sprite               ; 5FA4 20 0C FB             9134 JSR step_anim_2sprite
        bra  loc_5FAC                        ; 5FA7 80 03                9137 BRA loc_913C
loc_5FA9:
        jsr  step_anim_4sprite               ; 5FA9 20 D5 FB             9139 JSR step_anim_4sprite
loc_5FAC:
        plx                                  ; 5FAC FA                   913C PULS B
        stx  rB                              ; 5FAD 86 00
        bra  enemy_update_next               ; 5FAF 80 95                913E BRA enemy_update_next

; ---- state $10 end: activate the linked object (pointer at +$36) if on screen
pose_end_launch_object:
        ldy  #119                            ; 5FB1 A0 77                9140 LDU <$26,X
        lda  (rRX),y                         ; 5FB3 B1 01
        sec                                  ; 5FB5 38
        sbc  #80                             ; 5FB6 E9 50
        sta  rRU                             ; 5FB8 85 05
        dey                                  ; 5FBA 88
        lda  (rRX),y                         ; 5FBB B1 01
        sbc  #0                              ; 5FBD E9 00
        sta  rRU+1                           ; 5FBF 85 06
        ldy  #86                             ; 5FC1 A0 56                9143 LDA <<6,U
        lda  (rRU),y                         ; 5FC3 B1 05
        beq  pose_end_turn                   ; 5FC5 F0 1D                9145 BEQ pose_end_turn
        ldy  #86                             ; 5FC7 A0 56                9147 CLR <<6,U
        cla                                  ; 5FC9 62
        sta  (rRU),y                         ; 5FCA 91 05
        ldy  #68                             ; 5FCC A0 44                9149 LDA <<-$0C,U
        lda  (rRU),y                         ; 5FCE B1 05
        clc                                  ; 5FD0 18                   914B ADDA #$10
        adc  #$10                            ; 5FD1 69 10
        cmp  #$20                            ; 5FD3 C9 20                914D CMPA #$20
        bcc  pose_end_turn                   ; 5FD5 90 0D                914F BCS pose_end_turn
        ldy  #64                             ; 5FD7 A0 40                9151 INC <<-$10,U
        lda  (rRU),y                         ; 5FD9 B1 05
        inc  a                               ; 5FDB 1A
        sta  (rRU),y                         ; 5FDC 91 05
        jsr  set_anim_from_state             ; 5FDE 20 A7 FA             9153 JSR set_anim_from_state
        jsr  snd_sfx_16                      ; 5FE1 20 45 F9             9156 JSR snd_sfx_16

; ---- state $11 end: turn pause before a jump, nothing to do
pose_end_turn:
        rts                                  ; 5FE4 60                   9159 RTS

; ---- state $12 end: jump-kick wind-up done; set kick pose (type 7 has its own)
pose_end_jump_kick:
        lda  #$01                            ; 5FE5 A9 01                915A LDA #$01
        ldy  #84                             ; 5FE7 A0 54                915C LDB <<4,X
        tax                                  ; 5FE9 AA
        lda  (rRX),y                         ; 5FEA B1 01
        sta  rB                              ; 5FEC 85 00
        sax                                  ; 5FEE 22
        ldx  rB                              ; 5FEF A6 00                915E CMPB #$07
        cpx  #$07                            ; 5FF1 E0 07
        bne  loc_5FF7                        ; 5FF3 D0 02                9160 BNE loc_9164
        lda  #$03                            ; 5FF5 A9 03                9162 LDA #$03
loc_5FF7:
        ldy  #77                             ; 5FF7 A0 4D                9164 LDB <<-3,X
        tax                                  ; 5FF9 AA
        lda  (rRX),y                         ; 5FFA B1 01
        sta  rB                              ; 5FFC 85 00
        sax                                  ; 5FFE 22
        jsr  set_anim                        ; 5FFF 20 B1 FA             9166 JSR set_anim
        jsr  move_attack_pose                ; 6002 20 25 70             9169 JSR move_attack_pose
        rts                                  ; 6005 60                   916C RTS

; ---- state $13 end: flying-kick wind-up done; kick pose and lift off the floor
pose_end_flying_kick:
        lda  #$02                            ; 6006 A9 02                916D LDA #$02
        ldy  #84                             ; 6008 A0 54                916F LDB <<4,X
        tax                                  ; 600A AA
        lda  (rRX),y                         ; 600B B1 01
        sta  rB                              ; 600D 85 00
        sax                                  ; 600F 22
        ldx  rB                              ; 6010 A6 00                9171 CMPB #$07
        cpx  #$07                            ; 6012 E0 07
        bne  loc_6018                        ; 6014 D0 02                9173 BNE loc_9177
        lda  #$04                            ; 6016 A9 04                9175 LDA #$04
loc_6018:
        ldy  #77                             ; 6018 A0 4D                9177 LDB <<-3,X
        tax                                  ; 601A AA
        lda  (rRX),y                         ; 601B B1 01
        sta  rB                              ; 601D 85 00
        sax                                  ; 601F 22
        jsr  set_anim                        ; 6020 20 B1 FA             9179 JSR set_anim
        ldy  #70                             ; 6023 A0 46                917C LDA <<-$0A,X
        lda  (rRX),y                         ; 6025 B1 01
        ldx  difficulty                      ; 6027 AE 7C 2A             917E LDB <difficulty
        stx  rB                              ; 602A 86 00
        ldx  rB                              ; 602C A6 00                9180 CMPB #$10   ; from difficulty $10 the kick starts higher on every other frame
        cpx  #$10                            ; 602E E0 10
        bcc  loc_6044                        ; 6030 90 12                9182 BCS loc_918C
        ldx  frame_count_lo                  ; 6032 AE 20 2A             9184 LDB <frame_count_lo
        stx  rB                              ; 6035 86 00
        tax                                  ; 6037 AA                   9186 ANDB #$01
        lda  rB                              ; 6038 A5 00
        and  #$01                            ; 603A 29 01
        sta  rB                              ; 603C 85 00
        sax                                  ; 603E 22
        bne  loc_6044                        ; 603F D0 03                9188 BNE loc_918C
        clc                                  ; 6041 18                   918A ADDA #$10
        adc  #$10                            ; 6042 69 10
loc_6044:
        clc                                  ; 6044 18                   918C ADDA #$08
        adc  #$08                            ; 6045 69 08
        ldy  #70                             ; 6047 A0 46                918E STA <<-$0A,X
        sta  (rRX),y                         ; 6049 91 01
        jsr  move_attack_pose                ; 604B 20 25 70             9190 JSR move_attack_pose
        rts                                  ; 604E 60                   9193 RTS

; ---- update_actor: regular enemy, or boss body when +$13 >= $0A
update_actor:
        ldy  #83                             ; 604F A0 53                9194 LDA <<3,X
        lda  (rRX),y                         ; 6051 B1 01
        cmp  #$0A                            ; 6053 C9 0A                9196 CMPA #$0A
        bcc  update_enemy                    ; 6055 90 2F                9198 BCS update_enemy
        ldy  #129                            ; 6057 A0 81                919A LDA <$31,X   ; X+$31 here is boss_state
        lda  (rRX),y                         ; 6059 B1 01
        cmp  #$07                            ; 605B C9 07                919D CMPA #$07   ; state 7: boss hurt
        bne  loc_6062                        ; 605D D0 03                919F LBEQ boss_st_hurt
        jmp  boss_st_hurt                    ; 605F 4C 30 4D
loc_6062:
        cmp  #$08                            ; 6062 C9 08                91A3 CMPA #$08   ; state 8: boss defeated
        bne  loc_6069                        ; 6064 D0 03                91A5 LBEQ run_boss_state
        jmp  run_boss_state                  ; 6066 4C 46 49
loc_6069:
        jsr  update_boss_logic               ; 6069 20 3A 49             91A9 JSR update_boss_logic
        ldx  #<(boss_body_ix-80)             ; 606C A2 20                91AC LDX #boss_body_ix
        stx  rRX                             ; 606E 86 01
        ldx  #>(boss_body_ix-80)             ; 6070 A2 32
        stx  rRX+1                           ; 6072 86 02
        ldy  #130                            ; 6074 A0 82                91AF LDA <$32,X   ; boss_in_range: stand and attack instead of walking
        lda  (rRX),y                         ; 6076 B1 01
        beq  loc_607D                        ; 6078 F0 03                91B2 LBNE loc_910D
        jmp  loc_5F57                        ; 607A 4C 57 5F
loc_607D:
        jsr  move_actor                      ; 607D 20 89 60             91B6 JSR move_actor
        jsr  place_boss_sprites              ; 6080 20 98 45             91B9 JSR place_boss_sprites
        jmp  step_anim_4sprite               ; 6083 4C D5 FB             91BC JMP step_anim_4sprite
update_enemy:
        jsr  step_anim_2sprite               ; 6086 20 0C FB             91BF JSR step_anim_2sprite

; ---- move_actor: AI target, then walk (state 0) or airborne handling
move_actor:
        jsr  check_target_reached            ; 6089 20 F3 6B             91C2 JSR check_target_reached
        ldy  #65                             ; 608C A0 41                91C5 LDA <<-$0F,X
        lda  (rRX),y                         ; 608E B1 01
        beq  loc_6095                        ; 6090 F0 03                91C7 LBNE actor_airborne
        jmp  actor_airborne                  ; 6092 4C 09 62
loc_6095:
        jsr  move_x_bounce                   ; 6095 20 7C 6F             91CB JSR move_x_bounce
        jsr  check_ledge                     ; 6098 20 B0 70             91CE JSR check_ledge   ; walked off a ledge: hop off with x speed +-$100
        bcc  loc_60DD                        ; 609B 90 40                91D1 BCC loc_91E6
        ldx  #<($0100-80)                    ; 609D A2 B0                91D3 LDU #$0100
        stx  rRU                             ; 609F 86 05
        ldx  #>($0100-80)                    ; 60A1 A2 00
        stx  rRU+1                           ; 60A3 86 06
        ldy  #77                             ; 60A5 A0 4D                91D6 LDA <<-3,X
        lda  (rRX),y                         ; 60A7 B1 01
        beq  loc_60B3                        ; 60A9 F0 08                91D8 BEQ loc_91DD
        ldx  #<($FF00-80)                    ; 60AB A2 B0                91DA LDU #$FF00   ; constant -$0100, not an address
        stx  rRU                             ; 60AD 86 05
        ldx  #>($FF00-80)                    ; 60AF A2 FE
        stx  rRU+1                           ; 60B1 86 06
loc_60B3:
        ldy  #79                             ; 60B3 A0 4F                91DD STU <<-2,X
        clc                                  ; 60B5 18
        lda  rRU                             ; 60B6 A5 05
        adc  #80                             ; 60B8 69 50
        sta  (rRX),y                         ; 60BA 91 01
        dey                                  ; 60BC 88
        lda  rRU+1                           ; 60BD A5 06
        adc  #0                              ; 60BF 69 00
        sta  (rRX),y                         ; 60C1 91 01
        ldx  #<($0280-80)                    ; 60C3 A2 30                91DF LDU #$0280
        stx  rRU                             ; 60C5 86 05
        ldx  #>($0280-80)                    ; 60C7 A2 02
        stx  rRU+1                           ; 60C9 86 06
        ldy  #81                             ; 60CB A0 51                91E2 STU ,X
        clc                                  ; 60CD 18
        lda  rRU                             ; 60CE A5 05
        adc  #80                             ; 60D0 69 50
        sta  (rRX),y                         ; 60D2 91 01
        dey                                  ; 60D4 88
        lda  rRU+1                           ; 60D5 A5 06
        adc  #0                              ; 60D7 69 00
        sta  (rRX),y                         ; 60D9 91 01
        bra  loc_6120                        ; 60DB 80 43                91E4 BRA loc_920E
loc_60DD:
        jsr  check_attack                    ; 60DD 20 52 63             91E6 JSR check_attack   ; may start an attack (carry set)
        bcs  loc_6120                        ; 60E0 B0 3E                91E9 BCS loc_920E
        jsr  choose_direction                ; 60E2 20 50 6C             91EB JSR choose_direction
        ldy  #77                             ; 60E5 A0 4D                91EE CMPB <<-3,X
        lda  rB                              ; 60E7 A5 00
        cmp  (rRX),y                         ; 60E9 D1 01
        beq  loc_6120                        ; 60EB F0 33                91F0 BEQ loc_920E
        ldy  #77                             ; 60ED A0 4D                91F2 STB <<-3,X
        lda  rB                              ; 60EF A5 00
        sta  (rRX),y                         ; 60F1 91 01
        jsr  set_anim_from_state             ; 60F3 20 A7 FA             91F4 JSR set_anim_from_state
        jsr  set_velocity_for_dir            ; 60F6 20 A9 6E             91F7 JSR set_velocity_for_dir
        ldy  #77                             ; 60F9 A0 4D                91FA LDB <<-3,X
        lda  (rRX),y                         ; 60FB B1 01
        sta  rB                              ; 60FD 85 00
        lda  rB                              ; 60FF A5 00                91FC BITB #$01   ; new direction is vertical: state 1 after a $10-frame pause (state $11)
        and  #$01                            ; 6101 29 01
        beq  loc_6120                        ; 6103 F0 1B                91FE BEQ loc_920E
        ldy  #65                             ; 6105 A0 41                9200 INC <<-$0F,X
        lda  (rRX),y                         ; 6107 B1 01
        inc  a                               ; 6109 1A
        sta  (rRX),y                         ; 610A 91 01
        ldy  #65                             ; 610C A0 41                9202 LDA <<-$0F,X
        lda  (rRX),y                         ; 610E B1 01
        ldy  #92                             ; 6110 A0 5C                9204 STA <<$0C,X
        sta  (rRX),y                         ; 6112 91 01
        lda  #$10                            ; 6114 A9 10                9206 LDA #$10
        ldy  #90                             ; 6116 A0 5A                9208 STA <<$0A,X
        sta  (rRX),y                         ; 6118 91 01
        lda  #$11                            ; 611A A9 11                920A LDA #$11
        ldy  #65                             ; 611C A0 41                920C STA <<-$0F,X
        sta  (rRX),y                         ; 611E 91 01
loc_6120:
        rts                                  ; 6120 60                   920E RTS

; ---- update_hazards: records $3320 and $3340. Type 8 flies a wave and, when over the
; player, releases the next record; type 9 is carried until released, then falls.
update_hazards:
        lda  boss_round                      ; 6121 AD 98 2A             920F LDA <boss_round
        bne  loc_612E                        ; 6124 D0 08                9211 BNE loc_9217
        lda  enemies_left                    ; 6126 AD 87 2A             9213 LDA <enemies_left
        bne  loc_612E                        ; 6129 D0 03                9215 BEQ loc_9265
        jmp  loc_61B1                        ; 612B 4C B1 61
loc_612E:
        ldx  #<(hazard_ix-80)                ; 612E A2 E0                9217 LDX #hazard_ix
        stx  rRX                             ; 6130 86 01
        ldx  #>(hazard_ix-80)                ; 6132 A2 32
        stx  rRX+1                           ; 6134 86 02
        ldx  #$02                            ; 6136 A2 02                921A LDB #$02
        stx  rB                              ; 6138 86 00
hazard_loop:
        ldy  #64                             ; 613A A0 40                921C LDA <<-$10,X
        lda  (rRX),y                         ; 613C B1 01
        beq  hazard_next                     ; 613E F0 60                921E BEQ hazard_next
        ldy  #68                             ; 6140 A0 44                9220 LDA <<-$0C,X
        lda  (rRX),y                         ; 6142 B1 01
        clc                                  ; 6144 18                   9222 ADDA #$08
        adc  #$08                            ; 6145 69 08
        cmp  #$10                            ; 6147 C9 10                9224 CMPA #$10   ; remove when it reaches the screen edge
        bcs  loc_6156                        ; 6149 B0 0B                9226 BCC loc_922F
        cla                                  ; 614B 62                   9228 CLRA
        ldy  #64                             ; 614C A0 40                9229 STA <<-$10,X
        sta  (rRX),y                         ; 614E 91 01
        ldy  #65                             ; 6150 A0 41                922B STA <<-$0F,X
        sta  (rRX),y                         ; 6152 91 01
        bra  hazard_next                     ; 6154 80 4A                922D BRA hazard_next
loc_6156:
        ldy  #84                             ; 6156 A0 54                922F LDA <<4,X
        lda  (rRX),y                         ; 6158 B1 01
        cmp  #$09                            ; 615A C9 09                9231 CMPA #$09
        beq  update_dropped_object           ; 615C F0 54                9233 BEQ update_dropped_object
        cmp  #$08                            ; 615E C9 08                9235 CMPA #$08
        bne  hazard_next                     ; 6160 D0 3E                9237 BNE hazard_next
        ldy  #65                             ; 6162 A0 41                9239 LDA <<-$0F,X   ; state non-zero: still carrying
        lda  (rRX),y                         ; 6164 B1 01
        beq  loc_6190                        ; 6166 F0 28                923B BEQ loc_9255
        ldy  #68                             ; 6168 A0 44                923D LDA <<-$0C,X
        lda  (rRX),y                         ; 616A B1 01
        clc                                  ; 616C 18                   923F ADDA #$18
        adc  #$18                            ; 616D 69 18
        cmp  #$30                            ; 616F C9 30                9241 CMPA #$30
        bcc  loc_6190                        ; 6171 90 1D                9243 BCS loc_9255
        lda  pl_x                            ; 6173 AD 04 31             9245 LDA pl_x   ; release when within 8 of the player's x
        ldy  #68                             ; 6176 A0 44                9248 SUBA <<-$0C,X
        sec                                  ; 6178 38
        sbc  (rRX),y                         ; 6179 F1 01
        clc                                  ; 617B 18                   924A ADDA #$08
        adc  #$08                            ; 617C 69 08
        cmp  #$10                            ; 617E C9 10                924C CMPA #$10
        beq  loc_6184                        ; 6180 F0 02                924E BHI loc_9255
        bcs  loc_6190                        ; 6182 B0 0C
loc_6184:
        ldy  #65                             ; 6184 A0 41                9250 CLR <<-$0F,X
        cla                                  ; 6186 62
        sta  (rRX),y                         ; 6187 91 01
        ldy  #97                             ; 6189 A0 61                9252 INC <$11,X   ; set the state of the other record: it starts falling
        lda  (rRX),y                         ; 618B B1 01
        inc  a                               ; 618D 1A
        sta  (rRX),y                         ; 618E 91 01
loc_6190:
        ldx  rB                              ; 6190 A6 00                9255 STB <slot_loop_count
        stx  slot_loop_count                 ; 6192 8E 5F 2A
        jsr  step_anim_1sprite               ; 6195 20 CC FC             9257 JSR step_anim_1sprite
        jsr  update_wave_flight              ; 6198 20 9D 47             925A JSR update_wave_flight
        ldx  slot_loop_count                 ; 619B AE 5F 2A             925D LDB <slot_loop_count
        stx  rB                              ; 619E 86 00
hazard_next:
        tax                                  ; 61A0 AA                   925F LEAX <$20,X
        clc                                  ; 61A1 18
        lda  rRX                             ; 61A2 A5 01
        adc  #32                             ; 61A4 69 20
        sta  rRX                             ; 61A6 85 01
        bcc  loc_61AC                        ; 61A8 90 02
        inc  rRX+1                           ; 61AA E6 02
loc_61AC:
        txa                                  ; 61AC 8A
        dec  rB                              ; 61AD C6 00                9262 DECB
        bne  hazard_loop                     ; 61AF D0 89                9263 BNE hazard_loop
loc_61B1:
        rts                                  ; 61B1 60                   9265 RTS
update_dropped_object:
        ldy  #89                             ; 61B2 A0 59                9266 LDA <<9,X
        lda  (rRX),y                         ; 61B4 B1 01
        bne  loc_6208                        ; 61B6 D0 50                9268 BNE loc_928D
        ldy  #65                             ; 61B8 A0 41                926A LDA <<-$0F,X
        lda  (rRX),y                         ; 61BA B1 01
        bne  loc_61D3                        ; 61BC D0 15                926C BNE loc_927C
        ldy  #36                             ; 61BE A0 24                926E LDA <-$2C,X   ; state 0: follow the carrier record, 12 below it
        lda  (rRX),y                         ; 61C0 B1 01
        ldy  #68                             ; 61C2 A0 44                9271 STA <<-$0C,X
        sta  (rRX),y                         ; 61C4 91 01
        ldy  #38                             ; 61C6 A0 26                9273 LDA <-$2A,X
        lda  (rRX),y                         ; 61C8 B1 01
        sec                                  ; 61CA 38                   9276 SUBA #$0C
        sbc  #$0C                            ; 61CB E9 0C
        ldy  #70                             ; 61CD A0 46                9278 STA <<-$0A,X
        sta  (rRX),y                         ; 61CF 91 01
        bra  loc_6208                        ; 61D1 80 35                927A BRA loc_928D
loc_61D3:
        jsr  step_anim_1sprite               ; 61D3 20 CC FC             927C JSR step_anim_1sprite
        ldy  #71                             ; 61D6 A0 47                927F LDD <<-$0A,X
        lda  (rRX),y                         ; 61D8 B1 01
        sta  rB                              ; 61DA 85 00
        dey                                  ; 61DC 88
        lda  (rRX),y                         ; 61DD B1 01
        ldy  #81                             ; 61DF A0 51                9281 ADDD ,X
        tax                                  ; 61E1 AA
        clc                                  ; 61E2 18
        lda  rB                              ; 61E3 A5 00
        adc  (rRX),y                         ; 61E5 71 01
        sta  rB                              ; 61E7 85 00
        txa                                  ; 61E9 8A
        dey                                  ; 61EA 88
        adc  (rRX),y                         ; 61EB 71 01
        ldy  #70                             ; 61ED A0 46                9283 STD <<-$0A,X
        sta  (rRX),y                         ; 61EF 91 01
        iny                                  ; 61F1 C8
        tax                                  ; 61F2 AA
        lda  rB                              ; 61F3 A5 00
        sta  (rRX),y                         ; 61F5 91 01
        sax                                  ; 61F7 22
        cmp  #$08                            ; 61F8 C9 08                9285 CMPA #$08   ; gone when it reaches the bottom
        beq  loc_61FE                        ; 61FA F0 02                9287 BHI loc_928D
        bcs  loc_6208                        ; 61FC B0 0A
loc_61FE:
        ldy  #64                             ; 61FE A0 40                9289 CLR <<-$10,X
        cla                                  ; 6200 62
        sta  (rRX),y                         ; 6201 91 01
        ldy  #65                             ; 6203 A0 41                928B CLR <<-$0F,X
        cla                                  ; 6205 62
        sta  (rRX),y                         ; 6206 91 01
loc_6208:
        rts                                  ; 6208 60                   928D RTS
actor_airborne:
        ldy  #65                             ; 6209 A0 41                928E LDA <<-$0F,X
        lda  (rRX),y                         ; 620B B1 01
        cmp  #$03                            ; 620D C9 03                9290 CMPA #$03   ; state 3: attack flight, by attack style
        bne  loc_6214                        ; 620F D0 03                9292 LBEQ actor_attack_air
        jmp  actor_attack_air                ; 6211 4C 1F 66
loc_6214:
        jsr  move_x_bounce                   ; 6214 20 7C 6F             9296 JSR move_x_bounce
        ldy  #71                             ; 6217 A0 47                9299 LDD <<-$0A,X
        lda  (rRX),y                         ; 6219 B1 01
        sta  rB                              ; 621B 85 00
        dey                                  ; 621D 88
        lda  (rRX),y                         ; 621E B1 01
        ldy  #81                             ; 6220 A0 51                929B ADDD ,X
        tax                                  ; 6222 AA
        clc                                  ; 6223 18
        lda  rB                              ; 6224 A5 00
        adc  (rRX),y                         ; 6226 71 01
        sta  rB                              ; 6228 85 00
        txa                                  ; 622A 8A
        dey                                  ; 622B 88
        adc  (rRX),y                         ; 622C 71 01
        ldy  #70                             ; 622E A0 46                929D STD <<-$0A,X
        sta  (rRX),y                         ; 6230 91 01
        iny                                  ; 6232 C8
        tax                                  ; 6233 AA
        lda  rB                              ; 6234 A5 00
        sta  (rRX),y                         ; 6236 91 01
        sax                                  ; 6238 22
        clc                                  ; 6239 18                   929F ADDA #$10
        adc  #$10                            ; 623A 69 10
        ldy  #102                            ; 623C A0 66                92A1 STD <$16,X
        sta  (rRX),y                         ; 623E 91 01
        iny                                  ; 6240 C8
        tax                                  ; 6241 AA
        lda  rB                              ; 6242 A5 00
        sta  (rRX),y                         ; 6244 91 01
        sax                                  ; 6246 22
        cmp  #$F8                            ; 6247 C9 F8                92A4 CMPA #$F8   ; fell out of the bottom: relaunch upward from height 0
        bcc  loc_62A0                        ; 6249 90 55                92A6 BLS loc_92D2
        beq  loc_62A0                        ; 624B F0 53
        stz  rB                              ; 624D 64 00                92A8 LDD #$0400
        lda  #>($0400)                       ; 624F A9 04
        ldy  #80                             ; 6251 A0 50                92AB STD ,X
        sta  (rRX),y                         ; 6253 91 01
        iny                                  ; 6255 C8
        lda  rB                              ; 6256 A5 00
        sta  (rRX),y                         ; 6258 91 01
        ldy  #70                             ; 625A A0 46                92AD CLR <<-$0A,X
        cla                                  ; 625C 62
        sta  (rRX),y                         ; 625D 91 01
        lda  #$10                            ; 625F A9 10                92AF LDA #$10
        ldy  #102                            ; 6261 A0 66                92B1 STA <$16,X
        sta  (rRX),y                         ; 6263 91 01
        ldy  #79                             ; 6265 A0 4F                92B4 LDD <<-2,X
        lda  (rRX),y                         ; 6267 B1 01
        sta  rB                              ; 6269 85 00
        dey                                  ; 626B 88
        lda  (rRX),y                         ; 626C B1 01
        tax                                  ; 626E AA
        ora  rB                              ; 626F 05 00
        sax                                  ; 6271 22
        bne  loc_6291                        ; 6272 D0 1D                92B6 BNE loc_92C8
        ldy  #68                             ; 6274 A0 44                92B8 LDA <<-$0C,X
        lda  (rRX),y                         ; 6276 B1 01
        cmp  #$80                            ; 6278 C9 80                92BA CMPA #$80
        beq  loc_627E                        ; 627A F0 02                92BC BHI loc_92C3
        bcs  loc_6284                        ; 627C B0 06
loc_627E:
        stz  rB                              ; 627E 64 00                92BE LDD #$0100
        lda  #>($0100)                       ; 6280 A9 01
        bra  loc_6288                        ; 6282 80 04                92C1 BRA loc_92C6
loc_6284:
        stz  rB                              ; 6284 64 00                92C3 LDD #$FF00
        lda  #>($FF00)                       ; 6286 A9 FF
loc_6288:
        ldy  #78                             ; 6288 A0 4E                92C6 STD <<-2,X
        sta  (rRX),y                         ; 628A 91 01
        iny                                  ; 628C C8
        lda  rB                              ; 628D A5 00
        sta  (rRX),y                         ; 628F 91 01
loc_6291:
        lda  #$20                            ; 6291 A9 20                92C8 LDA #$20
        ldy  #85                             ; 6293 A0 55                92CA STA <<5,X
        sta  (rRX),y                         ; 6295 91 01
        lda  #$02                            ; 6297 A9 02                92CC LDA #$02
        ldy  #65                             ; 6299 A0 41                92CE STA <<-$0F,X
        sta  (rRX),y                         ; 629B 91 01
        jmp  loc_6351                        ; 629D 4C 51 63             92D0 BRA loc_9324
loc_62A0:
        ldy  #81                             ; 62A0 A0 51                92D2 LDD ,X   ; gravity: -$30 rising, -$38 falling, terminal speed -$400
        lda  (rRX),y                         ; 62A2 B1 01
        sta  rB                              ; 62A4 85 00
        dey                                  ; 62A6 88
        lda  (rRX),y                         ; 62A7 B1 01
        ora  #0                              ; 62A9 09 00
        bmi  loc_62BA                        ; 62AB 30 0D                92D4 BMI loc_92DB
        tax                                  ; 62AD AA                   92D6 SUBD #$0030
        sec                                  ; 62AE 38
        lda  rB                              ; 62AF A5 00
        sbc  #<($0030)                       ; 62B1 E9 30
        sta  rB                              ; 62B3 85 00
        txa                                  ; 62B5 8A
        sbc  #>($0030)                       ; 62B6 E9 00
        bra  loc_62D3                        ; 62B8 80 19                92D9 BRA loc_92E7
loc_62BA:
        tax                                  ; 62BA AA                   92DB SUBD #$0038
        sec                                  ; 62BB 38
        lda  rB                              ; 62BC A5 00
        sbc  #<($0038)                       ; 62BE E9 38
        sta  rB                              ; 62C0 85 00
        txa                                  ; 62C2 8A
        sbc  #>($0038)                       ; 62C3 E9 00
        cmp  #>($FC00)                       ; 62C5 C9 FC                92DE CMPD #$FC00
        bne  loc_62CD                        ; 62C7 D0 04
        ldx  rB                              ; 62C9 A6 00
        cpx  #<($FC00)                       ; 62CB E0 00
loc_62CD:
        bcs  loc_62D3                        ; 62CD B0 04                92E2 BCC loc_92E7
        stz  rB                              ; 62CF 64 00                92E4 LDD #$FC00
        lda  #>($FC00)                       ; 62D1 A9 FC
loc_62D3:
        ldy  #80                             ; 62D3 A0 50                92E7 STD ,X
        sta  (rRX),y                         ; 62D5 91 01
        iny                                  ; 62D7 C8
        tax                                  ; 62D8 AA
        lda  rB                              ; 62D9 A5 00
        sta  (rRX),y                         ; 62DB 91 01
        sax                                  ; 62DD 22
        ora  #0                              ; 62DE 09 00
        bne  loc_62E8                        ; 62E0 D0 06
        ldx  rB                              ; 62E2 A6 00
        beq  loc_62E8                        ; 62E4 F0 02
        ldx  #1                              ; 62E6 A2 01
loc_62E8:
        beq  loc_62EC                        ; 62E8 F0 02                92E9 BEQ loc_92ED
        bpl  loc_6351                        ; 62EA 10 65                92EB BPL loc_9324
loc_62EC:
        jsr  find_floor_for_object           ; 62EC 20 7A BF             92ED JSR find_floor_for_object   ; landing test against the platform list
        bcc  loc_6351                        ; 62EF 90 60                92F0 BCC loc_9324
        ldy  #65                             ; 62F1 A0 41                92F2 LDB <<-$0F,X
        tax                                  ; 62F3 AA
        lda  (rRX),y                         ; 62F4 B1 01
        sta  rB                              ; 62F6 85 00
        sax                                  ; 62F8 22
        ldx  rB                              ; 62F9 A6 00                92F4 CMPB #$01   ; state 1 going down (direction 1) passes through its own floor
        cpx  #$01                            ; 62FB E0 01
        bne  actor_land                      ; 62FD D0 14                92F6 BNE actor_land
        ldy  #85                             ; 62FF A0 55                92F8 CMPA <<5,X
        cmp  (rRX),y                         ; 6301 D1 01
        bne  actor_land                      ; 6303 D0 0E                92FA BNE actor_land
        ldy  #77                             ; 6305 A0 4D                92FC LDB <<-3,X
        tax                                  ; 6307 AA
        lda  (rRX),y                         ; 6308 B1 01
        sta  rB                              ; 630A 85 00
        sax                                  ; 630C 22
        ldx  rB                              ; 630D A6 00                92FE CMPB #$01
        cpx  #$01                            ; 630F E0 01
        beq  loc_6351                        ; 6311 F0 3E                9300 BEQ loc_9324
actor_land:
        ldy  #70                             ; 6313 A0 46                9302 STA <<-$0A,X
        sta  (rRX),y                         ; 6315 91 01
        ldy  #85                             ; 6317 A0 55                9304 STA <<5,X
        sta  (rRX),y                         ; 6319 91 01
        clc                                  ; 631B 18                   9306 ADDA #$10
        adc  #$10                            ; 631C 69 10
        ldy  #102                            ; 631E A0 66                9308 STA <$16,X
        sta  (rRX),y                         ; 6320 91 01
        stz  rB                              ; 6322 64 00                930B LDD #$0000
        lda  #>($0000)                       ; 6324 A9 00
        ldy  #80                             ; 6326 A0 50                930E STD ,X
        sta  (rRX),y                         ; 6328 91 01
        iny                                  ; 632A C8
        tax                                  ; 632B AA
        lda  rB                              ; 632C A5 00
        sta  (rRX),y                         ; 632E 91 01
        sax                                  ; 6330 22
        ldy  #65                             ; 6331 A0 41                9310 STA <<-$0F,X
        sta  (rRX),y                         ; 6333 91 01
        ldy  #78                             ; 6335 A0 4E                9312 LDB <<-2,X
        tax                                  ; 6337 AA
        lda  (rRX),y                         ; 6338 B1 01
        sta  rB                              ; 633A 85 00
        sax                                  ; 633C 22
        bpl  loc_6341                        ; 633D 10 02                9314 BPL loc_9318
        lda  #$02                            ; 633F A9 02                9316 LDA #$02
loc_6341:
        ldy  #77                             ; 6341 A0 4D                9318 CMPA <<-3,X
        cmp  (rRX),y                         ; 6343 D1 01
        beq  loc_6351                        ; 6345 F0 0A                931A BEQ loc_9324
        ldy  #77                             ; 6347 A0 4D                931C STA <<-3,X
        sta  (rRX),y                         ; 6349 91 01
        jsr  set_anim_from_state             ; 634B 20 A7 FA             931E JSR set_anim_from_state
        jmp  set_velocity_for_dir            ; 634E 4C A9 6E             9321 JMP set_velocity_for_dir
loc_6351:
        rts                                  ; 6351 60                   9324 RTS

; ---- check_attack: none near screen edges or for bosses; dispatch on attack style +$13.
; tmp_50 = attack period from the difficulty record. Carry set = attack started.
check_attack:
        ldy  #68                             ; 6352 A0 44                9325 LDA <<-$0C,X
        lda  (rRX),y                         ; 6354 B1 01
        clc                                  ; 6356 18                   9327 ADDA #$18
        adc  #$18                            ; 6357 69 18
        cmp  #$30                            ; 6359 C9 30                9329 CMPA #$30
        bcc  attack_none                     ; 635B 90 35                932B BCS attack_none
        jsr  get_difficulty_record           ; 635D 20 12 49             932D JSR get_difficulty_record
        ldy  #83                             ; 6360 A0 53                9330 LDA <<3,U
        lda  (rRU),y                         ; 6362 B1 05
        sta  tmp_50                          ; 6364 8D 50 2A             9332 STA <tmp_50
        ldy  #84                             ; 6367 A0 54                9334 LDA <<4,X
        lda  (rRX),y                         ; 6369 B1 01
        cmp  #$0A                            ; 636B C9 0A                9336 CMPA #$0A
        bcs  attack_none                     ; 636D B0 23                9338 BCC attack_none
        ldy  #83                             ; 636F A0 53                933A LDA <<3,X
        lda  (rRX),y                         ; 6371 B1 01
        cmp  #$06                            ; 6373 C9 06                933C CMPA #$06
        beq  loc_6379                        ; 6375 F0 02                933E BHI attack_none
        bcs  attack_none                     ; 6377 B0 19
loc_6379:
        asl  a                               ; 6379 0A                   9340 LSLA
        ldx  #<(enemy_attack_check_tbl-80)   ; 637A A2 C9                9341 LDU #enemy_attack_check_tbl   ; table of attack styles 0..6
        stx  rRU                             ; 637C 86 05
        ldx  #>(enemy_attack_check_tbl-80)   ; 637E A2 D3
        stx  rRU+1                           ; 6380 86 06
        clc                                  ; 6382 18                   9344 JMP [A,U]
        adc  #80                             ; 6383 69 50
        tay                                  ; 6385 A8
        lda  (rRU),y                         ; 6386 B1 05
        sta  rJ+1                            ; 6388 85 0C
        iny                                  ; 638A C8
        lda  (rRU),y                         ; 638B B1 05
        sta  rJ                              ; 638D 85 0B
        jmp  (rJ+$2000)                      ; 638F 6C 0B 20

; ---- attack style 0: never attacks
attack_none:
        cla                                  ; 6392 62                   9346 CLRA
        clc                                  ; 6393 18
        rts                                  ; 6394 60                   9347 RTS

; ---- style 1: jump kick when the period elapses, or player level and about $50 ahead
attack_jump_kick_level:
        ldy  #93                             ; 6395 A0 5D                9348 INC <<$0D,X   ; attack counter
        lda  (rRX),y                         ; 6397 B1 01
        inc  a                               ; 6399 1A
        sta  (rRX),y                         ; 639A 91 01
        ldy  #93                             ; 639C A0 5D                934A LDB <<$0D,X
        lda  (rRX),y                         ; 639E B1 01
        sta  rB                              ; 63A0 85 00
        ldx  rB                              ; 63A2 A6 00                934C CMPB <tmp_50
        cpx  tmp_50                          ; 63A4 EC 50 2A
        beq  start_jump_kick                 ; 63A7 F0 22                934E BEQ start_jump_kick
        lda  pl_y                            ; 63A9 AD 06 31             9350 LDA pl_y
        ldy  #70                             ; 63AC A0 46                9353 CMPA <<-$0A,X
        cmp  (rRX),y                         ; 63AE D1 01
        bne  loc_642C                        ; 63B0 D0 7A                9355 BNE loc_9399
        ldy  #77                             ; 63B2 A0 4D                9357 LDA <<-3,X
        lda  (rRX),y                         ; 63B4 B1 01
        beq  loc_63BC                        ; 63B6 F0 04                9359 BEQ loc_935F
        lda  #$50                            ; 63B8 A9 50                935B LDA #$50
        bra  loc_63BE                        ; 63BA 80 02                935D BRA loc_9361
loc_63BC:
        lda  #$B0                            ; 63BC A9 B0                935F LDA #$B0
loc_63BE:
        clc                                  ; 63BE 18                   9361 ADDA pl_x
        adc  pl_x                            ; 63BF 6D 04 31
        ldy  #68                             ; 63C2 A0 44                9364 SUBA <<-$0C,X
        sec                                  ; 63C4 38
        sbc  (rRX),y                         ; 63C5 F1 01
        cmp  #$10                            ; 63C7 C9 10                9366 CMPA #$10
        bcs  loc_642C                        ; 63C9 B0 61                9368 BCC loc_9399
start_jump_kick:
        ldy  #93                             ; 63CB A0 5D                936A CLR <<$0D,X
        cla                                  ; 63CD 62
        sta  (rRX),y                         ; 63CE 91 01
        ldx  #$03                            ; 63D0 A2 03                936C LDB #$03
        stx  rB                              ; 63D2 86 00
        ldy  #65                             ; 63D4 A0 41                936E STB <<-$0F,X
        lda  rB                              ; 63D6 A5 00
        sta  (rRX),y                         ; 63D8 91 01
        ldx  #<($0380)                       ; 63DA A2 80                9370 LDD #$0380
        stx  rB                              ; 63DC 86 00
        lda  #>($0380)                       ; 63DE A9 03
        ldy  #80                             ; 63E0 A0 50                9373 STD ,X
        sta  (rRX),y                         ; 63E2 91 01
        iny                                  ; 63E4 C8
        lda  rB                              ; 63E5 A5 00
        sta  (rRX),y                         ; 63E7 91 01
        ldy  #77                             ; 63E9 A0 4D                9375 LDA <<-3,X
        lda  (rRX),y                         ; 63EB B1 01
        beq  loc_63F5                        ; 63ED F0 06                9377 BEQ loc_937E
        stz  rB                              ; 63EF 64 00                9379 LDD #$FE00
        lda  #>($FE00)                       ; 63F1 A9 FE
        bra  loc_63F9                        ; 63F3 80 04                937C BRA loc_9381
loc_63F5:
        stz  rB                              ; 63F5 64 00                937E LDD #$0200
        lda  #>($0200)                       ; 63F7 A9 02
loc_63F9:
        ldy  #78                             ; 63F9 A0 4E                9381 STD <<-2,X
        sta  (rRX),y                         ; 63FB 91 01
        iny                                  ; 63FD C8
        lda  rB                              ; 63FE A5 00
        sta  (rRX),y                         ; 6400 91 01
        ldy  #65                             ; 6402 A0 41                9383 LDA <<-$0F,X
        lda  (rRX),y                         ; 6404 B1 01
        ldy  #92                             ; 6406 A0 5C                9385 STA <<$0C,X
        sta  (rRX),y                         ; 6408 91 01
        lda  #$12                            ; 640A A9 12                9387 LDA #$12
        ldy  #65                             ; 640C A0 41                9389 STA <<-$0F,X
        sta  (rRX),y                         ; 640E 91 01
        lda  #$10                            ; 6410 A9 10                938B LDA #$10
        ldy  #90                             ; 6412 A0 5A                938D STA <<$0A,X
        sta  (rRX),y                         ; 6414 91 01
        ldx  #<($554E)                       ; 6416 A2 4E                938F LDD #$554E   ; wind-up sprite codes for both halves
        stx  rB                              ; 6418 86 00
        lda  #>($554E)                       ; 641A A9 55
        ldy  #72                             ; 641C A0 48                9392 STA <<-8,X
        sta  (rRX),y                         ; 641E 91 01
        ldy  #104                            ; 6420 A0 68                9394 STB <$18,X
        tax                                  ; 6422 AA
        lda  rB                              ; 6423 A5 00
        sta  (rRX),y                         ; 6425 91 01
        sax                                  ; 6427 22
        eor  #$FF                            ; 6428 49 FF                9397 COMA
        sec                                  ; 642A 38
        rts                                  ; 642B 60                   9398 RTS
loc_642C:
        cla                                  ; 642C 62                   9399 CLRA
        clc                                  ; 642D 18
        rts                                  ; 642E 60                   939A RTS

; ---- styles 2 and 4: flying kick when period elapses, or player level and about $40 ahead
attack_flying_kick:
        ldy  #93                             ; 642F A0 5D                939B INC <<$0D,X
        lda  (rRX),y                         ; 6431 B1 01
        inc  a                               ; 6433 1A
        sta  (rRX),y                         ; 6434 91 01
        ldy  #93                             ; 6436 A0 5D                939D LDB <<$0D,X
        lda  (rRX),y                         ; 6438 B1 01
        sta  rB                              ; 643A 85 00
        ldx  rB                              ; 643C A6 00                939F CMPB <tmp_50
        cpx  tmp_50                          ; 643E EC 50 2A
        beq  start_flying_kick               ; 6441 F0 25                93A1 BEQ start_flying_kick
        lda  pl_y                            ; 6443 AD 06 31             93A3 LDA pl_y
        ldy  #70                             ; 6446 A0 46                93A6 CMPA <<-$0A,X
        cmp  (rRX),y                         ; 6448 D1 01
        beq  loc_644F                        ; 644A F0 03                93A8 BNE loc_93EF
        jmp  loc_64E3                        ; 644C 4C E3 64
loc_644F:
        ldy  #77                             ; 644F A0 4D                93AA LDA <<-3,X
        lda  (rRX),y                         ; 6451 B1 01
        beq  loc_6459                        ; 6453 F0 04                93AC BEQ loc_93B2
        lda  #$40                            ; 6455 A9 40                93AE LDA #$40
        bra  loc_645B                        ; 6457 80 02                93B0 BRA loc_93B4
loc_6459:
        lda  #$C0                            ; 6459 A9 C0                93B2 LDA #$C0
loc_645B:
        clc                                  ; 645B 18                   93B4 ADDA pl_x
        adc  pl_x                            ; 645C 6D 04 31
        ldy  #68                             ; 645F A0 44                93B7 SUBA <<-$0C,X
        sec                                  ; 6461 38
        sbc  (rRX),y                         ; 6462 F1 01
        cmp  #$10                            ; 6464 C9 10                93B9 CMPA #$10
        bcs  loc_64E3                        ; 6466 B0 7B                93BB BCC loc_93EF
start_flying_kick:
        ldy  #93                             ; 6468 A0 5D                93BD CLR <<$0D,X
        cla                                  ; 646A 62
        sta  (rRX),y                         ; 646B 91 01
        ldx  #$03                            ; 646D A2 03                93BF LDB #$03
        stx  rB                              ; 646F 86 00
        ldy  #65                             ; 6471 A0 41                93C1 STB <<-$0F,X
        lda  rB                              ; 6473 A5 00
        sta  (rRX),y                         ; 6475 91 01
        ldy  #68                             ; 6477 A0 44                93C3 LDB <<-$0C,X
        lda  (rRX),y                         ; 6479 B1 01
        sta  rB                              ; 647B 85 00
        ldy  #77                             ; 647D A0 4D                93C5 LDA <<-3,X
        lda  (rRX),y                         ; 647F B1 01
        beq  loc_6494                        ; 6481 F0 11                93C7 BEQ loc_93D0
        ldx  #<($FE00-80)                    ; 6483 A2 B0                93C9 LDU #$FE00   ; constant -$0200, not an address
        stx  rRU                             ; 6485 86 05
        ldx  #>($FE00-80)                    ; 6487 A2 FD
        stx  rRU+1                           ; 6489 86 06
        lda  rB                              ; 648B A5 00                93CC SUBB #$40
        sec                                  ; 648D 38
        sbc  #$40                            ; 648E E9 40
        sta  rB                              ; 6490 85 00
        bra  loc_64A3                        ; 6492 80 0F                93CE BRA loc_93D5
loc_6494:
        ldx  #<($0200-80)                    ; 6494 A2 B0                93D0 LDU #$0200
        stx  rRU                             ; 6496 86 05
        ldx  #>($0200-80)                    ; 6498 A2 01
        stx  rRU+1                           ; 649A 86 06
        lda  rB                              ; 649C A5 00                93D3 ADDB #$40
        clc                                  ; 649E 18
        adc  #$40                            ; 649F 69 40
        sta  rB                              ; 64A1 85 00
loc_64A3:
        ldy  #79                             ; 64A3 A0 4F                93D5 STU <<-2,X
        clc                                  ; 64A5 18
        lda  rRU                             ; 64A6 A5 05
        adc  #80                             ; 64A8 69 50
        sta  (rRX),y                         ; 64AA 91 01
        dey                                  ; 64AC 88
        lda  rRU+1                           ; 64AD A5 06
        adc  #0                              ; 64AF 69 00
        sta  (rRX),y                         ; 64B1 91 01
        ldy  #89                             ; 64B3 A0 59                93D7 STB <<9,X   ; x where the flight ends
        lda  rB                              ; 64B5 A5 00
        sta  (rRX),y                         ; 64B7 91 01
        ldy  #65                             ; 64B9 A0 41                93D9 LDA <<-$0F,X
        lda  (rRX),y                         ; 64BB B1 01
        ldy  #92                             ; 64BD A0 5C                93DB STA <<$0C,X
        sta  (rRX),y                         ; 64BF 91 01
        lda  #$13                            ; 64C1 A9 13                93DD LDA #$13
        ldy  #65                             ; 64C3 A0 41                93DF STA <<-$0F,X
        sta  (rRX),y                         ; 64C5 91 01
        lda  #$10                            ; 64C7 A9 10                93E1 LDA #$10
        ldy  #90                             ; 64C9 A0 5A                93E3 STA <<$0A,X
        sta  (rRX),y                         ; 64CB 91 01
        ldx  #<($554E)                       ; 64CD A2 4E                93E5 LDD #$554E
        stx  rB                              ; 64CF 86 00
        lda  #>($554E)                       ; 64D1 A9 55
        ldy  #72                             ; 64D3 A0 48                93E8 STA <<-8,X
        sta  (rRX),y                         ; 64D5 91 01
        ldy  #104                            ; 64D7 A0 68                93EA STB <$18,X
        tax                                  ; 64D9 AA
        lda  rB                              ; 64DA A5 00
        sta  (rRX),y                         ; 64DC 91 01
        sax                                  ; 64DE 22
        eor  #$FF                            ; 64DF 49 FF                93ED COMA
        sec                                  ; 64E1 38
        rts                                  ; 64E2 60                   93EE RTS
loc_64E3:
        cla                                  ; 64E3 62                   93EF CLRA
        clc                                  ; 64E4 18
        rts                                  ; 64E5 60                   93F0 RTS

; ---- style 3: jump kick like style 1 but without the same-level condition
attack_jump_kick_any:
        ldy  #93                             ; 64E6 A0 5D                93F1 INC <<$0D,X
        lda  (rRX),y                         ; 64E8 B1 01
        inc  a                               ; 64EA 1A
        sta  (rRX),y                         ; 64EB 91 01
        ldy  #93                             ; 64ED A0 5D                93F3 LDB <<$0D,X
        lda  (rRX),y                         ; 64EF B1 01
        sta  rB                              ; 64F1 85 00
        ldx  rB                              ; 64F3 A6 00                93F5 CMPB <tmp_50
        cpx  tmp_50                          ; 64F5 EC 50 2A
        beq  start_jump_kick_any             ; 64F8 F0 19                93F7 BEQ start_jump_kick_any
        ldy  #77                             ; 64FA A0 4D                93F9 LDA <<-3,X
        lda  (rRX),y                         ; 64FC B1 01
        beq  loc_6504                        ; 64FE F0 04                93FB BEQ loc_9401
        lda  #$50                            ; 6500 A9 50                93FD LDA #$50
        bra  loc_6506                        ; 6502 80 02                93FF BRA loc_9403
loc_6504:
        lda  #$B0                            ; 6504 A9 B0                9401 LDA #$B0
loc_6506:
        clc                                  ; 6506 18                   9403 ADDA pl_x
        adc  pl_x                            ; 6507 6D 04 31
        ldy  #68                             ; 650A A0 44                9406 SUBA <<-$0C,X
        sec                                  ; 650C 38
        sbc  (rRX),y                         ; 650D F1 01
        cmp  #$10                            ; 650F C9 10                9408 CMPA #$10
        bcs  loc_6574                        ; 6511 B0 61                940A BCC loc_943B
start_jump_kick_any:
        ldy  #93                             ; 6513 A0 5D                940C CLR <<$0D,X
        cla                                  ; 6515 62
        sta  (rRX),y                         ; 6516 91 01
        ldx  #$03                            ; 6518 A2 03                940E LDB #$03
        stx  rB                              ; 651A 86 00
        ldy  #65                             ; 651C A0 41                9410 STB <<-$0F,X
        lda  rB                              ; 651E A5 00
        sta  (rRX),y                         ; 6520 91 01
        ldx  #<($0380)                       ; 6522 A2 80                9412 LDD #$0380
        stx  rB                              ; 6524 86 00
        lda  #>($0380)                       ; 6526 A9 03
        ldy  #80                             ; 6528 A0 50                9415 STD ,X
        sta  (rRX),y                         ; 652A 91 01
        iny                                  ; 652C C8
        lda  rB                              ; 652D A5 00
        sta  (rRX),y                         ; 652F 91 01
        ldy  #77                             ; 6531 A0 4D                9417 LDA <<-3,X
        lda  (rRX),y                         ; 6533 B1 01
        beq  loc_653D                        ; 6535 F0 06                9419 BEQ loc_9420
        stz  rB                              ; 6537 64 00                941B LDD #$FE00
        lda  #>($FE00)                       ; 6539 A9 FE
        bra  loc_6541                        ; 653B 80 04                941E BRA loc_9423
loc_653D:
        stz  rB                              ; 653D 64 00                9420 LDD #$0200
        lda  #>($0200)                       ; 653F A9 02
loc_6541:
        ldy  #78                             ; 6541 A0 4E                9423 STD <<-2,X
        sta  (rRX),y                         ; 6543 91 01
        iny                                  ; 6545 C8
        lda  rB                              ; 6546 A5 00
        sta  (rRX),y                         ; 6548 91 01
        ldy  #65                             ; 654A A0 41                9425 LDA <<-$0F,X
        lda  (rRX),y                         ; 654C B1 01
        ldy  #92                             ; 654E A0 5C                9427 STA <<$0C,X
        sta  (rRX),y                         ; 6550 91 01
        lda  #$12                            ; 6552 A9 12                9429 LDA #$12
        ldy  #65                             ; 6554 A0 41                942B STA <<-$0F,X
        sta  (rRX),y                         ; 6556 91 01
        lda  #$10                            ; 6558 A9 10                942D LDA #$10
        ldy  #90                             ; 655A A0 5A                942F STA <<$0A,X
        sta  (rRX),y                         ; 655C 91 01
        ldx  #<($554E)                       ; 655E A2 4E                9431 LDD #$554E
        stx  rB                              ; 6560 86 00
        lda  #>($554E)                       ; 6562 A9 55
        ldy  #72                             ; 6564 A0 48                9434 STA <<-8,X
        sta  (rRX),y                         ; 6566 91 01
        ldy  #104                            ; 6568 A0 68                9436 STB <$18,X
        tax                                  ; 656A AA
        lda  rB                              ; 656B A5 00
        sta  (rRX),y                         ; 656D 91 01
        sax                                  ; 656F 22
        eor  #$FF                            ; 6570 49 FF                9439 COMA
        sec                                  ; 6572 38
        rts                                  ; 6573 60                   943A RTS
loc_6574:
        cla                                  ; 6574 62                   943B CLRA
        clc                                  ; 6575 18
        rts                                  ; 6576 60                   943C RTS

; ---- style 5: running charge (state 3 at once, faster x speed)
attack_charge:
        ldy  #93                             ; 6577 A0 5D                943D INC <<$0D,X
        lda  (rRX),y                         ; 6579 B1 01
        inc  a                               ; 657B 1A
        sta  (rRX),y                         ; 657C 91 01
        ldy  #93                             ; 657E A0 5D                943F LDB <<$0D,X
        lda  (rRX),y                         ; 6580 B1 01
        sta  rB                              ; 6582 85 00
        ldx  rB                              ; 6584 A6 00                9441 CMPB <tmp_50
        cpx  tmp_50                          ; 6586 EC 50 2A
        beq  start_charge                    ; 6589 F0 25                9443 BEQ start_charge
        lda  pl_y                            ; 658B AD 06 31             9445 LDA pl_y
        ldy  #70                             ; 658E A0 46                9448 CMPA <<-$0A,X
        cmp  (rRX),y                         ; 6590 D1 01
        beq  loc_6597                        ; 6592 F0 03                944A BNE loc_9481
        jmp  loc_6619                        ; 6594 4C 19 66
loc_6597:
        ldy  #77                             ; 6597 A0 4D                944C LDA <<-3,X
        lda  (rRX),y                         ; 6599 B1 01
        beq  loc_65A1                        ; 659B F0 04                944E BEQ loc_9454
        lda  #$40                            ; 659D A9 40                9450 LDA #$40
        bra  loc_65A3                        ; 659F 80 02                9452 BRA loc_9456
loc_65A1:
        lda  #$C0                            ; 65A1 A9 C0                9454 LDA #$C0
loc_65A3:
        clc                                  ; 65A3 18                   9456 ADDA pl_x
        adc  pl_x                            ; 65A4 6D 04 31
        ldy  #68                             ; 65A7 A0 44                9459 SUBA <<-$0C,X
        sec                                  ; 65A9 38
        sbc  (rRX),y                         ; 65AA F1 01
        cmp  #$10                            ; 65AC C9 10                945B CMPA #$10
        bcs  loc_6619                        ; 65AE B0 69                945D BCC loc_9481
start_charge:
        ldy  #93                             ; 65B0 A0 5D                945F CLR <<$0D,X
        cla                                  ; 65B2 62
        sta  (rRX),y                         ; 65B3 91 01
        ldx  #$03                            ; 65B5 A2 03                9461 LDB #$03
        stx  rB                              ; 65B7 86 00
        ldy  #65                             ; 65B9 A0 41                9463 STB <<-$0F,X
        lda  rB                              ; 65BB A5 00
        sta  (rRX),y                         ; 65BD 91 01
        ldy  #68                             ; 65BF A0 44                9465 LDB <<-$0C,X
        lda  (rRX),y                         ; 65C1 B1 01
        sta  rB                              ; 65C3 85 00
        ldy  #77                             ; 65C5 A0 4D                9467 LDA <<-3,X
        lda  (rRX),y                         ; 65C7 B1 01
        beq  loc_65DC                        ; 65C9 F0 11                9469 BEQ loc_9472
        ldx  #<($FF00-80)                    ; 65CB A2 B0                946B LDU #$FF00   ; constant -$0100, not an address
        stx  rRU                             ; 65CD 86 05
        ldx  #>($FF00-80)                    ; 65CF A2 FE
        stx  rRU+1                           ; 65D1 86 06
        lda  rB                              ; 65D3 A5 00                946E SUBB #$40
        sec                                  ; 65D5 38
        sbc  #$40                            ; 65D6 E9 40
        sta  rB                              ; 65D8 85 00
        bra  loc_65EB                        ; 65DA 80 0F                9470 BRA loc_9477
loc_65DC:
        ldx  #<($0100-80)                    ; 65DC A2 B0                9472 LDU #$0100
        stx  rRU                             ; 65DE 86 05
        ldx  #>($0100-80)                    ; 65E0 A2 00
        stx  rRU+1                           ; 65E2 86 06
        lda  rB                              ; 65E4 A5 00                9475 ADDB #$40
        clc                                  ; 65E6 18
        adc  #$40                            ; 65E7 69 40
        sta  rB                              ; 65E9 85 00
loc_65EB:
        ldy  #89                             ; 65EB A0 59                9477 STB <<9,X
        lda  rB                              ; 65ED A5 00
        sta  (rRX),y                         ; 65EF 91 01
        clc                                  ; 65F1 18                   9479 TFR U,D
        lda  rRU                             ; 65F2 A5 05
        adc  #80                             ; 65F4 69 50
        sta  rB                              ; 65F6 85 00
        lda  rRU+1                           ; 65F8 A5 06
        adc  #0                              ; 65FA 69 00
        ldy  #79                             ; 65FC A0 4F                947B ADDD <<-2,X
        tax                                  ; 65FE AA
        clc                                  ; 65FF 18
        lda  rB                              ; 6600 A5 00
        adc  (rRX),y                         ; 6602 71 01
        sta  rB                              ; 6604 85 00
        txa                                  ; 6606 8A
        dey                                  ; 6607 88
        adc  (rRX),y                         ; 6608 71 01
        ldy  #78                             ; 660A A0 4E                947D STD <<-2,X
        sta  (rRX),y                         ; 660C 91 01
        iny                                  ; 660E C8
        tax                                  ; 660F AA
        lda  rB                              ; 6610 A5 00
        sta  (rRX),y                         ; 6612 91 01
        sax                                  ; 6614 22
        eor  #$FF                            ; 6615 49 FF                947F COMA
        sec                                  ; 6617 38
        rts                                  ; 6618 60                   9480 RTS
loc_6619:
        cla                                  ; 6619 62                   9481 CLRA
        clc                                  ; 661A 18
        rts                                  ; 661B 60                   9482 RTS

; ---- style 6: never attacks on the ground
attack_never:
        cla                                  ; 661C 62                   9483 CLRA
        clc                                  ; 661D 18
        rts                                  ; 661E 60                   9484 RTS
actor_attack_air:
        ldy  #83                             ; 661F A0 53                9485 LDA <<3,X
        lda  (rRX),y                         ; 6621 B1 01
        cmp  #$06                            ; 6623 C9 06                9487 CMPA #$06
        beq  loc_6629                        ; 6625 F0 02                9489 BHI air_rts
        bcs  air_rts                         ; 6627 B0 19
loc_6629:
        asl  a                               ; 6629 0A                   948B LSLA
        ldx  #<(enemy_air_update_tbl-80)     ; 662A A2 D7                948C LDU #enemy_air_update_tbl   ; table of attack flight handlers by style
        stx  rRU                             ; 662C 86 05
        ldx  #>(enemy_air_update_tbl-80)     ; 662E A2 D3
        stx  rRU+1                           ; 6630 86 06
        clc                                  ; 6632 18                   948F JMP [A,U]
        adc  #80                             ; 6633 69 50
        tay                                  ; 6635 A8
        lda  (rRU),y                         ; 6636 B1 05
        sta  rJ+1                            ; 6638 85 0C
        iny                                  ; 663A C8
        lda  (rRU),y                         ; 663B B1 05
        sta  rJ                              ; 663D 85 0B
        jmp  (rJ+$2000)                      ; 663F 6C 0B 20
air_rts:
        rts                                  ; 6642 60                   9491 RTS

; ---- jump kick arc: land on the first platform under it, or at once near the screen edge
air_jump_kick:
        jsr  move_attack_pose                ; 6643 20 25 70             9492 JSR move_attack_pose
        ldy  #70                             ; 6646 A0 46                9495 LDA <<-$0A,X
        lda  (rRX),y                         ; 6648 B1 01
        ldy  #68                             ; 664A A0 44                9497 LDB <<-$0C,X
        tax                                  ; 664C AA
        lda  (rRX),y                         ; 664D B1 01
        sta  rB                              ; 664F 85 00
        sax                                  ; 6651 22
        tax                                  ; 6652 AA                   9499 ADDB #$10
        lda  rB                              ; 6653 A5 00
        clc                                  ; 6655 18
        adc  #$10                            ; 6656 69 10
        sta  rB                              ; 6658 85 00
        sax                                  ; 665A 22
        ldx  rB                              ; 665B A6 00                949B CMPB #$20
        cpx  #$20                            ; 665D E0 20
        bcc  loc_66AC                        ; 665F 90 4B                949D BCS loc_94BF
        ldy  #81                             ; 6661 A0 51                949F LDD ,X
        lda  (rRX),y                         ; 6663 B1 01
        sta  rB                              ; 6665 85 00
        dey                                  ; 6667 88
        lda  (rRX),y                         ; 6668 B1 01
        ora  #0                              ; 666A 09 00
        bmi  loc_667B                        ; 666C 30 0D                94A1 BMI loc_94A8
        tax                                  ; 666E AA                   94A3 SUBD #$0030
        sec                                  ; 666F 38
        lda  rB                              ; 6670 A5 00
        sbc  #<($0030)                       ; 6672 E9 30
        sta  rB                              ; 6674 85 00
        txa                                  ; 6676 8A
        sbc  #>($0030)                       ; 6677 E9 00
        bra  loc_6694                        ; 6679 80 19                94A6 BRA loc_94B4
loc_667B:
        tax                                  ; 667B AA                   94A8 SUBD #$0038
        sec                                  ; 667C 38
        lda  rB                              ; 667D A5 00
        sbc  #<($0038)                       ; 667F E9 38
        sta  rB                              ; 6681 85 00
        txa                                  ; 6683 8A
        sbc  #>($0038)                       ; 6684 E9 00
        cmp  #>($FC00)                       ; 6686 C9 FC                94AB CMPD #$FC00
        bne  loc_668E                        ; 6688 D0 04
        ldx  rB                              ; 668A A6 00
        cpx  #<($FC00)                       ; 668C E0 00
loc_668E:
        bcs  loc_6694                        ; 668E B0 04                94AF BCC loc_94B4
        stz  rB                              ; 6690 64 00                94B1 LDD #$FC00
        lda  #>($FC00)                       ; 6692 A9 FC
loc_6694:
        ldy  #80                             ; 6694 A0 50                94B4 STD ,X
        sta  (rRX),y                         ; 6696 91 01
        iny                                  ; 6698 C8
        tax                                  ; 6699 AA
        lda  rB                              ; 669A A5 00
        sta  (rRX),y                         ; 669C 91 01
        sax                                  ; 669E 22
        ora  #0                              ; 669F 09 00
        bpl  loc_66E8                        ; 66A1 10 45                94B6 BPL loc_94E0
        jsr  find_floor_for_object           ; 66A3 20 7A BF             94B8 JSR find_floor_for_object
        bcc  loc_66E8                        ; 66A6 90 40                94BB BCC loc_94E0
        ldy  #85                             ; 66A8 A0 55                94BD STA <<5,X
        sta  (rRX),y                         ; 66AA 91 01
loc_66AC:
        ldy  #70                             ; 66AC A0 46                94BF STA <<-$0A,X
        sta  (rRX),y                         ; 66AE 91 01
        clc                                  ; 66B0 18                   94C1 ADDA #$10
        adc  #$10                            ; 66B1 69 10
        ldy  #102                            ; 66B3 A0 66                94C3 STA <$16,X
        sta  (rRX),y                         ; 66B5 91 01
        ldy  #68                             ; 66B7 A0 44                94C6 LDA <<-$0C,X
        lda  (rRX),y                         ; 66B9 B1 01
        ldy  #100                            ; 66BB A0 64                94C8 STA <$14,X
        sta  (rRX),y                         ; 66BD 91 01
        stz  rB                              ; 66BF 64 00                94CB LDD #$0000
        lda  #>($0000)                       ; 66C1 A9 00
        ldy  #80                             ; 66C3 A0 50                94CE STD ,X
        sta  (rRX),y                         ; 66C5 91 01
        iny                                  ; 66C7 C8
        tax                                  ; 66C8 AA
        lda  rB                              ; 66C9 A5 00
        sta  (rRX),y                         ; 66CB 91 01
        sax                                  ; 66CD 22
        ldy  #65                             ; 66CE A0 41                94D0 STA <<-$0F,X
        sta  (rRX),y                         ; 66D0 91 01
        ldy  #78                             ; 66D2 A0 4E                94D2 LDB <<-2,X
        tax                                  ; 66D4 AA
        lda  (rRX),y                         ; 66D5 B1 01
        sta  rB                              ; 66D7 85 00
        sax                                  ; 66D9 22
        bpl  loc_66DE                        ; 66DA 10 02                94D4 BPL loc_94D8
        lda  #$02                            ; 66DC A9 02                94D6 LDA #$02
loc_66DE:
        ldy  #77                             ; 66DE A0 4D                94D8 STA <<-3,X
        sta  (rRX),y                         ; 66E0 91 01
        jsr  set_anim_from_state             ; 66E2 20 A7 FA             94DA JSR set_anim_from_state
        jmp  set_velocity_for_dir            ; 66E5 4C A9 6E             94DD JMP set_velocity_for_dir
loc_66E8:
        rts                                  ; 66E8 60                   94E0 RTS

; ---- flying kick: level flight until the target x, then drop to the stored floor
air_flying_kick:
        jsr  move_attack_pose                ; 66E9 20 25 70             94E1 JSR move_attack_pose
        ldy  #68                             ; 66EC A0 44                94E4 LDA <<-$0C,X
        lda  (rRX),y                         ; 66EE B1 01
        clc                                  ; 66F0 18                   94E6 ADDA #$10
        adc  #$10                            ; 66F1 69 10
        cmp  #$20                            ; 66F3 C9 20                94E8 CMPA #$20
        bcc  loc_670F                        ; 66F5 90 18                94EA BCS loc_94FA
        ldy  #89                             ; 66F7 A0 59                94EC LDA <<9,X
        lda  (rRX),y                         ; 66F9 B1 01
        ldy  #68                             ; 66FB A0 44                94EE SUBA <<-$0C,X
        sec                                  ; 66FD 38
        sbc  (rRX),y                         ; 66FE F1 01
        clc                                  ; 6700 18                   94F0 ADDA #$08
        adc  #$08                            ; 6701 69 08
        cmp  #$10                            ; 6703 C9 10                94F2 CMPA #$10
        bcs  loc_674B                        ; 6705 B0 44                94F4 BCC loc_951B
        ldy  #85                             ; 6707 A0 55                94F6 LDA <<5,X
        lda  (rRX),y                         ; 6709 B1 01
        ldy  #70                             ; 670B A0 46                94F8 STA <<-$0A,X
        sta  (rRX),y                         ; 670D 91 01
loc_670F:
        ldy  #70                             ; 670F A0 46                94FA LDA <<-$0A,X
        lda  (rRX),y                         ; 6711 B1 01
        clc                                  ; 6713 18                   94FC ADDA #$10
        adc  #$10                            ; 6714 69 10
        ldy  #102                            ; 6716 A0 66                94FE STA <$16,X
        sta  (rRX),y                         ; 6718 91 01
        ldy  #68                             ; 671A A0 44                9501 LDA <<-$0C,X
        lda  (rRX),y                         ; 671C B1 01
        ldy  #100                            ; 671E A0 64                9503 STA <$14,X
        sta  (rRX),y                         ; 6720 91 01
        stz  rB                              ; 6722 64 00                9506 LDD #$0000
        lda  #>($0000)                       ; 6724 A9 00
        ldy  #80                             ; 6726 A0 50                9509 STD ,X
        sta  (rRX),y                         ; 6728 91 01
        iny                                  ; 672A C8
        tax                                  ; 672B AA
        lda  rB                              ; 672C A5 00
        sta  (rRX),y                         ; 672E 91 01
        sax                                  ; 6730 22
        ldy  #65                             ; 6731 A0 41                950B STA <<-$0F,X
        sta  (rRX),y                         ; 6733 91 01
        ldy  #78                             ; 6735 A0 4E                950D LDB <<-2,X
        tax                                  ; 6737 AA
        lda  (rRX),y                         ; 6738 B1 01
        sta  rB                              ; 673A 85 00
        sax                                  ; 673C 22
        bpl  loc_6741                        ; 673D 10 02                950F BPL loc_9513
        lda  #$02                            ; 673F A9 02                9511 LDA #$02
loc_6741:
        ldy  #77                             ; 6741 A0 4D                9513 STA <<-3,X
        sta  (rRX),y                         ; 6743 91 01
        jsr  set_anim_from_state             ; 6745 20 A7 FA             9515 JSR set_anim_from_state
        jmp  set_velocity_for_dir            ; 6748 4C A9 6E             9518 JMP set_velocity_for_dir
loc_674B:
        rts                                  ; 674B 60                   951B RTS

; ---- jump kick that only lands on the ground floor, except every 16th frame
air_jump_kick_deep:
        jsr  move_attack_pose                ; 674C 20 25 70             951C JSR move_attack_pose
        ldy  #70                             ; 674F A0 46                951F LDA <<-$0A,X
        lda  (rRX),y                         ; 6751 B1 01
        ldy  #68                             ; 6753 A0 44                9521 LDB <<-$0C,X
        tax                                  ; 6755 AA
        lda  (rRX),y                         ; 6756 B1 01
        sta  rB                              ; 6758 85 00
        sax                                  ; 675A 22
        tax                                  ; 675B AA                   9523 ADDB #$10
        lda  rB                              ; 675C A5 00
        clc                                  ; 675E 18
        adc  #$10                            ; 675F 69 10
        sta  rB                              ; 6761 85 00
        sax                                  ; 6763 22
        ldx  rB                              ; 6764 A6 00                9525 CMPB #$20
        cpx  #$20                            ; 6766 E0 20
        bcc  loc_67C8                        ; 6768 90 5E                9527 BCS loc_9553
        ldy  #81                             ; 676A A0 51                9529 LDD ,X
        lda  (rRX),y                         ; 676C B1 01
        sta  rB                              ; 676E 85 00
        dey                                  ; 6770 88
        lda  (rRX),y                         ; 6771 B1 01
        ora  #0                              ; 6773 09 00
        bmi  loc_6784                        ; 6775 30 0D                952B BMI loc_9532
        tax                                  ; 6777 AA                   952D SUBD #$0030
        sec                                  ; 6778 38
        lda  rB                              ; 6779 A5 00
        sbc  #<($0030)                       ; 677B E9 30
        sta  rB                              ; 677D 85 00
        txa                                  ; 677F 8A
        sbc  #>($0030)                       ; 6780 E9 00
        bra  loc_679D                        ; 6782 80 19                9530 BRA loc_953E
loc_6784:
        tax                                  ; 6784 AA                   9532 SUBD #$0038
        sec                                  ; 6785 38
        lda  rB                              ; 6786 A5 00
        sbc  #<($0038)                       ; 6788 E9 38
        sta  rB                              ; 678A 85 00
        txa                                  ; 678C 8A
        sbc  #>($0038)                       ; 678D E9 00
        cmp  #>($FC00)                       ; 678F C9 FC                9535 CMPD #$FC00
        bne  loc_6797                        ; 6791 D0 04
        ldx  rB                              ; 6793 A6 00
        cpx  #<($FC00)                       ; 6795 E0 00
loc_6797:
        bcs  loc_679D                        ; 6797 B0 04                9539 BCC loc_953E
        stz  rB                              ; 6799 64 00                953B LDD #$FC00
        lda  #>($FC00)                       ; 679B A9 FC
loc_679D:
        ldy  #80                             ; 679D A0 50                953E STD ,X
        sta  (rRX),y                         ; 679F 91 01
        iny                                  ; 67A1 C8
        tax                                  ; 67A2 AA
        lda  rB                              ; 67A3 A5 00
        sta  (rRX),y                         ; 67A5 91 01
        sax                                  ; 67A7 22
        ora  #0                              ; 67A8 09 00
        bpl  loc_6804                        ; 67AA 10 58                9540 BPL loc_9574
        jsr  find_floor_for_object           ; 67AC 20 7A BF             9542 JSR find_floor_for_object
        bcc  loc_6804                        ; 67AF 90 53                9545 BCC loc_9574
        ldx  frame_count_lo                  ; 67B1 AE 20 2A             9547 LDB <frame_count_lo
        stx  rB                              ; 67B4 86 00
        tax                                  ; 67B6 AA                   9549 ANDB #$0F
        lda  rB                              ; 67B7 A5 00
        and  #$0F                            ; 67B9 29 0F
        sta  rB                              ; 67BB 85 00
        sax                                  ; 67BD 22
        beq  loc_67C4                        ; 67BE F0 04                954B BEQ loc_9551
        cmp  #$20                            ; 67C0 C9 20                954D CMPA #$20
        bne  loc_6804                        ; 67C2 D0 40                954F BNE loc_9574
loc_67C4:
        ldy  #85                             ; 67C4 A0 55                9551 STA <<5,X
        sta  (rRX),y                         ; 67C6 91 01
loc_67C8:
        ldy  #70                             ; 67C8 A0 46                9553 STA <<-$0A,X
        sta  (rRX),y                         ; 67CA 91 01
        clc                                  ; 67CC 18                   9555 ADDA #$10
        adc  #$10                            ; 67CD 69 10
        ldy  #102                            ; 67CF A0 66                9557 STA <$16,X
        sta  (rRX),y                         ; 67D1 91 01
        ldy  #68                             ; 67D3 A0 44                955A LDA <<-$0C,X
        lda  (rRX),y                         ; 67D5 B1 01
        ldy  #100                            ; 67D7 A0 64                955C STA <$14,X
        sta  (rRX),y                         ; 67D9 91 01
        stz  rB                              ; 67DB 64 00                955F LDD #$0000
        lda  #>($0000)                       ; 67DD A9 00
        ldy  #80                             ; 67DF A0 50                9562 STD ,X
        sta  (rRX),y                         ; 67E1 91 01
        iny                                  ; 67E3 C8
        tax                                  ; 67E4 AA
        lda  rB                              ; 67E5 A5 00
        sta  (rRX),y                         ; 67E7 91 01
        sax                                  ; 67E9 22
        ldy  #65                             ; 67EA A0 41                9564 STA <<-$0F,X
        sta  (rRX),y                         ; 67EC 91 01
        ldy  #78                             ; 67EE A0 4E                9566 LDB <<-2,X
        tax                                  ; 67F0 AA
        lda  (rRX),y                         ; 67F1 B1 01
        sta  rB                              ; 67F3 85 00
        sax                                  ; 67F5 22
        bpl  loc_67FA                        ; 67F6 10 02                9568 BPL loc_956C
        lda  #$02                            ; 67F8 A9 02                956A LDA #$02
loc_67FA:
        ldy  #77                             ; 67FA A0 4D                956C STA <<-3,X
        sta  (rRX),y                         ; 67FC 91 01
        jsr  set_anim_from_state             ; 67FE 20 A7 FA             956E JSR set_anim_from_state
        jmp  set_velocity_for_dir            ; 6801 4C A9 6E             9571 JMP set_velocity_for_dir
loc_6804:
        rts                                  ; 6804 60                   9574 RTS

; ---- charge: run to the target x, hop off if it meets a ledge
air_charge:
        jsr  move_x_bounce                   ; 6805 20 7C 6F             9575 JSR move_x_bounce
        jsr  check_ledge                     ; 6808 20 B0 70             9578 JSR check_ledge
        bcc  loc_6851                        ; 680B 90 44                957B BCC loc_9590
        ldx  #<($0100-80)                    ; 680D A2 B0                957D LDU #$0100
        stx  rRU                             ; 680F 86 05
        ldx  #>($0100-80)                    ; 6811 A2 00
        stx  rRU+1                           ; 6813 86 06
        ldy  #77                             ; 6815 A0 4D                9580 LDA <<-3,X
        lda  (rRX),y                         ; 6817 B1 01
        beq  loc_6823                        ; 6819 F0 08                9582 BEQ loc_9587
        ldx  #<($FF00-80)                    ; 681B A2 B0                9584 LDU #$FF00
        stx  rRU                             ; 681D 86 05
        ldx  #>($FF00-80)                    ; 681F A2 FE
        stx  rRU+1                           ; 6821 86 06
loc_6823:
        ldy  #79                             ; 6823 A0 4F                9587 STU <<-2,X
        tax                                  ; 6825 AA
        clc                                  ; 6826 18
        lda  rRU                             ; 6827 A5 05
        adc  #80                             ; 6829 69 50
        sta  (rRX),y                         ; 682B 91 01
        dey                                  ; 682D 88
        lda  rRU+1                           ; 682E A5 06
        adc  #0                              ; 6830 69 00
        sta  (rRX),y                         ; 6832 91 01
        sax                                  ; 6834 22
        ldx  #<($0280-80)                    ; 6835 A2 30                9589 LDU #$0280
        stx  rRU                             ; 6837 86 05
        ldx  #>($0280-80)                    ; 6839 A2 02
        stx  rRU+1                           ; 683B 86 06
        ldy  #81                             ; 683D A0 51                958C STU ,X
        tax                                  ; 683F AA
        clc                                  ; 6840 18
        lda  rRU                             ; 6841 A5 05
        adc  #80                             ; 6843 69 50
        sta  (rRX),y                         ; 6845 91 01
        dey                                  ; 6847 88
        lda  rRU+1                           ; 6848 A5 06
        adc  #0                              ; 684A 69 00
        sta  (rRX),y                         ; 684C 91 01
        sax                                  ; 684E 22
        bra  loc_6865                        ; 684F 80 14                958E BRA loc_959D
loc_6851:
        ldy  #89                             ; 6851 A0 59                9590 LDA <<9,X
        lda  (rRX),y                         ; 6853 B1 01
        ldy  #68                             ; 6855 A0 44                9592 SUBA <<-$0C,X
        sec                                  ; 6857 38
        sbc  (rRX),y                         ; 6858 F1 01
        clc                                  ; 685A 18                   9594 ADDA #$08
        adc  #$08                            ; 685B 69 08
        cmp  #$10                            ; 685D C9 10                9596 CMPA #$10
        bcs  loc_687F                        ; 685F B0 1E                9598 BCC loc_95AD
        stz  rB                              ; 6861 64 00                959A LDD #$0000
        lda  #>($0000)                       ; 6863 A9 00
loc_6865:
        ldy  #65                             ; 6865 A0 41                959D STA <<-$0F,X   ; A becomes the new state: 0, or the facing value after a ledge hop
        sta  (rRX),y                         ; 6867 91 01
        ldy  #78                             ; 6869 A0 4E                959F LDB <<-2,X
        tax                                  ; 686B AA
        lda  (rRX),y                         ; 686C B1 01
        sta  rB                              ; 686E 85 00
        sax                                  ; 6870 22
        bpl  loc_6875                        ; 6871 10 02                95A1 BPL loc_95A5
        lda  #$02                            ; 6873 A9 02                95A3 LDA #$02
loc_6875:
        ldy  #77                             ; 6875 A0 4D                95A5 STA <<-3,X
        sta  (rRX),y                         ; 6877 91 01
        jsr  set_anim_from_state             ; 6879 20 A7 FA             95A7 JSR set_anim_from_state
        jmp  set_velocity_for_dir            ; 687C 4C A9 6E             95AA JMP set_velocity_for_dir
loc_687F:
        rts                                  ; 687F 60                   95AD RTS
air_jump_kick_alias:
        jmp  air_jump_kick                   ; 6880 4C 43 66             95AE JMP air_jump_kick

; ---- actor_knocked_out: spin every 4th frame, fly, remove at the screen edge
actor_knocked_out:
        ldy  #88                             ; 6883 A0 58                95B1 LDA <<8,X
        lda  (rRX),y                         ; 6885 B1 01
        cmp  #$FF                            ; 6887 C9 FF                95B3 CMPA #$FF   ; $FF in the hit flags: no spin
        bne  loc_688E                        ; 6889 D0 03                95B5 BEQ loc_960F
        jmp  loc_6990                        ; 688B 4C 90 69
loc_688E:
        lda  frame_count_lo                  ; 688E AD 20 2A             95B7 LDA <frame_count_lo
        and  #$03                            ; 6891 29 03                95B9 ANDA #$03
        bne  loc_68CB                        ; 6893 D0 36                95BB BNE loc_95CD
        ldy  #89                             ; 6895 A0 59                95BD INC <<9,X
        lda  (rRX),y                         ; 6897 B1 01
        inc  a                               ; 6899 1A
        sta  (rRX),y                         ; 689A 91 01
        ldy  #89                             ; 689C A0 59                95BF LDB <<9,X
        lda  (rRX),y                         ; 689E B1 01
        sta  rB                              ; 68A0 85 00
        lda  rB                              ; 68A2 A5 00                95C1 ANDB #$03
        and  #$03                            ; 68A4 29 03
        sta  rB                              ; 68A6 85 00
        ldy  #89                             ; 68A8 A0 59                95C3 STB <<9,X
        lda  rB                              ; 68AA A5 00
        sta  (rRX),y                         ; 68AC 91 01
        ldy  #89                             ; 68AE A0 59                95C5 LDA <<9,X
        lda  (rRX),y                         ; 68B0 B1 01
        ldx  #<(enemy_spin_frame_tbl-80)     ; 68B2 A2 E5                95C7 LDU #enemy_spin_frame_tbl   ; 4 spin frames
        stx  rRU                             ; 68B4 86 05
        ldx  #>(enemy_spin_frame_tbl-80)     ; 68B6 A2 D3
        stx  rRU+1                           ; 68B8 86 06
        asl  a                               ; 68BA 0A                   95CA LSLA
        clc                                  ; 68BB 18                   95CB JSR [A,U]
        adc  #80                             ; 68BC 69 50
        tay                                  ; 68BE A8
        lda  (rRU),y                         ; 68BF B1 05
        sta  rJ+1                            ; 68C1 85 0C
        iny                                  ; 68C3 C8
        lda  (rRU),y                         ; 68C4 B1 05
        sta  rJ                              ; 68C6 85 0B
        jsr  rcall_J                         ; 68C8 20 98 E2
loc_68CB:
        ldy  #71                             ; 68CB A0 47                95CD LDD <<-$0A,X
        lda  (rRX),y                         ; 68CD B1 01
        sta  rB                              ; 68CF 85 00
        dey                                  ; 68D1 88
        lda  (rRX),y                         ; 68D2 B1 01
        ldy  #81                             ; 68D4 A0 51                95CF ADDD ,X
        tax                                  ; 68D6 AA
        clc                                  ; 68D7 18
        lda  rB                              ; 68D8 A5 00
        adc  (rRX),y                         ; 68DA 71 01
        sta  rB                              ; 68DC 85 00
        txa                                  ; 68DE 8A
        dey                                  ; 68DF 88
        adc  (rRX),y                         ; 68E0 71 01
        ldy  #70                             ; 68E2 A0 46                95D1 STD <<-$0A,X
        sta  (rRX),y                         ; 68E4 91 01
        iny                                  ; 68E6 C8
        lda  rB                              ; 68E7 A5 00
        sta  (rRX),y                         ; 68E9 91 01
        ldy  #103                            ; 68EB A0 67                95D3 LDD <$16,X
        lda  (rRX),y                         ; 68ED B1 01
        sta  rB                              ; 68EF 85 00
        dey                                  ; 68F1 88
        lda  (rRX),y                         ; 68F2 B1 01
        ldy  #81                             ; 68F4 A0 51                95D6 ADDD ,X
        tax                                  ; 68F6 AA
        clc                                  ; 68F7 18
        lda  rB                              ; 68F8 A5 00
        adc  (rRX),y                         ; 68FA 71 01
        sta  rB                              ; 68FC 85 00
        txa                                  ; 68FE 8A
        dey                                  ; 68FF 88
        adc  (rRX),y                         ; 6900 71 01
        ldy  #102                            ; 6902 A0 66                95D8 STD <$16,X
        sta  (rRX),y                         ; 6904 91 01
        iny                                  ; 6906 C8
        lda  rB                              ; 6907 A5 00
        sta  (rRX),y                         ; 6909 91 01
        ldy  #69                             ; 690B A0 45                95DB LDD <<-$0C,X
        lda  (rRX),y                         ; 690D B1 01
        sta  rB                              ; 690F 85 00
        dey                                  ; 6911 88
        lda  (rRX),y                         ; 6912 B1 01
        ldy  #79                             ; 6914 A0 4F                95DD ADDD <<-2,X
        tax                                  ; 6916 AA
        clc                                  ; 6917 18
        lda  rB                              ; 6918 A5 00
        adc  (rRX),y                         ; 691A 71 01
        sta  rB                              ; 691C 85 00
        txa                                  ; 691E 8A
        dey                                  ; 691F 88
        adc  (rRX),y                         ; 6920 71 01
        ldy  #68                             ; 6922 A0 44                95DF STD <<-$0C,X
        sta  (rRX),y                         ; 6924 91 01
        iny                                  ; 6926 C8
        lda  rB                              ; 6927 A5 00
        sta  (rRX),y                         ; 6929 91 01
        ldy  #101                            ; 692B A0 65                95E1 LDD <$14,X
        lda  (rRX),y                         ; 692D B1 01
        sta  rB                              ; 692F 85 00
        dey                                  ; 6931 88
        lda  (rRX),y                         ; 6932 B1 01
        ldy  #79                             ; 6934 A0 4F                95E4 ADDD <<-2,X
        tax                                  ; 6936 AA
        clc                                  ; 6937 18
        lda  rB                              ; 6938 A5 00
        adc  (rRX),y                         ; 693A 71 01
        sta  rB                              ; 693C 85 00
        txa                                  ; 693E 8A
        dey                                  ; 693F 88
        adc  (rRX),y                         ; 6940 71 01
        ldy  #100                            ; 6942 A0 64                95E6 STD <$14,X
        sta  (rRX),y                         ; 6944 91 01
        iny                                  ; 6946 C8
        lda  rB                              ; 6947 A5 00
        sta  (rRX),y                         ; 6949 91 01
        ldy  #70                             ; 694B A0 46                95E9 LDA <<-$0A,X
        lda  (rRX),y                         ; 694D B1 01
        clc                                  ; 694F 18                   95EB ADDA #$08
        adc  #$08                            ; 6950 69 08
        cmp  #$10                            ; 6952 C9 10                95ED CMPA #$10
        bcc  loc_6963                        ; 6954 90 0D                95EF BCS loc_95F9
        ldy  #68                             ; 6956 A0 44                95F1 LDA <<-$0C,X
        lda  (rRX),y                         ; 6958 B1 01
        clc                                  ; 695A 18                   95F3 ADDA #$08
        adc  #$08                            ; 695B 69 08
        cmp  #$10                            ; 695D C9 10                95F5 CMPA #$10
        beq  loc_6963                        ; 695F F0 02                95F7 BHI loc_960F
        bcs  loc_6990                        ; 6961 B0 2D
loc_6963:
        ldy  #64                             ; 6963 A0 40                95F9 CLR <<-$10,X   ; remove both sprites
        cla                                  ; 6965 62
        sta  (rRX),y                         ; 6966 91 01
        ldy  #96                             ; 6968 A0 60                95FB CLR <$10,X
        cla                                  ; 696A 62
        sta  (rRX),y                         ; 696B 91 01
        ldy  #65                             ; 696D A0 41                95FE CLR <<-$0F,X
        cla                                  ; 696F 62
        sta  (rRX),y                         ; 6970 91 01
        ldy  #97                             ; 6972 A0 61                9600 CLR <$11,X
        cla                                  ; 6974 62
        sta  (rRX),y                         ; 6975 91 01
        ldy  #88                             ; 6977 A0 58                9603 CLR <<8,X
        cla                                  ; 6979 62
        sta  (rRX),y                         ; 697A 91 01
        ldy  #120                            ; 697C A0 78                9605 CLR <$28,X
        cla                                  ; 697E 62
        sta  (rRX),y                         ; 697F 91 01
        ldx  rRX                             ; 6981 A6 01                9608 PSHS X
        phx                                  ; 6983 DA
        ldx  rRX+1                           ; 6984 A6 02
        phx                                  ; 6986 DA
        jsr  assign_enemy_types              ; 6987 20 51 83             960A JSR assign_enemy_types   ; redistribute AI routes among remaining enemies
        plx                                  ; 698A FA                   960D PULS X
        stx  rRX+1                           ; 698B 86 02
        plx                                  ; 698D FA
        stx  rRX                             ; 698E 86 01
loc_6990:
        ldy  #65                             ; 6990 A0 41                960F LDA <<-$0F,X
        lda  (rRX),y                         ; 6992 B1 01
        cmp  #$04                            ; 6994 C9 04                9611 CMPA #$04   ; state 4 flies straight; state 5 also gets gravity
        beq  loc_69CD                        ; 6996 F0 35                9613 BEQ loc_962A
        ldy  #81                             ; 6998 A0 51                9615 LDD ,X
        lda  (rRX),y                         ; 699A B1 01
        sta  rB                              ; 699C 85 00
        dey                                  ; 699E 88
        lda  (rRX),y                         ; 699F B1 01
        cmp  #>($0400)                       ; 69A1 C9 04                9617 CMPD #$0400
        bne  loc_69A9                        ; 69A3 D0 04
        ldx  rB                              ; 69A5 A6 00
        cpx  #<($0400)                       ; 69A7 E0 00
loc_69A9:
        bcc  loc_69B9                        ; 69A9 90 0E                961B BCS loc_9625
        cmp  #>($F900)                       ; 69AB C9 F9                961D CMPD #$F900
        bne  loc_69B3                        ; 69AD D0 04
        ldx  rB                              ; 69AF A6 00
        cpx  #<($F900)                       ; 69B1 E0 00
loc_69B3:
        beq  loc_69B7                        ; 69B3 F0 02                9621 BHI loc_9625
        bcs  loc_69B9                        ; 69B5 B0 02
loc_69B7:
        bra  loc_69CD                        ; 69B7 80 14                9623 BRA loc_962A
loc_69B9:
        tax                                  ; 69B9 AA                   9625 ADDD #$FFD0
        clc                                  ; 69BA 18
        lda  rB                              ; 69BB A5 00
        adc  #<($FFD0)                       ; 69BD 69 D0
        sta  rB                              ; 69BF 85 00
        txa                                  ; 69C1 8A
        adc  #>($FFD0)                       ; 69C2 69 FF
        ldy  #80                             ; 69C4 A0 50                9628 STD ,X
        sta  (rRX),y                         ; 69C6 91 01
        iny                                  ; 69C8 C8
        lda  rB                              ; 69C9 A5 00
        sta  (rRX),y                         ; 69CB 91 01
loc_69CD:
        rts                                  ; 69CD 60                   962A RTS
spin_frame_0:
        ldy  #71                             ; 69CE A0 47                962B LDD <<-$0A,X
        lda  (rRX),y                         ; 69D0 B1 01
        sta  rB                              ; 69D2 85 00
        dey                                  ; 69D4 88
        lda  (rRX),y                         ; 69D5 B1 01
        clc                                  ; 69D7 18                   962D ADDA #$08
        adc  #$08                            ; 69D8 69 08
        ldy  #70                             ; 69DA A0 46                962F STD <<-$0A,X
        sta  (rRX),y                         ; 69DC 91 01
        iny                                  ; 69DE C8
        tax                                  ; 69DF AA
        lda  rB                              ; 69E0 A5 00
        sta  (rRX),y                         ; 69E2 91 01
        sax                                  ; 69E4 22
        ldy  #102                            ; 69E5 A0 66                9631 STD <$16,X
        sta  (rRX),y                         ; 69E7 91 01
        iny                                  ; 69E9 C8
        lda  rB                              ; 69EA A5 00
        sta  (rRX),y                         ; 69EC 91 01
        ldy  #69                             ; 69EE A0 45                9634 LDD <<-$0C,X
        lda  (rRX),y                         ; 69F0 B1 01
        sta  rB                              ; 69F2 85 00
        dey                                  ; 69F4 88
        lda  (rRX),y                         ; 69F5 B1 01
        clc                                  ; 69F7 18                   9636 ADDA #$08
        adc  #$08                            ; 69F8 69 08
        ldy  #68                             ; 69FA A0 44                9638 STD <<-$0C,X
        sta  (rRX),y                         ; 69FC 91 01
        iny                                  ; 69FE C8
        tax                                  ; 69FF AA
        lda  rB                              ; 6A00 A5 00
        sta  (rRX),y                         ; 6A02 91 01
        sax                                  ; 6A04 22
        sec                                  ; 6A05 38                   963A SUBA #$10
        sbc  #$10                            ; 6A06 E9 10
        ldy  #100                            ; 6A08 A0 64                963C STD <$14,X
        sta  (rRX),y                         ; 6A0A 91 01
        iny                                  ; 6A0C C8
        lda  rB                              ; 6A0D A5 00
        sta  (rRX),y                         ; 6A0F 91 01
        lda  #$90                            ; 6A11 A9 90                963F LDA #$90
        ldy  #73                             ; 6A13 A0 49                9641 LDB <<-7,X
        tax                                  ; 6A15 AA
        lda  (rRX),y                         ; 6A16 B1 01
        sta  rB                              ; 6A18 85 00
        sax                                  ; 6A1A 22
        tax                                  ; 6A1B AA                   9643 ANDB #$0F
        lda  rB                              ; 6A1C A5 00
        and  #$0F                            ; 6A1E 29 0F
        sta  rB                              ; 6A20 85 00
        sax                                  ; 6A22 22
        ldy  #72                             ; 6A23 A0 48                9645 STD <<-8,X
        sta  (rRX),y                         ; 6A25 91 01
        iny                                  ; 6A27 C8
        lda  rB                              ; 6A28 A5 00
        sta  (rRX),y                         ; 6A2A 91 01
        lda  #$98                            ; 6A2C A9 98                9647 LDA #$98
        ldy  #104                            ; 6A2E A0 68                9649 STD <$18,X
        sta  (rRX),y                         ; 6A30 91 01
        iny                                  ; 6A32 C8
        lda  rB                              ; 6A33 A5 00
        sta  (rRX),y                         ; 6A35 91 01
        rts                                  ; 6A37 60                   964C RTS
spin_frame_1:
        ldy  #71                             ; 6A38 A0 47                964D LDD <<-$0A,X
        lda  (rRX),y                         ; 6A3A B1 01
        sta  rB                              ; 6A3C 85 00
        dey                                  ; 6A3E 88
        lda  (rRX),y                         ; 6A3F B1 01
        sec                                  ; 6A41 38                   964F SUBA #$08
        sbc  #$08                            ; 6A42 E9 08
        ldy  #70                             ; 6A44 A0 46                9651 STD <<-$0A,X
        sta  (rRX),y                         ; 6A46 91 01
        iny                                  ; 6A48 C8
        tax                                  ; 6A49 AA
        lda  rB                              ; 6A4A A5 00
        sta  (rRX),y                         ; 6A4C 91 01
        sax                                  ; 6A4E 22
        clc                                  ; 6A4F 18                   9653 ADDA #$10
        adc  #$10                            ; 6A50 69 10
        ldy  #102                            ; 6A52 A0 66                9655 STD <$16,X
        sta  (rRX),y                         ; 6A54 91 01
        iny                                  ; 6A56 C8
        lda  rB                              ; 6A57 A5 00
        sta  (rRX),y                         ; 6A59 91 01
        ldy  #69                             ; 6A5B A0 45                9658 LDD <<-$0C,X
        lda  (rRX),y                         ; 6A5D B1 01
        sta  rB                              ; 6A5F 85 00
        dey                                  ; 6A61 88
        lda  (rRX),y                         ; 6A62 B1 01
        sec                                  ; 6A64 38                   965A SUBA #$08
        sbc  #$08                            ; 6A65 E9 08
        ldy  #68                             ; 6A67 A0 44                965C STD <<-$0C,X
        sta  (rRX),y                         ; 6A69 91 01
        iny                                  ; 6A6B C8
        tax                                  ; 6A6C AA
        lda  rB                              ; 6A6D A5 00
        sta  (rRX),y                         ; 6A6F 91 01
        sax                                  ; 6A71 22
        ldy  #100                            ; 6A72 A0 64                965E STD <$14,X
        sta  (rRX),y                         ; 6A74 91 01
        iny                                  ; 6A76 C8
        lda  rB                              ; 6A77 A5 00
        sta  (rRX),y                         ; 6A79 91 01
        lda  #$85                            ; 6A7B A9 85                9661 LDA #$85
        ldy  #73                             ; 6A7D A0 49                9663 LDB <<-7,X
        tax                                  ; 6A7F AA
        lda  (rRX),y                         ; 6A80 B1 01
        sta  rB                              ; 6A82 85 00
        sax                                  ; 6A84 22
        tax                                  ; 6A85 AA                   9665 ANDB #$0F
        lda  rB                              ; 6A86 A5 00
        and  #$0F                            ; 6A88 29 0F
        sta  rB                              ; 6A8A 85 00
        sax                                  ; 6A8C 22
        tax                                  ; 6A8D AA                   9667 ORB #$40
        lda  rB                              ; 6A8E A5 00
        ora  #$40                            ; 6A90 09 40
        sta  rB                              ; 6A92 85 00
        sax                                  ; 6A94 22
        ldy  #72                             ; 6A95 A0 48                9669 STD <<-8,X
        sta  (rRX),y                         ; 6A97 91 01
        iny                                  ; 6A99 C8
        lda  rB                              ; 6A9A A5 00
        sta  (rRX),y                         ; 6A9C 91 01
        lda  #$8D                            ; 6A9E A9 8D                966B LDA #$8D
        ldy  #104                            ; 6AA0 A0 68                966D STD <$18,X
        sta  (rRX),y                         ; 6AA2 91 01
        iny                                  ; 6AA4 C8
        lda  rB                              ; 6AA5 A5 00
        sta  (rRX),y                         ; 6AA7 91 01
        rts                                  ; 6AA9 60                   9670 RTS
spin_frame_2:
        ldy  #71                             ; 6AAA A0 47                9671 LDD <<-$0A,X
        lda  (rRX),y                         ; 6AAC B1 01
        sta  rB                              ; 6AAE 85 00
        dey                                  ; 6AB0 88
        lda  (rRX),y                         ; 6AB1 B1 01
        clc                                  ; 6AB3 18                   9673 ADDA #$08
        adc  #$08                            ; 6AB4 69 08
        ldy  #70                             ; 6AB6 A0 46                9675 STD <<-$0A,X
        sta  (rRX),y                         ; 6AB8 91 01
        iny                                  ; 6ABA C8
        tax                                  ; 6ABB AA
        lda  rB                              ; 6ABC A5 00
        sta  (rRX),y                         ; 6ABE 91 01
        sax                                  ; 6AC0 22
        ldy  #102                            ; 6AC1 A0 66                9677 STD <$16,X
        sta  (rRX),y                         ; 6AC3 91 01
        iny                                  ; 6AC5 C8
        lda  rB                              ; 6AC6 A5 00
        sta  (rRX),y                         ; 6AC8 91 01
        ldy  #69                             ; 6ACA A0 45                967A LDD <<-$0C,X
        lda  (rRX),y                         ; 6ACC B1 01
        sta  rB                              ; 6ACE 85 00
        dey                                  ; 6AD0 88
        lda  (rRX),y                         ; 6AD1 B1 01
        clc                                  ; 6AD3 18                   967C ADDA #$08
        adc  #$08                            ; 6AD4 69 08
        ldy  #68                             ; 6AD6 A0 44                967E STD <<-$0C,X
        sta  (rRX),y                         ; 6AD8 91 01
        iny                                  ; 6ADA C8
        tax                                  ; 6ADB AA
        lda  rB                              ; 6ADC A5 00
        sta  (rRX),y                         ; 6ADE 91 01
        sax                                  ; 6AE0 22
        sec                                  ; 6AE1 38                   9680 SUBA #$10
        sbc  #$10                            ; 6AE2 E9 10
        ldy  #100                            ; 6AE4 A0 64                9682 STD <$14,X
        sta  (rRX),y                         ; 6AE6 91 01
        iny                                  ; 6AE8 C8
        lda  rB                              ; 6AE9 A5 00
        sta  (rRX),y                         ; 6AEB 91 01
        lda  #$98                            ; 6AED A9 98                9685 LDA #$98
        ldy  #73                             ; 6AEF A0 49                9687 LDB <<-7,X
        tax                                  ; 6AF1 AA
        lda  (rRX),y                         ; 6AF2 B1 01
        sta  rB                              ; 6AF4 85 00
        sax                                  ; 6AF6 22
        tax                                  ; 6AF7 AA                   9689 ANDB #$0F
        lda  rB                              ; 6AF8 A5 00
        and  #$0F                            ; 6AFA 29 0F
        sta  rB                              ; 6AFC 85 00
        sax                                  ; 6AFE 22
        tax                                  ; 6AFF AA                   968B ORB #$80
        lda  rB                              ; 6B00 A5 00
        ora  #$80                            ; 6B02 09 80
        sta  rB                              ; 6B04 85 00
        sax                                  ; 6B06 22
        ldy  #72                             ; 6B07 A0 48                968D STD <<-8,X
        sta  (rRX),y                         ; 6B09 91 01
        iny                                  ; 6B0B C8
        lda  rB                              ; 6B0C A5 00
        sta  (rRX),y                         ; 6B0E 91 01
        lda  #$90                            ; 6B10 A9 90                968F LDA #$90
        ldy  #104                            ; 6B12 A0 68                9691 STD <$18,X
        sta  (rRX),y                         ; 6B14 91 01
        iny                                  ; 6B16 C8
        lda  rB                              ; 6B17 A5 00
        sta  (rRX),y                         ; 6B19 91 01
        rts                                  ; 6B1B 60                   9694 RTS
spin_frame_3:
        ldy  #71                             ; 6B1C A0 47                9695 LDD <<-$0A,X
        lda  (rRX),y                         ; 6B1E B1 01
        sta  rB                              ; 6B20 85 00
        dey                                  ; 6B22 88
        lda  (rRX),y                         ; 6B23 B1 01
        sec                                  ; 6B25 38                   9697 SUBA #$08
        sbc  #$08                            ; 6B26 E9 08
        ldy  #70                             ; 6B28 A0 46                9699 STD <<-$0A,X
        sta  (rRX),y                         ; 6B2A 91 01
        iny                                  ; 6B2C C8
        tax                                  ; 6B2D AA
        lda  rB                              ; 6B2E A5 00
        sta  (rRX),y                         ; 6B30 91 01
        sax                                  ; 6B32 22
        clc                                  ; 6B33 18                   969B ADDA #$10
        adc  #$10                            ; 6B34 69 10
        ldy  #102                            ; 6B36 A0 66                969D STD <$16,X
        sta  (rRX),y                         ; 6B38 91 01
        iny                                  ; 6B3A C8
        lda  rB                              ; 6B3B A5 00
        sta  (rRX),y                         ; 6B3D 91 01
        ldy  #69                             ; 6B3F A0 45                96A0 LDD <<-$0C,X
        lda  (rRX),y                         ; 6B41 B1 01
        sta  rB                              ; 6B43 85 00
        dey                                  ; 6B45 88
        lda  (rRX),y                         ; 6B46 B1 01
        sec                                  ; 6B48 38                   96A2 SUBA #$08
        sbc  #$08                            ; 6B49 E9 08
        ldy  #68                             ; 6B4B A0 44                96A4 STD <<-$0C,X
        sta  (rRX),y                         ; 6B4D 91 01
        iny                                  ; 6B4F C8
        tax                                  ; 6B50 AA
        lda  rB                              ; 6B51 A5 00
        sta  (rRX),y                         ; 6B53 91 01
        sax                                  ; 6B55 22
        ldy  #100                            ; 6B56 A0 64                96A6 STD <$14,X
        sta  (rRX),y                         ; 6B58 91 01
        iny                                  ; 6B5A C8
        lda  rB                              ; 6B5B A5 00
        sta  (rRX),y                         ; 6B5D 91 01
        lda  #$8D                            ; 6B5F A9 8D                96A9 LDA #$8D
        ldy  #73                             ; 6B61 A0 49                96AB LDB <<-7,X
        tax                                  ; 6B63 AA
        lda  (rRX),y                         ; 6B64 B1 01
        sta  rB                              ; 6B66 85 00
        sax                                  ; 6B68 22
        tax                                  ; 6B69 AA                   96AD ANDB #$0F
        lda  rB                              ; 6B6A A5 00
        and  #$0F                            ; 6B6C 29 0F
        sta  rB                              ; 6B6E 85 00
        sax                                  ; 6B70 22
        ldy  #72                             ; 6B71 A0 48                96AF STD <<-8,X
        sta  (rRX),y                         ; 6B73 91 01
        iny                                  ; 6B75 C8
        lda  rB                              ; 6B76 A5 00
        sta  (rRX),y                         ; 6B78 91 01
        lda  #$85                            ; 6B7A A9 85                96B1 LDA #$85
        ldy  #104                            ; 6B7C A0 68                96B3 STD <$18,X
        sta  (rRX),y                         ; 6B7E 91 01
        iny                                  ; 6B80 C8
        lda  rB                              ; 6B81 A5 00
        sta  (rRX),y                         ; 6B83 91 01
        rts                                  ; 6B85 60                   96B6 RTS

; ---- state 6: slide horizontally until near the target x
actor_slide:
        ldy  #69                             ; 6B86 A0 45                96B7 LDD <<-$0C,X
        lda  (rRX),y                         ; 6B88 B1 01
        sta  rB                              ; 6B8A 85 00
        dey                                  ; 6B8C 88
        lda  (rRX),y                         ; 6B8D B1 01
        ldy  #79                             ; 6B8F A0 4F                96B9 ADDD <<-2,X
        tax                                  ; 6B91 AA
        clc                                  ; 6B92 18
        lda  rB                              ; 6B93 A5 00
        adc  (rRX),y                         ; 6B95 71 01
        sta  rB                              ; 6B97 85 00
        txa                                  ; 6B99 8A
        dey                                  ; 6B9A 88
        adc  (rRX),y                         ; 6B9B 71 01
        ldy  #68                             ; 6B9D A0 44                96BB STD <<-$0C,X
        sta  (rRX),y                         ; 6B9F 91 01
        iny                                  ; 6BA1 C8
        tax                                  ; 6BA2 AA
        lda  rB                              ; 6BA3 A5 00
        sta  (rRX),y                         ; 6BA5 91 01
        sax                                  ; 6BA7 22
        ldy  #100                            ; 6BA8 A0 64                96BD STD <$14,X
        sta  (rRX),y                         ; 6BAA 91 01
        iny                                  ; 6BAC C8
        tax                                  ; 6BAD AA
        lda  rB                              ; 6BAE A5 00
        sta  (rRX),y                         ; 6BB0 91 01
        sax                                  ; 6BB2 22
        clc                                  ; 6BB3 18                   96C0 ADDA #$10
        adc  #$10                            ; 6BB4 69 10
        cmp  #$20                            ; 6BB6 C9 20                96C2 CMPA #$20
        bcc  loc_6BCC                        ; 6BB8 90 12                96C4 BCS loc_96D0
        ldy  #68                             ; 6BBA A0 44                96C6 LDA <<-$0C,X
        lda  (rRX),y                         ; 6BBC B1 01
        ldy  #86                             ; 6BBE A0 56                96C8 SUBA <<6,X
        sec                                  ; 6BC0 38
        sbc  (rRX),y                         ; 6BC1 F1 01
        clc                                  ; 6BC3 18                   96CA ADDA #$08
        adc  #$08                            ; 6BC4 69 08
        cmp  #$10                            ; 6BC6 C9 10                96CC CMPA #$10
        beq  loc_6BCC                        ; 6BC8 F0 02                96CE BHI loc_96E2
        bcs  loc_6BF1                        ; 6BCA B0 25
loc_6BCC:
        ldy  #94                             ; 6BCC A0 5E                96D0 INC <<$0E,X
        lda  (rRX),y                         ; 6BCE B1 01
        inc  a                               ; 6BD0 1A
        sta  (rRX),y                         ; 6BD1 91 01
        ldy  #94                             ; 6BD3 A0 5E                96D2 LDA <<$0E,X
        lda  (rRX),y                         ; 6BD5 B1 01
        cmp  #$02                            ; 6BD7 C9 02                96D4 CMPA #$02   ; after more than 2 arrivals it stays in state 6
        beq  loc_6BDD                        ; 6BD9 F0 02                96D6 BHI loc_96E3
        bcs  loc_6BF2                        ; 6BDB B0 15
loc_6BDD:
        ldy  #65                             ; 6BDD A0 41                96D8 CLR <<-$0F,X
        cla                                  ; 6BDF 62
loc_6BE0:
        sta  (rRX),y                         ; 6BE0 91 01
        ldy  #97                             ; 6BE2 A0 61                96DA CLR <$11,X
        cla                                  ; 6BE4 62
        sta  (rRX),y                         ; 6BE5 91 01
        ldy  #88                             ; 6BE7 A0 58                96DD CLR <<8,X
        cla                                  ; 6BE9 62
        sta  (rRX),y                         ; 6BEA 91 01
        ldy  #120                            ; 6BEC A0 78                96DF CLR <$28,X
        cla                                  ; 6BEE 62
        sta  (rRX),y                         ; 6BEF 91 01
loc_6BF1:
        rts                                  ; 6BF1 60                   96E2 RTS
loc_6BF2:
        rts                                  ; 6BF2 60                   96E3 RTS

; ---- check_target_reached: if near +$16/17, choose the next target for route +$12
check_target_reached:
        ldy  #87                             ; 6BF3 A0 57                96E4 LDD <<6,X
        lda  (rRX),y                         ; 6BF5 B1 01
        sta  rB                              ; 6BF7 85 00
        dey                                  ; 6BF9 88
        lda  (rRX),y                         ; 6BFA B1 01
        ldy  #68                             ; 6BFC A0 44                96E6 SUBA <<-$0C,X
        sec                                  ; 6BFE 38
        sbc  (rRX),y                         ; 6BFF F1 01
        clc                                  ; 6C01 18                   96E8 ADDA #$08
        adc  #$08                            ; 6C02 69 08
        cmp  #$10                            ; 6C04 C9 10                96EA CMPA #$10
        beq  loc_6C0A                        ; 6C06 F0 02                96EC BHI loc_9713
        bcs  loc_6C4F                        ; 6C08 B0 45
loc_6C0A:
        ldy  #85                             ; 6C0A A0 55                96EE SUBB <<5,X
        lda  rB                              ; 6C0C A5 00
        sec                                  ; 6C0E 38
        sbc  (rRX),y                         ; 6C0F F1 01
        sta  rB                              ; 6C11 85 00
        bcc  loc_6C1F                        ; 6C13 90 0A                96F0 BCS loc_96F8
        ldx  rB                              ; 6C15 A6 00                96F2 CMPB #$28
        cpx  #$28                            ; 6C17 E0 28
        bcc  loc_6C1F                        ; 6C19 90 04                96F4 BLS loc_96F8
        beq  loc_6C1F                        ; 6C1B F0 02
        bra  loc_6C4F                        ; 6C1D 80 30                96F6 BRA loc_9713
loc_6C1F:
        ldx  #<(enemy_behaviour_remap-80)    ; 6C1F A2 ED                96F8 LDU #enemy_behaviour_remap   ; remap swaps routes 6 and 7 after every arrival
        stx  rRU                             ; 6C21 86 05
        ldx  #>(enemy_behaviour_remap-80)    ; 6C23 A2 D3
        stx  rRU+1                           ; 6C25 86 06
        ldy  #82                             ; 6C27 A0 52                96FB LDA <<2,X
        lda  (rRX),y                         ; 6C29 B1 01
        and  #$0F                            ; 6C2B 29 0F                96FD ANDA #$0F
        cmp  #$07                            ; 6C2D C9 07                96FF CMPA #$07
        bcc  loc_6C34                        ; 6C2F 90 03                9701 BLS loc_9704
        beq  loc_6C34                        ; 6C31 F0 01
        cla                                  ; 6C33 62                   9703 CLRA
loc_6C34:
        tax                                  ; 6C34 AA                   9704 LDA A,U
        clc                                  ; 6C35 18
        adc  #80                             ; 6C36 69 50
        tay                                  ; 6C38 A8
        txa                                  ; 6C39 8A
        lda  (rRU),y                         ; 6C3A B1 05
        sta  tmp_50                          ; 6C3C 8D 50 2A             9706 STA <tmp_50
        ldy  #82                             ; 6C3F A0 52                9708 LDA <<2,X
        lda  (rRX),y                         ; 6C41 B1 01
        and  #$F0                            ; 6C43 29 F0                970A ANDA #$F0
        ora  tmp_50                          ; 6C45 0D 50 2A             970C ORA <tmp_50
        ldy  #82                             ; 6C48 A0 52                970E STA <<2,X
        sta  (rRX),y                         ; 6C4A 91 01
        jsr  pick_new_target                 ; 6C4C 20 15 6D             9710 JSR pick_new_target
loc_6C4F:
        rts                                  ; 6C4F 60                   9713 RTS

; ---- choose_direction: B = 0 right, 2 left, 1 hop down, 3 high jump
choose_direction:
        ldy  #77                             ; 6C50 A0 4D                9714 LDB <<-3,X
        lda  (rRX),y                         ; 6C52 B1 01
        sta  rB                              ; 6C54 85 00
        stz  rB                              ; 6C56 64 00                9716 LDD #$0000
        lda  #>($0000)                       ; 6C58 A9 00
        sta  tmp_50                          ; 6C5A 8D 50 2A             9719 STD <tmp_50
        ldx  rB                              ; 6C5D A6 00
        stx  tmp_50+1                        ; 6C5F 8E 51 2A
        sta  tmp_52                          ; 6C62 8D 52 2A             971B STA <tmp_52
        ldy  #86                             ; 6C65 A0 56                971D LDA <<6,X
        lda  (rRX),y                         ; 6C67 B1 01
        ldy  #68                             ; 6C69 A0 44                971F SUBA <<-$0C,X
        sec                                  ; 6C6B 38
        sbc  (rRX),y                         ; 6C6C F1 01
        bcs  loc_6C79                        ; 6C6E B0 09                9721 BCC loc_9728
        inc  tmp_51                          ; 6C70 EE 51 2A             9723 INC <tmp_51
        inc  tmp_51                          ; 6C73 EE 51 2A             9725 INC <tmp_51
        eor  #$FF                            ; 6C76 49 FF                9727 NEGA
        inc  a                               ; 6C78 1A
loc_6C79:
        sta  tmp_50                          ; 6C79 8D 50 2A             9728 STA <tmp_50   ; |dx| to target
        ldy  #87                             ; 6C7C A0 57                972A LDA <<7,X
        lda  (rRX),y                         ; 6C7E B1 01
        ldy  #85                             ; 6C80 A0 55                972C SUBA <<5,X
        sec                                  ; 6C82 38
        sbc  (rRX),y                         ; 6C83 F1 01
        bcc  loc_6C93                        ; 6C85 90 0C                972E BCS loc_973A
        cmp  #$28                            ; 6C87 C9 28                9730 CMPA #$28   ; target within $28 of own level: walk
        bcc  loc_6CCD                        ; 6C89 90 42                9732 BCS loc_975B
        inc  tmp_52                          ; 6C8B EE 52 2A             9734 INC <tmp_52
        inc  tmp_52                          ; 6C8E EE 52 2A             9736 INC <tmp_52
        bra  loc_6C96                        ; 6C91 80 03                9738 BRA loc_973B
loc_6C93:
        eor  #$FF                            ; 6C93 49 FF                973A NEGA
        inc  a                               ; 6C95 1A
loc_6C96:
        cmp  #$28                            ; 6C96 C9 28                973B CMPA #$28
        bcc  loc_6CBE                        ; 6C98 90 24                973D BCS loc_9752
        ldx  tmp_50                          ; 6C9A AE 50 2A             973F LDB <tmp_50
        stx  rB                              ; 6C9D 86 00
        ldx  rB                              ; 6C9F A6 00                9741 CMPB #$28
        cpx  #$28                            ; 6CA1 E0 28
        bcc  loc_6CBE                        ; 6CA3 90 19                9743 BCS loc_9752
        ldx  zero_byte                       ; 6CA5 AE 33 E6             9745 LDB >$000F   ; extended address $000F, not direct page: unmapped, always read as 0 in MAME, so the =1 and =2 branches never run
        stx  rB                              ; 6CA8 86 00
        tax                                  ; 6CAA AA                   9748 ANDB #$0F
        lda  rB                              ; 6CAB A5 00
        and  #$0F                            ; 6CAD 29 0F
        sta  rB                              ; 6CAF 85 00
        sax                                  ; 6CB1 22
        ldx  rB                              ; 6CB2 A6 00                974A CMPB #$01
        cpx  #$01                            ; 6CB4 E0 01
        beq  loc_6CCD                        ; 6CB6 F0 15                974C BEQ loc_975B
        ldx  rB                              ; 6CB8 A6 00                974E CMPB #$02
        cpx  #$02                            ; 6CBA E0 02
        beq  loc_6CC4                        ; 6CBC F0 06                9750 BEQ loc_9756
loc_6CBE:
        sec                                  ; 6CBE 38                   9752 SUBA <tmp_50
        sbc  tmp_50                          ; 6CBF ED 50 2A
        bcc  loc_6CCD                        ; 6CC2 90 09                9754 BCS loc_975B
loc_6CC4:
        ldx  tmp_52                          ; 6CC4 AE 52 2A             9756 LDB <tmp_52
        stx  rB                              ; 6CC7 86 00
        inc  rB                              ; 6CC9 E6 00                9758 INCB
        bra  loc_6CD2                        ; 6CCB 80 05                9759 BRA loc_975D
loc_6CCD:
        ldx  tmp_51                          ; 6CCD AE 51 2A             975B LDB <tmp_51
        stx  rB                              ; 6CD0 86 00
loc_6CD2:
        ldx  rB                              ; 6CD2 A6 00                975D CMPB #$03
        cpx  #$03                            ; 6CD4 E0 03
        bne  loc_6D14                        ; 6CD6 D0 3C                975F BNE loc_977E
        ldx  rB                              ; 6CD8 A6 00                9761 PSHS B
        phx                                  ; 6CDA DA
        ldy  #85                             ; 6CDB A0 55                9763 LDA <<5,X
        lda  (rRX),y                         ; 6CDD B1 01
        clc                                  ; 6CDF 18                   9765 ADDA #$3F
        adc  #$3F                            ; 6CE0 69 3F
        ldy  #68                             ; 6CE2 A0 44                9767 LDB <<-$0C,X
        tax                                  ; 6CE4 AA
        lda  (rRX),y                         ; 6CE5 B1 01
        sta  rB                              ; 6CE7 85 00
        sax                                  ; 6CE9 22
        jsr  find_floor_at                   ; 6CEA 20 87 BF             9769 JSR find_floor_at   ; is there a platform above to jump to
        bcs  loc_6D11                        ; 6CED B0 22                976C BCS loc_977C
        lda  #$F0                            ; 6CEF A9 F0                976E LDA #$F0
        ldx  frame_count                     ; 6CF1 AE 1F 2A             9770 LDB <frame_count
        stx  rB                              ; 6CF4 86 00
        tax                                  ; 6CF6 AA                   9772 BITB #$01
        lda  rB                              ; 6CF7 A5 00
        and  #$01                            ; 6CF9 29 01
        sax                                  ; 6CFB 22
        bne  loc_6D00                        ; 6CFC D0 02                9774 BNE loc_9778
        lda  #$10                            ; 6CFE A9 10                9776 LDA #$10   ; none: walk to one side of the screen instead
loc_6D00:
        ldy  #70                             ; 6D00 A0 46                9778 LDB <<-$0A,X
        tax                                  ; 6D02 AA
        lda  (rRX),y                         ; 6D03 B1 01
        sta  rB                              ; 6D05 85 00
        sax                                  ; 6D07 22
        ldy  #86                             ; 6D08 A0 56                977A STD <<6,X
        sta  (rRX),y                         ; 6D0A 91 01
        iny                                  ; 6D0C C8
        lda  rB                              ; 6D0D A5 00
        sta  (rRX),y                         ; 6D0F 91 01
loc_6D11:
        plx                                  ; 6D11 FA                   977C PULS B
        stx  rB                              ; 6D12 86 00
loc_6D14:
        rts                                  ; 6D14 60                   977E RTS

; ---- pick_new_target: dispatch on route (low nibble of +$12); high nibble = waypoint
pick_new_target:
        ldy  #82                             ; 6D15 A0 52                977F LDA <<2,X
        lda  (rRX),y                         ; 6D17 B1 01
        and  #$0F                            ; 6D19 29 0F                9781 ANDA #$0F
        cmp  #$07                            ; 6D1B C9 07                9783 CMPA #$07
        bcc  loc_6D22                        ; 6D1D 90 03                9785 BLS loc_9788
        beq  loc_6D22                        ; 6D1F F0 01
        cla                                  ; 6D21 62                   9787 CLRA
loc_6D22:
        asl  a                               ; 6D22 0A                   9788 LSLA
        ldx  #<(enemy_target_tbl-80)         ; 6D23 A2 F5                9789 LDU #enemy_target_tbl
        stx  rRU                             ; 6D25 86 05
        ldx  #>(enemy_target_tbl-80)         ; 6D27 A2 D3
        stx  rRU+1                           ; 6D29 86 06
        clc                                  ; 6D2B 18                   978C JMP [A,U]
        adc  #80                             ; 6D2C 69 50
        tay                                  ; 6D2E A8
        lda  (rRU),y                         ; 6D2F B1 05
        sta  rJ+1                            ; 6D31 85 0C
        iny                                  ; 6D33 C8
        lda  (rRU),y                         ; 6D34 B1 05
        sta  rJ                              ; 6D36 85 0B
        jmp  (rJ+$2000)                      ; 6D38 6C 0B 20

; ---- route 0: go to the player (or a level above or below if already there)
target_player:
        lda  pl_x                            ; 6D3B AD 04 31             978E LDA pl_x
        ldx  pl_floor_y                      ; 6D3E AE 1B 31             9791 LDB pl_floor_y
        stx  rB                              ; 6D41 86 00
        tax                                  ; 6D43 AA                   9794 TFR D,U
        sec                                  ; 6D44 38
        lda  rB                              ; 6D45 A5 00
        sbc  #80                             ; 6D47 E9 50
        sta  rRU                             ; 6D49 85 05
        txa                                  ; 6D4B 8A
        sbc  #0                              ; 6D4C E9 00
        sta  rRU+1                           ; 6D4E 85 06
        txa                                  ; 6D50 8A
        ldy  #87                             ; 6D51 A0 57                9796 CMPB <<7,X
        tax                                  ; 6D53 AA
        lda  rB                              ; 6D54 A5 00
        cmp  (rRX),y                         ; 6D56 D1 01
        sax                                  ; 6D58 22
        bne  loc_6D9C                        ; 6D59 D0 41                9798 BNE loc_97B2
        ldy  #86                             ; 6D5B A0 56                979A SUBA <<6,X
        sec                                  ; 6D5D 38
        sbc  (rRX),y                         ; 6D5E F1 01
        clc                                  ; 6D60 18                   979C ADDA #$10
        adc  #$10                            ; 6D61 69 10
        cmp  #$20                            ; 6D63 C9 20                979E CMPA #$20
        beq  loc_6D69                        ; 6D65 F0 02                97A0 BHI loc_97B2
        bcs  loc_6D9C                        ; 6D67 B0 33
loc_6D69:
        ldy  #86                             ; 6D69 A0 56                97A2 LDA <<6,X
        lda  (rRX),y                         ; 6D6B B1 01
        ldy  #87                             ; 6D6D A0 57                97A4 LDB <<7,X
        tax                                  ; 6D6F AA
        lda  (rRX),y                         ; 6D70 B1 01
        sta  rB                              ; 6D72 85 00
        sax                                  ; 6D74 22
        ldx  rB                              ; 6D75 A6 00                97A6 CMPB #$20
        cpx  #$20                            ; 6D77 E0 20
        beq  loc_6D86                        ; 6D79 F0 0B                97A8 BEQ loc_97AE
        tax                                  ; 6D7B AA                   97AA SUBB #$40
        lda  rB                              ; 6D7C A5 00
        sec                                  ; 6D7E 38
        sbc  #$40                            ; 6D7F E9 40
        sta  rB                              ; 6D81 85 00
        sax                                  ; 6D83 22
        bra  loc_6D8F                        ; 6D84 80 09                97AC BRA loc_97B0
loc_6D86:
        tax                                  ; 6D86 AA                   97AE ADDB #$40
        lda  rB                              ; 6D87 A5 00
        clc                                  ; 6D89 18
        adc  #$40                            ; 6D8A 69 40
        sta  rB                              ; 6D8C 85 00
        sax                                  ; 6D8E 22
loc_6D8F:
        tax                                  ; 6D8F AA                   97B0 TFR D,U
        sec                                  ; 6D90 38
        lda  rB                              ; 6D91 A5 00
        sbc  #80                             ; 6D93 E9 50
        sta  rRU                             ; 6D95 85 05
        txa                                  ; 6D97 8A
        sbc  #0                              ; 6D98 E9 00
        sta  rRU+1                           ; 6D9A 85 06
loc_6D9C:
        ldy  #87                             ; 6D9C A0 57                97B2 STU <<6,X
        clc                                  ; 6D9E 18
        lda  rRU                             ; 6D9F A5 05
        adc  #80                             ; 6DA1 69 50
        sta  (rRX),y                         ; 6DA3 91 01
        dey                                  ; 6DA5 88
        lda  rRU+1                           ; 6DA6 A5 06
        adc  #0                              ; 6DA8 69 00
        sta  (rRX),y                         ; 6DAA 91 01
        rts                                  ; 6DAC 60                   97B4 RTS

; ---- routes 1-5: cycle through a fixed list of (x, level) waypoints
target_route_1:
        ldx  #<(enemy_path_1-80)             ; 6DAD A2 05                97B5 LDU #enemy_path_1
        stx  rRU                             ; 6DAF 86 05
        ldx  #>(enemy_path_1-80)             ; 6DB1 A2 D4
        stx  rRU+1                           ; 6DB3 86 06
        lda  #$C0                            ; 6DB5 A9 C0                97B8 LDA #$C0
        bra  target_next_waypoint            ; 6DB7 80 2E                97BA JMP target_next_waypoint
target_route_2:
        ldx  #<(enemy_path_2-80)             ; 6DB9 A2 1F                97BD LDU #enemy_path_2
        stx  rRU                             ; 6DBB 86 05
        ldx  #>(enemy_path_2-80)             ; 6DBD A2 D4
        stx  rRU+1                           ; 6DBF 86 06
        lda  #$90                            ; 6DC1 A9 90                97C0 LDA #$90
        bra  target_next_waypoint            ; 6DC3 80 22                97C2 JMP target_next_waypoint
target_route_3:
        ldx  #<(enemy_path_3-80)             ; 6DC5 A2 33                97C5 LDU #enemy_path_3
        stx  rRU                             ; 6DC7 86 05
        ldx  #>(enemy_path_3-80)             ; 6DC9 A2 D4
        stx  rRU+1                           ; 6DCB 86 06
        lda  #$D0                            ; 6DCD A9 D0                97C8 LDA #$D0
        bra  target_next_waypoint            ; 6DCF 80 16                97CA JMP target_next_waypoint
target_route_4:
        ldx  #<(enemy_path_4-80)             ; 6DD1 A2 4F                97CD LDU #enemy_path_4
        stx  rRU                             ; 6DD3 86 05
        ldx  #>(enemy_path_4-80)             ; 6DD5 A2 D4
        stx  rRU+1                           ; 6DD7 86 06
        lda  #$D0                            ; 6DD9 A9 D0                97D0 LDA #$D0
        bra  target_next_waypoint            ; 6DDB 80 0A                97D2 JMP target_next_waypoint
target_route_5:
        ldx  #<(enemy_path_5-80)             ; 6DDD A2 6B                97D5 LDU #enemy_path_5
        stx  rRU                             ; 6DDF 86 05
        ldx  #>(enemy_path_5-80)             ; 6DE1 A2 D4
        stx  rRU+1                           ; 6DE3 86 06
        lda  #$C0                            ; 6DE5 A9 C0                97D8 LDA #$C0
target_next_waypoint:
        sta  tmp_50                          ; 6DE7 8D 50 2A             97DA STA <tmp_50
        ldy  #82                             ; 6DEA A0 52                97DC LDA <<2,X
        lda  (rRX),y                         ; 6DEC B1 01
        clc                                  ; 6DEE 18                   97DE ADDA #$10
        adc  #$10                            ; 6DEF 69 10
        cmp  tmp_50                          ; 6DF1 CD 50 2A             97E0 CMPA <tmp_50   ; tmp_50 = list length * $10
        bcc  loc_6DF8                        ; 6DF4 90 02                97E2 BCS loc_97E6
        and  #$0F                            ; 6DF6 29 0F                97E4 ANDA #$0F
loc_6DF8:
        ldy  #82                             ; 6DF8 A0 52                97E6 STA <<2,X
        sta  (rRX),y                         ; 6DFA 91 01
        and  #$F0                            ; 6DFC 29 F0                97E8 ANDA #$F0
        lsr  a                               ; 6DFE 4A                   97EA LSRA
        lsr  a                               ; 6DFF 4A                   97EB LSRA
        lsr  a                               ; 6E00 4A                   97EC LSRA
        tax                                  ; 6E01 AA                   97ED LDD A,U
        clc                                  ; 6E02 18
        adc  #81                             ; 6E03 69 51
        tay                                  ; 6E05 A8
        txa                                  ; 6E06 8A
        lda  (rRU),y                         ; 6E07 B1 05
        sta  rB                              ; 6E09 85 00
        dey                                  ; 6E0B 88
        lda  (rRU),y                         ; 6E0C B1 05
        ldy  #86                             ; 6E0E A0 56                97EF STD <<6,X
        sta  (rRX),y                         ; 6E10 91 01
        iny                                  ; 6E12 C8
        lda  rB                              ; 6E13 A5 00
        sta  (rRX),y                         ; 6E15 91 01
        rts                                  ; 6E17 60                   97F1 RTS

; ---- route 6: a point $30 beside the player, side by pl_facing
target_beside_player_a:
        lda  pl_x                            ; 6E18 AD 04 31             97F2 LDA pl_x
        ldx  pl_facing                       ; 6E1B AE 0D 31             97F5 LDB pl_facing
        stx  rB                              ; 6E1E 86 00
        beq  loc_6E2F                        ; 6E20 F0 0D                97F8 BEQ loc_9804
        cmp  #$40                            ; 6E22 C9 40                97FA CMPA #$40
        beq  loc_6E28                        ; 6E24 F0 02                97FC BHI loc_9800
        bcs  loc_6E2A                        ; 6E26 B0 02
loc_6E28:
        lda  #$40                            ; 6E28 A9 40                97FE LDA #$40
loc_6E2A:
        sec                                  ; 6E2A 38                   9800 SUBA #$30
        sbc  #$30                            ; 6E2B E9 30
        bra  loc_6E38                        ; 6E2D 80 09                9802 BRA loc_980C
loc_6E2F:
        cmp  #$C0                            ; 6E2F C9 C0                9804 CMPA #$C0
        bcc  loc_6E35                        ; 6E31 90 02                9806 BCS loc_980A
        lda  #$C0                            ; 6E33 A9 C0                9808 LDA #$C0
loc_6E35:
        clc                                  ; 6E35 18                   980A ADDA #$30
        adc  #$30                            ; 6E36 69 30
loc_6E38:
        ldx  pl_floor_y                      ; 6E38 AE 1B 31             980C LDB pl_floor_y
        stx  rB                              ; 6E3B 86 00
        ldy  #86                             ; 6E3D A0 56                980F STD <<6,X
        sta  (rRX),y                         ; 6E3F 91 01
        iny                                  ; 6E41 C8
        lda  rB                              ; 6E42 A5 00
        sta  (rRX),y                         ; 6E44 91 01
        rts                                  ; 6E46 60                   9811 RTS

; ---- route 7: a point $20 beside the player, opposite side
target_beside_player_b:
        lda  pl_x                            ; 6E47 AD 04 31             9812 LDA pl_x
        ldx  pl_facing                       ; 6E4A AE 0D 31             9815 LDB pl_facing
        stx  rB                              ; 6E4D 86 00
        beq  loc_6E5C                        ; 6E4F F0 0B                9818 BEQ loc_9824
        cmp  #$D0                            ; 6E51 C9 D0                981A CMPA #$D0
        bcc  loc_6E57                        ; 6E53 90 02                981C BCS loc_9820
        lda  #$D0                            ; 6E55 A9 D0                981E LDA #$D0
loc_6E57:
        clc                                  ; 6E57 18                   9820 ADDA #$20
        adc  #$20                            ; 6E58 69 20
        bra  loc_6E67                        ; 6E5A 80 0B                9822 BRA loc_982C
loc_6E5C:
        cmp  #$30                            ; 6E5C C9 30                9824 CMPA #$30
        beq  loc_6E62                        ; 6E5E F0 02                9826 BHI loc_982A
        bcs  loc_6E64                        ; 6E60 B0 02
loc_6E62:
        lda  #$30                            ; 6E62 A9 30                9828 LDA #$30
loc_6E64:
        sec                                  ; 6E64 38                   982A SUBA #$20
        sbc  #$20                            ; 6E65 E9 20
loc_6E67:
        ldx  pl_floor_y                      ; 6E67 AE 1B 31             982C LDB pl_floor_y
        stx  rB                              ; 6E6A 86 00
        ldy  #86                             ; 6E6C A0 56                982F STD <<6,X
        sta  (rRX),y                         ; 6E6E 91 01
        iny                                  ; 6E70 C8
        lda  rB                              ; 6E71 A5 00
        sta  (rRX),y                         ; 6E73 91 01
        rts                                  ; 6E75 60                   9831 RTS

; ---- unreferenced variant of route 0 (adds 6 to the route on arrival); dead code
unused_target_player:
        ldy  #87                             ; 6E76 A0 57                9832 CMPB <<7,X
        lda  rB                              ; 6E78 A5 00
        cmp  (rRX),y                         ; 6E7A D1 01
        bne  loc_6E9C                        ; 6E7C D0 1E                9834 BNE loc_9849
        lda  pl_x                            ; 6E7E AD 04 31             9836 LDA pl_x
        ldy  #86                             ; 6E81 A0 56                9839 SUBA <<6,X
        sec                                  ; 6E83 38
        sbc  (rRX),y                         ; 6E84 F1 01
        clc                                  ; 6E86 18                   983B ADDA #$10
        adc  #$10                            ; 6E87 69 10
        cmp  #$20                            ; 6E89 C9 20                983D CMPA #$20
        beq  loc_6E8F                        ; 6E8B F0 02                983F BHI loc_9849
        bcs  loc_6E9C                        ; 6E8D B0 0D
loc_6E8F:
        ldy  #82                             ; 6E8F A0 52                9841 LDA <<2,X
        lda  (rRX),y                         ; 6E91 B1 01
        clc                                  ; 6E93 18                   9843 ADDA #$06
        adc  #$06                            ; 6E94 69 06
        ldy  #82                             ; 6E96 A0 52                9845 STA <<2,X
        sta  (rRX),y                         ; 6E98 91 01
        bra  loc_6EA8                        ; 6E9A 80 0C                9847 BRA loc_984E
loc_6E9C:
        lda  pl_x                            ; 6E9C AD 04 31             9849 LDA pl_x
        ldy  #86                             ; 6E9F A0 56                984C STD <<6,X
        sta  (rRX),y                         ; 6EA1 91 01
        iny                                  ; 6EA3 C8
        lda  rB                              ; 6EA4 A5 00
        sta  (rRX),y                         ; 6EA6 91 01
loc_6EA8:
        rts                                  ; 6EA8 60                   984E RTS

; ---- set_velocity_for_dir: y speed by direction, x speed by difficulty (+5 for bosses)
set_velocity_for_dir:
        ldx  #<(enemy_vert_speed_tbl-80)     ; 6EA9 A2 85                984F LDU #enemy_vert_speed_tbl
        stx  rRU                             ; 6EAB 86 05
        ldx  #>(enemy_vert_speed_tbl-80)     ; 6EAD A2 D4
        stx  rRU+1                           ; 6EAF 86 06
        ldy  #77                             ; 6EB1 A0 4D                9852 LDA <<-3,X
        lda  (rRX),y                         ; 6EB3 B1 01
        asl  a                               ; 6EB5 0A                   9854 LSLA
        clx                                  ; 6EB6 82                   9855 LEAU A,U
        ora  #0                              ; 6EB7 09 00
        bpl  loc_6EBC                        ; 6EB9 10 01
        dex                                  ; 6EBB CA
loc_6EBC:
        clc                                  ; 6EBC 18
        adc  rRU                             ; 6EBD 65 05
        sta  rRU                             ; 6EBF 85 05
        txa                                  ; 6EC1 8A
        adc  rRU+1                           ; 6EC2 65 06
        sta  rRU+1                           ; 6EC4 85 06
        ldy  #81                             ; 6EC6 A0 51                9857 LDU ,U
        lda  (rRU),y                         ; 6EC8 B1 05
        sec                                  ; 6ECA 38
        sbc  #80                             ; 6ECB E9 50
        sta  rT                              ; 6ECD 85 09
        dey                                  ; 6ECF 88
        lda  (rRU),y                         ; 6ED0 B1 05
        sbc  #0                              ; 6ED2 E9 00
        sta  rRU+1                           ; 6ED4 85 06
        lda  rT                              ; 6ED6 A5 09
        sta  rRU                             ; 6ED8 85 05
        ldy  #81                             ; 6EDA A0 51                9859 STU ,X
        clc                                  ; 6EDC 18
        lda  rRU                             ; 6EDD A5 05
        adc  #80                             ; 6EDF 69 50
        sta  (rRX),y                         ; 6EE1 91 01
        dey                                  ; 6EE3 88
        lda  rRU+1                           ; 6EE4 A5 06
        adc  #0                              ; 6EE6 69 00
        sta  (rRX),y                         ; 6EE8 91 01
        ldx  #<(enemy_walk_speed_tbl-80)     ; 6EEA A2 7F                985B LDU #enemy_walk_speed_tbl
        stx  rRU                             ; 6EEC 86 05
        ldx  #>(enemy_walk_speed_tbl-80)     ; 6EEE A2 D6
        stx  rRU+1                           ; 6EF0 86 06
        lda  difficulty                      ; 6EF2 AD 7C 2A             985E LDA <difficulty
        ldy  #84                             ; 6EF5 A0 54                9860 LDB <<4,X
        tax                                  ; 6EF7 AA
        lda  (rRX),y                         ; 6EF8 B1 01
        sta  rB                              ; 6EFA 85 00
        sax                                  ; 6EFC 22
        ldx  rB                              ; 6EFD A6 00                9862 CMPB #$0A
        cpx  #$0A                            ; 6EFF E0 0A
        bcc  loc_6F06                        ; 6F01 90 03                9864 BCS loc_9868
        clc                                  ; 6F03 18                   9866 ADDA #$05
        adc  #$05                            ; 6F04 69 05
loc_6F06:
        cmp  #$20                            ; 6F06 C9 20                9868 CMPA #$20
        bcc  loc_6F0C                        ; 6F08 90 02                986A BCS loc_986E
        lda  #$1F                            ; 6F0A A9 1F                986C LDA #$1F
loc_6F0C:
        asl  a                               ; 6F0C 0A                   986E LSLA
        tax                                  ; 6F0D AA                   986F LDU A,U
        clc                                  ; 6F0E 18
        adc  #81                             ; 6F0F 69 51
        tay                                  ; 6F11 A8
        txa                                  ; 6F12 8A
        lda  (rRU),y                         ; 6F13 B1 05
        sec                                  ; 6F15 38
        sbc  #80                             ; 6F16 E9 50
        sta  rT                              ; 6F18 85 09
        dey                                  ; 6F1A 88
        lda  (rRU),y                         ; 6F1B B1 05
        sbc  #0                              ; 6F1D E9 00
        sta  rRU+1                           ; 6F1F 85 06
        lda  rT                              ; 6F21 A5 09
        sta  rRU                             ; 6F23 85 05
        ldy  #77                             ; 6F25 A0 4D                9871 LDA <<-3,X
        lda  (rRX),y                         ; 6F27 B1 01
        beq  loc_6F5C                        ; 6F29 F0 31                9873 BEQ loc_9882
        bit  #$01                            ; 6F2B 89 01                9875 BITA #$01
        bne  loc_6F6E                        ; 6F2D D0 3F                9877 BNE loc_9886
        clc                                  ; 6F2F 18                   9879 TFR U,D   ; direction 2: negate speed
        lda  rRU                             ; 6F30 A5 05
        adc  #80                             ; 6F32 69 50
        sta  rB                              ; 6F34 85 00
        lda  rRU+1                           ; 6F36 A5 06
        adc  #0                              ; 6F38 69 00
        eor  #$FF                            ; 6F3A 49 FF                987B COMA
        tax                                  ; 6F3C AA                   987C COMB
        lda  rB                              ; 6F3D A5 00
        eor  #$FF                            ; 6F3F 49 FF
        sta  rB                              ; 6F41 85 00
        sax                                  ; 6F43 22
        tax                                  ; 6F44 AA                   987D ADDD #$0001
        clc                                  ; 6F45 18
        lda  rB                              ; 6F46 A5 00
        adc  #<($0001)                       ; 6F48 69 01
        sta  rB                              ; 6F4A 85 00
        txa                                  ; 6F4C 8A
        adc  #>($0001)                       ; 6F4D 69 00
        tax                                  ; 6F4F AA                   9880 TFR D,U
        sec                                  ; 6F50 38
        lda  rB                              ; 6F51 A5 00
        sbc  #80                             ; 6F53 E9 50
        sta  rRU                             ; 6F55 85 05
        txa                                  ; 6F57 8A
        sbc  #0                              ; 6F58 E9 00
        sta  rRU+1                           ; 6F5A 85 06
loc_6F5C:
        ldy  #79                             ; 6F5C A0 4F                9882 STU <<-2,X
        clc                                  ; 6F5E 18
        lda  rRU                             ; 6F5F A5 05
        adc  #80                             ; 6F61 69 50
        sta  (rRX),y                         ; 6F63 91 01
        dey                                  ; 6F65 88
        lda  rRU+1                           ; 6F66 A5 06
        adc  #0                              ; 6F68 69 00
        sta  (rRX),y                         ; 6F6A 91 01
        bra  loc_6F7B                        ; 6F6C 80 0D                9884 BRA loc_988B
loc_6F6E:
        stz  rB                              ; 6F6E 64 00                9886 LDD #$0000
        lda  #>($0000)                       ; 6F70 A9 00
        ldy  #78                             ; 6F72 A0 4E                9889 STD <<-2,X
        sta  (rRX),y                         ; 6F74 91 01
        iny                                  ; 6F76 C8
        lda  rB                              ; 6F77 A5 00
        sta  (rRX),y                         ; 6F79 91 01
loc_6F7B:
        rts                                  ; 6F7B 60                   988B RTS

; ---- move_x_bounce: apply x speed, turn around at x $08 and $F8
move_x_bounce:
        ldy  #69                             ; 6F7C A0 45                988C LDD <<-$0C,X
        lda  (rRX),y                         ; 6F7E B1 01
        sta  rB                              ; 6F80 85 00
        dey                                  ; 6F82 88
        lda  (rRX),y                         ; 6F83 B1 01
        ldy  #79                             ; 6F85 A0 4F                988E ADDD <<-2,X
        tax                                  ; 6F87 AA
        clc                                  ; 6F88 18
        lda  rB                              ; 6F89 A5 00
        adc  (rRX),y                         ; 6F8B 71 01
        sta  rB                              ; 6F8D 85 00
        txa                                  ; 6F8F 8A
        dey                                  ; 6F90 88
        adc  (rRX),y                         ; 6F91 71 01
        cmp  #>($0800)                       ; 6F93 C9 08                9890 CMPD #$0800
        bne  loc_6F9B                        ; 6F95 D0 04
        ldx  rB                              ; 6F97 A6 00
        cpx  #<($0800)                       ; 6F99 E0 00
loc_6F9B:
        bcs  loc_6FD0                        ; 6F9B B0 33                9894 BCC loc_98B0
        lda  #$00                            ; 6F9D A9 00                9896 LDA #$00
        ldy  #77                             ; 6F9F A0 4D                9898 STA <<-3,X
        sta  (rRX),y                         ; 6FA1 91 01
        jsr  set_anim_from_state             ; 6FA3 20 A7 FA             989A JSR set_anim_from_state
        stz  rB                              ; 6FA6 64 00                989D LDD #$0000
        lda  #>($0000)                       ; 6FA8 A9 00
        ldy  #79                             ; 6FAA A0 4F                98A0 SUBD <<-2,X
        tax                                  ; 6FAC AA
        sec                                  ; 6FAD 38
        lda  rB                              ; 6FAE A5 00
        sbc  (rRX),y                         ; 6FB0 F1 01
        sta  rB                              ; 6FB2 85 00
        txa                                  ; 6FB4 8A
        dey                                  ; 6FB5 88
        sbc  (rRX),y                         ; 6FB6 F1 01
        ldy  #78                             ; 6FB8 A0 4E                98A2 STD <<-2,X
        sta  (rRX),y                         ; 6FBA 91 01
        iny                                  ; 6FBC C8
        lda  rB                              ; 6FBD A5 00
        sta  (rRX),y                         ; 6FBF 91 01
        cla                                  ; 6FC1 62                   98A4 CLRA
        ldy  #77                             ; 6FC2 A0 4D                98A5 STA <<-3,X
        sta  (rRX),y                         ; 6FC4 91 01
        jsr  set_anim_from_state             ; 6FC6 20 A7 FA             98A7 JSR set_anim_from_state
        jsr  set_velocity_for_dir            ; 6FC9 20 A9 6E             98AA JSR set_velocity_for_dir
        stz  rB                              ; 6FCC 64 00                98AD LDD #$0800
        lda  #>($0800)                       ; 6FCE A9 08
loc_6FD0:
        cmp  #>($F800)                       ; 6FD0 C9 F8                98B0 CMPD #$F800
        bne  loc_6FD8                        ; 6FD2 D0 04
        ldx  rB                              ; 6FD4 A6 00
        cpx  #<($F800)                       ; 6FD6 E0 00
loc_6FD8:
        bcc  loc_7010                        ; 6FD8 90 36                98B4 BLS loc_98D1
        beq  loc_7010                        ; 6FDA F0 34
        lda  #$02                            ; 6FDC A9 02                98B6 LDA #$02
        ldy  #77                             ; 6FDE A0 4D                98B8 STA <<-3,X
        sta  (rRX),y                         ; 6FE0 91 01
        jsr  set_anim_from_state             ; 6FE2 20 A7 FA             98BA JSR set_anim_from_state
        stz  rB                              ; 6FE5 64 00                98BD LDD #$0000
        lda  #>($0000)                       ; 6FE7 A9 00
        ldy  #79                             ; 6FE9 A0 4F                98C0 SUBD <<-2,X
        tax                                  ; 6FEB AA
        sec                                  ; 6FEC 38
        lda  rB                              ; 6FED A5 00
        sbc  (rRX),y                         ; 6FEF F1 01
        sta  rB                              ; 6FF1 85 00
        txa                                  ; 6FF3 8A
        dey                                  ; 6FF4 88
        sbc  (rRX),y                         ; 6FF5 F1 01
        ldy  #78                             ; 6FF7 A0 4E                98C2 STD <<-2,X
        sta  (rRX),y                         ; 6FF9 91 01
        iny                                  ; 6FFB C8
        lda  rB                              ; 6FFC A5 00
        sta  (rRX),y                         ; 6FFE 91 01
        lda  #$02                            ; 7000 A9 02                98C4 LDA #$02
        ldy  #77                             ; 7002 A0 4D                98C6 STA <<-3,X
        sta  (rRX),y                         ; 7004 91 01
        jsr  set_anim_from_state             ; 7006 20 A7 FA             98C8 JSR set_anim_from_state
        jsr  set_velocity_for_dir            ; 7009 20 A9 6E             98CB JSR set_velocity_for_dir
        stz  rB                              ; 700C 64 00                98CE LDD #$F800
        lda  #>($F800)                       ; 700E A9 F8
loc_7010:
        ldy  #68                             ; 7010 A0 44                98D1 STD <<-$0C,X
        sta  (rRX),y                         ; 7012 91 01
        iny                                  ; 7014 C8
        tax                                  ; 7015 AA
        lda  rB                              ; 7016 A5 00
        sta  (rRX),y                         ; 7018 91 01
        sax                                  ; 701A 22
        ldy  #100                            ; 701B A0 64                98D3 STD <$14,X
        sta  (rRX),y                         ; 701D 91 01
        iny                                  ; 701F C8
        lda  rB                              ; 7020 A5 00
        sta  (rRX),y                         ; 7022 91 01
        rts                                  ; 7024 60                   98D6 RTS

; ---- move_attack_pose: move both sprites, placed side by side (kick pose is horizontal)
move_attack_pose:
        ldy  #101                            ; 7025 A0 65                98D7 LDD <$14,X
        lda  (rRX),y                         ; 7027 B1 01
        sta  rB                              ; 7029 85 00
        dey                                  ; 702B 88
        lda  (rRX),y                         ; 702C B1 01
        ldy  #79                             ; 702E A0 4F                98DA ADDD <<-2,X
        tax                                  ; 7030 AA
        clc                                  ; 7031 18
        lda  rB                              ; 7032 A5 00
        adc  (rRX),y                         ; 7034 71 01
        sta  rB                              ; 7036 85 00
        txa                                  ; 7038 8A
        dey                                  ; 7039 88
        adc  (rRX),y                         ; 703A 71 01
        ldy  #100                            ; 703C A0 64                98DC STD <$14,X
        sta  (rRX),y                         ; 703E 91 01
        iny                                  ; 7040 C8
        lda  rB                              ; 7041 A5 00
        sta  (rRX),y                         ; 7043 91 01
        ldy  #77                             ; 7045 A0 4D                98DF LDA <<-3,X
        lda  (rRX),y                         ; 7047 B1 01
        beq  loc_704F                        ; 7049 F0 04                98E1 BEQ loc_98E7
        lda  #$F0                            ; 704B A9 F0                98E3 LDA #$F0
        bra  loc_7051                        ; 704D 80 02                98E5 BRA loc_98E9
loc_704F:
        lda  #$10                            ; 704F A9 10                98E7 LDA #$10
loc_7051:
        ldy  #100                            ; 7051 A0 64                98E9 ADDA <$14,X
        clc                                  ; 7053 18
        adc  (rRX),y                         ; 7054 71 01
        ldy  #68                             ; 7056 A0 44                98EC STD <<-$0C,X
        sta  (rRX),y                         ; 7058 91 01
        iny                                  ; 705A C8
        lda  rB                              ; 705B A5 00
        sta  (rRX),y                         ; 705D 91 01
        ldy  #71                             ; 705F A0 47                98EE LDD <<-$0A,X
        lda  (rRX),y                         ; 7061 B1 01
        sta  rB                              ; 7063 85 00
        dey                                  ; 7065 88
        lda  (rRX),y                         ; 7066 B1 01
        ldy  #81                             ; 7068 A0 51                98F0 ADDD ,X
        tax                                  ; 706A AA
        clc                                  ; 706B 18
        lda  rB                              ; 706C A5 00
        adc  (rRX),y                         ; 706E 71 01
        sta  rB                              ; 7070 85 00
        txa                                  ; 7072 8A
        dey                                  ; 7073 88
        adc  (rRX),y                         ; 7074 71 01
        ldy  #70                             ; 7076 A0 46                98F2 STD <<-$0A,X
        sta  (rRX),y                         ; 7078 91 01
        iny                                  ; 707A C8
        lda  rB                              ; 707B A5 00
        sta  (rRX),y                         ; 707D 91 01
        ldy  #84                             ; 707F A0 54                98F4 LDA <<4,X
        lda  (rRX),y                         ; 7081 B1 01
        cmp  #$01                            ; 7083 C9 01                98F6 CMPA #$01   ; type 1: second half sits 3 lower
        bne  loc_709D                        ; 7085 D0 16                98F8 BNE loc_9901
        ldy  #71                             ; 7087 A0 47                98FA LDD <<-$0A,X
        lda  (rRX),y                         ; 7089 B1 01
        sta  rB                              ; 708B 85 00
        dey                                  ; 708D 88
        lda  (rRX),y                         ; 708E B1 01
        tax                                  ; 7090 AA                   98FC SUBD #$0300
        sec                                  ; 7091 38
        lda  rB                              ; 7092 A5 00
        sbc  #<($0300)                       ; 7094 E9 00
        sta  rB                              ; 7096 85 00
        txa                                  ; 7098 8A
        sbc  #>($0300)                       ; 7099 E9 03
        bra  loc_70A6                        ; 709B 80 09                98FF BRA loc_9903
loc_709D:
        ldy  #71                             ; 709D A0 47                9901 LDD <<-$0A,X
        lda  (rRX),y                         ; 709F B1 01
        sta  rB                              ; 70A1 85 00
        dey                                  ; 70A3 88
        lda  (rRX),y                         ; 70A4 B1 01
loc_70A6:
        ldy  #102                            ; 70A6 A0 66                9903 STD <$16,X
        sta  (rRX),y                         ; 70A8 91 01
        iny                                  ; 70AA C8
        lda  rB                              ; 70AB A5 00
        sta  (rRX),y                         ; 70AD 91 01
        rts                                  ; 70AF 60                   9906 RTS

; ---- check_ledge: floor 5 ahead? if not, state = 2 (fall) and carry set
check_ledge:
        ldy  #70                             ; 70B0 A0 46                9907 LDA <<-$0A,X
        lda  (rRX),y                         ; 70B2 B1 01
        dec  a                               ; 70B4 3A                   9909 DECA
        ldy  #77                             ; 70B5 A0 4D                990A LDB <<-3,X
        tax                                  ; 70B7 AA
        lda  (rRX),y                         ; 70B8 B1 01
        sta  rB                              ; 70BA 85 00
        sax                                  ; 70BC 22
        beq  loc_70C5                        ; 70BD F0 06                990C BEQ loc_9912
        ldx  #$FB                            ; 70BF A2 FB                990E LDB #$FB
        stx  rB                              ; 70C1 86 00
        bra  loc_70C9                        ; 70C3 80 04                9910 BRA loc_9914
loc_70C5:
        ldx  #$05                            ; 70C5 A2 05                9912 LDB #$05
        stx  rB                              ; 70C7 86 00
loc_70C9:
        ldy  #68                             ; 70C9 A0 44                9914 ADDB <<-$0C,X
        tax                                  ; 70CB AA
        lda  rB                              ; 70CC A5 00
        clc                                  ; 70CE 18
        adc  (rRX),y                         ; 70CF 71 01
        sta  rB                              ; 70D1 85 00
        sax                                  ; 70D3 22
        jsr  find_floor_at                   ; 70D4 20 87 BF             9916 JSR find_floor_at
        bcs  loc_70E3                        ; 70D7 B0 0A                9919 BCS loc_9921
        lda  #$02                            ; 70D9 A9 02                991B LDA #$02
        ldy  #65                             ; 70DB A0 41                991D STA <<-$0F,X
        sta  (rRX),y                         ; 70DD 91 01
        eor  #$FF                            ; 70DF 49 FF                991F COMA
        sec                                  ; 70E1 38
        rts                                  ; 70E2 60                   9920 RTS
loc_70E3:
        cla                                  ; 70E3 62                   9921 CLRA
        clc                                  ; 70E4 18
        rts                                  ; 70E5 60                   9922 RTS

; ---- unreferenced: dispatch on stage_index to the sound calls listed at $E053
unused_stage_sound:
        ldx  #<(stage_tune_stub_tbl-80)      ; 70E6 A2 8D                9923 LDU #stage_tune_stub_tbl
        stx  rRU                             ; 70E8 86 05
        ldx  #>(stage_tune_stub_tbl-80)      ; 70EA A2 D4
        stx  rRU+1                           ; 70EC 86 06
        lda  stage_in_loop                   ; 70EE AD 79 2A             9926 LDA <stage_in_loop
        asl  a                               ; 70F1 0A                   9928 LSLA
        clc                                  ; 70F2 18                   9929 JMP [A,U]
        adc  #80                             ; 70F3 69 50
        tay                                  ; 70F5 A8
        lda  (rRU),y                         ; 70F6 B1 05
        sta  rJ+1                            ; 70F8 85 0C
        iny                                  ; 70FA C8
        lda  (rRU),y                         ; 70FB B1 05
        sta  rJ                              ; 70FD 85 0B
        jmp  (rJ+$2000)                      ; 70FF 6C 0B 20

; ---- check_enemy_player_hits: apply hit flags to enemies; else test contact with player
check_enemy_player_hits:
        ldx  #<(enemy_ix-80)                 ; 7102 A2 60                992B LDX #enemy_ix
        stx  rRX                             ; 7104 86 01
        ldx  #>(enemy_ix-80)                 ; 7106 A2 31
        stx  rRX+1                           ; 7108 86 02
        ldx  #$03                            ; 710A A2 03                992E LDB #$03
        stx  rB                              ; 710C 86 00
        lda  boss_round                      ; 710E AD 98 2A             9930 LDA <boss_round
        bne  loc_7117                        ; 7111 D0 04                9932 BNE loc_9936
        ldx  #$05                            ; 7113 A2 05                9934 LDB #$05   ; bosses are excluded from this loop
        stx  rB                              ; 7115 86 00
loc_7117:
        ldx  rB                              ; 7117 A6 00                9936 STB <tmp_50
        stx  tmp_50                          ; 7119 8E 50 2A
contact_loop:
        ldy  #65                             ; 711C A0 41                9938 LDA <<-$0F,X
        lda  (rRX),y                         ; 711E B1 01
        cmp  #$07                            ; 7120 C9 07                993A CMPA #$07
        bcc  loc_7127                        ; 7122 90 03                993C LBCC contact_next
        jmp  contact_next                    ; 7124 4C C2 72
loc_7127:
        ldy  #64                             ; 7127 A0 40                9940 LDA <<-$10,X
        lda  (rRX),y                         ; 7129 B1 01
        bne  loc_7130                        ; 712B D0 03                9942 LBEQ contact_next
        jmp  contact_next                    ; 712D 4C C2 72
loc_7130:
        ldy  #88                             ; 7130 A0 58                9946 LDA <<8,X
        lda  (rRX),y                         ; 7132 B1 01
        cmp  #$FF                            ; 7134 C9 FF                9948 CMPA #$FF   ; $FF: cannot be hit
        bne  loc_713B                        ; 7136 D0 03                994A LBEQ contact_next
        jmp  contact_next                    ; 7138 4C C2 72
loc_713B:
        bit  #$C0                            ; 713B 89 C0                994E BITA #$C0   ; bits 6-7: enemy has been hit
        beq  loc_7142                        ; 713D F0 03                9950 BNE enemy_take_hit
        jmp  enemy_take_hit                  ; 713F 4C F3 71
loc_7142:
        ldy  #120                            ; 7142 A0 78                9952 LDA <$28,X
        lda  (rRX),y                         ; 7144 B1 01
        ldy  #88                             ; 7146 A0 58                9955 STA <<8,X
        sta  (rRX),y                         ; 7148 91 01
        cmp  #$FF                            ; 714A C9 FF                9957 CMPA #$FF
        bne  loc_7151                        ; 714C D0 03                9959 LBEQ contact_next
        jmp  contact_next                    ; 714E 4C C2 72
loc_7151:
        bit  #$C0                            ; 7151 89 C0                995D BITA #$C0
        beq  loc_7158                        ; 7153 F0 03                995F BNE enemy_take_hit
        jmp  enemy_take_hit                  ; 7155 4C F3 71
loc_7158:
        bit  #$02                            ; 7158 89 02                9961 BITA #$02
        beq  loc_715F                        ; 715A F0 03                9963 LBNE contact_next
        jmp  contact_next                    ; 715C 4C C2 72
loc_715F:
        lda  pl_airborne                     ; 715F AD 13 31             9967 LDA pl_airborne   ; no contact damage while pl_airborne is set
        beq  loc_7167                        ; 7162 F0 03                996A LBNE contact_next
        jmp  contact_next                    ; 7164 4C C2 72
loc_7167:
        ldy  #68                             ; 7167 A0 44                996E LDA <<-$0C,X
        lda  (rRX),y                         ; 7169 B1 01
        sec                                  ; 716B 38                   9970 SUBA pl_x
        sbc  pl_x                            ; 716C ED 04 31
        clc                                  ; 716F 18                   9973 ADDA #$08
        adc  #$08                            ; 7170 69 08
        cmp  #$10                            ; 7172 C9 10                9975 CMPA #$10
        beq  loc_717B                        ; 7174 F0 05                9977 LBHI loc_9A3E
        bcc  loc_717B                        ; 7176 90 03
        jmp  loc_72D8                        ; 7178 4C D8 72
loc_717B:
        ldy  #70                             ; 717B A0 46                997B LDA <<-$0A,X
        lda  (rRX),y                         ; 717D B1 01
        sec                                  ; 717F 38                   997D SUBA pl_y
        sbc  pl_y                            ; 7180 ED 06 31
        clc                                  ; 7183 18                   9980 ADDA #$08
        adc  #$08                            ; 7184 69 08
        cmp  #$1C                            ; 7186 C9 1C                9982 CMPA #$1C
        beq  loc_718F                        ; 7188 F0 05                9984 LBHI contact_next
        bcc  loc_718F                        ; 718A 90 03
        jmp  contact_next                    ; 718C 4C C2 72
loc_718F:
        stz  pl_knock_left                   ; 718F 9C 11 31             9988 CLR pl_knock_left
        lda  pl_x                            ; 7192 AD 04 31             998B LDA pl_x
        ldy  #68                             ; 7195 A0 44                998E CMPA <<-$0C,X
        cmp  (rRX),y                         ; 7197 D1 01
        bcs  loc_719E                        ; 7199 B0 03                9990 BCC loc_9995
        inc  pl_knock_left                   ; 719B EE 11 31             9992 INC pl_knock_left
loc_719E:
        ldx  contact_lock                    ; 719E AE 32 30             9995 TST contact_lock
        beq  loc_71A6                        ; 71A1 F0 03                9998 LBNE loc_9A3D   ; one hit at a time
        jmp  loc_72D7                        ; 71A3 4C D7 72
loc_71A6:
        stz  pl_action                       ; 71A6 9C 1A 31             999C CLR pl_action
        inc  contact_lock                    ; 71A9 EE 32 30             999F INC contact_lock
        lda  #$F0                            ; 71AC A9 F0                99A2 LDA #$F0
        ldx  pl_x                            ; 71AE AE 04 31             99A4 LDB pl_x
        stx  rB                              ; 71B1 86 00
        ldy  #68                             ; 71B3 A0 44                99A7 CMPB <<-$0C,X
        tax                                  ; 71B5 AA
        lda  rB                              ; 71B6 A5 00
        cmp  (rRX),y                         ; 71B8 D1 01
        sax                                  ; 71BA 22
        bmi  loc_71BF                        ; 71BB 30 02                99A9 BMI loc_99AD
        lda  #$10                            ; 71BD A9 10                99AB LDA #$10
loc_71BF:
        ldy  #86                             ; 71BF A0 56                99AD STA <<6,X   ; retreat target just beside the player
        sta  (rRX),y                         ; 71C1 91 01
        ldy  #85                             ; 71C3 A0 55                99AF LDB <<5,X
        lda  (rRX),y                         ; 71C5 B1 01
        sta  rB                              ; 71C7 85 00
        lda  pl_x                            ; 71C9 AD 04 31             99B1 LDA pl_x
        cmp  #$28                            ; 71CC C9 28                99B4 CMPA #$28
        bcc  loc_71D4                        ; 71CE 90 04                99B6 BCS loc_99BC
        cmp  #$D8                            ; 71D0 C9 D8                99B8 CMPA #$D8
        bcc  loc_71E7                        ; 71D2 90 13                99BA BCS loc_99C4
loc_71D4:
        ldx  #$60                            ; 71D4 A2 60                99BC LDB #$60
        stx  rB                              ; 71D6 86 00
        ldy  #87                             ; 71D8 A0 57                99BE CMPB <<7,X
        lda  rB                              ; 71DA A5 00
        cmp  (rRX),y                         ; 71DC D1 01
        bne  loc_71E7                        ; 71DE D0 07                99C0 BNE loc_99C4
        lda  rB                              ; 71E0 A5 00                99C2 ADDB #$40
        clc                                  ; 71E2 18
        adc  #$40                            ; 71E3 69 40
        sta  rB                              ; 71E5 85 00
loc_71E7:
        ldy  #87                             ; 71E7 A0 57                99C4 STB <<7,X
        lda  rB                              ; 71E9 A5 00
        sta  (rRX),y                         ; 71EB 91 01
        jsr  player_take_hit                 ; 71ED 20 DF A0             99C6 JSR player_take_hit   ; player hit
        jmp  loc_72D7                        ; 71F0 4C D7 72             99C9 BRA loc_9A3D
enemy_take_hit:
        ldy  #88                             ; 71F3 A0 58                99CB LDA <<8,X
        lda  (rRX),y                         ; 71F5 B1 01
        ldy  #120                            ; 71F7 A0 78                99CD STA <$28,X
        sta  (rRX),y                         ; 71F9 91 01
        ldy  #65                             ; 71FB A0 41                99D0 LDA <<-$0F,X
        lda  (rRX),y                         ; 71FD B1 01
        cmp  #$04                            ; 71FF C9 04                99D2 CMPA #$04
        bne  loc_7206                        ; 7201 D0 03                99D4 BEQ contact_next
        jmp  contact_next                    ; 7203 4C C2 72
loc_7206:
        cmp  #$05                            ; 7206 C9 05                99D6 CMPA #$05
        bne  loc_720D                        ; 7208 D0 03                99D8 BEQ contact_next
        jmp  contact_next                    ; 720A 4C C2 72
loc_720D:
        cmp  #$06                            ; 720D C9 06                99DA CMPA #$06
        bne  loc_7214                        ; 720F D0 03                99DC BEQ contact_next
        jmp  contact_next                    ; 7211 4C C2 72
loc_7214:
        ldy  #88                             ; 7214 A0 58                99DE LDA <<8,X
        lda  (rRX),y                         ; 7216 B1 01
        ldx  #<($0500-80)                    ; 7218 A2 B0                99E0 LDU #$0500
        stx  rRU                             ; 721A 86 05
        ldx  #>($0500-80)                    ; 721C A2 04
        stx  rRU+1                           ; 721E 86 06
        bit  #$20                            ; 7220 89 20                99E3 BITA #$20   ; bit5: knocked to the left
        beq  loc_722C                        ; 7222 F0 08                99E5 BEQ loc_99EA
        ldx  #<($FB00-80)                    ; 7224 A2 B0                99E7 LDU #$FB00
        stx  rRU                             ; 7226 86 05
        ldx  #>($FB00-80)                    ; 7228 A2 FA
        stx  rRU+1                           ; 722A 86 06
loc_722C:
        ldy  #79                             ; 722C A0 4F                99EA STU <<-2,X
        tax                                  ; 722E AA
        clc                                  ; 722F 18
        lda  rRU                             ; 7230 A5 05
        adc  #80                             ; 7232 69 50
        sta  (rRX),y                         ; 7234 91 01
        dey                                  ; 7236 88
        lda  rRU+1                           ; 7237 A5 06
        adc  #0                              ; 7239 69 00
        sta  (rRX),y                         ; 723B 91 01
        sax                                  ; 723D 22
        ldx  #<($0300-80)                    ; 723E A2 B0                99EC LDU #$0300
        stx  rRU                             ; 7240 86 05
        ldx  #>($0300-80)                    ; 7242 A2 02
        stx  rRU+1                           ; 7244 86 06
        ldy  #81                             ; 7246 A0 51                99EF STU ,X
        tax                                  ; 7248 AA
        clc                                  ; 7249 18
        lda  rRU                             ; 724A A5 05
        adc  #80                             ; 724C 69 50
        sta  (rRX),y                         ; 724E 91 01
        dey                                  ; 7250 88
        lda  rRU+1                           ; 7251 A5 06
        adc  #0                              ; 7253 69 00
        sta  (rRX),y                         ; 7255 91 01
        sax                                  ; 7257 22
        ldx  #$04                            ; 7258 A2 04                99F1 LDB #$04
        stx  rB                              ; 725A 86 00
        bit  #$80                            ; 725C 89 80                99F3 BITA #$80   ; bit7: arc knock-back (state 5) instead of straight (state 4)
        beq  loc_7283                        ; 725E F0 23                99F5 BEQ loc_9A0A
        stz  rB                              ; 7260 64 00                99F7 LDD #$0300
        lda  #>($0300)                       ; 7262 A9 03
        ldy  #80                             ; 7264 A0 50                99FA STD ,X
        sta  (rRX),y                         ; 7266 91 01
        iny                                  ; 7268 C8
        lda  rB                              ; 7269 A5 00
        sta  (rRX),y                         ; 726B 91 01
        ldy  #78                             ; 726D A0 4E                99FC LDA <<-2,X
        lda  (rRX),y                         ; 726F B1 01
        bmi  loc_7278                        ; 7271 30 05                99FE BMI loc_9A04
        sec                                  ; 7273 38                   9A00 SUBA #$03
        sbc  #$03                            ; 7274 E9 03
        bra  loc_727B                        ; 7276 80 03                9A02 BRA loc_9A06
loc_7278:
        clc                                  ; 7278 18                   9A04 ADDA #$03
        adc  #$03                            ; 7279 69 03
loc_727B:
        ldy  #78                             ; 727B A0 4E                9A06 STA <<-2,X
        sta  (rRX),y                         ; 727D 91 01
        ldx  #$05                            ; 727F A2 05                9A08 LDB #$05
        stx  rB                              ; 7281 86 00
loc_7283:
        ldy  #65                             ; 7283 A0 41                9A0A STB <<-$0F,X
        lda  rB                              ; 7285 A5 00
        sta  (rRX),y                         ; 7287 91 01
        ldy  #89                             ; 7289 A0 59                9A0C CLR <<9,X
        cla                                  ; 728B 62
        sta  (rRX),y                         ; 728C 91 01
        ldx  #$03                            ; 728E A2 03                9A0E LDB #$03
        stx  rB                              ; 7290 86 00
        lda  boss_round                      ; 7292 AD 98 2A             9A10 LDA <boss_round
        cmp  #$01                            ; 7295 C9 01                9A12 CMPA #$01
        beq  loc_729D                        ; 7297 F0 04                9A14 BEQ loc_9A18
        ldx  #$05                            ; 7299 A2 05                9A16 LDB #$05
        stx  rB                              ; 729B 86 00
loc_729D:
        ldx  rB                              ; 729D A6 00                9A18 CMPB <enemies_left
        cpx  enemies_left                    ; 729F EC 87 2A
        bcs  loc_72A7                        ; 72A2 B0 03                9A1A BCC loc_9A1F
        inc  spawn_pending                   ; 72A4 EE 66 30             9A1C INC spawn_pending   ; queue a replacement if enough enemies remain
loc_72A7:
        lda  enemies_left                    ; 72A7 AD 87 2A             9A1F LDA <enemies_left
        beq  loc_72BB                        ; 72AA F0 0F                9A21 BEQ loc_9A2F
        dec  enemies_left                    ; 72AC CE 87 2A             9A23 DEC <enemies_left   ; one fewer enemy to defeat
        bne  loc_72BB                        ; 72AF D0 0A                9A25 BNE loc_9A2F
        lda  stage_phase                     ; 72B1 AD 9A 2A             9A27 LDA <stage_phase
        bne  loc_72BB                        ; 72B4 D0 05                9A29 BNE loc_9A2F
        lda  #$80                            ; 72B6 A9 80                9A2B LDA #$80   ; first wave gone: start run_boss_intro
        sta  midstage_timer                  ; 72B8 8D C8 2A             9A2D STA <midstage_timer
loc_72BB:
        ldx  #$03                            ; 72BB A2 03                9A2F LDB #$03
        stx  rB                              ; 72BD 86 00
        jsr  set_anim_from_type              ; 72BF 20 AD FA             9A31 JSR set_anim_from_type   ; type animation 3 (knocked)
contact_next:
        tax                                  ; 72C2 AA                   9A34 LEAX <$40,X
        clc                                  ; 72C3 18
        lda  rRX                             ; 72C4 A5 01
        adc  #64                             ; 72C6 69 40
        sta  rRX                             ; 72C8 85 01
        bcc  loc_72CE                        ; 72CA 90 02
        inc  rRX+1                           ; 72CC E6 02
loc_72CE:
        txa                                  ; 72CE 8A
        dec  tmp_50                          ; 72CF CE 50 2A             9A37 DEC <tmp_50
        beq  loc_72D7                        ; 72D2 F0 03                9A39 LBNE contact_loop
        jmp  contact_loop                    ; 72D4 4C 1C 71
loc_72D7:
        rts                                  ; 72D7 60                   9A3D RTS
loc_72D8:
        ldy  #91                             ; 72D8 A0 5B                9A3E CLR <<$0B,X
        cla                                  ; 72DA 62
        sta  (rRX),y                         ; 72DB 91 01
        bra  contact_next                    ; 72DD 80 E3                9A40 BRA contact_next

; ---- check_boss_attack_hit: hit box chosen by boss_state and facing
check_boss_attack_hit:
        lda  boss_round                      ; 72DF AD 98 2A             9A42 LDA <boss_round
        cmp  #$01                            ; 72E2 C9 01                9A44 CMPA #$01
        bne  loc_72D7                        ; 72E4 D0 F1                9A46 BNE loc_9A3D
        lda  pl_airborne                     ; 72E6 AD 13 31             9A48 LDA pl_airborne
        bne  loc_72D7                        ; 72E9 D0 EC                9A4B LBNE loc_9A3D
        lda  boss_state                      ; 72EB AD A1 32             9A4F LDA boss_state
        cmp  #$06                            ; 72EE C9 06                9A52 CMPA #$06   ; states above 6 have no hit box
        beq  loc_72F4                        ; 72F0 F0 02                9A54 BHI loc_9A3D
        bcs  loc_72D7                        ; 72F2 B0 E3
loc_72F4:
        ldx  boss_dir                        ; 72F4 AE AD 32             9A56 LDB boss_dir
        stx  rB                              ; 72F7 86 00
        beq  loc_72FE                        ; 72F9 F0 03                9A59 BEQ loc_9A5D
        clc                                  ; 72FB 18                   9A5B ADDA #$07   ; second half of the table is for the other facing
        adc  #$07                            ; 72FC 69 07
loc_72FE:
        ldx  #<(boss_ctl_ix-80)              ; 72FE A2 60                9A5D LDX #boss_ctl_ix
        stx  rRX                             ; 7300 86 01
        ldx  #>(boss_ctl_ix-80)              ; 7302 A2 32
        stx  rRX+1                           ; 7304 86 02
        ldx  #<(boss_hit_check_tbl-80)       ; 7306 A2 97                9A60 LDU #boss_hit_check_tbl
        stx  rRU                             ; 7308 86 05
        ldx  #>(boss_hit_check_tbl-80)       ; 730A A2 D4
        stx  rRU+1                           ; 730C 86 06
        asl  a                               ; 730E 0A                   9A63 LSLA
        clc                                  ; 730F 18                   9A64 JSR [A,U]
        adc  #80                             ; 7310 69 50
        tay                                  ; 7312 A8
        lda  (rRU),y                         ; 7313 B1 05
        sta  rJ+1                            ; 7315 85 0C
        iny                                  ; 7317 C8
        lda  (rRU),y                         ; 7318 B1 05
        sta  rJ                              ; 731A 85 0B
        jsr  rcall_J                         ; 731C 20 98 E2
        bcc  loc_72D7                        ; 731F 90 B6                9A66 BCC loc_9A3D
        stz  pl_knock_left                   ; 7321 9C 11 31             9A68 CLR pl_knock_left
        lda  pl_x                            ; 7324 AD 04 31             9A6B LDA pl_x
        ldy  #68                             ; 7327 A0 44                9A6E CMPA <<-$0C,X
        cmp  (rRX),y                         ; 7329 D1 01
        bcs  loc_7330                        ; 732B B0 03                9A70 BCC loc_9A75
        inc  pl_knock_left                   ; 732D EE 11 31             9A72 INC pl_knock_left
loc_7330:
        ldx  contact_lock                    ; 7330 AE 32 30             9A75 TST contact_lock
        bne  loc_72D7                        ; 7333 D0 A2                9A78 LBNE loc_9A3D
        stz  pl_action                       ; 7335 9C 1A 31             9A7C CLR pl_action
        inc  contact_lock                    ; 7338 EE 32 30             9A7F INC contact_lock
        jmp  player_take_hit                 ; 733B 4C DF A0             9A82 JMP player_take_hit   ; player hit

; ---- hit box tests (X = boss control record): carry set = player touched
hitbox_body:
        ldy  #68                             ; 733E A0 44                9A85 LDA <<-$0C,X
        lda  (rRX),y                         ; 7340 B1 01
        sec                                  ; 7342 38                   9A87 SUBA #$08
        sbc  #$08                            ; 7343 E9 08
        sec                                  ; 7345 38                   9A89 SUBA pl_x
        sbc  pl_x                            ; 7346 ED 04 31
        clc                                  ; 7349 18                   9A8C ADDA #$12
        adc  #$12                            ; 734A 69 12
        cmp  #$1F                            ; 734C C9 1F                9A8E CMPA #$1F
        beq  loc_7352                        ; 734E F0 02                9A90 BHI loc_9A9F
        bcs  loc_7367                        ; 7350 B0 15
loc_7352:
        ldy  #70                             ; 7352 A0 46                9A92 LDA <<-$0A,X
        lda  (rRX),y                         ; 7354 B1 01
        sec                                  ; 7356 38                   9A94 SUBA pl_y
        sbc  pl_y                            ; 7357 ED 06 31
        clc                                  ; 735A 18                   9A97 ADDA #$08
        adc  #$08                            ; 735B 69 08
        cmp  #$18                            ; 735D C9 18                9A99 CMPA #$18
        beq  loc_7363                        ; 735F F0 02                9A9B BHI loc_9A9F
        bcs  loc_7367                        ; 7361 B0 04
loc_7363:
        eor  #$FF                            ; 7363 49 FF                9A9D COMA
        sec                                  ; 7365 38
        rts                                  ; 7366 60                   9A9E RTS
loc_7367:
        cla                                  ; 7367 62                   9A9F CLRA
        clc                                  ; 7368 18
        rts                                  ; 7369 60                   9AA0 RTS
hitbox_body_or_limb:
        ldy  #68                             ; 736A A0 44                9AA1 LDA <<-$0C,X
        lda  (rRX),y                         ; 736C B1 01
        sec                                  ; 736E 38                   9AA3 SUBA #$08
        sbc  #$08                            ; 736F E9 08
        sec                                  ; 7371 38                   9AA5 SUBA pl_x
        sbc  pl_x                            ; 7372 ED 04 31
        clc                                  ; 7375 18                   9AA8 ADDA #$14
        adc  #$14                            ; 7376 69 14
        cmp  #$28                            ; 7378 C9 28                9AAA CMPA #$28
        beq  loc_737E                        ; 737A F0 02                9AAC BHI loc_9AB9
        bcs  loc_738F                        ; 737C B0 11
loc_737E:
        ldy  #70                             ; 737E A0 46                9AAE LDA <<-$0A,X
        lda  (rRX),y                         ; 7380 B1 01
        sec                                  ; 7382 38                   9AB0 SUBA pl_y
        sbc  pl_y                            ; 7383 ED 06 31
        clc                                  ; 7386 18                   9AB3 ADDA #$08
        adc  #$08                            ; 7387 69 08
        cmp  #$18                            ; 7389 C9 18                9AB5 CMPA #$18
        bcc  loc_73C4                        ; 738B 90 37                9AB7 BLS loc_9ADC
        beq  loc_73C4                        ; 738D F0 35
loc_738F:
        ldy  #128                            ; 738F A0 80                9AB9 LDA <$30,X
        lda  (rRX),y                         ; 7391 B1 01
        beq  loc_73C8                        ; 7393 F0 33                9ABC BEQ loc_9ADE
        ldy  #132                            ; 7395 A0 84                9ABE LDA <$34,X
        lda  (rRX),y                         ; 7397 B1 01
        sec                                  ; 7399 38                   9AC1 SUBA #$08
        sbc  #$08                            ; 739A E9 08
        ldy  #77                             ; 739C A0 4D                9AC3 LDB <<-3,X
        tax                                  ; 739E AA
        lda  (rRX),y                         ; 739F B1 01
        sta  rB                              ; 73A1 85 00
        sax                                  ; 73A3 22
        beq  loc_73A9                        ; 73A4 F0 03                9AC5 BEQ loc_9AC9
        clc                                  ; 73A6 18                   9AC7 ADDA #$10
        adc  #$10                            ; 73A7 69 10
loc_73A9:
        sec                                  ; 73A9 38                   9AC9 SUBA pl_x
        sbc  pl_x                            ; 73AA ED 04 31
        clc                                  ; 73AD 18                   9ACC ADDA #$10
        adc  #$10                            ; 73AE 69 10
        cmp  #$20                            ; 73B0 C9 20                9ACE CMPA #$20
        beq  loc_73B6                        ; 73B2 F0 02                9AD0 BHI loc_9ADE
        bcs  loc_73C8                        ; 73B4 B0 12
loc_73B6:
        ldy  #134                            ; 73B6 A0 86                9AD2 LDA <$36,X
        lda  (rRX),y                         ; 73B8 B1 01
        sec                                  ; 73BA 38                   9AD5 SUBA pl_y
        sbc  pl_y                            ; 73BB ED 06 31
        cmp  #$18                            ; 73BE C9 18                9AD8 CMPA #$18
        beq  loc_73C4                        ; 73C0 F0 02                9ADA BHI loc_9ADE
        bcs  loc_73C8                        ; 73C2 B0 04
loc_73C4:
        eor  #$FF                            ; 73C4 49 FF                9ADC COMA
        sec                                  ; 73C6 38
        rts                                  ; 73C7 60                   9ADD RTS
loc_73C8:
        cla                                  ; 73C8 62                   9ADE CLRA
        clc                                  ; 73C9 18
        rts                                  ; 73CA 60                   9ADF RTS
hitbox_wide:
        ldy  #68                             ; 73CB A0 44                9AE0 LDA <<-$0C,X
        lda  (rRX),y                         ; 73CD B1 01
        sec                                  ; 73CF 38                   9AE2 SUBA #$08
        sbc  #$08                            ; 73D0 E9 08
        sec                                  ; 73D2 38                   9AE4 SUBA pl_x
        sbc  pl_x                            ; 73D3 ED 04 31
        clc                                  ; 73D6 18                   9AE7 ADDA #$18
        adc  #$18                            ; 73D7 69 18
        cmp  #$30                            ; 73D9 C9 30                9AE9 CMPA #$30
        beq  loc_73DF                        ; 73DB F0 02                9AEB LBHI loc_9AFE
        bcs  loc_73F4                        ; 73DD B0 15
loc_73DF:
        ldy  #70                             ; 73DF A0 46                9AEF LDA <<-$0A,X
        lda  (rRX),y                         ; 73E1 B1 01
        sec                                  ; 73E3 38                   9AF1 SUBA pl_y
        sbc  pl_y                            ; 73E4 ED 06 31
        clc                                  ; 73E7 18                   9AF4 ADDA #$08
        adc  #$08                            ; 73E8 69 08
        cmp  #$10                            ; 73EA C9 10                9AF6 CMPA #$10
        beq  loc_73F0                        ; 73EC F0 02                9AF8 LBHI loc_9AFE
        bcs  loc_73F4                        ; 73EE B0 04
loc_73F0:
        eor  #$FF                            ; 73F0 49 FF                9AFC COMA
        sec                                  ; 73F2 38
        rts                                  ; 73F3 60                   9AFD RTS
loc_73F4:
        cla                                  ; 73F4 62                   9AFE CLRA
        clc                                  ; 73F5 18
        rts                                  ; 73F6 60                   9AFF RTS
hitbox_medium_wide:
        ldy  #68                             ; 73F7 A0 44                9B00 LDA <<-$0C,X
        lda  (rRX),y                         ; 73F9 B1 01
        sec                                  ; 73FB 38                   9B02 SUBA #$08
        sbc  #$08                            ; 73FC E9 08
        sec                                  ; 73FE 38                   9B04 SUBA pl_x
        sbc  pl_x                            ; 73FF ED 04 31
        clc                                  ; 7402 18                   9B07 ADDA #$17
        adc  #$17                            ; 7403 69 17
        cmp  #$2E                            ; 7405 C9 2E                9B09 CMPA #$2E
        beq  loc_740B                        ; 7407 F0 02                9B0B LBHI loc_9B1E
        bcs  loc_7420                        ; 7409 B0 15
loc_740B:
        ldy  #70                             ; 740B A0 46                9B0F LDA <<-$0A,X
        lda  (rRX),y                         ; 740D B1 01
        sec                                  ; 740F 38                   9B11 SUBA pl_y
        sbc  pl_y                            ; 7410 ED 06 31
        clc                                  ; 7413 18                   9B14 ADDA #$08
        adc  #$08                            ; 7414 69 08
        cmp  #$18                            ; 7416 C9 18                9B16 CMPA #$18
        beq  loc_741C                        ; 7418 F0 02                9B18 LBHI loc_9B1E
        bcs  loc_7420                        ; 741A B0 04
loc_741C:
        eor  #$FF                            ; 741C 49 FF                9B1C COMA
        sec                                  ; 741E 38
        rts                                  ; 741F 60                   9B1D RTS
loc_7420:
        cla                                  ; 7420 62                   9B1E CLRA
        clc                                  ; 7421 18
        rts                                  ; 7422 60                   9B1F RTS
hitbox_one_side:
        ldy  #68                             ; 7423 A0 44                9B20 LDA <<-$0C,X
        lda  (rRX),y                         ; 7425 B1 01
        sec                                  ; 7427 38                   9B22 SUBA #$08
        sbc  #$08                            ; 7428 E9 08
        sec                                  ; 742A 38                   9B24 SUBA pl_x
        sbc  pl_x                            ; 742B ED 04 31
        clc                                  ; 742E 18                   9B27 ADDA #$0D
        adc  #$0D                            ; 742F 69 0D
        cmp  #$1E                            ; 7431 C9 1E                9B29 CMPA #$1E
        beq  loc_7437                        ; 7433 F0 02                9B2B LBHI loc_9B3E
        bcs  loc_744C                        ; 7435 B0 15
loc_7437:
        ldy  #70                             ; 7437 A0 46                9B2F LDA <<-$0A,X
        lda  (rRX),y                         ; 7439 B1 01
        sec                                  ; 743B 38                   9B31 SUBA pl_y
        sbc  pl_y                            ; 743C ED 06 31
        clc                                  ; 743F 18                   9B34 ADDA #$08
        adc  #$08                            ; 7440 69 08
        cmp  #$18                            ; 7442 C9 18                9B36 CMPA #$18
        beq  loc_7448                        ; 7444 F0 02                9B38 LBHI loc_9B3E
        bcs  loc_744C                        ; 7446 B0 04
loc_7448:
        eor  #$FF                            ; 7448 49 FF                9B3C COMA
        sec                                  ; 744A 38
        rts                                  ; 744B 60                   9B3D RTS
loc_744C:
        cla                                  ; 744C 62                   9B3E CLRA
        clc                                  ; 744D 18
        rts                                  ; 744E 60                   9B3F RTS
hitbox_long_side:
        ldy  #68                             ; 744F A0 44                9B40 LDA <<-$0C,X
        lda  (rRX),y                         ; 7451 B1 01
        sec                                  ; 7453 38                   9B42 SUBA #$08
        sbc  #$08                            ; 7454 E9 08
        sec                                  ; 7456 38                   9B44 SUBA pl_x
        sbc  pl_x                            ; 7457 ED 04 31
        clc                                  ; 745A 18                   9B47 ADDA #$18
        adc  #$18                            ; 745B 69 18
        cmp  #$2B                            ; 745D C9 2B                9B49 CMPA #$2B
        beq  loc_7463                        ; 745F F0 02                9B4B LBHI loc_9B5E
        bcs  loc_7478                        ; 7461 B0 15
loc_7463:
        ldy  #70                             ; 7463 A0 46                9B4F LDA <<-$0A,X
        lda  (rRX),y                         ; 7465 B1 01
        sec                                  ; 7467 38                   9B51 SUBA pl_y
        sbc  pl_y                            ; 7468 ED 06 31
        clc                                  ; 746B 18                   9B54 ADDA #$08
        adc  #$08                            ; 746C 69 08
        cmp  #$18                            ; 746E C9 18                9B56 CMPA #$18
        beq  loc_7474                        ; 7470 F0 02                9B58 LBHI loc_9B5E
        bcs  loc_7478                        ; 7472 B0 04
loc_7474:
        eor  #$FF                            ; 7474 49 FF                9B5C COMA
        sec                                  ; 7476 38
        rts                                  ; 7477 60                   9B5D RTS
loc_7478:
        cla                                  ; 7478 62                   9B5E CLRA
        clc                                  ; 7479 18
        rts                                  ; 747A 60                   9B5F RTS
