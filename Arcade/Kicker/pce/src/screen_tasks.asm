; screen_tasks - banks 1-5 at $4000-$DFFF, starts at $B19D
        .segment "GAME"

; ---- Task 0: blank the playfield with attribute B, reset scroll, redraw the score header
task_clear_screen:
        ldx  #<(scroll_row_vram_tbl-80)      ; B19D A2 74                6EAE LDX #scroll_row_vram_tbl
        stx  rRX                             ; B19F 86 01
        ldx  #>(scroll_row_vram_tbl-80)      ; B1A1 A2 CB
        stx  rRX+1                           ; B1A3 86 02
        lda  camera_x_lo                     ; B1A5 AD D1 2A             6EB1 LDA <camera_x_lo
        lsr  a                               ; B1A8 4A                   6EB3 LSRA
        lsr  a                               ; B1A9 4A                   6EB4 LSRA
        and  #$FE                            ; B1AA 29 FE                6EB5 ANDA #$FE
        tax                                  ; B1AC AA                   6EB7 LDX A,X
        clc                                  ; B1AD 18
        adc  #81                             ; B1AE 69 51
        tay                                  ; B1B0 A8
        txa                                  ; B1B1 8A
        lda  (rRX),y                         ; B1B2 B1 01
        sec                                  ; B1B4 38
        sbc  #80                             ; B1B5 E9 50
        sta  rT                              ; B1B7 85 09
        dey                                  ; B1B9 88
        lda  (rRX),y                         ; B1BA B1 01
        sbc  #0                              ; B1BC E9 00
        sta  rRX+1                           ; B1BE 85 02
        lda  rT                              ; B1C0 A5 09
        sta  rRX                             ; B1C2 85 01
        tax                                  ; B1C4 AA                   6EB9 LEAX <<-4,X
        sec                                  ; B1C5 38
        lda  rRX                             ; B1C6 A5 01
        sbc  #4                              ; B1C8 E9 04
        sta  rRX                             ; B1CA 85 01
        bcs  loc_B1D0                        ; B1CC B0 02
        dec  rRX+1                           ; B1CE C6 02
loc_B1D0:
        txa                                  ; B1D0 8A
        lda  #$20                            ; B1D1 A9 20                6EBB LDA #$20
        sta  task_tmp_6D                     ; B1D3 8D 6D 2A             6EBD STA <task_tmp_6D
loc_B1D6:
        lda  #$20                            ; B1D6 A9 20                6EBF LDA #$20
        sta  task_tmp_6C                     ; B1D8 8D 6C 2A             6EC1 STA <task_tmp_6C
        lda  #$10                            ; B1DB A9 10                6EC3 LDA #$10
loc_B1DD:
        ldy  #80                             ; B1DD A0 50                6EC5 STB >-$400,X
        tax                                  ; B1DF AA
        lda  rB                              ; B1E0 A5 00
        phx                                  ; B1E2 DA
        jsr  vput4X                          ; B1E3 20 29 E5
        plx                                  ; B1E6 FA
        sax                                  ; B1E7 22
        ldy  #80                             ; B1E8 A0 50                6EC9 STA ,X+
        jsr  vputX                           ; B1EA 20 F6 E4
        inc  rRX                             ; B1ED E6 01
        bne  loc_B1F3                        ; B1EF D0 02
        inc  rRX+1                           ; B1F1 E6 02
loc_B1F3:
        ldx  rRX+1                           ; B1F3 A6 02                6ECB CMPX #$4000
        cpx  #>($4000-80)                    ; B1F5 E0 3F
        bne  loc_B1FD                        ; B1F7 D0 04
        ldx  rRX                             ; B1F9 A6 01
        cpx  #<($4000-80)                    ; B1FB E0 B0
loc_B1FD:
        bne  loc_B207                        ; B1FD D0 08                6ECE BNE loc_6ED3
        ldx  #<(VIDEORAM-80)                 ; B1FF A2 B0                6ED0 LDX #VIDEORAM
        stx  rRX                             ; B201 86 01
        ldx  #>(VIDEORAM-80)                 ; B203 A2 3B
        stx  rRX+1                           ; B205 86 02
loc_B207:
        dec  task_tmp_6C                     ; B207 CE 6C 2A             6ED3 DEC <task_tmp_6C
        bne  loc_B1DD                        ; B20A D0 D1                6ED5 BNE loc_6EC5
        dec  task_tmp_6D                     ; B20C CE 6D 2A             6ED7 DEC <task_tmp_6D
        bne  loc_B1D6                        ; B20F D0 C5                6ED9 BNE loc_6EBF
        ldx  #<($38FF)                       ; B211 A2 FF                6EDB LDD #$38FF   ; reset view and scroll
        stx  rB                              ; B213 86 00
        lda  #>($38FF)                       ; B215 A9 38
        sta  camera_x_lo                     ; B217 8D D1 2A             6EDE STA <camera_x_lo
        ldx  rB                              ; B21A A6 00                6EE0 STB <scroll_y
        stx  scroll_y                        ; B21C 8E D4 2A
        ; 6EE2 STB IO_SCROLL  (no code needed here)
        lda  game_active                     ; B21F AD 1E 2A             6EE5 LDA <game_active
        bne  loc_B235                        ; B222 D0 11                6EE7 BNE loc_6EF3
        lda  attract_state                   ; B224 AD 05 2A             6EE9 LDA <attract_state   ; no score header on attract screens 1 and 4
        cmp  #$01                            ; B227 C9 01                6EEB CMPA #$01
        bne  loc_B22E                        ; B229 D0 03                6EED BEQ loc_6F48
        jmp  loc_B2CD                        ; B22B 4C CD B2
loc_B22E:
        cmp  #$04                            ; B22E C9 04                6EEF CMPA #$04
        bne  loc_B235                        ; B230 D0 03                6EF1 BEQ loc_6F48
        jmp  loc_B2CD                        ; B232 4C CD B2
loc_B235:
        stz  rB                              ; B235 64 00                6EF3 LDB #$00   ; "1P" and player 1 score
        ldx  #<(msg_score_headers-80)        ; B237 A2 FD                6EF5 LDY #msg_score_headers
        stx  rRY                             ; B239 86 03
        ldx  #>(msg_score_headers-80)        ; B23B A2 CB
        stx  rRY+1                           ; B23D 86 04
        ldx  #<(vram_3FA0-80)                ; B23F A2 50                6EF9 LDX #vram_3FA0
        stx  rRX                             ; B241 86 01
        ldx  #>(vram_3FA0-80)                ; B243 A2 3F
        stx  rRX+1                           ; B245 86 02
        jsr  print_string_attr_b             ; B247 20 D1 B2             6EFC BSR print_string_attr_b
        stz  rB                              ; B24A 64 00                6EFE LDB #$00
        ldx  #<(score-80)                    ; B24C A2 31                6F00 LDU #score
        stx  rRU                             ; B24E 86 05
        ldx  #>(score-80)                    ; B250 A2 2A
        stx  rRU+1                           ; B252 86 06
        ldx  cur_player                      ; B254 AE 1C 2A             6F03 TST <cur_player
        beq  loc_B261                        ; B257 F0 08                6F05 BEQ loc_6F0A
        ldx  #<(other_player_score-80)       ; B259 A2 79                6F07 LDU #other_player_score
        stx  rRU                             ; B25B 86 05
        ldx  #>(other_player_score-80)       ; B25D A2 2B
        stx  rRU+1                           ; B25F 86 06
loc_B261:
        ldx  #<(vram_3F60-80)                ; B261 A2 10                6F0A LDX #vram_3F60
        stx  rRX                             ; B263 86 01
        ldx  #>(vram_3F60-80)                ; B265 A2 3F
        stx  rRX+1                           ; B267 86 02
        jsr  draw_score_6digits              ; B269 20 F7 B5             6F0D JSR draw_score_6digits
        stz  rB                              ; B26C 64 00                6F10 LDB #$00
        ldx  #<(vram_3E60-80)                ; B26E A2 10                6F12 LDX #vram_3E60   ; "HI" and hi_score
        stx  rRX                             ; B270 86 01
        ldx  #>(vram_3E60-80)                ; B272 A2 3E
        stx  rRX+1                           ; B274 86 02
        jsr  print_string_attr_b             ; B276 20 D1 B2             6F15 BSR print_string_attr_b
        stz  rB                              ; B279 64 00                6F17 LDB #$00
        ldx  #<(hi_score-80)                 ; B27B A2 A0                6F19 LDU #hi_score
        stx  rRU                             ; B27D 86 05
        ldx  #>(hi_score-80)                 ; B27F A2 2A
        stx  rRU+1                           ; B281 86 06
        ldx  #<(vram_3E20-80)                ; B283 A2 D0                6F1C LDX #vram_3E20
        stx  rRX                             ; B285 86 01
        ldx  #>(vram_3E20-80)                ; B287 A2 3D
        stx  rRX+1                           ; B289 86 02
        jsr  draw_score_6digits              ; B28B 20 F7 B5             6F1F JSR draw_score_6digits
        ldx  game_active                     ; B28E AE 1E 2A             6F22 TST <game_active
        beq  loc_B299                        ; B291 F0 06                6F24 BEQ loc_6F2A
        lda  two_player_game                 ; B293 AD 1D 2A             6F26 LDA <two_player_game
        sta  show_2p_score                   ; B296 8D 6B 2A             6F28 STA <show_2p_score
loc_B299:
        ldx  show_2p_score                   ; B299 AE 6B 2A             6F2A TST <show_2p_score
        beq  loc_B2CD                        ; B29C F0 2F                6F2C BEQ loc_6F48
        stz  rB                              ; B29E 64 00                6F2E LDB #$00   ; "2P" and player 2 score
        ldx  #<(vram_3D20-80)                ; B2A0 A2 D0                6F30 LDX #vram_3D20
        stx  rRX                             ; B2A2 86 01
        ldx  #>(vram_3D20-80)                ; B2A4 A2 3C
        stx  rRX+1                           ; B2A6 86 02
        jsr  print_string_attr_b             ; B2A8 20 D1 B2             6F33 JSR print_string_attr_b
        stz  rB                              ; B2AB 64 00                6F36 LDB #$00
        ldx  #<(score-80)                    ; B2AD A2 31                6F38 LDU #score
        stx  rRU                             ; B2AF 86 05
        ldx  #>(score-80)                    ; B2B1 A2 2A
        stx  rRU+1                           ; B2B3 86 06
        ldx  cur_player                      ; B2B5 AE 1C 2A             6F3B TST <cur_player
        bne  loc_B2C2                        ; B2B8 D0 08                6F3D BNE loc_6F42
        ldx  #<(other_player_score-80)       ; B2BA A2 79                6F3F LDU #other_player_score
        stx  rRU                             ; B2BC 86 05
        ldx  #>(other_player_score-80)       ; B2BE A2 2B
        stx  rRU+1                           ; B2C0 86 06
loc_B2C2:
        ldx  #<(vram_3CE0-80)                ; B2C2 A2 90                6F42 LDX #vram_3CE0
        stx  rRX                             ; B2C4 86 01
        ldx  #>(vram_3CE0-80)                ; B2C6 A2 3C
        stx  rRX+1                           ; B2C8 86 02
        jsr  draw_score_6digits              ; B2CA 20 F7 B5             6F45 JSR draw_score_6digits
loc_B2CD:
        stz  screen_busy                     ; B2CD 9C 6A 2A             6F48 CLR <screen_busy   ; screen is ready
        rts                                  ; B2D0 60                   6F4A RTS

; ---- Print ASCII string at Y ('?' ends) to X with attribute B
print_string_attr_b:
        ldy  #80                             ; B2D1 A0 50                6F4B LDA ,Y+
        lda  (rRY),y                         ; B2D3 B1 03
        inc  rRY                             ; B2D5 E6 03
        bne  loc_B2DB                        ; B2D7 D0 02
        inc  rRY+1                           ; B2D9 E6 04
loc_B2DB:
        cmp  #$3F                            ; B2DB C9 3F                6F4D CMPA #$3F
        beq  loc_B301                        ; B2DD F0 22                6F4F BEQ loc_6F5E
        sec                                  ; B2DF 38                   6F51 SUBA #$30
        sbc  #$30                            ; B2E0 E9 30
        ldy  #80                             ; B2E2 A0 50                6F53 STA ,X
        jsr  vputX                           ; B2E4 20 F6 E4
        ldy  #80                             ; B2E7 A0 50                6F55 STB >-$400,X
        tax                                  ; B2E9 AA
        lda  rB                              ; B2EA A5 00
        phx                                  ; B2EC DA
        jsr  vput4X                          ; B2ED 20 29 E5
        plx                                  ; B2F0 FA
        sax                                  ; B2F1 22
        tax                                  ; B2F2 AA                   6F59 LEAX <-$20,X
        sec                                  ; B2F3 38
        lda  rRX                             ; B2F4 A5 01
        sbc  #32                             ; B2F6 E9 20
        sta  rRX                             ; B2F8 85 01
        bcs  loc_B2FE                        ; B2FA B0 02
        dec  rRX+1                           ; B2FC C6 02
