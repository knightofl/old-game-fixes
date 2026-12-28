; stage_hazards - banks 1-5 at $4000-$DFFF, starts at $BF3F
        .segment "GAME"

; ---- per-frame stage logic (called from the in-game loop at $685E)
update_stage_hazards:
        jsr  flag_low_level_event            ; BF3F 20 44 C0             AFA1 JSR flag_low_level_event
        jsr  check_round_clear               ; BF42 20 60 BF             AFA4 BSR check_round_clear
        jsr  ensure_one_enemy_flag_clear     ; BF45 20 78 C5             AFA6 JSR ensure_one_enemy_flag_clear
        jsr  enemies_try_throw               ; BF48 20 F5 C0             AFA9 JSR enemies_try_throw
        jsr  special_enemy_try_throw         ; BF4B 20 68 C6             AFAC JSR special_enemy_try_throw
        jsr  update_projectiles              ; BF4E 20 06 C3             AFAF JSR update_projectiles
        jsr  spawn_periodic_hazard           ; BF51 20 81 C4             AFB2 JSR spawn_periodic_hazard
        jsr  check_player_hit_special        ; BF54 20 DA C3             AFB5 JSR check_player_hit_special
        jsr  check_player_hit_by_projectiles ; BF57 20 58 C0             AFB8 JSR check_player_hit_by_projectiles
        jsr  check_all_enemies_gone          ; BF5A 20 D7 C5             AFBB JSR check_all_enemies_gone
        jmp  update_time_limit               ; BF5D 4C 1B C6             AFBE JMP update_time_limit

; ---- round clear: stage_phase set, enemies_left = 0 and boss_round != 1 -> clear_timer = 0, sub_state = 5
check_round_clear:
        lda  stage_phase                     ; BF60 AD 9A 2A             AFC1 LDA <stage_phase
        beq  check_round_clear_end           ; BF63 F0 14                AFC3 BEQ check_round_clear_end
        lda  enemies_left                    ; BF65 AD 87 2A             AFC5 LDA <enemies_left
        bne  check_round_clear_end           ; BF68 D0 0F                AFC7 BNE check_round_clear_end
        lda  boss_round                      ; BF6A AD 98 2A             AFC9 LDA <boss_round
        cmp  #$01                            ; BF6D C9 01                AFCB CMPA #$01
        beq  check_round_clear_end           ; BF6F F0 08                AFCD BEQ check_round_clear_end
        stz  clear_timer                     ; BF71 9C 31 30             AFCF CLR clear_timer
        lda  #$05                            ; BF74 A9 05                AFD2 LDA #$05
        sta  sub_state                       ; BF76 8D 08 2A             AFD4 STA <sub_state
check_round_clear_end:
        rts                                  ; BF79 60                   AFD6 RTS

; ---- floor / platform test for the object at X. Returns carry set and A = platform level
; when the object is at most 12 below a platform whose extent contains it (or on the ground).
find_floor_for_object:
        ldy  #70                             ; BF7A A0 46                AFD7 LDA <<-$0A,X
        lda  (rRX),y                         ; BF7C B1 01
        ldy  #68                             ; BF7E A0 44                AFD9 LDB <<-$0C,X
        tax                                  ; BF80 AA
        lda  (rRX),y                         ; BF81 B1 01
        sta  rB                              ; BF83 85 00
        sax                                  ; BF85 22
        dec  a                               ; BF86 3A                   AFDB DECA   ; level coordinate - 1

; ---- same with A = level coordinate, B = other screen coordinate
find_floor_at:
        sta  tmp_50                          ; BF87 8D 50 2A             AFDC STA <tmp_50
        ldx  rB                              ; BF8A A6 00                AFDE STB <tmp_51
        stx  tmp_51                          ; BF8C 8E 51 2A
        ldy  #84                             ; BF8F A0 54                AFE0 LDA <<4,X
        lda  (rRX),y                         ; BF91 B1 01
        cmp  #$0A                            ; BF93 C9 0A                AFE2 CMPA #$0A
        bcc  find_floor_adjust_done          ; BF95 90 0C                AFE4 BCS find_floor_adjust_done
        lda  rB                              ; BF97 A5 00                AFE6 ADDB #$08   ; types 10 and up are offset by 8
        clc                                  ; BF99 18
        adc  #$08                            ; BF9A 69 08
        sta  rB                              ; BF9C 85 00
        ldx  rB                              ; BF9E A6 00                AFE8 STB <tmp_51
        stx  tmp_51                          ; BFA0 8E 51 2A
find_floor_adjust_done:
        ldx  #<(floor_seg_ptr_tbl-80)        ; BFA3 A2 87                AFEA LDU #floor_seg_ptr_tbl   ; platform list of the current layout: level, min(16 bit), max(16 bit); 0 ends
        stx  rRU                             ; BFA5 86 05
        ldx  #>(floor_seg_ptr_tbl-80)        ; BFA7 A2 D9
        stx  rRU+1                           ; BFA9 86 06
        lda  stage_x2                        ; BFAB AD B9 2A             AFED LDA <stage_x2
        tax                                  ; BFAE AA                   AFEF LDU A,U
        clc                                  ; BFAF 18
        adc  #81                             ; BFB0 69 51
        tay                                  ; BFB2 A8
        txa                                  ; BFB3 8A
        lda  (rRU),y                         ; BFB4 B1 05
        sec                                  ; BFB6 38
        sbc  #80                             ; BFB7 E9 50
        sta  rT                              ; BFB9 85 09
        dey                                  ; BFBB 88
        lda  (rRU),y                         ; BFBC B1 05
        sbc  #0                              ; BFBE E9 00
        sta  rRU+1                           ; BFC0 85 06
        lda  rT                              ; BFC2 A5 09
        sta  rRU                             ; BFC4 85 05
find_floor_next_platform:
        lda  tmp_50                          ; BFC6 AD 50 2A             AFF1 LDA <tmp_50
        ldy  #80                             ; BFC9 A0 50                AFF3 SUBA ,U
        sec                                  ; BFCB 38
        sbc  (rRU),y                         ; BFCC F1 05
        bcs  find_floor_skip                 ; BFCE B0 57                AFF5 BCC find_floor_skip
        eor  #$FF                            ; BFD0 49 FF                AFF7 NEGA
        inc  a                               ; BFD2 1A
        cmp  #$0C                            ; BFD3 C9 0C                AFF8 CMPA #$0C
        beq  loc_BFD9                        ; BFD5 F0 02                AFFA BHI find_floor_skip
        bcs  find_floor_skip                 ; BFD7 B0 4E
loc_BFD9:
        cla                                  ; BFD9 62                   AFFC CLRA
        ldx  tmp_51                          ; BFDA AE 51 2A             AFFD LDB <tmp_51   ; screen x to stage position (camera_x)
        stx  rB                              ; BFDD 86 00
        tax                                  ; BFDF AA                   AFFF SUBD #$0010
        sec                                  ; BFE0 38
        lda  rB                              ; BFE1 A5 00
        sbc  #<($0010)                       ; BFE3 E9 10
        sta  rB                              ; BFE5 85 00
        txa                                  ; BFE7 8A
        sbc  #>($0010)                       ; BFE8 E9 00
        tax                                  ; BFEA AA                   B002 ADDD <camera_x
        clc                                  ; BFEB 18
        lda  rB                              ; BFEC A5 00
        adc  camera_x+1                      ; BFEE 6D D1 2A
        sta  rB                              ; BFF1 85 00
        txa                                  ; BFF3 8A
        adc  camera_x                        ; BFF4 6D D0 2A
        ldy  #82                             ; BFF7 A0 52                B004 CMPD <<1,U
        dey                                  ; BFF9 88
        cmp  (rRU),y                         ; BFFA D1 05
        bne  loc_C005                        ; BFFC D0 07
        iny                                  ; BFFE C8
        tax                                  ; BFFF AA
        lda  rB                              ; C000 A5 00
loc_C002:
        cmp  (rRU),y                         ; C002 D1 05
        sax                                  ; C004 22
loc_C005:
        bcc  find_floor_skip                 ; C005 90 20                B007 BCS find_floor_skip
        ldy  #84                             ; C007 A0 54                B009 CMPD <<3,U
        dey                                  ; C009 88
        cmp  (rRU),y                         ; C00A D1 05
        bne  loc_C015                        ; C00C D0 07
        iny                                  ; C00E C8
        tax                                  ; C00F AA
        lda  rB                              ; C010 A5 00
        cmp  (rRU),y                         ; C012 D1 05
        sax                                  ; C014 22
loc_C015:
        beq  loc_C019                        ; C015 F0 02                B00C BHI find_floor_skip
        bcs  find_floor_skip                 ; C017 B0 0E
loc_C019:
        ldy  #80                             ; C019 A0 50                B00E LDA ,U
        lda  (rRU),y                         ; C01B B1 05
find_floor_hit:
        tax                                  ; C01D AA                   B010 COMB
        lda  rB                              ; C01E A5 00
        eor  #$FF                            ; C020 49 FF
        sta  rB                              ; C022 85 00
        sax                                  ; C024 22
        sec                                  ; C025 38
        rts                                  ; C026 60                   B011 RTS
find_floor_skip:
        tax                                  ; C027 AA                   B012 LEAU <<5,U
        clc                                  ; C028 18
        lda  rRU                             ; C029 A5 05
        adc  #5                              ; C02B 69 05
        sta  rRU                             ; C02D 85 05
        bcc  loc_C033                        ; C02F 90 02
        inc  rRU+1                           ; C031 E6 06
loc_C033:
        txa                                  ; C033 8A
        ldy  #80                             ; C034 A0 50                B014 TST ,U
        lda  (rRU),y                         ; C036 B1 05
        bne  find_floor_next_platform        ; C038 D0 8C                B016 BNE find_floor_next_platform
        lda  #$20                            ; C03A A9 20                B018 LDA #$20   ; no platform: levels up to $20 count as ground
        cmp  tmp_50                          ; C03C CD 50 2A             B01A CMPA <tmp_50
        bcs  find_floor_hit                  ; C03F B0 DC                B01C BCC find_floor_hit
        cla                                  ; C041 62                   B01E CLRA
        clc                                  ; C042 18
        rts                                  ; C043 60                   B01F RTS

; ---- player down: round_end_flag = 1 once pl_y is $10 or less
flag_low_level_event:
        ldx  round_end_flag                  ; C044 AE C2 2A             B020 TST <round_end_flag
        bne  flag_low_level_event_end        ; C047 D0 0E                B022 BNE flag_low_level_event_end
        lda  pl_y                            ; C049 AD 06 31             B024 LDA pl_y
        cmp  #$10                            ; C04C C9 10                B027 CMPA #$10
        beq  loc_C052                        ; C04E F0 02                B029 BHI flag_low_level_event_end
        bcs  flag_low_level_event_end        ; C050 B0 05
