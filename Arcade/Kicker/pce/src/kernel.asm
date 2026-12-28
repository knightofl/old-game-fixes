; kernel - bank 0, always at $E000, starts at $E000
        .segment "KERNEL"

; ---------------------------------------------------------------- reset

; ---- reset: silence both PSGs, delay, test RAM and ROM, then jump to game_start
reset:
        sei                                  ; E000 78
        csh                                  ; E001 D4
        cld                                  ; E002 D8
        lda  #$FF                            ; E003 A9 FF
        tam  #$01                            ; E005 53 01
        lda  #$F8                            ; E007 A9 F8
        tam  #$02                            ; E009 53 02
        ldx  #$FF                            ; E00B A2 FF
        txs                                  ; E00D 9A
        stz  a:TIM_CTL                       ; E00E 9C 01 0C
        lda  #7                              ; E011 A9 07
        sta  a:IRQ_OFF                       ; E013 8D 02 14
        sta  a:IRQ_ACK                       ; E016 8D 03 14
        stz  $2000                           ; E019 9C 00 20             clear all RAM
        tii  $2000, $2001, $1FFF             ; E01C 73 00 20 01 20 FF 1F
        stz  a:VCE_ADR                       ; E023 9C 02 04             everything black while the pictures are loaded
        stz  a:VCE_ADR+1                     ; E026 9C 03 04
        ldx  #0                              ; E029 A2 00
        ldy  #2                              ; E02B A0 02
loc_E02D:
        stz  a:VCE_DAT                       ; E02D 9C 04 04
        stz  a:VCE_DAT+1                     ; E030 9C 05 04
        inx                                  ; E033 E8
        bne  loc_E02D                        ; E034 D0 F7
        dey                                  ; E036 88
        bne  loc_E02D                        ; E037 D0 F4
        lda  a:VDC_REG                       ; E039 AD 00 00
        ldx  #0                              ; E03C A2 00
loc_E03E:
        lda  vdc_init,x                      ; E03E BD 25 E1
        bmi  loc_E057                        ; E041 30 14
        sta  a:VDC_REG                       ; E043 8D 00 00
        lda  vdc_init+1,x                    ; E046 BD 26 E1
        sta  a:VDC_LO                        ; E049 8D 02 00
        lda  vdc_init+2,x                    ; E04C BD 27 E1
        sta  a:VDC_HI                        ; E04F 8D 03 00
        inx                                  ; E052 E8
        inx                                  ; E053 E8
        inx                                  ; E054 E8
        bra  loc_E03E                        ; E055 80 E7
loc_E057:
        stz  a:VCE_CTL                       ; E057 9C 00 04             5.37 MHz dots, 262 lines
        jsr  psg_init                        ; E05A 20 FA E8
        jsr  load_vram                       ; E05D 20 59 E1
        lda  #<MAINBANK                      ; E060 A9 01                the game: $4000-$DFFF
        tam  #$04                            ; E062 53 04
        inc  a                               ; E064 1A
        tam  #$08                            ; E065 53 08
        inc  a                               ; E067 1A
        tam  #$10                            ; E068 53 10
        inc  a                               ; E06A 1A
        tam  #$20                            ; E06B 53 20
        inc  a                               ; E06D 1A
        tam  #$40                            ; E06E 53 40
; ---- what game_start ($6000) does after its hardware part
        ldx  #0                              ; E070 A2 00
loc_E072:
        lda  #$FF                            ; E072 A9 FF
        sta  task_queue,x                    ; E074 9D 40 2B
        inx                                  ; E077 E8
        cpx  #$40                            ; E078 E0 40
        bne  loc_E072                        ; E07A D0 F6
        ldx  #$3F                            ; E07C A2 3F
loc_E07E:
        lda  default_hiscores,x              ; E07E BD A7 C8
        sta  ranking_table,x                 ; E081 9D 00 2B
        dex                                  ; E084 CA
        bpl  loc_E07E                        ; E085 10 F7
        ldx  #3                              ; E087 A2 03
loc_E089:
        lda  default_hiscores+4,x            ; E089 BD AB C8
        sta  hi_score,x                      ; E08C 9D F0 2A
        sta  score,x                         ; E08F 9D 81 2A
        dex                                  ; E092 CA
        bpl  loc_E089                        ; E093 10 F4
        lda  #>task_queue                    ; E095 A9 2B
        sta  task_wr                         ; E097 8D 12 2A
        sta  task_rd                         ; E09A 8D 14 2A
        lda  #<task_queue                    ; E09D A9 40
        sta  task_wr+1                       ; E09F 8D 13 2A
        sta  task_rd+1                       ; E0A2 8D 15 2A
        lda  #>snd_queue                     ; E0A5 A9 2B
        sta  sndq_wr                         ; E0A7 8D 16 2A
        sta  sndq_rd                         ; E0AA 8D 18 2A
        lda  #<snd_queue                     ; E0AD A9 80
        sta  sndq_wr+1                       ; E0AF 8D 17 2A
        sta  sndq_rd+1                       ; E0B2 8D 19 2A
        ldx  #dip_end-dip_init-1             ; E0B5 A2 0A
loc_E0B7:
        lda  dip_init,x                      ; E0B7 BD 1A E1
        sta  start_lives,x                   ; E0BA 9D 40 2A
        dex                                  ; E0BD CA
        bpl  loc_E0B7                        ; E0BE 10 F7
        lda  #1                              ; E0C0 A9 01
        sta  coin1_rate                      ; E0C2 8D 26 2A
        sta  coin1_rate+1                    ; E0C5 8D 27 2A
        sta  coin2_rate                      ; E0C8 8D 2B 2A
        sta  coin2_rate+1                    ; E0CB 8D 2C 2A
        lda  #$A5                            ; E0CE A9 A5
        sta  dsw2                            ; E0D0 8D 2E 2A
        lda  #$F0                            ; E0D3 A9 F0
        sta  dsw3                            ; E0D5 8D 2F 2A
        lda  #6                              ; E0D8 A9 06
        sta  ctrl_shadow                     ; E0DA 8D 1A 2A
        lda  #$10                            ; E0DD A9 10                blank tile map
        ldx  #0                              ; E0DF A2 00
loc_E0E1:
        sta  $3C00,x                         ; E0E1 9D 00 3C
        sta  $3D00,x                         ; E0E4 9D 00 3D
        sta  $3E00,x                         ; E0E7 9D 00 3E
        sta  $3F00,x                         ; E0EA 9D 00 3F
        inx                                  ; E0ED E8
        bne  loc_E0E1                        ; E0EE D0 F1
        ldx  #31                             ; E0F0 A2 1F
loc_E0F2:
        sta  dirty,x                         ; E0F2 9D 00 22
        dex                                  ; E0F5 CA
        bpl  loc_E0F2                        ; E0F6 10 FA
        lda  #$FF                            ; E0F8 A9 FF
        sta  pal_cur                         ; E0FA 85 28
        sta  scroll_y                        ; E0FC 8D D4 2A
        lda  #13                             ; E0FF A9 0D
        sta  a:TIM_CNT                       ; E101 8D 00 0C
        lda  #1                              ; E104 A9 01
        sta  a:IRQ_OFF                       ; E106 8D 02 14
        sta  a:TIM_CTL                       ; E109 8D 01 0C
        st0  #$05                            ; E10C 03 05                screen on, both VDC interrupts
        st1  #$CC                            ; E10E 13 CC
        st2  #$08                            ; E110 23 08
        st0  #0                              ; E112 03 00
        stz  vdc_sel                         ; E114 64 1E
        cli                                  ; E116 58
        jmp  main_loop                       ; E117 4C 68 F5
dip_init:
        .byte $03,$00,$FF,$00,$04,$01,$00,$07,$00,$00,$03 ; E11A