loc_B2FE:
        txa                                  ; B2FE 8A
        bra  print_string_attr_b             ; B2FF 80 D0                6F5C BRA print_string_attr_b
loc_B301:
        rts                                  ; B301 60                   6F5E RTS

; ---- Task 1: print string B of table $BE6C. Bit 7 = erase, bit 6 = only remember it
task_print_string:
        asl  rB                              ; B302 06 00                6F5F LSLB
        bcc  loc_B309                        ; B304 90 03                6F60 BCS erase_string
        jmp  erase_string                    ; B306 4C BC B3
loc_B309:
        bpl  loc_B30E                        ; B309 10 03                6F62 BMI defer_string
        jmp  defer_string                    ; B30B 4C 42 B4
loc_B30E:
        lda  rB                              ; B30E A5 00                6F64 ANDB #$7F
        and  #$7F                            ; B310 29 7F
        sta  rB                              ; B312 85 00
        ldx  #<(msg_ptr_tbl-80)              ; B314 A2 06                6F66 LDX #msg_ptr_tbl
        stx  rRX                             ; B316 86 01
        ldx  #>(msg_ptr_tbl-80)              ; B318 A2 CC
        stx  rRX+1                           ; B31A 86 02
        tax                                  ; B31C AA                   6F69 LDU B,X
        lda  rB                              ; B31D A5 00
        clc                                  ; B31F 18
        adc  #81                             ; B320 69 51
        tay                                  ; B322 A8
        txa                                  ; B323 8A
        lda  (rRX),y                         ; B324 B1 01
        sec                                  ; B326 38
        sbc  #80                             ; B327 E9 50
        sta  rRU                             ; B329 85 05
        dey                                  ; B32B 88
        lda  (rRX),y                         ; B32C B1 01
        sbc  #0                              ; B32E E9 00
        sta  rRU+1                           ; B330 85 06
        lda  text_attr                       ; B332 AD 60 2A             6F6B LDA <text_attr
loc_B335:
        ldy  #81                             ; B335 A0 51                6F6D LDX ,U++
        tax                                  ; B337 AA
        lda  (rRU),y                         ; B338 B1 05
        sec                                  ; B33A 38
        sbc  #80                             ; B33B E9 50
        sta  rT                              ; B33D 85 09
        dey                                  ; B33F 88
        lda  (rRU),y                         ; B340 B1 05
        sbc  #0                              ; B342 E9 00
        sta  rRX+1                           ; B344 85 02
        lda  rT                              ; B346 A5 09
        sta  rRX                             ; B348 85 01
        sax                                  ; B34A 22
        tax                                  ; B34B AA
        clc                                  ; B34C 18
        lda  rRU                             ; B34D A5 05
        adc  #2                              ; B34F 69 02
        sta  rRU                             ; B351 85 05
        bcc  loc_B357                        ; B353 90 02
        inc  rRU+1                           ; B355 E6 06
loc_B357:
        txa                                  ; B357 8A

; ---- A = attribute, X = video address, U = text: 0 skips a cell, '/' starts a new record, '?' ends
print_string_body:
        ldy  #80                             ; B358 A0 50                6F6F LDB ,U+
        tax                                  ; B35A AA
        lda  (rRU),y                         ; B35B B1 05
        sta  rB                              ; B35D 85 00
        sax                                  ; B35F 22
        inc  rRU                             ; B360 E6 05
        bne  loc_B366                        ; B362 D0 02
        inc  rRU+1                           ; B364 E6 06
loc_B366:
        ldx  rB                              ; B366 A6 00
        beq  loc_B392                        ; B368 F0 28                6F71 BEQ loc_6F83
        ldx  rB                              ; B36A A6 00                6F73 CMPB #$3F
        cpx  #$3F                            ; B36C E0 3F
        bne  loc_B373                        ; B36E D0 03                6F75 BEQ loc_6FB3
        jmp  loc_B441                        ; B370 4C 41 B4
loc_B373:
        ldx  rB                              ; B373 A6 00                6F77 CMPB #$2F
        cpx  #$2F                            ; B375 E0 2F
        beq  loc_B335                        ; B377 F0 BC                6F79 BEQ loc_6F6D
        tax                                  ; B379 AA                   6F7B SUBB #$30
        lda  rB                              ; B37A A5 00
        sec                                  ; B37C 38
        sbc  #$30                            ; B37D E9 30
        sta  rB                              ; B37F 85 00
        sax                                  ; B381 22
        ldy  #80                             ; B382 A0 50                6F7D STA >-$400,X
        jsr  vput4X                          ; B384 20 29 E5
        ldy  #80                             ; B387 A0 50                6F81 STB ,X
        tax                                  ; B389 AA
        lda  rB                              ; B38A A5 00
        phx                                  ; B38C DA
        jsr  vputX                           ; B38D 20 F6 E4
        plx                                  ; B390 FA
        sax                                  ; B391 22
loc_B392:
        tax                                  ; B392 AA                   6F83 LEAX <-$20,X
        sec                                  ; B393 38
        lda  rRX                             ; B394 A5 01
        sbc  #32                             ; B396 E9 20
        sta  rRX                             ; B398 85 01
        bcs  loc_B39E                        ; B39A B0 02
        dec  rRX+1                           ; B39C C6 02
loc_B39E:
        txa                                  ; B39E 8A
        ldx  rRX+1                           ; B39F A6 02                6F86 CMPX #$3C00   ; wrap inside video RAM
        cpx  #>($3C00-80)                    ; B3A1 E0 3B
        bne  loc_B3A9                        ; B3A3 D0 04
        ldx  rRX                             ; B3A5 A6 01
        cpx  #<($3C00-80)                    ; B3A7 E0 B0
loc_B3A9:
        bcs  print_string_body               ; B3A9 B0 AD                6F89 BCC print_string_body
        tax                                  ; B3AB AA                   6F8B LEAX >$400,X
        clc                                  ; B3AC 18
        lda  rRX                             ; B3AD A5 01
        adc  #<(1024)                        ; B3AF 69 00
        sta  rRX                             ; B3B1 85 01
        lda  rRX+1                           ; B3B3 A5 02
        adc  #>(1024)                        ; B3B5 69 04
        sta  rRX+1                           ; B3B7 85 02
        txa                                  ; B3B9 8A
        bra  print_string_body               ; B3BA 80 9C                6F8F BRA print_string_body
erase_string:
        ldx  #<(msg_ptr_tbl-80)              ; B3BC A2 06                6F91 LDX #msg_ptr_tbl
        stx  rRX                             ; B3BE 86 01
        ldx  #>(msg_ptr_tbl-80)              ; B3C0 A2 CC
        stx  rRX+1                           ; B3C2 86 02
        tax                                  ; B3C4 AA                   6F94 LDU B,X
        lda  rB                              ; B3C5 A5 00
        clc                                  ; B3C7 18
        adc  #81                             ; B3C8 69 51
        tay                                  ; B3CA A8
        txa                                  ; B3CB 8A
        lda  (rRX),y                         ; B3CC B1 01
        sec                                  ; B3CE 38
        sbc  #80                             ; B3CF E9 50
        sta  rRU                             ; B3D1 85 05
        dey                                  ; B3D3 88
        lda  (rRX),y                         ; B3D4 B1 01
        sbc  #0                              ; B3D6 E9 00
        sta  rRU+1                           ; B3D8 85 06
        lda  text_attr                       ; B3DA AD 60 2A             6F96 LDA <text_attr
loc_B3DD:
        ldy  #81                             ; B3DD A0 51                6F98 LDX ,U++
        tax                                  ; B3DF AA
        lda  (rRU),y                         ; B3E0 B1 05
        sec                                  ; B3E2 38
        sbc  #80                             ; B3E3 E9 50
        sta  rT                              ; B3E5 85 09
        dey                                  ; B3E7 88
        lda  (rRU),y                         ; B3E8 B1 05
        sbc  #0                              ; B3EA E9 00
        sta  rRX+1                           ; B3EC 85 02
        lda  rT                              ; B3EE A5 09
        sta  rRX                             ; B3F0 85 01
        sax                                  ; B3F2 22
        tax                                  ; B3F3 AA
        clc                                  ; B3F4 18
        lda  rRU                             ; B3F5 A5 05
        adc  #2                              ; B3F7 69 02
        sta  rRU                             ; B3F9 85 05
        bcc  loc_B3FF                        ; B3FB 90 02
        inc  rRU+1                           ; B3FD E6 06
loc_B3FF:
        txa                                  ; B3FF 8A
loc_B400:
        ldy  #80                             ; B400 A0 50                6F9A LDB ,U+
        tax                                  ; B402 AA
        lda  (rRU),y                         ; B403 B1 05
        sta  rB                              ; B405 85 00
        sax                                  ; B407 22
        inc  rRU                             ; B408 E6 05
        bne  loc_B40E                        ; B40A D0 02
        inc  rRU+1                           ; B40C E6 06
loc_B40E:
        ldx  rB                              ; B40E A6 00
        beq  loc_B432                        ; B410 F0 20                6F9C BEQ loc_6FAE
        ldx  rB                              ; B412 A6 00                6F9E CMPB #$3F
        cpx  #$3F                            ; B414 E0 3F
        beq  loc_B441                        ; B416 F0 29                6FA0 BEQ loc_6FB3
        ldx  rB                              ; B418 A6 00                6FA2 CMPB #$2F
        cpx  #$2F                            ; B41A E0 2F
        beq  loc_B3DD                        ; B41C F0 BF                6FA4 BEQ loc_6F98
        ldx  #$10                            ; B41E A2 10                6FA6 LDB #$10
        stx  rB                              ; B420 86 00
        ldy  #80                             ; B422 A0 50                6FA8 STB ,X
        tax                                  ; B424 AA
        lda  rB                              ; B425 A5 00
        phx                                  ; B427 DA
        jsr  vputX                           ; B428 20 F6 E4
        plx                                  ; B42B FA
        sax                                  ; B42C 22
        ldy  #80                             ; B42D A0 50                6FAA STA >-$400,X
        jsr  vput4X                          ; B42F 20 29 E5
loc_B432:
        tax                                  ; B432 AA                   6FAE LEAX <-$20,X
        sec                                  ; B433 38
        lda  rRX                             ; B434 A5 01
        sbc  #32                             ; B436 E9 20
        sta  rRX                             ; B438 85 01
        bcs  loc_B43E                        ; B43A B0 02
        dec  rRX+1                           ; B43C C6 02
loc_B43E:
        txa                                  ; B43E 8A
        bra  loc_B400                        ; B43F 80 BF                6FB1 BRA loc_6F9A
loc_B441:
        rts                                  ; B441 60                   6FB3 RTS
defer_string:
        lda  #$01                            ; B442 A9 01                6FB4 LDA #$01
        sta  pending_text_flag               ; B444 8D 69 2A             6FB6 STA <pending_text_flag   ; no reader of these three variables found in the listing
        ldx  #<(msg_ptr_tbl-80)              ; B447 A2 06                6FB8 LDX #msg_ptr_tbl
        stx  rRX                             ; B449 86 01
        ldx  #>(msg_ptr_tbl-80)              ; B44B A2 CC
        stx  rRX+1                           ; B44D 86 02
        lda  rB                              ; B44F A5 00                6FBB ANDB #$7F
        and  #$7F                            ; B451 29 7F
        sta  rB                              ; B453 85 00
        tax                                  ; B455 AA                   6FBD LDU B,X
        lda  rB                              ; B456 A5 00
        clc                                  ; B458 18
        adc  #81                             ; B459 69 51
        tay                                  ; B45B A8
        txa                                  ; B45C 8A
        lda  (rRX),y                         ; B45D B1 01
        sec                                  ; B45F 38
        sbc  #80                             ; B460 E9 50
        sta  rRU                             ; B462 85 05
        dey                                  ; B464 88
        lda  (rRX),y                         ; B465 B1 01
        sbc  #0                              ; B467 E9 00
        sta  rRU+1                           ; B469 85 06
        ldy  #81                             ; B46B A0 51                6FBF LDX ,U++
        lda  (rRU),y                         ; B46D B1 05
        sec                                  ; B46F 38
        sbc  #80                             ; B470 E9 50
        sta  rT                              ; B472 85 09
        dey                                  ; B474 88
        lda  (rRU),y                         ; B475 B1 05
        sbc  #0                              ; B477 E9 00
        sta  rRX+1                           ; B479 85 02
        lda  rT                              ; B47B A5 09
        sta  rRX                             ; B47D 85 01
        tax                                  ; B47F AA
        clc                                  ; B480 18
        lda  rRU                             ; B481 A5 05
        adc  #2                              ; B483 69 02
        sta  rRU                             ; B485 85 05
        bcc  loc_B48B                        ; B487 90 02
        inc  rRU+1                           ; B489 E6 06
