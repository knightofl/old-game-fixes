; screen_tasks - banks 1-5 at $4000-$DFFF, starts at $B1A6
        .segment "GAME"

; ---- Task 0: blank the playfield with attribute B, reset scroll, redraw the score header
task_clear_screen:
        ldx  #<(scroll_row_vram_tbl-80)      ; B1A6 A2 7D                6EAE LDX #scroll_row_vram_tbl
        stx  rRX                             ; B1A8 86 01
        ldx  #>(scroll_row_vram_tbl-80)      ; B1AA A2 CB
        stx  rRX+1                           ; B1AC 86 02
        lda  camera_x_lo                     ; B1AE AD D1 2A             6EB1 LDA <camera_x_lo
        lsr  a                               ; B1B1 4A                   6EB3 LSRA
        lsr  a                               ; B1B2 4A                   6EB4 LSRA
        and  #$FE                            ; B1B3 29 FE                6EB5 ANDA #$FE
        tax                                  ; B1B5 AA                   6EB7 LDX A,X
        clc                                  ; B1B6 18
        adc  #81                             ; B1B7 69 51
        tay                                  ; B1B9 A8
        txa                                  ; B1BA 8A
        lda  (rRX),y                         ; B1BB B1 01
        sec                                  ; B1BD 38
        sbc  #80                             ; B1BE E9 50
        sta  rT                              ; B1C0 85 09
        dey                                  ; B1C2 88
        lda  (rRX),y                         ; B1C3 B1 01
        sbc  #0                              ; B1C5 E9 00
        sta  rRX+1                           ; B1C7 85 02
        lda  rT                              ; B1C9 A5 09
        sta  rRX                             ; B1CB 85 01
        tax                                  ; B1CD AA                   6EB9 LEAX <<-4,X
        sec                                  ; B1CE 38
        lda  rRX                             ; B1CF A5 01
        sbc  #4                              ; B1D1 E9 04
        sta  rRX                             ; B1D3 85 01
        bcs  loc_B1D9                        ; B1D5 B0 02
        dec  rRX+1                           ; B1D7 C6 02
loc_B1D9:
        txa                                  ; B1D9 8A
        lda  #$20                            ; B1DA A9 20                6EBB LDA #$20
        sta  task_tmp_6D                     ; B1DC 8D 6D 2A             6EBD STA <task_tmp_6D
loc_B1DF:
        lda  #$20                            ; B1DF A9 20                6EBF LDA #$20
        sta  task_tmp_6C                     ; B1E1 8D 6C 2A             6EC1 STA <task_tmp_6C
        lda  #$10                            ; B1E4 A9 10                6EC3 LDA #$10
loc_B1E6:
        ldy  #80                             ; B1E6 A0 50                6EC5 STB >-$400,X
        tax                                  ; B1E8 AA
        lda  rB                              ; B1E9 A5 00
        phx                                  ; B1EB DA
        jsr  vput4X                          ; B1EC 20 29 E5
        plx                                  ; B1EF FA
        sax                                  ; B1F0 22
        ldy  #80                             ; B1F1 A0 50                6EC9 STA ,X+
        jsr  vputX                           ; B1F3 20 F6 E4
        inc  rRX                             ; B1F6 E6 01
        bne  loc_B1FC                        ; B1F8 D0 02
        inc  rRX+1                           ; B1FA E6 02
loc_B1FC:
        ldx  rRX+1                           ; B1FC A6 02                6ECB CMPX #$4000
        cpx  #>($4000-80)                    ; B1FE E0 3F
        bne  loc_B206                        ; B200 D0 04
        ldx  rRX                             ; B202 A6 01
        cpx  #<($4000-80)                    ; B204 E0 B0
loc_B206:
        bne  loc_B210                        ; B206 D0 08                6ECE BNE loc_6ED3
        ldx  #<(VIDEORAM-80)                 ; B208 A2 B0                6ED0 LDX #VIDEORAM
        stx  rRX                             ; B20A 86 01
        ldx  #>(VIDEORAM-80)                 ; B20C A2 3B
        stx  rRX+1                           ; B20E 86 02
loc_B210:
        dec  task_tmp_6C                     ; B210 CE 6C 2A             6ED3 DEC <task_tmp_6C
        bne  loc_B1E6                        ; B213 D0 D1                6ED5 BNE loc_6EC5
        dec  task_tmp_6D                     ; B215 CE 6D 2A             6ED7 DEC <task_tmp_6D
        bne  loc_B1DF                        ; B218 D0 C5                6ED9 BNE loc_6EBF
        ldx  #<($38FF)                       ; B21A A2 FF                6EDB LDD #$38FF   ; reset view and scroll
        stx  rB                              ; B21C 86 00
        lda  #>($38FF)                       ; B21E A9 38
        sta  camera_x_lo                     ; B220 8D D1 2A             6EDE STA <camera_x_lo
        ldx  rB                              ; B223 A6 00                6EE0 STB <scroll_y
        stx  scroll_y                        ; B225 8E D4 2A
        ; 6EE2 STB IO_SCROLL  (no code needed here)
        lda  game_active                     ; B228 AD 1E 2A             6EE5 LDA <game_active
        bne  loc_B23E                        ; B22B D0 11                6EE7 BNE loc_6EF3
        lda  attract_state                   ; B22D AD 05 2A             6EE9 LDA <attract_state   ; no score header on attract screens 1 and 4
        cmp  #$01                            ; B230 C9 01                6EEB CMPA #$01
        bne  loc_B237                        ; B232 D0 03                6EED BEQ loc_6F48
        jmp  loc_B2D6                        ; B234 4C D6 B2
loc_B237:
        cmp  #$04                            ; B237 C9 04                6EEF CMPA #$04
        bne  loc_B23E                        ; B239 D0 03                6EF1 BEQ loc_6F48
        jmp  loc_B2D6                        ; B23B 4C D6 B2
loc_B23E:
        stz  rB                              ; B23E 64 00                6EF3 LDB #$00   ; "1P" and player 1 score
        ldx  #<(msg_score_headers-80)        ; B240 A2 06                6EF5 LDY #msg_score_headers
        stx  rRY                             ; B242 86 03
        ldx  #>(msg_score_headers-80)        ; B244 A2 CC
        stx  rRY+1                           ; B246 86 04
        ldx  #<(vram_3FA0-80)                ; B248 A2 50                6EF9 LDX #vram_3FA0
        stx  rRX                             ; B24A 86 01
        ldx  #>(vram_3FA0-80)                ; B24C A2 3F
        stx  rRX+1                           ; B24E 86 02
        jsr  print_string_attr_b             ; B250 20 DA B2             6EFC BSR print_string_attr_b
        stz  rB                              ; B253 64 00                6EFE LDB #$00
        ldx  #<(score-80)                    ; B255 A2 31                6F00 LDU #score
        stx  rRU                             ; B257 86 05
        ldx  #>(score-80)                    ; B259 A2 2A
        stx  rRU+1                           ; B25B 86 06
        ldx  cur_player                      ; B25D AE 1C 2A             6F03 TST <cur_player
        beq  loc_B26A                        ; B260 F0 08                6F05 BEQ loc_6F0A
        ldx  #<(other_player_score-80)       ; B262 A2 79                6F07 LDU #other_player_score
        stx  rRU                             ; B264 86 05
        ldx  #>(other_player_score-80)       ; B266 A2 2B
        stx  rRU+1                           ; B268 86 06
loc_B26A:
        ldx  #<(vram_3F60-80)                ; B26A A2 10                6F0A LDX #vram_3F60
        stx  rRX                             ; B26C 86 01
        ldx  #>(vram_3F60-80)                ; B26E A2 3F
        stx  rRX+1                           ; B270 86 02
        jsr  draw_score_6digits              ; B272 20 00 B6             6F0D JSR draw_score_6digits
        stz  rB                              ; B275 64 00                6F10 LDB #$00
        ldx  #<(vram_3E60-80)                ; B277 A2 10                6F12 LDX #vram_3E60   ; "HI" and hi_score
        stx  rRX                             ; B279 86 01
        ldx  #>(vram_3E60-80)                ; B27B A2 3E
        stx  rRX+1                           ; B27D 86 02
        jsr  print_string_attr_b             ; B27F 20 DA B2             6F15 BSR print_string_attr_b
        stz  rB                              ; B282 64 00                6F17 LDB #$00
        ldx  #<(hi_score-80)                 ; B284 A2 A0                6F19 LDU #hi_score
        stx  rRU                             ; B286 86 05
        ldx  #>(hi_score-80)                 ; B288 A2 2A
        stx  rRU+1                           ; B28A 86 06
        ldx  #<(vram_3E20-80)                ; B28C A2 D0                6F1C LDX #vram_3E20
        stx  rRX                             ; B28E 86 01
        ldx  #>(vram_3E20-80)                ; B290 A2 3D
        stx  rRX+1                           ; B292 86 02
        jsr  draw_score_6digits              ; B294 20 00 B6             6F1F JSR draw_score_6digits
        ldx  game_active                     ; B297 AE 1E 2A             6F22 TST <game_active
        beq  loc_B2A2                        ; B29A F0 06                6F24 BEQ loc_6F2A
        lda  two_player_game                 ; B29C AD 1D 2A             6F26 LDA <two_player_game
        sta  show_2p_score                   ; B29F 8D 6B 2A             6F28 STA <show_2p_score
loc_B2A2:
        ldx  show_2p_score                   ; B2A2 AE 6B 2A             6F2A TST <show_2p_score
        beq  loc_B2D6                        ; B2A5 F0 2F                6F2C BEQ loc_6F48
        stz  rB                              ; B2A7 64 00                6F2E LDB #$00   ; "2P" and player 2 score
        ldx  #<(vram_3D20-80)                ; B2A9 A2 D0                6F30 LDX #vram_3D20
        stx  rRX                             ; B2AB 86 01
        ldx  #>(vram_3D20-80)                ; B2AD A2 3C
        stx  rRX+1                           ; B2AF 86 02
        jsr  print_string_attr_b             ; B2B1 20 DA B2             6F33 JSR print_string_attr_b
        stz  rB                              ; B2B4 64 00                6F36 LDB #$00
        ldx  #<(score-80)                    ; B2B6 A2 31                6F38 LDU #score
        stx  rRU                             ; B2B8 86 05
        ldx  #>(score-80)                    ; B2BA A2 2A
        stx  rRU+1                           ; B2BC 86 06
        ldx  cur_player                      ; B2BE AE 1C 2A             6F3B TST <cur_player
        bne  loc_B2CB                        ; B2C1 D0 08                6F3D BNE loc_6F42
        ldx  #<(other_player_score-80)       ; B2C3 A2 79                6F3F LDU #other_player_score
        stx  rRU                             ; B2C5 86 05
        ldx  #>(other_player_score-80)       ; B2C7 A2 2B
        stx  rRU+1                           ; B2C9 86 06
loc_B2CB:
        ldx  #<(vram_3CE0-80)                ; B2CB A2 90                6F42 LDX #vram_3CE0
        stx  rRX                             ; B2CD 86 01
        ldx  #>(vram_3CE0-80)                ; B2CF A2 3C
        stx  rRX+1                           ; B2D1 86 02
        jsr  draw_score_6digits              ; B2D3 20 00 B6             6F45 JSR draw_score_6digits
loc_B2D6:
        stz  screen_busy                     ; B2D6 9C 6A 2A             6F48 CLR <screen_busy   ; screen is ready
        rts                                  ; B2D9 60                   6F4A RTS

; ---- Print ASCII string at Y ('?' ends) to X with attribute B
print_string_attr_b:
        ldy  #80                             ; B2DA A0 50                6F4B LDA ,Y+
        lda  (rRY),y                         ; B2DC B1 03
        inc  rRY                             ; B2DE E6 03
        bne  loc_B2E4                        ; B2E0 D0 02
        inc  rRY+1                           ; B2E2 E6 04
loc_B2E4:
        cmp  #$3F                            ; B2E4 C9 3F                6F4D CMPA #$3F
        beq  loc_B30A                        ; B2E6 F0 22                6F4F BEQ loc_6F5E
        sec                                  ; B2E8 38                   6F51 SUBA #$30
        sbc  #$30                            ; B2E9 E9 30
        ldy  #80                             ; B2EB A0 50                6F53 STA ,X
        jsr  vputX                           ; B2ED 20 F6 E4
        ldy  #80                             ; B2F0 A0 50                6F55 STB >-$400,X
        tax                                  ; B2F2 AA
        lda  rB                              ; B2F3 A5 00
        phx                                  ; B2F5 DA
        jsr  vput4X                          ; B2F6 20 29 E5
        plx                                  ; B2F9 FA
        sax                                  ; B2FA 22
        tax                                  ; B2FB AA                   6F59 LEAX <-$20,X
        sec                                  ; B2FC 38
        lda  rRX                             ; B2FD A5 01
        sbc  #32                             ; B2FF E9 20
        sta  rRX                             ; B301 85 01
        bcs  loc_B307                        ; B303 B0 02
        dec  rRX+1                           ; B305 C6 02