; register, value. 224 x 240 picture, map of 32 x 32 cells
dip_end:
vdc_init:
        .byte 5, <(0), >(0)                  ; E125
        .byte 6, <(64+32), >(64+32)          ; E128
        .byte 7, <(16), >(16)                ; E12B
        .byte 8, <(0), >(0)                  ; E12E
        .byte 9, <(0), >(0)                  ; E131
        .byte 10, <($0402), >($0402)         ; E134
        .byte 11, <($061B), >($061B)         ; E137
        .byte 12, <($1002), >($1002)         ; E13A
        .byte 13, <($00EF), >($00EF)         ; E13D
        .byte 14, <(4), >(4)                 ; E140
        .byte 15, <(0), >(0)                 ; E143
        .byte 19, <(VR_SATB), >(VR_SATB)     ; E146
        .byte $FF                            ; E149
; ---------------------------------------------------------------- pictures into VRAM
copy_banks:
        tya                                  ; E14A 98
        tam  #$04                            ; E14B 53 04
        tia  $4000, VDC_LO, $2000            ; E14D E3 00 40 02 00 00 20
        iny                                  ; E154 C8
        dex                                  ; E155 CA
        bne  copy_banks                      ; E156 D0 F2
        rts                                  ; E158 60
load_vram:
        st0  #$00                            ; E159 03 00
        st1  #$00                            ; E15B 13 00
        st2  #$00                            ; E15D 23 00
        st0  #2                              ; E15F 03 02
        ldx  #0                              ; E161 A2 00
        ldy  #$10                            ; E163 A0 10
loc_E165:
        st1  #0                              ; E165 13 00
        st2  #0                              ; E167 23 00
        dex                                  ; E169 CA
        bne  loc_E165                        ; E16A D0 F9
        dey                                  ; E16C 88
        bne  loc_E165                        ; E16D D0 F6
        st0  #$00                            ; E16F 03 00
        st1  #$00                            ; E171 13 00
        st2  #$10                            ; E173 23 10
        st0  #$02                            ; E175 03 02
        ldy  #$06                            ; E177 A0 06
        ldx  #$02                            ; E179 A2 02
        jsr  copy_banks                      ; E17B 20 4A E1
        st0  #$00                            ; E17E 03 00
        st1  #$00                            ; E180 13 00
        st2  #$40                            ; E182 23 40
        st0  #$02                            ; E184 03 02
        ldy  #$08                            ; E186 A0 08
        ldx  #$04                            ; E188 A2 04
        jsr  copy_banks                      ; E18A 20 4A E1
        lda  #<MISCBANK                      ; E18D A9 0C
        tam  #$04                            ; E18F 53 04
        inc  a                               ; E191 1A
        tam  #$08                            ; E192 53 08
        st0  #$00                            ; E194 03 00
        st1  #$00                            ; E196 13 00
        st2  #$30                            ; E198 23 30
        st0  #2                              ; E19A 03 02
        tia  gfx_flips, VDC_LO, gfx_flips_end-gfx_flips ; E19C E3 00 58 02 00 E0 13
        st0  #$00                            ; E1A3 03 00
        st1  #$00                            ; E1A5 13 00
        st2  #$08                            ; E1A7 23 08
        st0  #2                              ; E1A9 03 02
        tia  gfx_vari, VDC_LO, gfx_vari_end-gfx_vari ; E1AB E3 E0 6B 02 00 80 01
        rts                                  ; E1B2 60
; ---------------------------------------------------------------- interrupts
irq_vdc:
        pha                                  ; E1B3 48
        phx                                  ; E1B4 DA
        phy                                  ; E1B5 5A
        lda  a:VDC_REG                       ; E1B6 AD 00 00
        bit  #$20                            ; E1B9 89 20
        bne  vblank                          ; E1BB D0 16
        bit  #$04                            ; E1BD 89 04
        beq  loc_E1CF                        ; E1BF F0 0E
        st0  #7                              ; E1C1 03 07                line 32: below the status lines the stage scrolls
        lda  bxr_play                        ; E1C3 A5 26
        sta  a:VDC_LO                        ; E1C5 8D 02 00
        st2  #0                              ; E1C8 23 00
        lda  vdc_sel                         ; E1CA A5 1E
        sta  a:VDC_REG                       ; E1CC 8D 00 00
loc_E1CF:
        ply                                  ; E1CF 7A
        plx                                  ; E1D0 FA
        pla                                  ; E1D1 68
        rti                                  ; E1D2 40
vblank:
        st0  #$07                            ; E1D3 03 07
        st1  #$10                            ; E1D5 13 10
        st2  #$00                            ; E1D7 23 00
        lda  vdc_sel                         ; E1D9 A5 1E
        sta  a:VDC_REG                       ; E1DB 8D 00 00
        inc  ticks                           ; E1DE E6 22
        inc  frames                          ; E1E0 E6 23
        stz  a:TIM_CTL                       ; E1E2 9C 01 0C             eight sound ticks per frame, in step with the picture
        lda  #1                              ; E1E5 A9 01
        sta  a:TIM_CTL                       ; E1E7 8D 01 0C
        lda  #8                              ; E1EA A9 08
        sta  snd_left                        ; E1EC 85 21
        lda  vbl_busy                        ; E1EE A5 1F
        beq  loc_E1FC                        ; E1F0 F0 0A
        inc  lost                            ; E1F2 E6 24
        bne  loc_E1F8                        ; E1F4 D0 02
        inc  lost+1                          ; E1F6 E6 25
loc_E1F8:
        ply                                  ; E1F8 7A
        plx                                  ; E1F9 FA
        pla                                  ; E1FA 68
        rti                                  ; E1FB 40
loc_E1FC:
        inc  vbl_busy                        ; E1FC E6 1F
        lda  #15                             ; E1FE A9 0F                arcade: row = line + scroll + 1, turned 90 degrees
        sec                                  ; E200 38
        sbc  scroll_y                        ; E201 ED D4 2A
        sta  bxr_play                        ; E204 85 26
        cli                                  ; E206 58
        ldx  #rEnd-rB-1                      ; E207 A2 10
loc_E209:
        lda  rB,x                            ; E209 B5 00
        pha                                  ; E20B 48
        dex                                  ; E20C CA
        bpl  loc_E209                        ; E20D 10 FA
        tma  #$40                            ; E20F 43 40                the sound or map bank may be in place of the game
        pha                                  ; E211 48
        lda  #<MAINBANK+4                    ; E212 A9 05
        tam  #$40                            ; E214 53 40
        jsr  frame                           ; E216 20 5D E2
        pla                                  ; E219 68
        tam  #$40                            ; E21A 53 40
        ldx  #0                              ; E21C A2 00
loc_E21E:
        pla                                  ; E21E 68
        sta  rB,x                            ; E21F 95 00
        inx                                  ; E221 E8
        cpx  #rEnd-rB                        ; E222 E0 11
        bne  loc_E21E                        ; E224 D0 F8
        sei                                  ; E226 78
        stz  vbl_busy                        ; E227 64 1F
        ply                                  ; E229 7A
        plx                                  ; E22A FA
        pla                                  ; E22B 68
irq_none:
        rti                                  ; E22C 40