loc_C052:
        lda  #$01                            ; C052 A9 01                B02B LDA #$01
        sta  round_end_flag                  ; C054 8D C2 2A             B02D STA <round_end_flag
flag_low_level_event_end:
        rts                                  ; C057 60                   B02F RTS

; ---- test the player against the four projectile slots at $3350 (stride $20)
check_player_hit_by_projectiles:
        ldx  #<(spr3340_ix-80)               ; C058 A2 00                B030 LDX #spr3340_ix
        stx  rRX                             ; C05A 86 01
        ldx  #>(spr3340_ix-80)               ; C05C A2 33
        stx  rRX+1                           ; C05E 86 02
        ldx  #$04                            ; C060 A2 04                B033 LDB #$04
        stx  rB                              ; C062 86 00
        ldx  rB                              ; C064 A6 00                B035 STB <tmp_50
        stx  tmp_50                          ; C066 8E 50 2A
projectile_hit_loop:
        ldy  #64                             ; C069 A0 40                B037 LDA <<-$10,X
        lda  (rRX),y                         ; C06B B1 01
        beq  projectile_hit_next             ; C06D F0 70                B039 BEQ projectile_hit_next
        ldy  #68                             ; C06F A0 44                B03B LDA <<-$0C,X
        lda  (rRX),y                         ; C071 B1 01
        sec                                  ; C073 38                   B03D SUBA pl_x   ; horizontal window depends on the object type (9 is wider)
        sbc  pl_x                            ; C074 ED 04 31
        ldy  #84                             ; C077 A0 54                B040 LDB <<4,X
        tax                                  ; C079 AA
        lda  (rRX),y                         ; C07A B1 01
        sta  rB                              ; C07C 85 00
        sax                                  ; C07E 22
        ldx  rB                              ; C07F A6 00                B042 CMPB #$09
        cpx  #$09                            ; C081 E0 09
        bne  projectile_hit_narrow           ; C083 D0 0B                B044 BNE projectile_hit_narrow
        clc                                  ; C085 18                   B046 ADDA #$0A
        adc  #$0A                            ; C086 69 0A
        cmp  #$14                            ; C088 C9 14                B048 CMPA #$14
        beq  loc_C08E                        ; C08A F0 02                B04A BHI projectile_hit_next
        bcs  projectile_hit_next             ; C08C B0 51
loc_C08E:
        bra  projectile_hit_check_level      ; C08E 80 09                B04C BRA projectile_hit_check_level
projectile_hit_narrow:
        clc                                  ; C090 18                   B04E ADDA #$06
        adc  #$06                            ; C091 69 06
        cmp  #$0C                            ; C093 C9 0C                B050 CMPA #$0C
        beq  projectile_hit_check_level      ; C095 F0 02                B052 BHI projectile_hit_next
        bcs  projectile_hit_next             ; C097 B0 46
projectile_hit_check_level:
        ldy  #70                             ; C099 A0 46                B054 LDA <<-$0A,X
        lda  (rRX),y                         ; C09B B1 01
        sec                                  ; C09D 38                   B056 SUBA pl_y
        sbc  pl_y                            ; C09E ED 06 31
        clc                                  ; C0A1 18                   B059 ADDA #$08
        adc  #$08                            ; C0A2 69 08
        cmp  #$1B                            ; C0A4 C9 1B                B05B CMPA #$1B
        beq  loc_C0AA                        ; C0A6 F0 02                B05D BHI projectile_hit_next
        bcs  projectile_hit_next             ; C0A8 B0 35
loc_C0AA:
        stz  pl_hit_by_shot                  ; C0AA 9C 5D 31             B05F CLR pl_hit_by_shot
        lda  pl_airborne                     ; C0AD AD 13 31             B062 LDA pl_airborne   ; 1 when airborne: player_take_hit ($8626) then knocks the player down
        beq  projectile_hit_side             ; C0B0 F0 03                B065 BEQ projectile_hit_side
        inc  pl_hit_by_shot                  ; C0B2 EE 5D 31             B067 INC pl_hit_by_shot
projectile_hit_side:
        stz  pl_knock_left                   ; C0B5 9C 11 31             B06A CLR pl_knock_left
        ldy  #89                             ; C0B8 A0 59                B06D LDA <<9,X
        lda  (rRX),y                         ; C0BA B1 01
        bne  projectile_hit_next             ; C0BC D0 21                B06F BNE projectile_hit_next
        lda  pl_x                            ; C0BE AD 04 31             B071 LDA pl_x
        ldy  #68                             ; C0C1 A0 44                B074 CMPA <<-$0C,X
        cmp  (rRX),y                         ; C0C3 D1 01
        bcs  projectile_hit_apply            ; C0C5 B0 03                B076 BCC projectile_hit_apply
        inc  pl_knock_left                   ; C0C7 EE 11 31             B078 INC pl_knock_left
projectile_hit_apply:
        ldx  contact_lock                    ; C0CA AE 32 30             B07B TST contact_lock   ; contact_lock: skip while the player is still protected
        bne  projectile_hit_end              ; C0CD D0 25                B07E BNE projectile_hit_end
        stz  pl_action                       ; C0CF 9C 1A 31             B080 CLR pl_action
        inc  contact_lock                    ; C0D2 EE 32 30             B083 INC contact_lock
        ldy  #64                             ; C0D5 A0 40                B086 CLR <<-$10,X
        cla                                  ; C0D7 62
        sta  (rRX),y                         ; C0D8 91 01
        jsr  player_take_hit                 ; C0DA 20 DF A0             B088 JSR player_take_hit   ; start the player hit reaction
        bra  projectile_hit_end              ; C0DD 80 15                B08B BRA projectile_hit_end
projectile_hit_next:
        tax                                  ; C0DF AA                   B08D LEAX <$20,X
        clc                                  ; C0E0 18
        lda  rRX                             ; C0E1 A5 01
        adc  #32                             ; C0E3 69 20
        sta  rRX                             ; C0E5 85 01
        bcc  loc_C0EB                        ; C0E7 90 02
        inc  rRX+1                           ; C0E9 E6 02
loc_C0EB:
        txa                                  ; C0EB 8A
        dec  tmp_50                          ; C0EC CE 50 2A             B090 DEC <tmp_50
        beq  projectile_hit_end              ; C0EF F0 03                B092 BNE projectile_hit_loop
        jmp  projectile_hit_loop             ; C0F1 4C 69 C0
projectile_hit_end:
        rts                                  ; C0F4 60                   B094 RTS

; ---- an enemy on the player's level, facing the player and far enough away may throw
enemies_try_throw:
        lda  difficulty                      ; C0F5 AD 7C 2A             B095 LDA <difficulty
        cmp  #$06                            ; C0F8 C9 06                B097 CMPA #$06
        bcs  loc_C0FF                        ; C0FA B0 03                B099 BCS throw_scan_end   ; no throws below difficulty 6
        jmp  throw_scan_end                  ; C0FC 4C B4 C1
loc_C0FF:
        lda  boss_state                      ; C0FF AD A1 32             B09B LDA boss_state
        cmp  #$09                            ; C102 C9 09                B09E CMPA #$09
        bne  loc_C109                        ; C104 D0 03                B0A0 BEQ throw_scan_end
        jmp  throw_scan_end                  ; C106 4C B4 C1
loc_C109:
        cmp  #$0B                            ; C109 C9 0B                B0A2 CMPA #$0B
        bne  loc_C110                        ; C10B D0 03                B0A4 BEQ throw_scan_end
        jmp  throw_scan_end                  ; C10D 4C B4 C1
loc_C110:
        cmp  #$20                            ; C110 C9 20                B0A6 CMPA #$20
        bcc  throw_mask_index                ; C112 90 02                B0A8 BCS throw_mask_index
        lda  #$1F                            ; C114 A9 1F                B0AA LDA #$1F
throw_mask_index:
        ldx  #<(attack_rate_mask_tbl-80)     ; C116 A2 C7                B0AC LDU #attack_rate_mask_tbl
        stx  rRU                             ; C118 86 05
        ldx  #>(attack_rate_mask_tbl-80)     ; C11A A2 D6
        stx  rRU+1                           ; C11C 86 06
        tax                                  ; C11E AA                   B0AF LDA A,U   ; random-like rate limit: mask table $E28D (indexed by boss_state) ANDed with frame counter
        clc                                  ; C11F 18
        adc  #80                             ; C120 69 50
        tay                                  ; C122 A8
        txa                                  ; C123 8A
        lda  (rRU),y                         ; C124 B1 05
        sta  tmp_50                          ; C126 8D 50 2A             B0B1 STA <tmp_50
        lda  frame_count_lo                  ; C129 AD 20 2A             B0B3 LDA <frame_count_lo
        and  tmp_50                          ; C12C 2D 50 2A             B0B5 ANDA <tmp_50
        beq  loc_C134                        ; C12F F0 03                B0B7 BNE throw_scan_end
        jmp  throw_scan_end                  ; C131 4C B4 C1
loc_C134:
        ldx  #<(enemy_ix-80)                 ; C134 A2 60                B0B9 LDX #enemy_ix
        stx  rRX                             ; C136 86 01
        ldx  #>(enemy_ix-80)                 ; C138 A2 31
        stx  rRX+1                           ; C13A 86 02
        ldx  #$03                            ; C13C A2 03                B0BC LDB #$03
        stx  rB                              ; C13E 86 00
        lda  boss_round                      ; C140 AD 98 2A             B0BE LDA <boss_round   ; 3 thrower slots while boss_round != 0, else 5
        bne  throw_scan_start                ; C143 D0 04                B0C0 BNE throw_scan_start
        ldx  #$05                            ; C145 A2 05                B0C2 LDB #$05
        stx  rB                              ; C147 86 00
throw_scan_start:
        ldx  rB                              ; C149 A6 00                B0C4 STB <tmp_50
        stx  tmp_50                          ; C14B 8E 50 2A
