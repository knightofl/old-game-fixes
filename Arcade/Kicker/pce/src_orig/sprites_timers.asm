; sprites_timers - banks 1-5 at $4000-$DFFF, starts at $BD3B
        .segment "GAME"

sprites_rts:
        rts                                  ; BD3B 60                   8FA0 RTS

; ---- build_sprite_buffer: 24 records of $20 bytes ($33E0 down to $3100) to sprite_buffer
; Record: +0 active, +4 x, +6 height, +8 code, +9 colour/flip. Inactive records are skipped,
; so the list is packed; the unused tail gets its sy byte cleared (below the screen).
; x is horizontal and height vertical on the rotated screen (inferred from the hardware map).
build_sprite_buffer:
        ldx  #<(sprite_buffer-80)            ; BD3C A2 50                8FA1 LDU #sprite_buffer
        stx  rRU                             ; BD3E 86 05
        ldx  #>(sprite_buffer-80)            ; BD40 A2 30
        stx  rRU+1                           ; BD42 86 06
        lda  #$18                            ; BD44 A9 18                8FA4 LDA #$18
        ldx  #<(spr33E0_ix-80)               ; BD46 A2 A0                8FA6 LDX #spr33E0_ix
        stx  rRX                             ; BD48 86 01
        ldx  #>(spr33E0_ix-80)               ; BD4A A2 33
        stx  rRX+1                           ; BD4C 86 02
        sta  tmp_50                          ; BD4E 8D 50 2A             8FA9 STA <tmp_50
loc_BD51:
        jsr  emit_sprite                     ; BD51 20 86 BD             8FAB JSR emit_sprite
        tax                                  ; BD54 AA                   8FAE LEAX <-$20,X   ; next lower record
        sec                                  ; BD55 38
        lda  rRX                             ; BD56 A5 01
        sbc  #32                             ; BD58 E9 20
        sta  rRX                             ; BD5A 85 01
        bcs  loc_BD60                        ; BD5C B0 02
        dec  rRX+1                           ; BD5E C6 02
loc_BD60:
        txa                                  ; BD60 8A
        dec  tmp_50                          ; BD61 CE 50 2A             8FB1 DEC <tmp_50
        bne  loc_BD51                        ; BD64 D0 EB                8FB3 BNE loc_8FAB
        cla                                  ; BD66 62                   8FB5 CLRA
clear_unused_sprites:
        ldx  rRU+1                           ; BD67 A6 06                8FB6 CMPU #$3100
        cpx  #>($3100-80)                    ; BD69 E0 30
        bne  loc_BD71                        ; BD6B D0 04
        ldx  rRU                             ; BD6D A6 05
        cpx  #<($3100-80)                    ; BD6F E0 B0
loc_BD71:
        bcs  sprites_rts                     ; BD71 B0 C8                8FBA BCC sprites_rts
        ldy  #81                             ; BD73 A0 51                8FBC STA <<1,U
        sta  (rRU),y                         ; BD75 91 05
        tax                                  ; BD77 AA                   8FBE LEAU <<4,U
        clc                                  ; BD78 18
        lda  rRU                             ; BD79 A5 05
        adc  #4                              ; BD7B 69 04
        sta  rRU                             ; BD7D 85 05
        bcc  loc_BD83                        ; BD7F 90 02
        inc  rRU+1                           ; BD81 E6 06
loc_BD83:
        txa                                  ; BD83 8A
        bra  clear_unused_sprites            ; BD84 80 E1                8FC0 BRA clear_unused_sprites

; ---- emit_sprite: append the record at X-$10 to the list at U, if active
emit_sprite:
        ldx  sprite_flip                     ; BD86 AE FA 2A             8FC2 LDB <sprite_flip
        stx  rB                              ; BD89 86 00
        beq  emit_sprite_upright             ; BD8B F0 51                8FC4 BEQ emit_sprite_upright
        ldy  #64                             ; BD8D A0 40                8FC6 LDB <<-$10,X
        lda  (rRX),y                         ; BD8F B1 01
        sta  rB                              ; BD91 85 00
        bne  loc_BD98                        ; BD93 D0 03                8FC8 BEQ loc_8FF5
        jmp  loc_BE3C                        ; BD95 4C 3C BE