irq_timer:
        pha                                  ; E22D 48
        phx                                  ; E22E DA
        phy                                  ; E22F 5A
        sta  a:IRQ_ACK                       ; E230 8D 03 14
        inc  ticks                           ; E233 E6 22
        lda  snd_left                        ; E235 A5 21
        beq  loc_E259                        ; E237 F0 20
        lda  snd_busy                        ; E239 A5 20
        bne  loc_E259                        ; E23B D0 1C
        dec  snd_left                        ; E23D C6 21
        inc  snd_busy                        ; E23F E6 20
        cli                                  ; E241 58
        lda  paused                          ; E242 A5 2F
        bne  loc_E256                        ; E244 D0 10
        tma  #$40                            ; E246 43 40
        pha                                  ; E248 48
        lda  #<SOUNDBANK                     ; E249 A9 0E
        tam  #$40                            ; E24B 53 40
        jsr  nmi_body                        ; E24D 20 DE C0
        pla                                  ; E250 68
        tam  #$40                            ; E251 53 40
        jsr  psg_update                      ; E253 20 6C E9
loc_E256:
        sei                                  ; E256 78
        stz  snd_busy                        ; E257 64 20
loc_E259:
        ply                                  ; E259 7A
        plx                                  ; E25A FA
        pla                                  ; E25B 68
        rti                                  ; E25C 40
; ---------------------------------------------------------------- one frame, like irq_handler ($620D)
frame:
        lda  pal_bank                        ; E25D A5 27
        cmp  pal_cur                         ; E25F C5 28
        beq  loc_E266                        ; E261 F0 03
        jsr  set_palettes                    ; E263 20 9F E2
loc_E266:
        lda  #12                             ; E266 A9 0C
        sta  budget                          ; E268 85 31
        jsr  update_map                      ; E26A 20 DA E2
        jsr  read_pad                        ; E26D 20 3F E4
        lda  paused                          ; E270 A5 2F
        beq  loc_E275                        ; E272 F0 01
        rts                                  ; E274 60
loc_E275:
        jsr  snd_queue_to_nmi                ; E275 20 18 F8
        inc  frame_count+1                   ; E278 EE 20 2A
        bne  loc_E280                        ; E27B D0 03
        inc  frame_count                     ; E27D EE 1F 2A
loc_E280:
        jsr  read_inputs                     ; E280 20 FC F5
        lda  main_state                      ; E283 AD 02 2A
        asl  a                               ; E286 0A
        tax                                  ; E287 AA
        lda  main_state_tbl,x                ; E288 BD E7 C8
        sta  rJ+1                            ; E28B 85 0C
        lda  main_state_tbl+1,x              ; E28D BD E8 C8
        sta  rJ                              ; E290 85 0B
        jsr  rcall_J                         ; E292 20 98 E2
        jmp  put_sprites                     ; E295 4C 7A E3
rcall_J:
        jmp  (rJ+$2000)                      ; E298 6C 0B 20             absolute operand: the zero page lies at $2000
scall_J:
        jmp  (sJ+$2000)                      ; E29B 6C 1C 20
nmi_exit:
        rts                                  ; E29E 60
; ---- palettes of one of the six arcade banks: 256 tile and 256 sprite colours
set_palettes:
        lda  pal_bank                        ; E29F A5 27
        sta  pal_cur                         ; E2A1 85 28
        tma  #$04                            ; E2A3 43 04
        pha                                  ; E2A5 48
        lda  #<MISCBANK                      ; E2A6 A9 0C
        tam  #$04                            ; E2A8 53 04
        lda  pal_cur                         ; E2AA A5 28
        and  #7                              ; E2AC 29 07
        asl  a                               ; E2AE 0A
        tax                                  ; E2AF AA
        lda  paltab,x                        ; E2B0 BD A6 FD
        sta  ka                              ; E2B3 85 34
        lda  paltab+1,x                      ; E2B5 BD A7 FD
        sta  ka+1                            ; E2B8 85 35
        stz  a:VCE_ADR                       ; E2BA 9C 02 04
        stz  a:VCE_ADR+1                     ; E2BD 9C 03 04
        ldx  #4                              ; E2C0 A2 04
        cly                                  ; E2C2 C2
loc_E2C3:
        lda  (ka),y                          ; E2C3 B1 34
        sta  a:VCE_DAT                       ; E2C5 8D 04 04
        iny                                  ; E2C8 C8
        lda  (ka),y                          ; E2C9 B1 34
        sta  a:VCE_DAT+1                     ; E2CB 8D 05 04
        iny                                  ; E2CE C8
        bne  loc_E2C3                        ; E2CF D0 F2
        inc  ka+1                            ; E2D1 E6 35
        dex                                  ; E2D3 CA
        bne  loc_E2C3                        ; E2D4 D0 ED
        pla                                  ; E2D6 68
        tam  #$04                            ; E2D7 53 04
        rts                                  ; E2D9 60
; ---- changed columns of the tile map (one arcade row of 32 cells = one screen column)
update_map:
        lda  #$05                            ; E2DA A9 05
        sta  vdc_sel                         ; E2DC 85 1E
        sta  a:VDC_REG                       ; E2DE 8D 00 00
        st1  #$CC                            ; E2E1 13 CC
        st2  #$08                            ; E2E3 23 08                address step 32
        ldx  #31                             ; E2E5 A2 1F
loc_E2E7:
        lda  dirty,x                         ; E2E7 BD 00 22
        beq  loc_E2FA                        ; E2EA F0 0E
        stz  dirty,x                         ; E2EC 9E 00 22
        stx  col                             ; E2EF 86 30
        jsr  put_column                      ; E2F1 20 FE E2
        ldx  col                             ; E2F4 A6 30
        dec  budget                          ; E2F6 C6 31
        beq  loc_E2FD                        ; E2F8 F0 03
loc_E2FA:
        dex                                  ; E2FA CA
        bpl  loc_E2E7                        ; E2FB 10 EA
loc_E2FD:
        rts                                  ; E2FD 60
put_column:
        lda  #$00                            ; E2FE A9 00
        sta  vdc_sel                         ; E300 85 1E
        sta  a:VDC_REG                       ; E302 8D 00 00
        lda  #31                             ; E305 A9 1F
        sec                                  ; E307 38
        sbc  col                             ; E308 E5 30
        sta  a:VDC_LO                        ; E30A 8D 02 00
        st2  #0                              ; E30D 23 00
        lda  #$02                            ; E30F A9 02
        sta  vdc_sel                         ; E311 85 1E
        sta  a:VDC_REG                       ; E313 8D 00 00
        lda  col                             ; E316 A5 30                $3C00 / $3800 + column * 32
        lsr  a                               ; E318 4A
        lsr  a                               ; E319 4A
        lsr  a                               ; E31A 4A
        ora  #$3C                            ; E31B 09 3C
        sta  kt+1                            ; E31D 85 33
        and  #$FB                            ; E31F 29 FB
        sta  ka+1                            ; E321 85 35
        lda  col                             ; E323 A5 30
        asl  a                               ; E325 0A
        asl  a                               ; E326 0A
        asl  a                               ; E327 0A
        asl  a                               ; E328 0A
        asl  a                               ; E329 0A
        sta  kt                              ; E32A 85 32
        sta  ka                              ; E32C 85 34
        cly                                  ; E32E C2
loc_E32F:
        lda  (ka),y                          ; E32F B1 34
        tax                                  ; E331 AA
        and  #$20                            ; E332 29 20
        bne  loc_E347                        ; E334 D0 11
        lda  (kt),y                          ; E336 B1 32
        sta  a:VDC_LO                        ; E338 8D 02 00
        lda  bat_hi,x                        ; E33B BD 00 F2
        sta  a:VDC_HI                        ; E33E 8D 03 00
loc_E341:
        iny                                  ; E341 C8
        cpy  #32                             ; E342 C0 20
        bne  loc_E32F                        ; E344 D0 E9
        rts                                  ; E346 60
loc_E347:
        lda  (kt),y                          ; E347 B1 32                mirrored cell: has its own picture at tile $300
        sax                                  ; E349 22
        bit  #$40                            ; E34A 89 40
        bne  loc_E355                        ; E34C D0 07
        lda  flip_tab,x                      ; E34E BD 00 F3
        beq  loc_E36C                        ; E351 F0 19
        bra  loc_E35A                        ; E353 80 05