loc_B307:
        txa                                  ; B307 8A
        bra  print_string_attr_b             ; B308 80 D0                6F5C BRA print_string_attr_b
loc_B30A:
        rts                                  ; B30A 60                   6F5E RTS

; ---- Task 1: print string B of table $BE6C. Bit 7 = erase, bit 6 = only remember it
task_print_string:
        asl  rB                              ; B30B 06 00                6F5F LSLB
        bcc  loc_B312                        ; B30D 90 03                6F60 BCS erase_string
        jmp  erase_string                    ; B30F 4C C5 B3
loc_B312:
        bpl  loc_B317                        ; B312 10 03                6F62 BMI defer_string
        jmp  defer_string                    ; B314 4C 4B B4
loc_B317:
        lda  rB                              ; B317 A5 00                6F64 ANDB #$7F
        and  #$7F                            ; B319 29 7F
        sta  rB                              ; B31B 85 00
        ldx  #<(msg_ptr_tbl-80)              ; B31D A2 0F                6F66 LDX #msg_ptr_tbl
        stx  rRX                             ; B31F 86 01
        ldx  #>(msg_ptr_tbl-80)              ; B321 A2 CC
        stx  rRX+1                           ; B323 86 02
        tax                                  ; B325 AA                   6F69 LDU B,X
        lda  rB                              ; B326 A5 00
        clc                                  ; B328 18
        adc  #81                             ; B329 69 51
        tay                                  ; B32B A8
        txa                                  ; B32C 8A
        lda  (rRX),y                         ; B32D B1 01
        sec                                  ; B32F 38
        sbc  #80                             ; B330 E9 50
        sta  rRU                             ; B332 85 05
        dey                                  ; B334 88
        lda  (rRX),y                         ; B335 B1 01
        sbc  #0                              ; B337 E9 00
        sta  rRU+1                           ; B339 85 06
        lda  text_attr                       ; B33B AD 60 2A             6F6B LDA <text_attr
loc_B33E:
        ldy  #81                             ; B33E A0 51                6F6D LDX ,U++
        tax                                  ; B340 AA
        lda  (rRU),y                         ; B341 B1 05
        sec                                  ; B343 38
        sbc  #80                             ; B344 E9 50
        sta  rT                              ; B346 85 09
        dey                                  ; B348 88
        lda  (rRU),y                         ; B349 B1 05
        sbc  #0                              ; B34B E9 00
        sta  rRX+1                           ; B34D 85 02
        lda  rT                              ; B34F A5 09
        sta  rRX                             ; B351 85 01
        sax                                  ; B353 22
        tax                                  ; B354 AA
        clc                                  ; B355 18
        lda  rRU                             ; B356 A5 05
        adc  #2                              ; B358 69 02
        sta  rRU                             ; B35A 85 05
        bcc  loc_B360                        ; B35C 90 02
        inc  rRU+1                           ; B35E E6 06
loc_B360:
        txa                                  ; B360 8A

; ---- A = attribute, X = video address, U = text: 0 skips a cell, '/' starts a new record, '?' ends
print_string_body:
        ldy  #80                             ; B361 A0 50                6F6F LDB ,U+
        tax                                  ; B363 AA
        lda  (rRU),y                         ; B364 B1 05
        sta  rB                              ; B366 85 00
        sax                                  ; B368 22
        inc  rRU                             ; B369 E6 05
        bne  loc_B36F                        ; B36B D0 02
        inc  rRU+1                           ; B36D E6 06
loc_B36F:
        ldx  rB                              ; B36F A6 00
        beq  loc_B39B                        ; B371 F0 28                6F71 BEQ loc_6F83
        ldx  rB                              ; B373 A6 00                6F73 CMPB #$3F
        cpx  #$3F                            ; B375 E0 3F
        bne  loc_B37C                        ; B377 D0 03                6F75 BEQ loc_6FB3
        jmp  loc_B44A                        ; B379 4C 4A B4
loc_B37C:
        ldx  rB                              ; B37C A6 00                6F77 CMPB #$2F
        cpx  #$2F                            ; B37E E0 2F
        beq  loc_B33E                        ; B380 F0 BC                6F79 BEQ loc_6F6D
        tax                                  ; B382 AA                   6F7B SUBB #$30
        lda  rB                              ; B383 A5 00
        sec                                  ; B385 38
        sbc  #$30                            ; B386 E9 30
        sta  rB                              ; B388 85 00
        sax                                  ; B38A 22
        ldy  #80                             ; B38B A0 50                6F7D STA >-$400,X
        jsr  vput4X                          ; B38D 20 29 E5
        ldy  #80                             ; B390 A0 50                6F81 STB ,X
        tax                                  ; B392 AA
        lda  rB                              ; B393 A5 00
        phx                                  ; B395 DA
        jsr  vputX                           ; B396 20 F6 E4
        plx                                  ; B399 FA
        sax                                  ; B39A 22
loc_B39B:
        tax                                  ; B39B AA                   6F83 LEAX <-$20,X
        sec                                  ; B39C 38
        lda  rRX                             ; B39D A5 01
        sbc  #32                             ; B39F E9 20
        sta  rRX                             ; B3A1 85 01
        bcs  loc_B3A7                        ; B3A3 B0 02
        dec  rRX+1                           ; B3A5 C6 02
loc_B3A7:
        txa                                  ; B3A7 8A
        ldx  rRX+1                           ; B3A8 A6 02                6F86 CMPX #$3C00   ; wrap inside video RAM
        cpx  #>($3C00-80)                    ; B3AA E0 3B
        bne  loc_B3B2                        ; B3AC D0 04
        ldx  rRX                             ; B3AE A6 01
        cpx  #<($3C00-80)                    ; B3B0 E0 B0
loc_B3B2:
        bcs  print_string_body               ; B3B2 B0 AD                6F89 BCC print_string_body
        tax                                  ; B3B4 AA                   6F8B LEAX >$400,X
        clc                                  ; B3B5 18
        lda  rRX                             ; B3B6 A5 01
        adc  #<(1024)                        ; B3B8 69 00
        sta  rRX                             ; B3BA 85 01
        lda  rRX+1                           ; B3BC A5 02
        adc  #>(1024)                        ; B3BE 69 04
        sta  rRX+1                           ; B3C0 85 02
        txa                                  ; B3C2 8A
        bra  print_string_body               ; B3C3 80 9C                6F8F BRA print_string_body
erase_string:
        ldx  #<(msg_ptr_tbl-80)              ; B3C5 A2 0F                6F91 LDX #msg_ptr_tbl
        stx  rRX                             ; B3C7 86 01
        ldx  #>(msg_ptr_tbl-80)              ; B3C9 A2 CC
        stx  rRX+1                           ; B3CB 86 02
        tax                                  ; B3CD AA                   6F94 LDU B,X
        lda  rB                              ; B3CE A5 00
        clc                                  ; B3D0 18
        adc  #81                             ; B3D1 69 51
        tay                                  ; B3D3 A8
        txa                                  ; B3D4 8A
        lda  (rRX),y                         ; B3D5 B1 01
        sec                                  ; B3D7 38
        sbc  #80                             ; B3D8 E9 50
        sta  rRU                             ; B3DA 85 05
        dey                                  ; B3DC 88
        lda  (rRX),y                         ; B3DD B1 01
        sbc  #0                              ; B3DF E9 00
        sta  rRU+1                           ; B3E1 85 06
        lda  text_attr                       ; B3E3 AD 60 2A             6F96 LDA <text_attr
loc_B3E6:
        ldy  #81                             ; B3E6 A0 51                6F98 LDX ,U++
        tax                                  ; B3E8 AA
        lda  (rRU),y                         ; B3E9 B1 05
        sec                                  ; B3EB 38
        sbc  #80                             ; B3EC E9 50
        sta  rT                              ; B3EE 85 09
        dey                                  ; B3F0 88
        lda  (rRU),y                         ; B3F1 B1 05
        sbc  #0                              ; B3F3 E9 00
        sta  rRX+1                           ; B3F5 85 02
        lda  rT                              ; B3F7 A5 09
        sta  rRX                             ; B3F9 85 01
        sax                                  ; B3FB 22
        tax                                  ; B3FC AA
        clc                                  ; B3FD 18
        lda  rRU                             ; B3FE A5 05
        adc  #2                              ; B400 69 02
        sta  rRU                             ; B402 85 05
        bcc  loc_B408                        ; B404 90 02
        inc  rRU+1                           ; B406 E6 06
loc_B408:
        txa                                  ; B408 8A
loc_B409:
        ldy  #80                             ; B409 A0 50                6F9A LDB ,U+
        tax                                  ; B40B AA
        lda  (rRU),y                         ; B40C B1 05
        sta  rB                              ; B40E 85 00
        sax                                  ; B410 22
        inc  rRU                             ; B411 E6 05
        bne  loc_B417                        ; B413 D0 02
        inc  rRU+1                           ; B415 E6 06
loc_B417:
        ldx  rB                              ; B417 A6 00
        beq  loc_B43B                        ; B419 F0 20                6F9C BEQ loc_6FAE
        ldx  rB                              ; B41B A6 00                6F9E CMPB #$3F
        cpx  #$3F                            ; B41D E0 3F
        beq  loc_B44A                        ; B41F F0 29                6FA0 BEQ loc_6FB3
        ldx  rB                              ; B421 A6 00                6FA2 CMPB #$2F
        cpx  #$2F                            ; B423 E0 2F
        beq  loc_B3E6                        ; B425 F0 BF                6FA4 BEQ loc_6F98
        ldx  #$10                            ; B427 A2 10                6FA6 LDB #$10
        stx  rB                              ; B429 86 00
        ldy  #80                             ; B42B A0 50                6FA8 STB ,X
        tax                                  ; B42D AA
        lda  rB                              ; B42E A5 00
        phx                                  ; B430 DA
        jsr  vputX                           ; B431 20 F6 E4
        plx                                  ; B434 FA
        sax                                  ; B435 22
        ldy  #80                             ; B436 A0 50                6FAA STA >-$400,X
        jsr  vput4X                          ; B438 20 29 E5
loc_B43B:
        tax                                  ; B43B AA                   6FAE LEAX <-$20,X
        sec                                  ; B43C 38
        lda  rRX                             ; B43D A5 01
        sbc  #32                             ; B43F E9 20
        sta  rRX                             ; B441 85 01
        bcs  loc_B447                        ; B443 B0 02
        dec  rRX+1                           ; B445 C6 02
loc_B447:
        txa                                  ; B447 8A
        bra  loc_B409                        ; B448 80 BF                6FB1 BRA loc_6F9A
loc_B44A:
        rts                                  ; B44A 60                   6FB3 RTS
defer_string:
        lda  #$01                            ; B44B A9 01                6FB4 LDA #$01
        sta  pending_text_flag               ; B44D 8D 69 2A             6FB6 STA <pending_text_flag   ; no reader of these three variables found in the listing
        ldx  #<(msg_ptr_tbl-80)              ; B450 A2 0F                6FB8 LDX #msg_ptr_tbl
        stx  rRX                             ; B452 86 01
        ldx  #>(msg_ptr_tbl-80)              ; B454 A2 CC
        stx  rRX+1                           ; B456 86 02
        lda  rB                              ; B458 A5 00                6FBB ANDB #$7F
        and  #$7F                            ; B45A 29 7F
        sta  rB                              ; B45C 85 00
        tax                                  ; B45E AA                   6FBD LDU B,X
        lda  rB                              ; B45F A5 00
        clc                                  ; B461 18
        adc  #81                             ; B462 69 51
        tay                                  ; B464 A8
        txa                                  ; B465 8A
        lda  (rRX),y                         ; B466 B1 01
        sec                                  ; B468 38
        sbc  #80                             ; B469 E9 50
        sta  rRU                             ; B46B 85 05
        dey                                  ; B46D 88
        lda  (rRX),y                         ; B46E B1 01
        sbc  #0                              ; B470 E9 00
        sta  rRU+1                           ; B472 85 06
        ldy  #81                             ; B474 A0 51                6FBF LDX ,U++
        lda  (rRU),y                         ; B476 B1 05
        sec                                  ; B478 38
        sbc  #80                             ; B479 E9 50
        sta  rT                              ; B47B 85 09
        dey                                  ; B47D 88
        lda  (rRU),y                         ; B47E B1 05
        sbc  #0                              ; B480 E9 00
        sta  rRX+1                           ; B482 85 02
        lda  rT                              ; B484 A5 09
        sta  rRX                             ; B486 85 01
        tax                                  ; B488 AA
        clc                                  ; B489 18
        lda  rRU                             ; B48A A5 05
        adc  #2                              ; B48C 69 02
        sta  rRU                             ; B48E 85 05
        bcc  loc_B494                        ; B490 90 02
        inc  rRU+1                           ; B492 E6 06