loc_BD98:
        ldy  #73                             ; BD98 A0 49                8FCA LDA <<-7,X
        lda  (rRX),y                         ; BD9A B1 01
        eor  #$C0                            ; BD9C 49 C0                8FCC EORA #$C0   ; flipped screen: toggle both sprite flip bits
        ldy  #80                             ; BD9E A0 50                8FCE STA ,U+
        sta  (rRU),y                         ; BDA0 91 05
        inc  rRU                             ; BDA2 E6 05
        bne  loc_BDA8                        ; BDA4 D0 02
        inc  rRU+1                           ; BDA6 E6 06
loc_BDA8:
        ldy  #68                             ; BDA8 A0 44                8FD0 LDA <<-$0C,X
        lda  (rRX),y                         ; BDAA B1 01
        eor  #$FF                            ; BDAC 49 FF                8FD2 COMA
        sec                                  ; BDAE 38                   8FD3 SUBA #$07
        sbc  #$07                            ; BDAF E9 07
        ldy  #70                             ; BDB1 A0 46                8FD5 LDB <<-$0A,X
        tax                                  ; BDB3 AA
        lda  (rRX),y                         ; BDB4 B1 01
        sta  rB                              ; BDB6 85 00
        sax                                  ; BDB8 22
        ldy  #80                             ; BDB9 A0 50                8FD7 STD ,U++
        sta  (rRU),y                         ; BDBB 91 05
        iny                                  ; BDBD C8
        lda  rB                              ; BDBE A5 00
        sta  (rRU),y                         ; BDC0 91 05
        tax                                  ; BDC2 AA
        clc                                  ; BDC3 18
        lda  rRU                             ; BDC4 A5 05
        adc  #2                              ; BDC6 69 02
        sta  rRU                             ; BDC8 85 05
        bcc  loc_BDCE                        ; BDCA 90 02
        inc  rRU+1                           ; BDCC E6 06
loc_BDCE:
        txa                                  ; BDCE 8A
        ldy  #72                             ; BDCF A0 48                8FD9 LDA <<-8,X
        lda  (rRX),y                         ; BDD1 B1 01
        ldy  #80                             ; BDD3 A0 50                8FDB STA ,U+
        sta  (rRU),y                         ; BDD5 91 05
        inc  rRU                             ; BDD7 E6 05
        bne  loc_BDDD                        ; BDD9 D0 02
        inc  rRU+1                           ; BDDB E6 06
loc_BDDD:
        rts                                  ; BDDD 60                   8FDD RTS
emit_sprite_upright:
        ldy  #64                             ; BDDE A0 40                8FDE LDB <<-$10,X
        lda  (rRX),y                         ; BDE0 B1 01
        sta  rB                              ; BDE2 85 00
        beq  loc_BE3C                        ; BDE4 F0 56                8FE0 BEQ loc_8FF5
        ldy  #73                             ; BDE6 A0 49                8FE2 LDA <<-7,X
        lda  (rRX),y                         ; BDE8 B1 01
        ldy  #80                             ; BDEA A0 50                8FE4 STA ,U+
        sta  (rRU),y                         ; BDEC 91 05
        inc  rRU                             ; BDEE E6 05
        bne  loc_BDF4                        ; BDF0 D0 02
        inc  rRU+1                           ; BDF2 E6 06
