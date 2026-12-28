; attract - banks 1-5 at $4000-$DFFF, starts at $4000
        .segment "GAME"

attract_code:

; ---- main_state 0: reset scroll and state variables, go to attract
state_init:
        jsr  update_flip_screen              ; 4000 20 73 E6             6335 BSR update_flip_screen
        ldx  #<($38FF)                       ; 4003 A2 FF                6337 LDD #$38FF
        stx  rB                              ; 4005 86 00
        lda  #>($38FF)                       ; 4007 A9 38
        sta  camera_x_lo                     ; 4009 8D D1 2A             633A STA <camera_x_lo
        ldx  rB                              ; 400C A6 00                633C STB <scroll_y
        stx  scroll_y                        ; 400E 8E D4 2A
        ; 633E STB IO_SCROLL  (no code needed here)
        stz  sub_state                       ; 4011 9C 08 2A             6341 CLR <sub_state
        stz  sub_phase                       ; 4014 9C 0B 2A             6343 CLR <sub_phase
        stz  sub_step                        ; 4017 9C 0E 2A             6345 CLR <sub_step
        stz  game_active                     ; 401A 9C 1E 2A             6347 CLR <game_active
        inc  main_state                      ; 401D EE 02 2A             6349 INC <main_state
        rts                                  ; 4020 60                   634B RTS

; ---- main_state 1: run the attract sequence and accept the start buttons
state_attract:
        lda  attract_state                   ; 4021 AD 05 2A             635E LDA <attract_state
        asl  a                               ; 4024 0A                   6360 LSLA
        ldx  #<(attract_state_tbl-80)        ; 4025 A2 9D                6361 LDX #attract_state_tbl   ; attract_state table: init, title, demo, ranking
        stx  rRX                             ; 4027 86 01
        ldx  #>(attract_state_tbl-80)        ; 4029 A2 C8
        stx  rRX+1                           ; 402B 86 02
        clc                                  ; 402D 18                   6364 JSR [A,X]
        adc  #80                             ; 402E 69 50
        tay                                  ; 4030 A8
        lda  (rRX),y                         ; 4031 B1 01
        sta  rJ+1                            ; 4033 85 0C
        iny                                  ; 4035 C8
        lda  (rRX),y                         ; 4036 B1 01
        sta  rJ                              ; 4038 85 0B
        jsr  rcall_J                         ; 403A 20 98 E2
        ldx  credits                         ; 403D AE 21 2A             6366 LDB <credits   ; need a credit or free play
        stx  rB                              ; 4040 86 00
        lda  rB                              ; 4042 A5 00                6368 ORB <free_play
        ora  free_play                       ; 4044 0D 41 2A
        sta  rB                              ; 4047 85 00
        beq  loc_40AB                        ; 4049 F0 60                636A BEQ loc_63B0
        lda  in_system                       ; 404B AD 30 2A             636C LDA <in_system
        bit  #$08                            ; 404E 89 08                636E BITA #$08
        beq  loc_4065                        ; 4050 F0 13                6370 BEQ loc_6381
        stz  rB                              ; 4052 64 00                6372 LDD #$0000
        lda  #>($0000)                       ; 4054 A9 00
        ldx  free_play                       ; 4056 AE 41 2A             6375 TST <free_play
        bne  loc_4081                        ; 4059 D0 26                6377 BNE loc_6396
        ldx  credits                         ; 405B AE 21 2A             6379 TST <credits
        beq  loc_40AB                        ; 405E F0 4B                637B BEQ loc_63B0
        dec  credits                         ; 4060 CE 21 2A             637D DEC <credits
        bra  loc_4081                        ; 4063 80 1C                637F BRA loc_6396
loc_4065:
        bit  #$10                            ; 4065 89 10                6381 BITA #$10   ; start 2 needs two credits
        beq  loc_40AB                        ; 4067 F0 42                6383 BEQ loc_63B0
        ldx  free_play                       ; 4069 AE 41 2A             6385 TST <free_play
        bne  loc_407B                        ; 406C D0 0D                6387 BNE loc_6393
        lda  credits                         ; 406E AD 21 2A             6389 LDA <credits
        cmp  #$02                            ; 4071 C9 02                638B CMPA #$02
        bcc  loc_40AB                        ; 4073 90 36                638D BCS loc_63B0
        sec                                  ; 4075 38                   638F SUBA #$02
        sbc  #$02                            ; 4076 E9 02
        sta  credits                         ; 4078 8D 21 2A             6391 STA <credits
loc_407B:
        ldx  #<($0001)                       ; 407B A2 01                6393 LDD #$0001
        stx  rB                              ; 407D 86 00
        lda  #>($0001)                       ; 407F A9 00
