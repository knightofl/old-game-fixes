; sprites_timers - banks 1-5 at $4000-$DFFF, starts at $BD32
        .segment "GAME"

sprites_rts:
        rts                                  ; BD32 60                   8FA0 RTS

; ---- build_sprite_buffer: 24 records of $20 bytes ($33E0 down to $3100) to sprite_buffer
; Record: +0 active, +4 x, +6 height, +8 code, +9 colour/flip. Inactive records are skipped,
; so the list is packed; the unused tail gets its sy byte cleared (below the screen).
; x is horizontal and height vertical on the rotated screen (inferred from the hardware map).
build_sprite_buffer:
        ldx  #<(sprite_buffer-80)            ; BD33 A2 50                8FA1 LDU #sprite_buffer
        stx  rRU                             ; BD35 86 05
        ldx  #>(sprite_buffer-80)            ; BD37 A2 30
        stx  rRU+1                           ; BD39 86 06
        lda  #$18                            ; BD3B A9 18                8FA4 LDA #$18
        ldx  #<(spr33E0_ix-80)               ; BD3D A2 A0                8FA6 LDX #spr33E0_ix
        stx  rRX                             ; BD3F 86 01
        ldx  #>(spr33E0_ix-80)               ; BD41 A2 33
        stx  rRX+1                           ; BD43 86 02
        sta  tmp_50                          ; BD45 8D 50 2A             8FA9 STA <tmp_50
loc_BD48:
        jsr  emit_sprite                     ; BD48 20 7D BD             8FAB JSR emit_sprite
        tax                                  ; BD4B AA                   8FAE LEAX <-$20,X   ; next lower record
        sec                                  ; BD4C 38
        lda  rRX                             ; BD4D A5 01
        sbc  #32                             ; BD4F E9 20
        sta  rRX                             ; BD51 85 01
        bcs  loc_BD57                        ; BD53 B0 02
        dec  rRX+1                           ; BD55 C6 02
loc_BD57:
        txa                                  ; BD57 8A
        dec  tmp_50                          ; BD58 CE 50 2A             8FB1 DEC <tmp_50
        bne  loc_BD48                        ; BD5B D0 EB                8FB3 BNE loc_8FAB
        cla                                  ; BD5D 62                   8FB5 CLRA
clear_unused_sprites:
        ldx  rRU+1                           ; BD5E A6 06                8FB6 CMPU #$3100
        cpx  #>($3100-80)                    ; BD60 E0 30
        bne  loc_BD68                        ; BD62 D0 04
        ldx  rRU                             ; BD64 A6 05
        cpx  #<($3100-80)                    ; BD66 E0 B0
loc_BD68:
        bcs  sprites_rts                     ; BD68 B0 C8                8FBA BCC sprites_rts
        ldy  #81                             ; BD6A A0 51                8FBC STA <<1,U
        sta  (rRU),y                         ; BD6C 91 05
        tax                                  ; BD6E AA                   8FBE LEAU <<4,U
        clc                                  ; BD6F 18
        lda  rRU                             ; BD70 A5 05
        adc  #4                              ; BD72 69 04
        sta  rRU                             ; BD74 85 05
        bcc  loc_BD7A                        ; BD76 90 02
        inc  rRU+1                           ; BD78 E6 06
loc_BD7A:
        txa                                  ; BD7A 8A
        bra  clear_unused_sprites            ; BD7B 80 E1                8FC0 BRA clear_unused_sprites

; ---- emit_sprite: append the record at X-$10 to the list at U, if active
emit_sprite:
        ldx  sprite_flip                     ; BD7D AE FA 2A             8FC2 LDB <sprite_flip
        stx  rB                              ; BD80 86 00
        beq  emit_sprite_upright             ; BD82 F0 51                8FC4 BEQ emit_sprite_upright
        ldy  #64                             ; BD84 A0 40                8FC6 LDB <<-$10,X
        lda  (rRX),y                         ; BD86 B1 01
        sta  rB                              ; BD88 85 00
        bne  loc_BD8F                        ; BD8A D0 03                8FC8 BEQ loc_8FF5
        jmp  loc_BE33                        ; BD8C 4C 33 BE