loc_BDF4:
        ldy  #68                             ; BDF4 A0 44                8FE6 LDA <<-$0C,X
        lda  (rRX),y                         ; BDF6 B1 01
        sec                                  ; BDF8 38                   8FE8 SUBA #$07
        sbc  #$07                            ; BDF9 E9 07
        ldy  #70                             ; BDFB A0 46                8FEA LDB <<-$0A,X
        tax                                  ; BDFD AA
        lda  (rRX),y                         ; BDFE B1 01
        sta  rB                              ; BE00 85 00
        sax                                  ; BE02 22
        tax                                  ; BE03 AA                   8FEC COMB
        lda  rB                              ; BE04 A5 00
        eor  #$FF                            ; BE06 49 FF
        sta  rB                              ; BE08 85 00
        sax                                  ; BE0A 22
        tax                                  ; BE0B AA                   8FED SUBB #$0F
        lda  rB                              ; BE0C A5 00
        sec                                  ; BE0E 38
        sbc  #$0F                            ; BE0F E9 0F
        sta  rB                              ; BE11 85 00
        sax                                  ; BE13 22
        ldy  #80                             ; BE14 A0 50                8FEF STD ,U++
        sta  (rRU),y                         ; BE16 91 05
        iny                                  ; BE18 C8
        lda  rB                              ; BE19 A5 00
        sta  (rRU),y                         ; BE1B 91 05
        tax                                  ; BE1D AA
        clc                                  ; BE1E 18
        lda  rRU                             ; BE1F A5 05
        adc  #2                              ; BE21 69 02
        sta  rRU                             ; BE23 85 05
        bcc  loc_BE29                        ; BE25 90 02
        inc  rRU+1                           ; BE27 E6 06
loc_BE29:
        txa                                  ; BE29 8A
        ldy  #72                             ; BE2A A0 48                8FF1 LDB <<-8,X
        lda  (rRX),y                         ; BE2C B1 01
        sta  rB                              ; BE2E 85 00
        ldy  #80                             ; BE30 A0 50                8FF3 STB ,U+
        lda  rB                              ; BE32 A5 00
        sta  (rRU),y                         ; BE34 91 05
        inc  rRU                             ; BE36 E6 05
        bne  loc_BE3C                        ; BE38 D0 02
        inc  rRU+1                           ; BE3A E6 06
loc_BE3C:
        rts                                  ; BE3C 60                   8FF5 RTS

; ---- update_round_timers: warning banner, player-lost check, bonus life,
; enemies-left icons, then effect timers
update_round_timers:
        jsr  update_time_warning             ; BE3D 20 6B 5D             8FF6 JSR update_time_warning
        jsr  check_player_lost               ; BE40 20 4B BE             8FF9 BSR check_player_lost
        jsr  check_bonus_life                ; BE43 20 56 BE             8FFB BSR check_bonus_life
        jsr  draw_enemies_left               ; BE46 20 69 5E             8FFD JSR draw_enemies_left
        bra  tick_effect_timers              ; BE49 80 66                9000 BRA tick_effect_timers
check_player_lost:
        ldx  round_end_flag                  ; BE4B AE C2 2A             9002 LDB <round_end_flag
        stx  rB                              ; BE4E 86 00
        beq  loc_BE55                        ; BE50 F0 03                9004 BEQ loc_9009
        jsr  start_player_death              ; BE52 20 C6 77             9006 JSR start_player_death
loc_BE55:
        rts                                  ; BE55 60                   9009 RTS

; ---- check_bonus_life: score (score) against next_extend_score
check_bonus_life:
        lda  game_active                     ; BE56 AD 1E 2A             900A LDA <game_active
        beq  loc_BEB0                        ; BE59 F0 55                900C BEQ loc_9041
        ldx  #<(score-80)                    ; BE5B A2 31                900E LDX #score
        stx  rRX                             ; BE5D 86 01
        ldx  #>(score-80)                    ; BE5F A2 2A
        stx  rRX+1                           ; BE61 86 02
        ldy  #81                             ; BE63 A0 51                9011 LDD ,X
        lda  (rRX),y                         ; BE65 B1 01
        sta  rB                              ; BE67 85 00
        dey                                  ; BE69 88
        lda  (rRX),y                         ; BE6A B1 01
        cmp  next_extend_score               ; BE6C CD 7E 2A             9013 CMPD <next_extend_score
        bne  loc_BE76                        ; BE6F D0 05
        ldx  rB                              ; BE71 A6 00
        cpx  next_extend_score+1             ; BE73 EC 7F 2A
