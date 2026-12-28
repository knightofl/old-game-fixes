; stage_hazards - banks 1-5 at $4000-$DFFF, starts at $BF48
        .segment "GAME"

; ---- per-frame stage logic (called from the in-game loop at $685E)
update_stage_hazards:
        jsr  flag_low_level_event            ; BF48 20 4D C0             AFA1 JSR flag_low_level_event
        jsr  check_round_clear               ; BF4B 20 69 BF             AFA4 BSR check_round_clear
        jsr  ensure_one_enemy_flag_clear     ; BF4E 20 81 C5             AFA6 JSR ensure_one_enemy_flag_clear
        jsr  enemies_try_throw               ; BF51 20 FE C0             AFA9 JSR enemies_try_throw
        jsr  special_enemy_try_throw         ; BF54 20 71 C6             AFAC JSR special_enemy_try_throw
        jsr  update_projectiles              ; BF57 20 0F C3             AFAF JSR update_projectiles
        jsr  spawn_periodic_hazard           ; BF5A 20 8A C4             AFB2 JSR spawn_periodic_hazard
        jsr  check_player_hit_special        ; BF5D 20 E3 C3             AFB5 JSR check_player_hit_special
        jsr  check_player_hit_by_projectiles ; BF60 20 61 C0             AFB8 JSR check_player_hit_by_projectiles
        jsr  check_all_enemies_gone          ; BF63 20 E0 C5             AFBB JSR check_all_enemies_gone
        jmp  update_time_limit               ; BF66 4C 24 C6             AFBE JMP update_time_limit

; ---- round clear: stage_phase set, enemies_left = 0 and boss_round != 1 -> clear_timer = 0, sub_state = 5
check_round_clear:
        lda  stage_phase                     ; BF69 AD 9A 2A             AFC1 LDA <stage_phase
        beq  check_round_clear_end           ; BF6C F0 14                AFC3 BEQ check_round_clear_end
        lda  enemies_left                    ; BF6E AD 87 2A             AFC5 LDA <enemies_left
        bne  check_round_clear_end           ; BF71 D0 0F                AFC7 BNE check_round_clear_end
        lda  boss_round                      ; BF73 AD 98 2A             AFC9 LDA <boss_round
        cmp  #$01                            ; BF76 C9 01                AFCB CMPA #$01
        beq  check_round_clear_end           ; BF78 F0 08                AFCD BEQ check_round_clear_end
        stz  clear_timer                     ; BF7A 9C 31 30             AFCF CLR clear_timer
        lda  #$05                            ; BF7D A9 05                AFD2 LDA #$05
        sta  sub_state                       ; BF7F 8D 08 2A             AFD4 STA <sub_state
check_round_clear_end:
        rts                                  ; BF82 60                   AFD6 RTS

; ---- floor / platform test for the object at X. Returns carry set and A = platform level
; when the object is at most 12 below a platform whose extent contains it (or on the ground).
find_floor_for_object:
        ldy  #70                             ; BF83 A0 46                AFD7 LDA <<-$0A,X
        lda  (rRX),y                         ; BF85 B1 01
        ldy  #68                             ; BF87 A0 44                AFD9 LDB <<-$0C,X
        tax                                  ; BF89 AA
        lda  (rRX),y                         ; BF8A B1 01
        sta  rB                              ; BF8C 85 00
        sax                                  ; BF8E 22
        dec  a                               ; BF8F 3A                   AFDB DECA   ; level coordinate - 1

; ---- same with A = level coordinate, B = other screen coordinate
find_floor_at:
        sta  tmp_50                          ; BF90 8D 50 2A             AFDC STA <tmp_50
        ldx  rB                              ; BF93 A6 00                AFDE STB <tmp_51
        stx  tmp_51                          ; BF95 8E 51 2A
        ldy  #84                             ; BF98 A0 54                AFE0 LDA <<4,X
        lda  (rRX),y                         ; BF9A B1 01
        cmp  #$0A                            ; BF9C C9 0A                AFE2 CMPA #$0A
        bcc  find_floor_adjust_done          ; BF9E 90 0C                AFE4 BCS find_floor_adjust_done
        lda  rB                              ; BFA0 A5 00                AFE6 ADDB #$08   ; types 10 and up are offset by 8
        clc                                  ; BFA2 18
        adc  #$08                            ; BFA3 69 08
        sta  rB                              ; BFA5 85 00
        ldx  rB                              ; BFA7 A6 00                AFE8 STB <tmp_51
        stx  tmp_51                          ; BFA9 8E 51 2A
find_floor_adjust_done:
        ldx  #<(floor_seg_ptr_tbl-80)        ; BFAC A2 90                AFEA LDU #floor_seg_ptr_tbl   ; platform list of the current layout: level, min(16 bit), max(16 bit); 0 ends
        stx  rRU                             ; BFAE 86 05
        ldx  #>(floor_seg_ptr_tbl-80)        ; BFB0 A2 D9
        stx  rRU+1                           ; BFB2 86 06
        lda  stage_x2                        ; BFB4 AD B9 2A             AFED LDA <stage_x2
        tax                                  ; BFB7 AA                   AFEF LDU A,U
        clc                                  ; BFB8 18
        adc  #81                             ; BFB9 69 51
        tay                                  ; BFBB A8
        txa                                  ; BFBC 8A
        lda  (rRU),y                         ; BFBD B1 05
        sec                                  ; BFBF 38
        sbc  #80                             ; BFC0 E9 50
        sta  rT                              ; BFC2 85 09
        dey                                  ; BFC4 88
        lda  (rRU),y                         ; BFC5 B1 05
        sbc  #0                              ; BFC7 E9 00
        sta  rRU+1                           ; BFC9 85 06
        lda  rT                              ; BFCB A5 09
        sta  rRU                             ; BFCD 85 05
find_floor_next_platform:
        lda  tmp_50                          ; BFCF AD 50 2A             AFF1 LDA <tmp_50
        ldy  #80                             ; BFD2 A0 50                AFF3 SUBA ,U
        sec                                  ; BFD4 38
        sbc  (rRU),y                         ; BFD5 F1 05
        bcs  find_floor_skip                 ; BFD7 B0 57                AFF5 BCC find_floor_skip
        eor  #$FF                            ; BFD9 49 FF                AFF7 NEGA
        inc  a                               ; BFDB 1A
        cmp  #$0C                            ; BFDC C9 0C                AFF8 CMPA #$0C
        beq  loc_BFE2                        ; BFDE F0 02                AFFA BHI find_floor_skip
        bcs  find_floor_skip                 ; BFE0 B0 4E
loc_BFE2:
        cla                                  ; BFE2 62                   AFFC CLRA
        ldx  tmp_51                          ; BFE3 AE 51 2A             AFFD LDB <tmp_51   ; screen x to stage position (camera_x)
        stx  rB                              ; BFE6 86 00
        tax                                  ; BFE8 AA                   AFFF SUBD #$0010
        sec                                  ; BFE9 38
        lda  rB                              ; BFEA A5 00
        sbc  #<($0010)                       ; BFEC E9 10
        sta  rB                              ; BFEE 85 00
        txa                                  ; BFF0 8A
        sbc  #>($0010)                       ; BFF1 E9 00
        tax                                  ; BFF3 AA                   B002 ADDD <camera_x
        clc                                  ; BFF4 18
        lda  rB                              ; BFF5 A5 00
        adc  camera_x+1                      ; BFF7 6D D1 2A
        sta  rB                              ; BFFA 85 00
        txa                                  ; BFFC 8A
        adc  camera_x                        ; BFFD 6D D0 2A
        ldy  #82                             ; C000 A0 52                B004 CMPD <<1,U
loc_C002:
        dey                                  ; C002 88
loc_C003:
        cmp  (rRU),y                         ; C003 D1 05
        bne  loc_C00E                        ; C005 D0 07
        iny                                  ; C007 C8
        tax                                  ; C008 AA
        lda  rB                              ; C009 A5 00
        cmp  (rRU),y                         ; C00B D1 05
        sax                                  ; C00D 22
loc_C00E:
        bcc  find_floor_skip                 ; C00E 90 20                B007 BCS find_floor_skip
        ldy  #84                             ; C010 A0 54                B009 CMPD <<3,U
        dey                                  ; C012 88
        cmp  (rRU),y                         ; C013 D1 05
        bne  loc_C01E                        ; C015 D0 07
        iny                                  ; C017 C8
        tax                                  ; C018 AA
        lda  rB                              ; C019 A5 00
        cmp  (rRU),y                         ; C01B D1 05
        sax                                  ; C01D 22
loc_C01E:
        beq  loc_C022                        ; C01E F0 02                B00C BHI find_floor_skip
        bcs  find_floor_skip                 ; C020 B0 0E
loc_C022:
        ldy  #80                             ; C022 A0 50                B00E LDA ,U
        lda  (rRU),y                         ; C024 B1 05
find_floor_hit:
        tax                                  ; C026 AA                   B010 COMB
        lda  rB                              ; C027 A5 00
        eor  #$FF                            ; C029 49 FF
        sta  rB                              ; C02B 85 00
        sax                                  ; C02D 22
        sec                                  ; C02E 38
        rts                                  ; C02F 60                   B011 RTS
find_floor_skip:
        tax                                  ; C030 AA                   B012 LEAU <<5,U
        clc                                  ; C031 18
        lda  rRU                             ; C032 A5 05
        adc  #5                              ; C034 69 05
        sta  rRU                             ; C036 85 05
        bcc  loc_C03C                        ; C038 90 02
        inc  rRU+1                           ; C03A E6 06
loc_C03C:
        txa                                  ; C03C 8A
        ldy  #80                             ; C03D A0 50                B014 TST ,U
        lda  (rRU),y                         ; C03F B1 05
        bne  find_floor_next_platform        ; C041 D0 8C                B016 BNE find_floor_next_platform
        lda  #$20                            ; C043 A9 20                B018 LDA #$20   ; no platform: levels up to $20 count as ground
        cmp  tmp_50                          ; C045 CD 50 2A             B01A CMPA <tmp_50
        bcs  find_floor_hit                  ; C048 B0 DC                B01C BCC find_floor_hit
        cla                                  ; C04A 62                   B01E CLRA
        clc                                  ; C04B 18
        rts                                  ; C04C 60                   B01F RTS