throw_scan_loop:
        ldy  #64                             ; C14E A0 40                B0C6 LDA <<-$10,X
        lda  (rRX),y                         ; C150 B1 01
        beq  throw_scan_next                 ; C152 F0 4E                B0C8 BEQ throw_scan_next
        ldy  #88                             ; C154 A0 58                B0CA LDA <<8,X
        lda  (rRX),y                         ; C156 B1 01
        bit  #$12                            ; C158 89 12                B0CC BITA #$12
        bne  throw_scan_next                 ; C15A D0 46                B0CE BNE throw_scan_next
        ldy  #91                             ; C15C A0 5B                B0D0 LDA <<$0B,X
        lda  (rRX),y                         ; C15E B1 01
        cmp  #$02                            ; C160 C9 02                B0D2 CMPA #$02
        bcs  throw_scan_next                 ; C162 B0 3E                B0D4 BCC throw_scan_next
        ldy  #70                             ; C164 A0 46                B0D6 LDA <<-$0A,X
        lda  (rRX),y                         ; C166 B1 01
        cmp  pl_floor_y                      ; C168 CD 1B 31             B0D8 CMPA pl_floor_y
        bne  throw_scan_next                 ; C16B D0 35                B0DB BNE throw_scan_next
        ldy  #77                             ; C16D A0 4D                B0DD LDB <<-3,X
        lda  (rRX),y                         ; C16F B1 01
        sta  rB                              ; C171 85 00
        ldy  #68                             ; C173 A0 44                B0DF LDA <<-$0C,X   ; the enemy must face the player
        lda  (rRX),y                         ; C175 B1 01
        sec                                  ; C177 38                   B0E1 SUBA pl_x
        sbc  pl_x                            ; C178 ED 04 31
        bcs  throw_check_right               ; C17B B0 08                B0E4 BCC throw_check_right
        ldx  rB                              ; C17D A6 00                B0E6 CMPB #$00
        cpx  #$00                            ; C17F E0 00
        bne  throw_scan_next                 ; C181 D0 1F                B0E8 BNE throw_scan_next
        bra  throw_check_distance            ; C183 80 06                B0EA BRA throw_check_distance
throw_check_right:
        ldx  rB                              ; C185 A6 00                B0EC CMPB #$02
        cpx  #$02                            ; C187 E0 02
        bne  throw_scan_next                 ; C189 D0 17                B0EE BNE throw_scan_next
throw_check_distance:
        clc                                  ; C18B 18                   B0F0 ADDA #$50   ; horizontal distance more than $50
        adc  #$50                            ; C18C 69 50
        cmp  #$A0                            ; C18E C9 A0                B0F2 CMPA #$A0
        bcc  throw_scan_next                 ; C190 90 10                B0F4 BLS throw_scan_next
        beq  throw_scan_next                 ; C192 F0 0E
        jsr  spawn_projectile                ; C194 20 B9 C1             B0F6 JSR spawn_projectile
        bcc  throw_scan_end                  ; C197 90 1B                B0F9 BCC throw_scan_end
        ldy  #91                             ; C199 A0 5B                B0FB INC <<$0B,X   ; count throws of this enemy (fewer than 2 allowed)
        lda  (rRX),y                         ; C19B B1 01
        inc  a                               ; C19D 1A
        sta  (rRX),y                         ; C19E 91 01
        bra  throw_scan_end                  ; C1A0 80 12                B0FD BRA throw_scan_end
throw_scan_next:
        tax                                  ; C1A2 AA                   B0FF LEAX <$40,X
        clc                                  ; C1A3 18
        lda  rRX                             ; C1A4 A5 01
        adc  #64                             ; C1A6 69 40
        sta  rRX                             ; C1A8 85 01
        bcc  loc_C1AE                        ; C1AA 90 02
        inc  rRX+1                           ; C1AC E6 02
loc_C1AE:
        txa                                  ; C1AE 8A
        dec  tmp_50                          ; C1AF CE 50 2A             B102 DEC <tmp_50
        bne  throw_scan_loop                 ; C1B2 D0 9A                B104 BNE throw_scan_loop
throw_scan_end:
        rol  a                               ; C1B4 2A                   B106 RTS
        eor  #1                              ; C1B5 49 01
        ror  a                               ; C1B7 6A
        rts                                  ; C1B8 60

; ---- start a projectile for the enemy at X in a free slot at $3350; carry set on success
spawn_projectile:
        lda  boss_state                      ; C1B9 AD A1 32             B107 LDA boss_state
        cmp  #$09                            ; C1BC C9 09                B10A CMPA #$09
        beq  throw_scan_end                  ; C1BE F0 F4                B10C BEQ throw_scan_end
        cmp  #$0B                            ; C1C0 C9 0B                B10E CMPA #$0B
        beq  throw_scan_end                  ; C1C2 F0 F0                B110 BEQ throw_scan_end
        ldy  #65                             ; C1C4 A0 41                B112 LDA <<-$0F,X
        lda  (rRX),y                         ; C1C6 B1 01
        cmp  #$10                            ; C1C8 C9 10                B114 CMPA #$10
        bcs  throw_scan_end                  ; C1CA B0 E8                B116 BCC throw_scan_end
        ldy  #68                             ; C1CC A0 44                B118 LDA <<-$0C,X
        lda  (rRX),y                         ; C1CE B1 01
        clc                                  ; C1D0 18                   B11A ADDA #$18
        adc  #$18                            ; C1D1 69 18
        cmp  #$30                            ; C1D3 C9 30                B11C CMPA #$30
        bcc  throw_scan_end                  ; C1D5 90 DD                B11E BCS throw_scan_end
        ldx  #<(spr3340_ix-80)               ; C1D7 A2 00                B120 LDU #spr3340_ix
        stx  rRU                             ; C1D9 86 05
        ldx  #>(spr3340_ix-80)               ; C1DB A2 33
        stx  rRU+1                           ; C1DD 86 06
        ldx  #$04                            ; C1DF A2 04                B123 LDB #$04
        stx  rB                              ; C1E1 86 00
projectile_find_slot:
        ldy  #86                             ; C1E3 A0 56                B125 LDA <<6,U
        lda  (rRU),y                         ; C1E5 B1 05
        bne  projectile_slot_next            ; C1E7 D0 06                B127 BNE projectile_slot_next
        ldy  #64                             ; C1E9 A0 40                B129 LDA <<-$10,U
        lda  (rRU),y                         ; C1EB B1 05
        beq  projectile_slot_found           ; C1ED F0 14                B12B BEQ projectile_slot_found
projectile_slot_next:
        tax                                  ; C1EF AA                   B12D LEAU <$20,U
        clc                                  ; C1F0 18
        lda  rRU                             ; C1F1 A5 05
        adc  #32                             ; C1F3 69 20
        sta  rRU                             ; C1F5 85 05
        bcc  loc_C1FB                        ; C1F7 90 02
        inc  rRU+1                           ; C1F9 E6 06
loc_C1FB:
        txa                                  ; C1FB 8A
        dec  rB                              ; C1FC C6 00                B130 DECB
        bne  projectile_find_slot            ; C1FE D0 E3                B131 BNE projectile_find_slot
        cla                                  ; C200 62                   B133 CLRA
        clc                                  ; C201 18
        rts                                  ; C202 60                   B134 RTS
projectile_slot_found:
        ldy  #65                             ; C203 A0 41                B135 CLR <<-$0F,U
        cla                                  ; C205 62
        sta  (rRU),y                         ; C206 91 05
        ldy  #84                             ; C208 A0 54                B137 CLR <<4,U
        cla                                  ; C20A 62
        sta  (rRU),y                         ; C20B 91 05
        ldy  #67                             ; C20D A0 43                B139 CLR <<-$0D,X
        cla                                  ; C20F 62
        sta  (rRX),y                         ; C210 91 01
        ldy  #86                             ; C212 A0 56                B13B INC <<6,U
        lda  (rRU),y                         ; C214 B1 05
        inc  a                               ; C216 1A
        sta  (rRU),y                         ; C217 91 05
        ldy  #68                             ; C219 A0 44                B13D LDA <<-$0C,X
        lda  (rRX),y                         ; C21B B1 01
        ldy  #68                             ; C21D A0 44                B13F STA <<-$0C,U
        sta  (rRU),y                         ; C21F 91 05
        ldy  #70                             ; C221 A0 46                B141 LDA <<-$0A,X
        lda  (rRX),y                         ; C223 B1 01
        clc                                  ; C225 18                   B143 ADDA #$04
        adc  #$04                            ; C226 69 04
        ldy  #70                             ; C228 A0 46                B145 STA <<-$0A,U   ; release height
        sta  (rRU),y                         ; C22A 91 05
        lda  #$10                            ; C22C A9 10                B147 LDA #$10
        ldy  #83                             ; C22E A0 53                B149 STA <<3,U
        sta  (rRU),y                         ; C230 91 05
        ldx  #<(projectile_anim_dir0-80)     ; C232 A2 41                B14B LDY #projectile_anim_dir0
        stx  rRY                             ; C234 86 03
        ldx  #>(projectile_anim_dir0-80)     ; C236 A2 D0
        stx  rRY+1                           ; C238 86 04
        ldy  #77                             ; C23A A0 4D                B14F LDA <<-3,X
        lda  (rRX),y                         ; C23C B1 01
        beq  projectile_anim_set             ; C23E F0 08                B151 BEQ projectile_anim_set
        ldx  #<(projectile_anim_dir1-80)     ; C240 A2 4F                B153 LDY #projectile_anim_dir1
        stx  rRY                             ; C242 86 03
        ldx  #>(projectile_anim_dir1-80)     ; C244 A2 D0
        stx  rRY+1                           ; C246 86 04
projectile_anim_set:
        ldy  #75                             ; C248 A0 4B                B157 STY <<-6,U
        clc                                  ; C24A 18
        lda  rRY                             ; C24B A5 03
        adc  #80                             ; C24D 69 50
        sta  (rRU),y                         ; C24F 91 05
        dey                                  ; C251 88
        lda  rRY+1                           ; C252 A5 04
        adc  #0                              ; C254 69 00
        sta  (rRU),y                         ; C256 91 05
        cla                                  ; C258 62                   B15A CLRA
        ldy  #76                             ; C259 A0 4C                B15B STA <<-4,U
        sta  (rRU),y                         ; C25B 91 05
        ldx  #<($0280-80)                    ; C25D A2 30                B15D LDY #$0280   ; velocity, sign by facing
        stx  rRY                             ; C25F 86 03
        ldx  #>($0280-80)                    ; C261 A2 02
        stx  rRY+1                           ; C263 86 04
        ldy  #68                             ; C265 A0 44                B161 LDB <<-$0C,X   ; end point: half a screen away from the start
        lda  (rRX),y                         ; C267 B1 01
        sta  rB                              ; C269 85 00
        lda  rB                              ; C26B A5 00                B163 ADDB #$80
        clc                                  ; C26D 18
        adc  #$80                            ; C26E 69 80
        sta  rB                              ; C270 85 00
        ldy  #77                             ; C272 A0 4D                B165 LDA <<-3,X
        lda  (rRX),y                         ; C274 B1 01
        ldy  #77                             ; C276 A0 4D                B167 STA <<-3,U
        sta  (rRU),y                         ; C278 91 05
        ora  #0                              ; C27A 09 00
        beq  projectile_velocity_set         ; C27C F0 0F                B169 BEQ projectile_velocity_set
        lda  rB                              ; C27E A5 00                B16B SUBB #$FF
        sec                                  ; C280 38
        sbc  #$FF                            ; C281 E9 FF
        sta  rB                              ; C283 85 00
        ldx  #<($FD80-80)                    ; C285 A2 30                B16D LDY #$FD80
        stx  rRY                             ; C287 86 03
        ldx  #>($FD80-80)                    ; C289 A2 FD
        stx  rRY+1                           ; C28B 86 04
