; enemies - banks 1-5 at $4000-$DFFF, starts at $5ED1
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
        jsr  check_enemy_player_hits         ; 5ED1 20 0A 71             90AF JSR check_enemy_player_hits
        jsr  update_hazards                  ; 5ED4 20 29 61             90B2 JSR update_hazards
        lda  boss_round                      ; 5ED7 AD 98 2A             90B5 LDA <boss_round
        cmp  #$01                            ; 5EDA C9 01                90B7 CMPA #$01   ; boss fight only: test boss attack against the player
        bne  loc_5EE1                        ; 5EDC D0 03                90B9 BNE loc_90BE
        jsr  check_boss_attack_hit           ; 5EDE 20 E7 72             90BB JSR check_boss_attack_hit
loc_5EE1:
        ldx  #<(enemy_ix-80)                 ; 5EE1 A2 60                90BE LDX #enemy_ix
        stx  rRX                             ; 5EE3 86 01
        ldx  #>(enemy_ix-80)                 ; 5EE5 A2 31
        stx  rRX+1                           ; 5EE7 86 02
        ldx  #$04                            ; 5EE9 A2 04                90C1 LDB #$04
        stx  rB                              ; 5EEB 86 00
        lda  boss_round                      ; 5EED AD 98 2A             90C3 LDA <boss_round
        bne  enemy_update_loop               ; 5EF0 D0 04                90C5 BNE enemy_update_loop
        ldx  #$05                            ; 5EF2 A2 05                90C7 LDB #$05   ; 5 slots normally, 4 in a boss fight (the 4th is the boss body)
        stx  rB                              ; 5EF4 86 00
enemy_update_loop:
        ldy  #64                             ; 5EF6 A0 40                90C9 LDA <<-$10,X
        lda  (rRX),y                         ; 5EF8 B1 01
        beq  enemy_update_next               ; 5EFA F0 52                90CB BEQ enemy_update_next
        ldy  #65                             ; 5EFC A0 41                90CD LDA <<-$0F,X
        lda  (rRX),y                         ; 5EFE B1 01
        cmp  #$04                            ; 5F00 C9 04                90CF CMPA #$04   ; state 4: knocked flying
        bne  loc_5F13                        ; 5F02 D0 0F                90D1 BNE loc_90DC
        ldx  rB                              ; 5F04 A6 00                90D3 STB <slot_loop_count
        stx  slot_loop_count                 ; 5F06 8E 5F 2A
        jsr  actor_knocked_out               ; 5F09 20 8B 68             90D5 JSR actor_knocked_out
        ldx  slot_loop_count                 ; 5F0C AE 5F 2A             90D8 LDB <slot_loop_count
        stx  rB                              ; 5F0F 86 00
        bra  enemy_update_next               ; 5F11 80 3B                90DA BRA enemy_update_next
loc_5F13:
        cmp  #$10                            ; 5F13 C9 10                90DC CMPA #$10   ; states $10+ are timed poses
        bcs  enemy_timed_pose                ; 5F15 B0 49                90DE BCC enemy_timed_pose
        cmp  #$07                            ; 5F17 C9 07                90E0 CMPA #$07   ; states 7-$0F are not updated here
        bcs  enemy_update_next               ; 5F19 B0 33                90E2 BCC enemy_update_next
        cmp  #$05                            ; 5F1B C9 05                90E4 CMPA #$05   ; state 5: knocked in an arc
        bne  loc_5F2E                        ; 5F1D D0 0F                90E6 BNE loc_90F1
        ldx  rB                              ; 5F1F A6 00                90E8 STB <slot_loop_count
        stx  slot_loop_count                 ; 5F21 8E 5F 2A
        jsr  actor_knocked_out               ; 5F24 20 8B 68             90EA JSR actor_knocked_out
        ldx  slot_loop_count                 ; 5F27 AE 5F 2A             90ED LDB <slot_loop_count
        stx  rB                              ; 5F2A 86 00
        bra  enemy_update_next               ; 5F2C 80 20                90EF BRA enemy_update_next
loc_5F2E:
        cmp  #$06                            ; 5F2E C9 06                90F1 CMPA #$06   ; state 6
        bne  loc_5F41                        ; 5F30 D0 0F                90F3 BNE loc_90FE
        ldx  rB                              ; 5F32 A6 00                90F5 STB <slot_loop_count
        stx  slot_loop_count                 ; 5F34 8E 5F 2A
        jsr  actor_slide                     ; 5F37 20 8E 6B             90F7 JSR actor_slide
        ldx  slot_loop_count                 ; 5F3A AE 5F 2A             90FA LDB <slot_loop_count
        stx  rB                              ; 5F3D 86 00
        bra  enemy_update_next               ; 5F3F 80 0D                90FC BRA enemy_update_next
loc_5F41:
        ldx  rB                              ; 5F41 A6 00                90FE STB <slot_loop_count
        stx  slot_loop_count                 ; 5F43 8E 5F 2A
        jsr  update_actor                    ; 5F46 20 57 60             9100 JSR update_actor
        ldx  slot_loop_count                 ; 5F49 AE 5F 2A             9103 LDB <slot_loop_count
        stx  rB                              ; 5F4C 86 00
enemy_update_next:
        tax                                  ; 5F4E AA                   9105 LEAX <$40,X
        clc                                  ; 5F4F 18
        lda  rRX                             ; 5F50 A5 01
        adc  #64                             ; 5F52 69 40
        sta  rRX                             ; 5F54 85 01
        bcc  loc_5F5A                        ; 5F56 90 02
        inc  rRX+1                           ; 5F58 E6 02
loc_5F5A:
        txa                                  ; 5F5A 8A
        dec  rB                              ; 5F5B C6 00                9108 DECB
        bne  enemy_update_loop               ; 5F5D D0 97                9109 LBNE enemy_update_loop
loc_5F5F:
        rts                                  ; 5F5F 60                   910D RTS
enemy_timed_pose:
        ldx  rB                              ; 5F60 A6 00                910E PSHS B
        phx                                  ; 5F62 DA
        ldy  #88                             ; 5F63 A0 58                9110 LDA <<8,X
        lda  (rRX),y                         ; 5F65 B1 01
        and  #$C0                            ; 5F67 29 C0                9112 ANDA #$C0
        bne  loc_5F74                        ; 5F69 D0 09                9114 BNE loc_911A   ; a hit ends the pose immediately
        ldy  #90                             ; 5F6B A0 5A                9116 DEC <<$0A,X
        lda  (rRX),y                         ; 5F6D B1 01
        dec  a                               ; 5F6F 3A
        sta  (rRX),y                         ; 5F70 91 01
        bne  loc_5F9C                        ; 5F72 D0 28                9118 BNE loc_9128
loc_5F74:
        ldy  #65                             ; 5F74 A0 41                911A LDA <<-$0F,X
        lda  (rRX),y                         ; 5F76 B1 01
        sec                                  ; 5F78 38                   911C SUBA #$10
        sbc  #$10                            ; 5F79 E9 10
        asl  a                               ; 5F7B 0A                   911E LSLA
        ldx  #<(enemy_attack_state_tbl-80)   ; 5F7C A2 CA                911F LDU #enemy_attack_state_tbl   ; table of pose-end handlers for states $10-$13
        stx  rRU                             ; 5F7E 86 05
        ldx  #>(enemy_attack_state_tbl-80)   ; 5F80 A2 D3
        stx  rRU+1                           ; 5F82 86 06
        clc                                  ; 5F84 18                   9122 JSR [A,U]
        adc  #80                             ; 5F85 69 50
        tay                                  ; 5F87 A8
        lda  (rRU),y                         ; 5F88 B1 05
        sta  rJ+1                            ; 5F8A 85 0C
        iny                                  ; 5F8C C8
        lda  (rRU),y                         ; 5F8D B1 05
        sta  rJ                              ; 5F8F 85 0B
        jsr  rcall_J                         ; 5F91 20 98 E2
        ldy  #92                             ; 5F94 A0 5C                9124 LDA <<$0C,X   ; restore the saved state
        lda  (rRX),y                         ; 5F96 B1 01
        ldy  #65                             ; 5F98 A0 41                9126 STA <<-$0F,X
        sta  (rRX),y                         ; 5F9A 91 01
loc_5F9C:
        ldy  #65                             ; 5F9C A0 41                9128 LDA <<-$0F,X
        lda  (rRX),y                         ; 5F9E B1 01
        cmp  #$10                            ; 5FA0 C9 10                912A CMPA #$10   ; only state $10 animates while waiting
        bne  loc_5FB4                        ; 5FA2 D0 10                912C BNE loc_913C
        ldy  #84                             ; 5FA4 A0 54                912E LDA <<4,X
        lda  (rRX),y                         ; 5FA6 B1 01
        cmp  #$0A                            ; 5FA8 C9 0A                9130 CMPA #$0A   ; types $0A+ are bosses (4-sprite animation)
        bcs  loc_5FB1                        ; 5FAA B0 05                9132 BCC loc_9139
        jsr  step_anim_2sprite               ; 5FAC 20 0C FB             9134 JSR step_anim_2sprite
        bra  loc_5FB4                        ; 5FAF 80 03                9137 BRA loc_913C
loc_5FB1:
        jsr  step_anim_4sprite               ; 5FB1 20 D5 FB             9139 JSR step_anim_4sprite
loc_5FB4:
        plx                                  ; 5FB4 FA                   913C PULS B
        stx  rB                              ; 5FB5 86 00
        bra  enemy_update_next               ; 5FB7 80 95                913E BRA enemy_update_next

; ---- state $10 end: activate the linked object (pointer at +$36) if on screen
pose_end_launch_object:
        ldy  #119                            ; 5FB9 A0 77                9140 LDU <$26,X
        lda  (rRX),y                         ; 5FBB B1 01
        sec                                  ; 5FBD 38
        sbc  #80                             ; 5FBE E9 50
        sta  rRU                             ; 5FC0 85 05
        dey                                  ; 5FC2 88
        lda  (rRX),y                         ; 5FC3 B1 01
        sbc  #0                              ; 5FC5 E9 00
        sta  rRU+1                           ; 5FC7 85 06
        ldy  #86                             ; 5FC9 A0 56                9143 LDA <<6,U
        lda  (rRU),y                         ; 5FCB B1 05
        beq  pose_end_turn                   ; 5FCD F0 1D                9145 BEQ pose_end_turn
        ldy  #86                             ; 5FCF A0 56                9147 CLR <<6,U
        cla                                  ; 5FD1 62
        sta  (rRU),y                         ; 5FD2 91 05
        ldy  #68                             ; 5FD4 A0 44                9149 LDA <<-$0C,U
        lda  (rRU),y                         ; 5FD6 B1 05
        clc                                  ; 5FD8 18                   914B ADDA #$10
        adc  #$10                            ; 5FD9 69 10
        cmp  #$20                            ; 5FDB C9 20                914D CMPA #$20
        bcc  pose_end_turn                   ; 5FDD 90 0D                914F BCS pose_end_turn
        ldy  #64                             ; 5FDF A0 40                9151 INC <<-$10,U
        lda  (rRU),y                         ; 5FE1 B1 05
        inc  a                               ; 5FE3 1A
        sta  (rRU),y                         ; 5FE4 91 05
        jsr  set_anim_from_state             ; 5FE6 20 A7 FA             9153 JSR set_anim_from_state
        jsr  snd_sfx_16                      ; 5FE9 20 45 F9             9156 JSR snd_sfx_16

; ---- state $11 end: turn pause before a jump, nothing to do
pose_end_turn:
        rts                                  ; 5FEC 60                   9159 RTS

; ---- state $12 end: jump-kick wind-up done; set kick pose (type 7 has its own)
pose_end_jump_kick:
        lda  #$01                            ; 5FED A9 01                915A LDA #$01
        ldy  #84                             ; 5FEF A0 54                915C LDB <<4,X
        tax                                  ; 5FF1 AA
        lda  (rRX),y                         ; 5FF2 B1 01
        sta  rB                              ; 5FF4 85 00
        sax                                  ; 5FF6 22
        ldx  rB                              ; 5FF7 A6 00                915E CMPB #$07
        cpx  #$07                            ; 5FF9 E0 07
        bne  loc_5FFF                        ; 5FFB D0 02                9160 BNE loc_9164
        lda  #$03                            ; 5FFD A9 03                9162 LDA #$03
loc_5FFF:
        ldy  #77                             ; 5FFF A0 4D                9164 LDB <<-3,X
        tax                                  ; 6001 AA
        lda  (rRX),y                         ; 6002 B1 01
        sta  rB                              ; 6004 85 00
        sax                                  ; 6006 22
        jsr  set_anim                        ; 6007 20 B1 FA             9166 JSR set_anim
        jsr  move_attack_pose                ; 600A 20 2D 70             9169 JSR move_attack_pose
        rts                                  ; 600D 60                   916C RTS

; ---- state $13 end: flying-kick wind-up done; kick pose and lift off the floor
pose_end_flying_kick:
        lda  #$02                            ; 600E A9 02                916D LDA #$02
        ldy  #84                             ; 6010 A0 54                916F LDB <<4,X
        tax                                  ; 6012 AA
        lda  (rRX),y                         ; 6013 B1 01
        sta  rB                              ; 6015 85 00
        sax                                  ; 6017 22
        ldx  rB                              ; 6018 A6 00                9171 CMPB #$07
        cpx  #$07                            ; 601A E0 07
        bne  loc_6020                        ; 601C D0 02                9173 BNE loc_9177
        lda  #$04                            ; 601E A9 04                9175 LDA #$04
loc_6020:
        ldy  #77                             ; 6020 A0 4D                9177 LDB <<-3,X
        tax                                  ; 6022 AA
        lda  (rRX),y                         ; 6023 B1 01
        sta  rB                              ; 6025 85 00
        sax                                  ; 6027 22
        jsr  set_anim                        ; 6028 20 B1 FA             9179 JSR set_anim
        ldy  #70                             ; 602B A0 46                917C LDA <<-$0A,X
        lda  (rRX),y                         ; 602D B1 01
        ldx  difficulty                      ; 602F AE 7C 2A             917E LDB <difficulty
        stx  rB                              ; 6032 86 00
        ldx  rB                              ; 6034 A6 00                9180 CMPB #$10   ; from difficulty $10 the kick starts higher on every other frame
        cpx  #$10                            ; 6036 E0 10
        bcc  loc_604C                        ; 6038 90 12                9182 BCS loc_918C
        ldx  frame_count_lo                  ; 603A AE 20 2A             9184 LDB <frame_count_lo
        stx  rB                              ; 603D 86 00
        tax                                  ; 603F AA                   9186 ANDB #$01
        lda  rB                              ; 6040 A5 00
        and  #$01                            ; 6042 29 01
        sta  rB                              ; 6044 85 00
        sax                                  ; 6046 22
        bne  loc_604C                        ; 6047 D0 03                9188 BNE loc_918C
        clc                                  ; 6049 18                   918A ADDA #$10
        adc  #$10                            ; 604A 69 10
loc_604C:
        clc                                  ; 604C 18                   918C ADDA #$08
        adc  #$08                            ; 604D 69 08
        ldy  #70                             ; 604F A0 46                918E STA <<-$0A,X
        sta  (rRX),y                         ; 6051 91 01
        jsr  move_attack_pose                ; 6053 20 2D 70             9190 JSR move_attack_pose
        rts                                  ; 6056 60                   9193 RTS

; ---- update_actor: regular enemy, or boss body when +$13 >= $0A
update_actor:
        ldy  #83                             ; 6057 A0 53                9194 LDA <<3,X
        lda  (rRX),y                         ; 6059 B1 01
        cmp  #$0A                            ; 605B C9 0A                9196 CMPA #$0A
        bcc  update_enemy                    ; 605D 90 2F                9198 BCS update_enemy
        ldy  #129                            ; 605F A0 81                919A LDA <$31,X   ; X+$31 here is boss_state
        lda  (rRX),y                         ; 6061 B1 01
        cmp  #$07                            ; 6063 C9 07                919D CMPA #$07   ; state 7: boss hurt
        bne  loc_606A                        ; 6065 D0 03                919F LBEQ boss_st_hurt
        jmp  boss_st_hurt                    ; 6067 4C 30 4D
loc_606A:
        cmp  #$08                            ; 606A C9 08                91A3 CMPA #$08   ; state 8: boss defeated
        bne  loc_6071                        ; 606C D0 03                91A5 LBEQ run_boss_state
        jmp  run_boss_state                  ; 606E 4C 46 49
loc_6071:
        jsr  update_boss_logic               ; 6071 20 3A 49             91A9 JSR update_boss_logic
        ldx  #<(boss_body_ix-80)             ; 6074 A2 20                91AC LDX #boss_body_ix
        stx  rRX                             ; 6076 86 01
        ldx  #>(boss_body_ix-80)             ; 6078 A2 32
        stx  rRX+1                           ; 607A 86 02
        ldy  #130                            ; 607C A0 82                91AF LDA <$32,X   ; boss_in_range: stand and attack instead of walking
        lda  (rRX),y                         ; 607E B1 01
        beq  loc_6085                        ; 6080 F0 03                91B2 LBNE loc_910D
        jmp  loc_5F5F                        ; 6082 4C 5F 5F
loc_6085:
        jsr  move_actor                      ; 6085 20 91 60             91B6 JSR move_actor
        jsr  place_boss_sprites              ; 6088 20 98 45             91B9 JSR place_boss_sprites
        jmp  step_anim_4sprite               ; 608B 4C D5 FB             91BC JMP step_anim_4sprite
update_enemy:
        jsr  step_anim_2sprite               ; 608E 20 0C FB             91BF JSR step_anim_2sprite

; ---- move_actor: AI target, then walk (state 0) or airborne handling
move_actor:
        jsr  check_target_reached            ; 6091 20 FB 6B             91C2 JSR check_target_reached
        ldy  #65                             ; 6094 A0 41                91C5 LDA <<-$0F,X
        lda  (rRX),y                         ; 6096 B1 01
        beq  loc_609D                        ; 6098 F0 03                91C7 LBNE actor_airborne
        jmp  actor_airborne                  ; 609A 4C 11 62
loc_609D:
        jsr  move_x_bounce                   ; 609D 20 84 6F             91CB JSR move_x_bounce
        jsr  check_ledge                     ; 60A0 20 B8 70             91CE JSR check_ledge   ; walked off a ledge: hop off with x speed +-$100
        bcc  loc_60E5                        ; 60A3 90 40                91D1 BCC loc_91E6
        ldx  #<($0100-80)                    ; 60A5 A2 B0                91D3 LDU #$0100
        stx  rRU                             ; 60A7 86 05
        ldx  #>($0100-80)                    ; 60A9 A2 00
        stx  rRU+1                           ; 60AB 86 06
        ldy  #77                             ; 60AD A0 4D                91D6 LDA <<-3,X
        lda  (rRX),y                         ; 60AF B1 01
        beq  loc_60BB                        ; 60B1 F0 08                91D8 BEQ loc_91DD
        ldx  #<($FF00-80)                    ; 60B3 A2 B0                91DA LDU #$FF00   ; constant -$0100, not an address
        stx  rRU                             ; 60B5 86 05
        ldx  #>($FF00-80)                    ; 60B7 A2 FE
        stx  rRU+1                           ; 60B9 86 06
loc_60BB:
        ldy  #79                             ; 60BB A0 4F                91DD STU <<-2,X
        clc                                  ; 60BD 18
        lda  rRU                             ; 60BE A5 05
        adc  #80                             ; 60C0 69 50
        sta  (rRX),y                         ; 60C2 91 01
        dey                                  ; 60C4 88
        lda  rRU+1                           ; 60C5 A5 06
        adc  #0                              ; 60C7 69 00
        sta  (rRX),y                         ; 60C9 91 01
        ldx  #<($0280-80)                    ; 60CB A2 30                91DF LDU #$0280
        stx  rRU                             ; 60CD 86 05
        ldx  #>($0280-80)                    ; 60CF A2 02
        stx  rRU+1                           ; 60D1 86 06
        ldy  #81                             ; 60D3 A0 51                91E2 STU ,X
        clc                                  ; 60D5 18
        lda  rRU                             ; 60D6 A5 05
        adc  #80                             ; 60D8 69 50
        sta  (rRX),y                         ; 60DA 91 01
        dey                                  ; 60DC 88
        lda  rRU+1                           ; 60DD A5 06
        adc  #0                              ; 60DF 69 00
        sta  (rRX),y                         ; 60E1 91 01
        bra  loc_6128                        ; 60E3 80 43                91E4 BRA loc_920E
loc_60E5:
        jsr  check_attack                    ; 60E5 20 5A 63             91E6 JSR check_attack   ; may start an attack (carry set)
        bcs  loc_6128                        ; 60E8 B0 3E                91E9 BCS loc_920E
        jsr  choose_direction                ; 60EA 20 58 6C             91EB JSR choose_direction
        ldy  #77                             ; 60ED A0 4D                91EE CMPB <<-3,X
        lda  rB                              ; 60EF A5 00
        cmp  (rRX),y                         ; 60F1 D1 01
        beq  loc_6128                        ; 60F3 F0 33                91F0 BEQ loc_920E
        ldy  #77                             ; 60F5 A0 4D                91F2 STB <<-3,X
        lda  rB                              ; 60F7 A5 00
        sta  (rRX),y                         ; 60F9 91 01
        jsr  set_anim_from_state             ; 60FB 20 A7 FA             91F4 JSR set_anim_from_state
        jsr  set_velocity_for_dir            ; 60FE 20 B1 6E             91F7 JSR set_velocity_for_dir
        ldy  #77                             ; 6101 A0 4D                91FA LDB <<-3,X
        lda  (rRX),y                         ; 6103 B1 01
        sta  rB                              ; 6105 85 00
        lda  rB                              ; 6107 A5 00                91FC BITB #$01   ; new direction is vertical: state 1 after a $10-frame pause (state $11)
        and  #$01                            ; 6109 29 01
        beq  loc_6128                        ; 610B F0 1B                91FE BEQ loc_920E
        ldy  #65                             ; 610D A0 41                9200 INC <<-$0F,X
        lda  (rRX),y                         ; 610F B1 01
        inc  a                               ; 6111 1A
        sta  (rRX),y                         ; 6112 91 01
        ldy  #65                             ; 6114 A0 41                9202 LDA <<-$0F,X
        lda  (rRX),y                         ; 6116 B1 01
        ldy  #92                             ; 6118 A0 5C                9204 STA <<$0C,X
        sta  (rRX),y                         ; 611A 91 01
        lda  #$10                            ; 611C A9 10                9206 LDA #$10
        ldy  #90                             ; 611E A0 5A                9208 STA <<$0A,X
        sta  (rRX),y                         ; 6120 91 01
        lda  #$11                            ; 6122 A9 11                920A LDA #$11
        ldy  #65                             ; 6124 A0 41                920C STA <<-$0F,X
        sta  (rRX),y                         ; 6126 91 01
loc_6128:
        rts                                  ; 6128 60                   920E RTS

; ---- update_hazards: records $3320 and $3340. Type 8 flies a wave and, when over the
; player, releases the next record; type 9 is carried until released, then falls.
update_hazards:
        lda  boss_round                      ; 6129 AD 98 2A             920F LDA <boss_round
        bne  loc_6136                        ; 612C D0 08                9211 BNE loc_9217
        lda  enemies_left                    ; 612E AD 87 2A             9213 LDA <enemies_left
        bne  loc_6136                        ; 6131 D0 03                9215 BEQ loc_9265
        jmp  loc_61B9                        ; 6133 4C B9 61
loc_6136:
        ldx  #<(hazard_ix-80)                ; 6136 A2 E0                9217 LDX #hazard_ix
        stx  rRX                             ; 6138 86 01
        ldx  #>(hazard_ix-80)                ; 613A A2 32
        stx  rRX+1                           ; 613C 86 02
        ldx  #$02                            ; 613E A2 02                921A LDB #$02
        stx  rB                              ; 6140 86 00
hazard_loop:
        ldy  #64                             ; 6142 A0 40                921C LDA <<-$10,X
        lda  (rRX),y                         ; 6144 B1 01
        beq  hazard_next                     ; 6146 F0 60                921E BEQ hazard_next
        ldy  #68                             ; 6148 A0 44                9220 LDA <<-$0C,X
        lda  (rRX),y                         ; 614A B1 01
        clc                                  ; 614C 18                   9222 ADDA #$08
        adc  #$08                            ; 614D 69 08
        cmp  #$10                            ; 614F C9 10                9224 CMPA #$10   ; remove when it reaches the screen edge
        bcs  loc_615E                        ; 6151 B0 0B                9226 BCC loc_922F
        cla                                  ; 6153 62                   9228 CLRA
        ldy  #64                             ; 6154 A0 40                9229 STA <<-$10,X
        sta  (rRX),y                         ; 6156 91 01
        ldy  #65                             ; 6158 A0 41                922B STA <<-$0F,X
        sta  (rRX),y                         ; 615A 91 01
        bra  hazard_next                     ; 615C 80 4A                922D BRA hazard_next