loc_4081:
        sta  cur_player                      ; 4081 8D 1C 2A             6396 STD <cur_player   ; cur_player = 0, two_player_game = 0 or 1
        ldx  rB                              ; 4084 A6 00
        stx  cur_player+1                    ; 4086 8E 1D 2A
        lda  #$01                            ; 4089 A9 01                6398 LDA #$01
        sta  game_active                     ; 408B 8D 1E 2A             639A STA <game_active
        ldx  #<($0501)                       ; 408E A2 01                639C LDD #$0501   ; task 5: reset the two players' scores
        stx  rB                              ; 4090 86 00
        lda  #>($0501)                       ; 4092 A9 05
        jsr  post_task                       ; 4094 20 37 FA             639F JSR post_task
        inc  rB                              ; 4097 E6 00                63A2 INCB
        jsr  post_task                       ; 4099 20 37 FA             63A3 JSR post_task
        stz  attract_state                   ; 409C 9C 05 2A             63A6 CLR <attract_state
        stz  sub_state                       ; 409F 9C 08 2A             63A8 CLR <sub_state
        stz  sub_phase                       ; 40A2 9C 0B 2A             63AA CLR <sub_phase
        stz  sub_step                        ; 40A5 9C 0E 2A             63AC CLR <sub_step
        inc  main_state                      ; 40A8 EE 02 2A             63AE INC <main_state   ; main_state 2: game
loc_40AB:
        lda  credits                         ; 40AB AD 21 2A             63B0 LDA <credits
        sta  credits_prev                    ; 40AE 8D 22 2A             63B2 STA <credits_prev
        rts                                  ; 40B1 60                   63B4 RTS

; ---- attract_state 0
attract_init:
        lda  #$05                            ; 40B2 A9 05                63B5 LDA #$05
        sta  pal_bank                        ; 40B4 85 27                63B7 STA IO_PALBANK
        inc  attract_state                   ; 40B6 EE 05 2A             63BA INC <attract_state
        rts                                  ; 40B9 60                   63BC RTS

; ---- attract_state 1: title and credit screens, stepped by sub_state
attract_title:
        jsr  refresh_credits_on_change       ; 40BA 20 64 42             63BD LBSR refresh_credits_on_change
        lda  credits                         ; 40BD AD 21 2A             63C0 LDA <credits
        dec  a                               ; 40C0 3A                   63C2 DECA
        ora  free_play                       ; 40C1 0D 41 2A             63C3 ORA <free_play
        bne  loc_40DB                        ; 40C4 D0 15                63C5 BNE loc_63D9   ; special case only when the credit count is exactly 1 and not free play
        lda  credits_prev                    ; 40C6 AD 22 2A             63C7 LDA <credits_prev
        cmp  credits                         ; 40C9 CD 21 2A             63C9 CMPA <credits
        bcs  loc_40DB                        ; 40CC B0 0D                63CB LBCC loc_63D9
        stz  state_timer                     ; 40CE 9C 06 2A             63CF CLR <state_timer
        lda  sub_state                       ; 40D1 AD 08 2A             63D1 LDA <sub_state
        cmp  #$04                            ; 40D4 C9 04                63D3 CMPA #$04   ; a first coin restarts the title sequence unless already on the start prompt
        beq  loc_40DB                        ; 40D6 F0 03                63D5 LBNE restart_title
        jmp  restart_title                   ; 40D8 4C 80 42
loc_40DB:
        lda  sub_state                       ; 40DB AD 08 2A             63D9 LDA <sub_state
        asl  a                               ; 40DE 0A                   63DB LSLA
        ldx  #<(title_step_tbl-80)           ; 40DF A2 A5                63DC LDY #title_step_tbl
        stx  rRY                             ; 40E1 86 03
        ldx  #>(title_step_tbl-80)           ; 40E3 A2 C8
        stx  rRY+1                           ; 40E5 86 04
        clc                                  ; 40E7 18                   63E0 JSR [A,Y]
        adc  #80                             ; 40E8 69 50
        tay                                  ; 40EA A8
        lda  (rRY),y                         ; 40EB B1 03
        sta  rJ+1                            ; 40ED 85 0C
        iny                                  ; 40EF C8
        lda  (rRY),y                         ; 40F0 B1 03
        sta  rJ                              ; 40F2 85 0B
        jsr  rcall_J                         ; 40F4 20 98 E2
        jmp  update_sprites                  ; 40F7 4C DA 43             63E2 JMP update_sprites
title_clear_screen:
        ldx  screen_busy                     ; 40FA AE 6A 2A             63E5 TST <screen_busy
        bne  loc_4114                        ; 40FD D0 15                63E7 BNE loc_63FB
        jsr  update_flip_screen              ; 40FF 20 73 E6             63E9 JSR update_flip_screen
        jsr  clear_work_ram                  ; 4102 20 0A 7D             63EC JSR clear_work_ram
        lda  #$01                            ; 4105 A9 01                63EF LDA #$01
        sta  screen_busy                     ; 4107 8D 6A 2A             63F1 STA <screen_busy
        stz  rB                              ; 410A 64 00                63F3 LDD #$0000
        lda  #>($0000)                       ; 410C A9 00
        jsr  post_task                       ; 410E 20 37 FA             63F6 JSR post_task
        inc  sub_state                       ; 4111 EE 08 2A             63F9 INC <sub_state
