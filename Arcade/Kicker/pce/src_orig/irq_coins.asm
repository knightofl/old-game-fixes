; irq_coins - bank 0, always at $E000, starts at $F5FC
        .segment "KERNEL"

; ---- Age the input history (4 samples of SYSTEM, 2 of P1 / P2) and read the ports inverted
read_inputs:
        lda  in_system_old2                  ; F5FC AD 36 2A             626B LDA <in_system_old2
        sta  in_system_old3                  ; F5FF 8D 37 2A             626D STA <in_system_old3
        lda  in_system_old                   ; F602 AD 33 2A             626F LDA <in_system_old
        sta  in_system_old2                  ; F605 8D 36 2A             6271 STA <in_system_old2
        lda  in_system                       ; F608 AD 30 2A             6273 LDA <in_system
        sta  in_system_old                   ; F60B 8D 33 2A             6275 STA <in_system_old
        lda  in_p1                           ; F60E AD 31 2A             6277 LDA <in_p1
        sta  in_p1_old                       ; F611 8D 34 2A             6279 STA <in_p1_old
        lda  in_p2                           ; F614 AD 32 2A             627B LDA <in_p2
        sta  in_p2_old                       ; F617 8D 35 2A             627D STA <in_p2_old
        lda  pad_system                      ; F61A A5 2E                627F LDA IO_SYSTEM
        eor  #$FF                            ; F61C 49 FF                6282 COMA
        sta  in_system                       ; F61E 8D 30 2A             6283 STA <in_system
        lda  pad_p1                          ; F621 A5 2C                6285 LDA IO_P1
        eor  #$FF                            ; F623 49 FF                6288 COMA
        ldx  pad_p2                          ; F625 A6 2D                6289 LDB IO_P2
        stx  rB                              ; F627 86 00
        tax                                  ; F629 AA                   628C COMB
        lda  rB                              ; F62A A5 00
        eor  #$FF                            ; F62C 49 FF
        sta  rB                              ; F62E 85 00
        sax                                  ; F630 22
        sta  in_p1                           ; F631 8D 31 2A             628D STD <in_p1
        ldx  rB                              ; F634 A6 00
        stx  in_p1+1                         ; F636 8E 32 2A
        rts                                  ; F639 60                   628F RTS

; ---- Drive the two coin counter outputs, then detect and count new coins
service_coins:
        ldx  #<(coin1_state-80)              ; F63A A2 D3                6290 LDX #coin1_state
        stx  rRX                             ; F63C 86 01
        ldx  #>(coin1_state-80)              ; F63E A2 29
        stx  rRX+1                           ; F640 86 02
        ldx  #<(coin1_counter_out-80)        ; F642 A2 ED                6293 LDU #coin1_counter_out
        stx  rRU                             ; F644 86 05
        ldx  #>(coin1_counter_out-80)        ; F646 A2 29
        stx  rRU+1                           ; F648 86 06
        jsr  pulse_coin_counter              ; F64A 20 AD F6             6296 BSR pulse_coin_counter
        ldx  ctrl_shadow                     ; F64D AE 1A 2A             6298 LDB <ctrl_shadow
        stx  rB                              ; F650 86 00
        ldy  #80                             ; F652 A0 50                629A TST ,U
        lda  (rRU),y                         ; F654 B1 05
        beq  loc_F660                        ; F656 F0 08                629C BEQ loc_62A2
        lda  rB                              ; F658 A5 00                629E ORB #$08   ; ctrl bit 3 = coin counter 1
        ora  #$08                            ; F65A 09 08
        sta  rB                              ; F65C 85 00
        bra  loc_F666                        ; F65E 80 06                62A0 BRA loc_62A4
loc_F660:
        lda  rB                              ; F660 A5 00                62A2 ANDB #$F7
        and  #$F7                            ; F662 29 F7
        sta  rB                              ; F664 85 00
loc_F666:
        ldx  rB                              ; F666 A6 00                62A4 STB <ctrl_shadow
        stx  ctrl_shadow                     ; F668 8E 1A 2A
        ; 62A6 STB >IO_CTRL  (no code needed here)
        tax                                  ; F66B AA                   62A9 LEAX <<5,X
        clc                                  ; F66C 18
        lda  rRX                             ; F66D A5 01
        adc  #5                              ; F66F 69 05
        sta  rRX                             ; F671 85 01
        bcc  loc_F677                        ; F673 90 02
        inc  rRX+1                           ; F675 E6 02