loc_B48B:
        txa                                  ; B48B 8A
        clc                                  ; B48C 18                   6FC1 STX <pending_text_vram
        lda  rRX                             ; B48D A5 01
        adc  #80                             ; B48F 69 50
        sta  pending_text_vram+1             ; B491 8D 67 2A
        lda  rRX+1                           ; B494 A5 02
        adc  #0                              ; B496 69 00
        sta  pending_text_vram               ; B498 8D 66 2A
        clc                                  ; B49B 18                   6FC3 STU <pending_text_ptr
        lda  rRU                             ; B49C A5 05
        adc  #80                             ; B49E 69 50
        sta  pending_text_ptr+1              ; B4A0 8D 65 2A
        lda  rRU+1                           ; B4A3 A5 06
        adc  #0                              ; B4A5 69 00
        sta  pending_text_ptr                ; B4A7 8D 64 2A
        rts                                  ; B4AA 60                   6FC5 RTS

; ---- Task 2
task_set_text_attr:
        ldx  rB                              ; B4AB A6 00                6FC6 STB <text_attr
        stx  text_attr                       ; B4AD 8E 60 2A
        rts                                  ; B4B0 60                   6FC8 RTS

; ---- Task 3
task_set_digit_attr:
        ldx  rB                              ; B4B1 A6 00                6FC9 STB <digit_attr
        stx  digit_attr                      ; B4B3 8E 61 2A
        rts                                  ; B4B6 60                   6FCB RTS

; ---- Task 4: add points entry B of table $BF83 to the score, update hi_score, redraw
task_add_score:
        lda  game_active                     ; B4B7 AD 1E 2A             6FCC LDA <game_active
        bne  loc_B4BF                        ; B4BA D0 03                6FCE BEQ loc_7030
        jmp  loc_B5F6                        ; B4BC 4C F6 B5
loc_B4BF:
        asl  rB                              ; B4BF 06 00                6FD0 LSLB
        ldx  #<(score_value_ptr_tbl-80)      ; B4C1 A2 19                6FD1 LDY #score_value_ptr_tbl   ; entry 0 points at variable_points in RAM, the rest at ROM values
        stx  rRY                             ; B4C3 86 03
        ldx  #>(score_value_ptr_tbl-80)      ; B4C5 A2 CD
        stx  rRY+1                           ; B4C7 86 04
        ldx  #<(stage_timer-80)              ; B4C9 A2 35                6FD5 LDX #stage_timer
        stx  rRX                             ; B4CB 86 01
        ldx  #>(stage_timer-80)              ; B4CD A2 2A
        stx  rRX+1                           ; B4CF 86 02
        tax                                  ; B4D1 AA                   6FD8 LDY B,Y
        lda  rB                              ; B4D2 A5 00
        clc                                  ; B4D4 18
        adc  #81                             ; B4D5 69 51
        tay                                  ; B4D7 A8
        txa                                  ; B4D8 8A
        lda  (rRY),y                         ; B4D9 B1 03
        sec                                  ; B4DB 38
        sbc  #80                             ; B4DC E9 50
        sta  rT                              ; B4DE 85 09
        dey                                  ; B4E0 88
        lda  (rRY),y                         ; B4E1 B1 03
        sbc  #0                              ; B4E3 E9 00
        sta  rRY+1                           ; B4E5 85 04
        lda  rT                              ; B4E7 A5 09
        sta  rRY                             ; B4E9 85 03
        ldx  rRX                             ; B4EB A6 01                6FDB LDA ,-X
        bne  loc_B4F1                        ; B4ED D0 02
        dec  rRX+1                           ; B4EF C6 02
loc_B4F1:
        dec  rRX                             ; B4F1 C6 01
        ldy  #80                             ; B4F3 A0 50
        lda  (rRX),y                         ; B4F5 B1 01
        ldx  rRY                             ; B4F7 A6 03                6FDD ADDA ,-Y
        bne  loc_B4FD                        ; B4F9 D0 02
        dec  rRY+1                           ; B4FB C6 04
loc_B4FD:
        dec  rRY                             ; B4FD C6 03
        ldy  #80                             ; B4FF A0 50
        sed                                  ; B501 F8
        clc                                  ; B502 18
        adc  (rRY),y                         ; B503 71 03
        cld                                  ; B505 D8
        ; 6FDF DAA  (no code needed here)
        ldy  #80                             ; B506 A0 50                6FE0 STA ,X
        sta  (rRX),y                         ; B508 91 01
        ldx  rRX                             ; B50A A6 01                6FE2 LDA ,-X
        bne  loc_B510                        ; B50C D0 02
        dec  rRX+1                           ; B50E C6 02
loc_B510:
        dec  rRX                             ; B510 C6 01
        ldy  #80                             ; B512 A0 50
        lda  (rRX),y                         ; B514 B1 01
        ldx  rRY                             ; B516 A6 03                6FE4 ADCA ,-Y
        bne  loc_B51C                        ; B518 D0 02
        dec  rRY+1                           ; B51A C6 04
loc_B51C:
        dec  rRY                             ; B51C C6 03
        ldy  #80                             ; B51E A0 50
        sed                                  ; B520 F8
        adc  (rRY),y                         ; B521 71 03
        cld                                  ; B523 D8
        ; 6FE6 DAA  (no code needed here)
        ldy  #80                             ; B524 A0 50                6FE7 STA ,X
        sta  (rRX),y                         ; B526 91 01
        ldx  rRX                             ; B528 A6 01                6FE9 LDA ,-X
        bne  loc_B52E                        ; B52A D0 02
        dec  rRX+1                           ; B52C C6 02
loc_B52E:
        dec  rRX                             ; B52E C6 01
        ldy  #80                             ; B530 A0 50
        lda  (rRX),y                         ; B532 B1 01
        ldx  rRY                             ; B534 A6 03                6FEB ADCA ,-Y
        bne  loc_B53A                        ; B536 D0 02
        dec  rRY+1                           ; B538 C6 04
loc_B53A:
        dec  rRY                             ; B53A C6 03
        ldy  #80                             ; B53C A0 50
        sed                                  ; B53E F8
        adc  (rRY),y                         ; B53F 71 03
        cld                                  ; B541 D8
        ; 6FED DAA  (no code needed here)
        ldy  #80                             ; B542 A0 50                6FEE STA ,X
        sta  (rRX),y                         ; B544 91 01
        ldx  rRX                             ; B546 A6 01                6FF0 LDA ,-X
        bne  loc_B54C                        ; B548 D0 02
        dec  rRX+1                           ; B54A C6 02
loc_B54C:
        dec  rRX                             ; B54C C6 01
        ldy  #80                             ; B54E A0 50
        lda  (rRX),y                         ; B550 B1 01
        ldx  rRY                             ; B552 A6 03                6FF2 ADCA ,-Y
        bne  loc_B558                        ; B554 D0 02
        dec  rRY+1                           ; B556 C6 04
loc_B558:
        dec  rRY                             ; B558 C6 03
        ldy  #80                             ; B55A A0 50
        sed                                  ; B55C F8
        adc  (rRY),y                         ; B55D 71 03
        cld                                  ; B55F D8
        ; 6FF4 DAA  (no code needed here)
        ldy  #80                             ; B560 A0 50                6FF5 STA ,X
        sta  (rRX),y                         ; B562 91 01
        ldy  #81                             ; B564 A0 51                6FF7 LDD ,X
        lda  (rRX),y                         ; B566 B1 01
        sta  rB                              ; B568 85 00
        dey                                  ; B56A 88
        lda  (rRX),y                         ; B56B B1 01
        cmp  hi_score                        ; B56D CD F0 2A             6FF9 CMPD <hi_score   ; new high score?
        bne  loc_B577                        ; B570 D0 05
        ldx  rB                              ; B572 A6 00
        cpx  hi_score+1                      ; B574 EC F1 2A
loc_B577:
        beq  loc_B57B                        ; B577 F0 02                6FFC BHI loc_7007
        bcs  loc_B592                        ; B579 B0 17
loc_B57B:
        bcc  loc_B5D3                        ; B57B 90 56                6FFE BCS loc_701C
        ldy  #83                             ; B57D A0 53                7000 LDD <<2,X
        lda  (rRX),y                         ; B57F B1 01
        sta  rB                              ; B581 85 00
        dey                                  ; B583 88
        lda  (rRX),y                         ; B584 B1 01
        cmp  hi_score_2                      ; B586 CD F2 2A             7002 CMPD <hi_score_2
        bne  loc_B590                        ; B589 D0 05
        ldx  rB                              ; B58B A6 00
        cpx  hi_score_2+1                    ; B58D EC F3 2A
loc_B590:
        bcc  loc_B5D3                        ; B590 90 41                7005 BCS loc_701C
loc_B592:
        ldx  #<(hi_score-80)                 ; B592 A2 A0                7007 LDU #hi_score
        stx  rRU                             ; B594 86 05
        ldx  #>(hi_score-80)                 ; B596 A2 2A
        stx  rRU+1                           ; B598 86 06
        ldy  #81                             ; B59A A0 51                700A LDD ,X
        lda  (rRX),y                         ; B59C B1 01
        sta  rB                              ; B59E 85 00
        dey                                  ; B5A0 88
        lda  (rRX),y                         ; B5A1 B1 01
        ldy  #80                             ; B5A3 A0 50                700C STD ,U
        sta  (rRU),y                         ; B5A5 91 05
        iny                                  ; B5A7 C8
        lda  rB                              ; B5A8 A5 00
        sta  (rRU),y                         ; B5AA 91 05
        ldy  #83                             ; B5AC A0 53                700E LDD <<2,X
        lda  (rRX),y                         ; B5AE B1 01
        sta  rB                              ; B5B0 85 00
        dey                                  ; B5B2 88
        lda  (rRX),y                         ; B5B3 B1 01
        ldy  #82                             ; B5B5 A0 52                7010 STD <<2,U
        sta  (rRU),y                         ; B5B7 91 05
        iny                                  ; B5B9 C8
        lda  rB                              ; B5BA A5 00
        sta  (rRU),y                         ; B5BC 91 05
        stz  rB                              ; B5BE 64 00                7012 LDB #$00
        ldx  #<(hi_score-80)                 ; B5C0 A2 A0                7014 LDU #hi_score
        stx  rRU                             ; B5C2 86 05
        ldx  #>(hi_score-80)                 ; B5C4 A2 2A
        stx  rRU+1                           ; B5C6 86 06
        ldx  #<(vram_3E20-80)                ; B5C8 A2 D0                7017 LDX #vram_3E20
        stx  rRX                             ; B5CA 86 01
        ldx  #>(vram_3E20-80)                ; B5CC A2 3D
        stx  rRX+1                           ; B5CE 86 02
        jsr  draw_score_6digits              ; B5D0 20 F7 B5             701A BSR draw_score_6digits
loc_B5D3:
        ldx  #<(vram_3F60-80)                ; B5D3 A2 10                701C LDX #vram_3F60
        stx  rRX                             ; B5D5 86 01
        ldx  #>(vram_3F60-80)                ; B5D7 A2 3F
        stx  rRX+1                           ; B5D9 86 02
        ldx  #<(score-80)                    ; B5DB A2 31                701F LDU #score
        stx  rRU                             ; B5DD 86 05
        ldx  #>(score-80)                    ; B5DF A2 2A
        stx  rRU+1                           ; B5E1 86 06
        stz  rB                              ; B5E3 64 00                7022 LDB #$00
        ldx  cur_player                      ; B5E5 AE 1C 2A             7024 TST <cur_player
        beq  loc_B5F4                        ; B5E8 F0 0A                7026 BEQ loc_702D
        ldx  #<(vram_3CE0-80)                ; B5EA A2 90                7028 LDX #vram_3CE0
        stx  rRX                             ; B5EC 86 01
        ldx  #>(vram_3CE0-80)                ; B5EE A2 3C
        stx  rRX+1                           ; B5F0 86 02
        stz  rB                              ; B5F2 64 00                702B LDB #$00
loc_B5F4:
        bra  draw_score_6digits              ; B5F4 80 01                702D JMP draw_score_6digits
loc_B5F6:
        rts                                  ; B5F6 60                   7030 RTS

; ---- U = 4 BCD bytes, X = video, B = attribute: low 6 digits, leading zeros skipped
draw_score_6digits:
        ldy  #80                             ; B5F7 A0 50                7031 TST ,U
        lda  (rRU),y                         ; B5F9 B1 05
        beq  loc_B600                        ; B5FB F0 03                7033 BNE loc_709E
        jmp  loc_B682                        ; B5FD 4C 82 B6