loc_BD8F:
        ldy  #73                             ; BD8F A0 49                8FCA LDA <<-7,X
        lda  (rRX),y                         ; BD91 B1 01
        eor  #$C0                            ; BD93 49 C0                8FCC EORA #$C0   ; flipped screen: toggle both sprite flip bits
        ldy  #80                             ; BD95 A0 50                8FCE STA ,U+
        sta  (rRU),y                         ; BD97 91 05
        inc  rRU                             ; BD99 E6 05
        bne  loc_BD9F                        ; BD9B D0 02
        inc  rRU+1                           ; BD9D E6 06
loc_BD9F:
        ldy  #68                             ; BD9F A0 44                8FD0 LDA <<-$0C,X
        lda  (rRX),y                         ; BDA1 B1 01
        eor  #$FF                            ; BDA3 49 FF                8FD2 COMA
        sec                                  ; BDA5 38                   8FD3 SUBA #$07
        sbc  #$07                            ; BDA6 E9 07
        ldy  #70                             ; BDA8 A0 46                8FD5 LDB <<-$0A,X
        tax                                  ; BDAA AA
        lda  (rRX),y                         ; BDAB B1 01
        sta  rB                              ; BDAD 85 00
        sax                                  ; BDAF 22
        ldy  #80                             ; BDB0 A0 50                8FD7 STD ,U++
        sta  (rRU),y                         ; BDB2 91 05
        iny                                  ; BDB4 C8
        lda  rB                              ; BDB5 A5 00
        sta  (rRU),y                         ; BDB7 91 05
        tax                                  ; BDB9 AA
        clc                                  ; BDBA 18
        lda  rRU                             ; BDBB A5 05
        adc  #2                              ; BDBD 69 02
        sta  rRU                             ; BDBF 85 05
        bcc  loc_BDC5                        ; BDC1 90 02
        inc  rRU+1                           ; BDC3 E6 06
loc_BDC5:
        txa                                  ; BDC5 8A
        ldy  #72                             ; BDC6 A0 48                8FD9 LDA <<-8,X
        lda  (rRX),y                         ; BDC8 B1 01
        ldy  #80                             ; BDCA A0 50                8FDB STA ,U+
        sta  (rRU),y                         ; BDCC 91 05
        inc  rRU                             ; BDCE E6 05
        bne  loc_BDD4                        ; BDD0 D0 02
        inc  rRU+1                           ; BDD2 E6 06
loc_BDD4:
        rts                                  ; BDD4 60                   8FDD RTS
emit_sprite_upright:
        ldy  #64                             ; BDD5 A0 40                8FDE LDB <<-$10,X
        lda  (rRX),y                         ; BDD7 B1 01
        sta  rB                              ; BDD9 85 00
        beq  loc_BE33                        ; BDDB F0 56                8FE0 BEQ loc_8FF5
        ldy  #73                             ; BDDD A0 49                8FE2 LDA <<-7,X
        lda  (rRX),y                         ; BDDF B1 01
        ldy  #80                             ; BDE1 A0 50                8FE4 STA ,U+
        sta  (rRU),y                         ; BDE3 91 05
        inc  rRU                             ; BDE5 E6 05
        bne  loc_BDEB                        ; BDE7 D0 02
        inc  rRU+1                           ; BDE9 E6 06