projectile_velocity_set:
        ldy  #82                             ; C28D A0 52                B171 STB <<2,U
        lda  rB                              ; C28F A5 00
        sta  (rRU),y                         ; C291 91 05
        clc                                  ; C293 18                   B173 TFR Y,D
        lda  rRY                             ; C294 A5 03
        adc  #80                             ; C296 69 50
        sta  rB                              ; C298 85 00
        lda  rRY+1                           ; C29A A5 04
        adc  #0                              ; C29C 69 00
        ldy  #78                             ; C29E A0 4E                B175 STD <<-2,U
        sta  (rRU),y                         ; C2A0 91 05
        iny                                  ; C2A2 C8
        lda  rB                              ; C2A3 A5 00
        sta  (rRU),y                         ; C2A5 91 05
        stz  rB                              ; C2A7 64 00                B177 LDD #$0000
        lda  #>($0000)                       ; C2A9 A9 00
        ldy  #80                             ; C2AB A0 50                B17A STD ,U
        sta  (rRU),y                         ; C2AD 91 05
        iny                                  ; C2AF C8
        lda  rB                              ; C2B0 A5 00
        sta  (rRU),y                         ; C2B2 91 05
        ldy  #119                            ; C2B4 A0 77                B17C STU <$26,X
        clc                                  ; C2B6 18
        lda  rRU                             ; C2B7 A5 05
        adc  #80                             ; C2B9 69 50
        sta  (rRX),y                         ; C2BB 91 01
        dey                                  ; C2BD 88
        lda  rRU+1                           ; C2BE A5 06
        adc  #0                              ; C2C0 69 00
        sta  (rRX),y                         ; C2C2 91 01
        ldy  #65                             ; C2C4 A0 41                B17F LDA <<-$0F,X
        lda  (rRX),y                         ; C2C6 B1 01
        ldy  #92                             ; C2C8 A0 5C                B181 STA <<$0C,X
        sta  (rRX),y                         ; C2CA 91 01
        lda  #$10                            ; C2CC A9 10                B183 LDA #$10
        ldy  #65                             ; C2CE A0 41                B185 STA <<-$0F,X
        sta  (rRX),y                         ; C2D0 91 01
        lda  #$10                            ; C2D2 A9 10                B187 LDA #$10
        ldy  #90                             ; C2D4 A0 5A                B189 STA <<$0A,X
        sta  (rRX),y                         ; C2D6 91 01
        ldx  #<(enemy_throw_anim_tbl-80)     ; C2D8 A2 5B                B18B LDU #enemy_throw_anim_tbl
        stx  rRU                             ; C2DA 86 05
        ldx  #>(enemy_throw_anim_tbl-80)     ; C2DC A2 D1
        stx  rRU+1                           ; C2DE 86 06
        ldy  #77                             ; C2E0 A0 4D                B18E LDB <<-3,X
        lda  (rRX),y                         ; C2E2 B1 01
        sta  rB                              ; C2E4 85 00
        beq  projectile_sprite_select        ; C2E6 F0 04                B190 BEQ projectile_sprite_select
        ldx  #$01                            ; C2E8 A2 01                B192 LDB #$01
        stx  rB                              ; C2EA 86 00
projectile_sprite_select:
        ldx  rRX+1                           ; C2EC A6 02                B194 CMPX #$31B0
        cpx  #>($31B0-80)                    ; C2EE E0 31
        bne  loc_C2F6                        ; C2F0 D0 04
        ldx  rRX                             ; C2F2 A6 01
        cpx  #<($31B0-80)                    ; C2F4 E0 60
loc_C2F6:
        bne  projectile_start_anim           ; C2F6 D0 07                B197 BNE projectile_start_anim
        lda  rB                              ; C2F8 A5 00                B199 ADDB #$02
        clc                                  ; C2FA 18
        adc  #$02                            ; C2FB 69 02
        sta  rB                              ; C2FD 85 00
projectile_start_anim:
        jsr  start_anim_2sprite              ; C2FF 20 E9 FA             B19B JSR start_anim_2sprite
        eor  #$FF                            ; C302 49 FF                B19E COMA
        sec                                  ; C304 38
        rts                                  ; C305 60                   B19F RTS

; ---- move the four projectiles; remove them off screen or shortly after their end point
update_projectiles:
        lda  boss_round                      ; C306 AD 98 2A             B1A0 LDA <boss_round
        cmp  #$01                            ; C309 C9 01                B1A2 CMPA #$01
        beq  update_projectiles_start        ; C30B F0 08                B1A4 BEQ update_projectiles_start
        lda  enemies_left                    ; C30D AD 87 2A             B1A6 LDA <enemies_left
        bne  update_projectiles_start        ; C310 D0 03                B1A8 BNE update_projectiles_start
        stz  spr3340_on                      ; C312 9C 40 33             B1AA CLR spr3340_on
update_projectiles_start:
        ldx  #<(spr3340_ix-80)               ; C315 A2 00                B1AD LDX #spr3340_ix
        stx  rRX                             ; C317 86 01
        ldx  #>(spr3340_ix-80)               ; C319 A2 33
        stx  rRX+1                           ; C31B 86 02
        ldx  #$04                            ; C31D A2 04                B1B0 LDB #$04
        stx  rB                              ; C31F 86 00
        ldx  rB                              ; C321 A6 00                B1B2 STB <tmp_50
        stx  tmp_50                          ; C323 8E 50 2A
update_projectile_loop:
        ldy  #64                             ; C326 A0 40                B1B4 LDA <<-$10,X
        lda  (rRX),y                         ; C328 B1 01
        bne  loc_C32F                        ; C32A D0 03                B1B6 BEQ projectile_next
        jmp  projectile_next                 ; C32C 4C C4 C3
loc_C32F:
        ldy  #89                             ; C32F A0 59                B1B8 LDA <<9,X
        lda  (rRX),y                         ; C331 B1 01
        beq  loc_C338                        ; C333 F0 03                B1BA BNE projectile_next
        jmp  projectile_next                 ; C335 4C C4 C3
loc_C338:
        ldy  #67                             ; C338 A0 43                B1BC LDA <<-$0D,X
        lda  (rRX),y                         ; C33A B1 01
        bne  projectile_check_remove         ; C33C D0 74                B1BE BNE projectile_check_remove
        ldy  #84                             ; C33E A0 54                B1C0 LDA <<4,X
        lda  (rRX),y                         ; C340 B1 01
        cmp  #$09                            ; C342 C9 09                B1C2 CMPA #$09
        beq  projectile_check_remove         ; C344 F0 6C                B1C4 BEQ projectile_check_remove
        ldy  #65                             ; C346 A0 41                B1C6 LDA <<-$0F,X
        lda  (rRX),y                         ; C348 B1 01
        beq  projectile_fly                  ; C34A F0 15                B1C8 BEQ projectile_fly
        ldy  #83                             ; C34C A0 53                B1CA LDA <<3,X
        lda  (rRX),y                         ; C34E B1 01
        cmp  #$10                            ; C350 C9 10                B1CC CMPA #$10
        beq  loc_C356                        ; C352 F0 02                B1CE BHI projectile_remove
        bcs  projectile_remove               ; C354 B0 64
loc_C356:
        ldy  #83                             ; C356 A0 53                B1D0 DEC <<3,X
        lda  (rRX),y                         ; C358 B1 01
        dec  a                               ; C35A 3A
        sta  (rRX),y                         ; C35B 91 01
        bne  projectile_next                 ; C35D D0 65                B1D2 BNE projectile_next
        bra  projectile_check_remove         ; C35F 80 51                B1D4 BRA projectile_check_remove
projectile_fly:
        jsr  step_anim_1sprite               ; C361 20 CC FC             B1D6 JSR step_anim_1sprite
        ldy  #79                             ; C364 A0 4F                B1D9 LDD <<-2,X   ; position += velocity
        lda  (rRX),y                         ; C366 B1 01
        sta  rB                              ; C368 85 00
        dey                                  ; C36A 88
        lda  (rRX),y                         ; C36B B1 01
        ldy  #69                             ; C36D A0 45                B1DB ADDD <<-$0C,X
        tax                                  ; C36F AA
        clc                                  ; C370 18
        lda  rB                              ; C371 A5 00
        adc  (rRX),y                         ; C373 71 01
        sta  rB                              ; C375 85 00
        txa                                  ; C377 8A
        dey                                  ; C378 88
        adc  (rRX),y                         ; C379 71 01
        ldy  #68                             ; C37B A0 44                B1DD STD <<-$0C,X
        sta  (rRX),y                         ; C37D 91 01
        iny                                  ; C37F C8
        tax                                  ; C380 AA
        lda  rB                              ; C381 A5 00
        sta  (rRX),y                         ; C383 91 01
        sax                                  ; C385 22
        clc                                  ; C386 18                   B1DF ADDA #$0A
        adc  #$0A                            ; C387 69 0A
        cmp  #$14                            ; C389 C9 14                B1E1 CMPA #$14
        bcc  projectile_remove               ; C38B 90 2D                B1E3 BCS projectile_remove   ; left the screen
        ldy  #68                             ; C38D A0 44                B1E5 LDA <<-$0C,X
        lda  (rRX),y                         ; C38F B1 01
        ldy  #82                             ; C391 A0 52                B1E7 SUBA <<2,X
        sec                                  ; C393 38
        sbc  (rRX),y                         ; C394 F1 01
        clc                                  ; C396 18                   B1E9 ADDA #$10
        adc  #$10                            ; C397 69 10
        cmp  #$20                            ; C399 C9 20                B1EB CMPA #$20
        bcs  projectile_check_remove         ; C39B B0 15                B1ED BCC projectile_check_remove
        lda  #$C0                            ; C39D A9 C0                B1EF LDA #$C0   ; reached the end point: state 1, vanishes after the timer at +3
        ldy  #88                             ; C39F A0 58                B1F1 STA <<8,X
        sta  (rRX),y                         ; C3A1 91 01
        ldy  #65                             ; C3A3 A0 41                B1F3 INC <<-$0F,X
        lda  (rRX),y                         ; C3A5 B1 01
        inc  a                               ; C3A7 1A
        sta  (rRX),y                         ; C3A8 91 01
        lda  #$20                            ; C3AA A9 20                B1F5 LDA #$20
        ldy  #72                             ; C3AC A0 48                B1F7 STA <<-8,X
        sta  (rRX),y                         ; C3AE 91 01
        bra  projectile_next                 ; C3B0 80 12                B1F9 BRA projectile_next