loc_B494:
        txa                                  ; B494 8A
        clc                                  ; B495 18                   6FC1 STX <pending_text_vram
        lda  rRX                             ; B496 A5 01
        adc  #80                             ; B498 69 50
        sta  pending_text_vram+1             ; B49A 8D 67 2A
        lda  rRX+1                           ; B49D A5 02
        adc  #0                              ; B49F 69 00
        sta  pending_text_vram               ; B4A1 8D 66 2A
        clc                                  ; B4A4 18                   6FC3 STU <pending_text_ptr
        lda  rRU                             ; B4A5 A5 05
        adc  #80                             ; B4A7 69 50
        sta  pending_text_ptr+1              ; B4A9 8D 65 2A
        lda  rRU+1                           ; B4AC A5 06
        adc  #0                              ; B4AE 69 00
        sta  pending_text_ptr                ; B4B0 8D 64 2A
        rts                                  ; B4B3 60                   6FC5 RTS

; ---- Task 2
task_set_text_attr:
        ldx  rB                              ; B4B4 A6 00                6FC6 STB <text_attr
        stx  text_attr                       ; B4B6 8E 60 2A
        rts                                  ; B4B9 60                   6FC8 RTS

; ---- Task 3
task_set_digit_attr:
        ldx  rB                              ; B4BA A6 00                6FC9 STB <digit_attr
        stx  digit_attr                      ; B4BC 8E 61 2A
        rts                                  ; B4BF 60                   6FCB RTS

; ---- Task 4: add points entry B of table $BF83 to the score, update hi_score, redraw
task_add_score:
        lda  game_active                     ; B4C0 AD 1E 2A             6FCC LDA <game_active
        bne  loc_B4C8                        ; B4C3 D0 03                6FCE BEQ loc_7030
        jmp  loc_B5FF                        ; B4C5 4C FF B5
loc_B4C8:
        asl  rB                              ; B4C8 06 00                6FD0 LSLB
        ldx  #<(score_value_ptr_tbl-80)      ; B4CA A2 22                6FD1 LDY #score_value_ptr_tbl   ; entry 0 points at variable_points in RAM, the rest at ROM values
        stx  rRY                             ; B4CC 86 03
        ldx  #>(score_value_ptr_tbl-80)      ; B4CE A2 CD
        stx  rRY+1                           ; B4D0 86 04
        ldx  #<(stage_timer-80)              ; B4D2 A2 35                6FD5 LDX #stage_timer
        stx  rRX                             ; B4D4 86 01
        ldx  #>(stage_timer-80)              ; B4D6 A2 2A
        stx  rRX+1                           ; B4D8 86 02
        tax                                  ; B4DA AA                   6FD8 LDY B,Y
        lda  rB                              ; B4DB A5 00
        clc                                  ; B4DD 18
        adc  #81                             ; B4DE 69 51
        tay                                  ; B4E0 A8
        txa                                  ; B4E1 8A
        lda  (rRY),y                         ; B4E2 B1 03
        sec                                  ; B4E4 38
        sbc  #80                             ; B4E5 E9 50
        sta  rT                              ; B4E7 85 09
        dey                                  ; B4E9 88
        lda  (rRY),y                         ; B4EA B1 03
        sbc  #0                              ; B4EC E9 00
        sta  rRY+1                           ; B4EE 85 04
        lda  rT                              ; B4F0 A5 09
        sta  rRY                             ; B4F2 85 03
        ldx  rRX                             ; B4F4 A6 01                6FDB LDA ,-X
        bne  loc_B4FA                        ; B4F6 D0 02
        dec  rRX+1                           ; B4F8 C6 02
loc_B4FA:
        dec  rRX                             ; B4FA C6 01
        ldy  #80                             ; B4FC A0 50
        lda  (rRX),y                         ; B4FE B1 01
        ldx  rRY                             ; B500 A6 03                6FDD ADDA ,-Y
        bne  loc_B506                        ; B502 D0 02
        dec  rRY+1                           ; B504 C6 04
loc_B506:
        dec  rRY                             ; B506 C6 03
        ldy  #80                             ; B508 A0 50
        sed                                  ; B50A F8
        clc                                  ; B50B 18
        adc  (rRY),y                         ; B50C 71 03
        cld                                  ; B50E D8
        ; 6FDF DAA  (no code needed here)
        ldy  #80                             ; B50F A0 50                6FE0 STA ,X
        sta  (rRX),y                         ; B511 91 01
        ldx  rRX                             ; B513 A6 01                6FE2 LDA ,-X
        bne  loc_B519                        ; B515 D0 02
        dec  rRX+1                           ; B517 C6 02
loc_B519:
        dec  rRX                             ; B519 C6 01
        ldy  #80                             ; B51B A0 50
        lda  (rRX),y                         ; B51D B1 01
        ldx  rRY                             ; B51F A6 03                6FE4 ADCA ,-Y
        bne  loc_B525                        ; B521 D0 02
        dec  rRY+1                           ; B523 C6 04
loc_B525:
        dec  rRY                             ; B525 C6 03
        ldy  #80                             ; B527 A0 50
        sed                                  ; B529 F8
        adc  (rRY),y                         ; B52A 71 03
        cld                                  ; B52C D8
        ; 6FE6 DAA  (no code needed here)
        ldy  #80                             ; B52D A0 50                6FE7 STA ,X
        sta  (rRX),y                         ; B52F 91 01
        ldx  rRX                             ; B531 A6 01                6FE9 LDA ,-X
        bne  loc_B537                        ; B533 D0 02
        dec  rRX+1                           ; B535 C6 02
loc_B537:
        dec  rRX                             ; B537 C6 01
        ldy  #80                             ; B539 A0 50
        lda  (rRX),y                         ; B53B B1 01
        ldx  rRY                             ; B53D A6 03                6FEB ADCA ,-Y
        bne  loc_B543                        ; B53F D0 02
        dec  rRY+1                           ; B541 C6 04
loc_B543:
        dec  rRY                             ; B543 C6 03
        ldy  #80                             ; B545 A0 50
        sed                                  ; B547 F8
        adc  (rRY),y                         ; B548 71 03
        cld                                  ; B54A D8
        ; 6FED DAA  (no code needed here)
        ldy  #80                             ; B54B A0 50                6FEE STA ,X
        sta  (rRX),y                         ; B54D 91 01
        ldx  rRX                             ; B54F A6 01                6FF0 LDA ,-X
        bne  loc_B555                        ; B551 D0 02
        dec  rRX+1                           ; B553 C6 02
loc_B555:
        dec  rRX                             ; B555 C6 01
        ldy  #80                             ; B557 A0 50
        lda  (rRX),y                         ; B559 B1 01
        ldx  rRY                             ; B55B A6 03                6FF2 ADCA ,-Y
        bne  loc_B561                        ; B55D D0 02
        dec  rRY+1                           ; B55F C6 04
loc_B561:
        dec  rRY                             ; B561 C6 03
        ldy  #80                             ; B563 A0 50
        sed                                  ; B565 F8
        adc  (rRY),y                         ; B566 71 03
        cld                                  ; B568 D8
        ; 6FF4 DAA  (no code needed here)
        ldy  #80                             ; B569 A0 50                6FF5 STA ,X
        sta  (rRX),y                         ; B56B 91 01
        ldy  #81                             ; B56D A0 51                6FF7 LDD ,X
        lda  (rRX),y                         ; B56F B1 01
        sta  rB                              ; B571 85 00
        dey                                  ; B573 88
        lda  (rRX),y                         ; B574 B1 01
        cmp  hi_score                        ; B576 CD F0 2A             6FF9 CMPD <hi_score   ; new high score?
        bne  loc_B580                        ; B579 D0 05
        ldx  rB                              ; B57B A6 00
        cpx  hi_score+1                      ; B57D EC F1 2A
loc_B580:
        beq  loc_B584                        ; B580 F0 02                6FFC BHI loc_7007
        bcs  loc_B59B                        ; B582 B0 17
loc_B584:
        bcc  loc_B5DC                        ; B584 90 56                6FFE BCS loc_701C
        ldy  #83                             ; B586 A0 53                7000 LDD <<2,X
        lda  (rRX),y                         ; B588 B1 01
        sta  rB                              ; B58A 85 00
        dey                                  ; B58C 88
        lda  (rRX),y                         ; B58D B1 01
        cmp  hi_score_2                      ; B58F CD F2 2A             7002 CMPD <hi_score_2
        bne  loc_B599                        ; B592 D0 05
        ldx  rB                              ; B594 A6 00
        cpx  hi_score_2+1                    ; B596 EC F3 2A
loc_B599:
        bcc  loc_B5DC                        ; B599 90 41                7005 BCS loc_701C
loc_B59B:
        ldx  #<(hi_score-80)                 ; B59B A2 A0                7007 LDU #hi_score
        stx  rRU                             ; B59D 86 05
        ldx  #>(hi_score-80)                 ; B59F A2 2A
        stx  rRU+1                           ; B5A1 86 06
        ldy  #81                             ; B5A3 A0 51                700A LDD ,X
        lda  (rRX),y                         ; B5A5 B1 01
        sta  rB                              ; B5A7 85 00
        dey                                  ; B5A9 88
        lda  (rRX),y                         ; B5AA B1 01
        ldy  #80                             ; B5AC A0 50                700C STD ,U
        sta  (rRU),y                         ; B5AE 91 05
        iny                                  ; B5B0 C8
        lda  rB                              ; B5B1 A5 00
        sta  (rRU),y                         ; B5B3 91 05
        ldy  #83                             ; B5B5 A0 53                700E LDD <<2,X
        lda  (rRX),y                         ; B5B7 B1 01
        sta  rB                              ; B5B9 85 00
        dey                                  ; B5BB 88
        lda  (rRX),y                         ; B5BC B1 01
        ldy  #82                             ; B5BE A0 52                7010 STD <<2,U
        sta  (rRU),y                         ; B5C0 91 05
        iny                                  ; B5C2 C8
        lda  rB                              ; B5C3 A5 00
        sta  (rRU),y                         ; B5C5 91 05
        stz  rB                              ; B5C7 64 00                7012 LDB #$00
        ldx  #<(hi_score-80)                 ; B5C9 A2 A0                7014 LDU #hi_score
        stx  rRU                             ; B5CB 86 05
        ldx  #>(hi_score-80)                 ; B5CD A2 2A
        stx  rRU+1                           ; B5CF 86 06
        ldx  #<(vram_3E20-80)                ; B5D1 A2 D0                7017 LDX #vram_3E20
        stx  rRX                             ; B5D3 86 01
        ldx  #>(vram_3E20-80)                ; B5D5 A2 3D
        stx  rRX+1                           ; B5D7 86 02
        jsr  draw_score_6digits              ; B5D9 20 00 B6             701A BSR draw_score_6digits
loc_B5DC:
        ldx  #<(vram_3F60-80)                ; B5DC A2 10                701C LDX #vram_3F60
        stx  rRX                             ; B5DE 86 01
        ldx  #>(vram_3F60-80)                ; B5E0 A2 3F
        stx  rRX+1                           ; B5E2 86 02
        ldx  #<(score-80)                    ; B5E4 A2 31                701F LDU #score
        stx  rRU                             ; B5E6 86 05
        ldx  #>(score-80)                    ; B5E8 A2 2A
        stx  rRU+1                           ; B5EA 86 06
        stz  rB                              ; B5EC 64 00                7022 LDB #$00
        ldx  cur_player                      ; B5EE AE 1C 2A             7024 TST <cur_player
        beq  loc_B5FD                        ; B5F1 F0 0A                7026 BEQ loc_702D
        ldx  #<(vram_3CE0-80)                ; B5F3 A2 90                7028 LDX #vram_3CE0
        stx  rRX                             ; B5F5 86 01
        ldx  #>(vram_3CE0-80)                ; B5F7 A2 3C
        stx  rRX+1                           ; B5F9 86 02
        stz  rB                              ; B5FB 64 00                702B LDB #$00
loc_B5FD:
        bra  draw_score_6digits              ; B5FD 80 01                702D JMP draw_score_6digits
loc_B5FF:
        rts                                  ; B5FF 60                   7030 RTS

; ---- U = 4 BCD bytes, X = video, B = attribute: low 6 digits, leading zeros skipped
draw_score_6digits:
        ldy  #80                             ; B600 A0 50                7031 TST ,U
        lda  (rRU),y                         ; B602 B1 05
        beq  loc_B609                        ; B604 F0 03                7033 BNE loc_709E
        jmp  loc_B68B                        ; B606 4C 8B B6