loc_E355:
        lda  flip_tab+256,x                  ; E355 BD 00 F4
        beq  loc_E36C                        ; E358 F0 12
loc_E35A:
        sta  a:VDC_LO                        ; E35A 8D 02 00
        lda  (ka),y                          ; E35D B1 34
        tax                                  ; E35F AA
        lda  bat_hi,x                        ; E360 BD 00 F2
        and  #$F0                            ; E363 29 F0
        ora  #3                              ; E365 09 03
        sta  a:VDC_HI                        ; E367 8D 03 00
        bra  loc_E341                        ; E36A 80 D5
loc_E36C:
        stx  a:VDC_LO                        ; E36C 8E 02 00
        lda  (ka),y                          ; E36F B1 34
        tax                                  ; E371 AA
        lda  bat_hi,x                        ; E372 BD 00 F2
        sta  a:VDC_HI                        ; E375 8D 03 00
        bra  loc_E341                        ; E378 80 C7
; ---- sprite list -> sprite table; the VDC fetches it at the next vertical blank
put_sprites:
        lda  #$05                            ; E37A A9 05
        sta  vdc_sel                         ; E37C 85 1E
        sta  a:VDC_REG                       ; E37E 8D 00 00
        st1  #$CC                            ; E381 13 CC
        st2  #$00                            ; E383 23 00                address step 1
        lda  #$00                            ; E385 A9 00
        sta  vdc_sel                         ; E387 85 1E
        sta  a:VDC_REG                       ; E389 8D 00 00
        st1  #<VR_SATB                       ; E38C 13 00
        st2  #>VR_SATB                       ; E38E 23 04
        lda  #$02                            ; E390 A9 02
        sta  vdc_sel                         ; E392 85 1E
        sta  a:VDC_REG                       ; E394 8D 00 00
        clx                                  ; E397 82
loc_E398:
        lda  sprite_buffer+1,x               ; E398 BD A1 30
        bne  loc_E3B7                        ; E39B D0 1A
        sta  a:VDC_LO                        ; E39D 8D 02 00
        sta  a:VDC_HI                        ; E3A0 8D 03 00
        sta  a:VDC_LO                        ; E3A3 8D 02 00
        sta  a:VDC_HI                        ; E3A6 8D 03 00
        sta  a:VDC_LO                        ; E3A9 8D 02 00
        sta  a:VDC_HI                        ; E3AC 8D 03 00
        sta  a:VDC_LO                        ; E3AF 8D 02 00
        sta  a:VDC_HI                        ; E3B2 8D 03 00
        bra  loc_E406                        ; E3B5 80 4F
loc_E3B7:
        lda  sprite_buffer+2,x               ; E3B7 BD A2 30             vertical position + 64
        clc                                  ; E3BA 18
        adc  #64                             ; E3BB 69 40
        sta  a:VDC_LO                        ; E3BD 8D 02 00
        cla                                  ; E3C0 62
        rol  a                               ; E3C1 2A
        sta  a:VDC_HI                        ; E3C2 8D 03 00
        lda  sprite_buffer+1,x               ; E3C5 BD A1 30             horizontal position - 17 + 32
        clc                                  ; E3C8 18
        adc  #15                             ; E3C9 69 0F
        sta  a:VDC_LO                        ; E3CB 8D 02 00
        cla                                  ; E3CE 62
        rol  a                               ; E3CF 2A
        sta  a:VDC_HI                        ; E3D0 8D 03 00
        lda  sprite_buffer,x                 ; E3D3 BD A0 30
        and  #$0F                            ; E3D6 29 0F
        cmp  #5                              ; E3D8 C9 05
        beq  loc_E41A                        ; E3DA F0 3E
        cmp  #6                              ; E3DC C9 06
        beq  loc_E42B                        ; E3DE F0 4B
loc_E3E0:
        lda  sprite_buffer+3,x               ; E3E0 BD A3 30             pattern
        asl  a                               ; E3E3 0A
        sta  a:VDC_LO                        ; E3E4 8D 02 00
        cla                                  ; E3E7 62
        rol  a                               ; E3E8 2A
        ora  #>(VR_SPR >> 5)                 ; E3E9 09 02
        sta  a:VDC_HI                        ; E3EB 8D 03 00
loc_E3EE:
        lda  sprite_buffer,x                 ; E3EE BD A0 30
        tay                                  ; E3F1 A8
        and  #$0F                            ; E3F2 29 0F
        ora  #$80                            ; E3F4 09 80
        sta  a:VDC_LO                        ; E3F6 8D 02 00
        tya                                  ; E3F9 98
        eor  #$40                            ; E3FA 49 40                bit 6 clear = turned upside down, bit 7 = mirrored
        and  #$C0                            ; E3FC 29 C0
        asl  a                               ; E3FE 0A                   mirrored -> carry, upside down -> bit 7
        bcc  loc_E403                        ; E3FF 90 02
        ora  #$08                            ; E401 09 08
loc_E403:
        sta  a:VDC_HI                        ; E403 8D 03 00
loc_E406:
        inx                                  ; E406 E8
        inx                                  ; E407 E8
        inx                                  ; E408 E8
        inx                                  ; E409 E8
        cpx  #96                             ; E40A E0 60
        bne  loc_E398                        ; E40C D0 8A
        lda  #$13                            ; E40E A9 13                (re)starts the transfer
        sta  vdc_sel                         ; E410 85 1E
        sta  a:VDC_REG                       ; E412 8D 00 00
        st1  #<VR_SATB                       ; E415 13 00
        st2  #>VR_SATB                       ; E417 23 04
        rts                                  ; E419 60
loc_E41A:
        lda  sprite_buffer+3,x               ; E41A BD A3 30             colours 5 and 6 make some pens transparent
        ldy  #<(VR_VARI >> 5)                ; E41D A0 40
        cmp  #$20                            ; E41F C9 20
        beq  loc_E434                        ; E421 F0 11
        ldy  #<(VR_VARI >> 5)+2              ; E423 A0 42
        cmp  #$23                            ; E425 C9 23
        beq  loc_E434                        ; E427 F0 0B
        bra  loc_E3E0                        ; E429 80 B5
loc_E42B:
        lda  sprite_buffer+3,x               ; E42B BD A3 30
        ldy  #<(VR_VARI >> 5)+4              ; E42E A0 44
        cmp  #$23                            ; E430 C9 23
        bne  loc_E3E0                        ; E432 D0 AC
loc_E434:
        tya                                  ; E434 98
        sta  a:VDC_LO                        ; E435 8D 02 00
        lda  #>(VR_VARI >> 5)                ; E438 A9 00
        sta  a:VDC_HI                        ; E43A 8D 03 00
        bra  loc_E3EE                        ; E43D 80 AF
; ---- joypad -> arcade ports. II = kick, I = jump, RUN = start / pause, SELECT = two player start
read_pad:
        lda  pad_now                         ; E43F A5 29
        sta  pad_old                         ; E441 85 2A
        lda  #1                              ; E443 A9 01
        sta  a:PAD                           ; E445 8D 00 10
        lda  #3                              ; E448 A9 03
        sta  a:PAD                           ; E44A 8D 00 10
        jsr  padwait                         ; E44D 20 F1 E4
        lda  #1                              ; E450 A9 01
        sta  a:PAD                           ; E452 8D 00 10
        jsr  padwait                         ; E455 20 F1 E4
        lda  a:PAD                           ; E458 AD 00 10
        asl  a                               ; E45B 0A
        asl  a                               ; E45C 0A
        asl  a                               ; E45D 0A
        asl  a                               ; E45E 0A
        sta  pad_now                         ; E45F 85 29
        stz  a:PAD                           ; E461 9C 00 10
        jsr  padwait                         ; E464 20 F1 E4
        lda  a:PAD                           ; E467 AD 00 10
        and  #$0F                            ; E46A 29 0F
        ora  pad_now                         ; E46C 05 29
        eor  #$FF                            ; E46E 49 FF
        sta  pad_now                         ; E470 85 29
        lda  pad_old                         ; E472 A5 2A
        eor  #$FF                            ; E474 49 FF
        and  pad_now                         ; E476 25 29
        sta  pad_new                         ; E478 85 2B
        lda  pad_now                         ; E47A A5 29                RUN + SELECT: reset
        and  #$0F                            ; E47C 29 0F
        cmp  #$0C                            ; E47E C9 0C
        bne  loc_E486                        ; E480 D0 04
        sei                                  ; E482 78
        jmp  reset                           ; E483 4C 00 E0