projectile_check_remove:
        ldy  #88                             ; C3B2 A0 58                B1FB LDA <<8,X
        lda  (rRX),y                         ; C3B4 B1 01
        bit  #$C0                            ; C3B6 89 C0                B1FD BITA #$C0
        beq  projectile_next                 ; C3B8 F0 0A                B1FF BEQ projectile_next
projectile_remove:
        ldy  #88                             ; C3BA A0 58                B201 CLR <<8,X
        cla                                  ; C3BC 62
        sta  (rRX),y                         ; C3BD 91 01
        ldy  #64                             ; C3BF A0 40                B203 CLR <<-$10,X
        cla                                  ; C3C1 62
        sta  (rRX),y                         ; C3C2 91 01
projectile_next:
        tax                                  ; C3C4 AA                   B205 LEAX <$20,X
        clc                                  ; C3C5 18
        lda  rRX                             ; C3C6 A5 01
        adc  #32                             ; C3C8 69 20
        sta  rRX                             ; C3CA 85 01
        bcc  loc_C3D0                        ; C3CC 90 02
        inc  rRX+1                           ; C3CE E6 02
loc_C3D0:
        txa                                  ; C3D0 8A
        dec  tmp_50                          ; C3D1 CE 50 2A             B208 DEC <tmp_50
        beq  update_projectiles_end          ; C3D4 F0 03                B20A BNE update_projectile_loop
        jmp  update_projectile_loop          ; C3D6 4C 26 C3
update_projectiles_end:
        rts                                  ; C3D9 60                   B20C RTS

; ---- while the boss (slot $32A0) is in state 9 or $B with boss_substate = 3, test three
; boss flame parts (stage 3 and 5 bosses, chain and ball of the stage 4 boss) ($32E0, $3300, $3340) against the player
check_player_hit_special:
        ldx  #<(spr32E0_ix-80)               ; C3DA A2 A0                B20D LDX #spr32E0_ix
        stx  rRX                             ; C3DC 86 01
        ldx  #>(spr32E0_ix-80)               ; C3DE A2 32
        stx  rRX+1                           ; C3E0 86 02
        ldy  #1                              ; C3E2 A0 01                B210 LDA <-$4F,X
        lda  (rRX),y                         ; C3E4 B1 01
        cmp  #$09                            ; C3E6 C9 09                B213 CMPA #$09
        beq  hit_special_check_phase         ; C3E8 F0 07                B215 BEQ hit_special_check_phase
        cmp  #$0B                            ; C3EA C9 0B                B217 CMPA #$0B
        beq  hit_special_check_phase         ; C3EC F0 03                B219 BNE hit_special_end
        jmp  hit_special_end                 ; C3EE 4C 80 C4
hit_special_check_phase:
        ldy  #3                              ; C3F1 A0 03                B21B LDA <-$4D,X
        lda  (rRX),y                         ; C3F3 B1 01
        cmp  #$03                            ; C3F5 C9 03                B21E CMPA #$03
        beq  loc_C3FC                        ; C3F7 F0 03                B220 BNE hit_special_end
        jmp  hit_special_end                 ; C3F9 4C 80 C4
loc_C3FC:
        ldx  #$04                            ; C3FC A2 04                B222 LDB #$04
        stx  rB                              ; C3FE 86 00
        ldx  rB                              ; C400 A6 00                B224 STB <tmp_50
        stx  tmp_50                          ; C402 8E 50 2A
hit_special_loop:
        ldy  #64                             ; C405 A0 40                B226 LDA <<-$10,X
        lda  (rRX),y                         ; C407 B1 01
        beq  hit_special_next                ; C409 F0 4C                B228 BEQ hit_special_next
        ldy  #68                             ; C40B A0 44                B22A LDA <<-$0C,X
        lda  (rRX),y                         ; C40D B1 01
        sec                                  ; C40F 38                   B22C SUBA pl_x
        sbc  pl_x                            ; C410 ED 04 31
        clc                                  ; C413 18                   B22F ADDA #$0C
        adc  #$0C                            ; C414 69 0C
        cmp  #$18                            ; C416 C9 18                B231 CMPA #$18
        beq  loc_C41C                        ; C418 F0 02                B233 BHI hit_special_next
        bcs  hit_special_next                ; C41A B0 3B
loc_C41C:
        ldy  #70                             ; C41C A0 46                B235 LDA <<-$0A,X
        lda  (rRX),y                         ; C41E B1 01
        sec                                  ; C420 38                   B237 SUBA pl_y
        sbc  pl_y                            ; C421 ED 06 31
        clc                                  ; C424 18                   B23A ADDA #$05
        adc  #$05                            ; C425 69 05
        cmp  #$19                            ; C427 C9 19                B23C CMPA #$19
        beq  loc_C42D                        ; C429 F0 02                B23E BHI hit_special_next
        bcs  hit_special_next                ; C42B B0 2A
loc_C42D:
        stz  pl_hit_by_shot                  ; C42D 9C 5D 31             B240 CLR pl_hit_by_shot
        stz  pl_hit_event                    ; C430 9C 32 31             B243 CLR pl_hit_event
        stz  pl_knock_left                   ; C433 9C 11 31             B246 CLR pl_knock_left
        lda  pl_x                            ; C436 AD 04 31             B249 LDA pl_x
        cmp  boss_x                          ; C439 CD 64 32             B24C CMPA boss_x
        bcs  hit_special_apply               ; C43C B0 03                B24F BCC hit_special_apply
        inc  pl_knock_left                   ; C43E EE 11 31             B251 INC pl_knock_left
hit_special_apply:
        ldx  contact_lock                    ; C441 AE 32 30             B254 TST contact_lock
        bne  hit_special_end                 ; C444 D0 3A                B257 BNE hit_special_end
        stz  pl_action                       ; C446 9C 1A 31             B259 CLR pl_action
        inc  contact_lock                    ; C449 EE 32 30             B25C INC contact_lock
        inc  pl_hit_event                    ; C44C EE 32 31             B25F INC pl_hit_event
        inc  pl_hit_by_shot                  ; C44F EE 5D 31             B262 INC pl_hit_by_shot
        jsr  player_take_hit                 ; C452 20 DF A0             B265 JSR player_take_hit
        bra  hit_special_end                 ; C455 80 29                B268 BRA hit_special_end
hit_special_next:
        lda  tmp_50                          ; C457 AD 50 2A             B26A LDA <tmp_50
        cmp  #$03                            ; C45A C9 03                B26C CMPA #$03
        bne  hit_special_step                ; C45C D0 10                B26E BNE hit_special_step
        dec  tmp_50                          ; C45E CE 50 2A             B270 DEC <tmp_50
        tax                                  ; C461 AA                   B272 LEAX <$20,X
        clc                                  ; C462 18
        lda  rRX                             ; C463 A5 01
        adc  #32                             ; C465 69 20
        sta  rRX                             ; C467 85 01
        bcc  loc_C46D                        ; C469 90 02
        inc  rRX+1                           ; C46B E6 02
loc_C46D:
        txa                                  ; C46D 8A
hit_special_step:
        tax                                  ; C46E AA                   B275 LEAX <$20,X
        clc                                  ; C46F 18
        lda  rRX                             ; C470 A5 01
        adc  #32                             ; C472 69 20
        sta  rRX                             ; C474 85 01
        bcc  loc_C47A                        ; C476 90 02
        inc  rRX+1                           ; C478 E6 02
loc_C47A:
        txa                                  ; C47A 8A
        dec  tmp_50                          ; C47B CE 50 2A             B278 DEC <tmp_50
        bne  hit_special_loop                ; C47E D0 85                B27A BNE hit_special_loop
hit_special_end:
        rts                                  ; C480 60                   B27C RTS

; ---- every 256 frames from the second loop on: start a flying bird (type 8) at a fixed position in
; the slot at $3320 and, if possible, the rock it carries (type 9) just below it in the first projectile slot
spawn_periodic_hazard:
        lda  loop_count                      ; C481 AD 7A 2A             B27D LDA <loop_count
        bne  loc_C489                        ; C484 D0 03                B27F BEQ update_projectiles_end
        jmp  update_projectiles_end          ; C486 4C D9 C3
loc_C489:
        lda  frame_count_lo                  ; C489 AD 20 2A             B281 LDA <frame_count_lo
        and  #$FF                            ; C48C 29 FF                B283 ANDA #$FF
        beq  loc_C493                        ; C48E F0 03                B285 BNE update_projectiles_end
        jmp  update_projectiles_end          ; C490 4C D9 C3
loc_C493:
        ldx  #<(hazard_ix-80)                ; C493 A2 E0                B287 LDX #hazard_ix
        stx  rRX                             ; C495 86 01
        ldx  #>(hazard_ix-80)                ; C497 A2 32
        stx  rRX+1                           ; C499 86 02
        ldy  #64                             ; C49B A0 40                B28A LDA <<-$10,X
        lda  (rRX),y                         ; C49D B1 01
        beq  loc_C4A4                        ; C49F F0 03                B28C LBNE update_projectiles_end
        jmp  update_projectiles_end          ; C4A1 4C D9 C3