loc_BDEB:
        ldy  #68                             ; BDEB A0 44                8FE6 LDA <<-$0C,X
        lda  (rRX),y                         ; BDED B1 01
        sec                                  ; BDEF 38                   8FE8 SUBA #$07
        sbc  #$07                            ; BDF0 E9 07
        ldy  #70                             ; BDF2 A0 46                8FEA LDB <<-$0A,X
        tax                                  ; BDF4 AA
        lda  (rRX),y                         ; BDF5 B1 01
        sta  rB                              ; BDF7 85 00
        sax                                  ; BDF9 22
        tax                                  ; BDFA AA                   8FEC COMB
        lda  rB                              ; BDFB A5 00
        eor  #$FF                            ; BDFD 49 FF
        sta  rB                              ; BDFF 85 00
        sax                                  ; BE01 22
        tax                                  ; BE02 AA                   8FED SUBB #$0F
        lda  rB                              ; BE03 A5 00
        sec                                  ; BE05 38
        sbc  #$0F                            ; BE06 E9 0F
        sta  rB                              ; BE08 85 00
        sax                                  ; BE0A 22
        ldy  #80                             ; BE0B A0 50                8FEF STD ,U++
        sta  (rRU),y                         ; BE0D 91 05
        iny                                  ; BE0F C8
        lda  rB                              ; BE10 A5 00
        sta  (rRU),y                         ; BE12 91 05
        tax                                  ; BE14 AA
        clc                                  ; BE15 18
        lda  rRU                             ; BE16 A5 05
        adc  #2                              ; BE18 69 02
        sta  rRU                             ; BE1A 85 05
        bcc  loc_BE20                        ; BE1C 90 02
        inc  rRU+1                           ; BE1E E6 06
loc_BE20:
        txa                                  ; BE20 8A
        ldy  #72                             ; BE21 A0 48                8FF1 LDB <<-8,X
        lda  (rRX),y                         ; BE23 B1 01
        sta  rB                              ; BE25 85 00
        ldy  #80                             ; BE27 A0 50                8FF3 STB ,U+
        lda  rB                              ; BE29 A5 00
        sta  (rRU),y                         ; BE2B 91 05
        inc  rRU                             ; BE2D E6 05
        bne  loc_BE33                        ; BE2F D0 02
        inc  rRU+1                           ; BE31 E6 06
loc_BE33:
        rts                                  ; BE33 60                   8FF5 RTS

; ---- update_round_timers: warning banner, player-lost check, bonus life,
; enemies-left icons, then effect timers
update_round_timers:
        jsr  update_time_warning             ; BE34 20 63 5D             8FF6 JSR update_time_warning
        jsr  check_player_lost               ; BE37 20 42 BE             8FF9 BSR check_player_lost
        jsr  check_bonus_life                ; BE3A 20 4D BE             8FFB BSR check_bonus_life
        jsr  draw_enemies_left               ; BE3D 20 61 5E             8FFD JSR draw_enemies_left
        bra  tick_effect_timers              ; BE40 80 66                9000 BRA tick_effect_timers
check_player_lost:
        ldx  round_end_flag                  ; BE42 AE C2 2A             9002 LDB <round_end_flag
        stx  rB                              ; BE45 86 00
        beq  loc_BE4C                        ; BE47 F0 03                9004 BEQ loc_9009
        jsr  start_player_death              ; BE49 20 BE 77             9006 JSR start_player_death
loc_BE4C:
        rts                                  ; BE4C 60                   9009 RTS

; ---- check_bonus_life: score (score) against next_extend_score
check_bonus_life:
        lda  game_active                     ; BE4D AD 1E 2A             900A LDA <game_active
        beq  loc_BEA7                        ; BE50 F0 55                900C BEQ loc_9041
        ldx  #<(score-80)                    ; BE52 A2 31                900E LDX #score
        stx  rRX                             ; BE54 86 01
        ldx  #>(score-80)                    ; BE56 A2 2A
        stx  rRX+1                           ; BE58 86 02
        ldy  #81                             ; BE5A A0 51                9011 LDD ,X
        lda  (rRX),y                         ; BE5C B1 01
        sta  rB                              ; BE5E 85 00
        dey                                  ; BE60 88
        lda  (rRX),y                         ; BE61 B1 01
        cmp  next_extend_score               ; BE63 CD 7E 2A             9013 CMPD <next_extend_score
        bne  loc_BE6D                        ; BE66 D0 05
        ldx  rB                              ; BE68 A6 00
        cpx  next_extend_score+1             ; BE6A EC 7F 2A
loc_BE6D:
        bcc  loc_BEA7                        ; BE6D 90 38                9016 BCS loc_9041
        lda  extend_repeat_flag              ; BE6F AD 45 2A             9018 LDA <extend_repeat_flag
        bne  loc_BE79                        ; BE72 D0 05                901A BNE loc_9020
        lda  first_extend_done               ; BE74 AD 7D 2A             901C LDA <first_extend_done
        bne  loc_BEA7                        ; BE77 D0 2E                901E BNE loc_9041