loc_E486:
        cla                                  ; E486 62                   arcade: left right up down kick jump
        bbr7 pad_now,loc_E48C                ; E487 7F 29 02
        ora  #$01                            ; E48A 09 01
loc_E48C:
        bbr5 pad_now,loc_E491                ; E48C 5F 29 02
        ora  #$02                            ; E48F 09 02
loc_E491:
        bbr4 pad_now,loc_E496                ; E491 4F 29 02
        ora  #$04                            ; E494 09 04
loc_E496:
        bbr6 pad_now,loc_E49B                ; E496 6F 29 02
        ora  #$08                            ; E499 09 08
loc_E49B:
        bbr1 pad_now,loc_E4A0                ; E49B 1F 29 02
        ora  #$10                            ; E49E 09 10
loc_E4A0:
        bbr0 pad_now,loc_E4A5                ; E4A0 0F 29 02
        ora  #$20                            ; E4A3 09 20
loc_E4A5:
        eor  #$FF                            ; E4A5 49 FF
        sta  pad_p1                          ; E4A7 85 2C
        sta  pad_p2                          ; E4A9 85 2D
        lda  #$FF                            ; E4AB A9 FF
        sta  pad_system                      ; E4AD 85 2E
        lda  main_state                      ; E4AF AD 02 2A
        cmp  #2                              ; E4B2 C9 02
        beq  loc_E4D7                        ; E4B4 F0 21
        cmp  #1                              ; E4B6 C9 01
        bne  loc_E4CC                        ; E4B8 D0 12
        lda  pad_new                         ; E4BA A5 2B
        bbs3 pad_new,loc_E4CD                ; E4BC BF 2B 0E
        bit  #$04                            ; E4BF 89 04
        beq  loc_E4CC                        ; E4C1 F0 09
        lda  #2                              ; E4C3 A9 02                no coins at home: starting brings its own credits
        sta  credits                         ; E4C5 8D 21 2A
        lda  #$EF                            ; E4C8 A9 EF
        sta  pad_system                      ; E4CA 85 2E
loc_E4CC:
        rts                                  ; E4CC 60
loc_E4CD:
        lda  #1                              ; E4CD A9 01
        sta  credits                         ; E4CF 8D 21 2A
        lda  #$F7                            ; E4D2 A9 F7
        sta  pad_system                      ; E4D4 85 2E
        rts                                  ; E4D6 60
loc_E4D7:
        bbr3 pad_new,loc_E4CC                ; E4D7 3F 2B F2
        lda  sub_state                       ; E4DA AD 08 2A
        cmp  #4                              ; E4DD C9 04
        beq  loc_E4E6                        ; E4DF F0 05
        lda  #$F7                            ; E4E1 A9 F7                other screens (name entry) keep the start button
        sta  pad_system                      ; E4E3 85 2E
        rts                                  ; E4E5 60
loc_E4E6:
        lda  paused                          ; E4E6 A5 2F
        eor  #1                              ; E4E8 49 01
        sta  paused                          ; E4EA 85 2F
        beq  loc_E4CC                        ; E4EC F0 DE
        jmp  psg_quiet                       ; E4EE 4C 37 E9
padwait:
        nop                                  ; E4F1 EA
        nop                                  ; E4F2 EA
        nop                                  ; E4F3 EA
        nop                                  ; E4F4 EA
        rts                                  ; E4F5 60
; ---------------------------------------------------------------- stores into the tile map ($3800-$3FFF)
; Address = pointer register + BIAS form with Y; vput4/5/6 reach $400/$500/$600 lower. A and CPU X survive.
vputX:
        phx                                  ; E4F6 DA
        pha                                  ; E4F7 48
        tya                                  ; E4F8 98
        clc                                  ; E4F9 18
        adc  rRX                             ; E4FA 65 01
        sta  rV                              ; E4FC 85 0D
        lda  rRX+1                           ; E4FE A5 02
        adc  #$00                            ; E500 69 00
        sta  rV+1                            ; E502 85 0E
        jmp  loc_E599                        ; E504 4C 99 E5
vputY:
        phx                                  ; E507 DA
        pha                                  ; E508 48
        tya                                  ; E509 98
        clc                                  ; E50A 18
        adc  rRY                             ; E50B 65 03
        sta  rV                              ; E50D 85 0D
        lda  rRY+1                           ; E50F A5 04
        adc  #$00                            ; E511 69 00
        sta  rV+1                            ; E513 85 0E
        jmp  loc_E599                        ; E515 4C 99 E5
vputU:
        phx                                  ; E518 DA
        pha                                  ; E519 48
        tya                                  ; E51A 98
        clc                                  ; E51B 18
        adc  rRU                             ; E51C 65 05
        sta  rV                              ; E51E 85 0D
        lda  rRU+1                           ; E520 A5 06
        adc  #$00                            ; E522 69 00
        sta  rV+1                            ; E524 85 0E
        jmp  loc_E599                        ; E526 4C 99 E5
vput4X:
        phx                                  ; E529 DA
        pha                                  ; E52A 48
        tya                                  ; E52B 98
        clc                                  ; E52C 18
        adc  rRX                             ; E52D 65 01
        sta  rV                              ; E52F 85 0D
        lda  rRX+1                           ; E531 A5 02
        adc  #$FC                            ; E533 69 FC
        sta  rV+1                            ; E535 85 0E
        jmp  loc_E599                        ; E537 4C 99 E5
vput4Y:
        phx                                  ; E53A DA
        pha                                  ; E53B 48
        tya                                  ; E53C 98
        clc                                  ; E53D 18
        adc  rRY                             ; E53E 65 03
        sta  rV                              ; E540 85 0D
        lda  rRY+1                           ; E542 A5 04
        adc  #$FC                            ; E544 69 FC
        sta  rV+1                            ; E546 85 0E
        jmp  loc_E599                        ; E548 4C 99 E5
vput4U:
        phx                                  ; E54B DA
        pha                                  ; E54C 48
        tya                                  ; E54D 98
        clc                                  ; E54E 18
        adc  rRU                             ; E54F 65 05
        sta  rV                              ; E551 85 0D
        lda  rRU+1                           ; E553 A5 06
        adc  #$FC                            ; E555 69 FC
        sta  rV+1                            ; E557 85 0E
        jmp  loc_E599                        ; E559 4C 99 E5
vput5X:
        phx                                  ; E55C DA
        pha                                  ; E55D 48
        tya                                  ; E55E 98
        clc                                  ; E55F 18
        adc  rRX                             ; E560 65 01
        sta  rV                              ; E562 85 0D
        lda  rRX+1                           ; E564 A5 02
        adc  #$FB                            ; E566 69 FB
        sta  rV+1                            ; E568 85 0E
        jmp  loc_E599                        ; E56A 4C 99 E5