loc_C4A4:
        ldy  #64                             ; C4A4 A0 40                B290 INC <<-$10,X
        lda  (rRX),y                         ; C4A6 B1 01
        inc  a                               ; C4A8 1A
        sta  (rRX),y                         ; C4A9 91 01
        ldy  #65                             ; C4AB A0 41                B292 CLR <<-$0F,X
        cla                                  ; C4AD 62
        sta  (rRX),y                         ; C4AE 91 01
        lda  #$08                            ; C4B0 A9 08                B294 LDA #$08
        ldy  #84                             ; C4B2 A0 54                B296 STA <<4,X
        sta  (rRX),y                         ; C4B4 91 01
        stz  rB                              ; C4B6 64 00                B298 LDD #$0000
        lda  #>($0000)                       ; C4B8 A9 00
        ldy  #82                             ; C4BA A0 52                B29B STD <<2,X
        sta  (rRX),y                         ; C4BC 91 01
        iny                                  ; C4BE C8
        tax                                  ; C4BF AA
        lda  rB                              ; C4C0 A5 00
        sta  (rRX),y                         ; C4C2 91 01
        sax                                  ; C4C4 22
        ldy  #87                             ; C4C5 A0 57                B29D STA <<7,X
        sta  (rRX),y                         ; C4C7 91 01
        stz  rB                              ; C4C9 64 00                B29F LDD #$E000
        lda  #>($E000)                       ; C4CB A9 E0
        ldy  #94                             ; C4CD A0 5E                B2A2 STD <<$0E,X
        sta  (rRX),y                         ; C4CF 91 01
        iny                                  ; C4D1 C8
        tax                                  ; C4D2 AA
        lda  rB                              ; C4D3 A5 00
        sta  (rRX),y                         ; C4D5 91 01
        sax                                  ; C4D7 22
        ldy  #70                             ; C4D8 A0 46                B2A4 STD <<-$0A,X
        sta  (rRX),y                         ; C4DA 91 01
        iny                                  ; C4DC C8
        lda  rB                              ; C4DD A5 00
        sta  (rRX),y                         ; C4DF 91 01
        stz  rB                              ; C4E1 64 00                B2A6 LDD #$1000
        lda  #>($1000)                       ; C4E3 A9 10
        ldy  #68                             ; C4E5 A0 44                B2A9 STD <<-$0C,X
        sta  (rRX),y                         ; C4E7 91 01
        iny                                  ; C4E9 C8
        lda  rB                              ; C4EA A5 00
        sta  (rRX),y                         ; C4EC 91 01
        lda  #$10                            ; C4EE A9 10                B2AB LDA #$10
        ldy  #93                             ; C4F0 A0 5D                B2AD STA <<$0D,X
        sta  (rRX),y                         ; C4F2 91 01
        ldx  #<($0180)                       ; C4F4 A2 80                B2AF LDD #$0180
        stx  rB                              ; C4F6 86 00
        lda  #>($0180)                       ; C4F8 A9 01
        ldy  #85                             ; C4FA A0 55                B2B2 STD <<5,X
        sta  (rRX),y                         ; C4FC 91 01
        iny                                  ; C4FE C8
        lda  rB                              ; C4FF A5 00
        sta  (rRX),y                         ; C501 91 01
        stz  rB                              ; C503 64 00                B2B4 LDD #$0100
        lda  #>($0100)                       ; C505 A9 01
        ldy  #78                             ; C507 A0 4E                B2B7 STD <<-2,X
        sta  (rRX),y                         ; C509 91 01
        iny                                  ; C50B C8
        lda  rB                              ; C50C A5 00
        sta  (rRX),y                         ; C50E 91 01
        jsr  set_anim_from_state             ; C510 20 A7 FA             B2B9 JSR set_anim_from_state
        lda  boss_state                      ; C513 AD A1 32             B2BC LDA boss_state
        cmp  #$09                            ; C516 C9 09                B2BF CMPA #$09
        bne  loc_C51D                        ; C518 D0 03                B2C1 BEQ hit_special_end
        jmp  hit_special_end                 ; C51A 4C 80 C4
loc_C51D:
        ldy  #96                             ; C51D A0 60                B2C3 LDA <$10,X
        lda  (rRX),y                         ; C51F B1 01
        beq  loc_C526                        ; C521 F0 03                B2C6 BNE hit_special_end
        jmp  hit_special_end                 ; C523 4C 80 C4
loc_C526:
        ldy  #118                            ; C526 A0 76                B2C8 LDA <$26,X
        lda  (rRX),y                         ; C528 B1 01
        beq  loc_C52F                        ; C52A F0 03                B2CB BNE hit_special_end
        jmp  hit_special_end                 ; C52C 4C 80 C4
loc_C52F:
        ldy  #65                             ; C52F A0 41                B2CD INC <<-$0F,X
        lda  (rRX),y                         ; C531 B1 01
        inc  a                               ; C533 1A
        sta  (rRX),y                         ; C534 91 01
        tax                                  ; C536 AA                   B2CF LEAX <$20,X
        clc                                  ; C537 18
        lda  rRX                             ; C538 A5 01
        adc  #32                             ; C53A 69 20
        sta  rRX                             ; C53C 85 01
        bcc  loc_C542                        ; C53E 90 02
        inc  rRX+1                           ; C540 E6 02
loc_C542:
        txa                                  ; C542 8A
        ldy  #65                             ; C543 A0 41                B2D2 CLR <<-$0F,X
        cla                                  ; C545 62
        sta  (rRX),y                         ; C546 91 01
        ldy  #64                             ; C548 A0 40                B2D4 INC <<-$10,X
        lda  (rRX),y                         ; C54A B1 01
        inc  a                               ; C54C 1A
        sta  (rRX),y                         ; C54D 91 01
        lda  #$09                            ; C54F A9 09                B2D6 LDA #$09
        ldy  #84                             ; C551 A0 54                B2D8 STA <<4,X
        sta  (rRX),y                         ; C553 91 01
        ldy  #36                             ; C555 A0 24                B2DA LDA <-$2C,X
        lda  (rRX),y                         ; C557 B1 01
        ldy  #68                             ; C559 A0 44                B2DD STA <<-$0C,X
        sta  (rRX),y                         ; C55B 91 01
        ldy  #38                             ; C55D A0 26                B2DF LDA <-$2A,X
        lda  (rRX),y                         ; C55F B1 01
        sec                                  ; C561 38                   B2E2 SUBA #$0C
        sbc  #$0C                            ; C562 E9 0C
        ldy  #70                             ; C564 A0 46                B2E4 STA <<-$0A,X
        sta  (rRX),y                         ; C566 91 01
        stz  rB                              ; C568 64 00                B2E6 LDD #$FD00
        lda  #>($FD00)                       ; C56A A9 FD
        ldy  #80                             ; C56C A0 50                B2E9 STD ,X
        sta  (rRX),y                         ; C56E 91 01
        iny                                  ; C570 C8
        lda  rB                              ; C571 A5 00
        sta  (rRX),y                         ; C573 91 01
        jmp  set_anim_from_state             ; C575 4C A7 FA             B2EB JMP set_anim_from_state

; ---- if every active enemy slot has +2 set, clear it on the first active one
ensure_one_enemy_flag_clear:
        ldx  #<(enemy_ix-80)                 ; C578 A2 60                B2EE LDX #enemy_ix
        stx  rRX                             ; C57A 86 01
        ldx  #>(enemy_ix-80)                 ; C57C A2 31
        stx  rRX+1                           ; C57E 86 02
        ldx  #$03                            ; C580 A2 03                B2F1 LDB #$03
        stx  rB                              ; C582 86 00
        lda  boss_round                      ; C584 AD 98 2A             B2F3 LDA <boss_round
        cmp  #$01                            ; C587 C9 01                B2F5 CMPA #$01
        beq  enemy_flag_scan                 ; C589 F0 04                B2F7 BEQ enemy_flag_scan
enemy_flag_scan_start:
        ldx  #$05                            ; C58B A2 05                B2F9 LDB #$05
        stx  rB                              ; C58D 86 00
enemy_flag_scan:
        ldy  #64                             ; C58F A0 40                B2FB LDA <<-$10,X
        lda  (rRX),y                         ; C591 B1 01
        beq  enemy_flag_scan_next            ; C593 F0 06                B2FD BEQ enemy_flag_scan_next
        ldy  #82                             ; C595 A0 52                B2FF LDA <<2,X
        lda  (rRX),y                         ; C597 B1 01
        beq  enemy_flag_end                  ; C599 F0 3B                B301 BEQ enemy_flag_end
enemy_flag_scan_next:
        tax                                  ; C59B AA                   B303 LEAX <$40,X
        clc                                  ; C59C 18
        lda  rRX                             ; C59D A5 01
        adc  #64                             ; C59F 69 40
        sta  rRX                             ; C5A1 85 01
        bcc  loc_C5A7                        ; C5A3 90 02
        inc  rRX+1                           ; C5A5 E6 02
loc_C5A7:
        txa                                  ; C5A7 8A
        dec  rB                              ; C5A8 C6 00                B306 DECB
        bne  enemy_flag_scan                 ; C5AA D0 E3                B307 BNE enemy_flag_scan
enemy_flag_clear_one:
        ldx  #<(enemy_ix-80)                 ; C5AC A2 60                B309 LDX #enemy_ix
        stx  rRX                             ; C5AE 86 01
        ldx  #>(enemy_ix-80)                 ; C5B0 A2 31
        stx  rRX+1                           ; C5B2 86 02
        ldx  #$05                            ; C5B4 A2 05                B30C LDB #$05
        stx  rB                              ; C5B6 86 00
enemy_flag_find_active:
        ldy  #64                             ; C5B8 A0 40                B30E LDA <<-$10,X
        lda  (rRX),y                         ; C5BA B1 01
        beq  enemy_flag_find_next            ; C5BC F0 07                B310 BEQ enemy_flag_find_next
        ldy  #82                             ; C5BE A0 52                B312 CLR <<2,X
        cla                                  ; C5C0 62
        sta  (rRX),y                         ; C5C1 91 01
        bra  enemy_flag_end                  ; C5C3 80 11                B314 BRA enemy_flag_end
enemy_flag_find_next:
        tax                                  ; C5C5 AA                   B316 LEAX <$40,X
        clc                                  ; C5C6 18
        lda  rRX                             ; C5C7 A5 01
        adc  #64                             ; C5C9 69 40
        sta  rRX                             ; C5CB 85 01
        bcc  loc_C5D1                        ; C5CD 90 02
        inc  rRX+1                           ; C5CF E6 02
loc_C5D1:
        txa                                  ; C5D1 8A
        dec  rB                              ; C5D2 C6 00                B319 DECB
        bne  enemy_flag_find_active          ; C5D4 D0 E2                B31A BNE enemy_flag_find_active
enemy_flag_end:
        rts                                  ; C5D6 60                   B31C RTS

; ---- no enemy active for $F0 frames while enemies_left != 0: spawn_pending = enemies_left, boss_round = 0
; (with enemies_left = 0: boss_round is cleared at once)
check_all_enemies_gone:
        ldx  #<(enemy_ix-80)                 ; C5D7 A2 60                B31D LDX #enemy_ix
        stx  rRX                             ; C5D9 86 01
        ldx  #>(enemy_ix-80)                 ; C5DB A2 31
        stx  rRX+1                           ; C5DD 86 02
        ldx  #$05                            ; C5DF A2 05                B320 LDB #$05
        stx  rB                              ; C5E1 86 00