loc_BE79:
        lda  #$01                            ; BE79 A9 01                9020 LDA #$01
        sta  first_extend_done               ; BE7B 8D 7D 2A             9022 STA <first_extend_done
        jsr  snd_sfx_0c                      ; BE7E 20 66 F9             9024 JSR snd_sfx_0c
        inc  lives                           ; BE81 EE 78 2A             9027 INC <lives   ; one more life
        stz  rB                              ; BE84 64 00                9029 LDD #$0B00
        lda  #>($0B00)                       ; BE86 A9 0B
        jsr  post_task                       ; BE88 20 37 FA             902C JSR post_task   ; task $0B: redraw the spare lives
        lda  extend_repeat_flag              ; BE8B AD 45 2A             902F LDA <extend_repeat_flag   ; no repeat step: award only once
        beq  loc_BEA7                        ; BE8E F0 17                9031 BEQ loc_9041
        lda  next_extend_score_1             ; BE90 AD 7F 2A             9033 LDA <next_extend_score_1   ; next threshold += step (extend_step/extend_step_1, BCD)
        sed                                  ; BE93 F8                   9035 ADDA <extend_step_1
        clc                                  ; BE94 18
        adc  extend_step_1                   ; BE95 6D 47 2A
        cld                                  ; BE98 D8
        ; 9037 DAA  (no code needed here)
        sta  next_extend_score_1             ; BE99 8D 7F 2A             9038 STA <next_extend_score_1
        lda  next_extend_score               ; BE9C AD 7E 2A             903A LDA <next_extend_score
        sed                                  ; BE9F F8                   903C ADCA <extend_step
        adc  extend_step                     ; BEA0 6D 46 2A
        cld                                  ; BEA3 D8
        ; 903E DAA  (no code needed here)
        sta  next_extend_score               ; BEA4 8D 7E 2A             903F STA <next_extend_score
loc_BEA7:
        rts                                  ; BEA7 60                   9041 RTS
tick_effect_timers:
        lda  frame_count_lo                  ; BEA8 AD 20 2A             9042 LDA <frame_count_lo
        and  #$01                            ; BEAB 29 01                9044 ANDA #$01
        bne  loc_BEC3                        ; BEAD D0 14                9046 BNE loc_905C
        lda  pl_item_timer                   ; BEAF AD 02 31             9048 LDA pl_item_timer   ; player byte +2 is a countdown (every other frame)
        beq  loc_BEC3                        ; BEB2 F0 0F                904B BEQ loc_905C
        dec  pl_item_timer                   ; BEB4 CE 02 31             904D DEC pl_item_timer
        lda  pl_item_timer                   ; BEB7 AD 02 31             9050 LDA pl_item_timer
        cmp  #$01                            ; BEBA C9 01                9053 CMPA #$01
        bne  loc_BEC3                        ; BEBC D0 05                9055 BNE loc_905C
        lda  #$03                            ; BEBE A9 03                9057 LDA #$03   ; held item expires: it leaves the player
        sta  item_phase                      ; BEC0 8D 0F 31             9059 STA item_phase
loc_BEC3:
        ldx  #<(popup_fx_sprite-80)          ; BEC3 A2 90                905C LDU #popup_fx_sprite   ; hit spark record: timer at +$12
        stx  rRU                             ; BEC5 86 05
        ldx  #>(popup_fx_sprite-80)          ; BEC7 A2 33
        stx  rRU+1                           ; BEC9 86 06
        ldy  #80                             ; BECB A0 50                905F LDA ,U
        lda  (rRU),y                         ; BECD B1 05
        beq  loc_BEDF                        ; BECF F0 0E                9061 BEQ loc_906A
        ldy  #98                             ; BED1 A0 62                9063 DEC <$12,U
        lda  (rRU),y                         ; BED3 B1 05
        dec  a                               ; BED5 3A
        sta  (rRU),y                         ; BED6 91 05
        bne  loc_BEDF                        ; BED8 D0 05                9066 BNE loc_906A
        ldy  #80                             ; BEDA A0 50                9068 CLR ,U
        cla                                  ; BEDC 62
        sta  (rRU),y                         ; BEDD 91 05