; ---- player down: round_end_flag = 1 once pl_y is $10 or less
flag_low_level_event:
        ldx  round_end_flag                  ; C04D AE C2 2A             B020 TST <round_end_flag
        bne  flag_low_level_event_end        ; C050 D0 0E                B022 BNE flag_low_level_event_end
        lda  pl_y                            ; C052 AD 06 31             B024 LDA pl_y
        cmp  #$10                            ; C055 C9 10                B027 CMPA #$10
        beq  loc_C05B                        ; C057 F0 02                B029 BHI flag_low_level_event_end
        bcs  flag_low_level_event_end        ; C059 B0 05
loc_C05B:
        lda  #$01                            ; C05B A9 01                B02B LDA #$01
        sta  round_end_flag                  ; C05D 8D C2 2A             B02D STA <round_end_flag
flag_low_level_event_end:
        rts                                  ; C060 60                   B02F RTS

; ---- test the player against the four projectile slots at $3350 (stride $20)
check_player_hit_by_projectiles:
        ldx  #<(spr3340_ix-80)               ; C061 A2 00                B030 LDX #spr3340_ix
        stx  rRX                             ; C063 86 01
        ldx  #>(spr3340_ix-80)               ; C065 A2 33
        stx  rRX+1                           ; C067 86 02
        ldx  #$04                            ; C069 A2 04                B033 LDB #$04
        stx  rB                              ; C06B 86 00
        ldx  rB                              ; C06D A6 00                B035 STB <tmp_50
        stx  tmp_50                          ; C06F 8E 50 2A
projectile_hit_loop:
        ldy  #64                             ; C072 A0 40                B037 LDA <<-$10,X
        lda  (rRX),y                         ; C074 B1 01
        beq  projectile_hit_next             ; C076 F0 70                B039 BEQ projectile_hit_next
        ldy  #68                             ; C078 A0 44                B03B LDA <<-$0C,X
        lda  (rRX),y                         ; C07A B1 01
        sec                                  ; C07C 38                   B03D SUBA pl_x   ; horizontal window depends on the object type (9 is wider)
        sbc  pl_x                            ; C07D ED 04 31
        ldy  #84                             ; C080 A0 54                B040 LDB <<4,X
        tax                                  ; C082 AA
        lda  (rRX),y                         ; C083 B1 01
        sta  rB                              ; C085 85 00
        sax                                  ; C087 22
        ldx  rB                              ; C088 A6 00                B042 CMPB #$09
        cpx  #$09                            ; C08A E0 09
        bne  projectile_hit_narrow           ; C08C D0 0B                B044 BNE projectile_hit_narrow
        clc                                  ; C08E 18                   B046 ADDA #$0A
        adc  #$0A                            ; C08F 69 0A
        cmp  #$14                            ; C091 C9 14                B048 CMPA #$14
        beq  loc_C097                        ; C093 F0 02                B04A BHI projectile_hit_next
        bcs  projectile_hit_next             ; C095 B0 51
loc_C097:
        bra  projectile_hit_check_level      ; C097 80 09                B04C BRA projectile_hit_check_level
projectile_hit_narrow:
        clc                                  ; C099 18                   B04E ADDA #$06
        adc  #$06                            ; C09A 69 06
        cmp  #$0C                            ; C09C C9 0C                B050 CMPA #$0C
        beq  projectile_hit_check_level      ; C09E F0 02                B052 BHI projectile_hit_next
        bcs  projectile_hit_next             ; C0A0 B0 46
projectile_hit_check_level:
        ldy  #70                             ; C0A2 A0 46                B054 LDA <<-$0A,X
        lda  (rRX),y                         ; C0A4 B1 01
        sec                                  ; C0A6 38                   B056 SUBA pl_y
        sbc  pl_y                            ; C0A7 ED 06 31
        clc                                  ; C0AA 18                   B059 ADDA #$08
        adc  #$08                            ; C0AB 69 08
        cmp  #$1B                            ; C0AD C9 1B                B05B CMPA #$1B
        beq  loc_C0B3                        ; C0AF F0 02                B05D BHI projectile_hit_next
        bcs  projectile_hit_next             ; C0B1 B0 35
loc_C0B3:
        stz  pl_hit_by_shot                  ; C0B3 9C 5D 31             B05F CLR pl_hit_by_shot
        lda  pl_airborne                     ; C0B6 AD 13 31             B062 LDA pl_airborne   ; 1 when airborne: player_take_hit ($8626) then knocks the player down
        beq  projectile_hit_side             ; C0B9 F0 03                B065 BEQ projectile_hit_side
        inc  pl_hit_by_shot                  ; C0BB EE 5D 31             B067 INC pl_hit_by_shot
projectile_hit_side:
        stz  pl_knock_left                   ; C0BE 9C 11 31             B06A CLR pl_knock_left
        ldy  #89                             ; C0C1 A0 59                B06D LDA <<9,X
        lda  (rRX),y                         ; C0C3 B1 01
        bne  projectile_hit_next             ; C0C5 D0 21                B06F BNE projectile_hit_next
        lda  pl_x                            ; C0C7 AD 04 31             B071 LDA pl_x
        ldy  #68                             ; C0CA A0 44                B074 CMPA <<-$0C,X
        cmp  (rRX),y                         ; C0CC D1 01
        bcs  projectile_hit_apply            ; C0CE B0 03                B076 BCC projectile_hit_apply
        inc  pl_knock_left                   ; C0D0 EE 11 31             B078 INC pl_knock_left
projectile_hit_apply:
        ldx  contact_lock                    ; C0D3 AE 32 30             B07B TST contact_lock   ; contact_lock: skip while the player is still protected
        bne  projectile_hit_end              ; C0D6 D0 25                B07E BNE projectile_hit_end
        stz  pl_action                       ; C0D8 9C 1A 31             B080 CLR pl_action
        inc  contact_lock                    ; C0DB EE 32 30             B083 INC contact_lock
loc_C0DE:
        ldy  #64                             ; C0DE A0 40                B086 CLR <<-$10,X
        cla                                  ; C0E0 62
        sta  (rRX),y                         ; C0E1 91 01
        jsr  player_take_hit                 ; C0E3 20 E8 A0             B088 JSR player_take_hit   ; start the player hit reaction
        bra  projectile_hit_end              ; C0E6 80 15                B08B BRA projectile_hit_end
projectile_hit_next:
        tax                                  ; C0E8 AA                   B08D LEAX <$20,X
        clc                                  ; C0E9 18
        lda  rRX                             ; C0EA A5 01
        adc  #32                             ; C0EC 69 20
        sta  rRX                             ; C0EE 85 01
        bcc  loc_C0F4                        ; C0F0 90 02
        inc  rRX+1                           ; C0F2 E6 02
loc_C0F4:
        txa                                  ; C0F4 8A
        dec  tmp_50                          ; C0F5 CE 50 2A             B090 DEC <tmp_50
        beq  projectile_hit_end              ; C0F8 F0 03                B092 BNE projectile_hit_loop
        jmp  projectile_hit_loop             ; C0FA 4C 72 C0
projectile_hit_end:
        rts                                  ; C0FD 60                   B094 RTS

; ---- an enemy on the player's level, facing the player and far enough away may throw
enemies_try_throw:
        lda  difficulty                      ; C0FE AD 7C 2A             B095 LDA <difficulty
        cmp  #$06                            ; C101 C9 06                B097 CMPA #$06
        bcs  loc_C108                        ; C103 B0 03                B099 BCS throw_scan_end   ; no throws below difficulty 6
        jmp  throw_scan_end                  ; C105 4C BD C1
loc_C108:
        lda  boss_state                      ; C108 AD A1 32             B09B LDA boss_state
        cmp  #$09                            ; C10B C9 09                B09E CMPA #$09
        bne  loc_C112                        ; C10D D0 03                B0A0 BEQ throw_scan_end
        jmp  throw_scan_end                  ; C10F 4C BD C1
loc_C112:
        cmp  #$0B                            ; C112 C9 0B                B0A2 CMPA #$0B
        bne  loc_C119                        ; C114 D0 03                B0A4 BEQ throw_scan_end
        jmp  throw_scan_end                  ; C116 4C BD C1
loc_C119:
        cmp  #$20                            ; C119 C9 20                B0A6 CMPA #$20
        bcc  throw_mask_index                ; C11B 90 02                B0A8 BCS throw_mask_index
        lda  #$1F                            ; C11D A9 1F                B0AA LDA #$1F
throw_mask_index:
        ldx  #<(attack_rate_mask_tbl-80)     ; C11F A2 D0                B0AC LDU #attack_rate_mask_tbl
        stx  rRU                             ; C121 86 05
        ldx  #>(attack_rate_mask_tbl-80)     ; C123 A2 D6
        stx  rRU+1                           ; C125 86 06
        tax                                  ; C127 AA                   B0AF LDA A,U   ; random-like rate limit: mask table $E28D (indexed by boss_state) ANDed with frame counter
        clc                                  ; C128 18
        adc  #80                             ; C129 69 50
        tay                                  ; C12B A8
        txa                                  ; C12C 8A
        lda  (rRU),y                         ; C12D B1 05
        sta  tmp_50                          ; C12F 8D 50 2A             B0B1 STA <tmp_50
        lda  frame_count_lo                  ; C132 AD 20 2A             B0B3 LDA <frame_count_lo
        and  tmp_50                          ; C135 2D 50 2A             B0B5 ANDA <tmp_50
        beq  loc_C13D                        ; C138 F0 03                B0B7 BNE throw_scan_end
        jmp  throw_scan_end                  ; C13A 4C BD C1
loc_C13D:
        ldx  #<(enemy_ix-80)                 ; C13D A2 60                B0B9 LDX #enemy_ix
        stx  rRX                             ; C13F 86 01
        ldx  #>(enemy_ix-80)                 ; C141 A2 31
        stx  rRX+1                           ; C143 86 02
        ldx  #$03                            ; C145 A2 03                B0BC LDB #$03
        stx  rB                              ; C147 86 00
        lda  boss_round                      ; C149 AD 98 2A             B0BE LDA <boss_round   ; 3 thrower slots while boss_round != 0, else 5
        bne  throw_scan_start                ; C14C D0 04                B0C0 BNE throw_scan_start
        ldx  #$05                            ; C14E A2 05                B0C2 LDB #$05
        stx  rB                              ; C150 86 00
throw_scan_start:
        ldx  rB                              ; C152 A6 00                B0C4 STB <tmp_50
        stx  tmp_50                          ; C154 8E 50 2A