loc_B600:
        bra  loc_B620                        ; B600 80 1E                7035 BRA loc_7050

; ---- Same as draw_score_6digits for all 8 digits, blanking leading zeros with tile $10
draw_bcd_8digits:
        ldy  #80                             ; B602 A0 50                7037 LDA ,U
        lda  (rRU),y                         ; B604 B1 05
        lsr  a                               ; B606 4A                   7039 LSRA
        lsr  a                               ; B607 4A                   703A LSRA
        lsr  a                               ; B608 4A                   703B LSRA
        lsr  a                               ; B609 4A                   703C LSRA
        and  #$0F                            ; B60A 29 0F                703D ANDA #$0F
        bne  loc_B66C                        ; B60C D0 5E                703F BNE loc_708E
        lda  #$10                            ; B60E A9 10                7041 LDA #$10
        jsr  put_digit                       ; B610 20 C1 B6             7043 LBSR put_digit
        ldy  #80                             ; B613 A0 50                7046 LDA ,U
        lda  (rRU),y                         ; B615 B1 05
        and  #$0F                            ; B617 29 0F                7048 ANDA #$0F
        bne  loc_B679                        ; B619 D0 5E                704A BNE loc_7098
        lda  #$10                            ; B61B A9 10                704C LDA #$10
        jsr  put_digit                       ; B61D 20 C1 B6             704E BSR put_digit
loc_B620:
        ldy  #81                             ; B620 A0 51                7050 LDA <<1,U
        lda  (rRU),y                         ; B622 B1 05
        lsr  a                               ; B624 4A                   7052 LSRA
        lsr  a                               ; B625 4A                   7053 LSRA
        lsr  a                               ; B626 4A                   7054 LSRA
        lsr  a                               ; B627 4A                   7055 LSRA
        and  #$0F                            ; B628 29 0F                7056 ANDA #$0F
        bne  loc_B682                        ; B62A D0 56                7058 BNE loc_709E
        lda  #$10                            ; B62C A9 10                705A LDA #$10
        jsr  put_digit                       ; B62E 20 C1 B6             705C BSR put_digit
        ldy  #81                             ; B631 A0 51                705E LDA <<1,U
        lda  (rRU),y                         ; B633 B1 05
        and  #$0F                            ; B635 29 0F                7060 ANDA #$0F
        bne  loc_B68F                        ; B637 D0 56                7062 BNE loc_70A8
        lda  #$10                            ; B639 A9 10                7064 LDA #$10
        jsr  put_digit                       ; B63B 20 C1 B6             7066 BSR put_digit
        ldy  #82                             ; B63E A0 52                7068 LDA <<2,U
        lda  (rRU),y                         ; B640 B1 05
        lsr  a                               ; B642 4A                   706A LSRA
        lsr  a                               ; B643 4A                   706B LSRA
        lsr  a                               ; B644 4A                   706C LSRA
        lsr  a                               ; B645 4A                   706D LSRA
        and  #$0F                            ; B646 29 0F                706E ANDA #$0F
        bne  loc_B698                        ; B648 D0 4E                7070 BNE loc_70AE
        lda  #$10                            ; B64A A9 10                7072 LDA #$10
        jsr  put_digit                       ; B64C 20 C1 B6             7074 BSR put_digit
        ldy  #82                             ; B64F A0 52                7076 LDA <<2,U
        lda  (rRU),y                         ; B651 B1 05
        and  #$0F                            ; B653 29 0F                7078 ANDA #$0F
        bne  loc_B6A5                        ; B655 D0 4E                707A BNE loc_70B8
        lda  #$10                            ; B657 A9 10                707C LDA #$10
        jsr  put_digit                       ; B659 20 C1 B6             707E BSR put_digit
        ldy  #83                             ; B65C A0 53                7080 LDA <<3,U
        lda  (rRU),y                         ; B65E B1 05
        lsr  a                               ; B660 4A                   7082 LSRA
        lsr  a                               ; B661 4A                   7083 LSRA
        lsr  a                               ; B662 4A                   7084 LSRA
        lsr  a                               ; B663 4A                   7085 LSRA
        and  #$0F                            ; B664 29 0F                7086 ANDA #$0F
        bne  loc_B6AE                        ; B666 D0 46                7088 BNE loc_70BE
        lda  #$10                            ; B668 A9 10                708A LDA #$10
        bra  loc_B6B8                        ; B66A 80 4C                708C BRA loc_70C6
loc_B66C:
        ldy  #80                             ; B66C A0 50                708E LDA ,U
        lda  (rRU),y                         ; B66E B1 05
        lsr  a                               ; B670 4A                   7090 LSRA
        lsr  a                               ; B671 4A                   7091 LSRA
        lsr  a                               ; B672 4A                   7092 LSRA
        lsr  a                               ; B673 4A                   7093 LSRA
        and  #$0F                            ; B674 29 0F                7094 ANDA #$0F
        jsr  put_digit                       ; B676 20 C1 B6             7096 BSR put_digit
loc_B679:
        ldy  #80                             ; B679 A0 50                7098 LDA ,U
        lda  (rRU),y                         ; B67B B1 05
        and  #$0F                            ; B67D 29 0F                709A ANDA #$0F
        jsr  put_digit                       ; B67F 20 C1 B6             709C BSR put_digit
loc_B682:
        ldy  #81                             ; B682 A0 51                709E LDA <<1,U
        lda  (rRU),y                         ; B684 B1 05
        lsr  a                               ; B686 4A                   70A0 LSRA
        lsr  a                               ; B687 4A                   70A1 LSRA
        lsr  a                               ; B688 4A                   70A2 LSRA
        lsr  a                               ; B689 4A                   70A3 LSRA
        and  #$0F                            ; B68A 29 0F                70A4 ANDA #$0F
        jsr  put_digit                       ; B68C 20 C1 B6             70A6 BSR put_digit
loc_B68F:
        ldy  #81                             ; B68F A0 51                70A8 LDA <<1,U
        lda  (rRU),y                         ; B691 B1 05
        and  #$0F                            ; B693 29 0F                70AA ANDA #$0F
        jsr  put_digit                       ; B695 20 C1 B6             70AC BSR put_digit
loc_B698:
        ldy  #82                             ; B698 A0 52                70AE LDA <<2,U
        lda  (rRU),y                         ; B69A B1 05
        lsr  a                               ; B69C 4A                   70B0 LSRA
        lsr  a                               ; B69D 4A                   70B1 LSRA
        lsr  a                               ; B69E 4A                   70B2 LSRA
        lsr  a                               ; B69F 4A                   70B3 LSRA
        and  #$0F                            ; B6A0 29 0F                70B4 ANDA #$0F
        jsr  put_digit                       ; B6A2 20 C1 B6             70B6 BSR put_digit
loc_B6A5:
        ldy  #82                             ; B6A5 A0 52                70B8 LDA <<2,U
        lda  (rRU),y                         ; B6A7 B1 05
        and  #$0F                            ; B6A9 29 0F                70BA ANDA #$0F
        jsr  put_digit                       ; B6AB 20 C1 B6             70BC BSR put_digit
loc_B6AE:
        ldy  #83                             ; B6AE A0 53                70BE LDA <<3,U
        lda  (rRU),y                         ; B6B0 B1 05
        lsr  a                               ; B6B2 4A                   70C0 LSRA
        lsr  a                               ; B6B3 4A                   70C1 LSRA
        lsr  a                               ; B6B4 4A                   70C2 LSRA
        lsr  a                               ; B6B5 4A                   70C3 LSRA
        and  #$0F                            ; B6B6 29 0F                70C4 ANDA #$0F
loc_B6B8:
        jsr  put_digit                       ; B6B8 20 C1 B6             70C6 BSR put_digit
        ldy  #83                             ; B6BB A0 53                70C8 LDA <<3,U
        lda  (rRU),y                         ; B6BD B1 05
        and  #$0F                            ; B6BF 29 0F                70CA ANDA #$0F

; ---- Write tile A, attribute B, advance one character cell (X - $20)
put_digit:
        ldy  #80                             ; B6C1 A0 50                70CC STB >-$400,X
        tax                                  ; B6C3 AA
        lda  rB                              ; B6C4 A5 00
        phx                                  ; B6C6 DA
        jsr  vput4X                          ; B6C7 20 29 E5
        plx                                  ; B6CA FA
        sax                                  ; B6CB 22
        ldy  #80                             ; B6CC A0 50                70D0 STA ,X
        jsr  vputX                           ; B6CE 20 F6 E4
        tax                                  ; B6D1 AA                   70D2 LEAX <-$20,X
        sec                                  ; B6D2 38
        lda  rRX                             ; B6D3 A5 01
        sbc  #32                             ; B6D5 E9 20
        sta  rRX                             ; B6D7 85 01
        bcs  loc_B6DD                        ; B6D9 B0 02
        dec  rRX+1                           ; B6DB C6 02
loc_B6DD:
        txa                                  ; B6DD 8A
        rts                                  ; B6DE 60                   70D5 RTS

; ---- Task 5: B = 0 all, 1 player in turn, 2 other player (4th table entry $70F5 = hi score)
task_reset_score:
        asl  rB                              ; B6DF 06 00                70D6 LSLB
        ldx  #<(score_clear_tbl-80)          ; B6E1 A2 5D                70D7 LDY #score_clear_tbl
        stx  rRY                             ; B6E3 86 03
        ldx  #>(score_clear_tbl-80)          ; B6E5 A2 CD
        stx  rRY+1                           ; B6E7 86 04
        lda  rB                              ; B6E9 A5 00                70DB JMP [B,Y]
        clc                                  ; B6EB 18
        adc  #80                             ; B6EC 69 50
        tay                                  ; B6EE A8
        lda  (rRY),y                         ; B6EF B1 03
        sta  rJ+1                            ; B6F1 85 0C
        iny                                  ; B6F3 C8
        lda  (rRY),y                         ; B6F4 B1 03
        sta  rJ                              ; B6F6 85 0B
        jmp  (rJ+$2000)                      ; B6F8 6C 0B 20
reset_current_score:
        ldx  #<(score-80)                    ; B6FB A2 31                70DD LDX #score
        stx  rRX                             ; B6FD 86 01
        ldx  #>(score-80)                    ; B6FF A2 2A
        stx  rRX+1                           ; B701 86 02
        ldx  cur_player                      ; B703 AE 1C 2A             70E0 TST <cur_player
        beq  loc_B710                        ; B706 F0 08                70E2 BEQ loc_70E7
        ldx  #<(other_score_end-80)          ; B708 A2 7C                70E4 LDX #other_score_end   ; original slip, harmless (block is re-initialised right after): $2BCC is 3 bytes past the swapped score copy at other_player_score
        stx  rRX                             ; B70A 86 01
        ldx  #>(other_score_end-80)          ; B70C A2 2B
        stx  rRX+1                           ; B70E 86 02
loc_B710:
        bra  clear_4_bytes                   ; B710 80 29                70E7 BRA clear_4_bytes
reset_other_score:
        ldx  #<(other_score_end-80)          ; B712 A2 7C                70E9 LDX #other_score_end
        stx  rRX                             ; B714 86 01
        ldx  #>(other_score_end-80)          ; B716 A2 2B
        stx  rRX+1                           ; B718 86 02
        ldx  cur_player                      ; B71A AE 1C 2A             70EC TST <cur_player
        beq  loc_B727                        ; B71D F0 08                70EE BEQ loc_70F3
        ldx  #<(score-80)                    ; B71F A2 31                70F0 LDX #score
        stx  rRX                             ; B721 86 01
        ldx  #>(score-80)                    ; B723 A2 2A
        stx  rRX+1                           ; B725 86 02
loc_B727:
        bra  clear_4_bytes                   ; B727 80 12                70F3 BRA clear_4_bytes
reset_hi_score:
        ldx  #<(hi_score-80)                 ; B729 A2 A0                70F5 LDX #hi_score
        stx  rRX                             ; B72B 86 01
        ldx  #>(hi_score-80)                 ; B72D A2 2A
        stx  rRX+1                           ; B72F 86 02
        bra  clear_4_bytes                   ; B731 80 08                70F8 BRA clear_4_bytes
reset_all_scores:
        jsr  reset_current_score             ; B733 20 FB B6             70FA BSR reset_current_score
        jsr  reset_other_score               ; B736 20 12 B7             70FC BSR reset_other_score
        bra  reset_hi_score                  ; B739 80 EE                70FE BRA reset_hi_score
clear_4_bytes:
        ldy  #80                             ; B73B A0 50                7100 CLR ,X+
        cla                                  ; B73D 62
        sta  (rRX),y                         ; B73E 91 01
        inc  rRX                             ; B740 E6 01
        bne  loc_B746                        ; B742 D0 02
        inc  rRX+1                           ; B744 E6 02