loc_615E:
        ldy  #84                             ; 615E A0 54                922F LDA <<4,X
        lda  (rRX),y                         ; 6160 B1 01
        cmp  #$09                            ; 6162 C9 09                9231 CMPA #$09
        beq  update_dropped_object           ; 6164 F0 54                9233 BEQ update_dropped_object
        cmp  #$08                            ; 6166 C9 08                9235 CMPA #$08
        bne  hazard_next                     ; 6168 D0 3E                9237 BNE hazard_next
        ldy  #65                             ; 616A A0 41                9239 LDA <<-$0F,X   ; state non-zero: still carrying
        lda  (rRX),y                         ; 616C B1 01
        beq  loc_6198                        ; 616E F0 28                923B BEQ loc_9255
        ldy  #68                             ; 6170 A0 44                923D LDA <<-$0C,X
        lda  (rRX),y                         ; 6172 B1 01
        clc                                  ; 6174 18                   923F ADDA #$18
        adc  #$18                            ; 6175 69 18
        cmp  #$30                            ; 6177 C9 30                9241 CMPA #$30
        bcc  loc_6198                        ; 6179 90 1D                9243 BCS loc_9255
        lda  pl_x                            ; 617B AD 04 31             9245 LDA pl_x   ; release when within 8 of the player's x
        ldy  #68                             ; 617E A0 44                9248 SUBA <<-$0C,X
        sec                                  ; 6180 38
        sbc  (rRX),y                         ; 6181 F1 01
        clc                                  ; 6183 18                   924A ADDA #$08
        adc  #$08                            ; 6184 69 08
        cmp  #$10                            ; 6186 C9 10                924C CMPA #$10
        beq  loc_618C                        ; 6188 F0 02                924E BHI loc_9255
        bcs  loc_6198                        ; 618A B0 0C
loc_618C:
        ldy  #65                             ; 618C A0 41                9250 CLR <<-$0F,X
        cla                                  ; 618E 62
        sta  (rRX),y                         ; 618F 91 01
        ldy  #97                             ; 6191 A0 61                9252 INC <$11,X   ; set the state of the other record: it starts falling
        lda  (rRX),y                         ; 6193 B1 01
        inc  a                               ; 6195 1A
        sta  (rRX),y                         ; 6196 91 01
loc_6198:
        ldx  rB                              ; 6198 A6 00                9255 STB <slot_loop_count
        stx  slot_loop_count                 ; 619A 8E 5F 2A
        jsr  step_anim_1sprite               ; 619D 20 CC FC             9257 JSR step_anim_1sprite
        jsr  update_wave_flight              ; 61A0 20 9D 47             925A JSR update_wave_flight
        ldx  slot_loop_count                 ; 61A3 AE 5F 2A             925D LDB <slot_loop_count
        stx  rB                              ; 61A6 86 00
hazard_next:
        tax                                  ; 61A8 AA                   925F LEAX <$20,X
        clc                                  ; 61A9 18
        lda  rRX                             ; 61AA A5 01
        adc  #32                             ; 61AC 69 20
        sta  rRX                             ; 61AE 85 01
        bcc  loc_61B4                        ; 61B0 90 02
        inc  rRX+1                           ; 61B2 E6 02
loc_61B4:
        txa                                  ; 61B4 8A
        dec  rB                              ; 61B5 C6 00                9262 DECB
        bne  hazard_loop                     ; 61B7 D0 89                9263 BNE hazard_loop
loc_61B9:
        rts                                  ; 61B9 60                   9265 RTS
update_dropped_object:
        ldy  #89                             ; 61BA A0 59                9266 LDA <<9,X
        lda  (rRX),y                         ; 61BC B1 01
        bne  loc_6210                        ; 61BE D0 50                9268 BNE loc_928D
        ldy  #65                             ; 61C0 A0 41                926A LDA <<-$0F,X
        lda  (rRX),y                         ; 61C2 B1 01
        bne  loc_61DB                        ; 61C4 D0 15                926C BNE loc_927C
        ldy  #36                             ; 61C6 A0 24                926E LDA <-$2C,X   ; state 0: follow the carrier record, 12 below it
        lda  (rRX),y                         ; 61C8 B1 01
        ldy  #68                             ; 61CA A0 44                9271 STA <<-$0C,X
        sta  (rRX),y                         ; 61CC 91 01
        ldy  #38                             ; 61CE A0 26                9273 LDA <-$2A,X
        lda  (rRX),y                         ; 61D0 B1 01
        sec                                  ; 61D2 38                   9276 SUBA #$0C
        sbc  #$0C                            ; 61D3 E9 0C
        ldy  #70                             ; 61D5 A0 46                9278 STA <<-$0A,X
        sta  (rRX),y                         ; 61D7 91 01
        bra  loc_6210                        ; 61D9 80 35                927A BRA loc_928D
loc_61DB:
        jsr  step_anim_1sprite               ; 61DB 20 CC FC             927C JSR step_anim_1sprite
        ldy  #71                             ; 61DE A0 47                927F LDD <<-$0A,X
        lda  (rRX),y                         ; 61E0 B1 01
        sta  rB                              ; 61E2 85 00
        dey                                  ; 61E4 88
        lda  (rRX),y                         ; 61E5 B1 01
        ldy  #81                             ; 61E7 A0 51                9281 ADDD ,X
        tax                                  ; 61E9 AA
        clc                                  ; 61EA 18
        lda  rB                              ; 61EB A5 00
        adc  (rRX),y                         ; 61ED 71 01
        sta  rB                              ; 61EF 85 00
        txa                                  ; 61F1 8A
        dey                                  ; 61F2 88
        adc  (rRX),y                         ; 61F3 71 01
        ldy  #70                             ; 61F5 A0 46                9283 STD <<-$0A,X
        sta  (rRX),y                         ; 61F7 91 01
        iny                                  ; 61F9 C8
        tax                                  ; 61FA AA
        lda  rB                              ; 61FB A5 00
        sta  (rRX),y                         ; 61FD 91 01
        sax                                  ; 61FF 22
        cmp  #$08                            ; 6200 C9 08                9285 CMPA #$08   ; gone when it reaches the bottom
        beq  loc_6206                        ; 6202 F0 02                9287 BHI loc_928D
        bcs  loc_6210                        ; 6204 B0 0A
loc_6206:
        ldy  #64                             ; 6206 A0 40                9289 CLR <<-$10,X
        cla                                  ; 6208 62
        sta  (rRX),y                         ; 6209 91 01
        ldy  #65                             ; 620B A0 41                928B CLR <<-$0F,X
        cla                                  ; 620D 62
        sta  (rRX),y                         ; 620E 91 01
loc_6210:
        rts                                  ; 6210 60                   928D RTS
actor_airborne:
        ldy  #65                             ; 6211 A0 41                928E LDA <<-$0F,X
        lda  (rRX),y                         ; 6213 B1 01
        cmp  #$03                            ; 6215 C9 03                9290 CMPA #$03   ; state 3: attack flight, by attack style
        bne  loc_621C                        ; 6217 D0 03                9292 LBEQ actor_attack_air
        jmp  actor_attack_air                ; 6219 4C 27 66
loc_621C:
        jsr  move_x_bounce                   ; 621C 20 84 6F             9296 JSR move_x_bounce
        ldy  #71                             ; 621F A0 47                9299 LDD <<-$0A,X
        lda  (rRX),y                         ; 6221 B1 01
        sta  rB                              ; 6223 85 00
        dey                                  ; 6225 88
        lda  (rRX),y                         ; 6226 B1 01
        ldy  #81                             ; 6228 A0 51                929B ADDD ,X
        tax                                  ; 622A AA
        clc                                  ; 622B 18
        lda  rB                              ; 622C A5 00
        adc  (rRX),y                         ; 622E 71 01
        sta  rB                              ; 6230 85 00
        txa                                  ; 6232 8A
        dey                                  ; 6233 88
        adc  (rRX),y                         ; 6234 71 01
        ldy  #70                             ; 6236 A0 46                929D STD <<-$0A,X
        sta  (rRX),y                         ; 6238 91 01
        iny                                  ; 623A C8
        tax                                  ; 623B AA
        lda  rB                              ; 623C A5 00
        sta  (rRX),y                         ; 623E 91 01
        sax                                  ; 6240 22
        clc                                  ; 6241 18                   929F ADDA #$10
        adc  #$10                            ; 6242 69 10
        ldy  #102                            ; 6244 A0 66                92A1 STD <$16,X
        sta  (rRX),y                         ; 6246 91 01
        iny                                  ; 6248 C8
        tax                                  ; 6249 AA
        lda  rB                              ; 624A A5 00
        sta  (rRX),y                         ; 624C 91 01
        sax                                  ; 624E 22
        cmp  #$F8                            ; 624F C9 F8                92A4 CMPA #$F8   ; fell out of the bottom: relaunch upward from height 0
        bcc  loc_62A8                        ; 6251 90 55                92A6 BLS loc_92D2
        beq  loc_62A8                        ; 6253 F0 53
        stz  rB                              ; 6255 64 00                92A8 LDD #$0400
        lda  #>($0400)                       ; 6257 A9 04
        ldy  #80                             ; 6259 A0 50                92AB STD ,X
        sta  (rRX),y                         ; 625B 91 01
        iny                                  ; 625D C8
        lda  rB                              ; 625E A5 00
        sta  (rRX),y                         ; 6260 91 01
        ldy  #70                             ; 6262 A0 46                92AD CLR <<-$0A,X
        cla                                  ; 6264 62
        sta  (rRX),y                         ; 6265 91 01
        lda  #$10                            ; 6267 A9 10                92AF LDA #$10
        ldy  #102                            ; 6269 A0 66                92B1 STA <$16,X
        sta  (rRX),y                         ; 626B 91 01
        ldy  #79                             ; 626D A0 4F                92B4 LDD <<-2,X
        lda  (rRX),y                         ; 626F B1 01
        sta  rB                              ; 6271 85 00
        dey                                  ; 6273 88
        lda  (rRX),y                         ; 6274 B1 01
        tax                                  ; 6276 AA
        ora  rB                              ; 6277 05 00
        sax                                  ; 6279 22
        bne  loc_6299                        ; 627A D0 1D                92B6 BNE loc_92C8
        ldy  #68                             ; 627C A0 44                92B8 LDA <<-$0C,X
        lda  (rRX),y                         ; 627E B1 01
        cmp  #$80                            ; 6280 C9 80                92BA CMPA #$80
        beq  loc_6286                        ; 6282 F0 02                92BC BHI loc_92C3
        bcs  loc_628C                        ; 6284 B0 06
loc_6286:
        stz  rB                              ; 6286 64 00                92BE LDD #$0100
        lda  #>($0100)                       ; 6288 A9 01
        bra  loc_6290                        ; 628A 80 04                92C1 BRA loc_92C6
loc_628C:
        stz  rB                              ; 628C 64 00                92C3 LDD #$FF00
        lda  #>($FF00)                       ; 628E A9 FF
loc_6290:
        ldy  #78                             ; 6290 A0 4E                92C6 STD <<-2,X
        sta  (rRX),y                         ; 6292 91 01
        iny                                  ; 6294 C8
        lda  rB                              ; 6295 A5 00
        sta  (rRX),y                         ; 6297 91 01
loc_6299:
        lda  #$20                            ; 6299 A9 20                92C8 LDA #$20
        ldy  #85                             ; 629B A0 55                92CA STA <<5,X
        sta  (rRX),y                         ; 629D 91 01
        lda  #$02                            ; 629F A9 02                92CC LDA #$02
        ldy  #65                             ; 62A1 A0 41                92CE STA <<-$0F,X
        sta  (rRX),y                         ; 62A3 91 01
        jmp  loc_6359                        ; 62A5 4C 59 63             92D0 BRA loc_9324
loc_62A8:
        ldy  #81                             ; 62A8 A0 51                92D2 LDD ,X   ; gravity: -$30 rising, -$38 falling, terminal speed -$400
        lda  (rRX),y                         ; 62AA B1 01
        sta  rB                              ; 62AC 85 00
        dey                                  ; 62AE 88
        lda  (rRX),y                         ; 62AF B1 01
        ora  #0                              ; 62B1 09 00
        bmi  loc_62C2                        ; 62B3 30 0D                92D4 BMI loc_92DB
        tax                                  ; 62B5 AA                   92D6 SUBD #$0030
        sec                                  ; 62B6 38
        lda  rB                              ; 62B7 A5 00
        sbc  #<($0030)                       ; 62B9 E9 30
        sta  rB                              ; 62BB 85 00
        txa                                  ; 62BD 8A
        sbc  #>($0030)                       ; 62BE E9 00
        bra  loc_62DB                        ; 62C0 80 19                92D9 BRA loc_92E7
loc_62C2:
        tax                                  ; 62C2 AA                   92DB SUBD #$0038
        sec                                  ; 62C3 38
        lda  rB                              ; 62C4 A5 00
        sbc  #<($0038)                       ; 62C6 E9 38
        sta  rB                              ; 62C8 85 00
        txa                                  ; 62CA 8A
        sbc  #>($0038)                       ; 62CB E9 00
        cmp  #>($FC00)                       ; 62CD C9 FC                92DE CMPD #$FC00
        bne  loc_62D5                        ; 62CF D0 04
        ldx  rB                              ; 62D1 A6 00
        cpx  #<($FC00)                       ; 62D3 E0 00
loc_62D5:
        bcs  loc_62DB                        ; 62D5 B0 04                92E2 BCC loc_92E7
        stz  rB                              ; 62D7 64 00                92E4 LDD #$FC00
        lda  #>($FC00)                       ; 62D9 A9 FC
loc_62DB:
        ldy  #80                             ; 62DB A0 50                92E7 STD ,X
        sta  (rRX),y                         ; 62DD 91 01
        iny                                  ; 62DF C8
        tax                                  ; 62E0 AA
        lda  rB                              ; 62E1 A5 00
        sta  (rRX),y                         ; 62E3 91 01
        sax                                  ; 62E5 22
        ora  #0                              ; 62E6 09 00
        bne  loc_62F0                        ; 62E8 D0 06
        ldx  rB                              ; 62EA A6 00
        beq  loc_62F0                        ; 62EC F0 02
        ldx  #1                              ; 62EE A2 01
loc_62F0:
        beq  loc_62F4                        ; 62F0 F0 02                92E9 BEQ loc_92ED
        bpl  loc_6359                        ; 62F2 10 65                92EB BPL loc_9324
loc_62F4:
        jsr  find_floor_for_object           ; 62F4 20 83 BF             92ED JSR find_floor_for_object   ; landing test against the platform list
        bcc  loc_6359                        ; 62F7 90 60                92F0 BCC loc_9324
        ldy  #65                             ; 62F9 A0 41                92F2 LDB <<-$0F,X
        tax                                  ; 62FB AA
        lda  (rRX),y                         ; 62FC B1 01
        sta  rB                              ; 62FE 85 00
        sax                                  ; 6300 22
        ldx  rB                              ; 6301 A6 00                92F4 CMPB #$01   ; state 1 going down (direction 1) passes through its own floor
        cpx  #$01                            ; 6303 E0 01
        bne  actor_land                      ; 6305 D0 14                92F6 BNE actor_land
        ldy  #85                             ; 6307 A0 55                92F8 CMPA <<5,X
        cmp  (rRX),y                         ; 6309 D1 01
        bne  actor_land                      ; 630B D0 0E                92FA BNE actor_land
        ldy  #77                             ; 630D A0 4D                92FC LDB <<-3,X
        tax                                  ; 630F AA
        lda  (rRX),y                         ; 6310 B1 01
        sta  rB                              ; 6312 85 00
        sax                                  ; 6314 22
        ldx  rB                              ; 6315 A6 00                92FE CMPB #$01
        cpx  #$01                            ; 6317 E0 01
        beq  loc_6359                        ; 6319 F0 3E                9300 BEQ loc_9324
actor_land:
        ldy  #70                             ; 631B A0 46                9302 STA <<-$0A,X
        sta  (rRX),y                         ; 631D 91 01
        ldy  #85                             ; 631F A0 55                9304 STA <<5,X
        sta  (rRX),y                         ; 6321 91 01
        clc                                  ; 6323 18                   9306 ADDA #$10
        adc  #$10                            ; 6324 69 10
        ldy  #102                            ; 6326 A0 66                9308 STA <$16,X
        sta  (rRX),y                         ; 6328 91 01
        stz  rB                              ; 632A 64 00                930B LDD #$0000
        lda  #>($0000)                       ; 632C A9 00
        ldy  #80                             ; 632E A0 50                930E STD ,X
        sta  (rRX),y                         ; 6330 91 01
        iny                                  ; 6332 C8
        tax                                  ; 6333 AA
        lda  rB                              ; 6334 A5 00
        sta  (rRX),y                         ; 6336 91 01
        sax                                  ; 6338 22
        ldy  #65                             ; 6339 A0 41                9310 STA <<-$0F,X
        sta  (rRX),y                         ; 633B 91 01
        ldy  #78                             ; 633D A0 4E                9312 LDB <<-2,X
        tax                                  ; 633F AA
        lda  (rRX),y                         ; 6340 B1 01
        sta  rB                              ; 6342 85 00
        sax                                  ; 6344 22
        bpl  loc_6349                        ; 6345 10 02                9314 BPL loc_9318
        lda  #$02                            ; 6347 A9 02                9316 LDA #$02
loc_6349:
        ldy  #77                             ; 6349 A0 4D                9318 CMPA <<-3,X
        cmp  (rRX),y                         ; 634B D1 01
        beq  loc_6359                        ; 634D F0 0A                931A BEQ loc_9324
        ldy  #77                             ; 634F A0 4D                931C STA <<-3,X
        sta  (rRX),y                         ; 6351 91 01
        jsr  set_anim_from_state             ; 6353 20 A7 FA             931E JSR set_anim_from_state
        jmp  set_velocity_for_dir            ; 6356 4C B1 6E             9321 JMP set_velocity_for_dir
loc_6359:
        rts                                  ; 6359 60                   9324 RTS

; ---- check_attack: none near screen edges or for bosses; dispatch on attack style +$13.
; tmp_50 = attack period from the difficulty record. Carry set = attack started.
check_attack:
        ldy  #68                             ; 635A A0 44                9325 LDA <<-$0C,X
        lda  (rRX),y                         ; 635C B1 01
        clc                                  ; 635E 18                   9327 ADDA #$18
        adc  #$18                            ; 635F 69 18
        cmp  #$30                            ; 6361 C9 30                9329 CMPA #$30
        bcc  attack_none                     ; 6363 90 35                932B BCS attack_none
        jsr  get_difficulty_record           ; 6365 20 12 49             932D JSR get_difficulty_record
        ldy  #83                             ; 6368 A0 53                9330 LDA <<3,U
        lda  (rRU),y                         ; 636A B1 05
        sta  tmp_50                          ; 636C 8D 50 2A             9332 STA <tmp_50
        ldy  #84                             ; 636F A0 54                9334 LDA <<4,X
        lda  (rRX),y                         ; 6371 B1 01
        cmp  #$0A                            ; 6373 C9 0A                9336 CMPA #$0A
        bcs  attack_none                     ; 6375 B0 23                9338 BCC attack_none
        ldy  #83                             ; 6377 A0 53                933A LDA <<3,X
        lda  (rRX),y                         ; 6379 B1 01
        cmp  #$06                            ; 637B C9 06                933C CMPA #$06
        beq  loc_6381                        ; 637D F0 02                933E BHI attack_none
        bcs  attack_none                     ; 637F B0 19
loc_6381:
        asl  a                               ; 6381 0A                   9340 LSLA
        ldx  #<(enemy_attack_check_tbl-80)   ; 6382 A2 D2                9341 LDU #enemy_attack_check_tbl   ; table of attack styles 0..6
        stx  rRU                             ; 6384 86 05
        ldx  #>(enemy_attack_check_tbl-80)   ; 6386 A2 D3
        stx  rRU+1                           ; 6388 86 06
        clc                                  ; 638A 18                   9344 JMP [A,U]
        adc  #80                             ; 638B 69 50
        tay                                  ; 638D A8
        lda  (rRU),y                         ; 638E B1 05
        sta  rJ+1                            ; 6390 85 0C
        iny                                  ; 6392 C8
        lda  (rRU),y                         ; 6393 B1 05
        sta  rJ                              ; 6395 85 0B
        jmp  (rJ+$2000)                      ; 6397 6C 0B 20

; ---- attack style 0: never attacks
attack_none:
        cla                                  ; 639A 62                   9346 CLRA
        clc                                  ; 639B 18
        rts                                  ; 639C 60                   9347 RTS

; ---- style 1: jump kick when the period elapses, or player level and about $50 ahead
attack_jump_kick_level:
        ldy  #93                             ; 639D A0 5D                9348 INC <<$0D,X   ; attack counter
        lda  (rRX),y                         ; 639F B1 01
        inc  a                               ; 63A1 1A
        sta  (rRX),y                         ; 63A2 91 01
        ldy  #93                             ; 63A4 A0 5D                934A LDB <<$0D,X
        lda  (rRX),y                         ; 63A6 B1 01
        sta  rB                              ; 63A8 85 00
        ldx  rB                              ; 63AA A6 00                934C CMPB <tmp_50
        cpx  tmp_50                          ; 63AC EC 50 2A
        beq  start_jump_kick                 ; 63AF F0 22                934E BEQ start_jump_kick
        lda  pl_y                            ; 63B1 AD 06 31             9350 LDA pl_y
        ldy  #70                             ; 63B4 A0 46                9353 CMPA <<-$0A,X
        cmp  (rRX),y                         ; 63B6 D1 01
        bne  loc_6434                        ; 63B8 D0 7A                9355 BNE loc_9399
        ldy  #77                             ; 63BA A0 4D                9357 LDA <<-3,X
        lda  (rRX),y                         ; 63BC B1 01
        beq  loc_63C4                        ; 63BE F0 04                9359 BEQ loc_935F
        lda  #$50                            ; 63C0 A9 50                935B LDA #$50
        bra  loc_63C6                        ; 63C2 80 02                935D BRA loc_9361
loc_63C4:
        lda  #$B0                            ; 63C4 A9 B0                935F LDA #$B0
loc_63C6:
        clc                                  ; 63C6 18                   9361 ADDA pl_x
        adc  pl_x                            ; 63C7 6D 04 31
        ldy  #68                             ; 63CA A0 44                9364 SUBA <<-$0C,X
        sec                                  ; 63CC 38
        sbc  (rRX),y                         ; 63CD F1 01
        cmp  #$10                            ; 63CF C9 10                9366 CMPA #$10
        bcs  loc_6434                        ; 63D1 B0 61                9368 BCC loc_9399
start_jump_kick:
        ldy  #93                             ; 63D3 A0 5D                936A CLR <<$0D,X
        cla                                  ; 63D5 62
        sta  (rRX),y                         ; 63D6 91 01
        ldx  #$03                            ; 63D8 A2 03                936C LDB #$03
        stx  rB                              ; 63DA 86 00
        ldy  #65                             ; 63DC A0 41                936E STB <<-$0F,X
        lda  rB                              ; 63DE A5 00
        sta  (rRX),y                         ; 63E0 91 01
        ldx  #<($0380)                       ; 63E2 A2 80                9370 LDD #$0380
        stx  rB                              ; 63E4 86 00
        lda  #>($0380)                       ; 63E6 A9 03
        ldy  #80                             ; 63E8 A0 50                9373 STD ,X
        sta  (rRX),y                         ; 63EA 91 01
        iny                                  ; 63EC C8
        lda  rB                              ; 63ED A5 00
        sta  (rRX),y                         ; 63EF 91 01
        ldy  #77                             ; 63F1 A0 4D                9375 LDA <<-3,X
        lda  (rRX),y                         ; 63F3 B1 01
        beq  loc_63FD                        ; 63F5 F0 06                9377 BEQ loc_937E
        stz  rB                              ; 63F7 64 00                9379 LDD #$FE00
        lda  #>($FE00)                       ; 63F9 A9 FE
        bra  loc_6401                        ; 63FB 80 04                937C BRA loc_9381
loc_63FD:
        stz  rB                              ; 63FD 64 00                937E LDD #$0200
        lda  #>($0200)                       ; 63FF A9 02
loc_6401:
        ldy  #78                             ; 6401 A0 4E                9381 STD <<-2,X
        sta  (rRX),y                         ; 6403 91 01
        iny                                  ; 6405 C8
        lda  rB                              ; 6406 A5 00
        sta  (rRX),y                         ; 6408 91 01
        ldy  #65                             ; 640A A0 41                9383 LDA <<-$0F,X
        lda  (rRX),y                         ; 640C B1 01
        ldy  #92                             ; 640E A0 5C                9385 STA <<$0C,X
        sta  (rRX),y                         ; 6410 91 01
        lda  #$12                            ; 6412 A9 12                9387 LDA #$12
        ldy  #65                             ; 6414 A0 41                9389 STA <<-$0F,X
        sta  (rRX),y                         ; 6416 91 01
        lda  #$10                            ; 6418 A9 10                938B LDA #$10
        ldy  #90                             ; 641A A0 5A                938D STA <<$0A,X
        sta  (rRX),y                         ; 641C 91 01
        ldx  #<($554E)                       ; 641E A2 4E                938F LDD #$554E   ; wind-up sprite codes for both halves
        stx  rB                              ; 6420 86 00
        lda  #>($554E)                       ; 6422 A9 55
        ldy  #72                             ; 6424 A0 48                9392 STA <<-8,X
        sta  (rRX),y                         ; 6426 91 01
        ldy  #104                            ; 6428 A0 68                9394 STB <$18,X
        tax                                  ; 642A AA
        lda  rB                              ; 642B A5 00
        sta  (rRX),y                         ; 642D 91 01
        sax                                  ; 642F 22
        eor  #$FF                            ; 6430 49 FF                9397 COMA
        sec                                  ; 6432 38
        rts                                  ; 6433 60                   9398 RTS