throw_scan_loop:
        ldy  #64                             ; C157 A0 40                B0C6 LDA <<-$10,X
        lda  (rRX),y                         ; C159 B1 01
        beq  throw_scan_next                 ; C15B F0 4E                B0C8 BEQ throw_scan_next
        ldy  #88                             ; C15D A0 58                B0CA LDA <<8,X
        lda  (rRX),y                         ; C15F B1 01
        bit  #$12                            ; C161 89 12                B0CC BITA #$12
        bne  throw_scan_next                 ; C163 D0 46                B0CE BNE throw_scan_next
        ldy  #91                             ; C165 A0 5B                B0D0 LDA <<$0B,X
        lda  (rRX),y                         ; C167 B1 01
        cmp  #$02                            ; C169 C9 02                B0D2 CMPA #$02
        bcs  throw_scan_next                 ; C16B B0 3E                B0D4 BCC throw_scan_next
        ldy  #70                             ; C16D A0 46                B0D6 LDA <<-$0A,X
        lda  (rRX),y                         ; C16F B1 01
        cmp  pl_floor_y                      ; C171 CD 1B 31             B0D8 CMPA pl_floor_y
        bne  throw_scan_next                 ; C174 D0 35                B0DB BNE throw_scan_next
        ldy  #77                             ; C176 A0 4D                B0DD LDB <<-3,X
        lda  (rRX),y                         ; C178 B1 01
        sta  rB                              ; C17A 85 00
        ldy  #68                             ; C17C A0 44                B0DF LDA <<-$0C,X   ; the enemy must face the player
        lda  (rRX),y                         ; C17E B1 01
        sec                                  ; C180 38                   B0E1 SUBA pl_x
        sbc  pl_x                            ; C181 ED 04 31
        bcs  throw_check_right               ; C184 B0 08                B0E4 BCC throw_check_right
        ldx  rB                              ; C186 A6 00                B0E6 CMPB #$00
        cpx  #$00                            ; C188 E0 00
        bne  throw_scan_next                 ; C18A D0 1F                B0E8 BNE throw_scan_next
        bra  throw_check_distance            ; C18C 80 06                B0EA BRA throw_check_distance
throw_check_right:
        ldx  rB                              ; C18E A6 00                B0EC CMPB #$02
        cpx  #$02                            ; C190 E0 02
        bne  throw_scan_next                 ; C192 D0 17                B0EE BNE throw_scan_next
throw_check_distance:
        clc                                  ; C194 18                   B0F0 ADDA #$50   ; horizontal distance more than $50
        adc  #$50                            ; C195 69 50
        cmp  #$A0                            ; C197 C9 A0                B0F2 CMPA #$A0
        bcc  throw_scan_next                 ; C199 90 10                B0F4 BLS throw_scan_next
        beq  throw_scan_next                 ; C19B F0 0E
        jsr  spawn_projectile                ; C19D 20 C2 C1             B0F6 JSR spawn_projectile
        bcc  throw_scan_end                  ; C1A0 90 1B                B0F9 BCC throw_scan_end
        ldy  #91                             ; C1A2 A0 5B                B0FB INC <<$0B,X   ; count throws of this enemy (fewer than 2 allowed)
        lda  (rRX),y                         ; C1A4 B1 01
        inc  a                               ; C1A6 1A
        sta  (rRX),y                         ; C1A7 91 01
        bra  throw_scan_end                  ; C1A9 80 12                B0FD BRA throw_scan_end
throw_scan_next:
        tax                                  ; C1AB AA                   B0FF LEAX <$40,X
        clc                                  ; C1AC 18
        lda  rRX                             ; C1AD A5 01
        adc  #64                             ; C1AF 69 40
        sta  rRX                             ; C1B1 85 01
        bcc  loc_C1B7                        ; C1B3 90 02
        inc  rRX+1                           ; C1B5 E6 02
loc_C1B7:
        txa                                  ; C1B7 8A
        dec  tmp_50                          ; C1B8 CE 50 2A             B102 DEC <tmp_50
        bne  throw_scan_loop                 ; C1BB D0 9A                B104 BNE throw_scan_loop
throw_scan_end:
        rol  a                               ; C1BD 2A                   B106 RTS
        eor  #1                              ; C1BE 49 01
        ror  a                               ; C1C0 6A
        rts                                  ; C1C1 60

; ---- start a projectile for the enemy at X in a free slot at $3350; carry set on success
spawn_projectile:
        lda  boss_state                      ; C1C2 AD A1 32             B107 LDA boss_state
        cmp  #$09                            ; C1C5 C9 09                B10A CMPA #$09
        beq  throw_scan_end                  ; C1C7 F0 F4                B10C BEQ throw_scan_end
        cmp  #$0B                            ; C1C9 C9 0B                B10E CMPA #$0B
        beq  throw_scan_end                  ; C1CB F0 F0                B110 BEQ throw_scan_end
        ldy  #65                             ; C1CD A0 41                B112 LDA <<-$0F,X
        lda  (rRX),y                         ; C1CF B1 01
        cmp  #$10                            ; C1D1 C9 10                B114 CMPA #$10
        bcs  throw_scan_end                  ; C1D3 B0 E8                B116 BCC throw_scan_end
        ldy  #68                             ; C1D5 A0 44                B118 LDA <<-$0C,X
        lda  (rRX),y                         ; C1D7 B1 01
        clc                                  ; C1D9 18                   B11A ADDA #$18
        adc  #$18                            ; C1DA 69 18
        cmp  #$30                            ; C1DC C9 30                B11C CMPA #$30
        bcc  throw_scan_end                  ; C1DE 90 DD                B11E BCS throw_scan_end
        ldx  #<(spr3340_ix-80)               ; C1E0 A2 00                B120 LDU #spr3340_ix
        stx  rRU                             ; C1E2 86 05
        ldx  #>(spr3340_ix-80)               ; C1E4 A2 33
        stx  rRU+1                           ; C1E6 86 06
        ldx  #$04                            ; C1E8 A2 04                B123 LDB #$04
        stx  rB                              ; C1EA 86 00
projectile_find_slot:
        ldy  #86                             ; C1EC A0 56                B125 LDA <<6,U
        lda  (rRU),y                         ; C1EE B1 05
        bne  projectile_slot_next            ; C1F0 D0 06                B127 BNE projectile_slot_next
        ldy  #64                             ; C1F2 A0 40                B129 LDA <<-$10,U
        lda  (rRU),y                         ; C1F4 B1 05
        beq  projectile_slot_found           ; C1F6 F0 14                B12B BEQ projectile_slot_found
projectile_slot_next:
        tax                                  ; C1F8 AA                   B12D LEAU <$20,U
        clc                                  ; C1F9 18
        lda  rRU                             ; C1FA A5 05
        adc  #32                             ; C1FC 69 20
        sta  rRU                             ; C1FE 85 05
        bcc  loc_C204                        ; C200 90 02
        inc  rRU+1                           ; C202 E6 06
loc_C204:
        txa                                  ; C204 8A
        dec  rB                              ; C205 C6 00                B130 DECB
        bne  projectile_find_slot            ; C207 D0 E3                B131 BNE projectile_find_slot
        cla                                  ; C209 62                   B133 CLRA
        clc                                  ; C20A 18
        rts                                  ; C20B 60                   B134 RTS
projectile_slot_found:
        ldy  #65                             ; C20C A0 41                B135 CLR <<-$0F,U
        cla                                  ; C20E 62
        sta  (rRU),y                         ; C20F 91 05
        ldy  #84                             ; C211 A0 54                B137 CLR <<4,U
        cla                                  ; C213 62
        sta  (rRU),y                         ; C214 91 05
        ldy  #67                             ; C216 A0 43                B139 CLR <<-$0D,X
        cla                                  ; C218 62
        sta  (rRX),y                         ; C219 91 01
        ldy  #86                             ; C21B A0 56                B13B INC <<6,U
        lda  (rRU),y                         ; C21D B1 05
        inc  a                               ; C21F 1A
        sta  (rRU),y                         ; C220 91 05
        ldy  #68                             ; C222 A0 44                B13D LDA <<-$0C,X
        lda  (rRX),y                         ; C224 B1 01
        ldy  #68                             ; C226 A0 44                B13F STA <<-$0C,U
        sta  (rRU),y                         ; C228 91 05
        ldy  #70                             ; C22A A0 46                B141 LDA <<-$0A,X
        lda  (rRX),y                         ; C22C B1 01
        clc                                  ; C22E 18                   B143 ADDA #$04
        adc  #$04                            ; C22F 69 04
        ldy  #70                             ; C231 A0 46                B145 STA <<-$0A,U   ; release height
        sta  (rRU),y                         ; C233 91 05
        lda  #$10                            ; C235 A9 10                B147 LDA #$10
        ldy  #83                             ; C237 A0 53                B149 STA <<3,U
        sta  (rRU),y                         ; C239 91 05
        ldx  #<(projectile_anim_dir0-80)     ; C23B A2 4A                B14B LDY #projectile_anim_dir0
        stx  rRY                             ; C23D 86 03
        ldx  #>(projectile_anim_dir0-80)     ; C23F A2 D0
        stx  rRY+1                           ; C241 86 04
        ldy  #77                             ; C243 A0 4D                B14F LDA <<-3,X
        lda  (rRX),y                         ; C245 B1 01
        beq  projectile_anim_set             ; C247 F0 08                B151 BEQ projectile_anim_set
        ldx  #<(projectile_anim_dir1-80)     ; C249 A2 58                B153 LDY #projectile_anim_dir1
        stx  rRY                             ; C24B 86 03
        ldx  #>(projectile_anim_dir1-80)     ; C24D A2 D0
        stx  rRY+1                           ; C24F 86 04
projectile_anim_set:
        ldy  #75                             ; C251 A0 4B                B157 STY <<-6,U
        clc                                  ; C253 18
        lda  rRY                             ; C254 A5 03
        adc  #80                             ; C256 69 50
        sta  (rRU),y                         ; C258 91 05
        dey                                  ; C25A 88
        lda  rRY+1                           ; C25B A5 04
        adc  #0                              ; C25D 69 00
        sta  (rRU),y                         ; C25F 91 05
        cla                                  ; C261 62                   B15A CLRA
        ldy  #76                             ; C262 A0 4C                B15B STA <<-4,U
        sta  (rRU),y                         ; C264 91 05
        ldx  #<($0280-80)                    ; C266 A2 30                B15D LDY #$0280   ; velocity, sign by facing
        stx  rRY                             ; C268 86 03
        ldx  #>($0280-80)                    ; C26A A2 02
        stx  rRY+1                           ; C26C 86 04
        ldy  #68                             ; C26E A0 44                B161 LDB <<-$0C,X   ; end point: half a screen away from the start
        lda  (rRX),y                         ; C270 B1 01
        sta  rB                              ; C272 85 00
        lda  rB                              ; C274 A5 00                B163 ADDB #$80
        clc                                  ; C276 18
        adc  #$80                            ; C277 69 80
        sta  rB                              ; C279 85 00
        ldy  #77                             ; C27B A0 4D                B165 LDA <<-3,X
        lda  (rRX),y                         ; C27D B1 01
        ldy  #77                             ; C27F A0 4D                B167 STA <<-3,U
        sta  (rRU),y                         ; C281 91 05
        ora  #0                              ; C283 09 00
        beq  projectile_velocity_set         ; C285 F0 0F                B169 BEQ projectile_velocity_set
        lda  rB                              ; C287 A5 00                B16B SUBB #$FF
        sec                                  ; C289 38
        sbc  #$FF                            ; C28A E9 FF
        sta  rB                              ; C28C 85 00
        ldx  #<($FD80-80)                    ; C28E A2 30                B16D LDY #$FD80
        stx  rRY                             ; C290 86 03
        ldx  #>($FD80-80)                    ; C292 A2 FD
        stx  rRY+1                           ; C294 86 04