vput5U:
        phx                                  ; E56D DA
        pha                                  ; E56E 48
        tya                                  ; E56F 98
        clc                                  ; E570 18
        adc  rRU                             ; E571 65 05
        sta  rV                              ; E573 85 0D
        lda  rRU+1                           ; E575 A5 06
        adc  #$FB                            ; E577 69 FB
        sta  rV+1                            ; E579 85 0E
        jmp  loc_E599                        ; E57B 4C 99 E5
vput6X:
        phx                                  ; E57E DA
        pha                                  ; E57F 48
        tya                                  ; E580 98
        clc                                  ; E581 18
        adc  rRX                             ; E582 65 01
        sta  rV                              ; E584 85 0D
        lda  rRX+1                           ; E586 A5 02
        adc  #$FA                            ; E588 69 FA
        sta  rV+1                            ; E58A 85 0E
        jmp  loc_E599                        ; E58C 4C 99 E5
vputP:
        phx                                  ; E58F DA
        pha                                  ; E590 48
        lda  rP                              ; E591 A5 07
        sta  rV                              ; E593 85 0D
        lda  rP+1                            ; E595 A5 08
        sta  rV+1                            ; E597 85 0E
loc_E599:
        pla                                  ; E599 68
        cmp  (rV)                            ; E59A D2 0D                nothing to do if the cell already holds the value
        beq  vput_same                       ; E59C F0 1D
        sta  (rV)                            ; E59E 92 0D
        pha                                  ; E5A0 48
        lda  rV+1                            ; E5A1 A5 0E                column = address bits 5..9
        and  #3                              ; E5A3 29 03
        asl  a                               ; E5A5 0A
        asl  a                               ; E5A6 0A
        asl  a                               ; E5A7 0A
        sta  rW                              ; E5A8 85 0F
        lda  rV                              ; E5AA A5 0D
        rol  a                               ; E5AC 2A
        rol  a                               ; E5AD 2A
        rol  a                               ; E5AE 2A
        rol  a                               ; E5AF 2A
        and  #7                              ; E5B0 29 07
        ora  rW                              ; E5B2 05 0F
        tax                                  ; E5B4 AA
        lda  #1                              ; E5B5 A9 01
        sta  dirty,x                         ; E5B7 9D 00 22
        pla                                  ; E5BA 68
vput_same:
        plx                                  ; E5BB FA
        rts                                  ; E5BC 60
vputYX:
        pha                                  ; E5BD 48                   STY ,X
        clc                                  ; E5BE 18
        lda  rRY                             ; E5BF A5 03
        adc  #BIAS                           ; E5C1 69 50
        pha                                  ; E5C3 48
        lda  rRY+1                           ; E5C4 A5 04
        adc  #0                              ; E5C6 69 00
        ldy  #BIAS                           ; E5C8 A0 50
        jsr  vputX                           ; E5CA 20 F6 E4
        pla                                  ; E5CD 68
        iny                                  ; E5CE C8
        jsr  vputX                           ; E5CF 20 F6 E4
        pla                                  ; E5D2 68
        rts                                  ; E5D3 60
; ---------------------------------------------------------------- hand written versions of game routines
mul8:
        phx                                  ; E5D4 DA                   A * rB -> A (high), rB (low)
        sta  rT                              ; E5D5 85 09
        cla                                  ; E5D7 62
        ldx  #8                              ; E5D8 A2 08
        lsr  rB                              ; E5DA 46 00
loc_E5DC:
        bcc  loc_E5E1                        ; E5DC 90 03
        clc                                  ; E5DE 18
        adc  rT                              ; E5DF 65 09
loc_E5E1:
        ror  a                               ; E5E1 6A
        ror  rB                              ; E5E2 66 00
        dex                                  ; E5E4 CA
        bne  loc_E5DC                        ; E5E5 D0 F5
        plx                                  ; E5E7 FA
        rts                                  ; E5E8 60
; ---- main loop: the entry's first byte is there, so its argument is too; read it again
task_arg_again:
        ldy  #BIAS+1                         ; E5E9 A0 51
        tax                                  ; E5EB AA
        lda  (rRX),y                         ; E5EC B1 01
        sta  rB                              ; E5EE 85 00
        txa                                  ; E5F0 8A
        rts                                  ; E5F1 60
; ---- null script pointers: an endless empty record instead of address 0
anim_null1:
        ldx  #<(null1-BIAS)                  ; E5F2 A2 BF
        ldy  #>(null1-BIAS)                  ; E5F4 A0 E5
        bra  null_go                         ; E5F6 80 0A
anim_null2:
        ldx  #<(null2-BIAS)                  ; E5F8 A2 C4
        ldy  #>(null2-BIAS)                  ; E5FA A0 E5
        bra  null_go                         ; E5FC 80 04
anim_null4:
        ldx  #<(null4-BIAS)                  ; E5FE A2 CA
        ldy  #>(null4-BIAS)                  ; E600 A0 E5
null_go:
        lda  rRY+1                           ; E602 A5 04                pointer - BIAS: high byte $FF or 0 = address below $0150
        beq  loc_E60A                        ; E604 F0 04
        cmp  #$FF                            ; E606 C9 FF
        bne  loc_E60E                        ; E608 D0 04
loc_E60A:
        stx  rRY                             ; E60A 86 03
        sty  rRY+1                           ; E60C 84 04
loc_E60E:
        rts                                  ; E60E 60
null1:
        .byte 0,0,$80                        ; E60F
        .dbyt null1                          ; E612
null2:
        .byte 0,0,0,$80                      ; E614
        .dbyt null2                          ; E618
null4:
        .byte 0,0,0,0,0,$80                  ; E61A
        .dbyt null4                          ; E620
pitch_null:
        lda  sRU+1                           ; E622 A5 17
        beq  loc_E62A                        ; E624 F0 04
        cmp  #$FF                            ; E626 C9 FF
        bne  loc_E632                        ; E628 D0 08
loc_E62A:
        ldx  #<(zero_byte-BIAS)              ; E62A A2 E3
        stx  sRU                             ; E62C 86 16
        ldx  #>(zero_byte-BIAS)              ; E62E A2 E5
        stx  sRU+1                           ; E630 86 17
loc_E632:
        rts                                  ; E632 60
zero_byte:
        .res 64, 0                           ; E633

; ---- Unflipped screen, then apply the flip-screen DIP
update_flip_screen:
        lda  ctrl_shadow                     ; E673 AD 1A 2A
        and  #$FE                            ; E676 29 FE
        sta  ctrl_shadow                     ; E678 8D 1A 2A
        rts                                  ; E67B 60

; ---- B = control value: toggle flip bit if DSW3 bit 0, write IO_CTRL
apply_flip_dip:
        lda  rB                              ; E67C A5 00
        sta  ctrl_shadow                     ; E67E 8D 1A 2A
        rts                                  ; E681 60

; ---- get_sprite_flip: sprite_flip = cocktail_flag AND cur_player, inverted if DSW3 bit0
get_sprite_flip:
        stz  sprite_flip                     ; E682 9C FA 2A
        rts                                  ; E685 60

; ---- Exchange $2A78-$2AB7 with $2BC0-$2BFF through the stack
swap_player_data:
        ldx  #$3F                            ; E686 A2 3F
loc_E688:
        lda  lives,x                         ; E688 BD 78 2A
        ldy  other_player_data,x             ; E68B BC C0 2B
        sta  other_player_data,x             ; E68E 9D C0 2B
        tya                                  ; E691 98
        sta  lives,x                         ; E692 9D 78 2A
        dex                                  ; E695 CA
        bpl  loc_E688                        ; E696 10 F0
        rts                                  ; E698 60
; ---- $7168: A:rB -> digits[6]