loc_6434:
        cla                                  ; 6434 62                   9399 CLRA
        clc                                  ; 6435 18
        rts                                  ; 6436 60                   939A RTS

; ---- styles 2 and 4: flying kick when period elapses, or player level and about $40 ahead
attack_flying_kick:
        ldy  #93                             ; 6437 A0 5D                939B INC <<$0D,X
        lda  (rRX),y                         ; 6439 B1 01
        inc  a                               ; 643B 1A
        sta  (rRX),y                         ; 643C 91 01
        ldy  #93                             ; 643E A0 5D                939D LDB <<$0D,X
        lda  (rRX),y                         ; 6440 B1 01
        sta  rB                              ; 6442 85 00
        ldx  rB                              ; 6444 A6 00                939F CMPB <tmp_50
        cpx  tmp_50                          ; 6446 EC 50 2A
        beq  start_flying_kick               ; 6449 F0 25                93A1 BEQ start_flying_kick
        lda  pl_y                            ; 644B AD 06 31             93A3 LDA pl_y
        ldy  #70                             ; 644E A0 46                93A6 CMPA <<-$0A,X
        cmp  (rRX),y                         ; 6450 D1 01
        beq  loc_6457                        ; 6452 F0 03                93A8 BNE loc_93EF
        jmp  loc_64EB                        ; 6454 4C EB 64
loc_6457:
        ldy  #77                             ; 6457 A0 4D                93AA LDA <<-3,X
        lda  (rRX),y                         ; 6459 B1 01
        beq  loc_6461                        ; 645B F0 04                93AC BEQ loc_93B2
        lda  #$40                            ; 645D A9 40                93AE LDA #$40
        bra  loc_6463                        ; 645F 80 02                93B0 BRA loc_93B4
loc_6461:
        lda  #$C0                            ; 6461 A9 C0                93B2 LDA #$C0
loc_6463:
        clc                                  ; 6463 18                   93B4 ADDA pl_x
        adc  pl_x                            ; 6464 6D 04 31
        ldy  #68                             ; 6467 A0 44                93B7 SUBA <<-$0C,X
        sec                                  ; 6469 38
        sbc  (rRX),y                         ; 646A F1 01
        cmp  #$10                            ; 646C C9 10                93B9 CMPA #$10
        bcs  loc_64EB                        ; 646E B0 7B                93BB BCC loc_93EF
start_flying_kick:
        ldy  #93                             ; 6470 A0 5D                93BD CLR <<$0D,X
        cla                                  ; 6472 62
        sta  (rRX),y                         ; 6473 91 01
        ldx  #$03                            ; 6475 A2 03                93BF LDB #$03
        stx  rB                              ; 6477 86 00
        ldy  #65                             ; 6479 A0 41                93C1 STB <<-$0F,X
        lda  rB                              ; 647B A5 00
        sta  (rRX),y                         ; 647D 91 01
        ldy  #68                             ; 647F A0 44                93C3 LDB <<-$0C,X
        lda  (rRX),y                         ; 6481 B1 01
        sta  rB                              ; 6483 85 00
        ldy  #77                             ; 6485 A0 4D                93C5 LDA <<-3,X
        lda  (rRX),y                         ; 6487 B1 01
        beq  loc_649C                        ; 6489 F0 11                93C7 BEQ loc_93D0
        ldx  #<($FE00-80)                    ; 648B A2 B0                93C9 LDU #$FE00   ; constant -$0200, not an address
        stx  rRU                             ; 648D 86 05
        ldx  #>($FE00-80)                    ; 648F A2 FD
        stx  rRU+1                           ; 6491 86 06
        lda  rB                              ; 6493 A5 00                93CC SUBB #$40
        sec                                  ; 6495 38
        sbc  #$40                            ; 6496 E9 40
        sta  rB                              ; 6498 85 00
        bra  loc_64AB                        ; 649A 80 0F                93CE BRA loc_93D5
loc_649C:
        ldx  #<($0200-80)                    ; 649C A2 B0                93D0 LDU #$0200
        stx  rRU                             ; 649E 86 05
        ldx  #>($0200-80)                    ; 64A0 A2 01
        stx  rRU+1                           ; 64A2 86 06
        lda  rB                              ; 64A4 A5 00                93D3 ADDB #$40
        clc                                  ; 64A6 18
        adc  #$40                            ; 64A7 69 40
        sta  rB                              ; 64A9 85 00
loc_64AB:
        ldy  #79                             ; 64AB A0 4F                93D5 STU <<-2,X
        clc                                  ; 64AD 18
        lda  rRU                             ; 64AE A5 05
        adc  #80                             ; 64B0 69 50
        sta  (rRX),y                         ; 64B2 91 01
        dey                                  ; 64B4 88
        lda  rRU+1                           ; 64B5 A5 06
        adc  #0                              ; 64B7 69 00
        sta  (rRX),y                         ; 64B9 91 01
        ldy  #89                             ; 64BB A0 59                93D7 STB <<9,X   ; x where the flight ends
        lda  rB                              ; 64BD A5 00
        sta  (rRX),y                         ; 64BF 91 01
        ldy  #65                             ; 64C1 A0 41                93D9 LDA <<-$0F,X
        lda  (rRX),y                         ; 64C3 B1 01
        ldy  #92                             ; 64C5 A0 5C                93DB STA <<$0C,X
        sta  (rRX),y                         ; 64C7 91 01
        lda  #$13                            ; 64C9 A9 13                93DD LDA #$13
        ldy  #65                             ; 64CB A0 41                93DF STA <<-$0F,X
        sta  (rRX),y                         ; 64CD 91 01
        lda  #$10                            ; 64CF A9 10                93E1 LDA #$10
        ldy  #90                             ; 64D1 A0 5A                93E3 STA <<$0A,X
        sta  (rRX),y                         ; 64D3 91 01
        ldx  #<($554E)                       ; 64D5 A2 4E                93E5 LDD #$554E
        stx  rB                              ; 64D7 86 00
        lda  #>($554E)                       ; 64D9 A9 55
        ldy  #72                             ; 64DB A0 48                93E8 STA <<-8,X
        sta  (rRX),y                         ; 64DD 91 01
        ldy  #104                            ; 64DF A0 68                93EA STB <$18,X
        tax                                  ; 64E1 AA
        lda  rB                              ; 64E2 A5 00
        sta  (rRX),y                         ; 64E4 91 01
        sax                                  ; 64E6 22
        eor  #$FF                            ; 64E7 49 FF                93ED COMA
        sec                                  ; 64E9 38
        rts                                  ; 64EA 60                   93EE RTS
loc_64EB:
        cla                                  ; 64EB 62                   93EF CLRA
        clc                                  ; 64EC 18
        rts                                  ; 64ED 60                   93F0 RTS

; ---- style 3: jump kick like style 1 but without the same-level condition
attack_jump_kick_any:
        ldy  #93                             ; 64EE A0 5D                93F1 INC <<$0D,X
        lda  (rRX),y                         ; 64F0 B1 01
        inc  a                               ; 64F2 1A
        sta  (rRX),y                         ; 64F3 91 01
        ldy  #93                             ; 64F5 A0 5D                93F3 LDB <<$0D,X
        lda  (rRX),y                         ; 64F7 B1 01
        sta  rB                              ; 64F9 85 00
        ldx  rB                              ; 64FB A6 00                93F5 CMPB <tmp_50
        cpx  tmp_50                          ; 64FD EC 50 2A
        beq  start_jump_kick_any             ; 6500 F0 19                93F7 BEQ start_jump_kick_any
        ldy  #77                             ; 6502 A0 4D                93F9 LDA <<-3,X
        lda  (rRX),y                         ; 6504 B1 01
        beq  loc_650C                        ; 6506 F0 04                93FB BEQ loc_9401
        lda  #$50                            ; 6508 A9 50                93FD LDA #$50
        bra  loc_650E                        ; 650A 80 02                93FF BRA loc_9403
loc_650C:
        lda  #$B0                            ; 650C A9 B0                9401 LDA #$B0
loc_650E:
        clc                                  ; 650E 18                   9403 ADDA pl_x
        adc  pl_x                            ; 650F 6D 04 31
        ldy  #68                             ; 6512 A0 44                9406 SUBA <<-$0C,X
        sec                                  ; 6514 38
        sbc  (rRX),y                         ; 6515 F1 01
        cmp  #$10                            ; 6517 C9 10                9408 CMPA #$10
        bcs  loc_657C                        ; 6519 B0 61                940A BCC loc_943B
start_jump_kick_any:
        ldy  #93                             ; 651B A0 5D                940C CLR <<$0D,X
        cla                                  ; 651D 62
        sta  (rRX),y                         ; 651E 91 01
        ldx  #$03                            ; 6520 A2 03                940E LDB #$03
        stx  rB                              ; 6522 86 00
        ldy  #65                             ; 6524 A0 41                9410 STB <<-$0F,X
        lda  rB                              ; 6526 A5 00
        sta  (rRX),y                         ; 6528 91 01
        ldx  #<($0380)                       ; 652A A2 80                9412 LDD #$0380
        stx  rB                              ; 652C 86 00
        lda  #>($0380)                       ; 652E A9 03
        ldy  #80                             ; 6530 A0 50                9415 STD ,X
        sta  (rRX),y                         ; 6532 91 01
        iny                                  ; 6534 C8
        lda  rB                              ; 6535 A5 00
        sta  (rRX),y                         ; 6537 91 01
        ldy  #77                             ; 6539 A0 4D                9417 LDA <<-3,X
        lda  (rRX),y                         ; 653B B1 01
        beq  loc_6545                        ; 653D F0 06                9419 BEQ loc_9420
        stz  rB                              ; 653F 64 00                941B LDD #$FE00
        lda  #>($FE00)                       ; 6541 A9 FE
        bra  loc_6549                        ; 6543 80 04                941E BRA loc_9423
loc_6545:
        stz  rB                              ; 6545 64 00                9420 LDD #$0200
        lda  #>($0200)                       ; 6547 A9 02
loc_6549:
        ldy  #78                             ; 6549 A0 4E                9423 STD <<-2,X
        sta  (rRX),y                         ; 654B 91 01
        iny                                  ; 654D C8
        lda  rB                              ; 654E A5 00
        sta  (rRX),y                         ; 6550 91 01
        ldy  #65                             ; 6552 A0 41                9425 LDA <<-$0F,X
        lda  (rRX),y                         ; 6554 B1 01
        ldy  #92                             ; 6556 A0 5C                9427 STA <<$0C,X
        sta  (rRX),y                         ; 6558 91 01
        lda  #$12                            ; 655A A9 12                9429 LDA #$12
        ldy  #65                             ; 655C A0 41                942B STA <<-$0F,X
        sta  (rRX),y                         ; 655E 91 01
        lda  #$10                            ; 6560 A9 10                942D LDA #$10
        ldy  #90                             ; 6562 A0 5A                942F STA <<$0A,X
        sta  (rRX),y                         ; 6564 91 01
        ldx  #<($554E)                       ; 6566 A2 4E                9431 LDD #$554E
        stx  rB                              ; 6568 86 00
        lda  #>($554E)                       ; 656A A9 55
        ldy  #72                             ; 656C A0 48                9434 STA <<-8,X
        sta  (rRX),y                         ; 656E 91 01
        ldy  #104                            ; 6570 A0 68                9436 STB <$18,X
        tax                                  ; 6572 AA
        lda  rB                              ; 6573 A5 00
        sta  (rRX),y                         ; 6575 91 01
        sax                                  ; 6577 22
        eor  #$FF                            ; 6578 49 FF                9439 COMA
        sec                                  ; 657A 38
        rts                                  ; 657B 60                   943A RTS
loc_657C:
        cla                                  ; 657C 62                   943B CLRA
        clc                                  ; 657D 18
        rts                                  ; 657E 60                   943C RTS

; ---- style 5: running charge (state 3 at once, faster x speed)
attack_charge:
        ldy  #93                             ; 657F A0 5D                943D INC <<$0D,X
        lda  (rRX),y                         ; 6581 B1 01
        inc  a                               ; 6583 1A
        sta  (rRX),y                         ; 6584 91 01
        ldy  #93                             ; 6586 A0 5D                943F LDB <<$0D,X
        lda  (rRX),y                         ; 6588 B1 01
        sta  rB                              ; 658A 85 00
        ldx  rB                              ; 658C A6 00                9441 CMPB <tmp_50
        cpx  tmp_50                          ; 658E EC 50 2A
        beq  start_charge                    ; 6591 F0 25                9443 BEQ start_charge
        lda  pl_y                            ; 6593 AD 06 31             9445 LDA pl_y
        ldy  #70                             ; 6596 A0 46                9448 CMPA <<-$0A,X
        cmp  (rRX),y                         ; 6598 D1 01
        beq  loc_659F                        ; 659A F0 03                944A BNE loc_9481
        jmp  loc_6621                        ; 659C 4C 21 66
loc_659F:
        ldy  #77                             ; 659F A0 4D                944C LDA <<-3,X
        lda  (rRX),y                         ; 65A1 B1 01
        beq  loc_65A9                        ; 65A3 F0 04                944E BEQ loc_9454
        lda  #$40                            ; 65A5 A9 40                9450 LDA #$40
        bra  loc_65AB                        ; 65A7 80 02                9452 BRA loc_9456
loc_65A9:
        lda  #$C0                            ; 65A9 A9 C0                9454 LDA #$C0
loc_65AB:
        clc                                  ; 65AB 18                   9456 ADDA pl_x
        adc  pl_x                            ; 65AC 6D 04 31
        ldy  #68                             ; 65AF A0 44                9459 SUBA <<-$0C,X
        sec                                  ; 65B1 38
        sbc  (rRX),y                         ; 65B2 F1 01
        cmp  #$10                            ; 65B4 C9 10                945B CMPA #$10
        bcs  loc_6621                        ; 65B6 B0 69                945D BCC loc_9481
start_charge:
        ldy  #93                             ; 65B8 A0 5D                945F CLR <<$0D,X
        cla                                  ; 65BA 62
        sta  (rRX),y                         ; 65BB 91 01
        ldx  #$03                            ; 65BD A2 03                9461 LDB #$03
        stx  rB                              ; 65BF 86 00
        ldy  #65                             ; 65C1 A0 41                9463 STB <<-$0F,X
        lda  rB                              ; 65C3 A5 00
        sta  (rRX),y                         ; 65C5 91 01
        ldy  #68                             ; 65C7 A0 44                9465 LDB <<-$0C,X
        lda  (rRX),y                         ; 65C9 B1 01
        sta  rB                              ; 65CB 85 00
        ldy  #77                             ; 65CD A0 4D                9467 LDA <<-3,X
        lda  (rRX),y                         ; 65CF B1 01
        beq  loc_65E4                        ; 65D1 F0 11                9469 BEQ loc_9472
        ldx  #<($FF00-80)                    ; 65D3 A2 B0                946B LDU #$FF00   ; constant -$0100, not an address
        stx  rRU                             ; 65D5 86 05
        ldx  #>($FF00-80)                    ; 65D7 A2 FE
        stx  rRU+1                           ; 65D9 86 06
        lda  rB                              ; 65DB A5 00                946E SUBB #$40
        sec                                  ; 65DD 38
        sbc  #$40                            ; 65DE E9 40
        sta  rB                              ; 65E0 85 00
        bra  loc_65F3                        ; 65E2 80 0F                9470 BRA loc_9477
loc_65E4:
        ldx  #<($0100-80)                    ; 65E4 A2 B0                9472 LDU #$0100
        stx  rRU                             ; 65E6 86 05
        ldx  #>($0100-80)                    ; 65E8 A2 00
        stx  rRU+1                           ; 65EA 86 06
        lda  rB                              ; 65EC A5 00                9475 ADDB #$40
        clc                                  ; 65EE 18
        adc  #$40                            ; 65EF 69 40
        sta  rB                              ; 65F1 85 00
loc_65F3:
        ldy  #89                             ; 65F3 A0 59                9477 STB <<9,X
        lda  rB                              ; 65F5 A5 00
        sta  (rRX),y                         ; 65F7 91 01
        clc                                  ; 65F9 18                   9479 TFR U,D
        lda  rRU                             ; 65FA A5 05
        adc  #80                             ; 65FC 69 50
        sta  rB                              ; 65FE 85 00
        lda  rRU+1                           ; 6600 A5 06
        adc  #0                              ; 6602 69 00
        ldy  #79                             ; 6604 A0 4F                947B ADDD <<-2,X
        tax                                  ; 6606 AA
        clc                                  ; 6607 18
        lda  rB                              ; 6608 A5 00
        adc  (rRX),y                         ; 660A 71 01
        sta  rB                              ; 660C 85 00
        txa                                  ; 660E 8A
        dey                                  ; 660F 88
        adc  (rRX),y                         ; 6610 71 01
        ldy  #78                             ; 6612 A0 4E                947D STD <<-2,X
        sta  (rRX),y                         ; 6614 91 01
        iny                                  ; 6616 C8
        tax                                  ; 6617 AA
        lda  rB                              ; 6618 A5 00
        sta  (rRX),y                         ; 661A 91 01
        sax                                  ; 661C 22
        eor  #$FF                            ; 661D 49 FF                947F COMA
        sec                                  ; 661F 38
        rts                                  ; 6620 60                   9480 RTS
loc_6621:
        cla                                  ; 6621 62                   9481 CLRA
        clc                                  ; 6622 18
        rts                                  ; 6623 60                   9482 RTS

; ---- style 6: never attacks on the ground
attack_never:
        cla                                  ; 6624 62                   9483 CLRA
        clc                                  ; 6625 18
        rts                                  ; 6626 60                   9484 RTS
actor_attack_air:
        ldy  #83                             ; 6627 A0 53                9485 LDA <<3,X
        lda  (rRX),y                         ; 6629 B1 01
        cmp  #$06                            ; 662B C9 06                9487 CMPA #$06
        beq  loc_6631                        ; 662D F0 02                9489 BHI air_rts
        bcs  air_rts                         ; 662F B0 19
loc_6631:
        asl  a                               ; 6631 0A                   948B LSLA
        ldx  #<(enemy_air_update_tbl-80)     ; 6632 A2 E0                948C LDU #enemy_air_update_tbl   ; table of attack flight handlers by style
        stx  rRU                             ; 6634 86 05
        ldx  #>(enemy_air_update_tbl-80)     ; 6636 A2 D3
        stx  rRU+1                           ; 6638 86 06
        clc                                  ; 663A 18                   948F JMP [A,U]
        adc  #80                             ; 663B 69 50
        tay                                  ; 663D A8
        lda  (rRU),y                         ; 663E B1 05
        sta  rJ+1                            ; 6640 85 0C
        iny                                  ; 6642 C8
        lda  (rRU),y                         ; 6643 B1 05
        sta  rJ                              ; 6645 85 0B
        jmp  (rJ+$2000)                      ; 6647 6C 0B 20
air_rts:
        rts                                  ; 664A 60                   9491 RTS

; ---- jump kick arc: land on the first platform under it, or at once near the screen edge
air_jump_kick:
        jsr  move_attack_pose                ; 664B 20 2D 70             9492 JSR move_attack_pose
        ldy  #70                             ; 664E A0 46                9495 LDA <<-$0A,X
        lda  (rRX),y                         ; 6650 B1 01
        ldy  #68                             ; 6652 A0 44                9497 LDB <<-$0C,X
        tax                                  ; 6654 AA
        lda  (rRX),y                         ; 6655 B1 01
        sta  rB                              ; 6657 85 00
        sax                                  ; 6659 22
        tax                                  ; 665A AA                   9499 ADDB #$10
        lda  rB                              ; 665B A5 00
        clc                                  ; 665D 18
        adc  #$10                            ; 665E 69 10
        sta  rB                              ; 6660 85 00
        sax                                  ; 6662 22
        ldx  rB                              ; 6663 A6 00                949B CMPB #$20
        cpx  #$20                            ; 6665 E0 20
        bcc  loc_66B4                        ; 6667 90 4B                949D BCS loc_94BF
        ldy  #81                             ; 6669 A0 51                949F LDD ,X
        lda  (rRX),y                         ; 666B B1 01
        sta  rB                              ; 666D 85 00
        dey                                  ; 666F 88
        lda  (rRX),y                         ; 6670 B1 01
        ora  #0                              ; 6672 09 00
        bmi  loc_6683                        ; 6674 30 0D                94A1 BMI loc_94A8
        tax                                  ; 6676 AA                   94A3 SUBD #$0030
        sec                                  ; 6677 38
        lda  rB                              ; 6678 A5 00
        sbc  #<($0030)                       ; 667A E9 30
        sta  rB                              ; 667C 85 00
        txa                                  ; 667E 8A
        sbc  #>($0030)                       ; 667F E9 00
        bra  loc_669C                        ; 6681 80 19                94A6 BRA loc_94B4
loc_6683:
        tax                                  ; 6683 AA                   94A8 SUBD #$0038
        sec                                  ; 6684 38
        lda  rB                              ; 6685 A5 00
        sbc  #<($0038)                       ; 6687 E9 38
        sta  rB                              ; 6689 85 00
        txa                                  ; 668B 8A
        sbc  #>($0038)                       ; 668C E9 00
        cmp  #>($FC00)                       ; 668E C9 FC                94AB CMPD #$FC00
        bne  loc_6696                        ; 6690 D0 04
        ldx  rB                              ; 6692 A6 00
        cpx  #<($FC00)                       ; 6694 E0 00
loc_6696:
        bcs  loc_669C                        ; 6696 B0 04                94AF BCC loc_94B4
        stz  rB                              ; 6698 64 00                94B1 LDD #$FC00
        lda  #>($FC00)                       ; 669A A9 FC
loc_669C:
        ldy  #80                             ; 669C A0 50                94B4 STD ,X
        sta  (rRX),y                         ; 669E 91 01
        iny                                  ; 66A0 C8
        tax                                  ; 66A1 AA
        lda  rB                              ; 66A2 A5 00
        sta  (rRX),y                         ; 66A4 91 01
        sax                                  ; 66A6 22
        ora  #0                              ; 66A7 09 00
        bpl  loc_66F0                        ; 66A9 10 45                94B6 BPL loc_94E0
        jsr  find_floor_for_object           ; 66AB 20 83 BF             94B8 JSR find_floor_for_object
        bcc  loc_66F0                        ; 66AE 90 40                94BB BCC loc_94E0
        ldy  #85                             ; 66B0 A0 55                94BD STA <<5,X
        sta  (rRX),y                         ; 66B2 91 01
loc_66B4:
        ldy  #70                             ; 66B4 A0 46                94BF STA <<-$0A,X
        sta  (rRX),y                         ; 66B6 91 01
        clc                                  ; 66B8 18                   94C1 ADDA #$10
        adc  #$10                            ; 66B9 69 10
        ldy  #102                            ; 66BB A0 66                94C3 STA <$16,X
        sta  (rRX),y                         ; 66BD 91 01
        ldy  #68                             ; 66BF A0 44                94C6 LDA <<-$0C,X
        lda  (rRX),y                         ; 66C1 B1 01
        ldy  #100                            ; 66C3 A0 64                94C8 STA <$14,X
        sta  (rRX),y                         ; 66C5 91 01
        stz  rB                              ; 66C7 64 00                94CB LDD #$0000
        lda  #>($0000)                       ; 66C9 A9 00
        ldy  #80                             ; 66CB A0 50                94CE STD ,X
        sta  (rRX),y                         ; 66CD 91 01
        iny                                  ; 66CF C8
        tax                                  ; 66D0 AA
        lda  rB                              ; 66D1 A5 00
        sta  (rRX),y                         ; 66D3 91 01
        sax                                  ; 66D5 22
        ldy  #65                             ; 66D6 A0 41                94D0 STA <<-$0F,X
        sta  (rRX),y                         ; 66D8 91 01
        ldy  #78                             ; 66DA A0 4E                94D2 LDB <<-2,X
        tax                                  ; 66DC AA
        lda  (rRX),y                         ; 66DD B1 01
        sta  rB                              ; 66DF 85 00
        sax                                  ; 66E1 22
        bpl  loc_66E6                        ; 66E2 10 02                94D4 BPL loc_94D8
        lda  #$02                            ; 66E4 A9 02                94D6 LDA #$02