loc_F677:
        txa                                  ; F677 8A
        ldx  #<(coin2_counter_out-80)        ; F678 A2 EF                62AB LDU #coin2_counter_out
        stx  rRU                             ; F67A 86 05
        ldx  #>(coin2_counter_out-80)        ; F67C A2 29
        stx  rRU+1                           ; F67E 86 06
        jsr  pulse_coin_counter              ; F680 20 AD F6             62AE BSR pulse_coin_counter
        ldx  ctrl_shadow                     ; F683 AE 1A 2A             62B0 LDB <ctrl_shadow
        stx  rB                              ; F686 86 00
        ldy  #80                             ; F688 A0 50                62B2 TST ,U
        lda  (rRU),y                         ; F68A B1 05
        beq  loc_F696                        ; F68C F0 08                62B4 BEQ loc_62BA
        lda  rB                              ; F68E A5 00                62B6 ORB #$10   ; ctrl bit 4 = coin counter 2
        ora  #$10                            ; F690 09 10
        sta  rB                              ; F692 85 00
        bra  loc_F69C                        ; F694 80 06                62B8 BRA loc_62BC
loc_F696:
        lda  rB                              ; F696 A5 00                62BA ANDB #$EF
        and  #$EF                            ; F698 29 EF
        sta  rB                              ; F69A 85 00
loc_F69C:
        ldx  rB                              ; F69C A6 00                62BC STB <ctrl_shadow
        stx  ctrl_shadow                     ; F69E 8E 1A 2A
        ; 62BE STB >IO_CTRL  (no code needed here)
        jsr  detect_coin_edges               ; F6A1 20 F0 F6             62C1 BSR detect_coin_edges
        ldx  rB                              ; F6A4 A6 00                62C3 STB <tmp_50
        stx  tmp_50                          ; F6A6 8E 50 2A
        jsr  register_coins                  ; F6A9 20 29 F7             62C5 BSR register_coins
        rts                                  ; F6AC 60                   62C7 RTS

; ---- X = coin state, U = output flag: each pending pulse is 30 frames on, 30 frames off
pulse_coin_counter:
        cla                                  ; F6AD 62                   62C8 CLRA
        ldy  #82                             ; F6AE A0 52                62C9 LDB <<2,X
        tax                                  ; F6B0 AA
        lda  (rRX),y                         ; F6B1 B1 01
        sta  rB                              ; F6B3 85 00
        sax                                  ; F6B5 22
        beq  loc_F6CD                        ; F6B6 F0 15                62CB BEQ loc_62D7
        dec  rB                              ; F6B8 C6 00                62CD DECB
        ldy  #82                             ; F6BA A0 52                62CE STB <<2,X
        tax                                  ; F6BC AA
        lda  rB                              ; F6BD A5 00
        sta  (rRX),y                         ; F6BF 91 01
        sax                                  ; F6C1 22
        ldx  rB                              ; F6C2 A6 00                62D0 CMPB #$1E   ; timer reached $1E: switch the output off (A = 0)
        cpx  #$1E                            ; F6C4 E0 1E
        bne  loc_F6EF                        ; F6C6 D0 27                62D2 BNE loc_62E4
        ldy  #80                             ; F6C8 A0 50                62D4 STA ,U
        sta  (rRU),y                         ; F6CA 91 05
        rts                                  ; F6CC 60                   62D6 RTS
loc_F6CD:
        ldy  #80                             ; F6CD A0 50                62D7 LDB ,X
        tax                                  ; F6CF AA
        lda  (rRX),y                         ; F6D0 B1 01
        sta  rB                              ; F6D2 85 00
        sax                                  ; F6D4 22
        beq  loc_F6EF                        ; F6D5 F0 18                62D9 BEQ loc_62E4
        ldy  #80                             ; F6D7 A0 50                62DB DEC ,X
        tax                                  ; F6D9 AA
        lda  (rRX),y                         ; F6DA B1 01
        dec  a                               ; F6DC 3A
        sta  (rRX),y                         ; F6DD 91 01
        sax                                  ; F6DF 22
        inc  a                               ; F6E0 1A                   62DD INCA   ; start a new pulse
        ldy  #80                             ; F6E1 A0 50                62DE STA ,U
        sta  (rRU),y                         ; F6E3 91 05
        ldx  #$3C                            ; F6E5 A2 3C                62E0 LDB #$3C
        stx  rB                              ; F6E7 86 00
        ldy  #82                             ; F6E9 A0 52                62E2 STB <<2,X
        lda  rB                              ; F6EB A5 00
        sta  (rRX),y                         ; F6ED 91 01
loc_F6EF:
        rts                                  ; F6EF 60                   62E4 RTS