loc_B609:
        bra  loc_B629                        ; B609 80 1E                7035 BRA loc_7050

; ---- Same as draw_score_6digits for all 8 digits, blanking leading zeros with tile $10
draw_bcd_8digits:
        ldy  #80                             ; B60B A0 50                7037 LDA ,U
        lda  (rRU),y                         ; B60D B1 05
        lsr  a                               ; B60F 4A                   7039 LSRA
        lsr  a                               ; B610 4A                   703A LSRA
        lsr  a                               ; B611 4A                   703B LSRA
        lsr  a                               ; B612 4A                   703C LSRA
        and  #$0F                            ; B613 29 0F                703D ANDA #$0F
        bne  loc_B675                        ; B615 D0 5E                703F BNE loc_708E
        lda  #$10                            ; B617 A9 10                7041 LDA #$10
        jsr  put_digit                       ; B619 20 CA B6             7043 LBSR put_digit
        ldy  #80                             ; B61C A0 50                7046 LDA ,U
        lda  (rRU),y                         ; B61E B1 05
        and  #$0F                            ; B620 29 0F                7048 ANDA #$0F
        bne  loc_B682                        ; B622 D0 5E                704A BNE loc_7098
        lda  #$10                            ; B624 A9 10                704C LDA #$10
        jsr  put_digit                       ; B626 20 CA B6             704E BSR put_digit
loc_B629:
        ldy  #81                             ; B629 A0 51                7050 LDA <<1,U
        lda  (rRU),y                         ; B62B B1 05
        lsr  a                               ; B62D 4A                   7052 LSRA
        lsr  a                               ; B62E 4A                   7053 LSRA
        lsr  a                               ; B62F 4A                   7054 LSRA
        lsr  a                               ; B630 4A                   7055 LSRA
        and  #$0F                            ; B631 29 0F                7056 ANDA #$0F
        bne  loc_B68B                        ; B633 D0 56                7058 BNE loc_709E
        lda  #$10                            ; B635 A9 10                705A LDA #$10
        jsr  put_digit                       ; B637 20 CA B6             705C BSR put_digit
        ldy  #81                             ; B63A A0 51                705E LDA <<1,U
        lda  (rRU),y                         ; B63C B1 05
        and  #$0F                            ; B63E 29 0F                7060 ANDA #$0F
        bne  loc_B698                        ; B640 D0 56                7062 BNE loc_70A8
        lda  #$10                            ; B642 A9 10                7064 LDA #$10
        jsr  put_digit                       ; B644 20 CA B6             7066 BSR put_digit
        ldy  #82                             ; B647 A0 52                7068 LDA <<2,U
        lda  (rRU),y                         ; B649 B1 05
        lsr  a                               ; B64B 4A                   706A LSRA
        lsr  a                               ; B64C 4A                   706B LSRA
        lsr  a                               ; B64D 4A                   706C LSRA
        lsr  a                               ; B64E 4A                   706D LSRA
        and  #$0F                            ; B64F 29 0F                706E ANDA #$0F
        bne  loc_B6A1                        ; B651 D0 4E                7070 BNE loc_70AE
        lda  #$10                            ; B653 A9 10                7072 LDA #$10
        jsr  put_digit                       ; B655 20 CA B6             7074 BSR put_digit
        ldy  #82                             ; B658 A0 52                7076 LDA <<2,U
        lda  (rRU),y                         ; B65A B1 05
        and  #$0F                            ; B65C 29 0F                7078 ANDA #$0F
        bne  loc_B6AE                        ; B65E D0 4E                707A BNE loc_70B8
        lda  #$10                            ; B660 A9 10                707C LDA #$10
        jsr  put_digit                       ; B662 20 CA B6             707E BSR put_digit
        ldy  #83                             ; B665 A0 53                7080 LDA <<3,U
        lda  (rRU),y                         ; B667 B1 05
        lsr  a                               ; B669 4A                   7082 LSRA
        lsr  a                               ; B66A 4A                   7083 LSRA
        lsr  a                               ; B66B 4A                   7084 LSRA
        lsr  a                               ; B66C 4A                   7085 LSRA
        and  #$0F                            ; B66D 29 0F                7086 ANDA #$0F
        bne  loc_B6B7                        ; B66F D0 46                7088 BNE loc_70BE
        lda  #$10                            ; B671 A9 10                708A LDA #$10
        bra  loc_B6C1                        ; B673 80 4C                708C BRA loc_70C6
loc_B675:
        ldy  #80                             ; B675 A0 50                708E LDA ,U
        lda  (rRU),y                         ; B677 B1 05
        lsr  a                               ; B679 4A                   7090 LSRA
        lsr  a                               ; B67A 4A                   7091 LSRA
        lsr  a                               ; B67B 4A                   7092 LSRA
        lsr  a                               ; B67C 4A                   7093 LSRA
        and  #$0F                            ; B67D 29 0F                7094 ANDA #$0F
        jsr  put_digit                       ; B67F 20 CA B6             7096 BSR put_digit
loc_B682:
        ldy  #80                             ; B682 A0 50                7098 LDA ,U
        lda  (rRU),y                         ; B684 B1 05
        and  #$0F                            ; B686 29 0F                709A ANDA #$0F
        jsr  put_digit                       ; B688 20 CA B6             709C BSR put_digit
loc_B68B:
        ldy  #81                             ; B68B A0 51                709E LDA <<1,U
        lda  (rRU),y                         ; B68D B1 05
        lsr  a                               ; B68F 4A                   70A0 LSRA
        lsr  a                               ; B690 4A                   70A1 LSRA
        lsr  a                               ; B691 4A                   70A2 LSRA
        lsr  a                               ; B692 4A                   70A3 LSRA
        and  #$0F                            ; B693 29 0F                70A4 ANDA #$0F
        jsr  put_digit                       ; B695 20 CA B6             70A6 BSR put_digit
loc_B698:
        ldy  #81                             ; B698 A0 51                70A8 LDA <<1,U
        lda  (rRU),y                         ; B69A B1 05
        and  #$0F                            ; B69C 29 0F                70AA ANDA #$0F
        jsr  put_digit                       ; B69E 20 CA B6             70AC BSR put_digit
loc_B6A1:
        ldy  #82                             ; B6A1 A0 52                70AE LDA <<2,U
        lda  (rRU),y                         ; B6A3 B1 05
        lsr  a                               ; B6A5 4A                   70B0 LSRA
        lsr  a                               ; B6A6 4A                   70B1 LSRA
        lsr  a                               ; B6A7 4A                   70B2 LSRA
        lsr  a                               ; B6A8 4A                   70B3 LSRA
        and  #$0F                            ; B6A9 29 0F                70B4 ANDA #$0F
        jsr  put_digit                       ; B6AB 20 CA B6             70B6 BSR put_digit
loc_B6AE:
        ldy  #82                             ; B6AE A0 52                70B8 LDA <<2,U
        lda  (rRU),y                         ; B6B0 B1 05
        and  #$0F                            ; B6B2 29 0F                70BA ANDA #$0F
        jsr  put_digit                       ; B6B4 20 CA B6             70BC BSR put_digit
loc_B6B7:
        ldy  #83                             ; B6B7 A0 53                70BE LDA <<3,U
        lda  (rRU),y                         ; B6B9 B1 05
        lsr  a                               ; B6BB 4A                   70C0 LSRA
        lsr  a                               ; B6BC 4A                   70C1 LSRA
        lsr  a                               ; B6BD 4A                   70C2 LSRA
        lsr  a                               ; B6BE 4A                   70C3 LSRA
        and  #$0F                            ; B6BF 29 0F                70C4 ANDA #$0F
loc_B6C1:
        jsr  put_digit                       ; B6C1 20 CA B6             70C6 BSR put_digit
        ldy  #83                             ; B6C4 A0 53                70C8 LDA <<3,U
        lda  (rRU),y                         ; B6C6 B1 05
        and  #$0F                            ; B6C8 29 0F                70CA ANDA #$0F

; ---- Write tile A, attribute B, advance one character cell (X - $20)
put_digit:
        ldy  #80                             ; B6CA A0 50                70CC STB >-$400,X
        tax                                  ; B6CC AA
        lda  rB                              ; B6CD A5 00
        phx                                  ; B6CF DA
        jsr  vput4X                          ; B6D0 20 29 E5
        plx                                  ; B6D3 FA
        sax                                  ; B6D4 22
        ldy  #80                             ; B6D5 A0 50                70D0 STA ,X
        jsr  vputX                           ; B6D7 20 F6 E4
        tax                                  ; B6DA AA                   70D2 LEAX <-$20,X
        sec                                  ; B6DB 38
        lda  rRX                             ; B6DC A5 01
        sbc  #32                             ; B6DE E9 20
        sta  rRX                             ; B6E0 85 01
        bcs  loc_B6E6                        ; B6E2 B0 02
        dec  rRX+1                           ; B6E4 C6 02
loc_B6E6:
        txa                                  ; B6E6 8A
        rts                                  ; B6E7 60                   70D5 RTS

; ---- Task 5: B = 0 all, 1 player in turn, 2 other player (4th table entry $70F5 = hi score)
task_reset_score:
        asl  rB                              ; B6E8 06 00                70D6 LSLB
        ldx  #<(score_clear_tbl-80)          ; B6EA A2 66                70D7 LDY #score_clear_tbl
        stx  rRY                             ; B6EC 86 03
        ldx  #>(score_clear_tbl-80)          ; B6EE A2 CD
        stx  rRY+1                           ; B6F0 86 04
        lda  rB                              ; B6F2 A5 00                70DB JMP [B,Y]
        clc                                  ; B6F4 18
        adc  #80                             ; B6F5 69 50
        tay                                  ; B6F7 A8
        lda  (rRY),y                         ; B6F8 B1 03
        sta  rJ+1                            ; B6FA 85 0C
        iny                                  ; B6FC C8
        lda  (rRY),y                         ; B6FD B1 03
        sta  rJ                              ; B6FF 85 0B
        jmp  (rJ+$2000)                      ; B701 6C 0B 20
reset_current_score:
        ldx  #<(score-80)                    ; B704 A2 31                70DD LDX #score
        stx  rRX                             ; B706 86 01
        ldx  #>(score-80)                    ; B708 A2 2A
        stx  rRX+1                           ; B70A 86 02
        ldx  cur_player                      ; B70C AE 1C 2A             70E0 TST <cur_player
        beq  loc_B719                        ; B70F F0 08                70E2 BEQ loc_70E7
        ldx  #<(other_score_end-80)          ; B711 A2 7C                70E4 LDX #other_score_end   ; original slip, harmless (block is re-initialised right after): $2BCC is 3 bytes past the swapped score copy at other_player_score
        stx  rRX                             ; B713 86 01
        ldx  #>(other_score_end-80)          ; B715 A2 2B
        stx  rRX+1                           ; B717 86 02
loc_B719:
        bra  clear_4_bytes                   ; B719 80 29                70E7 BRA clear_4_bytes
reset_other_score:
        ldx  #<(other_score_end-80)          ; B71B A2 7C                70E9 LDX #other_score_end
        stx  rRX                             ; B71D 86 01
        ldx  #>(other_score_end-80)          ; B71F A2 2B
        stx  rRX+1                           ; B721 86 02
        ldx  cur_player                      ; B723 AE 1C 2A             70EC TST <cur_player
        beq  loc_B730                        ; B726 F0 08                70EE BEQ loc_70F3
        ldx  #<(score-80)                    ; B728 A2 31                70F0 LDX #score
        stx  rRX                             ; B72A 86 01
        ldx  #>(score-80)                    ; B72C A2 2A
        stx  rRX+1                           ; B72E 86 02
loc_B730:
        bra  clear_4_bytes                   ; B730 80 12                70F3 BRA clear_4_bytes
reset_hi_score:
        ldx  #<(hi_score-80)                 ; B732 A2 A0                70F5 LDX #hi_score
        stx  rRX                             ; B734 86 01
        ldx  #>(hi_score-80)                 ; B736 A2 2A
        stx  rRX+1                           ; B738 86 02
        bra  clear_4_bytes                   ; B73A 80 08                70F8 BRA clear_4_bytes
reset_all_scores:
        jsr  reset_current_score             ; B73C 20 04 B7             70FA BSR reset_current_score
        jsr  reset_other_score               ; B73F 20 1B B7             70FC BSR reset_other_score
        bra  reset_hi_score                  ; B742 80 EE                70FE BRA reset_hi_score
clear_4_bytes:
        ldy  #80                             ; B744 A0 50                7100 CLR ,X+
        cla                                  ; B746 62
        sta  (rRX),y                         ; B747 91 01
        inc  rRX                             ; B749 E6 01
        bne  loc_B74F                        ; B74B D0 02
        inc  rRX+1                           ; B74D E6 02