loc_BE76:
        bcc  loc_BEB0                        ; BE76 90 38                9016 BCS loc_9041
        lda  extend_repeat_flag              ; BE78 AD 45 2A             9018 LDA <extend_repeat_flag
        bne  loc_BE82                        ; BE7B D0 05                901A BNE loc_9020
        lda  first_extend_done               ; BE7D AD 7D 2A             901C LDA <first_extend_done
        bne  loc_BEB0                        ; BE80 D0 2E                901E BNE loc_9041
loc_BE82:
        lda  #$01                            ; BE82 A9 01                9020 LDA #$01
        sta  first_extend_done               ; BE84 8D 7D 2A             9022 STA <first_extend_done
        jsr  snd_sfx_0c                      ; BE87 20 66 F9             9024 JSR snd_sfx_0c
        inc  lives                           ; BE8A EE 78 2A             9027 INC <lives   ; one more life
        stz  rB                              ; BE8D 64 00                9029 LDD #$0B00
        lda  #>($0B00)                       ; BE8F A9 0B
        jsr  post_task                       ; BE91 20 37 FA             902C JSR post_task   ; task $0B: redraw the spare lives
        lda  extend_repeat_flag              ; BE94 AD 45 2A             902F LDA <extend_repeat_flag   ; no repeat step: award only once
        beq  loc_BEB0                        ; BE97 F0 17                9031 BEQ loc_9041
        lda  next_extend_score_1             ; BE99 AD 7F 2A             9033 LDA <next_extend_score_1   ; next threshold += step (extend_step/extend_step_1, BCD)
        sed                                  ; BE9C F8                   9035 ADDA <extend_step_1
        clc                                  ; BE9D 18
        adc  extend_step_1                   ; BE9E 6D 47 2A
        cld                                  ; BEA1 D8
        ; 9037 DAA  (no code needed here)
        sta  next_extend_score_1             ; BEA2 8D 7F 2A             9038 STA <next_extend_score_1
        lda  next_extend_score               ; BEA5 AD 7E 2A             903A LDA <next_extend_score
        sed                                  ; BEA8 F8                   903C ADCA <extend_step
        adc  extend_step                     ; BEA9 6D 46 2A
        cld                                  ; BEAC D8
        ; 903E DAA  (no code needed here)
        sta  next_extend_score               ; BEAD 8D 7E 2A             903F STA <next_extend_score
loc_BEB0:
        rts                                  ; BEB0 60                   9041 RTS
tick_effect_timers:
        lda  frame_count_lo                  ; BEB1 AD 20 2A             9042 LDA <frame_count_lo
        and  #$01                            ; BEB4 29 01                9044 ANDA #$01
        bne  loc_BECC                        ; BEB6 D0 14                9046 BNE loc_905C
        lda  pl_item_timer                   ; BEB8 AD 02 31             9048 LDA pl_item_timer   ; player byte +2 is a countdown (every other frame)
        beq  loc_BECC                        ; BEBB F0 0F                904B BEQ loc_905C
        dec  pl_item_timer                   ; BEBD CE 02 31             904D DEC pl_item_timer
        lda  pl_item_timer                   ; BEC0 AD 02 31             9050 LDA pl_item_timer
        cmp  #$01                            ; BEC3 C9 01                9053 CMPA #$01
        bne  loc_BECC                        ; BEC5 D0 05                9055 BNE loc_905C
        lda  #$03                            ; BEC7 A9 03                9057 LDA #$03   ; held item expires: it leaves the player
        sta  item_phase                      ; BEC9 8D 0F 31             9059 STA item_phase
loc_BECC:
        ldx  #<(popup_fx_sprite-80)          ; BECC A2 90                905C LDU #popup_fx_sprite   ; hit spark record: timer at +$12
        stx  rRU                             ; BECE 86 05
        ldx  #>(popup_fx_sprite-80)          ; BED0 A2 33
        stx  rRU+1                           ; BED2 86 06
        ldy  #80                             ; BED4 A0 50                905F LDA ,U
        lda  (rRU),y                         ; BED6 B1 05
        beq  loc_BEE8                        ; BED8 F0 0E                9061 BEQ loc_906A
        ldy  #98                             ; BEDA A0 62                9063 DEC <$12,U
        lda  (rRU),y                         ; BEDC B1 05
        dec  a                               ; BEDE 3A
        sta  (rRU),y                         ; BEDF 91 05
        bne  loc_BEE8                        ; BEE1 D0 05                9066 BNE loc_906A
        ldy  #80                             ; BEE3 A0 50                9068 CLR ,U
        cla                                  ; BEE5 62
        sta  (rRU),y                         ; BEE6 91 05