loc_4114:
        rts                                  ; 4114 60                   63FB RTS
title_draw_logo:
        ldx  screen_busy                     ; 4115 AE 6A 2A             63FC TST <screen_busy
        bne  loc_4137                        ; 4118 D0 1D                63FE BNE loc_6416
        lda  #$05                            ; 411A A9 05                6400 LDA #$05
        sta  pal_bank                        ; 411C 85 27                6402 STA IO_PALBANK
        ldx  #<(title_task_list-80)          ; 411E A2 C7                6405 LDX #title_task_list   ; task list: digit colour, bonus info, logo and copyright text, credits
        stx  rRX                             ; 4120 86 01
        ldx  #>(title_task_list-80)          ; 4122 A2 C9
        stx  rRX+1                           ; 4124 86 02
        jsr  post_task_list                  ; 4126 20 88 FA             6408 JSR post_task_list
        jsr  draw_title_logo                 ; 4129 20 3E 41             640B JSR draw_title_logo
        lda  credits                         ; 412C AD 21 2A             640E LDA <credits
        ora  free_play                       ; 412F 0D 41 2A             6410 ORA <free_play
        bne  loc_4138                        ; 4132 D0 04                6412 BNE loc_6417   ; with credit go straight to the start prompt (sub_state 4)
        inc  sub_state                       ; 4134 EE 08 2A             6414 INC <sub_state
loc_4137:
        rts                                  ; 4137 60                   6416 RTS
loc_4138:
        lda  #$04                            ; 4138 A9 04                6417 LDA #$04
        sta  sub_state                       ; 413A 8D 08 2A             6419 STA <sub_state
        rts                                  ; 413D 60                   641B RTS

; ---- Draw the title logo: 5 rows of 28 tiles with per-cell attributes
draw_title_logo:
        ldx  #<(title_logo_tiles-80)         ; 413E A2 AF                642B LDU #title_logo_tiles
        stx  rRU                             ; 4140 86 05
        ldx  #>(title_logo_tiles-80)         ; 4142 A2 C8
        stx  rRU+1                           ; 4144 86 06
        ldx  #<(title_logo_attrs-80)         ; 4146 A2 3B                642E LDY #title_logo_attrs
        stx  rRY                             ; 4148 86 03
        ldx  #>(title_logo_attrs-80)         ; 414A A2 C9
        stx  rRY+1                           ; 414C 86 04
        ldx  #<(vram_3FA4-80)                ; 414E A2 54                6432 LDX #vram_3FA4
        stx  rRX                             ; 4150 86 01
        ldx  #>(vram_3FA4-80)                ; 4152 A2 3F
        stx  rRX+1                           ; 4154 86 02
        lda  #$05                            ; 4156 A9 05                6435 LDA #$05
        sta  tmp_50                          ; 4158 8D 50 2A             6437 STA <tmp_50
loc_415B:
        ldx  #$1C                            ; 415B A2 1C                6439 LDB #$1C
        stx  rB                              ; 415D 86 00
loc_415F:
        ldy  #80                             ; 415F A0 50                643B LDA ,Y+
        lda  (rRY),y                         ; 4161 B1 03
        inc  rRY                             ; 4163 E6 03
        bne  loc_4169                        ; 4165 D0 02
        inc  rRY+1                           ; 4167 E6 04
loc_4169:
        ldy  #80                             ; 4169 A0 50                643D STA >-$400,X
        jsr  vput4X                          ; 416B 20 29 E5
        ldy  #80                             ; 416E A0 50                6441 LDA ,U+
        lda  (rRU),y                         ; 4170 B1 05
        inc  rRU                             ; 4172 E6 05
        bne  loc_4178                        ; 4174 D0 02
        inc  rRU+1                           ; 4176 E6 06
loc_4178:
        ldy  #80                             ; 4178 A0 50                6443 STA ,X
        jsr  vputX                           ; 417A 20 F6 E4
        tax                                  ; 417D AA                   6445 LEAX <-$20,X
        sec                                  ; 417E 38
        lda  rRX                             ; 417F A5 01
        sbc  #32                             ; 4181 E9 20
        sta  rRX                             ; 4183 85 01
        bcs  loc_4189                        ; 4185 B0 02
        dec  rRX+1                           ; 4187 C6 02
loc_4189:
        txa                                  ; 4189 8A
        dec  rB                              ; 418A C6 00                6448 DECB
        bne  loc_415F                        ; 418C D0 D1                6449 BNE loc_643B
        tax                                  ; 418E AA                   644B LEAX >$381,X   ; back to the start of the next row
        clc                                  ; 418F 18
        lda  rRX                             ; 4190 A5 01
        adc  #<(897)                         ; 4192 69 81
        sta  rRX                             ; 4194 85 01
        lda  rRX+1                           ; 4196 A5 02
        adc  #>(897)                         ; 4198 69 03
        sta  rRX+1                           ; 419A 85 02
        txa                                  ; 419C 8A
        dec  tmp_50                          ; 419D CE 50 2A             644F DEC <tmp_50
        bne  loc_415B                        ; 41A0 D0 B9                6451 BNE loc_6439
        rts                                  ; 41A2 60                   6453 RTS