; ---- D = binary value. Returns with 6 decimal digit bytes left on the stack (caller pops them)
bin16_to_digits:
        sta  rT+1                            ; E699 85 0A
        ldx  rB                              ; E69B A6 00
        stx  rT                              ; E69D 86 09
        stz  digits                          ; E69F 9C 20 22
        ldx  #0                              ; E6A2 A2 00
loc_E6A4:
        ldy  #0                              ; E6A4 A0 00
loc_E6A6:
        sec                                  ; E6A6 38
        lda  rT                              ; E6A7 A5 09
        sbc  pow10lo,x                       ; E6A9 FD C8 E6
        sta  rP                              ; E6AC 85 07
        lda  rT+1                            ; E6AE A5 0A
        sbc  pow10hi,x                       ; E6B0 FD CD E6
        bcc  loc_E6BE                        ; E6B3 90 09
        sta  rT+1                            ; E6B5 85 0A
        lda  rP                              ; E6B7 A5 07
        sta  rT                              ; E6B9 85 09
        iny                                  ; E6BB C8
        bra  loc_E6A6                        ; E6BC 80 E8
loc_E6BE:
        tya                                  ; E6BE 98
        sta  digits+1,x                      ; E6BF 9D 21 22
        inx                                  ; E6C2 E8
        cpx  #5                              ; E6C3 E0 05
        bne  loc_E6A4                        ; E6C5 D0 DD
        rts                                  ; E6C7 60
pow10lo:
        .byte <10000, <1000, <100, <10, <1   ; E6C8
pow10hi:
        .byte >10000, >1000, >100, >10, >1   ; E6CD
; ---- one cell to the right on the screen = arcade address - $20
x_right:
        pha                                  ; E6D2 48
        sec                                  ; E6D3 38
        lda  rRX                             ; E6D4 A5 01
        sbc  #$20                            ; E6D6 E9 20
        sta  rRX                             ; E6D8 85 01
        bcs  loc_E6DE                        ; E6DA B0 02
        dec  rRX+1                           ; E6DC C6 02
loc_E6DE:
        pla                                  ; E6DE 68
        rts                                  ; E6DF 60

; ---- D = value, X = video: up to 6 digits with digit_attr, leading zeros suppressed
draw_number:
        jsr  bin16_to_digits                 ; E6E0 20 99 E6
        clx                                  ; E6E3 82                   first digit that is not a leading zero
loc_E6E4:
        lda  digits,x                        ; E6E4 BD 20 22
        bne  loc_E6EE                        ; E6E7 D0 05
        inx                                  ; E6E9 E8
        cpx  #5                              ; E6EA E0 05
        bne  loc_E6E4                        ; E6EC D0 F6
loc_E6EE:
        stx  rJ                              ; E6EE 86 0B
        ldx  #6                              ; E6F0 A2 06
loc_E6F2:
        lda  digit_attr                      ; E6F2 AD 61 2A
        ldy  #BIAS                           ; E6F5 A0 50
        jsr  vput4X                          ; E6F7 20 29 E5
        ldy  rJ                              ; E6FA A4 0B
        lda  #$10                            ; E6FC A9 10
        cpy  #6                              ; E6FE C0 06
        bcs  loc_E705                        ; E700 B0 03
        lda  digits,y                        ; E702 B9 20 22
loc_E705:
        inc  rJ                              ; E705 E6 0B
        ldy  #BIAS                           ; E707 A0 50
        jsr  vputX                           ; E709 20 F6 E4
        jsr  x_right                         ; E70C 20 D2 E6
        dex                                  ; E70F CA
        bne  loc_E6F2                        ; E710 D0 E0
        rts                                  ; E712 60

; ---- Print (stage byte at U) + 1 as up to 4 digits coloured with B; returns U advanced by 1
draw_ranking_step:
        lda  rB                              ; E713 A5 00
        pha                                  ; E715 48
        ldy  #BIAS                           ; E716 A0 50
        lda  (rRU),y                         ; E718 B1 05
        inc  a                               ; E71A 1A
        sta  rB                              ; E71B 85 00
        cla                                  ; E71D 62
        ldx  rB                              ; E71E A6 00
        bne  loc_E723                        ; E720 D0 01
        inc  a                               ; E722 1A
loc_E723:
        jsr  bin16_to_digits                 ; E723 20 99 E6
        pla                                  ; E726 68
        sta  rB                              ; E727 85 00
        ldx  #2                              ; E729 A2 02
        stz  rJ                              ; E72B 64 0B                set after the first digit that counts
loc_E72D:
        ldy  #BIAS                           ; E72D A0 50
        lda  digits,x                        ; E72F BD 20 22
        bne  loc_E73F                        ; E732 D0 0B
        bit  rJ                              ; E734 24 0B
        bvs  loc_E73F                        ; E736 70 07
        lda  #$10                            ; E738 A9 10
        jsr  vputX                           ; E73A 20 F6 E4
        bra  loc_E74B                        ; E73D 80 0C
loc_E73F:
        jsr  vputX                           ; E73F 20 F6 E4
        lda  #$40                            ; E742 A9 40
        sta  rJ                              ; E744 85 0B
        lda  rB                              ; E746 A5 00
        jsr  vput4X                          ; E748 20 29 E5
loc_E74B:
        jsr  x_right                         ; E74B 20 D2 E6
        inx                                  ; E74E E8
        cpx  #6                              ; E74F E0 06
        bne  loc_E72D                        ; E751 D0 DA
        inc  rRU                             ; E753 E6 05
        bne  loc_E759                        ; E755 D0 02
        inc  rRU+1                           ; E757 E6 06
loc_E759:
        rts                                  ; E759 60
; ---- draw one map column. col_no = map column 0..41, rRX = video address (true address, no BIAS)
draw_col:
        sta  rT                              ; E75A 85 09                column number
        lda  stage_x2                        ; E75C AD B9 2A             attribute
        lsr  a                               ; E75F 4A
        tax                                  ; E760 AA
        lda  stage_tile_attr_tbl,x           ; E761 BD AF CE
        sta  rP                              ; E764 85 07
        tma  #$40                            ; E766 43 40
        pha                                  ; E768 48
        lda  #<MAPBANK                       ; E769 A9 0F
        tam  #$40                            ; E76B 53 40
        jsr  draw_col1                       ; E76D 20 74 E7
        pla                                  ; E770 68
        tam  #$40                            ; E771 53 40
        rts                                  ; E773 60
draw_col1:
        ldx  stage_x2                        ; E774 AE B9 2A
        lda  stage_map_end_tbl+3,x           ; E777 BD 03 C0
        sta  rRU                             ; E77A 85 05
        lda  stage_map_end_tbl+2,x           ; E77C BD 02 C0
        sta  rRU+1                           ; E77F 85 06
        lda  #42                             ; E781 A9 2A                rRU = end - 27 * (42 - column)
        sec                                  ; E783 38
        sbc  rT                              ; E784 E5 09
        ldx  #27                             ; E786 A2 1B
        stx  rB                              ; E788 86 00
        jsr  mul8x                           ; E78A 20 0C E8
        sta  rP+1                            ; E78D 85 08
        sec                                  ; E78F 38
        lda  rRU                             ; E790 A5 05
        sbc  rB                              ; E792 E5 00
        sta  rRU                             ; E794 85 05
        lda  rRU+1                           ; E796 A5 06
        sbc  rP+1                            ; E798 E5 08
        sta  rRU+1                           ; E79A 85 06
        sec                                  ; E79C 38                   colour cells
        lda  rRX                             ; E79D A5 01
        sta  rRY                             ; E79F 85 03
        lda  rRX+1                           ; E7A1 A5 02
        sbc  #4                              ; E7A3 E9 04
        sta  rRY+1                           ; E7A5 85 04
        clx                                  ; E7A7 82
        ldy  #26                             ; E7A8 A0 1A