loc_BEE8:
        lda  pl_hit_grace                    ; BEE8 AD 58 31             906A LDA pl_hit_grace   ; lock timer after a hit; on expiry clear contact_lock
        beq  loc_BEF5                        ; BEEB F0 08                906D BEQ loc_9077
        dec  pl_hit_grace                    ; BEED CE 58 31             906F DEC pl_hit_grace
        bne  loc_BEF5                        ; BEF0 D0 03                9072 BNE loc_9077
        stz  contact_lock                    ; BEF2 9C 32 30             9074 CLR contact_lock
loc_BEF5:
        lda  frame_count_lo                  ; BEF5 AD 20 2A             9077 LDA <frame_count_lo
        and  #$01                            ; BEF8 29 01                9079 ANDA #$01
        bne  loc_BF04                        ; BEFA D0 08                907B BNE loc_9085
        lda  item_throw_timer                ; BEFC AD 59 31             907D LDA item_throw_timer
        beq  loc_BF04                        ; BEFF F0 03                9080 BEQ loc_9085
        dec  item_throw_timer                ; BF01 CE 59 31             9082 DEC item_throw_timer
loc_BF04:
        lda  combo_timer                     ; BF04 AD 30 31             9085 LDA combo_timer   ; window for chained hits; on expiry clear the chain flag
        beq  loc_BF0E                        ; BF07 F0 05                9088 BEQ loc_908F
        dec  combo_timer                     ; BF09 CE 30 31             908A DEC combo_timer
        bne  loc_BF11                        ; BF0C D0 03                908D BNE loc_9092
loc_BF0E:
        stz  combo_hit                       ; BF0E 9C 31 31             908F CLR combo_hit
loc_BF11:
        lda  hurry_active                    ; BF11 AD 68 30             9092 LDA hurry_active   ; the banner reuses the popup records, so skip popups while it runs
        bne  loc_BF47                        ; BF14 D0 31                9095 BNE loc_90AE
        ldx  #<(popup_score_sprite-80)       ; BF16 A2 70                9097 LDU #popup_score_sprite
        stx  rRU                             ; BF18 86 05
        ldx  #>(popup_score_sprite-80)       ; BF1A A2 33
        stx  rRU+1                           ; BF1C 86 06
        ldx  #$02                            ; BF1E A2 02                909A LDB #$02
        stx  rB                              ; BF20 86 00
loc_BF22:
        ldy  #98                             ; BF22 A0 62                909C LDA <$12,U
        lda  (rRU),y                         ; BF24 B1 05
        beq  loc_BF36                        ; BF26 F0 0E                909F BEQ loc_90A8
        ldy  #98                             ; BF28 A0 62                90A1 DEC <$12,U
        lda  (rRU),y                         ; BF2A B1 05
        dec  a                               ; BF2C 3A
        sta  (rRU),y                         ; BF2D 91 05
        bne  loc_BF36                        ; BF2F D0 05                90A4 BNE loc_90A8
        ldy  #80                             ; BF31 A0 50                90A6 CLR ,U
        cla                                  ; BF33 62
        sta  (rRU),y                         ; BF34 91 05
loc_BF36:
        tax                                  ; BF36 AA                   90A8 LEAU <$20,U
        clc                                  ; BF37 18
        lda  rRU                             ; BF38 A5 05
        adc  #32                             ; BF3A 69 20
        sta  rRU                             ; BF3C 85 05
        bcc  loc_BF42                        ; BF3E 90 02
        inc  rRU+1                           ; BF40 E6 06
loc_BF42:
        txa                                  ; BF42 8A
        dec  rB                              ; BF43 C6 00                90AB DECB
        bne  loc_BF22                        ; BF45 D0 DB                90AC BNE loc_909C
loc_BF47:
        rts                                  ; BF47 60                   90AE RTS