loc_66E6:
        ldy  #77                             ; 66E6 A0 4D                94D8 STA <<-3,X
        sta  (rRX),y                         ; 66E8 91 01
        jsr  set_anim_from_state             ; 66EA 20 A7 FA             94DA JSR set_anim_from_state
        jmp  set_velocity_for_dir            ; 66ED 4C B1 6E             94DD JMP set_velocity_for_dir
loc_66F0:
        rts                                  ; 66F0 60                   94E0 RTS

; ---- flying kick: level flight until the target x, then drop to the stored floor
air_flying_kick:
        jsr  move_attack_pose                ; 66F1 20 2D 70             94E1 JSR move_attack_pose
        ldy  #68                             ; 66F4 A0 44                94E4 LDA <<-$0C,X
        lda  (rRX),y                         ; 66F6 B1 01
        clc                                  ; 66F8 18                   94E6 ADDA #$10
        adc  #$10                            ; 66F9 69 10
        cmp  #$20                            ; 66FB C9 20                94E8 CMPA #$20
        bcc  loc_6717                        ; 66FD 90 18                94EA BCS loc_94FA
        ldy  #89                             ; 66FF A0 59                94EC LDA <<9,X
        lda  (rRX),y                         ; 6701 B1 01
        ldy  #68                             ; 6703 A0 44                94EE SUBA <<-$0C,X
        sec                                  ; 6705 38
        sbc  (rRX),y                         ; 6706 F1 01
        clc                                  ; 6708 18                   94F0 ADDA #$08
        adc  #$08                            ; 6709 69 08
        cmp  #$10                            ; 670B C9 10                94F2 CMPA #$10
        bcs  loc_6753                        ; 670D B0 44                94F4 BCC loc_951B
        ldy  #85                             ; 670F A0 55                94F6 LDA <<5,X
        lda  (rRX),y                         ; 6711 B1 01
        ldy  #70                             ; 6713 A0 46                94F8 STA <<-$0A,X
        sta  (rRX),y                         ; 6715 91 01
loc_6717:
        ldy  #70                             ; 6717 A0 46                94FA LDA <<-$0A,X
        lda  (rRX),y                         ; 6719 B1 01
        clc                                  ; 671B 18                   94FC ADDA #$10
        adc  #$10                            ; 671C 69 10
        ldy  #102                            ; 671E A0 66                94FE STA <$16,X
        sta  (rRX),y                         ; 6720 91 01
        ldy  #68                             ; 6722 A0 44                9501 LDA <<-$0C,X
        lda  (rRX),y                         ; 6724 B1 01
        ldy  #100                            ; 6726 A0 64                9503 STA <$14,X
        sta  (rRX),y                         ; 6728 91 01
        stz  rB                              ; 672A 64 00                9506 LDD #$0000
        lda  #>($0000)                       ; 672C A9 00
        ldy  #80                             ; 672E A0 50                9509 STD ,X
        sta  (rRX),y                         ; 6730 91 01
        iny                                  ; 6732 C8
        tax                                  ; 6733 AA
        lda  rB                              ; 6734 A5 00
        sta  (rRX),y                         ; 6736 91 01
        sax                                  ; 6738 22
        ldy  #65                             ; 6739 A0 41                950B STA <<-$0F,X
        sta  (rRX),y                         ; 673B 91 01
        ldy  #78                             ; 673D A0 4E                950D LDB <<-2,X
        tax                                  ; 673F AA
        lda  (rRX),y                         ; 6740 B1 01
        sta  rB                              ; 6742 85 00
        sax                                  ; 6744 22
        bpl  loc_6749                        ; 6745 10 02                950F BPL loc_9513
        lda  #$02                            ; 6747 A9 02                9511 LDA #$02
loc_6749:
        ldy  #77                             ; 6749 A0 4D                9513 STA <<-3,X
        sta  (rRX),y                         ; 674B 91 01
        jsr  set_anim_from_state             ; 674D 20 A7 FA             9515 JSR set_anim_from_state
        jmp  set_velocity_for_dir            ; 6750 4C B1 6E             9518 JMP set_velocity_for_dir
loc_6753:
        rts                                  ; 6753 60                   951B RTS

; ---- jump kick that only lands on the ground floor, except every 16th frame
air_jump_kick_deep:
        jsr  move_attack_pose                ; 6754 20 2D 70             951C JSR move_attack_pose
        ldy  #70                             ; 6757 A0 46                951F LDA <<-$0A,X
        lda  (rRX),y                         ; 6759 B1 01
        ldy  #68                             ; 675B A0 44                9521 LDB <<-$0C,X
        tax                                  ; 675D AA
        lda  (rRX),y                         ; 675E B1 01
        sta  rB                              ; 6760 85 00
        sax                                  ; 6762 22
        tax                                  ; 6763 AA                   9523 ADDB #$10
        lda  rB                              ; 6764 A5 00
        clc                                  ; 6766 18
        adc  #$10                            ; 6767 69 10
        sta  rB                              ; 6769 85 00
        sax                                  ; 676B 22
        ldx  rB                              ; 676C A6 00                9525 CMPB #$20
        cpx  #$20                            ; 676E E0 20
        bcc  loc_67D0                        ; 6770 90 5E                9527 BCS loc_9553
        ldy  #81                             ; 6772 A0 51                9529 LDD ,X
        lda  (rRX),y                         ; 6774 B1 01
        sta  rB                              ; 6776 85 00
        dey                                  ; 6778 88
        lda  (rRX),y                         ; 6779 B1 01
        ora  #0                              ; 677B 09 00
        bmi  loc_678C                        ; 677D 30 0D                952B BMI loc_9532
        tax                                  ; 677F AA                   952D SUBD #$0030
        sec                                  ; 6780 38
        lda  rB                              ; 6781 A5 00
        sbc  #<($0030)                       ; 6783 E9 30
        sta  rB                              ; 6785 85 00
        txa                                  ; 6787 8A
        sbc  #>($0030)                       ; 6788 E9 00
        bra  loc_67A5                        ; 678A 80 19                9530 BRA loc_953E
loc_678C:
        tax                                  ; 678C AA                   9532 SUBD #$0038
        sec                                  ; 678D 38
        lda  rB                              ; 678E A5 00
        sbc  #<($0038)                       ; 6790 E9 38
        sta  rB                              ; 6792 85 00
        txa                                  ; 6794 8A
        sbc  #>($0038)                       ; 6795 E9 00
        cmp  #>($FC00)                       ; 6797 C9 FC                9535 CMPD #$FC00
        bne  loc_679F                        ; 6799 D0 04
        ldx  rB                              ; 679B A6 00
        cpx  #<($FC00)                       ; 679D E0 00
loc_679F:
        bcs  loc_67A5                        ; 679F B0 04                9539 BCC loc_953E
        stz  rB                              ; 67A1 64 00                953B LDD #$FC00
        lda  #>($FC00)                       ; 67A3 A9 FC
loc_67A5:
        ldy  #80                             ; 67A5 A0 50                953E STD ,X
        sta  (rRX),y                         ; 67A7 91 01
        iny                                  ; 67A9 C8
        tax                                  ; 67AA AA
        lda  rB                              ; 67AB A5 00
        sta  (rRX),y                         ; 67AD 91 01
        sax                                  ; 67AF 22
        ora  #0                              ; 67B0 09 00
        bpl  loc_680C                        ; 67B2 10 58                9540 BPL loc_9574
        jsr  find_floor_for_object           ; 67B4 20 83 BF             9542 JSR find_floor_for_object
        bcc  loc_680C                        ; 67B7 90 53                9545 BCC loc_9574
        ldx  frame_count_lo                  ; 67B9 AE 20 2A             9547 LDB <frame_count_lo
        stx  rB                              ; 67BC 86 00
        tax                                  ; 67BE AA                   9549 ANDB #$0F
        lda  rB                              ; 67BF A5 00
        and  #$0F                            ; 67C1 29 0F
        sta  rB                              ; 67C3 85 00
        sax                                  ; 67C5 22
        beq  loc_67CC                        ; 67C6 F0 04                954B BEQ loc_9551
        cmp  #$20                            ; 67C8 C9 20                954D CMPA #$20
        bne  loc_680C                        ; 67CA D0 40                954F BNE loc_9574
loc_67CC:
        ldy  #85                             ; 67CC A0 55                9551 STA <<5,X
        sta  (rRX),y                         ; 67CE 91 01
loc_67D0:
        ldy  #70                             ; 67D0 A0 46                9553 STA <<-$0A,X
        sta  (rRX),y                         ; 67D2 91 01
        clc                                  ; 67D4 18                   9555 ADDA #$10
        adc  #$10                            ; 67D5 69 10
        ldy  #102                            ; 67D7 A0 66                9557 STA <$16,X
        sta  (rRX),y                         ; 67D9 91 01
        ldy  #68                             ; 67DB A0 44                955A LDA <<-$0C,X
        lda  (rRX),y                         ; 67DD B1 01
        ldy  #100                            ; 67DF A0 64                955C STA <$14,X
        sta  (rRX),y                         ; 67E1 91 01
        stz  rB                              ; 67E3 64 00                955F LDD #$0000
        lda  #>($0000)                       ; 67E5 A9 00
        ldy  #80                             ; 67E7 A0 50                9562 STD ,X
        sta  (rRX),y                         ; 67E9 91 01
        iny                                  ; 67EB C8
        tax                                  ; 67EC AA
        lda  rB                              ; 67ED A5 00
        sta  (rRX),y                         ; 67EF 91 01
        sax                                  ; 67F1 22
        ldy  #65                             ; 67F2 A0 41                9564 STA <<-$0F,X
        sta  (rRX),y                         ; 67F4 91 01
        ldy  #78                             ; 67F6 A0 4E                9566 LDB <<-2,X
        tax                                  ; 67F8 AA
        lda  (rRX),y                         ; 67F9 B1 01
        sta  rB                              ; 67FB 85 00
        sax                                  ; 67FD 22
        bpl  loc_6802                        ; 67FE 10 02                9568 BPL loc_956C
        lda  #$02                            ; 6800 A9 02                956A LDA #$02
loc_6802:
        ldy  #77                             ; 6802 A0 4D                956C STA <<-3,X
        sta  (rRX),y                         ; 6804 91 01
        jsr  set_anim_from_state             ; 6806 20 A7 FA             956E JSR set_anim_from_state
        jmp  set_velocity_for_dir            ; 6809 4C B1 6E             9571 JMP set_velocity_for_dir
loc_680C:
        rts                                  ; 680C 60                   9574 RTS

; ---- charge: run to the target x, hop off if it meets a ledge
air_charge:
        jsr  move_x_bounce                   ; 680D 20 84 6F             9575 JSR move_x_bounce
        jsr  check_ledge                     ; 6810 20 B8 70             9578 JSR check_ledge
        bcc  loc_6859                        ; 6813 90 44                957B BCC loc_9590
        ldx  #<($0100-80)                    ; 6815 A2 B0                957D LDU #$0100
        stx  rRU                             ; 6817 86 05
        ldx  #>($0100-80)                    ; 6819 A2 00
        stx  rRU+1                           ; 681B 86 06
        ldy  #77                             ; 681D A0 4D                9580 LDA <<-3,X
        lda  (rRX),y                         ; 681F B1 01
        beq  loc_682B                        ; 6821 F0 08                9582 BEQ loc_9587
        ldx  #<($FF00-80)                    ; 6823 A2 B0                9584 LDU #$FF00
        stx  rRU                             ; 6825 86 05
        ldx  #>($FF00-80)                    ; 6827 A2 FE
        stx  rRU+1                           ; 6829 86 06
loc_682B:
        ldy  #79                             ; 682B A0 4F                9587 STU <<-2,X
        tax                                  ; 682D AA
        clc                                  ; 682E 18
        lda  rRU                             ; 682F A5 05
        adc  #80                             ; 6831 69 50
        sta  (rRX),y                         ; 6833 91 01
        dey                                  ; 6835 88
        lda  rRU+1                           ; 6836 A5 06
        adc  #0                              ; 6838 69 00
        sta  (rRX),y                         ; 683A 91 01
        sax                                  ; 683C 22
        ldx  #<($0280-80)                    ; 683D A2 30                9589 LDU #$0280
        stx  rRU                             ; 683F 86 05
        ldx  #>($0280-80)                    ; 6841 A2 02
        stx  rRU+1                           ; 6843 86 06
        ldy  #81                             ; 6845 A0 51                958C STU ,X
        tax                                  ; 6847 AA
        clc                                  ; 6848 18
        lda  rRU                             ; 6849 A5 05
        adc  #80                             ; 684B 69 50
        sta  (rRX),y                         ; 684D 91 01
        dey                                  ; 684F 88
        lda  rRU+1                           ; 6850 A5 06
        adc  #0                              ; 6852 69 00
        sta  (rRX),y                         ; 6854 91 01
        sax                                  ; 6856 22
        bra  loc_686D                        ; 6857 80 14                958E BRA loc_959D
loc_6859:
        ldy  #89                             ; 6859 A0 59                9590 LDA <<9,X
        lda  (rRX),y                         ; 685B B1 01
        ldy  #68                             ; 685D A0 44                9592 SUBA <<-$0C,X
        sec                                  ; 685F 38
        sbc  (rRX),y                         ; 6860 F1 01
        clc                                  ; 6862 18                   9594 ADDA #$08
        adc  #$08                            ; 6863 69 08
        cmp  #$10                            ; 6865 C9 10                9596 CMPA #$10
        bcs  loc_6887                        ; 6867 B0 1E                9598 BCC loc_95AD
        stz  rB                              ; 6869 64 00                959A LDD #$0000
        lda  #>($0000)                       ; 686B A9 00
loc_686D:
        ldy  #65                             ; 686D A0 41                959D STA <<-$0F,X   ; A becomes the new state: 0, or the facing value after a ledge hop
        sta  (rRX),y                         ; 686F 91 01
        ldy  #78                             ; 6871 A0 4E                959F LDB <<-2,X
        tax                                  ; 6873 AA
        lda  (rRX),y                         ; 6874 B1 01
        sta  rB                              ; 6876 85 00
        sax                                  ; 6878 22
        bpl  loc_687D                        ; 6879 10 02                95A1 BPL loc_95A5
        lda  #$02                            ; 687B A9 02                95A3 LDA #$02
loc_687D:
        ldy  #77                             ; 687D A0 4D                95A5 STA <<-3,X
        sta  (rRX),y                         ; 687F 91 01
        jsr  set_anim_from_state             ; 6881 20 A7 FA             95A7 JSR set_anim_from_state
        jmp  set_velocity_for_dir            ; 6884 4C B1 6E             95AA JMP set_velocity_for_dir
loc_6887:
        rts                                  ; 6887 60                   95AD RTS
air_jump_kick_alias:
        jmp  air_jump_kick                   ; 6888 4C 4B 66             95AE JMP air_jump_kick

; ---- actor_knocked_out: spin every 4th frame, fly, remove at the screen edge
actor_knocked_out:
        ldy  #88                             ; 688B A0 58                95B1 LDA <<8,X
        lda  (rRX),y                         ; 688D B1 01
        cmp  #$FF                            ; 688F C9 FF                95B3 CMPA #$FF   ; $FF in the hit flags: no spin
        bne  loc_6896                        ; 6891 D0 03                95B5 BEQ loc_960F
        jmp  loc_6998                        ; 6893 4C 98 69
loc_6896:
        lda  frame_count_lo                  ; 6896 AD 20 2A             95B7 LDA <frame_count_lo
        and  #$03                            ; 6899 29 03                95B9 ANDA #$03
        bne  loc_68D3                        ; 689B D0 36                95BB BNE loc_95CD
        ldy  #89                             ; 689D A0 59                95BD INC <<9,X
        lda  (rRX),y                         ; 689F B1 01
        inc  a                               ; 68A1 1A
        sta  (rRX),y                         ; 68A2 91 01
        ldy  #89                             ; 68A4 A0 59                95BF LDB <<9,X
        lda  (rRX),y                         ; 68A6 B1 01
        sta  rB                              ; 68A8 85 00
        lda  rB                              ; 68AA A5 00                95C1 ANDB #$03
        and  #$03                            ; 68AC 29 03
        sta  rB                              ; 68AE 85 00
        ldy  #89                             ; 68B0 A0 59                95C3 STB <<9,X
        lda  rB                              ; 68B2 A5 00
        sta  (rRX),y                         ; 68B4 91 01
        ldy  #89                             ; 68B6 A0 59                95C5 LDA <<9,X
        lda  (rRX),y                         ; 68B8 B1 01
        ldx  #<(enemy_spin_frame_tbl-80)     ; 68BA A2 EE                95C7 LDU #enemy_spin_frame_tbl   ; 4 spin frames
        stx  rRU                             ; 68BC 86 05
        ldx  #>(enemy_spin_frame_tbl-80)     ; 68BE A2 D3
        stx  rRU+1                           ; 68C0 86 06
        asl  a                               ; 68C2 0A                   95CA LSLA
        clc                                  ; 68C3 18                   95CB JSR [A,U]
        adc  #80                             ; 68C4 69 50
        tay                                  ; 68C6 A8
        lda  (rRU),y                         ; 68C7 B1 05
        sta  rJ+1                            ; 68C9 85 0C
        iny                                  ; 68CB C8
        lda  (rRU),y                         ; 68CC B1 05
        sta  rJ                              ; 68CE 85 0B
        jsr  rcall_J                         ; 68D0 20 98 E2
loc_68D3:
        ldy  #71                             ; 68D3 A0 47                95CD LDD <<-$0A,X
        lda  (rRX),y                         ; 68D5 B1 01
        sta  rB                              ; 68D7 85 00
        dey                                  ; 68D9 88
        lda  (rRX),y                         ; 68DA B1 01
        ldy  #81                             ; 68DC A0 51                95CF ADDD ,X
        tax                                  ; 68DE AA
        clc                                  ; 68DF 18
        lda  rB                              ; 68E0 A5 00
        adc  (rRX),y                         ; 68E2 71 01
        sta  rB                              ; 68E4 85 00
        txa                                  ; 68E6 8A
        dey                                  ; 68E7 88
        adc  (rRX),y                         ; 68E8 71 01
        ldy  #70                             ; 68EA A0 46                95D1 STD <<-$0A,X
        sta  (rRX),y                         ; 68EC 91 01
        iny                                  ; 68EE C8
        lda  rB                              ; 68EF A5 00
        sta  (rRX),y                         ; 68F1 91 01
        ldy  #103                            ; 68F3 A0 67                95D3 LDD <$16,X
        lda  (rRX),y                         ; 68F5 B1 01
        sta  rB                              ; 68F7 85 00
        dey                                  ; 68F9 88
        lda  (rRX),y                         ; 68FA B1 01
        ldy  #81                             ; 68FC A0 51                95D6 ADDD ,X
        tax                                  ; 68FE AA
        clc                                  ; 68FF 18
        lda  rB                              ; 6900 A5 00
        adc  (rRX),y                         ; 6902 71 01
        sta  rB                              ; 6904 85 00
        txa                                  ; 6906 8A
        dey                                  ; 6907 88
        adc  (rRX),y                         ; 6908 71 01
        ldy  #102                            ; 690A A0 66                95D8 STD <$16,X
        sta  (rRX),y                         ; 690C 91 01
        iny                                  ; 690E C8
        lda  rB                              ; 690F A5 00
        sta  (rRX),y                         ; 6911 91 01
        ldy  #69                             ; 6913 A0 45                95DB LDD <<-$0C,X
        lda  (rRX),y                         ; 6915 B1 01
        sta  rB                              ; 6917 85 00
        dey                                  ; 6919 88
        lda  (rRX),y                         ; 691A B1 01
        ldy  #79                             ; 691C A0 4F                95DD ADDD <<-2,X
        tax                                  ; 691E AA
        clc                                  ; 691F 18
        lda  rB                              ; 6920 A5 00
        adc  (rRX),y                         ; 6922 71 01
        sta  rB                              ; 6924 85 00
        txa                                  ; 6926 8A
        dey                                  ; 6927 88
        adc  (rRX),y                         ; 6928 71 01
        ldy  #68                             ; 692A A0 44                95DF STD <<-$0C,X
        sta  (rRX),y                         ; 692C 91 01
        iny                                  ; 692E C8
        lda  rB                              ; 692F A5 00
        sta  (rRX),y                         ; 6931 91 01
        ldy  #101                            ; 6933 A0 65                95E1 LDD <$14,X
        lda  (rRX),y                         ; 6935 B1 01
        sta  rB                              ; 6937 85 00
        dey                                  ; 6939 88
        lda  (rRX),y                         ; 693A B1 01
        ldy  #79                             ; 693C A0 4F                95E4 ADDD <<-2,X
        tax                                  ; 693E AA
        clc                                  ; 693F 18
        lda  rB                              ; 6940 A5 00
        adc  (rRX),y                         ; 6942 71 01
        sta  rB                              ; 6944 85 00
        txa                                  ; 6946 8A
        dey                                  ; 6947 88
        adc  (rRX),y                         ; 6948 71 01
        ldy  #100                            ; 694A A0 64                95E6 STD <$14,X
        sta  (rRX),y                         ; 694C 91 01
        iny                                  ; 694E C8
        lda  rB                              ; 694F A5 00
        sta  (rRX),y                         ; 6951 91 01
        ldy  #70                             ; 6953 A0 46                95E9 LDA <<-$0A,X
        lda  (rRX),y                         ; 6955 B1 01
        clc                                  ; 6957 18                   95EB ADDA #$08
        adc  #$08                            ; 6958 69 08
        cmp  #$10                            ; 695A C9 10                95ED CMPA #$10
        bcc  loc_696B                        ; 695C 90 0D                95EF BCS loc_95F9
        ldy  #68                             ; 695E A0 44                95F1 LDA <<-$0C,X
        lda  (rRX),y                         ; 6960 B1 01
        clc                                  ; 6962 18                   95F3 ADDA #$08
        adc  #$08                            ; 6963 69 08
        cmp  #$10                            ; 6965 C9 10                95F5 CMPA #$10
        beq  loc_696B                        ; 6967 F0 02                95F7 BHI loc_960F
        bcs  loc_6998                        ; 6969 B0 2D
loc_696B:
        ldy  #64                             ; 696B A0 40                95F9 CLR <<-$10,X   ; remove both sprites
        cla                                  ; 696D 62
        sta  (rRX),y                         ; 696E 91 01
        ldy  #96                             ; 6970 A0 60                95FB CLR <$10,X
        cla                                  ; 6972 62
        sta  (rRX),y                         ; 6973 91 01
        ldy  #65                             ; 6975 A0 41                95FE CLR <<-$0F,X
        cla                                  ; 6977 62
        sta  (rRX),y                         ; 6978 91 01
        ldy  #97                             ; 697A A0 61                9600 CLR <$11,X
        cla                                  ; 697C 62
        sta  (rRX),y                         ; 697D 91 01
        ldy  #88                             ; 697F A0 58                9603 CLR <<8,X
        cla                                  ; 6981 62
        sta  (rRX),y                         ; 6982 91 01
        ldy  #120                            ; 6984 A0 78                9605 CLR <$28,X
        cla                                  ; 6986 62
        sta  (rRX),y                         ; 6987 91 01
        ldx  rRX                             ; 6989 A6 01                9608 PSHS X
        phx                                  ; 698B DA
        ldx  rRX+1                           ; 698C A6 02
        phx                                  ; 698E DA
        jsr  assign_enemy_types              ; 698F 20 59 83             960A JSR assign_enemy_types   ; redistribute AI routes among remaining enemies
        plx                                  ; 6992 FA                   960D PULS X
        stx  rRX+1                           ; 6993 86 02
        plx                                  ; 6995 FA
        stx  rRX                             ; 6996 86 01
loc_6998:
        ldy  #65                             ; 6998 A0 41                960F LDA <<-$0F,X
        lda  (rRX),y                         ; 699A B1 01
        cmp  #$04                            ; 699C C9 04                9611 CMPA #$04   ; state 4 flies straight; state 5 also gets gravity
        beq  loc_69D5                        ; 699E F0 35                9613 BEQ loc_962A
        ldy  #81                             ; 69A0 A0 51                9615 LDD ,X
        lda  (rRX),y                         ; 69A2 B1 01
        sta  rB                              ; 69A4 85 00
        dey                                  ; 69A6 88
        lda  (rRX),y                         ; 69A7 B1 01
        cmp  #>($0400)                       ; 69A9 C9 04                9617 CMPD #$0400
        bne  loc_69B1                        ; 69AB D0 04
        ldx  rB                              ; 69AD A6 00
        cpx  #<($0400)                       ; 69AF E0 00
loc_69B1:
        bcc  loc_69C1                        ; 69B1 90 0E                961B BCS loc_9625
        cmp  #>($F900)                       ; 69B3 C9 F9                961D CMPD #$F900
        bne  loc_69BB                        ; 69B5 D0 04
        ldx  rB                              ; 69B7 A6 00
        cpx  #<($F900)                       ; 69B9 E0 00
loc_69BB:
        beq  loc_69BF                        ; 69BB F0 02                9621 BHI loc_9625
        bcs  loc_69C1                        ; 69BD B0 02
loc_69BF:
        bra  loc_69D5                        ; 69BF 80 14                9623 BRA loc_962A