enemies_gone_scan:
        ldy  #64                             ; C5E3 A0 40                B322 LDA <<-$10,X
        lda  (rRX),y                         ; C5E5 B1 01
        bne  enemies_gone_reset_timer        ; C5E7 D0 2E                B324 BNE enemies_gone_reset_timer
        tax                                  ; C5E9 AA                   B326 LEAX <$40,X
        clc                                  ; C5EA 18
        lda  rRX                             ; C5EB A5 01
        adc  #64                             ; C5ED 69 40
        sta  rRX                             ; C5EF 85 01
        bcc  loc_C5F5                        ; C5F1 90 02
        inc  rRX+1                           ; C5F3 E6 02
loc_C5F5:
        txa                                  ; C5F5 8A
        dec  rB                              ; C5F6 C6 00                B329 DECB
        bne  enemies_gone_scan               ; C5F8 D0 E9                B32A BNE enemies_gone_scan
        lda  enemies_left                    ; C5FA AD 87 2A             B32C LDA <enemies_left
        beq  enemies_gone_no_event           ; C5FD F0 15                B32E BEQ enemies_gone_no_event
        lda  spawn_pending                   ; C5FF AD 66 30             B330 LDA spawn_pending
        bne  enemies_gone_reset_timer        ; C602 D0 13                B333 BNE enemies_gone_reset_timer
        inc  idle_spawn_timer                ; C604 EE 98 31             B335 INC idle_spawn_timer
        lda  idle_spawn_timer                ; C607 AD 98 31             B338 LDA idle_spawn_timer
        cmp  #$F0                            ; C60A C9 F0                B33B CMPA #$F0
        bcc  enemies_gone_end                ; C60C 90 0C                B33D BCS enemies_gone_end
        lda  enemies_left                    ; C60E AD 87 2A             B33F LDA <enemies_left
        sta  spawn_pending                   ; C611 8D 66 30             B341 STA spawn_pending
enemies_gone_no_event:
        stz  boss_round                      ; C614 9C 98 2A             B344 CLR <boss_round
enemies_gone_reset_timer:
        stz  idle_spawn_timer                ; C617 9C 98 31             B346 CLR idle_spawn_timer
enemies_gone_end:
        rts                                  ; C61A 60                   B349 RTS

; ---- round time limit: count stage_timer down once per frame
update_time_limit:
        ldx  stage_timer+1                   ; C61B AE 86 2A             B34A LDD <stage_timer
        stx  rB                              ; C61E 86 00
        lda  stage_timer                     ; C620 AD 85 2A
        tax                                  ; C623 AA                   B34C SUBD #$0001
        sec                                  ; C624 38
        lda  rB                              ; C625 A5 00
        sbc  #<($0001)                       ; C627 E9 01
        sta  rB                              ; C629 85 00
        txa                                  ; C62B 8A
        sbc  #>($0001)                       ; C62C E9 00
        sta  stage_timer                     ; C62E 8D 85 2A             B34F STD <stage_timer
        ldx  rB                              ; C631 A6 00
        stx  stage_timer+1                   ; C633 8E 86 2A
        cmp  #>($0280)                       ; C636 C9 02                B351 CMPD #$0280   ; near the end: hurry_active
        bne  loc_C63E                        ; C638 D0 04
        ldx  rB                              ; C63A A6 00
        cpx  #<($0280)                       ; C63C E0 80
loc_C63E:
        bne  time_limit_check_zero           ; C63E D0 06                B355 BNE time_limit_check_zero
        lda  #$01                            ; C640 A9 01                B357 LDA #$01
        sta  hurry_active                    ; C642 8D 68 30             B359 STA hurry_active
        rts                                  ; C645 60                   B35C RTS
time_limit_check_zero:
        ldx  stage_timer+1                   ; C646 AE 86 2A             B35D LDD <stage_timer
        stx  rB                              ; C649 86 00
        lda  stage_timer                     ; C64B AD 85 2A
        tax                                  ; C64E AA
        ora  rB                              ; C64F 05 00
        sax                                  ; C651 22
        bne  time_limit_end                  ; C652 D0 13                B35F BNE time_limit_end
        lda  round_end_flag                  ; C654 AD C2 2A             B361 LDA <round_end_flag
        bne  time_limit_end                  ; C657 D0 0E                B363 BNE time_limit_end
        lda  #$02                            ; C659 A9 02                B365 LDA #$02   ; reached zero: round_end_flag = 2 (time over)
        sta  round_end_flag                  ; C65B 8D C2 2A             B367 STA <round_end_flag
        stz  pl_action                       ; C65E 9C 1A 31             B369 CLR pl_action
        stz  item_on                         ; C661 9C 60 31             B36C CLR item_on
        stz  shot2_on                        ; C664 9C 80 31             B36F CLR shot2_on
time_limit_end:
        rts                                  ; C667 60                   B372 RTS

; ---- only while boss_round = 1: the enemy in slot $3260 throws into projectile slot $33B0
special_enemy_try_throw:
        lda  boss_round                      ; C668 AD 98 2A             B373 LDA <boss_round
        cmp  #$01                            ; C66B C9 01                B375 CMPA #$01
        bne  special_throw_end               ; C66D D0 76                B377 BNE special_throw_end
        lda  stage_in_loop                   ; C66F AD 79 2A             B379 LDA <stage_in_loop
        cmp  #$02                            ; C672 C9 02                B37B CMPA #$02
        beq  special_throw_end               ; C674 F0 6F                B37D BEQ special_throw_end
        cmp  #$03                            ; C676 C9 03                B37F CMPA #$03
        beq  special_throw_end               ; C678 F0 6B                B381 BEQ special_throw_end
        lda  difficulty                      ; C67A AD 7C 2A             B383 LDA <difficulty
        cmp  #$04                            ; C67D C9 04                B385 CMPA #$04
        bcc  special_throw_end               ; C67F 90 64                B387 BLS special_throw_end
        beq  special_throw_end               ; C681 F0 62
        cmp  #$20                            ; C683 C9 20                B389 CMPA #$20
        bcc  special_throw_rate_limit        ; C685 90 02                B38B BCS special_throw_rate_limit
        lda  #$1F                            ; C687 A9 1F                B38D LDA #$1F
special_throw_rate_limit:
        ldx  #<(attack_rate_mask_tbl-80)     ; C689 A2 C7                B38F LDU #attack_rate_mask_tbl
        stx  rRU                             ; C68B 86 05
        ldx  #>(attack_rate_mask_tbl-80)     ; C68D A2 D6
        stx  rRU+1                           ; C68F 86 06
        tax                                  ; C691 AA                   B392 LDA A,U
        clc                                  ; C692 18
        adc  #80                             ; C693 69 50
        tay                                  ; C695 A8
        txa                                  ; C696 8A
        lda  (rRU),y                         ; C697 B1 05
        sta  tmp_50                          ; C699 8D 50 2A             B394 STA <tmp_50
        lda  frame_count_lo                  ; C69C AD 20 2A             B396 LDA <frame_count_lo
        and  tmp_50                          ; C69F 2D 50 2A             B398 ANDA <tmp_50
        bne  special_throw_end               ; C6A2 D0 41                B39A BNE special_throw_end
        ldx  #<(boss_body_ix-80)             ; C6A4 A2 20                B39C LDX #boss_body_ix
        stx  rRX                             ; C6A6 86 01
        ldx  #>(boss_body_ix-80)             ; C6A8 A2 32
        stx  rRX+1                           ; C6AA 86 02
        ldy  #64                             ; C6AC A0 40                B39F LDA <<-$10,X
        lda  (rRX),y                         ; C6AE B1 01
        beq  special_throw_end               ; C6B0 F0 33                B3A1 BEQ special_throw_end
        ldy  #70                             ; C6B2 A0 46                B3A3 LDA <<-$0A,X
        lda  (rRX),y                         ; C6B4 B1 01
        cmp  pl_floor_y                      ; C6B6 CD 1B 31             B3A5 CMPA pl_floor_y
        bne  special_throw_end               ; C6B9 D0 2A                B3A8 BNE special_throw_end
        ldy  #77                             ; C6BB A0 4D                B3AA LDB <<-3,X
        lda  (rRX),y                         ; C6BD B1 01
        sta  rB                              ; C6BF 85 00
        ldy  #68                             ; C6C1 A0 44                B3AC LDA <<-$0C,X
        lda  (rRX),y                         ; C6C3 B1 01
        sec                                  ; C6C5 38                   B3AE SUBA pl_x
        sbc  pl_x                            ; C6C6 ED 04 31
        bcs  special_throw_check_right       ; C6C9 B0 08                B3B1 BCC special_throw_check_right
        ldx  rB                              ; C6CB A6 00                B3B3 CMPB #$00
        cpx  #$00                            ; C6CD E0 00
        bne  special_throw_end               ; C6CF D0 14                B3B5 BNE special_throw_end
        bra  special_throw_check_distance    ; C6D1 80 06                B3B7 BRA special_throw_check_distance
special_throw_check_right:
        ldx  rB                              ; C6D3 A6 00                B3B9 CMPB #$02
        cpx  #$02                            ; C6D5 E0 02
        bne  special_throw_end               ; C6D7 D0 0C                B3BB BNE special_throw_end
special_throw_check_distance:
        clc                                  ; C6D9 18                   B3BD ADDA #$50
        adc  #$50                            ; C6DA 69 50
        cmp  #$A0                            ; C6DC C9 A0                B3BF CMPA #$A0
        bcc  special_throw_end               ; C6DE 90 05                B3C1 BLS special_throw_end
        beq  special_throw_end               ; C6E0 F0 03
        jsr  spawn_special_projectile        ; C6E2 20 E6 C6             B3C3 JSR spawn_special_projectile
special_throw_end:
        rts                                  ; C6E5 60                   B3C6 RTS