loc_B74F:
        ldy  #80                             ; B74F A0 50                7102 CLR ,X+
        cla                                  ; B751 62
        sta  (rRX),y                         ; B752 91 01
        inc  rRX                             ; B754 E6 01
        bne  loc_B75A                        ; B756 D0 02
        inc  rRX+1                           ; B758 E6 02
loc_B75A:
        ldy  #80                             ; B75A A0 50                7104 CLR ,X+
        cla                                  ; B75C 62
        sta  (rRX),y                         ; B75D 91 01
        inc  rRX                             ; B75F E6 01
        bne  loc_B765                        ; B761 D0 02
        inc  rRX+1                           ; B763 E6 02
loc_B765:
        ldy  #80                             ; B765 A0 50                7106 CLR ,X
        cla                                  ; B767 62
        sta  (rRX),y                         ; B768 91 01
        rts                                  ; B76A 60                   7108 RTS

; ---- Task 6: B = 0 all scores, 1 player 1, 2 player 2, 3 hi score
task_draw_score:
        ldx  rB                              ; B76B A6 00                7109 TSTB
        beq  loc_B77C                        ; B76D F0 0D                710A BEQ loc_7114
        ldx  rB                              ; B76F A6 00                710C CMPB #$02
        cpx  #$02                            ; B771 E0 02
        bcc  loc_B7DA                        ; B773 90 65                710E BCS loc_7142
        bne  loc_B77A                        ; B775 D0 03                7110 BEQ loc_7155
        jmp  loc_B800                        ; B777 4C 00 B8
loc_B77A:
        bra  loc_B7C1                        ; B77A 80 45                7112 BRA loc_7136
loc_B77C:
        ldx  #<(score-80)                    ; B77C A2 31                7114 LDU #score
        stx  rRU                             ; B77E 86 05
        ldx  #>(score-80)                    ; B780 A2 2A
        stx  rRU+1                           ; B782 86 06
        ldx  cur_player                      ; B784 AE 1C 2A             7117 TST <cur_player
        beq  loc_B791                        ; B787 F0 08                7119 BEQ loc_711E
        ldx  #<(other_score_end-80)          ; B789 A2 7C                711B LDU #other_score_end   ; same slip as at $70E4; task 6 is never posted, so this never shows
        stx  rRU                             ; B78B 86 05
        ldx  #>(other_score_end-80)          ; B78D A2 2B
        stx  rRU+1                           ; B78F 86 06
loc_B791:
        ldx  #<(vram_3F60-80)                ; B791 A2 10                711E LDX #vram_3F60
        stx  rRX                             ; B793 86 01
        ldx  #>(vram_3F60-80)                ; B795 A2 3F
        stx  rRX+1                           ; B797 86 02
        ldx  digit_attr                      ; B799 AE 61 2A             7121 LDB <digit_attr
        stx  rB                              ; B79C 86 00
        jsr  draw_bcd_8digits                ; B79E 20 0B B6             7123 LBSR draw_bcd_8digits
        ldx  #<(score-80)                    ; B7A1 A2 31                7126 LDU #score
        stx  rRU                             ; B7A3 86 05
        ldx  #>(score-80)                    ; B7A5 A2 2A
        stx  rRU+1                           ; B7A7 86 06
        ldx  cur_player                      ; B7A9 AE 1C 2A             7129 TST <cur_player
        bne  loc_B7B6                        ; B7AC D0 08                712B BNE loc_7130
        ldx  #<(other_score_end-80)          ; B7AE A2 7C                712D LDU #other_score_end
        stx  rRU                             ; B7B0 86 05
        ldx  #>(other_score_end-80)          ; B7B2 A2 2B
        stx  rRU+1                           ; B7B4 86 06
loc_B7B6:
        ldx  #<(vram_3CE0-80)                ; B7B6 A2 90                7130 LDX #vram_3CE0
        stx  rRX                             ; B7B8 86 01
        ldx  #>(vram_3CE0-80)                ; B7BA A2 3C
        stx  rRX+1                           ; B7BC 86 02
        jsr  draw_bcd_8digits                ; B7BE 20 0B B6             7133 LBSR draw_bcd_8digits
loc_B7C1:
        ldx  #<(hi_score-80)                 ; B7C1 A2 A0                7136 LDU #hi_score
        stx  rRU                             ; B7C3 86 05
        ldx  #>(hi_score-80)                 ; B7C5 A2 2A
        stx  rRU+1                           ; B7C7 86 06
        ldx  #<(vram_3E20-80)                ; B7C9 A2 D0                7139 LDX #vram_3E20
        stx  rRX                             ; B7CB 86 01
        ldx  #>(vram_3E20-80)                ; B7CD A2 3D
        stx  rRX+1                           ; B7CF 86 02
        ldx  digit_attr                      ; B7D1 AE 61 2A             713C LDB <digit_attr
        stx  rB                              ; B7D4 86 00
        jsr  draw_bcd_8digits                ; B7D6 20 0B B6             713E JSR draw_bcd_8digits
        rts                                  ; B7D9 60                   7141 RTS
loc_B7DA:
        ldx  #<(score-80)                    ; B7DA A2 31                7142 LDU #score
        stx  rRU                             ; B7DC 86 05
        ldx  #>(score-80)                    ; B7DE A2 2A
        stx  rRU+1                           ; B7E0 86 06
        ldx  cur_player                      ; B7E2 AE 1C 2A             7145 TST <cur_player
        beq  loc_B7EF                        ; B7E5 F0 08                7147 BEQ loc_714C
        ldx  #<(other_score_end-80)          ; B7E7 A2 7C                7149 LDU #other_score_end
        stx  rRU                             ; B7E9 86 05
        ldx  #>(other_score_end-80)          ; B7EB A2 2B
        stx  rRU+1                           ; B7ED 86 06
loc_B7EF:
        ldx  #<(vram_3F60-80)                ; B7EF A2 10                714C LDX #vram_3F60
        stx  rRX                             ; B7F1 86 01
        ldx  #>(vram_3F60-80)                ; B7F3 A2 3F
        stx  rRX+1                           ; B7F5 86 02
        ldx  digit_attr                      ; B7F7 AE 61 2A             714F LDB <digit_attr
        stx  rB                              ; B7FA 86 00
        jsr  draw_bcd_8digits                ; B7FC 20 0B B6             7151 JSR draw_bcd_8digits
        rts                                  ; B7FF 60                   7154 RTS
loc_B800:
        ldx  #<(score-80)                    ; B800 A2 31                7155 LDU #score
        stx  rRU                             ; B802 86 05
        ldx  #>(score-80)                    ; B804 A2 2A
        stx  rRU+1                           ; B806 86 06
        ldx  cur_player                      ; B808 AE 1C 2A             7158 TST <cur_player
        bne  loc_B815                        ; B80B D0 08                715A BNE loc_715F
        ldx  #<(other_score_end-80)          ; B80D A2 7C                715C LDU #other_score_end
        stx  rRU                             ; B80F 86 05
        ldx  #>(other_score_end-80)          ; B811 A2 2B
        stx  rRU+1                           ; B813 86 06
loc_B815:
        ldx  #<(vram_3CE0-80)                ; B815 A2 90                715F LDX #vram_3CE0
        stx  rRX                             ; B817 86 01
        ldx  #>(vram_3CE0-80)                ; B819 A2 3C
        stx  rRX+1                           ; B81B 86 02
        ldx  digit_attr                      ; B81D AE 61 2A             7162 LDB <digit_attr
        stx  rB                              ; B820 86 00
        jsr  draw_bcd_8digits                ; B822 20 0B B6             7164 JSR draw_bcd_8digits
        rts                                  ; B825 60                   7167 RTS

; ---- String B of table $BFFF (video address, attribute, text); B bit 7 = erase
print_attr_string:
        ldx  #<(cmsg_ptr_tbl-80)             ; B826 A2 9E                7207 LDX #cmsg_ptr_tbl
        stx  rRX                             ; B828 86 01
        ldx  #>(cmsg_ptr_tbl-80)             ; B82A A2 CD
        stx  rRX+1                           ; B82C 86 02
        asl  rB                              ; B82E 06 00                720A LSLB
        bcs  loc_B8AE                        ; B830 B0 7C                720B BCS loc_722D
        tax                                  ; B832 AA                   720D LDU B,X
        lda  rB                              ; B833 A5 00
        clc                                  ; B835 18
        adc  #81                             ; B836 69 51
        tay                                  ; B838 A8
        txa                                  ; B839 8A
        lda  (rRX),y                         ; B83A B1 01
        sec                                  ; B83C 38
        sbc  #80                             ; B83D E9 50
        sta  rRU                             ; B83F 85 05
        dey                                  ; B841 88
        lda  (rRX),y                         ; B842 B1 01
        sbc  #0                              ; B844 E9 00
        sta  rRU+1                           ; B846 85 06
loc_B848:
        ldy  #81                             ; B848 A0 51                720F LDX ,U++
        lda  (rRU),y                         ; B84A B1 05
        sec                                  ; B84C 38
        sbc  #80                             ; B84D E9 50
        sta  rT                              ; B84F 85 09
        dey                                  ; B851 88
        lda  (rRU),y                         ; B852 B1 05
        sbc  #0                              ; B854 E9 00
        sta  rRX+1                           ; B856 85 02
        lda  rT                              ; B858 A5 09
        sta  rRX                             ; B85A 85 01
        tax                                  ; B85C AA
        clc                                  ; B85D 18
        lda  rRU                             ; B85E A5 05
        adc  #2                              ; B860 69 02
        sta  rRU                             ; B862 85 05
        bcc  loc_B868                        ; B864 90 02
        inc  rRU+1                           ; B866 E6 06
loc_B868:
        txa                                  ; B868 8A
        ldy  #80                             ; B869 A0 50                7211 LDB ,U+
        lda  (rRU),y                         ; B86B B1 05
        sta  rB                              ; B86D 85 00
        inc  rRU                             ; B86F E6 05
        bne  loc_B875                        ; B871 D0 02
        inc  rRU+1                           ; B873 E6 06
loc_B875:
        ldy  #80                             ; B875 A0 50                7213 LDA ,U+
        lda  (rRU),y                         ; B877 B1 05
        inc  rRU                             ; B879 E6 05
        bne  loc_B87F                        ; B87B D0 02
        inc  rRU+1                           ; B87D E6 06
loc_B87F:
        ora  #0                              ; B87F 09 00
        beq  loc_B89E                        ; B881 F0 1B                7215 BEQ loc_7227
        cmp  #$3F                            ; B883 C9 3F                7217 CMPA #$3F
        beq  loc_B8AD                        ; B885 F0 26                7219 BEQ loc_722C
        cmp  #$2F                            ; B887 C9 2F                721B CMPA #$2F
        beq  loc_B848                        ; B889 F0 BD                721D BEQ loc_720F
        sec                                  ; B88B 38                   721F SUBA #$30
        sbc  #$30                            ; B88C E9 30
        ldy  #80                             ; B88E A0 50                7221 STA ,X
        jsr  vputX                           ; B890 20 F6 E4
        ldy  #80                             ; B893 A0 50                7223 STB >-$400,X
        tax                                  ; B895 AA
        lda  rB                              ; B896 A5 00
        phx                                  ; B898 DA
        jsr  vput4X                          ; B899 20 29 E5
        plx                                  ; B89C FA
        sax                                  ; B89D 22
loc_B89E:
        tax                                  ; B89E AA                   7227 LEAX <-$20,X
        sec                                  ; B89F 38
        lda  rRX                             ; B8A0 A5 01
        sbc  #32                             ; B8A2 E9 20
        sta  rRX                             ; B8A4 85 01
        bcs  loc_B8AA                        ; B8A6 B0 02
        dec  rRX+1                           ; B8A8 C6 02
loc_B8AA:
        txa                                  ; B8AA 8A
        bra  loc_B875                        ; B8AB 80 C8                722A BRA loc_7213
loc_B8AD:
        rts                                  ; B8AD 60                   722C RTS
loc_B8AE:
        tax                                  ; B8AE AA                   722D LDU B,X
        lda  rB                              ; B8AF A5 00
        clc                                  ; B8B1 18
        adc  #81                             ; B8B2 69 51
        tay                                  ; B8B4 A8
        txa                                  ; B8B5 8A
        lda  (rRX),y                         ; B8B6 B1 01
        sec                                  ; B8B8 38
        sbc  #80                             ; B8B9 E9 50
        sta  rRU                             ; B8BB 85 05
        dey                                  ; B8BD 88
        lda  (rRX),y                         ; B8BE B1 01
        sbc  #0                              ; B8C0 E9 00
        sta  rRU+1                           ; B8C2 85 06