title_prompt_coin:
        ldx  #<($0106)                       ; 41A3 A2 06                6454 LDD #$0106   ; task 1 string 6: "PLEASE DEPOSIT COIN"
        stx  rB                              ; 41A5 86 00
        lda  #>($0106)                       ; 41A7 A9 01
        jsr  post_task                       ; 41A9 20 37 FA             6457 JSR post_task
        lda  #$80                            ; 41AC A9 80                645A LDA #$80
        sta  state_timer                     ; 41AE 8D 06 2A             645C STA <state_timer
        inc  sub_state                       ; 41B1 EE 08 2A             645E INC <sub_state
        rts                                  ; 41B4 60                   6460 RTS

; ---- Wait on the title; a hidden input combination entered twice prints a Konami ownership message
; Confirmed at runtime: on the title screen with P1 up + P2 down held, the second press of start 1 prints
; "THIS SOFTWARE IS / AN ORIGINAL PRODUCT / OF KONAMI".
title_wait_check_secret:
        lda  in_system_old                   ; 41B5 AD 33 2A             6461 LDA <in_system_old
        eor  #$FF                            ; 41B8 49 FF                6463 COMA
        and  in_system                       ; 41BA 2D 30 2A             6464 ANDA <in_system
        cmp  #$08                            ; 41BD C9 08                6466 CMPA #$08   ; start 1 newly pressed
        bne  loc_41FA                        ; 41BF D0 39                6468 BNE loc_6492
        lda  in_p1                           ; 41C1 AD 31 2A             646A LDA <in_p1
        cmp  #$04                            ; 41C4 C9 04                646C CMPA #$04   ; player 1 holds up
        bne  loc_41FA                        ; 41C6 D0 32                646E BNE loc_6492
        lda  in_p2                           ; 41C8 AD 32 2A             6470 LDA <in_p2
        cmp  #$08                            ; 41CB C9 08                6472 CMPA #$08   ; player 2 holds down
        bne  loc_41FA                        ; 41CD D0 2B                6474 BNE loc_6492
        inc  secret_combo_count              ; 41CF EE 33 30             6476 INC secret_combo_count
        lda  secret_combo_count              ; 41D2 AD 33 30             6479 LDA secret_combo_count
        cmp  #$02                            ; 41D5 C9 02                647C CMPA #$02
        bne  loc_41FA                        ; 41D7 D0 21                647E BNE loc_6492
        ldx  #<(msg_this_software-80)        ; 41D9 A2 49                6480 LDU #msg_this_software
        stx  rRU                             ; 41DB 86 05
        ldx  #>(msg_this_software-80)        ; 41DD A2 DA
        stx  rRU+1                           ; 41DF 86 06
        jsr  print_hidden_message            ; 41E1 20 50 FD             6483 JSR print_hidden_message
        ldx  #<(msg_original_product-80)     ; 41E4 A2 5C                6486 LDU #msg_original_product
        stx  rRU                             ; 41E6 86 05
        ldx  #>(msg_original_product-80)     ; 41E8 A2 DA
        stx  rRU+1                           ; 41EA 86 06
        jsr  print_hidden_message            ; 41EC 20 50 FD             6489 JSR print_hidden_message
        ldx  #<(msg_of_konami-80)            ; 41EF A2 72                648C LDU #msg_of_konami
        stx  rRU                             ; 41F1 86 05
        ldx  #>(msg_of_konami-80)            ; 41F3 A2 DA
        stx  rRU+1                           ; 41F5 86 06
        jsr  print_hidden_message            ; 41F7 20 50 FD             648F JSR print_hidden_message
loc_41FA:
        dec  state_timer                     ; 41FA CE 06 2A             6492 DEC <state_timer   ; timeout: go on to the demo
        bne  loc_4205                        ; 41FD D0 06                6494 BNE loc_649A
        inc  attract_state                   ; 41FF EE 05 2A             6496 INC <attract_state
        stz  sub_state                       ; 4202 9C 08 2A             6498 CLR <sub_state
loc_4205:
        lda  state_timer                     ; 4205 AD 06 2A             649A LDA <state_timer
        cmp  #$38                            ; 4208 C9 38                649C CMPA #$38   ; compare result is unused (branch target is the next instruction)
        bcc  loc_420C                        ; 420A 90 00                649E BCS loc_64A0
loc_420C:
        rts                                  ; 420C 60                   64A0 RTS