loc_B746:
        ldy  #80                             ; B746 A0 50                7102 CLR ,X+
        cla                                  ; B748 62
        sta  (rRX),y                         ; B749 91 01
        inc  rRX                             ; B74B E6 01
        bne  loc_B751                        ; B74D D0 02
        inc  rRX+1                           ; B74F E6 02
loc_B751:
        ldy  #80                             ; B751 A0 50                7104 CLR ,X+
        cla                                  ; B753 62
        sta  (rRX),y                         ; B754 91 01
        inc  rRX                             ; B756 E6 01
        bne  loc_B75C                        ; B758 D0 02
        inc  rRX+1                           ; B75A E6 02
loc_B75C:
        ldy  #80                             ; B75C A0 50                7106 CLR ,X
        cla                                  ; B75E 62
        sta  (rRX),y                         ; B75F 91 01
        rts                                  ; B761 60                   7108 RTS

; ---- Task 6: B = 0 all scores, 1 player 1, 2 player 2, 3 hi score
task_draw_score:
        ldx  rB                              ; B762 A6 00                7109 TSTB
        beq  loc_B773                        ; B764 F0 0D                710A BEQ loc_7114
        ldx  rB                              ; B766 A6 00                710C CMPB #$02
        cpx  #$02                            ; B768 E0 02
        bcc  loc_B7D1                        ; B76A 90 65                710E BCS loc_7142
        bne  loc_B771                        ; B76C D0 03                7110 BEQ loc_7155
        jmp  loc_B7F7                        ; B76E 4C F7 B7
loc_B771:
        bra  loc_B7B8                        ; B771 80 45                7112 BRA loc_7136
loc_B773:
        ldx  #<(score-80)                    ; B773 A2 31                7114 LDU #score
        stx  rRU                             ; B775 86 05
        ldx  #>(score-80)                    ; B777 A2 2A
        stx  rRU+1                           ; B779 86 06
        ldx  cur_player                      ; B77B AE 1C 2A             7117 TST <cur_player
        beq  loc_B788                        ; B77E F0 08                7119 BEQ loc_711E
        ldx  #<(other_score_end-80)          ; B780 A2 7C                711B LDU #other_score_end   ; same slip as at $70E4; task 6 is never posted, so this never shows
        stx  rRU                             ; B782 86 05
        ldx  #>(other_score_end-80)          ; B784 A2 2B
        stx  rRU+1                           ; B786 86 06
loc_B788:
        ldx  #<(vram_3F60-80)                ; B788 A2 10                711E LDX #vram_3F60
        stx  rRX                             ; B78A 86 01
        ldx  #>(vram_3F60-80)                ; B78C A2 3F
        stx  rRX+1                           ; B78E 86 02
        ldx  digit_attr                      ; B790 AE 61 2A             7121 LDB <digit_attr
        stx  rB                              ; B793 86 00
        jsr  draw_bcd_8digits                ; B795 20 02 B6             7123 LBSR draw_bcd_8digits
        ldx  #<(score-80)                    ; B798 A2 31                7126 LDU #score
        stx  rRU                             ; B79A 86 05
        ldx  #>(score-80)                    ; B79C A2 2A
        stx  rRU+1                           ; B79E 86 06
        ldx  cur_player                      ; B7A0 AE 1C 2A             7129 TST <cur_player
        bne  loc_B7AD                        ; B7A3 D0 08                712B BNE loc_7130
        ldx  #<(other_score_end-80)          ; B7A5 A2 7C                712D LDU #other_score_end
        stx  rRU                             ; B7A7 86 05
        ldx  #>(other_score_end-80)          ; B7A9 A2 2B
        stx  rRU+1                           ; B7AB 86 06
loc_B7AD:
        ldx  #<(vram_3CE0-80)                ; B7AD A2 90                7130 LDX #vram_3CE0
        stx  rRX                             ; B7AF 86 01
        ldx  #>(vram_3CE0-80)                ; B7B1 A2 3C
        stx  rRX+1                           ; B7B3 86 02
        jsr  draw_bcd_8digits                ; B7B5 20 02 B6             7133 LBSR draw_bcd_8digits
loc_B7B8:
        ldx  #<(hi_score-80)                 ; B7B8 A2 A0                7136 LDU #hi_score
        stx  rRU                             ; B7BA 86 05
        ldx  #>(hi_score-80)                 ; B7BC A2 2A
        stx  rRU+1                           ; B7BE 86 06
        ldx  #<(vram_3E20-80)                ; B7C0 A2 D0                7139 LDX #vram_3E20
        stx  rRX                             ; B7C2 86 01
        ldx  #>(vram_3E20-80)                ; B7C4 A2 3D
        stx  rRX+1                           ; B7C6 86 02
        ldx  digit_attr                      ; B7C8 AE 61 2A             713C LDB <digit_attr
        stx  rB                              ; B7CB 86 00
        jsr  draw_bcd_8digits                ; B7CD 20 02 B6             713E JSR draw_bcd_8digits
        rts                                  ; B7D0 60                   7141 RTS
loc_B7D1:
        ldx  #<(score-80)                    ; B7D1 A2 31                7142 LDU #score
        stx  rRU                             ; B7D3 86 05
        ldx  #>(score-80)                    ; B7D5 A2 2A
        stx  rRU+1                           ; B7D7 86 06
        ldx  cur_player                      ; B7D9 AE 1C 2A             7145 TST <cur_player
        beq  loc_B7E6                        ; B7DC F0 08                7147 BEQ loc_714C
        ldx  #<(other_score_end-80)          ; B7DE A2 7C                7149 LDU #other_score_end
        stx  rRU                             ; B7E0 86 05
        ldx  #>(other_score_end-80)          ; B7E2 A2 2B
        stx  rRU+1                           ; B7E4 86 06
loc_B7E6:
        ldx  #<(vram_3F60-80)                ; B7E6 A2 10                714C LDX #vram_3F60
        stx  rRX                             ; B7E8 86 01
        ldx  #>(vram_3F60-80)                ; B7EA A2 3F
        stx  rRX+1                           ; B7EC 86 02
        ldx  digit_attr                      ; B7EE AE 61 2A             714F LDB <digit_attr
        stx  rB                              ; B7F1 86 00
        jsr  draw_bcd_8digits                ; B7F3 20 02 B6             7151 JSR draw_bcd_8digits
        rts                                  ; B7F6 60                   7154 RTS
loc_B7F7:
        ldx  #<(score-80)                    ; B7F7 A2 31                7155 LDU #score
        stx  rRU                             ; B7F9 86 05
        ldx  #>(score-80)                    ; B7FB A2 2A
        stx  rRU+1                           ; B7FD 86 06
        ldx  cur_player                      ; B7FF AE 1C 2A             7158 TST <cur_player
        bne  loc_B80C                        ; B802 D0 08                715A BNE loc_715F
        ldx  #<(other_score_end-80)          ; B804 A2 7C                715C LDU #other_score_end
        stx  rRU                             ; B806 86 05
        ldx  #>(other_score_end-80)          ; B808 A2 2B
        stx  rRU+1                           ; B80A 86 06
loc_B80C:
        ldx  #<(vram_3CE0-80)                ; B80C A2 90                715F LDX #vram_3CE0
        stx  rRX                             ; B80E 86 01
        ldx  #>(vram_3CE0-80)                ; B810 A2 3C
        stx  rRX+1                           ; B812 86 02
        ldx  digit_attr                      ; B814 AE 61 2A             7162 LDB <digit_attr
        stx  rB                              ; B817 86 00
        jsr  draw_bcd_8digits                ; B819 20 02 B6             7164 JSR draw_bcd_8digits
        rts                                  ; B81C 60                   7167 RTS

; ---- String B of table $BFFF (video address, attribute, text); B bit 7 = erase
print_attr_string:
        ldx  #<(cmsg_ptr_tbl-80)             ; B81D A2 95                7207 LDX #cmsg_ptr_tbl
        stx  rRX                             ; B81F 86 01
        ldx  #>(cmsg_ptr_tbl-80)             ; B821 A2 CD
        stx  rRX+1                           ; B823 86 02
        asl  rB                              ; B825 06 00                720A LSLB
        bcs  loc_B8A5                        ; B827 B0 7C                720B BCS loc_722D
        tax                                  ; B829 AA                   720D LDU B,X
        lda  rB                              ; B82A A5 00
        clc                                  ; B82C 18
        adc  #81                             ; B82D 69 51
        tay                                  ; B82F A8
        txa                                  ; B830 8A
        lda  (rRX),y                         ; B831 B1 01
        sec                                  ; B833 38
        sbc  #80                             ; B834 E9 50
        sta  rRU                             ; B836 85 05
        dey                                  ; B838 88
        lda  (rRX),y                         ; B839 B1 01
        sbc  #0                              ; B83B E9 00
        sta  rRU+1                           ; B83D 85 06
loc_B83F:
        ldy  #81                             ; B83F A0 51                720F LDX ,U++
        lda  (rRU),y                         ; B841 B1 05
        sec                                  ; B843 38
        sbc  #80                             ; B844 E9 50
        sta  rT                              ; B846 85 09
        dey                                  ; B848 88
        lda  (rRU),y                         ; B849 B1 05
        sbc  #0                              ; B84B E9 00
        sta  rRX+1                           ; B84D 85 02
        lda  rT                              ; B84F A5 09
        sta  rRX                             ; B851 85 01
        tax                                  ; B853 AA
        clc                                  ; B854 18
        lda  rRU                             ; B855 A5 05
        adc  #2                              ; B857 69 02
        sta  rRU                             ; B859 85 05
        bcc  loc_B85F                        ; B85B 90 02
        inc  rRU+1                           ; B85D E6 06
loc_B85F:
        txa                                  ; B85F 8A
        ldy  #80                             ; B860 A0 50                7211 LDB ,U+
        lda  (rRU),y                         ; B862 B1 05
        sta  rB                              ; B864 85 00
        inc  rRU                             ; B866 E6 05
        bne  loc_B86C                        ; B868 D0 02
        inc  rRU+1                           ; B86A E6 06
loc_B86C:
        ldy  #80                             ; B86C A0 50                7213 LDA ,U+
        lda  (rRU),y                         ; B86E B1 05
        inc  rRU                             ; B870 E6 05
        bne  loc_B876                        ; B872 D0 02
        inc  rRU+1                           ; B874 E6 06
loc_B876:
        ora  #0                              ; B876 09 00
        beq  loc_B895                        ; B878 F0 1B                7215 BEQ loc_7227
        cmp  #$3F                            ; B87A C9 3F                7217 CMPA #$3F
        beq  loc_B8A4                        ; B87C F0 26                7219 BEQ loc_722C
        cmp  #$2F                            ; B87E C9 2F                721B CMPA #$2F
        beq  loc_B83F                        ; B880 F0 BD                721D BEQ loc_720F
        sec                                  ; B882 38                   721F SUBA #$30
        sbc  #$30                            ; B883 E9 30
        ldy  #80                             ; B885 A0 50                7221 STA ,X
        jsr  vputX                           ; B887 20 F6 E4
        ldy  #80                             ; B88A A0 50                7223 STB >-$400,X
        tax                                  ; B88C AA
        lda  rB                              ; B88D A5 00
        phx                                  ; B88F DA
        jsr  vput4X                          ; B890 20 29 E5
        plx                                  ; B893 FA
        sax                                  ; B894 22
loc_B895:
        tax                                  ; B895 AA                   7227 LEAX <-$20,X
        sec                                  ; B896 38
        lda  rRX                             ; B897 A5 01
        sbc  #32                             ; B899 E9 20
        sta  rRX                             ; B89B 85 01
        bcs  loc_B8A1                        ; B89D B0 02
        dec  rRX+1                           ; B89F C6 02
loc_B8A1:
        txa                                  ; B8A1 8A
        bra  loc_B86C                        ; B8A2 80 C8                722A BRA loc_7213
loc_B8A4:
        rts                                  ; B8A4 60                   722C RTS
loc_B8A5:
        tax                                  ; B8A5 AA                   722D LDU B,X
        lda  rB                              ; B8A6 A5 00
        clc                                  ; B8A8 18
        adc  #81                             ; B8A9 69 51
        tay                                  ; B8AB A8
        txa                                  ; B8AC 8A
        lda  (rRX),y                         ; B8AD B1 01
        sec                                  ; B8AF 38
        sbc  #80                             ; B8B0 E9 50
        sta  rRU                             ; B8B2 85 05
        dey                                  ; B8B4 88
        lda  (rRX),y                         ; B8B5 B1 01
        sbc  #0                              ; B8B7 E9 00
        sta  rRU+1                           ; B8B9 85 06