projectile_velocity_set:
        ldy  #82                             ; C296 A0 52                B171 STB <<2,U
        lda  rB                              ; C298 A5 00
        sta  (rRU),y                         ; C29A 91 05
        clc                                  ; C29C 18                   B173 TFR Y,D
        lda  rRY                             ; C29D A5 03
        adc  #80                             ; C29F 69 50
        sta  rB                              ; C2A1 85 00
        lda  rRY+1                           ; C2A3 A5 04
        adc  #0                              ; C2A5 69 00
        ldy  #78                             ; C2A7 A0 4E                B175 STD <<-2,U
        sta  (rRU),y                         ; C2A9 91 05
        iny                                  ; C2AB C8
        lda  rB                              ; C2AC A5 00
        sta  (rRU),y                         ; C2AE 91 05
        stz  rB                              ; C2B0 64 00                B177 LDD #$0000
        lda  #>($0000)                       ; C2B2 A9 00
        ldy  #80                             ; C2B4 A0 50                B17A STD ,U
        sta  (rRU),y                         ; C2B6 91 05
        iny                                  ; C2B8 C8
        lda  rB                              ; C2B9 A5 00
        sta  (rRU),y                         ; C2BB 91 05
        ldy  #119                            ; C2BD A0 77                B17C STU <$26,X
        clc                                  ; C2BF 18
        lda  rRU                             ; C2C0 A5 05
        adc  #80                             ; C2C2 69 50
        sta  (rRX),y                         ; C2C4 91 01
        dey                                  ; C2C6 88
        lda  rRU+1                           ; C2C7 A5 06
        adc  #0                              ; C2C9 69 00
        sta  (rRX),y                         ; C2CB 91 01
        ldy  #65                             ; C2CD A0 41                B17F LDA <<-$0F,X
        lda  (rRX),y                         ; C2CF B1 01
        ldy  #92                             ; C2D1 A0 5C                B181 STA <<$0C,X
        sta  (rRX),y                         ; C2D3 91 01
        lda  #$10                            ; C2D5 A9 10                B183 LDA #$10
        ldy  #65                             ; C2D7 A0 41                B185 STA <<-$0F,X
        sta  (rRX),y                         ; C2D9 91 01
        lda  #$10                            ; C2DB A9 10                B187 LDA #$10
        ldy  #90                             ; C2DD A0 5A                B189 STA <<$0A,X
        sta  (rRX),y                         ; C2DF 91 01
        ldx  #<(enemy_throw_anim_tbl-80)     ; C2E1 A2 64                B18B LDU #enemy_throw_anim_tbl
        stx  rRU                             ; C2E3 86 05
        ldx  #>(enemy_throw_anim_tbl-80)     ; C2E5 A2 D1
        stx  rRU+1                           ; C2E7 86 06
        ldy  #77                             ; C2E9 A0 4D                B18E LDB <<-3,X
        lda  (rRX),y                         ; C2EB B1 01
        sta  rB                              ; C2ED 85 00
        beq  projectile_sprite_select        ; C2EF F0 04                B190 BEQ projectile_sprite_select
        ldx  #$01                            ; C2F1 A2 01                B192 LDB #$01
        stx  rB                              ; C2F3 86 00
projectile_sprite_select:
        ldx  rRX+1                           ; C2F5 A6 02                B194 CMPX #$31B0
        cpx  #>($31B0-80)                    ; C2F7 E0 31
        bne  loc_C2FF                        ; C2F9 D0 04
        ldx  rRX                             ; C2FB A6 01
        cpx  #<($31B0-80)                    ; C2FD E0 60
loc_C2FF:
        bne  projectile_start_anim           ; C2FF D0 07                B197 BNE projectile_start_anim
        lda  rB                              ; C301 A5 00                B199 ADDB #$02
        clc                                  ; C303 18
        adc  #$02                            ; C304 69 02
        sta  rB                              ; C306 85 00
projectile_start_anim:
        jsr  start_anim_2sprite              ; C308 20 E9 FA             B19B JSR start_anim_2sprite
        eor  #$FF                            ; C30B 49 FF                B19E COMA
        sec                                  ; C30D 38
        rts                                  ; C30E 60                   B19F RTS

; ---- move the four projectiles; remove them off screen or shortly after their end point
update_projectiles:
        lda  boss_round                      ; C30F AD 98 2A             B1A0 LDA <boss_round
        cmp  #$01                            ; C312 C9 01                B1A2 CMPA #$01
        beq  update_projectiles_start        ; C314 F0 08                B1A4 BEQ update_projectiles_start
        lda  enemies_left                    ; C316 AD 87 2A             B1A6 LDA <enemies_left
        bne  update_projectiles_start        ; C319 D0 03                B1A8 BNE update_projectiles_start
        stz  spr3340_on                      ; C31B 9C 40 33             B1AA CLR spr3340_on
update_projectiles_start:
        ldx  #<(spr3340_ix-80)               ; C31E A2 00                B1AD LDX #spr3340_ix
        stx  rRX                             ; C320 86 01
        ldx  #>(spr3340_ix-80)               ; C322 A2 33
        stx  rRX+1                           ; C324 86 02
        ldx  #$04                            ; C326 A2 04                B1B0 LDB #$04
        stx  rB                              ; C328 86 00
        ldx  rB                              ; C32A A6 00                B1B2 STB <tmp_50
        stx  tmp_50                          ; C32C 8E 50 2A
update_projectile_loop:
        ldy  #64                             ; C32F A0 40                B1B4 LDA <<-$10,X
        lda  (rRX),y                         ; C331 B1 01
        bne  loc_C338                        ; C333 D0 03                B1B6 BEQ projectile_next
        jmp  projectile_next                 ; C335 4C CD C3
loc_C338:
        ldy  #89                             ; C338 A0 59                B1B8 LDA <<9,X
        lda  (rRX),y                         ; C33A B1 01
        beq  loc_C341                        ; C33C F0 03                B1BA BNE projectile_next
        jmp  projectile_next                 ; C33E 4C CD C3
loc_C341:
        ldy  #67                             ; C341 A0 43                B1BC LDA <<-$0D,X
        lda  (rRX),y                         ; C343 B1 01
        bne  projectile_check_remove         ; C345 D0 74                B1BE BNE projectile_check_remove
        ldy  #84                             ; C347 A0 54                B1C0 LDA <<4,X
        lda  (rRX),y                         ; C349 B1 01
        cmp  #$09                            ; C34B C9 09                B1C2 CMPA #$09
        beq  projectile_check_remove         ; C34D F0 6C                B1C4 BEQ projectile_check_remove
        ldy  #65                             ; C34F A0 41                B1C6 LDA <<-$0F,X
        lda  (rRX),y                         ; C351 B1 01
        beq  projectile_fly                  ; C353 F0 15                B1C8 BEQ projectile_fly
        ldy  #83                             ; C355 A0 53                B1CA LDA <<3,X
        lda  (rRX),y                         ; C357 B1 01
        cmp  #$10                            ; C359 C9 10                B1CC CMPA #$10
        beq  loc_C35F                        ; C35B F0 02                B1CE BHI projectile_remove
        bcs  projectile_remove               ; C35D B0 64
loc_C35F:
        ldy  #83                             ; C35F A0 53                B1D0 DEC <<3,X
        lda  (rRX),y                         ; C361 B1 01
        dec  a                               ; C363 3A
        sta  (rRX),y                         ; C364 91 01
        bne  projectile_next                 ; C366 D0 65                B1D2 BNE projectile_next
        bra  projectile_check_remove         ; C368 80 51                B1D4 BRA projectile_check_remove
projectile_fly:
        jsr  step_anim_1sprite               ; C36A 20 CC FC             B1D6 JSR step_anim_1sprite
        ldy  #79                             ; C36D A0 4F                B1D9 LDD <<-2,X   ; position += velocity
        lda  (rRX),y                         ; C36F B1 01
        sta  rB                              ; C371 85 00
        dey                                  ; C373 88
        lda  (rRX),y                         ; C374 B1 01
        ldy  #69                             ; C376 A0 45                B1DB ADDD <<-$0C,X
        tax                                  ; C378 AA
        clc                                  ; C379 18
        lda  rB                              ; C37A A5 00
        adc  (rRX),y                         ; C37C 71 01
        sta  rB                              ; C37E 85 00
        txa                                  ; C380 8A
        dey                                  ; C381 88
        adc  (rRX),y                         ; C382 71 01
        ldy  #68                             ; C384 A0 44                B1DD STD <<-$0C,X
        sta  (rRX),y                         ; C386 91 01
        iny                                  ; C388 C8
        tax                                  ; C389 AA
        lda  rB                              ; C38A A5 00
        sta  (rRX),y                         ; C38C 91 01
        sax                                  ; C38E 22
        clc                                  ; C38F 18                   B1DF ADDA #$0A
        adc  #$0A                            ; C390 69 0A
        cmp  #$14                            ; C392 C9 14                B1E1 CMPA #$14
        bcc  projectile_remove               ; C394 90 2D                B1E3 BCS projectile_remove   ; left the screen
        ldy  #68                             ; C396 A0 44                B1E5 LDA <<-$0C,X
        lda  (rRX),y                         ; C398 B1 01
        ldy  #82                             ; C39A A0 52                B1E7 SUBA <<2,X
        sec                                  ; C39C 38
        sbc  (rRX),y                         ; C39D F1 01
        clc                                  ; C39F 18                   B1E9 ADDA #$10
        adc  #$10                            ; C3A0 69 10
        cmp  #$20                            ; C3A2 C9 20                B1EB CMPA #$20
        bcs  projectile_check_remove         ; C3A4 B0 15                B1ED BCC projectile_check_remove
        lda  #$C0                            ; C3A6 A9 C0                B1EF LDA #$C0   ; reached the end point: state 1, vanishes after the timer at +3
        ldy  #88                             ; C3A8 A0 58                B1F1 STA <<8,X
        sta  (rRX),y                         ; C3AA 91 01
        ldy  #65                             ; C3AC A0 41                B1F3 INC <<-$0F,X
        lda  (rRX),y                         ; C3AE B1 01
        inc  a                               ; C3B0 1A
        sta  (rRX),y                         ; C3B1 91 01
        lda  #$20                            ; C3B3 A9 20                B1F5 LDA #$20
        ldy  #72                             ; C3B5 A0 48                B1F7 STA <<-8,X
        sta  (rRX),y                         ; C3B7 91 01
        bra  projectile_next                 ; C3B9 80 12                B1F9 BRA projectile_next