; ---- Credit screen: blink "PRESS START" and the player-count prompt until the timer expires
title_press_start:
        dec  state_timer                     ; 420D CE 06 2A             64A1 DEC <state_timer
        beq  loc_4257                        ; 4210 F0 45                64A3 BEQ loc_64D9
        stz  rB                              ; 4212 64 00                64A5 LDD #$0200
        lda  #>($0200)                       ; 4214 A9 02
        jsr  post_task                       ; 4216 20 37 FA             64A8 JSR post_task
        ldx  #<($0103)                       ; 4219 A2 03                64AB LDD #$0103   ; string 3: "PRESS START"
        stx  rB                              ; 421B 86 00
        lda  #>($0103)                       ; 421D A9 01
        jsr  post_task                       ; 421F 20 37 FA             64AE JSR post_task
        lda  blink_count                     ; 4222 AD 07 2A             64B1 LDA <blink_count
        inc  blink_count                     ; 4225 EE 07 2A             64B3 INC <blink_count
        and  #$3F                            ; 4228 29 3F                64B5 ANDA #$3F
        beq  loc_423A                        ; 422A F0 0E                64B7 BEQ loc_64C4
        cmp  #$28                            ; 422C C9 28                64B9 CMPA #$28
        bne  loc_4239                        ; 422E D0 09                64BB BNE loc_64C3
        ldx  #<($0185)                       ; 4230 A2 85                64BD LDD #$0185   ; erase string 5
        stx  rB                              ; 4232 86 00
        lda  #>($0185)                       ; 4234 A9 01
        jsr  post_task                       ; 4236 20 37 FA             64C0 JSR post_task
loc_4239:
        rts                                  ; 4239 60                   64C3 RTS
loc_423A:
        lda  credits                         ; 423A AD 21 2A             64C4 LDA <credits
        dec  a                               ; 423D 3A                   64C6 DECA
        ora  free_play                       ; 423E 0D 41 2A             64C7 ORA <free_play
        bne  loc_424D                        ; 4241 D0 0A                64C9 BNE loc_64D2
        ldx  #<($0104)                       ; 4243 A2 04                64CB LDD #$0104   ; string 4: "ONE PLAYER ONLY"
        stx  rB                              ; 4245 86 00
        lda  #>($0104)                       ; 4247 A9 01
        jsr  post_task                       ; 4249 20 37 FA             64CE JSR post_task
        rts                                  ; 424C 60                   64D1 RTS
loc_424D:
        ldx  #<($0105)                       ; 424D A2 05                64D2 LDD #$0105   ; string 5: "ONE OR TWO PLAYERS"
        stx  rB                              ; 424F 86 00
        lda  #>($0105)                       ; 4251 A9 01
        jsr  post_task                       ; 4253 20 37 FA             64D5 JSR post_task
        rts                                  ; 4256 60                   64D8 RTS
loc_4257:
        inc  attract_state                   ; 4257 EE 05 2A             64D9 INC <attract_state
        stz  sub_state                       ; 425A 9C 08 2A             64DB CLR <sub_state
        stz  state_timer                     ; 425D 9C 06 2A             64DD CLR <state_timer
        stz  blink_count                     ; 4260 9C 07 2A             64DF CLR <blink_count
        rts                                  ; 4263 60                   64E1 RTS

; ---- If the credit count changed, restart the timer and redraw the credit line
refresh_credits_on_change:
        lda  credits                         ; 4264 AD 21 2A             64E2 LDA <credits
        cmp  credits_prev                    ; 4267 CD 22 2A             64E4 CMPA <credits_prev
        beq  loc_427F                        ; 426A F0 13                64E6 BEQ loc_64F8
        lda  #$F0                            ; 426C A9 F0                64E8 LDA #$F0
        sta  state_timer                     ; 426E 8D 06 2A             64EA STA <state_timer
        stz  rB                              ; 4271 64 00                64EC LDD #$0300
        lda  #>($0300)                       ; 4273 A9 03
        jsr  post_task                       ; 4275 20 37 FA             64EF JSR post_task
        stz  rB                              ; 4278 64 00                64F2 LDD #$0A00
        lda  #>($0A00)                       ; 427A A9 0A
        jmp  post_task                       ; 427C 4C 37 FA             64F5 JMP post_task
loc_427F:
        rts                                  ; 427F 60                   64F8 RTS
restart_title:
        stz  blink_count                     ; 4280 9C 07 2A             64F9 CLR <blink_count
        stz  sub_state                       ; 4283 9C 08 2A             64FB CLR <sub_state
        stz  sub_phase                       ; 4286 9C 0B 2A             64FD CLR <sub_phase
        stz  sub_step                        ; 4289 9C 0E 2A             64FF CLR <sub_step
        lda  #$01                            ; 428C A9 01                6501 LDA #$01
        sta  attract_state                   ; 428E 8D 05 2A             6503 STA <attract_state
        lda  #$FF                            ; 4291 A9 FF                6505 LDA #$FF
        sta  state_timer                     ; 4293 8D 06 2A             6507 STA <state_timer
        rts                                  ; 4296 60                   6509 RTS