loc_B8BB:
        ldy  #81                             ; B8BB A0 51                722F LDX ,U++
        lda  (rRU),y                         ; B8BD B1 05
        sec                                  ; B8BF 38
        sbc  #80                             ; B8C0 E9 50
        sta  rT                              ; B8C2 85 09
        dey                                  ; B8C4 88
        lda  (rRU),y                         ; B8C5 B1 05
        sbc  #0                              ; B8C7 E9 00
        sta  rRX+1                           ; B8C9 85 02
        lda  rT                              ; B8CB A5 09
        sta  rRX                             ; B8CD 85 01
        tax                                  ; B8CF AA
        clc                                  ; B8D0 18
        lda  rRU                             ; B8D1 A5 05
        adc  #2                              ; B8D3 69 02
        sta  rRU                             ; B8D5 85 05
        bcc  loc_B8DB                        ; B8D7 90 02
        inc  rRU+1                           ; B8D9 E6 06
loc_B8DB:
        txa                                  ; B8DB 8A
        ldy  #80                             ; B8DC A0 50                7231 LDB ,U+
        lda  (rRU),y                         ; B8DE B1 05
        sta  rB                              ; B8E0 85 00
        inc  rRU                             ; B8E2 E6 05
        bne  loc_B8E8                        ; B8E4 D0 02
        inc  rRU+1                           ; B8E6 E6 06
loc_B8E8:
        ldy  #80                             ; B8E8 A0 50                7233 LDA ,U+
        lda  (rRU),y                         ; B8EA B1 05
        inc  rRU                             ; B8EC E6 05
        bne  loc_B8F2                        ; B8EE D0 02
        inc  rRU+1                           ; B8F0 E6 06
loc_B8F2:
        ora  #0                              ; B8F2 09 00
        beq  loc_B910                        ; B8F4 F0 1A                7235 BEQ loc_7247
        cmp  #$3F                            ; B8F6 C9 3F                7237 CMPA #$3F
        beq  loc_B8A4                        ; B8F8 F0 AA                7239 BEQ loc_722C
        cmp  #$2F                            ; B8FA C9 2F                723B CMPA #$2F
        beq  loc_B8BB                        ; B8FC F0 BD                723D BEQ loc_722F
        lda  #$10                            ; B8FE A9 10                723F LDA #$10
        ldy  #80                             ; B900 A0 50                7241 STA ,X
        jsr  vputX                           ; B902 20 F6 E4
        ldy  #80                             ; B905 A0 50                7243 STB >-$400,X
        tax                                  ; B907 AA
        lda  rB                              ; B908 A5 00
        phx                                  ; B90A DA
        jsr  vput4X                          ; B90B 20 29 E5
        plx                                  ; B90E FA
        sax                                  ; B90F 22
loc_B910:
        tax                                  ; B910 AA                   7247 LEAX <-$20,X
        sec                                  ; B911 38
        lda  rRX                             ; B912 A5 01
        sbc  #32                             ; B914 E9 20
        sta  rRX                             ; B916 85 01
        bcs  loc_B91C                        ; B918 B0 02
        dec  rRX+1                           ; B91A C6 02
loc_B91C:
        txa                                  ; B91C 8A
        bra  loc_B8E8                        ; B91D 80 C9                724A BRA loc_7233

; ---- Write 9 fixed tiles from $C0C0 downwards from $3D83 ("DAMAGE 123 OUT" gauge, right to left)
draw_hud_column:
        ldx  #<(vram_3D83-80)                ; B91F A2 33                724C LDX #vram_3D83
        stx  rRX                             ; B921 86 01
        ldx  #>(vram_3D83-80)                ; B923 A2 3D
        stx  rRX+1                           ; B925 86 02
        ldx  #<(status_column_tiles-80)      ; B927 A2 56                724F LDY #status_column_tiles
        stx  rRY                             ; B929 86 03
        ldx  #>(status_column_tiles-80)      ; B92B A2 CE
        stx  rRY+1                           ; B92D 86 04
        stz  rB                              ; B92F 64 00                7253 CLRB
        lda  #$09                            ; B931 A9 09                7254 LDA #$09
        sta  tmp_50                          ; B933 8D 50 2A             7256 STA <tmp_50
loc_B936:
        ldy  #80                             ; B936 A0 50                7258 LDA ,Y+
        lda  (rRY),y                         ; B938 B1 03
        inc  rRY                             ; B93A E6 03
        bne  loc_B940                        ; B93C D0 02
        inc  rRY+1                           ; B93E E6 04
loc_B940:
        ldy  #80                             ; B940 A0 50                725A STA ,X
        jsr  vputX                           ; B942 20 F6 E4
        ldy  #80                             ; B945 A0 50                725C STB >-$400,X
        tax                                  ; B947 AA
        lda  rB                              ; B948 A5 00
        phx                                  ; B94A DA
        jsr  vput4X                          ; B94B 20 29 E5
        plx                                  ; B94E FA
        sax                                  ; B94F 22
        tax                                  ; B950 AA                   7260 LEAX <$20,X
        clc                                  ; B951 18
        lda  rRX                             ; B952 A5 01
        adc  #32                             ; B954 69 20
        sta  rRX                             ; B956 85 01
        bcc  loc_B95C                        ; B958 90 02
        inc  rRX+1                           ; B95A E6 02
loc_B95C:
        txa                                  ; B95C 8A
        dec  tmp_50                          ; B95D CE 50 2A             7263 DEC <tmp_50
        bne  loc_B936                        ; B960 D0 D4                7265 BNE loc_7258
        rts                                  ; B962 60                   7267 RTS

; ---- Tasks 9 and 11: show spare lives as icons; more than 4 shows one icon and a number
task_draw_lives:
        ldx  #<(vram_3FA2-80)                ; B963 A2 52                72E1 LDX #vram_3FA2
        stx  rRX                             ; B965 86 01
        ldx  #>(vram_3FA2-80)                ; B967 A2 3F
        stx  rRX+1                           ; B969 86 02
        ldx  #$08                            ; B96B A2 08                72E4 LDB #$08
        stx  rB                              ; B96D 86 00
        ldx  rB                              ; B96F A6 00                72E6 PSHS B
        phx                                  ; B971 DA
        ldx  #<($1010)                       ; B972 A2 10                72E8 LDD #$1010
        stx  rB                              ; B974 86 00
        lda  #>($1010)                       ; B976 A9 10
loc_B978:
        ldy  #80                             ; B978 A0 50                72EB STD ,X
        jsr  vputX                           ; B97A 20 F6 E4
        ldy  #81                             ; B97D A0 51
        tax                                  ; B97F AA
        lda  rB                              ; B980 A5 00
        phx                                  ; B982 DA
        jsr  vputX                           ; B983 20 F6 E4
        plx                                  ; B986 FA
        sax                                  ; B987 22
        tax                                  ; B988 AA                   72ED LEAX <-$20,X
        sec                                  ; B989 38
        lda  rRX                             ; B98A A5 01
        sbc  #32                             ; B98C E9 20
        sta  rRX                             ; B98E 85 01
        bcs  loc_B994                        ; B990 B0 02
        dec  rRX+1                           ; B992 C6 02
loc_B994:
        txa                                  ; B994 8A
        tsx                                  ; B995 BA                   72F0 DEC ,S
        dec  $2101+0,x                       ; B996 DE 01 21
        bne  loc_B978                        ; B999 D0 DD                72F2 BNE loc_72EB
        plx                                  ; B99B FA                   72F4 LEAS <<1,S
        ldx  lives                           ; B99C AE 78 2A             72F6 LDB <lives   ; the life in play is not counted
        stx  rB                              ; B99F 86 00
        ldx  rB                              ; B9A1 A6 00                72F8 CMPB #$01
        cpx  #$01                            ; B9A3 E0 01
        bcc  loc_BA0E                        ; B9A5 90 67                72FA BLS loc_7329
        beq  loc_BA0E                        ; B9A7 F0 65
        dec  rB                              ; B9A9 C6 00                72FC DECB
        ldx  rB                              ; B9AB A6 00                72FD CMPB #$04
        cpx  #$04                            ; B9AD E0 04
        beq  loc_B9B3                        ; B9AF F0 02                72FF BHI loc_730E
        bcs  loc_B9CB                        ; B9B1 B0 18
loc_B9B3:
        ldx  rB                              ; B9B3 A6 00                7301 PSHS B
        phx                                  ; B9B5 DA
        ldx  #<(vram_3FA2-80)                ; B9B6 A2 52                7303 LDX #vram_3FA2
        stx  rRX                             ; B9B8 86 01
        ldx  #>(vram_3FA2-80)                ; B9BA A2 3F
        stx  rRX+1                           ; B9BC 86 02
loc_B9BE:
        jsr  draw_life_icon                  ; B9BE 20 0F BA             7306 BSR draw_life_icon
        tsx                                  ; B9C1 BA                   7308 DEC ,S
        dec  $2101+0,x                       ; B9C2 DE 01 21
        bne  loc_B9BE                        ; B9C5 D0 F7                730A BNE loc_7306
        plx                                  ; B9C7 FA                   730C PULS B,PC
        stx  rB                              ; B9C8 86 00
        rts                                  ; B9CA 60
loc_B9CB:
        ldx  #<(vram_3FA2-80)                ; B9CB A2 52                730E LDX #vram_3FA2
        stx  rRX                             ; B9CD 86 01
        ldx  #>(vram_3FA2-80)                ; B9CF A2 3F
        stx  rRX+1                           ; B9D1 86 02
        jsr  draw_life_icon                  ; B9D3 20 0F BA             7311 BSR draw_life_icon
        lda  digit_attr                      ; B9D6 AD 61 2A             7313 LDA <digit_attr
        ldx  rRU                             ; B9D9 A6 05                7315 PSHS U,Y,A
        phx                                  ; B9DB DA
        ldx  rRU+1                           ; B9DC A6 06
        phx                                  ; B9DE DA
        ldx  rRY                             ; B9DF A6 03
        phx                                  ; B9E1 DA
        ldx  rRY+1                           ; B9E2 A6 04
        phx                                  ; B9E4 DA
        pha                                  ; B9E5 48
        lda  #$00                            ; B9E6 A9 00                7317 LDA #$00
        sta  digit_attr                      ; B9E8 8D 61 2A             7319 STA <digit_attr
        ldx  #<(vram_3F62-80)                ; B9EB A2 12                731B LDX #vram_3F62
        stx  rRX                             ; B9ED 86 01
        ldx  #>(vram_3F62-80)                ; B9EF A2 3F
        stx  rRX+1                           ; B9F1 86 02
        ldx  lives                           ; B9F3 AE 78 2A             731E LDB <lives
        stx  rB                              ; B9F6 86 00
        dec  rB                              ; B9F8 C6 00                7320 DECB
        cla                                  ; B9FA 62                   7321 CLRA
        jsr  draw_number                     ; B9FB 20 E0 E6             7322 JSR draw_number
        pla                                  ; B9FE 68                   7325 PULS A,Y,U
        plx                                  ; B9FF FA
        stx  rRY+1                           ; BA00 86 04
        plx                                  ; BA02 FA
        stx  rRY                             ; BA03 86 03
        plx                                  ; BA05 FA
        stx  rRU+1                           ; BA06 86 06
        plx                                  ; BA08 FA
        stx  rRU                             ; BA09 86 05
        sta  digit_attr                      ; BA0B 8D 61 2A             7327 STA <digit_attr
loc_BA0E:
        rts                                  ; BA0E 60                   7329 RTS

; ---- One 2x2-tile icon at X (tiles $30 $40 / $31 $41)
draw_life_icon:
        ldx  #<($3040-80)                    ; BA0F A2 F0                732A LDY #$3040
        stx  rRY                             ; BA11 86 03
        ldx  #>($3040-80)                    ; BA13 A2 2F
        stx  rRY+1                           ; BA15 86 04
        stz  rB                              ; BA17 64 00                732E LDD #$0000
        lda  #>($0000)                       ; BA19 A9 00
        jsr  put_life_icon_column            ; BA1B 20 2A BA             7331 BSR put_life_icon_column
        ldx  #<($3141-80)                    ; BA1E A2 F1                7333 LDY #$3141
        stx  rRY                             ; BA20 86 03
        ldx  #>($3141-80)                    ; BA22 A2 30
        stx  rRY+1                           ; BA24 86 04
        stz  rB                              ; BA26 64 00                7337 LDD #$0000
        lda  #>($0000)                       ; BA28 A9 00