projectile_check_remove:
        ldy  #88                             ; C3BB A0 58                B1FB LDA <<8,X
        lda  (rRX),y                         ; C3BD B1 01
        bit  #$C0                            ; C3BF 89 C0                B1FD BITA #$C0
        beq  projectile_next                 ; C3C1 F0 0A                B1FF BEQ projectile_next
projectile_remove:
        ldy  #88                             ; C3C3 A0 58                B201 CLR <<8,X
        cla                                  ; C3C5 62
        sta  (rRX),y                         ; C3C6 91 01
        ldy  #64                             ; C3C8 A0 40                B203 CLR <<-$10,X
        cla                                  ; C3CA 62
        sta  (rRX),y                         ; C3CB 91 01
projectile_next:
        tax                                  ; C3CD AA                   B205 LEAX <$20,X
        clc                                  ; C3CE 18
        lda  rRX                             ; C3CF A5 01
        adc  #32                             ; C3D1 69 20
        sta  rRX                             ; C3D3 85 01
        bcc  loc_C3D9                        ; C3D5 90 02
        inc  rRX+1                           ; C3D7 E6 02
loc_C3D9:
        txa                                  ; C3D9 8A
        dec  tmp_50                          ; C3DA CE 50 2A             B208 DEC <tmp_50
        beq  update_projectiles_end          ; C3DD F0 03                B20A BNE update_projectile_loop
        jmp  update_projectile_loop          ; C3DF 4C 2F C3
update_projectiles_end:
        rts                                  ; C3E2 60                   B20C RTS

; ---- while the boss (slot $32A0) is in state 9 or $B with boss_substate = 3, test three
; boss flame parts (stage 3 and 5 bosses, chain and ball of the stage 4 boss) ($32E0, $3300, $3340) against the player
check_player_hit_special:
        ldx  #<(spr32E0_ix-80)               ; C3E3 A2 A0                B20D LDX #spr32E0_ix
        stx  rRX                             ; C3E5 86 01
        ldx  #>(spr32E0_ix-80)               ; C3E7 A2 32
        stx  rRX+1                           ; C3E9 86 02
        ldy  #1                              ; C3EB A0 01                B210 LDA <-$4F,X
        lda  (rRX),y                         ; C3ED B1 01
        cmp  #$09                            ; C3EF C9 09                B213 CMPA #$09
        beq  hit_special_check_phase         ; C3F1 F0 07                B215 BEQ hit_special_check_phase
        cmp  #$0B                            ; C3F3 C9 0B                B217 CMPA #$0B
        beq  hit_special_check_phase         ; C3F5 F0 03                B219 BNE hit_special_end
        jmp  hit_special_end                 ; C3F7 4C 89 C4
hit_special_check_phase:
        ldy  #3                              ; C3FA A0 03                B21B LDA <-$4D,X
        lda  (rRX),y                         ; C3FC B1 01
        cmp  #$03                            ; C3FE C9 03                B21E CMPA #$03
        beq  loc_C405                        ; C400 F0 03                B220 BNE hit_special_end
        jmp  hit_special_end                 ; C402 4C 89 C4
loc_C405:
        ldx  #$04                            ; C405 A2 04                B222 LDB #$04
        stx  rB                              ; C407 86 00
        ldx  rB                              ; C409 A6 00                B224 STB <tmp_50
        stx  tmp_50                          ; C40B 8E 50 2A
hit_special_loop:
        ldy  #64                             ; C40E A0 40                B226 LDA <<-$10,X
        lda  (rRX),y                         ; C410 B1 01
        beq  hit_special_next                ; C412 F0 4C                B228 BEQ hit_special_next
        ldy  #68                             ; C414 A0 44                B22A LDA <<-$0C,X
        lda  (rRX),y                         ; C416 B1 01
        sec                                  ; C418 38                   B22C SUBA pl_x
        sbc  pl_x                            ; C419 ED 04 31
        clc                                  ; C41C 18                   B22F ADDA #$0C
        adc  #$0C                            ; C41D 69 0C
        cmp  #$18                            ; C41F C9 18                B231 CMPA #$18
        beq  loc_C425                        ; C421 F0 02                B233 BHI hit_special_next
        bcs  hit_special_next                ; C423 B0 3B
loc_C425:
        ldy  #70                             ; C425 A0 46                B235 LDA <<-$0A,X
        lda  (rRX),y                         ; C427 B1 01
        sec                                  ; C429 38                   B237 SUBA pl_y
        sbc  pl_y                            ; C42A ED 06 31
        clc                                  ; C42D 18                   B23A ADDA #$05
        adc  #$05                            ; C42E 69 05
        cmp  #$19                            ; C430 C9 19                B23C CMPA #$19
        beq  loc_C436                        ; C432 F0 02                B23E BHI hit_special_next
        bcs  hit_special_next                ; C434 B0 2A
loc_C436:
        stz  pl_hit_by_shot                  ; C436 9C 5D 31             B240 CLR pl_hit_by_shot
        stz  pl_hit_event                    ; C439 9C 32 31             B243 CLR pl_hit_event
        stz  pl_knock_left                   ; C43C 9C 11 31             B246 CLR pl_knock_left
        lda  pl_x                            ; C43F AD 04 31             B249 LDA pl_x
        cmp  boss_x                          ; C442 CD 64 32             B24C CMPA boss_x
        bcs  hit_special_apply               ; C445 B0 03                B24F BCC hit_special_apply
        inc  pl_knock_left                   ; C447 EE 11 31             B251 INC pl_knock_left
hit_special_apply:
        ldx  contact_lock                    ; C44A AE 32 30             B254 TST contact_lock
        bne  hit_special_end                 ; C44D D0 3A                B257 BNE hit_special_end
        stz  pl_action                       ; C44F 9C 1A 31             B259 CLR pl_action
        inc  contact_lock                    ; C452 EE 32 30             B25C INC contact_lock
        inc  pl_hit_event                    ; C455 EE 32 31             B25F INC pl_hit_event
        inc  pl_hit_by_shot                  ; C458 EE 5D 31             B262 INC pl_hit_by_shot
        jsr  player_take_hit                 ; C45B 20 E8 A0             B265 JSR player_take_hit
        bra  hit_special_end                 ; C45E 80 29                B268 BRA hit_special_end
hit_special_next:
        lda  tmp_50                          ; C460 AD 50 2A             B26A LDA <tmp_50
        cmp  #$03                            ; C463 C9 03                B26C CMPA #$03
        bne  hit_special_step                ; C465 D0 10                B26E BNE hit_special_step
        dec  tmp_50                          ; C467 CE 50 2A             B270 DEC <tmp_50
        tax                                  ; C46A AA                   B272 LEAX <$20,X
        clc                                  ; C46B 18
        lda  rRX                             ; C46C A5 01
        adc  #32                             ; C46E 69 20
        sta  rRX                             ; C470 85 01
        bcc  loc_C476                        ; C472 90 02
        inc  rRX+1                           ; C474 E6 02
loc_C476:
        txa                                  ; C476 8A
hit_special_step:
        tax                                  ; C477 AA                   B275 LEAX <$20,X
        clc                                  ; C478 18
        lda  rRX                             ; C479 A5 01
        adc  #32                             ; C47B 69 20
        sta  rRX                             ; C47D 85 01
        bcc  loc_C483                        ; C47F 90 02
        inc  rRX+1                           ; C481 E6 02
loc_C483:
        txa                                  ; C483 8A
        dec  tmp_50                          ; C484 CE 50 2A             B278 DEC <tmp_50
        bne  hit_special_loop                ; C487 D0 85                B27A BNE hit_special_loop
hit_special_end:
        rts                                  ; C489 60                   B27C RTS

; ---- every 256 frames from the second loop on: start a flying bird (type 8) at a fixed position in
; the slot at $3320 and, if possible, the rock it carries (type 9) just below it in the first projectile slot
spawn_periodic_hazard:
        lda  loop_count                      ; C48A AD 7A 2A             B27D LDA <loop_count
        bne  loc_C492                        ; C48D D0 03                B27F BEQ update_projectiles_end
        jmp  update_projectiles_end          ; C48F 4C E2 C3
loc_C492:
        lda  frame_count_lo                  ; C492 AD 20 2A             B281 LDA <frame_count_lo
        and  #$FF                            ; C495 29 FF                B283 ANDA #$FF
        beq  loc_C49C                        ; C497 F0 03                B285 BNE update_projectiles_end
        jmp  update_projectiles_end          ; C499 4C E2 C3
loc_C49C:
        ldx  #<(hazard_ix-80)                ; C49C A2 E0                B287 LDX #hazard_ix
        stx  rRX                             ; C49E 86 01
        ldx  #>(hazard_ix-80)                ; C4A0 A2 32
        stx  rRX+1                           ; C4A2 86 02
        ldy  #64                             ; C4A4 A0 40                B28A LDA <<-$10,X
        lda  (rRX),y                         ; C4A6 B1 01
        beq  loc_C4AD                        ; C4A8 F0 03                B28C LBNE update_projectiles_end
        jmp  update_projectiles_end          ; C4AA 4C E2 C3