; ---- attract_state 2: self-playing demo using the game handlers; a new coin returns to the title
attract_demo:
        lda  credits_prev                    ; 4297 AD 22 2A             650A LDA <credits_prev
        cmp  credits                         ; 429A CD 21 2A             650C CMPA <credits
        bcc  restart_title                   ; 429D 90 E1                650E BCS restart_title
        lda  sub_state                       ; 429F AD 08 2A             6510 LDA <sub_state
        asl  a                               ; 42A2 0A                   6512 LSLA
        ldx  #<(demo_step_tbl-80)            ; 42A3 A2 D6                6513 LDY #demo_step_tbl
        stx  rRY                             ; 42A5 86 03
        ldx  #>(demo_step_tbl-80)            ; 42A7 A2 C9
        stx  rRY+1                           ; 42A9 86 04
        clc                                  ; 42AB 18                   6517 JMP [A,Y]
        adc  #80                             ; 42AC 69 50
        tay                                  ; 42AE A8
        lda  (rRY),y                         ; 42AF B1 03
        sta  rJ+1                            ; 42B1 85 0C
        iny                                  ; 42B3 C8
        lda  (rRY),y                         ; 42B4 B1 03
        sta  rJ                              ; 42B6 85 0B
        jmp  (rJ+$2000)                      ; 42B8 6C 0B 20
demo_clear_screen:
        ldx  screen_busy                     ; 42BB AE 6A 2A             6519 TST <screen_busy
        bne  loc_42D6                        ; 42BE D0 16                651B BNE loc_652E
        inc  sub_state                       ; 42C0 EE 08 2A             651D INC <sub_state
        jsr  clear_work_ram                  ; 42C3 20 0A 7D             651F JSR clear_work_ram
        stz  stage_phase                     ; 42C6 9C 9A 2A             6522 CLR <stage_phase
        stz  boss_round                      ; 42C9 9C 98 2A             6524 CLR <boss_round
        inc  screen_busy                     ; 42CC EE 6A 2A             6526 INC <screen_busy
        stz  rB                              ; 42CF 64 00                6528 LDD #$0000
        lda  #>($0000)                       ; 42D1 A9 00
        jmp  post_task                       ; 42D3 4C 37 FA             652B JMP post_task
loc_42D6:
        rts                                  ; 42D6 60                   652E RTS

; ---- Set up demo variables and point the input player at the recorded script
demo_setup:
        ldx  screen_busy                     ; 42D7 AE 6A 2A             652F TST <screen_busy
        beq  loc_42DF                        ; 42DA F0 03                6531 BNE loc_658E
        jmp  loc_439C                        ; 42DC 4C 9C 43
loc_42DF:
        ldx  #<(demo_input_tbl-80)           ; 42DF A2 E6                6533 LDX #demo_input_tbl
        stx  rRX                             ; 42E1 86 01
        ldx  #>(demo_input_tbl-80)           ; 42E3 A2 C9
        stx  rRX+1                           ; 42E5 86 02
        tax                                  ; 42E7 AA                   6536 STX <demo_input_ptr
        clc                                  ; 42E8 18
        lda  rRX                             ; 42E9 A5 01
        adc  #80                             ; 42EB 69 50
        sta  demo_input_ptr+1                ; 42ED 8D 3C 2A
        lda  rRX+1                           ; 42F0 A5 02
        adc  #0                              ; 42F2 69 00
        sta  demo_input_ptr                  ; 42F4 8D 3B 2A
        sax                                  ; 42F7 22
        jsr  update_flip_screen              ; 42F8 20 73 E6             6538 JSR update_flip_screen
        stz  rB                              ; 42FB 64 00                653B LDD #$0000
        lda  #>($0000)                       ; 42FD A9 00
        sta  two_player_game                 ; 42FF 8D 1D 2A             653E STA <two_player_game
        sta  cur_player                      ; 4302 8D 1C 2A             6540 STA <cur_player
        sta  stage_in_loop                   ; 4305 8D 79 2A             6542 STD <stage_in_loop
        ldx  rB                              ; 4308 A6 00
        stx  stage_in_loop+1                 ; 430A 8E 7A 2A
        sta  stage_x2                        ; 430D 8D B9 2A             6544 STA <stage_x2
        sta  difficulty_level                ; 4310 8D 7B 2A             6546 STD <difficulty_level
        ldx  rB                              ; 4313 A6 00
        stx  difficulty_level+1              ; 4315 8E 7C 2A
        ldx  #<($0038)                       ; 4318 A2 38                6548 LDD #$0038
        stx  rB                              ; 431A 86 00
        lda  #>($0038)                       ; 431C A9 00
        sta  camera_x                        ; 431E 8D D0 2A             654B STD <camera_x
        ldx  rB                              ; 4321 A6 00
        stx  camera_x+1                      ; 4323 8E D1 2A
        ldx  #<($80FF)                       ; 4326 A2 FF                654D LDD #$80FF   ; camera target $80, scroll register $FF
        stx  rB                              ; 4328 86 00
        lda  #>($80FF)                       ; 432A A9 80
        sta  camera_target_x                 ; 432C 8D D2 2A             6550 STA <camera_target_x
        ; 6552 STB IO_SCROLL  (no code needed here)
        ldx  rB                              ; 432F A6 00                6555 STB <scroll_y
        stx  scroll_y                        ; 4331 8E D4 2A
        ldx  #<(hit_dir_unused-80)           ; 4334 A2 38                6557 LDX #hit_dir_unused
        stx  rRX                             ; 4336 86 01
        ldx  #>(hit_dir_unused-80)           ; 4338 A2 2A
        stx  rRX+1                           ; 433A 86 02
        ldx  #<($0009)                       ; 433C A2 09                655A LDD #$0009
        stx  rB                              ; 433E 86 00
        lda  #>($0009)                       ; 4340 A9 00