loc_E7AA:
        lda  (rRU),y                         ; E7AA B1 05
        sta  (rRX)                           ; E7AC 92 01
        inc  rRX                             ; E7AE E6 01                a column never crosses a page
        lda  rP                              ; E7B0 A5 07
        sxy                                  ; E7B2 02
        sta  (rRY),y                         ; E7B3 91 03
        sxy                                  ; E7B5 02
        inx                                  ; E7B6 E8
        dey                                  ; E7B7 88
        bpl  loc_E7AA                        ; E7B8 10 F0
        ldx  stage_x2                        ; E7BA AE B9 2A             mirrored cells
        lda  stage_overlay_tbl+1,x           ; E7BD BD 33 D6
        sta  rRU                             ; E7C0 85 05
        lda  stage_overlay_tbl,x             ; E7C2 BD 32 D6
        sta  rRU+1                           ; E7C5 85 06
        lda  rT                              ; E7C7 A5 09
        asl  a                               ; E7C9 0A
        tay                                  ; E7CA A8
        iny                                  ; E7CB C8
        lda  (rRU),y                         ; E7CC B1 05
        sta  rJ                              ; E7CE 85 0B
        dey                                  ; E7D0 88
        lda  (rRU),y                         ; E7D1 B1 05
        sta  rJ+1                            ; E7D3 85 0C
        lda  rP                              ; E7D5 A5 07
        eor  #$20                            ; E7D7 49 20
        sta  rP                              ; E7D9 85 07
        cly                                  ; E7DB C2
loc_E7DC:
        lda  (rJ),y                          ; E7DC B1 0B
        cmp  #$FF                            ; E7DE C9 FF
        beq  loc_E7F2                        ; E7E0 F0 10
        iny                                  ; E7E2 C8
        sta  rB                              ; E7E3 85 00
        and  #$7F                            ; E7E5 29 7F
        phy                                  ; E7E7 5A
        tay                                  ; E7E8 A8
        lda  rP                              ; E7E9 A5 07
        sta  (rRY),y                         ; E7EB 91 03
        ply                                  ; E7ED 7A
        lda  rB                              ; E7EE A5 00
        bpl  loc_E7DC                        ; E7F0 10 EA
loc_E7F2:
        lda  rRY+1                           ; E7F2 A5 04
        and  #3                              ; E7F4 29 03
        asl  a                               ; E7F6 0A
        asl  a                               ; E7F7 0A
        asl  a                               ; E7F8 0A
        sta  rW                              ; E7F9 85 0F
        lda  rRY                             ; E7FB A5 03
        rol  a                               ; E7FD 2A
        rol  a                               ; E7FE 2A
        rol  a                               ; E7FF 2A
        rol  a                               ; E800 2A
        and  #7                              ; E801 29 07
        ora  rW                              ; E803 05 0F
        tax                                  ; E805 AA
        lda  #1                              ; E806 A9 01
        sta  dirty,x                         ; E808 9D 00 22
        rts                                  ; E80B 60
mul8x:
        sta  rJ                              ; E80C 85 0B                like mul8, without rT
        cla                                  ; E80E 62
        ldx  #8                              ; E80F A2 08
        lsr  rB                              ; E811 46 00
loc_E813:
        bcc  loc_E818                        ; E813 90 03
        clc                                  ; E815 18
        adc  rJ                              ; E816 65 0B
loc_E818:
        ror  a                               ; E818 6A
        ror  rB                              ; E819 66 00
        dex                                  ; E81B CA
        bne  loc_E813                        ; E81C D0 F5
        rts                                  ; E81E 60

; ---- Redraw the tile column at the screen edge; side chosen by the player facing byte $310D (0 = right, 2 = left)
redraw_edge_column:
        lda  pl_facing                       ; E81F AD 0D 31
        beq  loc_E829                        ; E822 F0 05
        cmp  #2                              ; E824 C9 02
        beq  loc_E846                        ; E826 F0 1E
        rts                                  ; E828 60
loc_E829:
        lda  camera_x_lo                     ; E829 AD D1 2A
        lsr  a                               ; E82C 4A
        lsr  a                               ; E82D 4A
        and  #$FE                            ; E82E 29 FE
        tay                                  ; E830 A8
        lda  scroll_row_vram_tbl,y           ; E831 B9 C4 CB
        sta  rRX+1                           ; E834 85 02
        lda  scroll_row_vram_tbl+1,y         ; E836 B9 C5 CB
        sta  rRX                             ; E839 85 01
        lda  camera_x_lo                     ; E83B AD D1 2A             (view + $E8) / 8
        clc                                  ; E83E 18
        adc  #$E8                            ; E83F 69 E8
        ror  a                               ; E841 6A
        lsr  a                               ; E842 4A
        lsr  a                               ; E843 4A
        bra  loc_E863                        ; E844 80 1D
loc_E846:
        lda  camera_x_lo                     ; E846 AD D1 2A
        lsr  a                               ; E849 4A
        lsr  a                               ; E84A 4A
        and  #$FE                            ; E84B 29 FE
        tay                                  ; E84D A8
        lda  scroll_row_vram_next,y          ; E84E B9 C6 CB
        sta  rRX+1                           ; E851 85 02
        lda  scroll_row_vram_next+1,y        ; E853 B9 C7 CB
        sta  rRX                             ; E856 85 01
        lda  camera_x_lo                     ; E858 AD D1 2A
        lsr  a                               ; E85B 4A
        lsr  a                               ; E85C 4A
        lsr  a                               ; E85D 4A
        sec                                  ; E85E 38
        sbc  #2                              ; E85F E9 02
        bcc  loc_E86A                        ; E861 90 07
loc_E863:
        cmp  #42                             ; E863 C9 2A
        bcs  loc_E86A                        ; E865 B0 03
        jmp  draw_col                        ; E867 4C 5A E7
loc_E86A:
        rts                                  ; E86A 60

; ---- Task 8: draw the whole stage map, one column per IRQ
task_draw_stage:
        jsr  draw_hud_column                 ; E86B 20 1F B9
        lda  #35                             ; E86E A9 23
        sta  task_tmp_70                     ; E870 8D 70 2A
        lda  #<vram_3C25                     ; E873 A9 25
        sta  task_tmp_6D                     ; E875 8D 6D 2A
        lda  #>vram_3C25                     ; E878 A9 3C
        sta  task_tmp_6E                     ; E87A 8D 6E 2A
        lda  #31                             ; E87D A9 1F
        sta  task_tmp_6C                     ; E87F 8D 6C 2A
loc_E882:
        lda  task_tmp_6D                     ; E882 AD 6D 2A
        sta  rRX                             ; E885 85 01
        lda  task_tmp_6E                     ; E887 AD 6E 2A
        sta  rRX+1                           ; E88A 85 02
        lda  task_tmp_70                     ; E88C AD 70 2A
        jsr  draw_col                        ; E88F 20 5A E7
        dec  task_tmp_70                     ; E892 CE 70 2A
        clc                                  ; E895 18
        lda  task_tmp_6D                     ; E896 AD 6D 2A
        adc  #$20                            ; E899 69 20
        sta  task_tmp_6D                     ; E89B 8D 6D 2A
        bcc  loc_E8A3                        ; E89E 90 03
        inc  task_tmp_6E                     ; E8A0 EE 6E 2A
loc_E8A3:
        lda  ticks                           ; E8A3 A5 22
loc_E8A5:
        cmp  ticks                           ; E8A5 C5 22
        beq  loc_E8A5                        ; E8A7 F0 FC
        dec  task_tmp_6C                     ; E8A9 CE 6C 2A
        bne  loc_E882                        ; E8AC D0 D4
        stz  screen_busy                     ; E8AE 9C 6A 2A
        rts                                  ; E8B1 60