put_life_icon_column:
        jsr  vputYX                          ; BA2A 20 BD E5             733A STY ,X
        ldy  #80                             ; BA2D A0 50                733D STD >-$400,X
        jsr  vput4X                          ; BA2F 20 29 E5
        ldy  #81                             ; BA32 A0 51
        tax                                  ; BA34 AA
        lda  rB                              ; BA35 A5 00
        phx                                  ; BA37 DA
        jsr  vput4X                          ; BA38 20 29 E5
        plx                                  ; BA3B FA
        sax                                  ; BA3C 22
        tax                                  ; BA3D AA                   7341 LEAX <-$20,X
        sec                                  ; BA3E 38
        lda  rRX                             ; BA3F A5 01
        sbc  #32                             ; BA41 E9 20
        sta  rRX                             ; BA43 85 01
        bcs  loc_BA49                        ; BA45 B0 02
        dec  rRX+1                           ; BA47 C6 02
loc_BA49:
        txa                                  ; BA49 8A
        rts                                  ; BA4A 60                   7344 RTS

; ---- Task 10: "FREE PLAY", or "CREDIT" and the count
task_draw_credits:
        ldx  #$04                            ; BA4B A2 04                7345 LDB #$04
        stx  rB                              ; BA4D 86 00
        lda  free_play                       ; BA4F AD 41 2A             7347 LDA <free_play
        beq  loc_BA57                        ; BA52 F0 03                7349 LBNE print_attr_string
        jmp  print_attr_string               ; BA54 4C 1D B8
loc_BA57:
        stz  rB                              ; BA57 64 00                734D CLRB
        jsr  print_attr_string               ; BA59 20 1D B8             734E JSR print_attr_string
        cla                                  ; BA5C 62                   7351 CLRA
        clc                                  ; BA5D 18
        ldx  credits                         ; BA5E AE 21 2A             7352 LDB <credits
        stx  rB                              ; BA61 86 00
        ldx  #<(vram_3CBF-80)                ; BA63 A2 6F                7354 LDX #vram_3CBF
        stx  rRX                             ; BA65 86 01
        ldx  #>(vram_3CBF-80)                ; BA67 A2 3C
        stx  rRX+1                           ; BA69 86 02
        jmp  draw_number                     ; BA6B 4C E0 E6             7357 JMP draw_number

; ---- Task 12: "STEP" and loop_count * 5 + stage number in the loop + 1
task_draw_step_number:
        ldx  #$02                            ; BA6E A2 02                735A LDB #$02
        stx  rB                              ; BA70 86 00
        jsr  print_attr_string               ; BA72 20 1D B8             735C JSR print_attr_string
        ldx  #<(vram_3CA1-80)                ; BA75 A2 51                735F LDX #vram_3CA1
        stx  rRX                             ; BA77 86 01
        ldx  #>(vram_3CA1-80)                ; BA79 A2 3C
        stx  rRX+1                           ; BA7B 86 02
        lda  digit_attr                      ; BA7D AD 61 2A             7362 LDA <digit_attr
        sta  task_tmp_6C                     ; BA80 8D 6C 2A             7364 STA <task_tmp_6C
        lda  #$00                            ; BA83 A9 00                7366 LDA #$00
        sta  digit_attr                      ; BA85 8D 61 2A             7368 STA <digit_attr
        lda  #$05                            ; BA88 A9 05                736A LDA #$05
        ldx  loop_count                      ; BA8A AE 7A 2A             736C LDB <loop_count
        stx  rB                              ; BA8D 86 00
        jsr  mul8                            ; BA8F 20 D4 E5             736E MUL
        lda  rB                              ; BA92 A5 00                736F ADDB <stage_in_loop
        clc                                  ; BA94 18
        adc  stage_in_loop                   ; BA95 6D 79 2A
        sta  rB                              ; BA98 85 00
        cla                                  ; BA9A 62                   7371 CLRA
        tax                                  ; BA9B AA                   7372 ADDD #$0001
        clc                                  ; BA9C 18
        lda  rB                              ; BA9D A5 00
        adc  #<($0001)                       ; BA9F 69 01
        sta  rB                              ; BAA1 85 00
        txa                                  ; BAA3 8A
        adc  #>($0001)                       ; BAA4 69 00
        ldx  rRU                             ; BAA6 A6 05                7375 PSHS U,Y
        phx                                  ; BAA8 DA
        ldx  rRU+1                           ; BAA9 A6 06
        phx                                  ; BAAB DA
        ldx  rRY                             ; BAAC A6 03
        phx                                  ; BAAE DA
        ldx  rRY+1                           ; BAAF A6 04
        phx                                  ; BAB1 DA
        jsr  draw_number                     ; BAB2 20 E0 E6             7377 JSR draw_number
        plx                                  ; BAB5 FA                   737A PULS Y,U
        stx  rRY+1                           ; BAB6 86 04
        plx                                  ; BAB8 FA
        stx  rRY                             ; BAB9 86 03
        plx                                  ; BABB FA
        stx  rRU+1                           ; BABC 86 06
        plx                                  ; BABE FA
        stx  rRU                             ; BABF 86 05
        lda  task_tmp_6C                     ; BAC1 AD 6C 2A             737C LDA <task_tmp_6C
        sta  digit_attr                      ; BAC4 8D 61 2A             737E STA <digit_attr
        rts                                  ; BAC7 60                   7380 RTS

; ---- Task 13: headings and the 8 ranking entries (initials, step, score)
task_draw_ranking:
        ldx  #$01                            ; BAC8 A2 01                7381 LDB #$01
        stx  rB                              ; BACA 86 00
        jsr  print_attr_string               ; BACC 20 1D B8             7383 JSR print_attr_string
        ldx  #$05                            ; BACF A2 05                7386 LDB #$05
        stx  rB                              ; BAD1 86 00
        jsr  print_attr_string               ; BAD3 20 1D B8             7388 JSR print_attr_string
        ldx  #$08                            ; BAD6 A2 08                738B LDB #$08
        stx  rB                              ; BAD8 86 00
        ldx  rB                              ; BADA A6 00                738D STB <task_tmp_6C
        stx  task_tmp_6C                     ; BADC 8E 6C 2A
        stz  task_tmp_6D                     ; BADF 9C 6D 2A             738F CLR <task_tmp_6D
loc_BAE2:
        lda  task_tmp_6D                     ; BAE2 AD 6D 2A             7391 LDA <task_tmp_6D
        asl  a                               ; BAE5 0A                   7393 LSLA
        asl  a                               ; BAE6 0A                   7394 LSLA
        clc                                  ; BAE7 18                   7395 ADDA <task_tmp_6D
        adc  task_tmp_6D                     ; BAE8 6D 6D 2A
        ldx  #<(ranking_row_tbl-80)          ; BAEB A2 64                7397 LDY #ranking_row_tbl   ; per-row record: table entry address, video address, attribute
        stx  rRY                             ; BAED 86 03
        ldx  #>(ranking_row_tbl-80)          ; BAEF A2 CE
        stx  rRY+1                           ; BAF1 86 04
        clx                                  ; BAF3 82                   739B LEAY A,Y
        ora  #0                              ; BAF4 09 00
        bpl  loc_BAF9                        ; BAF6 10 01
        dex                                  ; BAF8 CA
loc_BAF9:
        clc                                  ; BAF9 18
        adc  rRY                             ; BAFA 65 03
        sta  rRY                             ; BAFC 85 03
        txa                                  ; BAFE 8A
        adc  rRY+1                           ; BAFF 65 04
        sta  rRY+1                           ; BB01 85 04
        ldy  #81                             ; BB03 A0 51                739D LDU ,Y++
        lda  (rRY),y                         ; BB05 B1 03
        sec                                  ; BB07 38
        sbc  #80                             ; BB08 E9 50
        sta  rT                              ; BB0A 85 09
        dey                                  ; BB0C 88
        lda  (rRY),y                         ; BB0D B1 03
        sbc  #0                              ; BB0F E9 00
        sta  rRU+1                           ; BB11 85 06
        lda  rT                              ; BB13 A5 09
        sta  rRU                             ; BB15 85 05
        tax                                  ; BB17 AA
        clc                                  ; BB18 18
        lda  rRY                             ; BB19 A5 03
        adc  #2                              ; BB1B 69 02
        sta  rRY                             ; BB1D 85 03
        bcc  loc_BB23                        ; BB1F 90 02
        inc  rRY+1                           ; BB21 E6 04
loc_BB23:
        txa                                  ; BB23 8A
        ldy  #81                             ; BB24 A0 51                739F LDX ,Y++
        lda  (rRY),y                         ; BB26 B1 03
        sec                                  ; BB28 38
        sbc  #80                             ; BB29 E9 50
        sta  rT                              ; BB2B 85 09
        dey                                  ; BB2D 88
        lda  (rRY),y                         ; BB2E B1 03
        sbc  #0                              ; BB30 E9 00
        sta  rRX+1                           ; BB32 85 02
        lda  rT                              ; BB34 A5 09
        sta  rRX                             ; BB36 85 01
        tax                                  ; BB38 AA
        clc                                  ; BB39 18
        lda  rRY                             ; BB3A A5 03
        adc  #2                              ; BB3C 69 02
        sta  rRY                             ; BB3E 85 03
        bcc  loc_BB44                        ; BB40 90 02
        inc  rRY+1                           ; BB42 E6 04
loc_BB44:
        txa                                  ; BB44 8A
        ldy  #80                             ; BB45 A0 50                73A1 LDB ,Y
        lda  (rRY),y                         ; BB47 B1 03
        sta  rB                              ; BB49 85 00
        ldy  #80                             ; BB4B A0 50                73A3 STB >-$400,X
        tax                                  ; BB4D AA
        lda  rB                              ; BB4E A5 00
        phx                                  ; BB50 DA
        jsr  vput4X                          ; BB51 20 29 E5
        plx                                  ; BB54 FA
        sax                                  ; BB55 22
        ldy  #48                             ; BB56 A0 30                73A7 STB >-$420,X
        tax                                  ; BB58 AA
        lda  rB                              ; BB59 A5 00
        phx                                  ; BB5B DA
        jsr  vput4X                          ; BB5C 20 29 E5
        plx                                  ; BB5F FA
        sax                                  ; BB60 22
        ldy  #16                             ; BB61 A0 10                73AB STB >-$440,X
        tax                                  ; BB63 AA
        lda  rB                              ; BB64 A5 00
        phx                                  ; BB66 DA
        jsr  vput4X                          ; BB67 20 29 E5
        plx                                  ; BB6A FA
        sax                                  ; BB6B 22
        ldy  #80                             ; BB6C A0 50                73AF LDA ,U+
        lda  (rRU),y                         ; BB6E B1 05
        inc  rRU                             ; BB70 E6 05
        bne  loc_BB76                        ; BB72 D0 02
        inc  rRU+1                           ; BB74 E6 06
loc_BB76:
        ldy  #80                             ; BB76 A0 50                73B1 STA ,X
        jsr  vputX                           ; BB78 20 F6 E4
        ldy  #80                             ; BB7B A0 50                73B3 LDA ,U+
        lda  (rRU),y                         ; BB7D B1 05
        inc  rRU                             ; BB7F E6 05
        bne  loc_BB85                        ; BB81 D0 02
        inc  rRU+1                           ; BB83 E6 06
loc_BB85:
        ldy  #48                             ; BB85 A0 30                73B5 STA <-$20,X
        jsr  vputX                           ; BB87 20 F6 E4
        ldy  #80                             ; BB8A A0 50                73B8 LDA ,U+
        lda  (rRU),y                         ; BB8C B1 05
        inc  rRU                             ; BB8E E6 05
        bne  loc_BB94                        ; BB90 D0 02
        inc  rRU+1                           ; BB92 E6 06
loc_BB94:
        ldy  #16                             ; BB94 A0 10                73BA STA <-$40,X
        jsr  vputX                           ; BB96 20 F6 E4
        tax                                  ; BB99 AA                   73BD LEAX <-$80,X
        sec                                  ; BB9A 38
        lda  rRX                             ; BB9B A5 01
        sbc  #128                            ; BB9D E9 80
        sta  rRX                             ; BB9F 85 01
        bcs  loc_BBA5                        ; BBA1 B0 02
        dec  rRX+1                           ; BBA3 C6 02
loc_BBA5:
        txa                                  ; BBA5 8A
        jsr  draw_ranking_step               ; BBA6 20 13 E7             73C0 BSR draw_ranking_step
        tax                                  ; BBA9 AA                   73C2 LEAX <-$20,X
        sec                                  ; BBAA 38
        lda  rRX                             ; BBAB A5 01
        sbc  #32                             ; BBAD E9 20
        sta  rRX                             ; BBAF 85 01
        bcs  loc_BBB5                        ; BBB1 B0 02
        dec  rRX+1                           ; BBB3 C6 02
loc_BBB5:
        txa                                  ; BBB5 8A
        jsr  draw_bcd_8digits                ; BBB6 20 02 B6             73C5 JSR draw_bcd_8digits
        inc  task_tmp_6D                     ; BBB9 EE 6D 2A             73C8 INC <task_tmp_6D
        dec  task_tmp_6C                     ; BBBC CE 6C 2A             73CA DEC <task_tmp_6C
        beq  loc_BBC4                        ; BBBF F0 03                73CC BNE loc_7391
        jmp  loc_BAE2                        ; BBC1 4C E2 BA