loc_4342:
        ldy  #80                             ; 4342 A0 50                655D STA ,X+
        sta  (rRX),y                         ; 4344 91 01
        inc  rRX                             ; 4346 E6 01
        bne  loc_434C                        ; 4348 D0 02
        inc  rRX+1                           ; 434A E6 02
loc_434C:
        dec  rB                              ; 434C C6 00                655F DECB
        bne  loc_4342                        ; 434E D0 F2                6560 BNE loc_655D
        lda  #$01                            ; 4350 A9 01                6562 LDA #$01
        sta  demo_input_timer                ; 4352 8D 3A 2A             6564 STA <demo_input_timer
        lda  start_lives                     ; 4355 AD 40 2A             6566 LDA <start_lives
        sta  lives                           ; 4358 8D 78 2A             6568 STA <lives
        stz  rB                              ; 435B 64 00                656A LDD #$0B00
        lda  #>($0B00)                       ; 435D A9 0B
        jsr  post_task                       ; 435F 20 37 FA             656D JSR post_task
        ldx  #<(stage_timer-80)              ; 4362 A2 35                6570 LDX #stage_timer
        stx  rRX                             ; 4364 86 01
        ldx  #>(stage_timer-80)              ; 4366 A2 2A
        stx  rRX+1                           ; 4368 86 02
        ldx  #<($0020)                       ; 436A A2 20                6573 LDD #$0020
        stx  rB                              ; 436C 86 00
        lda  #>($0020)                       ; 436E A9 00
loc_4370:
        ldy  #80                             ; 4370 A0 50                6576 STA ,X+
        sta  (rRX),y                         ; 4372 91 01
        inc  rRX                             ; 4374 E6 01
        bne  loc_437A                        ; 4376 D0 02
        inc  rRX+1                           ; 4378 E6 02
loc_437A:
        dec  rB                              ; 437A C6 00                6578 DECB
        bne  loc_4370                        ; 437C D0 F2                6579 BNE loc_6576
        lda  #$01                            ; 437E A9 01                657B LDA #$01
        sta  stage_phase                     ; 4380 8D 9A 2A             657D STA <stage_phase
        sta  boss_round                      ; 4383 8D 98 2A             657F STA <boss_round
        lda  #$15                            ; 4386 A9 15                6581 LDA #$15
        sta  enemies_left                    ; 4388 8D 87 2A             6583 STA <enemies_left
        ldx  #<($0101)                       ; 438B A2 01                6585 LDD #$0101   ; enter the stage intro at its wait phase with a 1-frame timer
        stx  rB                              ; 438D 86 00
        lda  #>($0101)                       ; 438F A9 01
        sta  sub_phase                       ; 4391 8D 0B 2A             6588 STA <sub_phase
        ldx  rB                              ; 4394 A6 00                658A STB <state_timer
        stx  state_timer                     ; 4396 8E 06 2A
        inc  sub_state                       ; 4399 EE 08 2A             658C INC <sub_state
loc_439C:
        rts                                  ; 439C 60                   658E RTS
demo_end:
        stz  round_end_flag                  ; 439D 9C C2 2A             658F CLR <round_end_flag
        stz  stage_phase                     ; 43A0 9C 9A 2A             6591 CLR <stage_phase
        stz  boss_round                      ; 43A3 9C 98 2A             6593 CLR <boss_round
        inc  attract_state                   ; 43A6 EE 05 2A             6595 INC <attract_state
        stz  sub_state                       ; 43A9 9C 08 2A             6597 CLR <sub_state
        stz  sub_phase                       ; 43AC 9C 0B 2A             6599 CLR <sub_phase
        stz  sub_step                        ; 43AF 9C 0E 2A             659B CLR <sub_step
        rts                                  ; 43B2 60                   659D RTS

; ---- attract_state 3: show the score ranking, then loop back to attract_state 0
attract_ranking:
        lda  credits_prev                    ; 43B3 AD 22 2A             659E LDA <credits_prev
        cmp  credits                         ; 43B6 CD 21 2A             65A0 CMPA <credits
        bcs  loc_43BE                        ; 43B9 B0 03                65A2 LBCS restart_title
        jmp  restart_title                   ; 43BB 4C 80 42