loc_69C1:
        tax                                  ; 69C1 AA                   9625 ADDD #$FFD0
        clc                                  ; 69C2 18
        lda  rB                              ; 69C3 A5 00
        adc  #<($FFD0)                       ; 69C5 69 D0
        sta  rB                              ; 69C7 85 00
        txa                                  ; 69C9 8A
        adc  #>($FFD0)                       ; 69CA 69 FF
        ldy  #80                             ; 69CC A0 50                9628 STD ,X
        sta  (rRX),y                         ; 69CE 91 01
        iny                                  ; 69D0 C8
        lda  rB                              ; 69D1 A5 00
        sta  (rRX),y                         ; 69D3 91 01
loc_69D5:
        rts                                  ; 69D5 60                   962A RTS
spin_frame_0:
        ldy  #71                             ; 69D6 A0 47                962B LDD <<-$0A,X
        lda  (rRX),y                         ; 69D8 B1 01
        sta  rB                              ; 69DA 85 00
        dey                                  ; 69DC 88
        lda  (rRX),y                         ; 69DD B1 01
        clc                                  ; 69DF 18                   962D ADDA #$08
        adc  #$08                            ; 69E0 69 08
        ldy  #70                             ; 69E2 A0 46                962F STD <<-$0A,X
        sta  (rRX),y                         ; 69E4 91 01
        iny                                  ; 69E6 C8
        tax                                  ; 69E7 AA
        lda  rB                              ; 69E8 A5 00
        sta  (rRX),y                         ; 69EA 91 01
        sax                                  ; 69EC 22
        ldy  #102                            ; 69ED A0 66                9631 STD <$16,X
        sta  (rRX),y                         ; 69EF 91 01
        iny                                  ; 69F1 C8
        lda  rB                              ; 69F2 A5 00
        sta  (rRX),y                         ; 69F4 91 01
        ldy  #69                             ; 69F6 A0 45                9634 LDD <<-$0C,X
        lda  (rRX),y                         ; 69F8 B1 01
        sta  rB                              ; 69FA 85 00
        dey                                  ; 69FC 88
        lda  (rRX),y                         ; 69FD B1 01
        clc                                  ; 69FF 18                   9636 ADDA #$08
        adc  #$08                            ; 6A00 69 08
        ldy  #68                             ; 6A02 A0 44                9638 STD <<-$0C,X
        sta  (rRX),y                         ; 6A04 91 01
        iny                                  ; 6A06 C8
        tax                                  ; 6A07 AA
        lda  rB                              ; 6A08 A5 00
        sta  (rRX),y                         ; 6A0A 91 01
        sax                                  ; 6A0C 22
        sec                                  ; 6A0D 38                   963A SUBA #$10
        sbc  #$10                            ; 6A0E E9 10
        ldy  #100                            ; 6A10 A0 64                963C STD <$14,X
        sta  (rRX),y                         ; 6A12 91 01
        iny                                  ; 6A14 C8
        lda  rB                              ; 6A15 A5 00
        sta  (rRX),y                         ; 6A17 91 01
        lda  #$90                            ; 6A19 A9 90                963F LDA #$90
        ldy  #73                             ; 6A1B A0 49                9641 LDB <<-7,X
        tax                                  ; 6A1D AA
        lda  (rRX),y                         ; 6A1E B1 01
        sta  rB                              ; 6A20 85 00
        sax                                  ; 6A22 22
        tax                                  ; 6A23 AA                   9643 ANDB #$0F
        lda  rB                              ; 6A24 A5 00
        and  #$0F                            ; 6A26 29 0F
        sta  rB                              ; 6A28 85 00
        sax                                  ; 6A2A 22
        ldy  #72                             ; 6A2B A0 48                9645 STD <<-8,X
        sta  (rRX),y                         ; 6A2D 91 01
        iny                                  ; 6A2F C8
        lda  rB                              ; 6A30 A5 00
        sta  (rRX),y                         ; 6A32 91 01
        lda  #$98                            ; 6A34 A9 98                9647 LDA #$98
        ldy  #104                            ; 6A36 A0 68                9649 STD <$18,X
        sta  (rRX),y                         ; 6A38 91 01
        iny                                  ; 6A3A C8
        lda  rB                              ; 6A3B A5 00
        sta  (rRX),y                         ; 6A3D 91 01
        rts                                  ; 6A3F 60                   964C RTS
spin_frame_1:
        ldy  #71                             ; 6A40 A0 47                964D LDD <<-$0A,X
        lda  (rRX),y                         ; 6A42 B1 01
        sta  rB                              ; 6A44 85 00
        dey                                  ; 6A46 88
        lda  (rRX),y                         ; 6A47 B1 01
        sec                                  ; 6A49 38                   964F SUBA #$08
        sbc  #$08                            ; 6A4A E9 08
        ldy  #70                             ; 6A4C A0 46                9651 STD <<-$0A,X
        sta  (rRX),y                         ; 6A4E 91 01
        iny                                  ; 6A50 C8
        tax                                  ; 6A51 AA
        lda  rB                              ; 6A52 A5 00
        sta  (rRX),y                         ; 6A54 91 01
        sax                                  ; 6A56 22
        clc                                  ; 6A57 18                   9653 ADDA #$10
        adc  #$10                            ; 6A58 69 10
        ldy  #102                            ; 6A5A A0 66                9655 STD <$16,X
        sta  (rRX),y                         ; 6A5C 91 01
        iny                                  ; 6A5E C8
        lda  rB                              ; 6A5F A5 00
        sta  (rRX),y                         ; 6A61 91 01
        ldy  #69                             ; 6A63 A0 45                9658 LDD <<-$0C,X
        lda  (rRX),y                         ; 6A65 B1 01
        sta  rB                              ; 6A67 85 00
        dey                                  ; 6A69 88
        lda  (rRX),y                         ; 6A6A B1 01
        sec                                  ; 6A6C 38                   965A SUBA #$08
        sbc  #$08                            ; 6A6D E9 08
        ldy  #68                             ; 6A6F A0 44                965C STD <<-$0C,X
        sta  (rRX),y                         ; 6A71 91 01
        iny                                  ; 6A73 C8
        tax                                  ; 6A74 AA
        lda  rB                              ; 6A75 A5 00
        sta  (rRX),y                         ; 6A77 91 01
        sax                                  ; 6A79 22
        ldy  #100                            ; 6A7A A0 64                965E STD <$14,X
        sta  (rRX),y                         ; 6A7C 91 01
        iny                                  ; 6A7E C8
        lda  rB                              ; 6A7F A5 00
        sta  (rRX),y                         ; 6A81 91 01
        lda  #$85                            ; 6A83 A9 85                9661 LDA #$85
        ldy  #73                             ; 6A85 A0 49                9663 LDB <<-7,X
        tax                                  ; 6A87 AA
        lda  (rRX),y                         ; 6A88 B1 01
        sta  rB                              ; 6A8A 85 00
        sax                                  ; 6A8C 22
        tax                                  ; 6A8D AA                   9665 ANDB #$0F
        lda  rB                              ; 6A8E A5 00
        and  #$0F                            ; 6A90 29 0F
        sta  rB                              ; 6A92 85 00
        sax                                  ; 6A94 22
        tax                                  ; 6A95 AA                   9667 ORB #$40
        lda  rB                              ; 6A96 A5 00
        ora  #$40                            ; 6A98 09 40
        sta  rB                              ; 6A9A 85 00
        sax                                  ; 6A9C 22
        ldy  #72                             ; 6A9D A0 48                9669 STD <<-8,X
        sta  (rRX),y                         ; 6A9F 91 01
        iny                                  ; 6AA1 C8
        lda  rB                              ; 6AA2 A5 00
        sta  (rRX),y                         ; 6AA4 91 01
        lda  #$8D                            ; 6AA6 A9 8D                966B LDA #$8D
        ldy  #104                            ; 6AA8 A0 68                966D STD <$18,X
        sta  (rRX),y                         ; 6AAA 91 01
        iny                                  ; 6AAC C8
        lda  rB                              ; 6AAD A5 00
        sta  (rRX),y                         ; 6AAF 91 01
        rts                                  ; 6AB1 60                   9670 RTS
spin_frame_2:
        ldy  #71                             ; 6AB2 A0 47                9671 LDD <<-$0A,X
        lda  (rRX),y                         ; 6AB4 B1 01
        sta  rB                              ; 6AB6 85 00
        dey                                  ; 6AB8 88
        lda  (rRX),y                         ; 6AB9 B1 01
        clc                                  ; 6ABB 18                   9673 ADDA #$08
        adc  #$08                            ; 6ABC 69 08
        ldy  #70                             ; 6ABE A0 46                9675 STD <<-$0A,X
        sta  (rRX),y                         ; 6AC0 91 01
        iny                                  ; 6AC2 C8
        tax                                  ; 6AC3 AA
        lda  rB                              ; 6AC4 A5 00
        sta  (rRX),y                         ; 6AC6 91 01
        sax                                  ; 6AC8 22
        ldy  #102                            ; 6AC9 A0 66                9677 STD <$16,X
        sta  (rRX),y                         ; 6ACB 91 01
        iny                                  ; 6ACD C8
        lda  rB                              ; 6ACE A5 00
        sta  (rRX),y                         ; 6AD0 91 01
        ldy  #69                             ; 6AD2 A0 45                967A LDD <<-$0C,X
        lda  (rRX),y                         ; 6AD4 B1 01
        sta  rB                              ; 6AD6 85 00
        dey                                  ; 6AD8 88
        lda  (rRX),y                         ; 6AD9 B1 01
        clc                                  ; 6ADB 18                   967C ADDA #$08
        adc  #$08                            ; 6ADC 69 08
        ldy  #68                             ; 6ADE A0 44                967E STD <<-$0C,X
        sta  (rRX),y                         ; 6AE0 91 01
        iny                                  ; 6AE2 C8
        tax                                  ; 6AE3 AA
        lda  rB                              ; 6AE4 A5 00
        sta  (rRX),y                         ; 6AE6 91 01
        sax                                  ; 6AE8 22
        sec                                  ; 6AE9 38                   9680 SUBA #$10
        sbc  #$10                            ; 6AEA E9 10
        ldy  #100                            ; 6AEC A0 64                9682 STD <$14,X
        sta  (rRX),y                         ; 6AEE 91 01
        iny                                  ; 6AF0 C8
        lda  rB                              ; 6AF1 A5 00
        sta  (rRX),y                         ; 6AF3 91 01
        lda  #$98                            ; 6AF5 A9 98                9685 LDA #$98
        ldy  #73                             ; 6AF7 A0 49                9687 LDB <<-7,X
        tax                                  ; 6AF9 AA
        lda  (rRX),y                         ; 6AFA B1 01
        sta  rB                              ; 6AFC 85 00
        sax                                  ; 6AFE 22
        tax                                  ; 6AFF AA                   9689 ANDB #$0F
        lda  rB                              ; 6B00 A5 00
        and  #$0F                            ; 6B02 29 0F
        sta  rB                              ; 6B04 85 00
        sax                                  ; 6B06 22
        tax                                  ; 6B07 AA                   968B ORB #$80
        lda  rB                              ; 6B08 A5 00
        ora  #$80                            ; 6B0A 09 80
        sta  rB                              ; 6B0C 85 00
        sax                                  ; 6B0E 22
        ldy  #72                             ; 6B0F A0 48                968D STD <<-8,X
        sta  (rRX),y                         ; 6B11 91 01
        iny                                  ; 6B13 C8
        lda  rB                              ; 6B14 A5 00
        sta  (rRX),y                         ; 6B16 91 01
        lda  #$90                            ; 6B18 A9 90                968F LDA #$90
        ldy  #104                            ; 6B1A A0 68                9691 STD <$18,X
        sta  (rRX),y                         ; 6B1C 91 01
        iny                                  ; 6B1E C8
        lda  rB                              ; 6B1F A5 00
        sta  (rRX),y                         ; 6B21 91 01
        rts                                  ; 6B23 60                   9694 RTS
spin_frame_3:
        ldy  #71                             ; 6B24 A0 47                9695 LDD <<-$0A,X
        lda  (rRX),y                         ; 6B26 B1 01
        sta  rB                              ; 6B28 85 00
        dey                                  ; 6B2A 88
        lda  (rRX),y                         ; 6B2B B1 01
        sec                                  ; 6B2D 38                   9697 SUBA #$08
        sbc  #$08                            ; 6B2E E9 08
        ldy  #70                             ; 6B30 A0 46                9699 STD <<-$0A,X
        sta  (rRX),y                         ; 6B32 91 01
        iny                                  ; 6B34 C8
        tax                                  ; 6B35 AA
        lda  rB                              ; 6B36 A5 00
        sta  (rRX),y                         ; 6B38 91 01
        sax                                  ; 6B3A 22
        clc                                  ; 6B3B 18                   969B ADDA #$10
        adc  #$10                            ; 6B3C 69 10
        ldy  #102                            ; 6B3E A0 66                969D STD <$16,X
        sta  (rRX),y                         ; 6B40 91 01
        iny                                  ; 6B42 C8
        lda  rB                              ; 6B43 A5 00
        sta  (rRX),y                         ; 6B45 91 01
        ldy  #69                             ; 6B47 A0 45                96A0 LDD <<-$0C,X
        lda  (rRX),y                         ; 6B49 B1 01
        sta  rB                              ; 6B4B 85 00
        dey                                  ; 6B4D 88
        lda  (rRX),y                         ; 6B4E B1 01
        sec                                  ; 6B50 38                   96A2 SUBA #$08
        sbc  #$08                            ; 6B51 E9 08
        ldy  #68                             ; 6B53 A0 44                96A4 STD <<-$0C,X
        sta  (rRX),y                         ; 6B55 91 01
        iny                                  ; 6B57 C8
        tax                                  ; 6B58 AA
        lda  rB                              ; 6B59 A5 00
        sta  (rRX),y                         ; 6B5B 91 01
        sax                                  ; 6B5D 22
        ldy  #100                            ; 6B5E A0 64                96A6 STD <$14,X
        sta  (rRX),y                         ; 6B60 91 01
        iny                                  ; 6B62 C8
        lda  rB                              ; 6B63 A5 00
        sta  (rRX),y                         ; 6B65 91 01
        lda  #$8D                            ; 6B67 A9 8D                96A9 LDA #$8D
        ldy  #73                             ; 6B69 A0 49                96AB LDB <<-7,X
        tax                                  ; 6B6B AA
        lda  (rRX),y                         ; 6B6C B1 01
        sta  rB                              ; 6B6E 85 00
        sax                                  ; 6B70 22
        tax                                  ; 6B71 AA                   96AD ANDB #$0F
        lda  rB                              ; 6B72 A5 00
        and  #$0F                            ; 6B74 29 0F
        sta  rB                              ; 6B76 85 00
        sax                                  ; 6B78 22
        ldy  #72                             ; 6B79 A0 48                96AF STD <<-8,X
        sta  (rRX),y                         ; 6B7B 91 01
        iny                                  ; 6B7D C8
        lda  rB                              ; 6B7E A5 00
        sta  (rRX),y                         ; 6B80 91 01
        lda  #$85                            ; 6B82 A9 85                96B1 LDA #$85
        ldy  #104                            ; 6B84 A0 68                96B3 STD <$18,X
        sta  (rRX),y                         ; 6B86 91 01
        iny                                  ; 6B88 C8
        lda  rB                              ; 6B89 A5 00
        sta  (rRX),y                         ; 6B8B 91 01
        rts                                  ; 6B8D 60                   96B6 RTS

; ---- state 6: slide horizontally until near the target x
actor_slide:
        ldy  #69                             ; 6B8E A0 45                96B7 LDD <<-$0C,X
        lda  (rRX),y                         ; 6B90 B1 01
        sta  rB                              ; 6B92 85 00
        dey                                  ; 6B94 88
        lda  (rRX),y                         ; 6B95 B1 01
        ldy  #79                             ; 6B97 A0 4F                96B9 ADDD <<-2,X
        tax                                  ; 6B99 AA
        clc                                  ; 6B9A 18
        lda  rB                              ; 6B9B A5 00
        adc  (rRX),y                         ; 6B9D 71 01
        sta  rB                              ; 6B9F 85 00
        txa                                  ; 6BA1 8A
        dey                                  ; 6BA2 88
        adc  (rRX),y                         ; 6BA3 71 01
        ldy  #68                             ; 6BA5 A0 44                96BB STD <<-$0C,X
        sta  (rRX),y                         ; 6BA7 91 01
        iny                                  ; 6BA9 C8
        tax                                  ; 6BAA AA
        lda  rB                              ; 6BAB A5 00
        sta  (rRX),y                         ; 6BAD 91 01
        sax                                  ; 6BAF 22
        ldy  #100                            ; 6BB0 A0 64                96BD STD <$14,X
        sta  (rRX),y                         ; 6BB2 91 01
        iny                                  ; 6BB4 C8
        tax                                  ; 6BB5 AA
        lda  rB                              ; 6BB6 A5 00
        sta  (rRX),y                         ; 6BB8 91 01
        sax                                  ; 6BBA 22
        clc                                  ; 6BBB 18                   96C0 ADDA #$10
        adc  #$10                            ; 6BBC 69 10
        cmp  #$20                            ; 6BBE C9 20                96C2 CMPA #$20
        bcc  loc_6BD4                        ; 6BC0 90 12                96C4 BCS loc_96D0
        ldy  #68                             ; 6BC2 A0 44                96C6 LDA <<-$0C,X
        lda  (rRX),y                         ; 6BC4 B1 01
        ldy  #86                             ; 6BC6 A0 56                96C8 SUBA <<6,X
        sec                                  ; 6BC8 38
        sbc  (rRX),y                         ; 6BC9 F1 01
        clc                                  ; 6BCB 18                   96CA ADDA #$08
        adc  #$08                            ; 6BCC 69 08
        cmp  #$10                            ; 6BCE C9 10                96CC CMPA #$10
        beq  loc_6BD4                        ; 6BD0 F0 02                96CE BHI loc_96E2
        bcs  loc_6BF9                        ; 6BD2 B0 25
loc_6BD4:
        ldy  #94                             ; 6BD4 A0 5E                96D0 INC <<$0E,X
        lda  (rRX),y                         ; 6BD6 B1 01
        inc  a                               ; 6BD8 1A
        sta  (rRX),y                         ; 6BD9 91 01
        ldy  #94                             ; 6BDB A0 5E                96D2 LDA <<$0E,X
        lda  (rRX),y                         ; 6BDD B1 01
        cmp  #$02                            ; 6BDF C9 02                96D4 CMPA #$02   ; after more than 2 arrivals it stays in state 6
        beq  loc_6BE5                        ; 6BE1 F0 02                96D6 BHI loc_96E3
        bcs  loc_6BFA                        ; 6BE3 B0 15
loc_6BE5:
        ldy  #65                             ; 6BE5 A0 41                96D8 CLR <<-$0F,X
        cla                                  ; 6BE7 62
        sta  (rRX),y                         ; 6BE8 91 01
        ldy  #97                             ; 6BEA A0 61                96DA CLR <$11,X
        cla                                  ; 6BEC 62
        sta  (rRX),y                         ; 6BED 91 01
        ldy  #88                             ; 6BEF A0 58                96DD CLR <<8,X
        cla                                  ; 6BF1 62
        sta  (rRX),y                         ; 6BF2 91 01
        ldy  #120                            ; 6BF4 A0 78                96DF CLR <$28,X
        cla                                  ; 6BF6 62
        sta  (rRX),y                         ; 6BF7 91 01
loc_6BF9:
        rts                                  ; 6BF9 60                   96E2 RTS
loc_6BFA:
        rts                                  ; 6BFA 60                   96E3 RTS

; ---- check_target_reached: if near +$16/17, choose the next target for route +$12
check_target_reached:
        ldy  #87                             ; 6BFB A0 57                96E4 LDD <<6,X
        lda  (rRX),y                         ; 6BFD B1 01
        sta  rB                              ; 6BFF 85 00
        dey                                  ; 6C01 88
        lda  (rRX),y                         ; 6C02 B1 01
        ldy  #68                             ; 6C04 A0 44                96E6 SUBA <<-$0C,X
        sec                                  ; 6C06 38
        sbc  (rRX),y                         ; 6C07 F1 01
        clc                                  ; 6C09 18                   96E8 ADDA #$08
        adc  #$08                            ; 6C0A 69 08
        cmp  #$10                            ; 6C0C C9 10                96EA CMPA #$10
        beq  loc_6C12                        ; 6C0E F0 02                96EC BHI loc_9713
        bcs  loc_6C57                        ; 6C10 B0 45
loc_6C12:
        ldy  #85                             ; 6C12 A0 55                96EE SUBB <<5,X
        lda  rB                              ; 6C14 A5 00
        sec                                  ; 6C16 38
        sbc  (rRX),y                         ; 6C17 F1 01
        sta  rB                              ; 6C19 85 00
        bcc  loc_6C27                        ; 6C1B 90 0A                96F0 BCS loc_96F8
        ldx  rB                              ; 6C1D A6 00                96F2 CMPB #$28
        cpx  #$28                            ; 6C1F E0 28
        bcc  loc_6C27                        ; 6C21 90 04                96F4 BLS loc_96F8
        beq  loc_6C27                        ; 6C23 F0 02
        bra  loc_6C57                        ; 6C25 80 30                96F6 BRA loc_9713
loc_6C27:
        ldx  #<(enemy_behaviour_remap-80)    ; 6C27 A2 F6                96F8 LDU #enemy_behaviour_remap   ; remap swaps routes 6 and 7 after every arrival
        stx  rRU                             ; 6C29 86 05
        ldx  #>(enemy_behaviour_remap-80)    ; 6C2B A2 D3
        stx  rRU+1                           ; 6C2D 86 06
        ldy  #82                             ; 6C2F A0 52                96FB LDA <<2,X
        lda  (rRX),y                         ; 6C31 B1 01
        and  #$0F                            ; 6C33 29 0F                96FD ANDA #$0F
        cmp  #$07                            ; 6C35 C9 07                96FF CMPA #$07
        bcc  loc_6C3C                        ; 6C37 90 03                9701 BLS loc_9704
        beq  loc_6C3C                        ; 6C39 F0 01
        cla                                  ; 6C3B 62                   9703 CLRA
loc_6C3C:
        tax                                  ; 6C3C AA                   9704 LDA A,U
        clc                                  ; 6C3D 18
        adc  #80                             ; 6C3E 69 50
        tay                                  ; 6C40 A8
        txa                                  ; 6C41 8A
        lda  (rRU),y                         ; 6C42 B1 05
        sta  tmp_50                          ; 6C44 8D 50 2A             9706 STA <tmp_50
        ldy  #82                             ; 6C47 A0 52                9708 LDA <<2,X
        lda  (rRX),y                         ; 6C49 B1 01
        and  #$F0                            ; 6C4B 29 F0                970A ANDA #$F0
        ora  tmp_50                          ; 6C4D 0D 50 2A             970C ORA <tmp_50
        ldy  #82                             ; 6C50 A0 52                970E STA <<2,X
        sta  (rRX),y                         ; 6C52 91 01
        jsr  pick_new_target                 ; 6C54 20 1D 6D             9710 JSR pick_new_target
loc_6C57:
        rts                                  ; 6C57 60                   9713 RTS

; ---- choose_direction: B = 0 right, 2 left, 1 hop down, 3 high jump
choose_direction:
        ldy  #77                             ; 6C58 A0 4D                9714 LDB <<-3,X
        lda  (rRX),y                         ; 6C5A B1 01
        sta  rB                              ; 6C5C 85 00
        stz  rB                              ; 6C5E 64 00                9716 LDD #$0000
        lda  #>($0000)                       ; 6C60 A9 00
        sta  tmp_50                          ; 6C62 8D 50 2A             9719 STD <tmp_50
        ldx  rB                              ; 6C65 A6 00
        stx  tmp_50+1                        ; 6C67 8E 51 2A
        sta  tmp_52                          ; 6C6A 8D 52 2A             971B STA <tmp_52
        ldy  #86                             ; 6C6D A0 56                971D LDA <<6,X
        lda  (rRX),y                         ; 6C6F B1 01
        ldy  #68                             ; 6C71 A0 44                971F SUBA <<-$0C,X
        sec                                  ; 6C73 38
        sbc  (rRX),y                         ; 6C74 F1 01
        bcs  loc_6C81                        ; 6C76 B0 09                9721 BCC loc_9728
        inc  tmp_51                          ; 6C78 EE 51 2A             9723 INC <tmp_51
        inc  tmp_51                          ; 6C7B EE 51 2A             9725 INC <tmp_51
        eor  #$FF                            ; 6C7E 49 FF                9727 NEGA
        inc  a                               ; 6C80 1A