loc_BBC4:
        rts                                  ; BBC4 60                   73CE RTS

; ---- Task 14: extra-life scores ("1ST BONUS AFTER ... PTS" and, if repeating, "AND EVERY BONUS ...")
task_draw_bonus_info:
        ldx  extend_repeat_flag              ; BBC5 AE 45 2A             7416 TST <extend_repeat_flag
        bne  loc_BC13                        ; BBC8 D0 49                7418 BNE loc_7437
        lda  cmsg_bonus_first+1              ; BBCA AD FB CE             741A LDX cmsg_bonus_first   ; video position taken from the text record, 14 cells on
        sec                                  ; BBCD 38
        sbc  #80                             ; BBCE E9 50
        sta  rRX                             ; BBD0 85 01
        lda  cmsg_bonus_first                ; BBD2 AD FA CE
        sbc  #0                              ; BBD5 E9 00
        sta  rRX+1                           ; BBD7 85 02
        tax                                  ; BBD9 AA                   741D LEAX >-$1C0,X
        clc                                  ; BBDA 18
        lda  rRX                             ; BBDB A5 01
        adc  #<(-448)                        ; BBDD 69 40
        sta  rRX                             ; BBDF 85 01
        lda  rRX+1                           ; BBE1 A5 02
        adc  #>(-448)                        ; BBE3 69 FE
        sta  rRX+1                           ; BBE5 85 02
        txa                                  ; BBE7 8A
        ldx  #<(task_tmp_6C-80)              ; BBE8 A2 1C                7421 LDU #task_tmp_6C
        stx  rRU                             ; BBEA 86 05
        ldx  #>(task_tmp_6C-80)              ; BBEC A2 2A
        stx  rRU+1                           ; BBEE 86 06
        ldx  extend_first+1                  ; BBF0 AE 4A 2A             7424 LDD <extend_first
        stx  rB                              ; BBF3 86 00
        lda  extend_first                    ; BBF5 AD 49 2A
        sta  task_tmp_6C                     ; BBF8 8D 6C 2A             7426 STD <task_tmp_6C
        ldx  rB                              ; BBFB A6 00
        stx  task_tmp_6C+1                   ; BBFD 8E 6D 2A
        stz  task_tmp_6E                     ; BC00 9C 6E 2A             7428 CLR <task_tmp_6E
        stz  task_tmp_6F                     ; BC03 9C 6F 2A             742A CLR <task_tmp_6F
        stz  rB                              ; BC06 64 00                742C LDB #$00
        jsr  draw_bcd_8digits                ; BC08 20 02 B6             742E JSR draw_bcd_8digits
        ldx  #$06                            ; BC0B A2 06                7431 LDB #$06
        stx  rB                              ; BC0D 86 00
        jsr  print_attr_string               ; BC0F 20 1D B8             7433 JSR print_attr_string
        rts                                  ; BC12 60                   7436 RTS
loc_BC13:
        lda  cmsg_bonus_first+1              ; BC13 AD FB CE             7437 LDX cmsg_bonus_first
        sec                                  ; BC16 38
        sbc  #80                             ; BC17 E9 50
        sta  rRX                             ; BC19 85 01
        lda  cmsg_bonus_first                ; BC1B AD FA CE
        sbc  #0                              ; BC1E E9 00
        sta  rRX+1                           ; BC20 85 02
        tax                                  ; BC22 AA                   743A LEAX >-$1C0,X
        clc                                  ; BC23 18
        lda  rRX                             ; BC24 A5 01
        adc  #<(-448)                        ; BC26 69 40
        sta  rRX                             ; BC28 85 01
        lda  rRX+1                           ; BC2A A5 02
        adc  #>(-448)                        ; BC2C 69 FE
        sta  rRX+1                           ; BC2E 85 02
        txa                                  ; BC30 8A
        ldx  #<(task_tmp_6C-80)              ; BC31 A2 1C                743E LDU #task_tmp_6C
        stx  rRU                             ; BC33 86 05
        ldx  #>(task_tmp_6C-80)              ; BC35 A2 2A
        stx  rRU+1                           ; BC37 86 06
        ldx  extend_first+1                  ; BC39 AE 4A 2A             7441 LDD <extend_first
        stx  rB                              ; BC3C 86 00
        lda  extend_first                    ; BC3E AD 49 2A
        sta  task_tmp_6C                     ; BC41 8D 6C 2A             7443 STD <task_tmp_6C
        ldx  rB                              ; BC44 A6 00
        stx  task_tmp_6C+1                   ; BC46 8E 6D 2A
        stz  task_tmp_6E                     ; BC49 9C 6E 2A             7445 CLR <task_tmp_6E
        stz  task_tmp_6F                     ; BC4C 9C 6F 2A             7447 CLR <task_tmp_6F
        stz  rB                              ; BC4F 64 00                7449 LDB #$00
        jsr  draw_bcd_8digits                ; BC51 20 02 B6             744B JSR draw_bcd_8digits
        lda  cmsg_bonus_every+1              ; BC54 AD DD CE             744E LDX cmsg_bonus_every
        sec                                  ; BC57 38
        sbc  #80                             ; BC58 E9 50
        sta  rRX                             ; BC5A 85 01
        lda  cmsg_bonus_every                ; BC5C AD DC CE
        sbc  #0                              ; BC5F E9 00
        sta  rRX+1                           ; BC61 85 02
        tax                                  ; BC63 AA                   7451 LEAX >-$1C0,X
        clc                                  ; BC64 18
        lda  rRX                             ; BC65 A5 01
        adc  #<(-448)                        ; BC67 69 40
        sta  rRX                             ; BC69 85 01
        lda  rRX+1                           ; BC6B A5 02
        adc  #>(-448)                        ; BC6D 69 FE
        sta  rRX+1                           ; BC6F 85 02
        txa                                  ; BC71 8A
        ldx  #<(task_tmp_6C-80)              ; BC72 A2 1C                7455 LDU #task_tmp_6C
        stx  rRU                             ; BC74 86 05
        ldx  #>(task_tmp_6C-80)              ; BC76 A2 2A
        stx  rRU+1                           ; BC78 86 06
        ldx  extend_step+1                   ; BC7A AE 47 2A             7458 LDD <extend_step
        stx  rB                              ; BC7D 86 00
        lda  extend_step                     ; BC7F AD 46 2A
        sta  task_tmp_6C                     ; BC82 8D 6C 2A             745A STD <task_tmp_6C
        ldx  rB                              ; BC85 A6 00
        stx  task_tmp_6C+1                   ; BC87 8E 6D 2A
        stz  task_tmp_6E                     ; BC8A 9C 6E 2A             745C CLR <task_tmp_6E
        stz  task_tmp_6F                     ; BC8D 9C 6F 2A             745E CLR <task_tmp_6F
        stz  rB                              ; BC90 64 00                7460 LDB #$00
        jsr  draw_bcd_8digits                ; BC92 20 02 B6             7462 JSR draw_bcd_8digits
        ldx  #$07                            ; BC95 A2 07                7465 LDB #$07
        stx  rB                              ; BC97 86 00
        jsr  print_attr_string               ; BC99 20 1D B8             7467 JSR print_attr_string
        rts                                  ; BC9C 60                   746A RTS

; ---- Set up the two player sprites (objects 0 and 1), then fall into init_stage_objects
init_player_object:
        ldx  #<(pl_dead-80)                  ; BC9D A2 C0                746B LDX #pl_dead
        stx  rRX                             ; BC9F 86 01
        ldx  #>(pl_dead-80)                  ; BCA1 A2 30
        stx  rRX+1                           ; BCA3 86 02
        lda  #$80                            ; BCA5 A9 80                746E LDA #$80
        ldy  #64                             ; BCA7 A0 40                7470 STA <<-$10,X
        sta  (rRX),y                         ; BCA9 91 01
        sta  pl_upper_on                     ; BCAB 8D 20 31             7472 STA pl_upper_on
        ldy  #68                             ; BCAE A0 44                7475 STA <<-$0C,X
        sta  (rRX),y                         ; BCB0 91 01
        sta  pl_upper_x                      ; BCB2 8D 24 31             7477 STA pl_upper_x
        sta  pl_upper_attr                   ; BCB5 8D 29 31             747A STA pl_upper_attr
        ldy  #73                             ; BCB8 A0 49                747D STA <<-7,X
        sta  (rRX),y                         ; BCBA 91 01
        lda  #$20                            ; BCBC A9 20                747F LDA #$20
        ldy  #70                             ; BCBE A0 46                7481 STA <<-$0A,X
        sta  (rRX),y                         ; BCC0 91 01
        clc                                  ; BCC2 18                   7483 ADDA #$10
        adc  #$10                            ; BCC3 69 10
        sta  pl_upper_y                      ; BCC5 8D 26 31             7485 STA pl_upper_y
        stz  rB                              ; BCC8 64 00                7488 LDD #$0800
        lda  #>($0800)                       ; BCCA A9 08
        ldy  #72                             ; BCCC A0 48                748B STA <<-8,X
        sta  (rRX),y                         ; BCCE 91 01
        ldx  rB                              ; BCD0 A6 00                748D STB pl_upper_code
        stx  pl_upper_code                   ; BCD2 8E 28 31
        ldx  #<(player_anim_0)               ; BCD5 A2 E5                7490 LDD #player_anim_0
        stx  rB                              ; BCD7 86 00
        lda  #>(player_anim_0)               ; BCD9 A9 CF
        ldy  #74                             ; BCDB A0 4A                7493 STD <<-6,X
        sta  (rRX),y                         ; BCDD 91 01
        iny                                  ; BCDF C8
        lda  rB                              ; BCE0 A5 00
        sta  (rRX),y                         ; BCE2 91 01

; ---- Per-stage object setup (sub at $75F4 and table $C138), then set stage_timer
init_stage_objects:
        jsr  init_spawner_records            ; BCE4 20 ED 84             7495 JSR init_spawner_records
        lda  stage_x2                        ; BCE7 AD B9 2A             7498 LDA <stage_x2
        ldx  #<(stage_setup_tbl-80)          ; BCEA A2 CE                749A LDU #stage_setup_tbl
        stx  rRU                             ; BCEC 86 05
        ldx  #>(stage_setup_tbl-80)          ; BCEE A2 CE
        stx  rRU+1                           ; BCF0 86 06
        clc                                  ; BCF2 18                   749D JSR [A,U]
        adc  #80                             ; BCF3 69 50
        tay                                  ; BCF5 A8
        lda  (rRU),y                         ; BCF6 B1 05
        sta  rJ+1                            ; BCF8 85 0C
        iny                                  ; BCFA C8
        lda  (rRU),y                         ; BCFB B1 05
        sta  rJ                              ; BCFD 85 0B
        jsr  rcall_J                         ; BCFF 20 98 E2

; ---- stage_timer and stage_time_initial = table $C132[min(enemies_left / 4, 5)] * 256
set_stage_timer:
        lda  enemies_left                    ; BD02 AD 87 2A             749F LDA <enemies_left
        ldx  #<(stage_time_tbl-80)           ; BD05 A2 C8                74A1 LDU #stage_time_tbl
        stx  rRU                             ; BD07 86 05
        ldx  #>(stage_time_tbl-80)           ; BD09 A2 CE
        stx  rRU+1                           ; BD0B 86 06
        lsr  a                               ; BD0D 4A                   74A4 LSRA
        lsr  a                               ; BD0E 4A                   74A5 LSRA
        cmp  #$05                            ; BD0F C9 05                74A6 CMPA #$05
        bcc  loc_BD17                        ; BD11 90 04                74A8 BLS loc_74AC
        beq  loc_BD17                        ; BD13 F0 02
        lda  #$05                            ; BD15 A9 05                74AA LDA #$05
loc_BD17:
        tax                                  ; BD17 AA                   74AC LDA A,U
        clc                                  ; BD18 18
        adc  #80                             ; BD19 69 50
        tay                                  ; BD1B A8
        txa                                  ; BD1C 8A
        lda  (rRU),y                         ; BD1D B1 05
        stz  rB                              ; BD1F 64 00                74AE CLRB
        sta  stage_timer                     ; BD21 8D 85 2A             74AF STD <stage_timer
        ldx  rB                              ; BD24 A6 00
        stx  stage_timer+1                   ; BD26 8E 86 2A
        sta  stage_time_initial              ; BD29 8D C6 2A             74B1 STD <stage_time_initial
        ldx  rB                              ; BD2C A6 00
        stx  stage_time_initial+1            ; BD2E 8E C7 2A
        rts                                  ; BD31 60                   74B3 RTS