; ---- like spawn_projectile, fixed slot; types 10 and up also change the thrower's animation
spawn_special_projectile:
        ldx  #<(boss_body_ix-80)             ; C6E6 A2 20                B3C7 LDX #boss_body_ix
        stx  rRX                             ; C6E8 86 01
        ldx  #>(boss_body_ix-80)             ; C6EA A2 32
        stx  rRX+1                           ; C6EC 86 02
        ldy  #65                             ; C6EE A0 41                B3CA LDA <<-$0F,X
        lda  (rRX),y                         ; C6F0 B1 01
        cmp  #$10                            ; C6F2 C9 10                B3CC CMPA #$10
        bcs  special_throw_end               ; C6F4 B0 EF                B3CE BCC special_throw_end
        ldy  #68                             ; C6F6 A0 44                B3D0 LDA <<-$0C,X
        lda  (rRX),y                         ; C6F8 B1 01
        clc                                  ; C6FA 18                   B3D2 ADDA #$08
        adc  #$08                            ; C6FB 69 08
        clc                                  ; C6FD 18                   B3D4 ADDA #$18
        adc  #$18                            ; C6FE 69 18
        cmp  #$30                            ; C700 C9 30                B3D6 CMPA #$30
        bcc  special_throw_end               ; C702 90 E1                B3D8 BCS special_throw_end
        ldx  #<(spr33A0_ix-80)               ; C704 A2 60                B3DA LDU #spr33A0_ix
        stx  rRU                             ; C706 86 05
        ldx  #>(spr33A0_ix-80)               ; C708 A2 33
        stx  rRU+1                           ; C70A 86 06
        ldy  #86                             ; C70C A0 56                B3DD LDA <<6,U
        lda  (rRU),y                         ; C70E B1 05
        bne  special_throw_end               ; C710 D0 D3                B3DF BNE special_throw_end
        ldy  #64                             ; C712 A0 40                B3E1 LDA <<-$10,U
        lda  (rRU),y                         ; C714 B1 05
        bne  special_throw_end               ; C716 D0 CD                B3E3 BNE special_throw_end
        ldy  #65                             ; C718 A0 41                B3E5 CLR <<-$0F,U
        cla                                  ; C71A 62
        sta  (rRU),y                         ; C71B 91 05
        ldy  #84                             ; C71D A0 54                B3E7 CLR <<4,U
        cla                                  ; C71F 62
        sta  (rRU),y                         ; C720 91 05
        ldy  #67                             ; C722 A0 43                B3E9 CLR <<-$0D,X
        cla                                  ; C724 62
        sta  (rRX),y                         ; C725 91 01
        ldy  #86                             ; C727 A0 56                B3EB INC <<6,U
        lda  (rRU),y                         ; C729 B1 05
        inc  a                               ; C72B 1A
        sta  (rRU),y                         ; C72C 91 05
        ldy  #68                             ; C72E A0 44                B3ED LDA <<-$0C,X
        lda  (rRX),y                         ; C730 B1 01
        clc                                  ; C732 18                   B3EF ADDA #$08
        adc  #$08                            ; C733 69 08
        ldy  #68                             ; C735 A0 44                B3F1 STA <<-$0C,U
        sta  (rRU),y                         ; C737 91 05
        ldy  #70                             ; C739 A0 46                B3F3 LDA <<-$0A,X
        lda  (rRX),y                         ; C73B B1 01
        clc                                  ; C73D 18                   B3F5 ADDA #$04
        adc  #$04                            ; C73E 69 04
        ldy  #70                             ; C740 A0 46                B3F7 STA <<-$0A,U
        sta  (rRU),y                         ; C742 91 05
        lda  #$10                            ; C744 A9 10                B3F9 LDA #$10
        ldy  #83                             ; C746 A0 53                B3FB STA <<3,U
        sta  (rRU),y                         ; C748 91 05
        ldx  #<(special_projectile_anim_dir0-80) ; C74A A2 5D                B3FD LDY #special_projectile_anim_dir0
        stx  rRY                             ; C74C 86 03
        ldx  #>(special_projectile_anim_dir0-80) ; C74E A2 D0
        stx  rRY+1                           ; C750 86 04
        ldy  #77                             ; C752 A0 4D                B401 LDA <<-3,X
        lda  (rRX),y                         ; C754 B1 01
        beq  special_anim_set                ; C756 F0 08                B403 BEQ special_anim_set
        ldx  #<(special_projectile_anim_dir1-80) ; C758 A2 6B                B405 LDY #special_projectile_anim_dir1
        stx  rRY                             ; C75A 86 03
        ldx  #>(special_projectile_anim_dir1-80) ; C75C A2 D0
        stx  rRY+1                           ; C75E 86 04
special_anim_set:
        ldy  #75                             ; C760 A0 4B                B409 STY <<-6,U
        clc                                  ; C762 18
        lda  rRY                             ; C763 A5 03
        adc  #80                             ; C765 69 50
        sta  (rRU),y                         ; C767 91 05
        dey                                  ; C769 88
        lda  rRY+1                           ; C76A A5 04
        adc  #0                              ; C76C 69 00
        sta  (rRU),y                         ; C76E 91 05
        cla                                  ; C770 62                   B40C CLRA
        ldy  #76                             ; C771 A0 4C                B40D STA <<-4,U
        sta  (rRU),y                         ; C773 91 05
        ldx  #<($0280-80)                    ; C775 A2 30                B40F LDY #$0280
        stx  rRY                             ; C777 86 03
        ldx  #>($0280-80)                    ; C779 A2 02
        stx  rRY+1                           ; C77B 86 04
        ldy  #68                             ; C77D A0 44                B413 LDB <<-$0C,X
        lda  (rRX),y                         ; C77F B1 01
        sta  rB                              ; C781 85 00
        lda  rB                              ; C783 A5 00                B415 ADDB #$80
        clc                                  ; C785 18
        adc  #$80                            ; C786 69 80
        sta  rB                              ; C788 85 00
        ldy  #77                             ; C78A A0 4D                B417 LDA <<-3,X
        lda  (rRX),y                         ; C78C B1 01
        ldy  #77                             ; C78E A0 4D                B419 STA <<-3,U
        sta  (rRU),y                         ; C790 91 05
        ora  #0                              ; C792 09 00
        beq  special_velocity_set            ; C794 F0 08                B41B BEQ special_velocity_set
        ldx  #<($FD80-80)                    ; C796 A2 30                B41D LDY #$FD80
        stx  rRY                             ; C798 86 03
        ldx  #>($FD80-80)                    ; C79A A2 FD
        stx  rRY+1                           ; C79C 86 04
special_velocity_set:
        ldy  #82                             ; C79E A0 52                B421 STB <<2,U
        lda  rB                              ; C7A0 A5 00
        sta  (rRU),y                         ; C7A2 91 05
        clc                                  ; C7A4 18                   B423 TFR Y,D
        lda  rRY                             ; C7A5 A5 03
        adc  #80                             ; C7A7 69 50
        sta  rB                              ; C7A9 85 00
        lda  rRY+1                           ; C7AB A5 04
        adc  #0                              ; C7AD 69 00
        ldy  #78                             ; C7AF A0 4E                B425 STD <<-2,U
        sta  (rRU),y                         ; C7B1 91 05
        iny                                  ; C7B3 C8
        lda  rB                              ; C7B4 A5 00
        sta  (rRU),y                         ; C7B6 91 05
        stz  rB                              ; C7B8 64 00                B427 LDD #$0000
        lda  #>($0000)                       ; C7BA A9 00
        ldy  #80                             ; C7BC A0 50                B42A STD ,U
        sta  (rRU),y                         ; C7BE 91 05
        iny                                  ; C7C0 C8
        lda  rB                              ; C7C1 A5 00
        sta  (rRU),y                         ; C7C3 91 05
        ldy  #119                            ; C7C5 A0 77                B42C STU <$26,X
        clc                                  ; C7C7 18
        lda  rRU                             ; C7C8 A5 05
        adc  #80                             ; C7CA 69 50
        sta  (rRX),y                         ; C7CC 91 01
        dey                                  ; C7CE 88
        lda  rRU+1                           ; C7CF A5 06
        adc  #0                              ; C7D1 69 00
        sta  (rRX),y                         ; C7D3 91 01
        ldy  #65                             ; C7D5 A0 41                B42F LDA <<-$0F,X
        lda  (rRX),y                         ; C7D7 B1 01
        ldy  #92                             ; C7D9 A0 5C                B431 STA <<$0C,X
        sta  (rRX),y                         ; C7DB 91 01
        lda  #$10                            ; C7DD A9 10                B433 LDA #$10
        ldy  #65                             ; C7DF A0 41                B435 STA <<-$0F,X
        sta  (rRX),y                         ; C7E1 91 01
        lda  #$20                            ; C7E3 A9 20                B437 LDA #$20
        ldy  #90                             ; C7E5 A0 5A                B439 STA <<$0A,X
        sta  (rRX),y                         ; C7E7 91 01
        ldx  #<(boss_throw_anim_ptr_tbl-80)  ; C7E9 A2 FF                B43B LDU #boss_throw_anim_ptr_tbl
        stx  rRU                             ; C7EB 86 05
        ldx  #>(boss_throw_anim_ptr_tbl-80)  ; C7ED A2 D9
        stx  rRU+1                           ; C7EF 86 06
        ldy  #84                             ; C7F1 A0 54                B43E LDA <<4,X
        lda  (rRX),y                         ; C7F3 B1 01
        cmp  #$0A                            ; C7F5 C9 0A                B440 CMPA #$0A
        bcc  special_spawn_end               ; C7F7 90 2B                B442 BCS special_spawn_end
        sec                                  ; C7F9 38                   B444 SUBA #$0A
        sbc  #$0A                            ; C7FA E9 0A
        asl  a                               ; C7FC 0A                   B446 LSLA
        tax                                  ; C7FD AA                   B447 LDU A,U
        clc                                  ; C7FE 18
        adc  #81                             ; C7FF 69 51
        tay                                  ; C801 A8
        txa                                  ; C802 8A
        lda  (rRU),y                         ; C803 B1 05
        sec                                  ; C805 38
        sbc  #80                             ; C806 E9 50
        sta  rT                              ; C808 85 09
        dey                                  ; C80A 88
        lda  (rRU),y                         ; C80B B1 05
        sbc  #0                              ; C80D E9 00
        sta  rRU+1                           ; C80F 85 06
        lda  rT                              ; C811 A5 09
        sta  rRU                             ; C813 85 05
        ldy  #77                             ; C815 A0 4D                B449 LDB <<-3,X
        lda  (rRX),y                         ; C817 B1 01
        sta  rB                              ; C819 85 00
        beq  special_anim_select             ; C81B F0 04                B44B BEQ special_anim_select
        ldx  #$01                            ; C81D A2 01                B44D LDB #$01
        stx  rB                              ; C81F 86 00
special_anim_select:
        jmp  start_anim_4sprite              ; C821 4C B6 FB             B44F JMP start_anim_4sprite
special_spawn_end:
        rts                                  ; C824 60                   B452 RTS