loc_C4AD:
        ldy  #64                             ; C4AD A0 40                B290 INC <<-$10,X
        lda  (rRX),y                         ; C4AF B1 01
        inc  a                               ; C4B1 1A
        sta  (rRX),y                         ; C4B2 91 01
        ldy  #65                             ; C4B4 A0 41                B292 CLR <<-$0F,X
        cla                                  ; C4B6 62
        sta  (rRX),y                         ; C4B7 91 01
        lda  #$08                            ; C4B9 A9 08                B294 LDA #$08
        ldy  #84                             ; C4BB A0 54                B296 STA <<4,X
        sta  (rRX),y                         ; C4BD 91 01
        stz  rB                              ; C4BF 64 00                B298 LDD #$0000
        lda  #>($0000)                       ; C4C1 A9 00
        ldy  #82                             ; C4C3 A0 52                B29B STD <<2,X
        sta  (rRX),y                         ; C4C5 91 01
        iny                                  ; C4C7 C8
        tax                                  ; C4C8 AA
        lda  rB                              ; C4C9 A5 00
        sta  (rRX),y                         ; C4CB 91 01
        sax                                  ; C4CD 22
        ldy  #87                             ; C4CE A0 57                B29D STA <<7,X
        sta  (rRX),y                         ; C4D0 91 01
        stz  rB                              ; C4D2 64 00                B29F LDD #$E000
        lda  #>($E000)                       ; C4D4 A9 E0
        ldy  #94                             ; C4D6 A0 5E                B2A2 STD <<$0E,X
        sta  (rRX),y                         ; C4D8 91 01
        iny                                  ; C4DA C8
        tax                                  ; C4DB AA
        lda  rB                              ; C4DC A5 00
        sta  (rRX),y                         ; C4DE 91 01
        sax                                  ; C4E0 22
        ldy  #70                             ; C4E1 A0 46                B2A4 STD <<-$0A,X
        sta  (rRX),y                         ; C4E3 91 01
        iny                                  ; C4E5 C8
        lda  rB                              ; C4E6 A5 00
        sta  (rRX),y                         ; C4E8 91 01
        stz  rB                              ; C4EA 64 00                B2A6 LDD #$1000
        lda  #>($1000)                       ; C4EC A9 10
        ldy  #68                             ; C4EE A0 44                B2A9 STD <<-$0C,X
        sta  (rRX),y                         ; C4F0 91 01
        iny                                  ; C4F2 C8
        lda  rB                              ; C4F3 A5 00
        sta  (rRX),y                         ; C4F5 91 01
        lda  #$10                            ; C4F7 A9 10                B2AB LDA #$10
        ldy  #93                             ; C4F9 A0 5D                B2AD STA <<$0D,X
        sta  (rRX),y                         ; C4FB 91 01
        ldx  #<($0180)                       ; C4FD A2 80                B2AF LDD #$0180
        stx  rB                              ; C4FF 86 00
        lda  #>($0180)                       ; C501 A9 01
        ldy  #85                             ; C503 A0 55                B2B2 STD <<5,X
        sta  (rRX),y                         ; C505 91 01
        iny                                  ; C507 C8
        lda  rB                              ; C508 A5 00
        sta  (rRX),y                         ; C50A 91 01
        stz  rB                              ; C50C 64 00                B2B4 LDD #$0100
        lda  #>($0100)                       ; C50E A9 01
        ldy  #78                             ; C510 A0 4E                B2B7 STD <<-2,X
        sta  (rRX),y                         ; C512 91 01
        iny                                  ; C514 C8
        lda  rB                              ; C515 A5 00
        sta  (rRX),y                         ; C517 91 01
        jsr  set_anim_from_state             ; C519 20 A7 FA             B2B9 JSR set_anim_from_state
        lda  boss_state                      ; C51C AD A1 32             B2BC LDA boss_state
        cmp  #$09                            ; C51F C9 09                B2BF CMPA #$09
        bne  loc_C526                        ; C521 D0 03                B2C1 BEQ hit_special_end
        jmp  hit_special_end                 ; C523 4C 89 C4
loc_C526:
        ldy  #96                             ; C526 A0 60                B2C3 LDA <$10,X
        lda  (rRX),y                         ; C528 B1 01
        beq  loc_C52F                        ; C52A F0 03                B2C6 BNE hit_special_end
        jmp  hit_special_end                 ; C52C 4C 89 C4
loc_C52F:
        ldy  #118                            ; C52F A0 76                B2C8 LDA <$26,X
        lda  (rRX),y                         ; C531 B1 01
        beq  loc_C538                        ; C533 F0 03                B2CB BNE hit_special_end
        jmp  hit_special_end                 ; C535 4C 89 C4
loc_C538:
        ldy  #65                             ; C538 A0 41                B2CD INC <<-$0F,X
        lda  (rRX),y                         ; C53A B1 01
        inc  a                               ; C53C 1A
        sta  (rRX),y                         ; C53D 91 01
        tax                                  ; C53F AA                   B2CF LEAX <$20,X
        clc                                  ; C540 18
        lda  rRX                             ; C541 A5 01
        adc  #32                             ; C543 69 20
        sta  rRX                             ; C545 85 01
        bcc  loc_C54B                        ; C547 90 02
        inc  rRX+1                           ; C549 E6 02
loc_C54B:
        txa                                  ; C54B 8A
        ldy  #65                             ; C54C A0 41                B2D2 CLR <<-$0F,X
        cla                                  ; C54E 62
        sta  (rRX),y                         ; C54F 91 01
        ldy  #64                             ; C551 A0 40                B2D4 INC <<-$10,X
        lda  (rRX),y                         ; C553 B1 01
        inc  a                               ; C555 1A
        sta  (rRX),y                         ; C556 91 01
        lda  #$09                            ; C558 A9 09                B2D6 LDA #$09
        ldy  #84                             ; C55A A0 54                B2D8 STA <<4,X
        sta  (rRX),y                         ; C55C 91 01
        ldy  #36                             ; C55E A0 24                B2DA LDA <-$2C,X
        lda  (rRX),y                         ; C560 B1 01
        ldy  #68                             ; C562 A0 44                B2DD STA <<-$0C,X
        sta  (rRX),y                         ; C564 91 01
        ldy  #38                             ; C566 A0 26                B2DF LDA <-$2A,X
        lda  (rRX),y                         ; C568 B1 01
        sec                                  ; C56A 38                   B2E2 SUBA #$0C
        sbc  #$0C                            ; C56B E9 0C
        ldy  #70                             ; C56D A0 46                B2E4 STA <<-$0A,X
        sta  (rRX),y                         ; C56F 91 01
        stz  rB                              ; C571 64 00                B2E6 LDD #$FD00
        lda  #>($FD00)                       ; C573 A9 FD
        ldy  #80                             ; C575 A0 50                B2E9 STD ,X
        sta  (rRX),y                         ; C577 91 01
        iny                                  ; C579 C8
        lda  rB                              ; C57A A5 00
        sta  (rRX),y                         ; C57C 91 01
        jmp  set_anim_from_state             ; C57E 4C A7 FA             B2EB JMP set_anim_from_state

; ---- if every active enemy slot has +2 set, clear it on the first active one
ensure_one_enemy_flag_clear:
        ldx  #<(enemy_ix-80)                 ; C581 A2 60                B2EE LDX #enemy_ix
        stx  rRX                             ; C583 86 01
        ldx  #>(enemy_ix-80)                 ; C585 A2 31
        stx  rRX+1                           ; C587 86 02
        ldx  #$03                            ; C589 A2 03                B2F1 LDB #$03
        stx  rB                              ; C58B 86 00
        lda  boss_round                      ; C58D AD 98 2A             B2F3 LDA <boss_round
        cmp  #$01                            ; C590 C9 01                B2F5 CMPA #$01
        beq  enemy_flag_scan                 ; C592 F0 04                B2F7 BEQ enemy_flag_scan
enemy_flag_scan_start:
        ldx  #$05                            ; C594 A2 05                B2F9 LDB #$05
        stx  rB                              ; C596 86 00
enemy_flag_scan:
        ldy  #64                             ; C598 A0 40                B2FB LDA <<-$10,X
        lda  (rRX),y                         ; C59A B1 01
        beq  enemy_flag_scan_next            ; C59C F0 06                B2FD BEQ enemy_flag_scan_next
        ldy  #82                             ; C59E A0 52                B2FF LDA <<2,X
        lda  (rRX),y                         ; C5A0 B1 01
        beq  enemy_flag_end                  ; C5A2 F0 3B                B301 BEQ enemy_flag_end
enemy_flag_scan_next:
        tax                                  ; C5A4 AA                   B303 LEAX <$40,X
        clc                                  ; C5A5 18
        lda  rRX                             ; C5A6 A5 01
        adc  #64                             ; C5A8 69 40
        sta  rRX                             ; C5AA 85 01
        bcc  loc_C5B0                        ; C5AC 90 02
        inc  rRX+1                           ; C5AE E6 02
loc_C5B0:
        txa                                  ; C5B0 8A
        dec  rB                              ; C5B1 C6 00                B306 DECB
        bne  enemy_flag_scan                 ; C5B3 D0 E3                B307 BNE enemy_flag_scan
enemy_flag_clear_one:
        ldx  #<(enemy_ix-80)                 ; C5B5 A2 60                B309 LDX #enemy_ix
        stx  rRX                             ; C5B7 86 01
        ldx  #>(enemy_ix-80)                 ; C5B9 A2 31
        stx  rRX+1                           ; C5BB 86 02
        ldx  #$05                            ; C5BD A2 05                B30C LDB #$05
        stx  rB                              ; C5BF 86 00
enemy_flag_find_active:
        ldy  #64                             ; C5C1 A0 40                B30E LDA <<-$10,X
        lda  (rRX),y                         ; C5C3 B1 01
        beq  enemy_flag_find_next            ; C5C5 F0 07                B310 BEQ enemy_flag_find_next
        ldy  #82                             ; C5C7 A0 52                B312 CLR <<2,X
        cla                                  ; C5C9 62
        sta  (rRX),y                         ; C5CA 91 01
        bra  enemy_flag_end                  ; C5CC 80 11                B314 BRA enemy_flag_end
enemy_flag_find_next:
        tax                                  ; C5CE AA                   B316 LEAX <$40,X
        clc                                  ; C5CF 18
        lda  rRX                             ; C5D0 A5 01
        adc  #64                             ; C5D2 69 40
        sta  rRX                             ; C5D4 85 01
        bcc  loc_C5DA                        ; C5D6 90 02
        inc  rRX+1                           ; C5D8 E6 02
loc_C5DA:
        txa                                  ; C5DA 8A
        dec  rB                              ; C5DB C6 00                B319 DECB
        bne  enemy_flag_find_active          ; C5DD D0 E2                B31A BNE enemy_flag_find_active
enemy_flag_end:
        rts                                  ; C5DF 60                   B31C RTS