loc_6C81:
        sta  tmp_50                          ; 6C81 8D 50 2A             9728 STA <tmp_50   ; |dx| to target
        ldy  #87                             ; 6C84 A0 57                972A LDA <<7,X
        lda  (rRX),y                         ; 6C86 B1 01
        ldy  #85                             ; 6C88 A0 55                972C SUBA <<5,X
        sec                                  ; 6C8A 38
        sbc  (rRX),y                         ; 6C8B F1 01
        bcc  loc_6C9B                        ; 6C8D 90 0C                972E BCS loc_973A
        cmp  #$28                            ; 6C8F C9 28                9730 CMPA #$28   ; target within $28 of own level: walk
        bcc  loc_6CD5                        ; 6C91 90 42                9732 BCS loc_975B
        inc  tmp_52                          ; 6C93 EE 52 2A             9734 INC <tmp_52
        inc  tmp_52                          ; 6C96 EE 52 2A             9736 INC <tmp_52
        bra  loc_6C9E                        ; 6C99 80 03                9738 BRA loc_973B
loc_6C9B:
        eor  #$FF                            ; 6C9B 49 FF                973A NEGA
        inc  a                               ; 6C9D 1A
loc_6C9E:
        cmp  #$28                            ; 6C9E C9 28                973B CMPA #$28
        bcc  loc_6CC6                        ; 6CA0 90 24                973D BCS loc_9752
        ldx  tmp_50                          ; 6CA2 AE 50 2A             973F LDB <tmp_50
        stx  rB                              ; 6CA5 86 00
        ldx  rB                              ; 6CA7 A6 00                9741 CMPB #$28
        cpx  #$28                            ; 6CA9 E0 28
        bcc  loc_6CC6                        ; 6CAB 90 19                9743 BCS loc_9752
        ldx  zero_byte                       ; 6CAD AE 33 E6             9745 LDB >$000F   ; extended address $000F, not direct page: unmapped, always read as 0 in MAME, so the =1 and =2 branches never run
        stx  rB                              ; 6CB0 86 00
        tax                                  ; 6CB2 AA                   9748 ANDB #$0F
        lda  rB                              ; 6CB3 A5 00
        and  #$0F                            ; 6CB5 29 0F
        sta  rB                              ; 6CB7 85 00
        sax                                  ; 6CB9 22
        ldx  rB                              ; 6CBA A6 00                974A CMPB #$01
        cpx  #$01                            ; 6CBC E0 01
        beq  loc_6CD5                        ; 6CBE F0 15                974C BEQ loc_975B
        ldx  rB                              ; 6CC0 A6 00                974E CMPB #$02
        cpx  #$02                            ; 6CC2 E0 02
        beq  loc_6CCC                        ; 6CC4 F0 06                9750 BEQ loc_9756
loc_6CC6:
        sec                                  ; 6CC6 38                   9752 SUBA <tmp_50
        sbc  tmp_50                          ; 6CC7 ED 50 2A
        bcc  loc_6CD5                        ; 6CCA 90 09                9754 BCS loc_975B
loc_6CCC:
        ldx  tmp_52                          ; 6CCC AE 52 2A             9756 LDB <tmp_52
        stx  rB                              ; 6CCF 86 00
        inc  rB                              ; 6CD1 E6 00                9758 INCB
        bra  loc_6CDA                        ; 6CD3 80 05                9759 BRA loc_975D
loc_6CD5:
        ldx  tmp_51                          ; 6CD5 AE 51 2A             975B LDB <tmp_51
        stx  rB                              ; 6CD8 86 00
loc_6CDA:
        ldx  rB                              ; 6CDA A6 00                975D CMPB #$03
        cpx  #$03                            ; 6CDC E0 03
        bne  loc_6D1C                        ; 6CDE D0 3C                975F BNE loc_977E
        ldx  rB                              ; 6CE0 A6 00                9761 PSHS B
        phx                                  ; 6CE2 DA
        ldy  #85                             ; 6CE3 A0 55                9763 LDA <<5,X
        lda  (rRX),y                         ; 6CE5 B1 01
        clc                                  ; 6CE7 18                   9765 ADDA #$3F
        adc  #$3F                            ; 6CE8 69 3F
        ldy  #68                             ; 6CEA A0 44                9767 LDB <<-$0C,X
        tax                                  ; 6CEC AA
        lda  (rRX),y                         ; 6CED B1 01
        sta  rB                              ; 6CEF 85 00
        sax                                  ; 6CF1 22
        jsr  find_floor_at                   ; 6CF2 20 90 BF             9769 JSR find_floor_at   ; is there a platform above to jump to
        bcs  loc_6D19                        ; 6CF5 B0 22                976C BCS loc_977C
        lda  #$F0                            ; 6CF7 A9 F0                976E LDA #$F0
        ldx  frame_count                     ; 6CF9 AE 1F 2A             9770 LDB <frame_count
        stx  rB                              ; 6CFC 86 00
        tax                                  ; 6CFE AA                   9772 BITB #$01
        lda  rB                              ; 6CFF A5 00
        and  #$01                            ; 6D01 29 01
        sax                                  ; 6D03 22
        bne  loc_6D08                        ; 6D04 D0 02                9774 BNE loc_9778
        lda  #$10                            ; 6D06 A9 10                9776 LDA #$10   ; none: walk to one side of the screen instead
loc_6D08:
        ldy  #70                             ; 6D08 A0 46                9778 LDB <<-$0A,X
        tax                                  ; 6D0A AA
        lda  (rRX),y                         ; 6D0B B1 01
        sta  rB                              ; 6D0D 85 00
        sax                                  ; 6D0F 22
        ldy  #86                             ; 6D10 A0 56                977A STD <<6,X
        sta  (rRX),y                         ; 6D12 91 01
        iny                                  ; 6D14 C8
        lda  rB                              ; 6D15 A5 00
        sta  (rRX),y                         ; 6D17 91 01
loc_6D19:
        plx                                  ; 6D19 FA                   977C PULS B
        stx  rB                              ; 6D1A 86 00
loc_6D1C:
        rts                                  ; 6D1C 60                   977E RTS

; ---- pick_new_target: dispatch on route (low nibble of +$12); high nibble = waypoint
pick_new_target:
        ldy  #82                             ; 6D1D A0 52                977F LDA <<2,X
        lda  (rRX),y                         ; 6D1F B1 01
        and  #$0F                            ; 6D21 29 0F                9781 ANDA #$0F
        cmp  #$07                            ; 6D23 C9 07                9783 CMPA #$07
        bcc  loc_6D2A                        ; 6D25 90 03                9785 BLS loc_9788
        beq  loc_6D2A                        ; 6D27 F0 01
        cla                                  ; 6D29 62                   9787 CLRA
loc_6D2A:
        asl  a                               ; 6D2A 0A                   9788 LSLA
        ldx  #<(enemy_target_tbl-80)         ; 6D2B A2 FE                9789 LDU #enemy_target_tbl
        stx  rRU                             ; 6D2D 86 05
        ldx  #>(enemy_target_tbl-80)         ; 6D2F A2 D3
        stx  rRU+1                           ; 6D31 86 06
        clc                                  ; 6D33 18                   978C JMP [A,U]
        adc  #80                             ; 6D34 69 50
        tay                                  ; 6D36 A8
        lda  (rRU),y                         ; 6D37 B1 05
        sta  rJ+1                            ; 6D39 85 0C
        iny                                  ; 6D3B C8
        lda  (rRU),y                         ; 6D3C B1 05
        sta  rJ                              ; 6D3E 85 0B
        jmp  (rJ+$2000)                      ; 6D40 6C 0B 20

; ---- route 0: go to the player (or a level above or below if already there)
target_player:
        lda  pl_x                            ; 6D43 AD 04 31             978E LDA pl_x
        ldx  pl_floor_y                      ; 6D46 AE 1B 31             9791 LDB pl_floor_y
        stx  rB                              ; 6D49 86 00
        tax                                  ; 6D4B AA                   9794 TFR D,U
        sec                                  ; 6D4C 38
        lda  rB                              ; 6D4D A5 00
        sbc  #80                             ; 6D4F E9 50
        sta  rRU                             ; 6D51 85 05
        txa                                  ; 6D53 8A
        sbc  #0                              ; 6D54 E9 00
        sta  rRU+1                           ; 6D56 85 06
        txa                                  ; 6D58 8A
        ldy  #87                             ; 6D59 A0 57                9796 CMPB <<7,X
        tax                                  ; 6D5B AA
        lda  rB                              ; 6D5C A5 00
        cmp  (rRX),y                         ; 6D5E D1 01
        sax                                  ; 6D60 22
        bne  loc_6DA4                        ; 6D61 D0 41                9798 BNE loc_97B2
        ldy  #86                             ; 6D63 A0 56                979A SUBA <<6,X
        sec                                  ; 6D65 38
        sbc  (rRX),y                         ; 6D66 F1 01
        clc                                  ; 6D68 18                   979C ADDA #$10
        adc  #$10                            ; 6D69 69 10
        cmp  #$20                            ; 6D6B C9 20                979E CMPA #$20
        beq  loc_6D71                        ; 6D6D F0 02                97A0 BHI loc_97B2
        bcs  loc_6DA4                        ; 6D6F B0 33
loc_6D71:
        ldy  #86                             ; 6D71 A0 56                97A2 LDA <<6,X
        lda  (rRX),y                         ; 6D73 B1 01
        ldy  #87                             ; 6D75 A0 57                97A4 LDB <<7,X
        tax                                  ; 6D77 AA
        lda  (rRX),y                         ; 6D78 B1 01
        sta  rB                              ; 6D7A 85 00
        sax                                  ; 6D7C 22
        ldx  rB                              ; 6D7D A6 00                97A6 CMPB #$20
        cpx  #$20                            ; 6D7F E0 20
        beq  loc_6D8E                        ; 6D81 F0 0B                97A8 BEQ loc_97AE
        tax                                  ; 6D83 AA                   97AA SUBB #$40
        lda  rB                              ; 6D84 A5 00
        sec                                  ; 6D86 38
        sbc  #$40                            ; 6D87 E9 40
        sta  rB                              ; 6D89 85 00
        sax                                  ; 6D8B 22
        bra  loc_6D97                        ; 6D8C 80 09                97AC BRA loc_97B0
loc_6D8E:
        tax                                  ; 6D8E AA                   97AE ADDB #$40
        lda  rB                              ; 6D8F A5 00
        clc                                  ; 6D91 18
        adc  #$40                            ; 6D92 69 40
        sta  rB                              ; 6D94 85 00
        sax                                  ; 6D96 22
loc_6D97:
        tax                                  ; 6D97 AA                   97B0 TFR D,U
        sec                                  ; 6D98 38
        lda  rB                              ; 6D99 A5 00
        sbc  #80                             ; 6D9B E9 50
        sta  rRU                             ; 6D9D 85 05
        txa                                  ; 6D9F 8A
        sbc  #0                              ; 6DA0 E9 00
        sta  rRU+1                           ; 6DA2 85 06
loc_6DA4:
        ldy  #87                             ; 6DA4 A0 57                97B2 STU <<6,X
        clc                                  ; 6DA6 18
        lda  rRU                             ; 6DA7 A5 05
        adc  #80                             ; 6DA9 69 50
        sta  (rRX),y                         ; 6DAB 91 01
        dey                                  ; 6DAD 88
        lda  rRU+1                           ; 6DAE A5 06
        adc  #0                              ; 6DB0 69 00
        sta  (rRX),y                         ; 6DB2 91 01
        rts                                  ; 6DB4 60                   97B4 RTS

; ---- routes 1-5: cycle through a fixed list of (x, level) waypoints
target_route_1:
        ldx  #<(enemy_path_1-80)             ; 6DB5 A2 0E                97B5 LDU #enemy_path_1
        stx  rRU                             ; 6DB7 86 05
        ldx  #>(enemy_path_1-80)             ; 6DB9 A2 D4
        stx  rRU+1                           ; 6DBB 86 06
        lda  #$C0                            ; 6DBD A9 C0                97B8 LDA #$C0
        bra  target_next_waypoint            ; 6DBF 80 2E                97BA JMP target_next_waypoint
target_route_2:
        ldx  #<(enemy_path_2-80)             ; 6DC1 A2 28                97BD LDU #enemy_path_2
        stx  rRU                             ; 6DC3 86 05
        ldx  #>(enemy_path_2-80)             ; 6DC5 A2 D4
        stx  rRU+1                           ; 6DC7 86 06
        lda  #$90                            ; 6DC9 A9 90                97C0 LDA #$90
        bra  target_next_waypoint            ; 6DCB 80 22                97C2 JMP target_next_waypoint
target_route_3:
        ldx  #<(enemy_path_3-80)             ; 6DCD A2 3C                97C5 LDU #enemy_path_3
        stx  rRU                             ; 6DCF 86 05
        ldx  #>(enemy_path_3-80)             ; 6DD1 A2 D4
        stx  rRU+1                           ; 6DD3 86 06
        lda  #$D0                            ; 6DD5 A9 D0                97C8 LDA #$D0
        bra  target_next_waypoint            ; 6DD7 80 16                97CA JMP target_next_waypoint
target_route_4:
        ldx  #<(enemy_path_4-80)             ; 6DD9 A2 58                97CD LDU #enemy_path_4
        stx  rRU                             ; 6DDB 86 05
        ldx  #>(enemy_path_4-80)             ; 6DDD A2 D4
        stx  rRU+1                           ; 6DDF 86 06
        lda  #$D0                            ; 6DE1 A9 D0                97D0 LDA #$D0
        bra  target_next_waypoint            ; 6DE3 80 0A                97D2 JMP target_next_waypoint
target_route_5:
        ldx  #<(enemy_path_5-80)             ; 6DE5 A2 74                97D5 LDU #enemy_path_5
        stx  rRU                             ; 6DE7 86 05
        ldx  #>(enemy_path_5-80)             ; 6DE9 A2 D4
        stx  rRU+1                           ; 6DEB 86 06
        lda  #$C0                            ; 6DED A9 C0                97D8 LDA #$C0
target_next_waypoint:
        sta  tmp_50                          ; 6DEF 8D 50 2A             97DA STA <tmp_50
        ldy  #82                             ; 6DF2 A0 52                97DC LDA <<2,X
        lda  (rRX),y                         ; 6DF4 B1 01
        clc                                  ; 6DF6 18                   97DE ADDA #$10
        adc  #$10                            ; 6DF7 69 10
        cmp  tmp_50                          ; 6DF9 CD 50 2A             97E0 CMPA <tmp_50   ; tmp_50 = list length * $10
        bcc  loc_6E00                        ; 6DFC 90 02                97E2 BCS loc_97E6
        and  #$0F                            ; 6DFE 29 0F                97E4 ANDA #$0F
loc_6E00:
        ldy  #82                             ; 6E00 A0 52                97E6 STA <<2,X
        sta  (rRX),y                         ; 6E02 91 01
        and  #$F0                            ; 6E04 29 F0                97E8 ANDA #$F0
        lsr  a                               ; 6E06 4A                   97EA LSRA
        lsr  a                               ; 6E07 4A                   97EB LSRA
        lsr  a                               ; 6E08 4A                   97EC LSRA
        tax                                  ; 6E09 AA                   97ED LDD A,U
        clc                                  ; 6E0A 18
        adc  #81                             ; 6E0B 69 51
        tay                                  ; 6E0D A8
        txa                                  ; 6E0E 8A
        lda  (rRU),y                         ; 6E0F B1 05
        sta  rB                              ; 6E11 85 00
        dey                                  ; 6E13 88
        lda  (rRU),y                         ; 6E14 B1 05
        ldy  #86                             ; 6E16 A0 56                97EF STD <<6,X
        sta  (rRX),y                         ; 6E18 91 01
        iny                                  ; 6E1A C8
        lda  rB                              ; 6E1B A5 00
        sta  (rRX),y                         ; 6E1D 91 01
        rts                                  ; 6E1F 60                   97F1 RTS

; ---- route 6: a point $30 beside the player, side by pl_facing
target_beside_player_a:
        lda  pl_x                            ; 6E20 AD 04 31             97F2 LDA pl_x
        ldx  pl_facing                       ; 6E23 AE 0D 31             97F5 LDB pl_facing
        stx  rB                              ; 6E26 86 00
        beq  loc_6E37                        ; 6E28 F0 0D                97F8 BEQ loc_9804
        cmp  #$40                            ; 6E2A C9 40                97FA CMPA #$40
        beq  loc_6E30                        ; 6E2C F0 02                97FC BHI loc_9800
        bcs  loc_6E32                        ; 6E2E B0 02
loc_6E30:
        lda  #$40                            ; 6E30 A9 40                97FE LDA #$40
loc_6E32:
        sec                                  ; 6E32 38                   9800 SUBA #$30
        sbc  #$30                            ; 6E33 E9 30
        bra  loc_6E40                        ; 6E35 80 09                9802 BRA loc_980C
loc_6E37:
        cmp  #$C0                            ; 6E37 C9 C0                9804 CMPA #$C0
        bcc  loc_6E3D                        ; 6E39 90 02                9806 BCS loc_980A
        lda  #$C0                            ; 6E3B A9 C0                9808 LDA #$C0
loc_6E3D:
        clc                                  ; 6E3D 18                   980A ADDA #$30
        adc  #$30                            ; 6E3E 69 30
loc_6E40:
        ldx  pl_floor_y                      ; 6E40 AE 1B 31             980C LDB pl_floor_y
        stx  rB                              ; 6E43 86 00
        ldy  #86                             ; 6E45 A0 56                980F STD <<6,X
        sta  (rRX),y                         ; 6E47 91 01
        iny                                  ; 6E49 C8
        lda  rB                              ; 6E4A A5 00
        sta  (rRX),y                         ; 6E4C 91 01
        rts                                  ; 6E4E 60                   9811 RTS

; ---- route 7: a point $20 beside the player, opposite side
target_beside_player_b:
        lda  pl_x                            ; 6E4F AD 04 31             9812 LDA pl_x
        ldx  pl_facing                       ; 6E52 AE 0D 31             9815 LDB pl_facing
        stx  rB                              ; 6E55 86 00
        beq  loc_6E64                        ; 6E57 F0 0B                9818 BEQ loc_9824
        cmp  #$D0                            ; 6E59 C9 D0                981A CMPA #$D0
        bcc  loc_6E5F                        ; 6E5B 90 02                981C BCS loc_9820
        lda  #$D0                            ; 6E5D A9 D0                981E LDA #$D0
loc_6E5F:
        clc                                  ; 6E5F 18                   9820 ADDA #$20
        adc  #$20                            ; 6E60 69 20
        bra  loc_6E6F                        ; 6E62 80 0B                9822 BRA loc_982C
loc_6E64:
        cmp  #$30                            ; 6E64 C9 30                9824 CMPA #$30
        beq  loc_6E6A                        ; 6E66 F0 02                9826 BHI loc_982A
        bcs  loc_6E6C                        ; 6E68 B0 02
loc_6E6A:
        lda  #$30                            ; 6E6A A9 30                9828 LDA #$30
loc_6E6C:
        sec                                  ; 6E6C 38                   982A SUBA #$20
        sbc  #$20                            ; 6E6D E9 20
loc_6E6F:
        ldx  pl_floor_y                      ; 6E6F AE 1B 31             982C LDB pl_floor_y
        stx  rB                              ; 6E72 86 00
        ldy  #86                             ; 6E74 A0 56                982F STD <<6,X
        sta  (rRX),y                         ; 6E76 91 01
        iny                                  ; 6E78 C8
        lda  rB                              ; 6E79 A5 00
        sta  (rRX),y                         ; 6E7B 91 01
        rts                                  ; 6E7D 60                   9831 RTS

; ---- unreferenced variant of route 0 (adds 6 to the route on arrival); dead code
unused_target_player:
        ldy  #87                             ; 6E7E A0 57                9832 CMPB <<7,X
        lda  rB                              ; 6E80 A5 00
        cmp  (rRX),y                         ; 6E82 D1 01
        bne  loc_6EA4                        ; 6E84 D0 1E                9834 BNE loc_9849
        lda  pl_x                            ; 6E86 AD 04 31             9836 LDA pl_x
        ldy  #86                             ; 6E89 A0 56                9839 SUBA <<6,X
        sec                                  ; 6E8B 38
        sbc  (rRX),y                         ; 6E8C F1 01
        clc                                  ; 6E8E 18                   983B ADDA #$10
        adc  #$10                            ; 6E8F 69 10
        cmp  #$20                            ; 6E91 C9 20                983D CMPA #$20
        beq  loc_6E97                        ; 6E93 F0 02                983F BHI loc_9849
        bcs  loc_6EA4                        ; 6E95 B0 0D
loc_6E97:
        ldy  #82                             ; 6E97 A0 52                9841 LDA <<2,X
        lda  (rRX),y                         ; 6E99 B1 01
        clc                                  ; 6E9B 18                   9843 ADDA #$06
        adc  #$06                            ; 6E9C 69 06
        ldy  #82                             ; 6E9E A0 52                9845 STA <<2,X
        sta  (rRX),y                         ; 6EA0 91 01
        bra  loc_6EB0                        ; 6EA2 80 0C                9847 BRA loc_984E
loc_6EA4:
        lda  pl_x                            ; 6EA4 AD 04 31             9849 LDA pl_x
        ldy  #86                             ; 6EA7 A0 56                984C STD <<6,X
        sta  (rRX),y                         ; 6EA9 91 01
        iny                                  ; 6EAB C8
        lda  rB                              ; 6EAC A5 00
        sta  (rRX),y                         ; 6EAE 91 01
loc_6EB0:
        rts                                  ; 6EB0 60                   984E RTS

; ---- set_velocity_for_dir: y speed by direction, x speed by difficulty (+5 for bosses)
set_velocity_for_dir:
        ldx  #<(enemy_vert_speed_tbl-80)     ; 6EB1 A2 8E                984F LDU #enemy_vert_speed_tbl
        stx  rRU                             ; 6EB3 86 05
        ldx  #>(enemy_vert_speed_tbl-80)     ; 6EB5 A2 D4
        stx  rRU+1                           ; 6EB7 86 06
        ldy  #77                             ; 6EB9 A0 4D                9852 LDA <<-3,X
        lda  (rRX),y                         ; 6EBB B1 01
        asl  a                               ; 6EBD 0A                   9854 LSLA
        clx                                  ; 6EBE 82                   9855 LEAU A,U
        ora  #0                              ; 6EBF 09 00
        bpl  loc_6EC4                        ; 6EC1 10 01
        dex                                  ; 6EC3 CA
loc_6EC4:
        clc                                  ; 6EC4 18
        adc  rRU                             ; 6EC5 65 05
        sta  rRU                             ; 6EC7 85 05
        txa                                  ; 6EC9 8A
        adc  rRU+1                           ; 6ECA 65 06
        sta  rRU+1                           ; 6ECC 85 06
        ldy  #81                             ; 6ECE A0 51                9857 LDU ,U
        lda  (rRU),y                         ; 6ED0 B1 05
        sec                                  ; 6ED2 38
        sbc  #80                             ; 6ED3 E9 50
        sta  rT                              ; 6ED5 85 09
        dey                                  ; 6ED7 88
        lda  (rRU),y                         ; 6ED8 B1 05
        sbc  #0                              ; 6EDA E9 00
        sta  rRU+1                           ; 6EDC 85 06
        lda  rT                              ; 6EDE A5 09
        sta  rRU                             ; 6EE0 85 05
        ldy  #81                             ; 6EE2 A0 51                9859 STU ,X
        clc                                  ; 6EE4 18
        lda  rRU                             ; 6EE5 A5 05
        adc  #80                             ; 6EE7 69 50
        sta  (rRX),y                         ; 6EE9 91 01
        dey                                  ; 6EEB 88
        lda  rRU+1                           ; 6EEC A5 06
        adc  #0                              ; 6EEE 69 00
        sta  (rRX),y                         ; 6EF0 91 01
        ldx  #<(enemy_walk_speed_tbl-80)     ; 6EF2 A2 88                985B LDU #enemy_walk_speed_tbl
        stx  rRU                             ; 6EF4 86 05
        ldx  #>(enemy_walk_speed_tbl-80)     ; 6EF6 A2 D6
        stx  rRU+1                           ; 6EF8 86 06
        lda  difficulty                      ; 6EFA AD 7C 2A             985E LDA <difficulty
        ldy  #84                             ; 6EFD A0 54                9860 LDB <<4,X
        tax                                  ; 6EFF AA
        lda  (rRX),y                         ; 6F00 B1 01
        sta  rB                              ; 6F02 85 00
        sax                                  ; 6F04 22
        ldx  rB                              ; 6F05 A6 00                9862 CMPB #$0A
        cpx  #$0A                            ; 6F07 E0 0A
        bcc  loc_6F0E                        ; 6F09 90 03                9864 BCS loc_9868
        clc                                  ; 6F0B 18                   9866 ADDA #$05
        adc  #$05                            ; 6F0C 69 05
loc_6F0E:
        cmp  #$20                            ; 6F0E C9 20                9868 CMPA #$20
        bcc  loc_6F14                        ; 6F10 90 02                986A BCS loc_986E
        lda  #$1F                            ; 6F12 A9 1F                986C LDA #$1F