loc_BEDF:
        lda  pl_hit_grace                    ; BEDF AD 58 31             906A LDA pl_hit_grace   ; lock timer after a hit; on expiry clear contact_lock
        beq  loc_BEEC                        ; BEE2 F0 08                906D BEQ loc_9077
        dec  pl_hit_grace                    ; BEE4 CE 58 31             906F DEC pl_hit_grace
        bne  loc_BEEC                        ; BEE7 D0 03                9072 BNE loc_9077
        stz  contact_lock                    ; BEE9 9C 32 30             9074 CLR contact_lock
loc_BEEC:
        lda  frame_count_lo                  ; BEEC AD 20 2A             9077 LDA <frame_count_lo
        and  #$01                            ; BEEF 29 01                9079 ANDA #$01
        bne  loc_BEFB                        ; BEF1 D0 08                907B BNE loc_9085
        lda  item_throw_timer                ; BEF3 AD 59 31             907D LDA item_throw_timer
        beq  loc_BEFB                        ; BEF6 F0 03                9080 BEQ loc_9085
        dec  item_throw_timer                ; BEF8 CE 59 31             9082 DEC item_throw_timer
loc_BEFB:
        lda  combo_timer                     ; BEFB AD 30 31             9085 LDA combo_timer   ; window for chained hits; on expiry clear the chain flag
        beq  loc_BF05                        ; BEFE F0 05                9088 BEQ loc_908F
        dec  combo_timer                     ; BF00 CE 30 31             908A DEC combo_timer
        bne  loc_BF08                        ; BF03 D0 03                908D BNE loc_9092
loc_BF05:
        stz  combo_hit                       ; BF05 9C 31 31             908F CLR combo_hit
loc_BF08:
        lda  hurry_active                    ; BF08 AD 68 30             9092 LDA hurry_active   ; the banner reuses the popup records, so skip popups while it runs
        bne  loc_BF3E                        ; BF0B D0 31                9095 BNE loc_90AE
        ldx  #<(popup_score_sprite-80)       ; BF0D A2 70                9097 LDU #popup_score_sprite
        stx  rRU                             ; BF0F 86 05
        ldx  #>(popup_score_sprite-80)       ; BF11 A2 33
        stx  rRU+1                           ; BF13 86 06
        ldx  #$02                            ; BF15 A2 02                909A LDB #$02
        stx  rB                              ; BF17 86 00
loc_BF19:
        ldy  #98                             ; BF19 A0 62                909C LDA <$12,U
        lda  (rRU),y                         ; BF1B B1 05
        beq  loc_BF2D                        ; BF1D F0 0E                909F BEQ loc_90A8
        ldy  #98                             ; BF1F A0 62                90A1 DEC <$12,U
        lda  (rRU),y                         ; BF21 B1 05
        dec  a                               ; BF23 3A
        sta  (rRU),y                         ; BF24 91 05
        bne  loc_BF2D                        ; BF26 D0 05                90A4 BNE loc_90A8
        ldy  #80                             ; BF28 A0 50                90A6 CLR ,U
        cla                                  ; BF2A 62
        sta  (rRU),y                         ; BF2B 91 05
loc_BF2D:
        tax                                  ; BF2D AA                   90A8 LEAU <$20,U
        clc                                  ; BF2E 18
        lda  rRU                             ; BF2F A5 05
        adc  #32                             ; BF31 69 20
        sta  rRU                             ; BF33 85 05
        bcc  loc_BF39                        ; BF35 90 02
        inc  rRU+1                           ; BF37 E6 06
loc_BF39:
        txa                                  ; BF39 8A
        dec  rB                              ; BF3A C6 00                90AB DECB
        bne  loc_BF19                        ; BF3C D0 DB                90AC BNE loc_909C
loc_BF3E:
        rts                                  ; BF3E 60                   90AE RTS