loc_B8C4:
        ldy  #81                             ; B8C4 A0 51                722F LDX ,U++
        lda  (rRU),y                         ; B8C6 B1 05
        sec                                  ; B8C8 38
        sbc  #80                             ; B8C9 E9 50
        sta  rT                              ; B8CB 85 09
        dey                                  ; B8CD 88
        lda  (rRU),y                         ; B8CE B1 05
        sbc  #0                              ; B8D0 E9 00
        sta  rRX+1                           ; B8D2 85 02
        lda  rT                              ; B8D4 A5 09
        sta  rRX                             ; B8D6 85 01
        tax                                  ; B8D8 AA
        clc                                  ; B8D9 18
        lda  rRU                             ; B8DA A5 05
        adc  #2                              ; B8DC 69 02
        sta  rRU                             ; B8DE 85 05
        bcc  loc_B8E4                        ; B8E0 90 02
        inc  rRU+1                           ; B8E2 E6 06
loc_B8E4:
        txa                                  ; B8E4 8A
        ldy  #80                             ; B8E5 A0 50                7231 LDB ,U+
        lda  (rRU),y                         ; B8E7 B1 05
        sta  rB                              ; B8E9 85 00
        inc  rRU                             ; B8EB E6 05
        bne  loc_B8F1                        ; B8ED D0 02
        inc  rRU+1                           ; B8EF E6 06
loc_B8F1:
        ldy  #80                             ; B8F1 A0 50                7233 LDA ,U+
        lda  (rRU),y                         ; B8F3 B1 05
        inc  rRU                             ; B8F5 E6 05
        bne  loc_B8FB                        ; B8F7 D0 02
        inc  rRU+1                           ; B8F9 E6 06
loc_B8FB:
        ora  #0                              ; B8FB 09 00
        beq  loc_B919                        ; B8FD F0 1A                7235 BEQ loc_7247
        cmp  #$3F                            ; B8FF C9 3F                7237 CMPA #$3F
        beq  loc_B8AD                        ; B901 F0 AA                7239 BEQ loc_722C
        cmp  #$2F                            ; B903 C9 2F                723B CMPA #$2F
        beq  loc_B8C4                        ; B905 F0 BD                723D BEQ loc_722F
        lda  #$10                            ; B907 A9 10                723F LDA #$10
        ldy  #80                             ; B909 A0 50                7241 STA ,X
        jsr  vputX                           ; B90B 20 F6 E4
        ldy  #80                             ; B90E A0 50                7243 STB >-$400,X
        tax                                  ; B910 AA
        lda  rB                              ; B911 A5 00
        phx                                  ; B913 DA
        jsr  vput4X                          ; B914 20 29 E5
        plx                                  ; B917 FA
        sax                                  ; B918 22
loc_B919:
        tax                                  ; B919 AA                   7247 LEAX <-$20,X
        sec                                  ; B91A 38
        lda  rRX                             ; B91B A5 01
        sbc  #32                             ; B91D E9 20
        sta  rRX                             ; B91F 85 01
        bcs  loc_B925                        ; B921 B0 02
        dec  rRX+1                           ; B923 C6 02
loc_B925:
        txa                                  ; B925 8A
        bra  loc_B8F1                        ; B926 80 C9                724A BRA loc_7233

; ---- Write 9 fixed tiles from $C0C0 downwards from $3D83 ("DAMAGE 123 OUT" gauge, right to left)
draw_hud_column:
        ldx  #<(vram_3D83-80)                ; B928 A2 33                724C LDX #vram_3D83
        stx  rRX                             ; B92A 86 01
        ldx  #>(vram_3D83-80)                ; B92C A2 3D
        stx  rRX+1                           ; B92E 86 02
        ldx  #<(status_column_tiles-80)      ; B930 A2 5F                724F LDY #status_column_tiles
        stx  rRY                             ; B932 86 03
        ldx  #>(status_column_tiles-80)      ; B934 A2 CE
        stx  rRY+1                           ; B936 86 04
        stz  rB                              ; B938 64 00                7253 CLRB
        lda  #$09                            ; B93A A9 09                7254 LDA #$09
        sta  tmp_50                          ; B93C 8D 50 2A             7256 STA <tmp_50
loc_B93F:
        ldy  #80                             ; B93F A0 50                7258 LDA ,Y+
        lda  (rRY),y                         ; B941 B1 03
        inc  rRY                             ; B943 E6 03
        bne  loc_B949                        ; B945 D0 02
        inc  rRY+1                           ; B947 E6 04
loc_B949:
        ldy  #80                             ; B949 A0 50                725A STA ,X
        jsr  vputX                           ; B94B 20 F6 E4
        ldy  #80                             ; B94E A0 50                725C STB >-$400,X
        tax                                  ; B950 AA
        lda  rB                              ; B951 A5 00
        phx                                  ; B953 DA
        jsr  vput4X                          ; B954 20 29 E5
        plx                                  ; B957 FA
        sax                                  ; B958 22
        tax                                  ; B959 AA                   7260 LEAX <$20,X
        clc                                  ; B95A 18
        lda  rRX                             ; B95B A5 01
        adc  #32                             ; B95D 69 20
        sta  rRX                             ; B95F 85 01
        bcc  loc_B965                        ; B961 90 02
        inc  rRX+1                           ; B963 E6 02
loc_B965:
        txa                                  ; B965 8A
        dec  tmp_50                          ; B966 CE 50 2A             7263 DEC <tmp_50
        bne  loc_B93F                        ; B969 D0 D4                7265 BNE loc_7258
        rts                                  ; B96B 60                   7267 RTS

; ---- Tasks 9 and 11: show spare lives as icons; more than 4 shows one icon and a number
task_draw_lives:
        ldx  #<(vram_3FA2-80)                ; B96C A2 52                72E1 LDX #vram_3FA2
        stx  rRX                             ; B96E 86 01
        ldx  #>(vram_3FA2-80)                ; B970 A2 3F
        stx  rRX+1                           ; B972 86 02
        ldx  #$08                            ; B974 A2 08                72E4 LDB #$08
        stx  rB                              ; B976 86 00
        ldx  rB                              ; B978 A6 00                72E6 PSHS B
        phx                                  ; B97A DA
        ldx  #<($1010)                       ; B97B A2 10                72E8 LDD #$1010
        stx  rB                              ; B97D 86 00
        lda  #>($1010)                       ; B97F A9 10
loc_B981:
        ldy  #80                             ; B981 A0 50                72EB STD ,X
        jsr  vputX                           ; B983 20 F6 E4
        ldy  #81                             ; B986 A0 51
        tax                                  ; B988 AA
        lda  rB                              ; B989 A5 00
        phx                                  ; B98B DA
        jsr  vputX                           ; B98C 20 F6 E4
        plx                                  ; B98F FA
        sax                                  ; B990 22
        tax                                  ; B991 AA                   72ED LEAX <-$20,X
        sec                                  ; B992 38
        lda  rRX                             ; B993 A5 01
        sbc  #32                             ; B995 E9 20
        sta  rRX                             ; B997 85 01
        bcs  loc_B99D                        ; B999 B0 02
        dec  rRX+1                           ; B99B C6 02
loc_B99D:
        txa                                  ; B99D 8A
        tsx                                  ; B99E BA                   72F0 DEC ,S
        dec  $2101+0,x                       ; B99F DE 01 21
        bne  loc_B981                        ; B9A2 D0 DD                72F2 BNE loc_72EB
        plx                                  ; B9A4 FA                   72F4 LEAS <<1,S
        ldx  lives                           ; B9A5 AE 78 2A             72F6 LDB <lives   ; the life in play is not counted
        stx  rB                              ; B9A8 86 00
        ldx  rB                              ; B9AA A6 00                72F8 CMPB #$01
        cpx  #$01                            ; B9AC E0 01
        bcc  loc_BA17                        ; B9AE 90 67                72FA BLS loc_7329
        beq  loc_BA17                        ; B9B0 F0 65
        dec  rB                              ; B9B2 C6 00                72FC DECB
        ldx  rB                              ; B9B4 A6 00                72FD CMPB #$04
        cpx  #$04                            ; B9B6 E0 04
        beq  loc_B9BC                        ; B9B8 F0 02                72FF BHI loc_730E
        bcs  loc_B9D4                        ; B9BA B0 18
loc_B9BC:
        ldx  rB                              ; B9BC A6 00                7301 PSHS B
        phx                                  ; B9BE DA
        ldx  #<(vram_3FA2-80)                ; B9BF A2 52                7303 LDX #vram_3FA2
        stx  rRX                             ; B9C1 86 01
        ldx  #>(vram_3FA2-80)                ; B9C3 A2 3F
        stx  rRX+1                           ; B9C5 86 02
loc_B9C7:
        jsr  draw_life_icon                  ; B9C7 20 18 BA             7306 BSR draw_life_icon
        tsx                                  ; B9CA BA                   7308 DEC ,S
        dec  $2101+0,x                       ; B9CB DE 01 21
        bne  loc_B9C7                        ; B9CE D0 F7                730A BNE loc_7306
        plx                                  ; B9D0 FA                   730C PULS B,PC
        stx  rB                              ; B9D1 86 00
        rts                                  ; B9D3 60
loc_B9D4:
        ldx  #<(vram_3FA2-80)                ; B9D4 A2 52                730E LDX #vram_3FA2
        stx  rRX                             ; B9D6 86 01
        ldx  #>(vram_3FA2-80)                ; B9D8 A2 3F
        stx  rRX+1                           ; B9DA 86 02
        jsr  draw_life_icon                  ; B9DC 20 18 BA             7311 BSR draw_life_icon
        lda  digit_attr                      ; B9DF AD 61 2A             7313 LDA <digit_attr
        ldx  rRU                             ; B9E2 A6 05                7315 PSHS U,Y,A
        phx                                  ; B9E4 DA
        ldx  rRU+1                           ; B9E5 A6 06
        phx                                  ; B9E7 DA
        ldx  rRY                             ; B9E8 A6 03
        phx                                  ; B9EA DA
        ldx  rRY+1                           ; B9EB A6 04
        phx                                  ; B9ED DA
        pha                                  ; B9EE 48
        lda  #$00                            ; B9EF A9 00                7317 LDA #$00
        sta  digit_attr                      ; B9F1 8D 61 2A             7319 STA <digit_attr
        ldx  #<(vram_3F62-80)                ; B9F4 A2 12                731B LDX #vram_3F62
        stx  rRX                             ; B9F6 86 01
        ldx  #>(vram_3F62-80)                ; B9F8 A2 3F
        stx  rRX+1                           ; B9FA 86 02
        ldx  lives                           ; B9FC AE 78 2A             731E LDB <lives
        stx  rB                              ; B9FF 86 00
        dec  rB                              ; BA01 C6 00                7320 DECB
        cla                                  ; BA03 62                   7321 CLRA
        jsr  draw_number                     ; BA04 20 E0 E6             7322 JSR draw_number
        pla                                  ; BA07 68                   7325 PULS A,Y,U
        plx                                  ; BA08 FA
        stx  rRY+1                           ; BA09 86 04
        plx                                  ; BA0B FA
        stx  rRY                             ; BA0C 86 03
        plx                                  ; BA0E FA
        stx  rRU+1                           ; BA0F 86 06
        plx                                  ; BA11 FA
        stx  rRU                             ; BA12 86 05
        sta  digit_attr                      ; BA14 8D 61 2A             7327 STA <digit_attr
loc_BA17:
        rts                                  ; BA17 60                   7329 RTS

; ---- One 2x2-tile icon at X (tiles $30 $40 / $31 $41)
draw_life_icon:
        ldx  #<($3040-80)                    ; BA18 A2 F0                732A LDY #$3040
        stx  rRY                             ; BA1A 86 03
        ldx  #>($3040-80)                    ; BA1C A2 2F
        stx  rRY+1                           ; BA1E 86 04
        stz  rB                              ; BA20 64 00                732E LDD #$0000
        lda  #>($0000)                       ; BA22 A9 00
        jsr  put_life_icon_column            ; BA24 20 33 BA             7331 BSR put_life_icon_column
        ldx  #<($3141-80)                    ; BA27 A2 F1                7333 LDY #$3141
        stx  rRY                             ; BA29 86 03
        ldx  #>($3141-80)                    ; BA2B A2 30
        stx  rRY+1                           ; BA2D 86 04
        stz  rB                              ; BA2F 64 00                7337 LDD #$0000
        lda  #>($0000)                       ; BA31 A9 00