loc_6F14:
        asl  a                               ; 6F14 0A                   986E LSLA
        tax                                  ; 6F15 AA                   986F LDU A,U
        clc                                  ; 6F16 18
        adc  #81                             ; 6F17 69 51
        tay                                  ; 6F19 A8
        txa                                  ; 6F1A 8A
        lda  (rRU),y                         ; 6F1B B1 05
        sec                                  ; 6F1D 38
        sbc  #80                             ; 6F1E E9 50
        sta  rT                              ; 6F20 85 09
        dey                                  ; 6F22 88
        lda  (rRU),y                         ; 6F23 B1 05
        sbc  #0                              ; 6F25 E9 00
        sta  rRU+1                           ; 6F27 85 06
        lda  rT                              ; 6F29 A5 09
        sta  rRU                             ; 6F2B 85 05
        ldy  #77                             ; 6F2D A0 4D                9871 LDA <<-3,X
        lda  (rRX),y                         ; 6F2F B1 01
        beq  loc_6F64                        ; 6F31 F0 31                9873 BEQ loc_9882
        bit  #$01                            ; 6F33 89 01                9875 BITA #$01
        bne  loc_6F76                        ; 6F35 D0 3F                9877 BNE loc_9886
        clc                                  ; 6F37 18                   9879 TFR U,D   ; direction 2: negate speed
        lda  rRU                             ; 6F38 A5 05
        adc  #80                             ; 6F3A 69 50
        sta  rB                              ; 6F3C 85 00
        lda  rRU+1                           ; 6F3E A5 06
        adc  #0                              ; 6F40 69 00
        eor  #$FF                            ; 6F42 49 FF                987B COMA
        tax                                  ; 6F44 AA                   987C COMB
        lda  rB                              ; 6F45 A5 00
        eor  #$FF                            ; 6F47 49 FF
        sta  rB                              ; 6F49 85 00
        sax                                  ; 6F4B 22
        tax                                  ; 6F4C AA                   987D ADDD #$0001
        clc                                  ; 6F4D 18
        lda  rB                              ; 6F4E A5 00
        adc  #<($0001)                       ; 6F50 69 01
        sta  rB                              ; 6F52 85 00
        txa                                  ; 6F54 8A
        adc  #>($0001)                       ; 6F55 69 00
        tax                                  ; 6F57 AA                   9880 TFR D,U
        sec                                  ; 6F58 38
        lda  rB                              ; 6F59 A5 00
        sbc  #80                             ; 6F5B E9 50
        sta  rRU                             ; 6F5D 85 05
        txa                                  ; 6F5F 8A
        sbc  #0                              ; 6F60 E9 00
        sta  rRU+1                           ; 6F62 85 06
loc_6F64:
        ldy  #79                             ; 6F64 A0 4F                9882 STU <<-2,X
        clc                                  ; 6F66 18
        lda  rRU                             ; 6F67 A5 05
        adc  #80                             ; 6F69 69 50
        sta  (rRX),y                         ; 6F6B 91 01
        dey                                  ; 6F6D 88
        lda  rRU+1                           ; 6F6E A5 06
        adc  #0                              ; 6F70 69 00
        sta  (rRX),y                         ; 6F72 91 01
        bra  loc_6F83                        ; 6F74 80 0D                9884 BRA loc_988B
loc_6F76:
        stz  rB                              ; 6F76 64 00                9886 LDD #$0000
        lda  #>($0000)                       ; 6F78 A9 00
        ldy  #78                             ; 6F7A A0 4E                9889 STD <<-2,X
        sta  (rRX),y                         ; 6F7C 91 01
        iny                                  ; 6F7E C8
        lda  rB                              ; 6F7F A5 00
        sta  (rRX),y                         ; 6F81 91 01
loc_6F83:
        rts                                  ; 6F83 60                   988B RTS

; ---- move_x_bounce: apply x speed, turn around at x $08 and $F8
move_x_bounce:
        ldy  #69                             ; 6F84 A0 45                988C LDD <<-$0C,X
        lda  (rRX),y                         ; 6F86 B1 01
        sta  rB                              ; 6F88 85 00
        dey                                  ; 6F8A 88
        lda  (rRX),y                         ; 6F8B B1 01
        ldy  #79                             ; 6F8D A0 4F                988E ADDD <<-2,X
        tax                                  ; 6F8F AA
        clc                                  ; 6F90 18
        lda  rB                              ; 6F91 A5 00
        adc  (rRX),y                         ; 6F93 71 01
        sta  rB                              ; 6F95 85 00
        txa                                  ; 6F97 8A
        dey                                  ; 6F98 88
        adc  (rRX),y                         ; 6F99 71 01
        cmp  #>($0800)                       ; 6F9B C9 08                9890 CMPD #$0800
        bne  loc_6FA3                        ; 6F9D D0 04
        ldx  rB                              ; 6F9F A6 00
        cpx  #<($0800)                       ; 6FA1 E0 00
loc_6FA3:
        bcs  loc_6FD8                        ; 6FA3 B0 33                9894 BCC loc_98B0
        lda  #$00                            ; 6FA5 A9 00                9896 LDA #$00
        ldy  #77                             ; 6FA7 A0 4D                9898 STA <<-3,X
        sta  (rRX),y                         ; 6FA9 91 01
        jsr  set_anim_from_state             ; 6FAB 20 A7 FA             989A JSR set_anim_from_state
        stz  rB                              ; 6FAE 64 00                989D LDD #$0000
        lda  #>($0000)                       ; 6FB0 A9 00
        ldy  #79                             ; 6FB2 A0 4F                98A0 SUBD <<-2,X
        tax                                  ; 6FB4 AA
        sec                                  ; 6FB5 38
        lda  rB                              ; 6FB6 A5 00
        sbc  (rRX),y                         ; 6FB8 F1 01
        sta  rB                              ; 6FBA 85 00
        txa                                  ; 6FBC 8A
        dey                                  ; 6FBD 88
        sbc  (rRX),y                         ; 6FBE F1 01
        ldy  #78                             ; 6FC0 A0 4E                98A2 STD <<-2,X
        sta  (rRX),y                         ; 6FC2 91 01
        iny                                  ; 6FC4 C8
        lda  rB                              ; 6FC5 A5 00
        sta  (rRX),y                         ; 6FC7 91 01
        cla                                  ; 6FC9 62                   98A4 CLRA
        ldy  #77                             ; 6FCA A0 4D                98A5 STA <<-3,X
        sta  (rRX),y                         ; 6FCC 91 01
        jsr  set_anim_from_state             ; 6FCE 20 A7 FA             98A7 JSR set_anim_from_state
        jsr  set_velocity_for_dir            ; 6FD1 20 B1 6E             98AA JSR set_velocity_for_dir
        stz  rB                              ; 6FD4 64 00                98AD LDD #$0800
        lda  #>($0800)                       ; 6FD6 A9 08
loc_6FD8:
        cmp  #>($F800)                       ; 6FD8 C9 F8                98B0 CMPD #$F800
        bne  loc_6FE0                        ; 6FDA D0 04
        ldx  rB                              ; 6FDC A6 00
        cpx  #<($F800)                       ; 6FDE E0 00
loc_6FE0:
        bcc  loc_7018                        ; 6FE0 90 36                98B4 BLS loc_98D1
        beq  loc_7018                        ; 6FE2 F0 34
        lda  #$02                            ; 6FE4 A9 02                98B6 LDA #$02
        ldy  #77                             ; 6FE6 A0 4D                98B8 STA <<-3,X
        sta  (rRX),y                         ; 6FE8 91 01
        jsr  set_anim_from_state             ; 6FEA 20 A7 FA             98BA JSR set_anim_from_state
        stz  rB                              ; 6FED 64 00                98BD LDD #$0000
        lda  #>($0000)                       ; 6FEF A9 00
        ldy  #79                             ; 6FF1 A0 4F                98C0 SUBD <<-2,X
        tax                                  ; 6FF3 AA
        sec                                  ; 6FF4 38
        lda  rB                              ; 6FF5 A5 00
        sbc  (rRX),y                         ; 6FF7 F1 01
        sta  rB                              ; 6FF9 85 00
        txa                                  ; 6FFB 8A
        dey                                  ; 6FFC 88
        sbc  (rRX),y                         ; 6FFD F1 01
        ldy  #78                             ; 6FFF A0 4E                98C2 STD <<-2,X
        sta  (rRX),y                         ; 7001 91 01
        iny                                  ; 7003 C8
        lda  rB                              ; 7004 A5 00
        sta  (rRX),y                         ; 7006 91 01
        lda  #$02                            ; 7008 A9 02                98C4 LDA #$02
        ldy  #77                             ; 700A A0 4D                98C6 STA <<-3,X
        sta  (rRX),y                         ; 700C 91 01
        jsr  set_anim_from_state             ; 700E 20 A7 FA             98C8 JSR set_anim_from_state
        jsr  set_velocity_for_dir            ; 7011 20 B1 6E             98CB JSR set_velocity_for_dir
        stz  rB                              ; 7014 64 00                98CE LDD #$F800
        lda  #>($F800)                       ; 7016 A9 F8
loc_7018:
        ldy  #68                             ; 7018 A0 44                98D1 STD <<-$0C,X
        sta  (rRX),y                         ; 701A 91 01
        iny                                  ; 701C C8
        tax                                  ; 701D AA
        lda  rB                              ; 701E A5 00
        sta  (rRX),y                         ; 7020 91 01
        sax                                  ; 7022 22
        ldy  #100                            ; 7023 A0 64                98D3 STD <$14,X
        sta  (rRX),y                         ; 7025 91 01
        iny                                  ; 7027 C8
        lda  rB                              ; 7028 A5 00
        sta  (rRX),y                         ; 702A 91 01
        rts                                  ; 702C 60                   98D6 RTS

; ---- move_attack_pose: move both sprites, placed side by side (kick pose is horizontal)
move_attack_pose:
        ldy  #101                            ; 702D A0 65                98D7 LDD <$14,X
        lda  (rRX),y                         ; 702F B1 01
        sta  rB                              ; 7031 85 00
        dey                                  ; 7033 88
        lda  (rRX),y                         ; 7034 B1 01
        ldy  #79                             ; 7036 A0 4F                98DA ADDD <<-2,X
        tax                                  ; 7038 AA
        clc                                  ; 7039 18
        lda  rB                              ; 703A A5 00
        adc  (rRX),y                         ; 703C 71 01
        sta  rB                              ; 703E 85 00
        txa                                  ; 7040 8A
        dey                                  ; 7041 88
        adc  (rRX),y                         ; 7042 71 01
        ldy  #100                            ; 7044 A0 64                98DC STD <$14,X
        sta  (rRX),y                         ; 7046 91 01
        iny                                  ; 7048 C8
        lda  rB                              ; 7049 A5 00
        sta  (rRX),y                         ; 704B 91 01
        ldy  #77                             ; 704D A0 4D                98DF LDA <<-3,X
        lda  (rRX),y                         ; 704F B1 01
        beq  loc_7057                        ; 7051 F0 04                98E1 BEQ loc_98E7
        lda  #$F0                            ; 7053 A9 F0                98E3 LDA #$F0
        bra  loc_7059                        ; 7055 80 02                98E5 BRA loc_98E9
loc_7057:
        lda  #$10                            ; 7057 A9 10                98E7 LDA #$10
loc_7059:
        ldy  #100                            ; 7059 A0 64                98E9 ADDA <$14,X
        clc                                  ; 705B 18
        adc  (rRX),y                         ; 705C 71 01
        ldy  #68                             ; 705E A0 44                98EC STD <<-$0C,X
        sta  (rRX),y                         ; 7060 91 01
        iny                                  ; 7062 C8
        lda  rB                              ; 7063 A5 00
        sta  (rRX),y                         ; 7065 91 01
        ldy  #71                             ; 7067 A0 47                98EE LDD <<-$0A,X
        lda  (rRX),y                         ; 7069 B1 01
        sta  rB                              ; 706B 85 00
        dey                                  ; 706D 88
        lda  (rRX),y                         ; 706E B1 01
        ldy  #81                             ; 7070 A0 51                98F0 ADDD ,X
        tax                                  ; 7072 AA
        clc                                  ; 7073 18
        lda  rB                              ; 7074 A5 00
        adc  (rRX),y                         ; 7076 71 01
        sta  rB                              ; 7078 85 00
        txa                                  ; 707A 8A
        dey                                  ; 707B 88
        adc  (rRX),y                         ; 707C 71 01
        ldy  #70                             ; 707E A0 46                98F2 STD <<-$0A,X
        sta  (rRX),y                         ; 7080 91 01
        iny                                  ; 7082 C8
        lda  rB                              ; 7083 A5 00
        sta  (rRX),y                         ; 7085 91 01
        ldy  #84                             ; 7087 A0 54                98F4 LDA <<4,X
        lda  (rRX),y                         ; 7089 B1 01
        cmp  #$01                            ; 708B C9 01                98F6 CMPA #$01   ; type 1: second half sits 3 lower
        bne  loc_70A5                        ; 708D D0 16                98F8 BNE loc_9901
        ldy  #71                             ; 708F A0 47                98FA LDD <<-$0A,X
        lda  (rRX),y                         ; 7091 B1 01
        sta  rB                              ; 7093 85 00
        dey                                  ; 7095 88
        lda  (rRX),y                         ; 7096 B1 01
        tax                                  ; 7098 AA                   98FC SUBD #$0300
        sec                                  ; 7099 38
        lda  rB                              ; 709A A5 00
        sbc  #<($0300)                       ; 709C E9 00
        sta  rB                              ; 709E 85 00
        txa                                  ; 70A0 8A
        sbc  #>($0300)                       ; 70A1 E9 03
        bra  loc_70AE                        ; 70A3 80 09                98FF BRA loc_9903
loc_70A5:
        ldy  #71                             ; 70A5 A0 47                9901 LDD <<-$0A,X
        lda  (rRX),y                         ; 70A7 B1 01
        sta  rB                              ; 70A9 85 00
        dey                                  ; 70AB 88
        lda  (rRX),y                         ; 70AC B1 01
loc_70AE:
        ldy  #102                            ; 70AE A0 66                9903 STD <$16,X
        sta  (rRX),y                         ; 70B0 91 01
        iny                                  ; 70B2 C8
        lda  rB                              ; 70B3 A5 00
        sta  (rRX),y                         ; 70B5 91 01
        rts                                  ; 70B7 60                   9906 RTS

; ---- check_ledge: floor 5 ahead? if not, state = 2 (fall) and carry set
check_ledge:
        ldy  #70                             ; 70B8 A0 46                9907 LDA <<-$0A,X
        lda  (rRX),y                         ; 70BA B1 01
        dec  a                               ; 70BC 3A                   9909 DECA
        ldy  #77                             ; 70BD A0 4D                990A LDB <<-3,X
        tax                                  ; 70BF AA
        lda  (rRX),y                         ; 70C0 B1 01
        sta  rB                              ; 70C2 85 00
        sax                                  ; 70C4 22
        beq  loc_70CD                        ; 70C5 F0 06                990C BEQ loc_9912
        ldx  #$FB                            ; 70C7 A2 FB                990E LDB #$FB
        stx  rB                              ; 70C9 86 00
        bra  loc_70D1                        ; 70CB 80 04                9910 BRA loc_9914
loc_70CD:
        ldx  #$05                            ; 70CD A2 05                9912 LDB #$05
        stx  rB                              ; 70CF 86 00
loc_70D1:
        ldy  #68                             ; 70D1 A0 44                9914 ADDB <<-$0C,X
        tax                                  ; 70D3 AA
        lda  rB                              ; 70D4 A5 00
        clc                                  ; 70D6 18
        adc  (rRX),y                         ; 70D7 71 01
        sta  rB                              ; 70D9 85 00
        sax                                  ; 70DB 22
        jsr  find_floor_at                   ; 70DC 20 90 BF             9916 JSR find_floor_at
        bcs  loc_70EB                        ; 70DF B0 0A                9919 BCS loc_9921
        lda  #$02                            ; 70E1 A9 02                991B LDA #$02
        ldy  #65                             ; 70E3 A0 41                991D STA <<-$0F,X
        sta  (rRX),y                         ; 70E5 91 01
        eor  #$FF                            ; 70E7 49 FF                991F COMA
        sec                                  ; 70E9 38
        rts                                  ; 70EA 60                   9920 RTS
loc_70EB:
        cla                                  ; 70EB 62                   9921 CLRA
        clc                                  ; 70EC 18
        rts                                  ; 70ED 60                   9922 RTS

; ---- unreferenced: dispatch on stage_index to the sound calls listed at $E053
unused_stage_sound:
        ldx  #<(stage_tune_stub_tbl-80)      ; 70EE A2 96                9923 LDU #stage_tune_stub_tbl
        stx  rRU                             ; 70F0 86 05
        ldx  #>(stage_tune_stub_tbl-80)      ; 70F2 A2 D4
        stx  rRU+1                           ; 70F4 86 06
        lda  stage_in_loop                   ; 70F6 AD 79 2A             9926 LDA <stage_in_loop
        asl  a                               ; 70F9 0A                   9928 LSLA
        clc                                  ; 70FA 18                   9929 JMP [A,U]
        adc  #80                             ; 70FB 69 50
        tay                                  ; 70FD A8
        lda  (rRU),y                         ; 70FE B1 05
        sta  rJ+1                            ; 7100 85 0C
        iny                                  ; 7102 C8
        lda  (rRU),y                         ; 7103 B1 05
        sta  rJ                              ; 7105 85 0B
        jmp  (rJ+$2000)                      ; 7107 6C 0B 20

; ---- check_enemy_player_hits: apply hit flags to enemies; else test contact with player
check_enemy_player_hits:
        ldx  #<(enemy_ix-80)                 ; 710A A2 60                992B LDX #enemy_ix
        stx  rRX                             ; 710C 86 01
        ldx  #>(enemy_ix-80)                 ; 710E A2 31
        stx  rRX+1                           ; 7110 86 02
        ldx  #$03                            ; 7112 A2 03                992E LDB #$03
        stx  rB                              ; 7114 86 00
        lda  boss_round                      ; 7116 AD 98 2A             9930 LDA <boss_round
        bne  loc_711F                        ; 7119 D0 04                9932 BNE loc_9936
        ldx  #$05                            ; 711B A2 05                9934 LDB #$05   ; bosses are excluded from this loop
        stx  rB                              ; 711D 86 00
loc_711F:
        ldx  rB                              ; 711F A6 00                9936 STB <tmp_50
        stx  tmp_50                          ; 7121 8E 50 2A
contact_loop:
        ldy  #65                             ; 7124 A0 41                9938 LDA <<-$0F,X
        lda  (rRX),y                         ; 7126 B1 01
        cmp  #$07                            ; 7128 C9 07                993A CMPA #$07
        bcc  loc_712F                        ; 712A 90 03                993C LBCC contact_next
        jmp  contact_next                    ; 712C 4C CA 72
loc_712F:
        ldy  #64                             ; 712F A0 40                9940 LDA <<-$10,X
        lda  (rRX),y                         ; 7131 B1 01
        bne  loc_7138                        ; 7133 D0 03                9942 LBEQ contact_next
        jmp  contact_next                    ; 7135 4C CA 72
loc_7138:
        ldy  #88                             ; 7138 A0 58                9946 LDA <<8,X
        lda  (rRX),y                         ; 713A B1 01
        cmp  #$FF                            ; 713C C9 FF                9948 CMPA #$FF   ; $FF: cannot be hit
        bne  loc_7143                        ; 713E D0 03                994A LBEQ contact_next
        jmp  contact_next                    ; 7140 4C CA 72
loc_7143:
        bit  #$C0                            ; 7143 89 C0                994E BITA #$C0   ; bits 6-7: enemy has been hit
        beq  loc_714A                        ; 7145 F0 03                9950 BNE enemy_take_hit
        jmp  enemy_take_hit                  ; 7147 4C FB 71
loc_714A:
        ldy  #120                            ; 714A A0 78                9952 LDA <$28,X
        lda  (rRX),y                         ; 714C B1 01
        ldy  #88                             ; 714E A0 58                9955 STA <<8,X
        sta  (rRX),y                         ; 7150 91 01
        cmp  #$FF                            ; 7152 C9 FF                9957 CMPA #$FF
        bne  loc_7159                        ; 7154 D0 03                9959 LBEQ contact_next
        jmp  contact_next                    ; 7156 4C CA 72
loc_7159:
        bit  #$C0                            ; 7159 89 C0                995D BITA #$C0
        beq  loc_7160                        ; 715B F0 03                995F BNE enemy_take_hit
        jmp  enemy_take_hit                  ; 715D 4C FB 71
loc_7160:
        bit  #$02                            ; 7160 89 02                9961 BITA #$02
        beq  loc_7167                        ; 7162 F0 03                9963 LBNE contact_next
        jmp  contact_next                    ; 7164 4C CA 72
loc_7167:
        lda  pl_airborne                     ; 7167 AD 13 31             9967 LDA pl_airborne   ; no contact damage while pl_airborne is set
        beq  loc_716F                        ; 716A F0 03                996A LBNE contact_next
        jmp  contact_next                    ; 716C 4C CA 72
loc_716F:
        ldy  #68                             ; 716F A0 44                996E LDA <<-$0C,X
        lda  (rRX),y                         ; 7171 B1 01
        sec                                  ; 7173 38                   9970 SUBA pl_x
        sbc  pl_x                            ; 7174 ED 04 31
        clc                                  ; 7177 18                   9973 ADDA #$08
        adc  #$08                            ; 7178 69 08
        cmp  #$10                            ; 717A C9 10                9975 CMPA #$10
        beq  loc_7183                        ; 717C F0 05                9977 LBHI loc_9A3E
        bcc  loc_7183                        ; 717E 90 03
        jmp  loc_72E0                        ; 7180 4C E0 72
loc_7183:
        ldy  #70                             ; 7183 A0 46                997B LDA <<-$0A,X
        lda  (rRX),y                         ; 7185 B1 01
        sec                                  ; 7187 38                   997D SUBA pl_y
        sbc  pl_y                            ; 7188 ED 06 31
        clc                                  ; 718B 18                   9980 ADDA #$08
        adc  #$08                            ; 718C 69 08
        cmp  #$1C                            ; 718E C9 1C                9982 CMPA #$1C
        beq  loc_7197                        ; 7190 F0 05                9984 LBHI contact_next
        bcc  loc_7197                        ; 7192 90 03
        jmp  contact_next                    ; 7194 4C CA 72
loc_7197:
        stz  pl_knock_left                   ; 7197 9C 11 31             9988 CLR pl_knock_left
        lda  pl_x                            ; 719A AD 04 31             998B LDA pl_x
        ldy  #68                             ; 719D A0 44                998E CMPA <<-$0C,X
        cmp  (rRX),y                         ; 719F D1 01
        bcs  loc_71A6                        ; 71A1 B0 03                9990 BCC loc_9995
        inc  pl_knock_left                   ; 71A3 EE 11 31             9992 INC pl_knock_left
loc_71A6:
        ldx  contact_lock                    ; 71A6 AE 32 30             9995 TST contact_lock
        beq  loc_71AE                        ; 71A9 F0 03                9998 LBNE loc_9A3D   ; one hit at a time
        jmp  loc_72DF                        ; 71AB 4C DF 72
loc_71AE:
        stz  pl_action                       ; 71AE 9C 1A 31             999C CLR pl_action
        inc  contact_lock                    ; 71B1 EE 32 30             999F INC contact_lock
        lda  #$F0                            ; 71B4 A9 F0                99A2 LDA #$F0
        ldx  pl_x                            ; 71B6 AE 04 31             99A4 LDB pl_x
        stx  rB                              ; 71B9 86 00
        ldy  #68                             ; 71BB A0 44                99A7 CMPB <<-$0C,X
        tax                                  ; 71BD AA
        lda  rB                              ; 71BE A5 00
        cmp  (rRX),y                         ; 71C0 D1 01
        sax                                  ; 71C2 22
        bmi  loc_71C7                        ; 71C3 30 02                99A9 BMI loc_99AD
        lda  #$10                            ; 71C5 A9 10                99AB LDA #$10
loc_71C7:
        ldy  #86                             ; 71C7 A0 56                99AD STA <<6,X   ; retreat target just beside the player
        sta  (rRX),y                         ; 71C9 91 01
        ldy  #85                             ; 71CB A0 55                99AF LDB <<5,X
        lda  (rRX),y                         ; 71CD B1 01
        sta  rB                              ; 71CF 85 00
        lda  pl_x                            ; 71D1 AD 04 31             99B1 LDA pl_x
        cmp  #$28                            ; 71D4 C9 28                99B4 CMPA #$28
        bcc  loc_71DC                        ; 71D6 90 04                99B6 BCS loc_99BC
        cmp  #$D8                            ; 71D8 C9 D8                99B8 CMPA #$D8
        bcc  loc_71EF                        ; 71DA 90 13                99BA BCS loc_99C4
loc_71DC:
        ldx  #$60                            ; 71DC A2 60                99BC LDB #$60
        stx  rB                              ; 71DE 86 00
        ldy  #87                             ; 71E0 A0 57                99BE CMPB <<7,X
        lda  rB                              ; 71E2 A5 00
        cmp  (rRX),y                         ; 71E4 D1 01
        bne  loc_71EF                        ; 71E6 D0 07                99C0 BNE loc_99C4
        lda  rB                              ; 71E8 A5 00                99C2 ADDB #$40
        clc                                  ; 71EA 18
        adc  #$40                            ; 71EB 69 40
        sta  rB                              ; 71ED 85 00