; ---- no enemy active for $F0 frames while enemies_left != 0: spawn_pending = enemies_left, boss_round = 0
; (with enemies_left = 0: boss_round is cleared at once)
check_all_enemies_gone:
        ldx  #<(enemy_ix-80)                 ; C5E0 A2 60                B31D LDX #enemy_ix
        stx  rRX                             ; C5E2 86 01
        ldx  #>(enemy_ix-80)                 ; C5E4 A2 31
        stx  rRX+1                           ; C5E6 86 02
        ldx  #$05                            ; C5E8 A2 05                B320 LDB #$05
        stx  rB                              ; C5EA 86 00
enemies_gone_scan:
        ldy  #64                             ; C5EC A0 40                B322 LDA <<-$10,X
        lda  (rRX),y                         ; C5EE B1 01
        bne  enemies_gone_reset_timer        ; C5F0 D0 2E                B324 BNE enemies_gone_reset_timer
        tax                                  ; C5F2 AA                   B326 LEAX <$40,X
        clc                                  ; C5F3 18
        lda  rRX                             ; C5F4 A5 01
        adc  #64                             ; C5F6 69 40
        sta  rRX                             ; C5F8 85 01
        bcc  loc_C5FE                        ; C5FA 90 02
        inc  rRX+1                           ; C5FC E6 02
loc_C5FE:
        txa                                  ; C5FE 8A
        dec  rB                              ; C5FF C6 00                B329 DECB
        bne  enemies_gone_scan               ; C601 D0 E9                B32A BNE enemies_gone_scan
        lda  enemies_left                    ; C603 AD 87 2A             B32C LDA <enemies_left
        beq  enemies_gone_no_event           ; C606 F0 15                B32E BEQ enemies_gone_no_event
        lda  spawn_pending                   ; C608 AD 66 30             B330 LDA spawn_pending
        bne  enemies_gone_reset_timer        ; C60B D0 13                B333 BNE enemies_gone_reset_timer
        inc  idle_spawn_timer                ; C60D EE 98 31             B335 INC idle_spawn_timer
        lda  idle_spawn_timer                ; C610 AD 98 31             B338 LDA idle_spawn_timer
        cmp  #$F0                            ; C613 C9 F0                B33B CMPA #$F0
        bcc  enemies_gone_end                ; C615 90 0C                B33D BCS enemies_gone_end
        lda  enemies_left                    ; C617 AD 87 2A             B33F LDA <enemies_left
        sta  spawn_pending                   ; C61A 8D 66 30             B341 STA spawn_pending
enemies_gone_no_event:
        stz  boss_round                      ; C61D 9C 98 2A             B344 CLR <boss_round
enemies_gone_reset_timer:
        stz  idle_spawn_timer                ; C620 9C 98 31             B346 CLR idle_spawn_timer
enemies_gone_end:
        rts                                  ; C623 60                   B349 RTS

; ---- round time limit: count stage_timer down once per frame
update_time_limit:
        ldx  stage_timer+1                   ; C624 AE 86 2A             B34A LDD <stage_timer
        stx  rB                              ; C627 86 00
        lda  stage_timer                     ; C629 AD 85 2A
        tax                                  ; C62C AA                   B34C SUBD #$0001
        sec                                  ; C62D 38
        lda  rB                              ; C62E A5 00
        sbc  #<($0001)                       ; C630 E9 01
        sta  rB                              ; C632 85 00
        txa                                  ; C634 8A
        sbc  #>($0001)                       ; C635 E9 00
        sta  stage_timer                     ; C637 8D 85 2A             B34F STD <stage_timer
        ldx  rB                              ; C63A A6 00
        stx  stage_timer+1                   ; C63C 8E 86 2A
        cmp  #>($0280)                       ; C63F C9 02                B351 CMPD #$0280   ; near the end: hurry_active
        bne  loc_C647                        ; C641 D0 04
        ldx  rB                              ; C643 A6 00
        cpx  #<($0280)                       ; C645 E0 80
loc_C647:
        bne  time_limit_check_zero           ; C647 D0 06                B355 BNE time_limit_check_zero
        lda  #$01                            ; C649 A9 01                B357 LDA #$01
        sta  hurry_active                    ; C64B 8D 68 30             B359 STA hurry_active
        rts                                  ; C64E 60                   B35C RTS
time_limit_check_zero:
        ldx  stage_timer+1                   ; C64F AE 86 2A             B35D LDD <stage_timer
        stx  rB                              ; C652 86 00
        lda  stage_timer                     ; C654 AD 85 2A
        tax                                  ; C657 AA
        ora  rB                              ; C658 05 00
        sax                                  ; C65A 22
        bne  time_limit_end                  ; C65B D0 13                B35F BNE time_limit_end
        lda  round_end_flag                  ; C65D AD C2 2A             B361 LDA <round_end_flag
        bne  time_limit_end                  ; C660 D0 0E                B363 BNE time_limit_end
        lda  #$02                            ; C662 A9 02                B365 LDA #$02   ; reached zero: round_end_flag = 2 (time over)
        sta  round_end_flag                  ; C664 8D C2 2A             B367 STA <round_end_flag
        stz  pl_action                       ; C667 9C 1A 31             B369 CLR pl_action
        stz  item_on                         ; C66A 9C 60 31             B36C CLR item_on
        stz  shot2_on                        ; C66D 9C 80 31             B36F CLR shot2_on
time_limit_end:
        rts                                  ; C670 60                   B372 RTS

; ---- only while boss_round = 1: the enemy in slot $3260 throws into projectile slot $33B0
special_enemy_try_throw:
        lda  boss_round                      ; C671 AD 98 2A             B373 LDA <boss_round
        cmp  #$01                            ; C674 C9 01                B375 CMPA #$01
        bne  special_throw_end               ; C676 D0 76                B377 BNE special_throw_end
        lda  stage_in_loop                   ; C678 AD 79 2A             B379 LDA <stage_in_loop
        cmp  #$02                            ; C67B C9 02                B37B CMPA #$02
        beq  special_throw_end               ; C67D F0 6F                B37D BEQ special_throw_end
        cmp  #$03                            ; C67F C9 03                B37F CMPA #$03
        beq  special_throw_end               ; C681 F0 6B                B381 BEQ special_throw_end
        lda  difficulty                      ; C683 AD 7C 2A             B383 LDA <difficulty
        cmp  #$04                            ; C686 C9 04                B385 CMPA #$04
        bcc  special_throw_end               ; C688 90 64                B387 BLS special_throw_end
        beq  special_throw_end               ; C68A F0 62
        cmp  #$20                            ; C68C C9 20                B389 CMPA #$20
        bcc  special_throw_rate_limit        ; C68E 90 02                B38B BCS special_throw_rate_limit
        lda  #$1F                            ; C690 A9 1F                B38D LDA #$1F
special_throw_rate_limit:
        ldx  #<(attack_rate_mask_tbl-80)     ; C692 A2 D0                B38F LDU #attack_rate_mask_tbl
        stx  rRU                             ; C694 86 05
        ldx  #>(attack_rate_mask_tbl-80)     ; C696 A2 D6
        stx  rRU+1                           ; C698 86 06
        tax                                  ; C69A AA                   B392 LDA A,U
        clc                                  ; C69B 18
        adc  #80                             ; C69C 69 50
        tay                                  ; C69E A8
        txa                                  ; C69F 8A
        lda  (rRU),y                         ; C6A0 B1 05
        sta  tmp_50                          ; C6A2 8D 50 2A             B394 STA <tmp_50
        lda  frame_count_lo                  ; C6A5 AD 20 2A             B396 LDA <frame_count_lo
        and  tmp_50                          ; C6A8 2D 50 2A             B398 ANDA <tmp_50
        bne  special_throw_end               ; C6AB D0 41                B39A BNE special_throw_end
        ldx  #<(boss_body_ix-80)             ; C6AD A2 20                B39C LDX #boss_body_ix
        stx  rRX                             ; C6AF 86 01
        ldx  #>(boss_body_ix-80)             ; C6B1 A2 32
        stx  rRX+1                           ; C6B3 86 02
        ldy  #64                             ; C6B5 A0 40                B39F LDA <<-$10,X
        lda  (rRX),y                         ; C6B7 B1 01
        beq  special_throw_end               ; C6B9 F0 33                B3A1 BEQ special_throw_end
        ldy  #70                             ; C6BB A0 46                B3A3 LDA <<-$0A,X
        lda  (rRX),y                         ; C6BD B1 01
        cmp  pl_floor_y                      ; C6BF CD 1B 31             B3A5 CMPA pl_floor_y
        bne  special_throw_end               ; C6C2 D0 2A                B3A8 BNE special_throw_end
        ldy  #77                             ; C6C4 A0 4D                B3AA LDB <<-3,X
        lda  (rRX),y                         ; C6C6 B1 01
        sta  rB                              ; C6C8 85 00
        ldy  #68                             ; C6CA A0 44                B3AC LDA <<-$0C,X
        lda  (rRX),y                         ; C6CC B1 01
        sec                                  ; C6CE 38                   B3AE SUBA pl_x
        sbc  pl_x                            ; C6CF ED 04 31
        bcs  special_throw_check_right       ; C6D2 B0 08                B3B1 BCC special_throw_check_right
        ldx  rB                              ; C6D4 A6 00                B3B3 CMPB #$00
        cpx  #$00                            ; C6D6 E0 00
        bne  special_throw_end               ; C6D8 D0 14                B3B5 BNE special_throw_end
        bra  special_throw_check_distance    ; C6DA 80 06                B3B7 BRA special_throw_check_distance
special_throw_check_right:
        ldx  rB                              ; C6DC A6 00                B3B9 CMPB #$02
        cpx  #$02                            ; C6DE E0 02
        bne  special_throw_end               ; C6E0 D0 0C                B3BB BNE special_throw_end
special_throw_check_distance:
        clc                                  ; C6E2 18                   B3BD ADDA #$50
        adc  #$50                            ; C6E3 69 50
        cmp  #$A0                            ; C6E5 C9 A0                B3BF CMPA #$A0
        bcc  special_throw_end               ; C6E7 90 05                B3C1 BLS special_throw_end
        beq  special_throw_end               ; C6E9 F0 03
        jsr  spawn_special_projectile        ; C6EB 20 EF C6             B3C3 JSR spawn_special_projectile
special_throw_end:
        rts                                  ; C6EE 60                   B3C6 RTS