; ---- Returns B = debounced edges of coin1 / coin2 / service: two samples active then two inactive
detect_coin_edges:
        ldx  in_system                       ; F6F0 AE 30 2A             62E5 LDB <in_system
        stx  rB                              ; F6F3 86 00
        lda  rB                              ; F6F5 A5 00                62E7 ORB <in_system_old
        ora  in_system_old                   ; F6F7 0D 33 2A
        sta  rB                              ; F6FA 85 00
        tax                                  ; F6FC AA                   62E9 COMB
        lda  rB                              ; F6FD A5 00
        eor  #$FF                            ; F6FF 49 FF
        sta  rB                              ; F701 85 00
        sax                                  ; F703 22
        lda  rB                              ; F704 A5 00                62EA ANDB <in_system_old2
        and  in_system_old2                  ; F706 2D 36 2A
        sta  rB                              ; F709 85 00
        lda  rB                              ; F70B A5 00                62EC ANDB <in_system_old3
        and  in_system_old3                  ; F70D 2D 37 2A
        sta  rB                              ; F710 85 00
        lda  rB                              ; F712 A5 00                62EE ANDB #$07
        and  #$07                            ; F714 29 07
        sta  rB                              ; F716 85 00
        beq  loc_F768                        ; F718 F0 4E                62F0 BEQ loc_631F
        ldx  rB                              ; F71A A6 00                62F2 PSHS B
        phx                                  ; F71C DA
        ldx  game_active                     ; F71D AE 1E 2A             62F4 TST <game_active   ; coin sound only when no game is running
        bne  loc_F725                        ; F720 D0 03                62F6 BNE loc_62FB
        jsr  snd_stop_sfx_01                 ; F722 20 C1 F8             62F8 JSR snd_stop_sfx_01
loc_F725:
        plx                                  ; F725 FA                   62FB PULS B,PC
        stx  rB                              ; F726 86 00
        rts                                  ; F728 60

; ---- Count the edges in tmp_50: bit0 coin1, bit1 coin2, bit2 service (one credit)
register_coins:
        ldx  tmp_50                          ; F729 AE 50 2A             62FD LDB <tmp_50
        stx  rB                              ; F72C 86 00
        lda  rB                              ; F72E A5 00                62FF BITB #$01
        and  #$01                            ; F730 29 01
        beq  loc_F73F                        ; F732 F0 0B                6301 BEQ loc_6308
        ldx  #<(coin1_state-80)              ; F734 A2 D3                6303 LDX #coin1_state
        stx  rRX                             ; F736 86 01
        ldx  #>(coin1_state-80)              ; F738 A2 29
        stx  rRX+1                           ; F73A 86 02
        jsr  count_coin                      ; F73C 20 69 F7             6306 BSR count_coin
loc_F73F:
        ldx  tmp_50                          ; F73F AE 50 2A             6308 LDB <tmp_50
        stx  rB                              ; F742 86 00
        lda  rB                              ; F744 A5 00                630A BITB #$02
        and  #$02                            ; F746 29 02
        beq  loc_F755                        ; F748 F0 0B                630C BEQ loc_6313
        ldx  #<(coin2_state-80)              ; F74A A2 D8                630E LDX #coin2_state
        stx  rRX                             ; F74C 86 01
        ldx  #>(coin2_state-80)              ; F74E A2 29
        stx  rRX+1                           ; F750 86 02
        jsr  count_coin                      ; F752 20 69 F7             6311 BSR count_coin
loc_F755:
        ldx  tmp_50                          ; F755 AE 50 2A             6313 LDB <tmp_50
        stx  rB                              ; F758 86 00
        lda  rB                              ; F75A A5 00                6315 BITB #$04
        and  #$04                            ; F75C 29 04
        beq  loc_F768                        ; F75E F0 08                6317 BEQ loc_631F
        inc  credits                         ; F760 EE 21 2A             6319 INC <credits   ; service credit, saturates at 255
        bne  loc_F768                        ; F763 D0 03                631B BNE loc_631F
        dec  credits                         ; F765 CE 21 2A             631D DEC <credits
loc_F768:
        rts                                  ; F768 60                   631F RTS

; ---- X = coin state: queue a counter pulse; when coins reach the rate add the credits
count_coin:
        ldy  #80                             ; F769 A0 50                6320 INC ,X
        lda  (rRX),y                         ; F76B B1 01
        inc  a                               ; F76D 1A
        sta  (rRX),y                         ; F76E 91 01
        ldy  #81                             ; F770 A0 51                6322 INC <<1,X
        lda  (rRX),y                         ; F772 B1 01
        inc  a                               ; F774 1A
        sta  (rRX),y                         ; F775 91 01
        ldy  #81                             ; F777 A0 51                6324 LDA <<1,X
        lda  (rRX),y                         ; F779 B1 01
        ldy  #83                             ; F77B A0 53                6326 CMPA <<3,X
        cmp  (rRX),y                         ; F77D D1 01
        bne  loc_F768                        ; F77F D0 E7                6328 BNE loc_631F
        ldy  #84                             ; F781 A0 54                632A LDA <<4,X
        lda  (rRX),y                         ; F783 B1 01
        clc                                  ; F785 18                   632C ADDA <credits
        adc  credits                         ; F786 6D 21 2A
        bcs  loc_F78E                        ; F789 B0 03                632E BCS loc_6332   ; discard if the credit count would overflow
        sta  credits                         ; F78B 8D 21 2A             6330 STA <credits
loc_F78E:
        ldy  #81                             ; F78E A0 51                6332 CLR <<1,X
        cla                                  ; F790 62
        sta  (rRX),y                         ; F791 91 01
        rts                                  ; F793 60                   6334 RTS