loc_71EF:
        ldy  #87                             ; 71EF A0 57                99C4 STB <<7,X
        lda  rB                              ; 71F1 A5 00
        sta  (rRX),y                         ; 71F3 91 01
        jsr  player_take_hit                 ; 71F5 20 E8 A0             99C6 JSR player_take_hit   ; player hit
        jmp  loc_72DF                        ; 71F8 4C DF 72             99C9 BRA loc_9A3D
enemy_take_hit:
        ldy  #88                             ; 71FB A0 58                99CB LDA <<8,X
        lda  (rRX),y                         ; 71FD B1 01
        ldy  #120                            ; 71FF A0 78                99CD STA <$28,X
        sta  (rRX),y                         ; 7201 91 01
        ldy  #65                             ; 7203 A0 41                99D0 LDA <<-$0F,X
        lda  (rRX),y                         ; 7205 B1 01
        cmp  #$04                            ; 7207 C9 04                99D2 CMPA #$04
        bne  loc_720E                        ; 7209 D0 03                99D4 BEQ contact_next
        jmp  contact_next                    ; 720B 4C CA 72
loc_720E:
        cmp  #$05                            ; 720E C9 05                99D6 CMPA #$05
        bne  loc_7215                        ; 7210 D0 03                99D8 BEQ contact_next
        jmp  contact_next                    ; 7212 4C CA 72
loc_7215:
        cmp  #$06                            ; 7215 C9 06                99DA CMPA #$06
        bne  loc_721C                        ; 7217 D0 03                99DC BEQ contact_next
        jmp  contact_next                    ; 7219 4C CA 72
loc_721C:
        ldy  #88                             ; 721C A0 58                99DE LDA <<8,X
        lda  (rRX),y                         ; 721E B1 01
        ldx  #<($0500-80)                    ; 7220 A2 B0                99E0 LDU #$0500
        stx  rRU                             ; 7222 86 05
        ldx  #>($0500-80)                    ; 7224 A2 04
        stx  rRU+1                           ; 7226 86 06
        bit  #$20                            ; 7228 89 20                99E3 BITA #$20   ; bit5: knocked to the left
        beq  loc_7234                        ; 722A F0 08                99E5 BEQ loc_99EA
        ldx  #<($FB00-80)                    ; 722C A2 B0                99E7 LDU #$FB00
        stx  rRU                             ; 722E 86 05
        ldx  #>($FB00-80)                    ; 7230 A2 FA
        stx  rRU+1                           ; 7232 86 06
loc_7234:
        ldy  #79                             ; 7234 A0 4F                99EA STU <<-2,X
        tax                                  ; 7236 AA
        clc                                  ; 7237 18
        lda  rRU                             ; 7238 A5 05
        adc  #80                             ; 723A 69 50
        sta  (rRX),y                         ; 723C 91 01
        dey                                  ; 723E 88
        lda  rRU+1                           ; 723F A5 06
        adc  #0                              ; 7241 69 00
        sta  (rRX),y                         ; 7243 91 01
        sax                                  ; 7245 22
        ldx  #<($0300-80)                    ; 7246 A2 B0                99EC LDU #$0300
        stx  rRU                             ; 7248 86 05
        ldx  #>($0300-80)                    ; 724A A2 02
        stx  rRU+1                           ; 724C 86 06
        ldy  #81                             ; 724E A0 51                99EF STU ,X
        tax                                  ; 7250 AA
        clc                                  ; 7251 18
        lda  rRU                             ; 7252 A5 05
        adc  #80                             ; 7254 69 50
        sta  (rRX),y                         ; 7256 91 01
        dey                                  ; 7258 88
        lda  rRU+1                           ; 7259 A5 06
        adc  #0                              ; 725B 69 00
        sta  (rRX),y                         ; 725D 91 01
        sax                                  ; 725F 22
        ldx  #$04                            ; 7260 A2 04                99F1 LDB #$04
        stx  rB                              ; 7262 86 00
        bit  #$80                            ; 7264 89 80                99F3 BITA #$80   ; bit7: arc knock-back (state 5) instead of straight (state 4)
        beq  loc_728B                        ; 7266 F0 23                99F5 BEQ loc_9A0A
        stz  rB                              ; 7268 64 00                99F7 LDD #$0300
        lda  #>($0300)                       ; 726A A9 03
        ldy  #80                             ; 726C A0 50                99FA STD ,X
        sta  (rRX),y                         ; 726E 91 01
        iny                                  ; 7270 C8
        lda  rB                              ; 7271 A5 00
        sta  (rRX),y                         ; 7273 91 01
        ldy  #78                             ; 7275 A0 4E                99FC LDA <<-2,X
        lda  (rRX),y                         ; 7277 B1 01
        bmi  loc_7280                        ; 7279 30 05                99FE BMI loc_9A04
        sec                                  ; 727B 38                   9A00 SUBA #$03
        sbc  #$03                            ; 727C E9 03
        bra  loc_7283                        ; 727E 80 03                9A02 BRA loc_9A06
loc_7280:
        clc                                  ; 7280 18                   9A04 ADDA #$03
        adc  #$03                            ; 7281 69 03
loc_7283:
        ldy  #78                             ; 7283 A0 4E                9A06 STA <<-2,X
        sta  (rRX),y                         ; 7285 91 01
        ldx  #$05                            ; 7287 A2 05                9A08 LDB #$05
        stx  rB                              ; 7289 86 00
loc_728B:
        ldy  #65                             ; 728B A0 41                9A0A STB <<-$0F,X
        lda  rB                              ; 728D A5 00
        sta  (rRX),y                         ; 728F 91 01
        ldy  #89                             ; 7291 A0 59                9A0C CLR <<9,X
        cla                                  ; 7293 62
        sta  (rRX),y                         ; 7294 91 01
        ldx  #$03                            ; 7296 A2 03                9A0E LDB #$03
        stx  rB                              ; 7298 86 00
        lda  boss_round                      ; 729A AD 98 2A             9A10 LDA <boss_round
        cmp  #$01                            ; 729D C9 01                9A12 CMPA #$01
        beq  loc_72A5                        ; 729F F0 04                9A14 BEQ loc_9A18
        ldx  #$05                            ; 72A1 A2 05                9A16 LDB #$05
        stx  rB                              ; 72A3 86 00
loc_72A5:
        ldx  rB                              ; 72A5 A6 00                9A18 CMPB <enemies_left
        cpx  enemies_left                    ; 72A7 EC 87 2A
        bcs  loc_72AF                        ; 72AA B0 03                9A1A BCC loc_9A1F
        inc  spawn_pending                   ; 72AC EE 66 30             9A1C INC spawn_pending   ; queue a replacement if enough enemies remain
loc_72AF:
        lda  enemies_left                    ; 72AF AD 87 2A             9A1F LDA <enemies_left
        beq  loc_72C3                        ; 72B2 F0 0F                9A21 BEQ loc_9A2F
        dec  enemies_left                    ; 72B4 CE 87 2A             9A23 DEC <enemies_left   ; one fewer enemy to defeat
        bne  loc_72C3                        ; 72B7 D0 0A                9A25 BNE loc_9A2F
        lda  stage_phase                     ; 72B9 AD 9A 2A             9A27 LDA <stage_phase
        bne  loc_72C3                        ; 72BC D0 05                9A29 BNE loc_9A2F
        lda  #$80                            ; 72BE A9 80                9A2B LDA #$80   ; first wave gone: start run_boss_intro
        sta  midstage_timer                  ; 72C0 8D C8 2A             9A2D STA <midstage_timer
loc_72C3:
        ldx  #$03                            ; 72C3 A2 03                9A2F LDB #$03
        stx  rB                              ; 72C5 86 00
        jsr  set_anim_from_type              ; 72C7 20 AD FA             9A31 JSR set_anim_from_type   ; type animation 3 (knocked)
contact_next:
        tax                                  ; 72CA AA                   9A34 LEAX <$40,X
        clc                                  ; 72CB 18
        lda  rRX                             ; 72CC A5 01
        adc  #64                             ; 72CE 69 40
        sta  rRX                             ; 72D0 85 01
        bcc  loc_72D6                        ; 72D2 90 02
        inc  rRX+1                           ; 72D4 E6 02
loc_72D6:
        txa                                  ; 72D6 8A
        dec  tmp_50                          ; 72D7 CE 50 2A             9A37 DEC <tmp_50
        beq  loc_72DF                        ; 72DA F0 03                9A39 LBNE contact_loop
        jmp  contact_loop                    ; 72DC 4C 24 71
loc_72DF:
        rts                                  ; 72DF 60                   9A3D RTS
loc_72E0:
        ldy  #91                             ; 72E0 A0 5B                9A3E CLR <<$0B,X
        cla                                  ; 72E2 62
        sta  (rRX),y                         ; 72E3 91 01
        bra  contact_next                    ; 72E5 80 E3                9A40 BRA contact_next

; ---- check_boss_attack_hit: hit box chosen by boss_state and facing
check_boss_attack_hit:
        lda  boss_round                      ; 72E7 AD 98 2A             9A42 LDA <boss_round
        cmp  #$01                            ; 72EA C9 01                9A44 CMPA #$01
        bne  loc_72DF                        ; 72EC D0 F1                9A46 BNE loc_9A3D
        lda  pl_airborne                     ; 72EE AD 13 31             9A48 LDA pl_airborne
        bne  loc_72DF                        ; 72F1 D0 EC                9A4B LBNE loc_9A3D
        lda  boss_state                      ; 72F3 AD A1 32             9A4F LDA boss_state
        cmp  #$06                            ; 72F6 C9 06                9A52 CMPA #$06   ; states above 6 have no hit box
        beq  loc_72FC                        ; 72F8 F0 02                9A54 BHI loc_9A3D
        bcs  loc_72DF                        ; 72FA B0 E3
loc_72FC:
        ldx  boss_dir                        ; 72FC AE AD 32             9A56 LDB boss_dir
        stx  rB                              ; 72FF 86 00
        beq  loc_7306                        ; 7301 F0 03                9A59 BEQ loc_9A5D
        clc                                  ; 7303 18                   9A5B ADDA #$07   ; second half of the table is for the other facing
        adc  #$07                            ; 7304 69 07
loc_7306:
        ldx  #<(boss_ctl_ix-80)              ; 7306 A2 60                9A5D LDX #boss_ctl_ix
        stx  rRX                             ; 7308 86 01
        ldx  #>(boss_ctl_ix-80)              ; 730A A2 32
        stx  rRX+1                           ; 730C 86 02
        ldx  #<(boss_hit_check_tbl-80)       ; 730E A2 A0                9A60 LDU #boss_hit_check_tbl
        stx  rRU                             ; 7310 86 05
        ldx  #>(boss_hit_check_tbl-80)       ; 7312 A2 D4
        stx  rRU+1                           ; 7314 86 06
        asl  a                               ; 7316 0A                   9A63 LSLA
        clc                                  ; 7317 18                   9A64 JSR [A,U]
        adc  #80                             ; 7318 69 50
        tay                                  ; 731A A8
        lda  (rRU),y                         ; 731B B1 05
        sta  rJ+1                            ; 731D 85 0C
        iny                                  ; 731F C8
        lda  (rRU),y                         ; 7320 B1 05
        sta  rJ                              ; 7322 85 0B
        jsr  rcall_J                         ; 7324 20 98 E2
        bcc  loc_72DF                        ; 7327 90 B6                9A66 BCC loc_9A3D
        stz  pl_knock_left                   ; 7329 9C 11 31             9A68 CLR pl_knock_left
        lda  pl_x                            ; 732C AD 04 31             9A6B LDA pl_x
        ldy  #68                             ; 732F A0 44                9A6E CMPA <<-$0C,X
        cmp  (rRX),y                         ; 7331 D1 01
        bcs  loc_7338                        ; 7333 B0 03                9A70 BCC loc_9A75
        inc  pl_knock_left                   ; 7335 EE 11 31             9A72 INC pl_knock_left
loc_7338:
        ldx  contact_lock                    ; 7338 AE 32 30             9A75 TST contact_lock
        bne  loc_72DF                        ; 733B D0 A2                9A78 LBNE loc_9A3D
        stz  pl_action                       ; 733D 9C 1A 31             9A7C CLR pl_action
        inc  contact_lock                    ; 7340 EE 32 30             9A7F INC contact_lock
        jmp  player_take_hit                 ; 7343 4C E8 A0             9A82 JMP player_take_hit   ; player hit

; ---- hit box tests (X = boss control record): carry set = player touched
hitbox_body:
        ldy  #68                             ; 7346 A0 44                9A85 LDA <<-$0C,X
        lda  (rRX),y                         ; 7348 B1 01
        sec                                  ; 734A 38                   9A87 SUBA #$08
        sbc  #$08                            ; 734B E9 08
        sec                                  ; 734D 38                   9A89 SUBA pl_x
        sbc  pl_x                            ; 734E ED 04 31
        clc                                  ; 7351 18                   9A8C ADDA #$12
        adc  #$12                            ; 7352 69 12
        cmp  #$1F                            ; 7354 C9 1F                9A8E CMPA #$1F
        beq  loc_735A                        ; 7356 F0 02                9A90 BHI loc_9A9F
        bcs  loc_736F                        ; 7358 B0 15
loc_735A:
        ldy  #70                             ; 735A A0 46                9A92 LDA <<-$0A,X
        lda  (rRX),y                         ; 735C B1 01
        sec                                  ; 735E 38                   9A94 SUBA pl_y
        sbc  pl_y                            ; 735F ED 06 31
        clc                                  ; 7362 18                   9A97 ADDA #$08
        adc  #$08                            ; 7363 69 08
        cmp  #$18                            ; 7365 C9 18                9A99 CMPA #$18
        beq  loc_736B                        ; 7367 F0 02                9A9B BHI loc_9A9F
        bcs  loc_736F                        ; 7369 B0 04
loc_736B:
        eor  #$FF                            ; 736B 49 FF                9A9D COMA
        sec                                  ; 736D 38
        rts                                  ; 736E 60                   9A9E RTS
loc_736F:
        cla                                  ; 736F 62                   9A9F CLRA
        clc                                  ; 7370 18
        rts                                  ; 7371 60                   9AA0 RTS
hitbox_body_or_limb:
        ldy  #68                             ; 7372 A0 44                9AA1 LDA <<-$0C,X
        lda  (rRX),y                         ; 7374 B1 01
        sec                                  ; 7376 38                   9AA3 SUBA #$08
        sbc  #$08                            ; 7377 E9 08
        sec                                  ; 7379 38                   9AA5 SUBA pl_x
        sbc  pl_x                            ; 737A ED 04 31
        clc                                  ; 737D 18                   9AA8 ADDA #$14
        adc  #$14                            ; 737E 69 14
        cmp  #$28                            ; 7380 C9 28                9AAA CMPA #$28
        beq  loc_7386                        ; 7382 F0 02                9AAC BHI loc_9AB9
        bcs  loc_7397                        ; 7384 B0 11
loc_7386:
        ldy  #70                             ; 7386 A0 46                9AAE LDA <<-$0A,X
        lda  (rRX),y                         ; 7388 B1 01
        sec                                  ; 738A 38                   9AB0 SUBA pl_y
        sbc  pl_y                            ; 738B ED 06 31
        clc                                  ; 738E 18                   9AB3 ADDA #$08
        adc  #$08                            ; 738F 69 08
        cmp  #$18                            ; 7391 C9 18                9AB5 CMPA #$18
        bcc  loc_73CC                        ; 7393 90 37                9AB7 BLS loc_9ADC
        beq  loc_73CC                        ; 7395 F0 35
loc_7397:
        ldy  #128                            ; 7397 A0 80                9AB9 LDA <$30,X
        lda  (rRX),y                         ; 7399 B1 01
        beq  loc_73D0                        ; 739B F0 33                9ABC BEQ loc_9ADE
        ldy  #132                            ; 739D A0 84                9ABE LDA <$34,X
        lda  (rRX),y                         ; 739F B1 01
        sec                                  ; 73A1 38                   9AC1 SUBA #$08
        sbc  #$08                            ; 73A2 E9 08
        ldy  #77                             ; 73A4 A0 4D                9AC3 LDB <<-3,X
        tax                                  ; 73A6 AA
        lda  (rRX),y                         ; 73A7 B1 01
        sta  rB                              ; 73A9 85 00
        sax                                  ; 73AB 22
        beq  loc_73B1                        ; 73AC F0 03                9AC5 BEQ loc_9AC9
        clc                                  ; 73AE 18                   9AC7 ADDA #$10
        adc  #$10                            ; 73AF 69 10
loc_73B1:
        sec                                  ; 73B1 38                   9AC9 SUBA pl_x
        sbc  pl_x                            ; 73B2 ED 04 31
        clc                                  ; 73B5 18                   9ACC ADDA #$10
        adc  #$10                            ; 73B6 69 10
        cmp  #$20                            ; 73B8 C9 20                9ACE CMPA #$20
        beq  loc_73BE                        ; 73BA F0 02                9AD0 BHI loc_9ADE
        bcs  loc_73D0                        ; 73BC B0 12
loc_73BE:
        ldy  #134                            ; 73BE A0 86                9AD2 LDA <$36,X
        lda  (rRX),y                         ; 73C0 B1 01
        sec                                  ; 73C2 38                   9AD5 SUBA pl_y
        sbc  pl_y                            ; 73C3 ED 06 31
        cmp  #$18                            ; 73C6 C9 18                9AD8 CMPA #$18
        beq  loc_73CC                        ; 73C8 F0 02                9ADA BHI loc_9ADE
        bcs  loc_73D0                        ; 73CA B0 04
loc_73CC:
        eor  #$FF                            ; 73CC 49 FF                9ADC COMA
        sec                                  ; 73CE 38
        rts                                  ; 73CF 60                   9ADD RTS
loc_73D0:
        cla                                  ; 73D0 62                   9ADE CLRA
        clc                                  ; 73D1 18
        rts                                  ; 73D2 60                   9ADF RTS
hitbox_wide:
        ldy  #68                             ; 73D3 A0 44                9AE0 LDA <<-$0C,X
        lda  (rRX),y                         ; 73D5 B1 01
        sec                                  ; 73D7 38                   9AE2 SUBA #$08
        sbc  #$08                            ; 73D8 E9 08
        sec                                  ; 73DA 38                   9AE4 SUBA pl_x
        sbc  pl_x                            ; 73DB ED 04 31
        clc                                  ; 73DE 18                   9AE7 ADDA #$18
        adc  #$18                            ; 73DF 69 18
        cmp  #$30                            ; 73E1 C9 30                9AE9 CMPA #$30
        beq  loc_73E7                        ; 73E3 F0 02                9AEB LBHI loc_9AFE
        bcs  loc_73FC                        ; 73E5 B0 15
loc_73E7:
        ldy  #70                             ; 73E7 A0 46                9AEF LDA <<-$0A,X
        lda  (rRX),y                         ; 73E9 B1 01
        sec                                  ; 73EB 38                   9AF1 SUBA pl_y
        sbc  pl_y                            ; 73EC ED 06 31
        clc                                  ; 73EF 18                   9AF4 ADDA #$08
        adc  #$08                            ; 73F0 69 08
        cmp  #$10                            ; 73F2 C9 10                9AF6 CMPA #$10
        beq  loc_73F8                        ; 73F4 F0 02                9AF8 LBHI loc_9AFE
        bcs  loc_73FC                        ; 73F6 B0 04
loc_73F8:
        eor  #$FF                            ; 73F8 49 FF                9AFC COMA
        sec                                  ; 73FA 38
        rts                                  ; 73FB 60                   9AFD RTS
loc_73FC:
        cla                                  ; 73FC 62                   9AFE CLRA
        clc                                  ; 73FD 18
        rts                                  ; 73FE 60                   9AFF RTS
hitbox_medium_wide:
        ldy  #68                             ; 73FF A0 44                9B00 LDA <<-$0C,X
        lda  (rRX),y                         ; 7401 B1 01
        sec                                  ; 7403 38                   9B02 SUBA #$08
        sbc  #$08                            ; 7404 E9 08
        sec                                  ; 7406 38                   9B04 SUBA pl_x
        sbc  pl_x                            ; 7407 ED 04 31
        clc                                  ; 740A 18                   9B07 ADDA #$17
        adc  #$17                            ; 740B 69 17
        cmp  #$2E                            ; 740D C9 2E                9B09 CMPA #$2E
        beq  loc_7413                        ; 740F F0 02                9B0B LBHI loc_9B1E
        bcs  loc_7428                        ; 7411 B0 15
loc_7413:
        ldy  #70                             ; 7413 A0 46                9B0F LDA <<-$0A,X
        lda  (rRX),y                         ; 7415 B1 01
        sec                                  ; 7417 38                   9B11 SUBA pl_y
        sbc  pl_y                            ; 7418 ED 06 31
        clc                                  ; 741B 18                   9B14 ADDA #$08
        adc  #$08                            ; 741C 69 08
        cmp  #$18                            ; 741E C9 18                9B16 CMPA #$18
        beq  loc_7424                        ; 7420 F0 02                9B18 LBHI loc_9B1E
        bcs  loc_7428                        ; 7422 B0 04
loc_7424:
        eor  #$FF                            ; 7424 49 FF                9B1C COMA
        sec                                  ; 7426 38
        rts                                  ; 7427 60                   9B1D RTS
loc_7428:
        cla                                  ; 7428 62                   9B1E CLRA
        clc                                  ; 7429 18
        rts                                  ; 742A 60                   9B1F RTS
hitbox_one_side:
        ldy  #68                             ; 742B A0 44                9B20 LDA <<-$0C,X
        lda  (rRX),y                         ; 742D B1 01
        sec                                  ; 742F 38                   9B22 SUBA #$08
        sbc  #$08                            ; 7430 E9 08
        sec                                  ; 7432 38                   9B24 SUBA pl_x
        sbc  pl_x                            ; 7433 ED 04 31
        clc                                  ; 7436 18                   9B27 ADDA #$0D
        adc  #$0D                            ; 7437 69 0D
        cmp  #$1E                            ; 7439 C9 1E                9B29 CMPA #$1E
        beq  loc_743F                        ; 743B F0 02                9B2B LBHI loc_9B3E
        bcs  loc_7454                        ; 743D B0 15
loc_743F:
        ldy  #70                             ; 743F A0 46                9B2F LDA <<-$0A,X
        lda  (rRX),y                         ; 7441 B1 01
        sec                                  ; 7443 38                   9B31 SUBA pl_y
        sbc  pl_y                            ; 7444 ED 06 31
        clc                                  ; 7447 18                   9B34 ADDA #$08
        adc  #$08                            ; 7448 69 08
        cmp  #$18                            ; 744A C9 18                9B36 CMPA #$18
        beq  loc_7450                        ; 744C F0 02                9B38 LBHI loc_9B3E
        bcs  loc_7454                        ; 744E B0 04
loc_7450:
        eor  #$FF                            ; 7450 49 FF                9B3C COMA
        sec                                  ; 7452 38
        rts                                  ; 7453 60                   9B3D RTS
loc_7454:
        cla                                  ; 7454 62                   9B3E CLRA
        clc                                  ; 7455 18
        rts                                  ; 7456 60                   9B3F RTS
hitbox_long_side:
        ldy  #68                             ; 7457 A0 44                9B40 LDA <<-$0C,X
        lda  (rRX),y                         ; 7459 B1 01
        sec                                  ; 745B 38                   9B42 SUBA #$08
        sbc  #$08                            ; 745C E9 08
        sec                                  ; 745E 38                   9B44 SUBA pl_x
        sbc  pl_x                            ; 745F ED 04 31
        clc                                  ; 7462 18                   9B47 ADDA #$18
        adc  #$18                            ; 7463 69 18
        cmp  #$2B                            ; 7465 C9 2B                9B49 CMPA #$2B
        beq  loc_746B                        ; 7467 F0 02                9B4B LBHI loc_9B5E
        bcs  loc_7480                        ; 7469 B0 15
loc_746B:
        ldy  #70                             ; 746B A0 46                9B4F LDA <<-$0A,X
        lda  (rRX),y                         ; 746D B1 01
        sec                                  ; 746F 38                   9B51 SUBA pl_y
        sbc  pl_y                            ; 7470 ED 06 31
        clc                                  ; 7473 18                   9B54 ADDA #$08
        adc  #$08                            ; 7474 69 08
        cmp  #$18                            ; 7476 C9 18                9B56 CMPA #$18
        beq  loc_747C                        ; 7478 F0 02                9B58 LBHI loc_9B5E
        bcs  loc_7480                        ; 747A B0 04
loc_747C:
        eor  #$FF                            ; 747C 49 FF                9B5C COMA
        sec                                  ; 747E 38
        rts                                  ; 747F 60                   9B5D RTS
loc_7480:
        cla                                  ; 7480 62                   9B5E CLRA
        clc                                  ; 7481 18
        rts                                  ; 7482 60                   9B5F RTS