; ---- like spawn_projectile, fixed slot; types 10 and up also change the thrower's animation
spawn_special_projectile:
        ldx  #<(boss_body_ix-80)             ; C6EF A2 20                B3C7 LDX #boss_body_ix
        stx  rRX                             ; C6F1 86 01
        ldx  #>(boss_body_ix-80)             ; C6F3 A2 32
        stx  rRX+1                           ; C6F5 86 02
        ldy  #65                             ; C6F7 A0 41                B3CA LDA <<-$0F,X
        lda  (rRX),y                         ; C6F9 B1 01
        cmp  #$10                            ; C6FB C9 10                B3CC CMPA #$10
        bcs  special_throw_end               ; C6FD B0 EF                B3CE BCC special_throw_end
        ldy  #68                             ; C6FF A0 44                B3D0 LDA <<-$0C,X
        lda  (rRX),y                         ; C701 B1 01
        clc                                  ; C703 18                   B3D2 ADDA #$08
        adc  #$08                            ; C704 69 08
        clc                                  ; C706 18                   B3D4 ADDA #$18
        adc  #$18                            ; C707 69 18
        cmp  #$30                            ; C709 C9 30                B3D6 CMPA #$30
        bcc  special_throw_end               ; C70B 90 E1                B3D8 BCS special_throw_end
        ldx  #<(spr33A0_ix-80)               ; C70D A2 60                B3DA LDU #spr33A0_ix
        stx  rRU                             ; C70F 86 05
        ldx  #>(spr33A0_ix-80)               ; C711 A2 33
        stx  rRU+1                           ; C713 86 06
        ldy  #86                             ; C715 A0 56                B3DD LDA <<6,U
        lda  (rRU),y                         ; C717 B1 05
        bne  special_throw_end               ; C719 D0 D3                B3DF BNE special_throw_end
        ldy  #64                             ; C71B A0 40                B3E1 LDA <<-$10,U
        lda  (rRU),y                         ; C71D B1 05
        bne  special_throw_end               ; C71F D0 CD                B3E3 BNE special_throw_end
        ldy  #65                             ; C721 A0 41                B3E5 CLR <<-$0F,U
        cla                                  ; C723 62
        sta  (rRU),y                         ; C724 91 05
        ldy  #84                             ; C726 A0 54                B3E7 CLR <<4,U
        cla                                  ; C728 62
        sta  (rRU),y                         ; C729 91 05
        ldy  #67                             ; C72B A0 43                B3E9 CLR <<-$0D,X
        cla                                  ; C72D 62
        sta  (rRX),y                         ; C72E 91 01
        ldy  #86                             ; C730 A0 56                B3EB INC <<6,U
        lda  (rRU),y                         ; C732 B1 05
        inc  a                               ; C734 1A
        sta  (rRU),y                         ; C735 91 05
        ldy  #68                             ; C737 A0 44                B3ED LDA <<-$0C,X
        lda  (rRX),y                         ; C739 B1 01
        clc                                  ; C73B 18                   B3EF ADDA #$08
        adc  #$08                            ; C73C 69 08
        ldy  #68                             ; C73E A0 44                B3F1 STA <<-$0C,U
        sta  (rRU),y                         ; C740 91 05
        ldy  #70                             ; C742 A0 46                B3F3 LDA <<-$0A,X
        lda  (rRX),y                         ; C744 B1 01
        clc                                  ; C746 18                   B3F5 ADDA #$04
        adc  #$04                            ; C747 69 04
        ldy  #70                             ; C749 A0 46                B3F7 STA <<-$0A,U
        sta  (rRU),y                         ; C74B 91 05
        lda  #$10                            ; C74D A9 10                B3F9 LDA #$10
        ldy  #83                             ; C74F A0 53                B3FB STA <<3,U
        sta  (rRU),y                         ; C751 91 05
        ldx  #<(special_projectile_anim_dir0-80) ; C753 A2 66                B3FD LDY #special_projectile_anim_dir0
        stx  rRY                             ; C755 86 03
        ldx  #>(special_projectile_anim_dir0-80) ; C757 A2 D0
        stx  rRY+1                           ; C759 86 04
        ldy  #77                             ; C75B A0 4D                B401 LDA <<-3,X
        lda  (rRX),y                         ; C75D B1 01
        beq  special_anim_set                ; C75F F0 08                B403 BEQ special_anim_set
        ldx  #<(special_projectile_anim_dir1-80) ; C761 A2 74                B405 LDY #special_projectile_anim_dir1
        stx  rRY                             ; C763 86 03
        ldx  #>(special_projectile_anim_dir1-80) ; C765 A2 D0
        stx  rRY+1                           ; C767 86 04
special_anim_set:
        ldy  #75                             ; C769 A0 4B                B409 STY <<-6,U
        clc                                  ; C76B 18
        lda  rRY                             ; C76C A5 03
        adc  #80                             ; C76E 69 50
        sta  (rRU),y                         ; C770 91 05
        dey                                  ; C772 88
        lda  rRY+1                           ; C773 A5 04
        adc  #0                              ; C775 69 00
        sta  (rRU),y                         ; C777 91 05
        cla                                  ; C779 62                   B40C CLRA
        ldy  #76                             ; C77A A0 4C                B40D STA <<-4,U
        sta  (rRU),y                         ; C77C 91 05
        ldx  #<($0280-80)                    ; C77E A2 30                B40F LDY #$0280
        stx  rRY                             ; C780 86 03
        ldx  #>($0280-80)                    ; C782 A2 02
        stx  rRY+1                           ; C784 86 04
        ldy  #68                             ; C786 A0 44                B413 LDB <<-$0C,X
        lda  (rRX),y                         ; C788 B1 01
        sta  rB                              ; C78A 85 00
        lda  rB                              ; C78C A5 00                B415 ADDB #$80
        clc                                  ; C78E 18
        adc  #$80                            ; C78F 69 80
        sta  rB                              ; C791 85 00
        ldy  #77                             ; C793 A0 4D                B417 LDA <<-3,X
        lda  (rRX),y                         ; C795 B1 01
        ldy  #77                             ; C797 A0 4D                B419 STA <<-3,U
        sta  (rRU),y                         ; C799 91 05
        ora  #0                              ; C79B 09 00
        beq  special_velocity_set            ; C79D F0 08                B41B BEQ special_velocity_set
        ldx  #<($FD80-80)                    ; C79F A2 30                B41D LDY #$FD80
        stx  rRY                             ; C7A1 86 03
        ldx  #>($FD80-80)                    ; C7A3 A2 FD
        stx  rRY+1                           ; C7A5 86 04
special_velocity_set:
        ldy  #82                             ; C7A7 A0 52                B421 STB <<2,U
        lda  rB                              ; C7A9 A5 00
        sta  (rRU),y                         ; C7AB 91 05
        clc                                  ; C7AD 18                   B423 TFR Y,D
        lda  rRY                             ; C7AE A5 03
        adc  #80                             ; C7B0 69 50
        sta  rB                              ; C7B2 85 00
        lda  rRY+1                           ; C7B4 A5 04
        adc  #0                              ; C7B6 69 00
        ldy  #78                             ; C7B8 A0 4E                B425 STD <<-2,U
        sta  (rRU),y                         ; C7BA 91 05
        iny                                  ; C7BC C8
        lda  rB                              ; C7BD A5 00
        sta  (rRU),y                         ; C7BF 91 05
        stz  rB                              ; C7C1 64 00                B427 LDD #$0000
        lda  #>($0000)                       ; C7C3 A9 00
        ldy  #80                             ; C7C5 A0 50                B42A STD ,U
        sta  (rRU),y                         ; C7C7 91 05
        iny                                  ; C7C9 C8
        lda  rB                              ; C7CA A5 00
        sta  (rRU),y                         ; C7CC 91 05
        ldy  #119                            ; C7CE A0 77                B42C STU <$26,X
        clc                                  ; C7D0 18
        lda  rRU                             ; C7D1 A5 05
        adc  #80                             ; C7D3 69 50
        sta  (rRX),y                         ; C7D5 91 01
        dey                                  ; C7D7 88
        lda  rRU+1                           ; C7D8 A5 06
        adc  #0                              ; C7DA 69 00
        sta  (rRX),y                         ; C7DC 91 01
        ldy  #65                             ; C7DE A0 41                B42F LDA <<-$0F,X
        lda  (rRX),y                         ; C7E0 B1 01
        ldy  #92                             ; C7E2 A0 5C                B431 STA <<$0C,X
        sta  (rRX),y                         ; C7E4 91 01
        lda  #$10                            ; C7E6 A9 10                B433 LDA #$10
        ldy  #65                             ; C7E8 A0 41                B435 STA <<-$0F,X
        sta  (rRX),y                         ; C7EA 91 01
        lda  #$20                            ; C7EC A9 20                B437 LDA #$20
        ldy  #90                             ; C7EE A0 5A                B439 STA <<$0A,X
        sta  (rRX),y                         ; C7F0 91 01
        ldx  #<(boss_throw_anim_ptr_tbl-80)  ; C7F2 A2 08                B43B LDU #boss_throw_anim_ptr_tbl
        stx  rRU                             ; C7F4 86 05
        ldx  #>(boss_throw_anim_ptr_tbl-80)  ; C7F6 A2 DA
        stx  rRU+1                           ; C7F8 86 06
        ldy  #84                             ; C7FA A0 54                B43E LDA <<4,X
        lda  (rRX),y                         ; C7FC B1 01
        cmp  #$0A                            ; C7FE C9 0A                B440 CMPA #$0A
        bcc  special_spawn_end               ; C800 90 2B                B442 BCS special_spawn_end
        sec                                  ; C802 38                   B444 SUBA #$0A
        sbc  #$0A                            ; C803 E9 0A
        asl  a                               ; C805 0A                   B446 LSLA
        tax                                  ; C806 AA                   B447 LDU A,U
        clc                                  ; C807 18
        adc  #81                             ; C808 69 51
        tay                                  ; C80A A8
        txa                                  ; C80B 8A
        lda  (rRU),y                         ; C80C B1 05
        sec                                  ; C80E 38
        sbc  #80                             ; C80F E9 50
        sta  rT                              ; C811 85 09
        dey                                  ; C813 88
        lda  (rRU),y                         ; C814 B1 05
        sbc  #0                              ; C816 E9 00
        sta  rRU+1                           ; C818 85 06
        lda  rT                              ; C81A A5 09
        sta  rRU                             ; C81C 85 05
        ldy  #77                             ; C81E A0 4D                B449 LDB <<-3,X
        lda  (rRX),y                         ; C820 B1 01
        sta  rB                              ; C822 85 00
        beq  special_anim_select             ; C824 F0 04                B44B BEQ special_anim_select
        ldx  #$01                            ; C826 A2 01                B44D LDB #$01
        stx  rB                              ; C828 86 00
special_anim_select:
        jmp  start_anim_4sprite              ; C82A 4C B6 FB             B44F JMP start_anim_4sprite
special_spawn_end:
        rts                                  ; C82D 60                   B452 RTS