loc_43BE:
        lda  sub_state                       ; 43BE AD 08 2A             65A6 LDA <sub_state
        ldx  #<(ranking_step_tbl-80)         ; 43C1 A2 00                65A8 LDY #ranking_step_tbl
        stx  rRY                             ; 43C3 86 03
        ldx  #>(ranking_step_tbl-80)         ; 43C5 A2 CB
        stx  rRY+1                           ; 43C7 86 04
        asl  a                               ; 43C9 0A                   65AC LSLA
        clc                                  ; 43CA 18                   65AD JSR [A,Y]
        adc  #80                             ; 43CB 69 50
        tay                                  ; 43CD A8
        lda  (rRY),y                         ; 43CE B1 03
        sta  rJ+1                            ; 43D0 85 0C
        iny                                  ; 43D2 C8
        lda  (rRY),y                         ; 43D3 B1 03
        sta  rJ                              ; 43D5 85 0B
        jsr  rcall_J                         ; 43D7 20 98 E2
update_sprites:
        jsr  get_sprite_flip                 ; 43DA 20 82 E6             65AF JSR get_sprite_flip   ; sprite list build (routines at $8F92 / $8FA1)
        jmp  build_sprite_buffer             ; 43DD 4C 33 BD             65B2 JMP build_sprite_buffer
ranking_clear_screen:
        ldx  screen_busy                     ; 43E0 AE 6A 2A             65B5 TST <screen_busy
        bne  loc_43F4                        ; 43E3 D0 0F                65B7 BNE loc_65C5
        lda  #$01                            ; 43E5 A9 01                65B9 LDA #$01
        sta  screen_busy                     ; 43E7 8D 6A 2A             65BB STA <screen_busy
        stz  rB                              ; 43EA 64 00                65BD LDD #$0000
        lda  #>($0000)                       ; 43EC A9 00
        jsr  post_task                       ; 43EE 20 37 FA             65C0 JSR post_task
        inc  sub_state                       ; 43F1 EE 08 2A             65C3 INC <sub_state
loc_43F4:
        rts                                  ; 43F4 60                   65C5 RTS
ranking_draw:
        ldx  screen_busy                     ; 43F5 AE 6A 2A             65C6 TST <screen_busy
        bne  loc_4411                        ; 43F8 D0 17                65C8 BNE loc_65DB
        lda  #$05                            ; 43FA A9 05                65CA LDA #$05
        sta  pal_bank                        ; 43FC 85 27                65CC STA IO_PALBANK
        ldx  #<(ranking_task_list-80)        ; 43FE A2 06                65CF LDX #ranking_task_list
        stx  rRX                             ; 4400 86 01
        ldx  #>(ranking_task_list-80)        ; 4402 A2 CB
        stx  rRX+1                           ; 4404 86 02
        jsr  post_task_list                  ; 4406 20 88 FA             65D2 JSR post_task_list
        lda  #$C0                            ; 4409 A9 C0                65D5 LDA #$C0
        sta  state_timer                     ; 440B 8D 06 2A             65D7 STA <state_timer
        inc  sub_state                       ; 440E EE 08 2A             65D9 INC <sub_state
loc_4411:
        rts                                  ; 4411 60                   65DB RTS
ranking_wait:
        dec  state_timer                     ; 4412 CE 06 2A             65DC DEC <state_timer
        bne  loc_4423                        ; 4415 D0 0C                65DE BNE loc_65E9
        jsr  clear_work_ram                  ; 4417 20 0A 7D             65E0 JSR clear_work_ram
        stz  sub_state                       ; 441A 9C 08 2A             65E3 CLR <sub_state
        stz  sub_phase                       ; 441D 9C 0B 2A             65E5 CLR <sub_phase
        stz  attract_state                   ; 4420 9C 05 2A             65E7 CLR <attract_state
loc_4423:
        rts                                  ; 4423 60                   65E9 RTS

; ---- main_state 2: dispatch on sub_state 0..7 (setup, player change, intro, round init, play, clear, death, game over)
state_game:
        lda  sub_state                       ; 4424 AD 08 2A             65EA LDA <sub_state
        asl  a                               ; 4427 0A                   65EC LSLA
        ldx  #<(game_step_tbl-80)            ; 4428 A2 13                65ED LDX #game_step_tbl   ; the table at $BD79 has 8 entries; the last one is $6C1A
        stx  rRX                             ; 442A 86 01
        ldx  #>(game_step_tbl-80)            ; 442C A2 CB
        stx  rRX+1                           ; 442E 86 02
        clc                                  ; 4430 18                   65F0 JMP [A,X]
        adc  #80                             ; 4431 69 50
        tay                                  ; 4433 A8
        lda  (rRX),y                         ; 4434 B1 01
        sta  rJ+1                            ; 4436 85 0C
        iny                                  ; 4438 C8
        lda  (rRX),y                         ; 4439 B1 01
        sta  rJ                              ; 443B 85 0B
        jmp  (rJ+$2000)                      ; 443D 6C 0B 20