put_life_icon_column:
        jsr  vputYX                          ; BA33 20 BD E5             733A STY ,X
        ldy  #80                             ; BA36 A0 50                733D STD >-$400,X
        jsr  vput4X                          ; BA38 20 29 E5
        ldy  #81                             ; BA3B A0 51
        tax                                  ; BA3D AA
        lda  rB                              ; BA3E A5 00
        phx                                  ; BA40 DA
        jsr  vput4X                          ; BA41 20 29 E5
        plx                                  ; BA44 FA
        sax                                  ; BA45 22
        tax                                  ; BA46 AA                   7341 LEAX <-$20,X
        sec                                  ; BA47 38
        lda  rRX                             ; BA48 A5 01
        sbc  #32                             ; BA4A E9 20
        sta  rRX                             ; BA4C 85 01
        bcs  loc_BA52                        ; BA4E B0 02
        dec  rRX+1                           ; BA50 C6 02
loc_BA52:
        txa                                  ; BA52 8A
        rts                                  ; BA53 60                   7344 RTS

; ---- Task 10: "FREE PLAY", or "CREDIT" and the count
task_draw_credits:
        ldx  #$04                            ; BA54 A2 04                7345 LDB #$04
        stx  rB                              ; BA56 86 00
        lda  free_play                       ; BA58 AD 41 2A             7347 LDA <free_play
        beq  loc_BA60                        ; BA5B F0 03                7349 LBNE print_attr_string
        jmp  print_attr_string               ; BA5D 4C 26 B8
loc_BA60:
        stz  rB                              ; BA60 64 00                734D CLRB
        jsr  print_attr_string               ; BA62 20 26 B8             734E JSR print_attr_string
        cla                                  ; BA65 62                   7351 CLRA
        clc                                  ; BA66 18
        ldx  credits                         ; BA67 AE 21 2A             7352 LDB <credits
        stx  rB                              ; BA6A 86 00
        ldx  #<(vram_3CBF-80)                ; BA6C A2 6F                7354 LDX #vram_3CBF
        stx  rRX                             ; BA6E 86 01
        ldx  #>(vram_3CBF-80)                ; BA70 A2 3C
        stx  rRX+1                           ; BA72 86 02
        jmp  draw_number                     ; BA74 4C E0 E6             7357 JMP draw_number

; ---- Task 12: "STEP" and loop_count * 5 + stage number in the loop + 1
task_draw_step_number:
        ldx  #$02                            ; BA77 A2 02                735A LDB #$02
        stx  rB                              ; BA79 86 00
        jsr  print_attr_string               ; BA7B 20 26 B8             735C JSR print_attr_string
        ldx  #<(vram_3CA1-80)                ; BA7E A2 51                735F LDX #vram_3CA1
        stx  rRX                             ; BA80 86 01
        ldx  #>(vram_3CA1-80)                ; BA82 A2 3C
        stx  rRX+1                           ; BA84 86 02
        lda  digit_attr                      ; BA86 AD 61 2A             7362 LDA <digit_attr
        sta  task_tmp_6C                     ; BA89 8D 6C 2A             7364 STA <task_tmp_6C
        lda  #$00                            ; BA8C A9 00                7366 LDA #$00
        sta  digit_attr                      ; BA8E 8D 61 2A             7368 STA <digit_attr
        lda  #$05                            ; BA91 A9 05                736A LDA #$05
        ldx  loop_count                      ; BA93 AE 7A 2A             736C LDB <loop_count
        stx  rB                              ; BA96 86 00
        jsr  mul8                            ; BA98 20 D4 E5             736E MUL
        lda  rB                              ; BA9B A5 00                736F ADDB <stage_in_loop
        clc                                  ; BA9D 18
        adc  stage_in_loop                   ; BA9E 6D 79 2A
        sta  rB                              ; BAA1 85 00
        cla                                  ; BAA3 62                   7371 CLRA
        tax                                  ; BAA4 AA                   7372 ADDD #$0001
        clc                                  ; BAA5 18
        lda  rB                              ; BAA6 A5 00
        adc  #<($0001)                       ; BAA8 69 01
        sta  rB                              ; BAAA 85 00
        txa                                  ; BAAC 8A
        adc  #>($0001)                       ; BAAD 69 00
        ldx  rRU                             ; BAAF A6 05                7375 PSHS U,Y
        phx                                  ; BAB1 DA
        ldx  rRU+1                           ; BAB2 A6 06
        phx                                  ; BAB4 DA
        ldx  rRY                             ; BAB5 A6 03
        phx                                  ; BAB7 DA
        ldx  rRY+1                           ; BAB8 A6 04
        phx                                  ; BABA DA
        jsr  draw_number                     ; BABB 20 E0 E6             7377 JSR draw_number
        plx                                  ; BABE FA                   737A PULS Y,U
        stx  rRY+1                           ; BABF 86 04
        plx                                  ; BAC1 FA
        stx  rRY                             ; BAC2 86 03
        plx                                  ; BAC4 FA
        stx  rRU+1                           ; BAC5 86 06
        plx                                  ; BAC7 FA
        stx  rRU                             ; BAC8 86 05
        lda  task_tmp_6C                     ; BACA AD 6C 2A             737C LDA <task_tmp_6C
        sta  digit_attr                      ; BACD 8D 61 2A             737E STA <digit_attr
        rts                                  ; BAD0 60                   7380 RTS

; ---- Task 13: headings and the 8 ranking entries (initials, step, score)
task_draw_ranking:
        ldx  #$01                            ; BAD1 A2 01                7381 LDB #$01
        stx  rB                              ; BAD3 86 00
        jsr  print_attr_string               ; BAD5 20 26 B8             7383 JSR print_attr_string
        ldx  #$05                            ; BAD8 A2 05                7386 LDB #$05
        stx  rB                              ; BADA 86 00
        jsr  print_attr_string               ; BADC 20 26 B8             7388 JSR print_attr_string
        ldx  #$08                            ; BADF A2 08                738B LDB #$08
        stx  rB                              ; BAE1 86 00
        ldx  rB                              ; BAE3 A6 00                738D STB <task_tmp_6C
        stx  task_tmp_6C                     ; BAE5 8E 6C 2A
        stz  task_tmp_6D                     ; BAE8 9C 6D 2A             738F CLR <task_tmp_6D
loc_BAEB:
        lda  task_tmp_6D                     ; BAEB AD 6D 2A             7391 LDA <task_tmp_6D
        asl  a                               ; BAEE 0A                   7393 LSLA
        asl  a                               ; BAEF 0A                   7394 LSLA
        clc                                  ; BAF0 18                   7395 ADDA <task_tmp_6D
        adc  task_tmp_6D                     ; BAF1 6D 6D 2A
        ldx  #<(ranking_row_tbl-80)          ; BAF4 A2 6D                7397 LDY #ranking_row_tbl   ; per-row record: table entry address, video address, attribute
        stx  rRY                             ; BAF6 86 03
        ldx  #>(ranking_row_tbl-80)          ; BAF8 A2 CE
        stx  rRY+1                           ; BAFA 86 04
        clx                                  ; BAFC 82                   739B LEAY A,Y
        ora  #0                              ; BAFD 09 00
        bpl  loc_BB02                        ; BAFF 10 01
        dex                                  ; BB01 CA
loc_BB02:
        clc                                  ; BB02 18
        adc  rRY                             ; BB03 65 03
        sta  rRY                             ; BB05 85 03
        txa                                  ; BB07 8A
        adc  rRY+1                           ; BB08 65 04
        sta  rRY+1                           ; BB0A 85 04
        ldy  #81                             ; BB0C A0 51                739D LDU ,Y++
        lda  (rRY),y                         ; BB0E B1 03
        sec                                  ; BB10 38
        sbc  #80                             ; BB11 E9 50
        sta  rT                              ; BB13 85 09
        dey                                  ; BB15 88
        lda  (rRY),y                         ; BB16 B1 03
        sbc  #0                              ; BB18 E9 00
        sta  rRU+1                           ; BB1A 85 06
        lda  rT                              ; BB1C A5 09
        sta  rRU                             ; BB1E 85 05
        tax                                  ; BB20 AA
        clc                                  ; BB21 18
        lda  rRY                             ; BB22 A5 03
        adc  #2                              ; BB24 69 02
        sta  rRY                             ; BB26 85 03
        bcc  loc_BB2C                        ; BB28 90 02
        inc  rRY+1                           ; BB2A E6 04
loc_BB2C:
        txa                                  ; BB2C 8A
        ldy  #81                             ; BB2D A0 51                739F LDX ,Y++
        lda  (rRY),y                         ; BB2F B1 03
        sec                                  ; BB31 38
        sbc  #80                             ; BB32 E9 50
        sta  rT                              ; BB34 85 09
        dey                                  ; BB36 88
        lda  (rRY),y                         ; BB37 B1 03
        sbc  #0                              ; BB39 E9 00
        sta  rRX+1                           ; BB3B 85 02
        lda  rT                              ; BB3D A5 09
        sta  rRX                             ; BB3F 85 01
        tax                                  ; BB41 AA
        clc                                  ; BB42 18
        lda  rRY                             ; BB43 A5 03
        adc  #2                              ; BB45 69 02
        sta  rRY                             ; BB47 85 03
        bcc  loc_BB4D                        ; BB49 90 02
        inc  rRY+1                           ; BB4B E6 04
loc_BB4D:
        txa                                  ; BB4D 8A
        ldy  #80                             ; BB4E A0 50                73A1 LDB ,Y
        lda  (rRY),y                         ; BB50 B1 03
        sta  rB                              ; BB52 85 00
        ldy  #80                             ; BB54 A0 50                73A3 STB >-$400,X
        tax                                  ; BB56 AA
        lda  rB                              ; BB57 A5 00
        phx                                  ; BB59 DA
        jsr  vput4X                          ; BB5A 20 29 E5
        plx                                  ; BB5D FA
        sax                                  ; BB5E 22
        ldy  #48                             ; BB5F A0 30                73A7 STB >-$420,X
        tax                                  ; BB61 AA
        lda  rB                              ; BB62 A5 00
        phx                                  ; BB64 DA
        jsr  vput4X                          ; BB65 20 29 E5
        plx                                  ; BB68 FA
        sax                                  ; BB69 22
        ldy  #16                             ; BB6A A0 10                73AB STB >-$440,X
        tax                                  ; BB6C AA
        lda  rB                              ; BB6D A5 00
        phx                                  ; BB6F DA
        jsr  vput4X                          ; BB70 20 29 E5
        plx                                  ; BB73 FA
        sax                                  ; BB74 22
        ldy  #80                             ; BB75 A0 50                73AF LDA ,U+
        lda  (rRU),y                         ; BB77 B1 05
        inc  rRU                             ; BB79 E6 05
        bne  loc_BB7F                        ; BB7B D0 02
        inc  rRU+1                           ; BB7D E6 06
loc_BB7F:
        ldy  #80                             ; BB7F A0 50                73B1 STA ,X
        jsr  vputX                           ; BB81 20 F6 E4
        ldy  #80                             ; BB84 A0 50                73B3 LDA ,U+
        lda  (rRU),y                         ; BB86 B1 05
        inc  rRU                             ; BB88 E6 05
        bne  loc_BB8E                        ; BB8A D0 02
        inc  rRU+1                           ; BB8C E6 06
loc_BB8E:
        ldy  #48                             ; BB8E A0 30                73B5 STA <-$20,X
        jsr  vputX                           ; BB90 20 F6 E4
        ldy  #80                             ; BB93 A0 50                73B8 LDA ,U+
        lda  (rRU),y                         ; BB95 B1 05
        inc  rRU                             ; BB97 E6 05
        bne  loc_BB9D                        ; BB99 D0 02
        inc  rRU+1                           ; BB9B E6 06
loc_BB9D:
        ldy  #16                             ; BB9D A0 10                73BA STA <-$40,X
        jsr  vputX                           ; BB9F 20 F6 E4
        tax                                  ; BBA2 AA                   73BD LEAX <-$80,X
        sec                                  ; BBA3 38
        lda  rRX                             ; BBA4 A5 01
        sbc  #128                            ; BBA6 E9 80
        sta  rRX                             ; BBA8 85 01
        bcs  loc_BBAE                        ; BBAA B0 02
        dec  rRX+1                           ; BBAC C6 02
loc_BBAE:
        txa                                  ; BBAE 8A
        jsr  draw_ranking_step               ; BBAF 20 13 E7             73C0 BSR draw_ranking_step
        tax                                  ; BBB2 AA                   73C2 LEAX <-$20,X
        sec                                  ; BBB3 38
        lda  rRX                             ; BBB4 A5 01
        sbc  #32                             ; BBB6 E9 20
        sta  rRX                             ; BBB8 85 01
        bcs  loc_BBBE                        ; BBBA B0 02
        dec  rRX+1                           ; BBBC C6 02
loc_BBBE:
        txa                                  ; BBBE 8A
        jsr  draw_bcd_8digits                ; BBBF 20 0B B6             73C5 JSR draw_bcd_8digits
        inc  task_tmp_6D                     ; BBC2 EE 6D 2A             73C8 INC <task_tmp_6D
        dec  task_tmp_6C                     ; BBC5 CE 6C 2A             73CA DEC <task_tmp_6C
        beq  loc_BBCD                        ; BBC8 F0 03                73CC BNE loc_7391
        jmp  loc_BAEB                        ; BBCA 4C EB BA
loc_BBCD:
        rts                                  ; BBCD 60                   73CE RTS

; ---- Task 14: extra-life scores ("1ST BONUS AFTER ... PTS" and, if repeating, "AND EVERY BONUS ...")
task_draw_bonus_info:
        ldx  extend_repeat_flag              ; BBCE AE 45 2A             7416 TST <extend_repeat_flag
        bne  loc_BC1C                        ; BBD1 D0 49                7418 BNE loc_7437
        lda  cmsg_bonus_first+1              ; BBD3 AD 04 CF             741A LDX cmsg_bonus_first   ; video position taken from the text record, 14 cells on
        sec                                  ; BBD6 38
        sbc  #80                             ; BBD7 E9 50
        sta  rRX                             ; BBD9 85 01
        lda  cmsg_bonus_first                ; BBDB AD 03 CF
        sbc  #0                              ; BBDE E9 00
        sta  rRX+1                           ; BBE0 85 02
        tax                                  ; BBE2 AA                   741D LEAX >-$1C0,X
        clc                                  ; BBE3 18
        lda  rRX                             ; BBE4 A5 01
        adc  #<(-448)                        ; BBE6 69 40
        sta  rRX                             ; BBE8 85 01
        lda  rRX+1                           ; BBEA A5 02
        adc  #>(-448)                        ; BBEC 69 FE
        sta  rRX+1                           ; BBEE 85 02
        txa                                  ; BBF0 8A
        ldx  #<(task_tmp_6C-80)              ; BBF1 A2 1C                7421 LDU #task_tmp_6C
        stx  rRU                             ; BBF3 86 05
        ldx  #>(task_tmp_6C-80)              ; BBF5 A2 2A
        stx  rRU+1                           ; BBF7 86 06
        ldx  extend_first+1                  ; BBF9 AE 4A 2A             7424 LDD <extend_first
        stx  rB                              ; BBFC 86 00
        lda  extend_first                    ; BBFE AD 49 2A
        sta  task_tmp_6C                     ; BC01 8D 6C 2A             7426 STD <task_tmp_6C
        ldx  rB                              ; BC04 A6 00
        stx  task_tmp_6C+1                   ; BC06 8E 6D 2A
        stz  task_tmp_6E                     ; BC09 9C 6E 2A             7428 CLR <task_tmp_6E
        stz  task_tmp_6F                     ; BC0C 9C 6F 2A             742A CLR <task_tmp_6F
        stz  rB                              ; BC0F 64 00                742C LDB #$00
        jsr  draw_bcd_8digits                ; BC11 20 0B B6             742E JSR draw_bcd_8digits
        ldx  #$06                            ; BC14 A2 06                7431 LDB #$06
        stx  rB                              ; BC16 86 00
        jsr  print_attr_string               ; BC18 20 26 B8             7433 JSR print_attr_string
        rts                                  ; BC1B 60                   7436 RTS
loc_BC1C:
        lda  cmsg_bonus_first+1              ; BC1C AD 04 CF             7437 LDX cmsg_bonus_first
        sec                                  ; BC1F 38
        sbc  #80                             ; BC20 E9 50
        sta  rRX                             ; BC22 85 01
        lda  cmsg_bonus_first                ; BC24 AD 03 CF
        sbc  #0                              ; BC27 E9 00
        sta  rRX+1                           ; BC29 85 02
        tax                                  ; BC2B AA                   743A LEAX >-$1C0,X
        clc                                  ; BC2C 18
        lda  rRX                             ; BC2D A5 01
        adc  #<(-448)                        ; BC2F 69 40
        sta  rRX                             ; BC31 85 01
        lda  rRX+1                           ; BC33 A5 02
        adc  #>(-448)                        ; BC35 69 FE
        sta  rRX+1                           ; BC37 85 02
        txa                                  ; BC39 8A
        ldx  #<(task_tmp_6C-80)              ; BC3A A2 1C                743E LDU #task_tmp_6C
        stx  rRU                             ; BC3C 86 05
        ldx  #>(task_tmp_6C-80)              ; BC3E A2 2A
        stx  rRU+1                           ; BC40 86 06
        ldx  extend_first+1                  ; BC42 AE 4A 2A             7441 LDD <extend_first
        stx  rB                              ; BC45 86 00
        lda  extend_first                    ; BC47 AD 49 2A
        sta  task_tmp_6C                     ; BC4A 8D 6C 2A             7443 STD <task_tmp_6C
        ldx  rB                              ; BC4D A6 00
        stx  task_tmp_6C+1                   ; BC4F 8E 6D 2A
        stz  task_tmp_6E                     ; BC52 9C 6E 2A             7445 CLR <task_tmp_6E
        stz  task_tmp_6F                     ; BC55 9C 6F 2A             7447 CLR <task_tmp_6F
        stz  rB                              ; BC58 64 00                7449 LDB #$00
        jsr  draw_bcd_8digits                ; BC5A 20 0B B6             744B JSR draw_bcd_8digits
        lda  cmsg_bonus_every+1              ; BC5D AD E6 CE             744E LDX cmsg_bonus_every
        sec                                  ; BC60 38
        sbc  #80                             ; BC61 E9 50
        sta  rRX                             ; BC63 85 01
        lda  cmsg_bonus_every                ; BC65 AD E5 CE
        sbc  #0                              ; BC68 E9 00
        sta  rRX+1                           ; BC6A 85 02
        tax                                  ; BC6C AA                   7451 LEAX >-$1C0,X
        clc                                  ; BC6D 18
        lda  rRX                             ; BC6E A5 01
        adc  #<(-448)                        ; BC70 69 40
        sta  rRX                             ; BC72 85 01
        lda  rRX+1                           ; BC74 A5 02
        adc  #>(-448)                        ; BC76 69 FE
        sta  rRX+1                           ; BC78 85 02
        txa                                  ; BC7A 8A
        ldx  #<(task_tmp_6C-80)              ; BC7B A2 1C                7455 LDU #task_tmp_6C
        stx  rRU                             ; BC7D 86 05
        ldx  #>(task_tmp_6C-80)              ; BC7F A2 2A
        stx  rRU+1                           ; BC81 86 06
        ldx  extend_step+1                   ; BC83 AE 47 2A             7458 LDD <extend_step
        stx  rB                              ; BC86 86 00
        lda  extend_step                     ; BC88 AD 46 2A
        sta  task_tmp_6C                     ; BC8B 8D 6C 2A             745A STD <task_tmp_6C
        ldx  rB                              ; BC8E A6 00
        stx  task_tmp_6C+1                   ; BC90 8E 6D 2A
        stz  task_tmp_6E                     ; BC93 9C 6E 2A             745C CLR <task_tmp_6E
        stz  task_tmp_6F                     ; BC96 9C 6F 2A             745E CLR <task_tmp_6F
        stz  rB                              ; BC99 64 00                7460 LDB #$00
        jsr  draw_bcd_8digits                ; BC9B 20 0B B6             7462 JSR draw_bcd_8digits
        ldx  #$07                            ; BC9E A2 07                7465 LDB #$07
        stx  rB                              ; BCA0 86 00
        jsr  print_attr_string               ; BCA2 20 26 B8             7467 JSR print_attr_string
        rts                                  ; BCA5 60                   746A RTS

; ---- Set up the two player sprites (objects 0 and 1), then fall into init_stage_objects
init_player_object:
        ldx  #<(pl_dead-80)                  ; BCA6 A2 C0                746B LDX #pl_dead
        stx  rRX                             ; BCA8 86 01
        ldx  #>(pl_dead-80)                  ; BCAA A2 30
        stx  rRX+1                           ; BCAC 86 02
        lda  #$80                            ; BCAE A9 80                746E LDA #$80
        ldy  #64                             ; BCB0 A0 40                7470 STA <<-$10,X
        sta  (rRX),y                         ; BCB2 91 01
        sta  pl_upper_on                     ; BCB4 8D 20 31             7472 STA pl_upper_on
        ldy  #68                             ; BCB7 A0 44                7475 STA <<-$0C,X
        sta  (rRX),y                         ; BCB9 91 01
        sta  pl_upper_x                      ; BCBB 8D 24 31             7477 STA pl_upper_x
        sta  pl_upper_attr                   ; BCBE 8D 29 31             747A STA pl_upper_attr
        ldy  #73                             ; BCC1 A0 49                747D STA <<-7,X
        sta  (rRX),y                         ; BCC3 91 01
        lda  #$20                            ; BCC5 A9 20                747F LDA #$20
        ldy  #70                             ; BCC7 A0 46                7481 STA <<-$0A,X
        sta  (rRX),y                         ; BCC9 91 01
        clc                                  ; BCCB 18                   7483 ADDA #$10
        adc  #$10                            ; BCCC 69 10
        sta  pl_upper_y                      ; BCCE 8D 26 31             7485 STA pl_upper_y
        stz  rB                              ; BCD1 64 00                7488 LDD #$0800
        lda  #>($0800)                       ; BCD3 A9 08
        ldy  #72                             ; BCD5 A0 48                748B STA <<-8,X
        sta  (rRX),y                         ; BCD7 91 01
        ldx  rB                              ; BCD9 A6 00                748D STB pl_upper_code
        stx  pl_upper_code                   ; BCDB 8E 28 31
        ldx  #<(player_anim_0)               ; BCDE A2 EE                7490 LDD #player_anim_0
        stx  rB                              ; BCE0 86 00
        lda  #>(player_anim_0)               ; BCE2 A9 CF
        ldy  #74                             ; BCE4 A0 4A                7493 STD <<-6,X
        sta  (rRX),y                         ; BCE6 91 01
        iny                                  ; BCE8 C8
        lda  rB                              ; BCE9 A5 00
        sta  (rRX),y                         ; BCEB 91 01

; ---- Per-stage object setup (sub at $75F4 and table $C138), then set stage_timer
init_stage_objects:
        jsr  init_spawner_records            ; BCED 20 F5 84             7495 JSR init_spawner_records
        lda  stage_x2                        ; BCF0 AD B9 2A             7498 LDA <stage_x2
        ldx  #<(stage_setup_tbl-80)          ; BCF3 A2 D7                749A LDU #stage_setup_tbl
        stx  rRU                             ; BCF5 86 05
        ldx  #>(stage_setup_tbl-80)          ; BCF7 A2 CE
        stx  rRU+1                           ; BCF9 86 06
        clc                                  ; BCFB 18                   749D JSR [A,U]
        adc  #80                             ; BCFC 69 50
        tay                                  ; BCFE A8
        lda  (rRU),y                         ; BCFF B1 05
        sta  rJ+1                            ; BD01 85 0C
        iny                                  ; BD03 C8
        lda  (rRU),y                         ; BD04 B1 05
        sta  rJ                              ; BD06 85 0B
        jsr  rcall_J                         ; BD08 20 98 E2

; ---- stage_timer and stage_time_initial = table $C132[min(enemies_left / 4, 5)] * 256
set_stage_timer:
        lda  enemies_left                    ; BD0B AD 87 2A             749F LDA <enemies_left
        ldx  #<(stage_time_tbl-80)           ; BD0E A2 D1                74A1 LDU #stage_time_tbl
        stx  rRU                             ; BD10 86 05
        ldx  #>(stage_time_tbl-80)           ; BD12 A2 CE
        stx  rRU+1                           ; BD14 86 06
        lsr  a                               ; BD16 4A                   74A4 LSRA
        lsr  a                               ; BD17 4A                   74A5 LSRA
        cmp  #$05                            ; BD18 C9 05                74A6 CMPA #$05
        bcc  loc_BD20                        ; BD1A 90 04                74A8 BLS loc_74AC
        beq  loc_BD20                        ; BD1C F0 02
        lda  #$05                            ; BD1E A9 05                74AA LDA #$05
loc_BD20:
        tax                                  ; BD20 AA                   74AC LDA A,U
        clc                                  ; BD21 18
        adc  #80                             ; BD22 69 50
        tay                                  ; BD24 A8
        txa                                  ; BD25 8A
        lda  (rRU),y                         ; BD26 B1 05
        stz  rB                              ; BD28 64 00                74AE CLRB
        sta  stage_timer                     ; BD2A 8D 85 2A             74AF STD <stage_timer
        ldx  rB                              ; BD2D A6 00
        stx  stage_timer+1                   ; BD2F 8E 86 2A
        sta  stage_time_initial              ; BD32 8D C6 2A             74B1 STD <stage_time_initial
        ldx  rB                              ; BD35 A6 00
        stx  stage_time_initial+1            ; BD37 8E C7 2A
        rts                                  ; BD3A 60                   74B3 RTS
