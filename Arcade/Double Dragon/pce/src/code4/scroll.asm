; CODE4: translated from the arcade code E080 - E9CD

; Set up the scrolling at the start of a mission ($82FC). Mission 0: clear and draw everything; mission 3: new start position and
; redraw; missions 1 and 2: keep the picture, the view walks on from the mission before. In: mission. Changes A, B, X, Y, U.
stage_scroll_init:
        ; E080 LDX #stage_scroll_init_tbl
        ldx #<(stage_scroll_init_tbl)
        stx z:rX
        ldx #>(stage_scroll_init_tbl)
        stx z:rX+1
        ; E083 LDB <mission ; mission 0-3 as index
        ldx z:mission
        stx z:rB
        ; E085 LSLB
        asl z:rB
        ; E086 JSR [B,X] ; one routine per mission
        ldx z:rB
        jsr JT_E086
        ; E088 RTS
        rts

; mission 0: clear the background map and the scroll variables, then fall through
scroll_init_mission0:
        ; E091 JSR far_clear_bg_vram ; all tiles of the background map to 0
        jsr far_n_clear_bg_vram
        ; E094 JSR view_clear ; also makes 0 the known palette set, view region and camera
        jsr view_clear

; mission 3: the cave exit of mission 2 is not connected with the base on the map: jump to the start position, draw it, fall through
scroll_init_mission3:
        ; E097 JSR view_set_start
        jsr view_set_start
        ; E09A JSR view_draw_all ; 20 columns of 17 tiles, tile by tile
        jsr view_draw_all

; missions 1 and 2, and the common end: reset the scroll script in bank 0 (areas_init b0:4D9D)
scroll_init_common:
        ; E09D JSR far_areas_init
        jsr areas_init
        ; E0A0 RTS
        rts

; view position = start position of the mission, copied to cam_x / cam_y. In: mission. Called for missions 0 and 3 only.
view_set_start:
        ; E0A1 LDX #view_start_tbl ; two bytes per mission: high byte of X, high byte of Y
        ldx #<(view_start_tbl)
        stx z:rX
        ldx #>(view_start_tbl)
        stx z:rX+1
        ; E0A4 LDB <mission
        ldx z:mission
        stx z:rB
        ; E0A6 LSLB  ; two bytes per entry
        asl z:rB
        ; E0A7 LDD B,X
        ldy z:rB
        lda (rX),y
        tax
        iny
        lda (rX),y
        sta z:rB
        txa
        ; E0A9 STA view_x ; high bytes only, all start positions are screen corners
        sta a:view_x
        ; E0AC STB view_y ; the low byte of the word written here is cleared by $E0AF
        ldx z:rB
        stx a:view_y
        ; E0AF LDD #$0000 ; low bytes and fractions 0
        stz z:rB
        lda #$00
        ; E0B2 STD view_x_lo ; view_x_lo, view_x_frac
        sta a:view_x_lo
        ldx z:rB
        stx a:view_x_lo+1
        ; E0B5 STD view_y_lo ; view_y_lo, view_y_frac
        sta a:view_y_lo
        ldx z:rB
        stx a:view_y_lo+1
        ; E0B8 JSR cam_from_view ; the objects are placed after this
        jsr cam_from_view
        ; E0BB RTS
        rts

; Draw the whole view at view_x / view_y and set the scroll registers. The picture is $140 x $110 pixels: the screen plus a margin,
; so that tiles are complete before they become visible. Out: drawn_right, drawn_top.
view_draw_all:
        ; E0BC LDD view_y
        ldx a:view_y+1
        stx z:rB
        lda a:view_y
        ; E0BF STD view_next_y ; no vertical movement in this pass
        sta a:view_next_y
        ldx z:rB
        stx a:view_next_y+1
        ; E0C2 ADDD #$0110 ; 17 tile rows above the bottom edge
        tax
        clc
        lda z:rB
        adc #$10
        sta z:rB
        txa
        adc #$01
        ; E0C5 STD drawn_top ; end of the rows to draw, exclusive
        sta a:drawn_top
        ldx z:rB
        stx a:drawn_top+1
        ; E0C8 LDD view_x
        ldx a:view_x+1
        stx z:rB
        lda a:view_x
        ; E0CB PSHS B,A ; keep the real position
        ldx z:rB
        phx
        pha
        ; E0CD STD drawn_right ; start at the left edge ...
        sta a:drawn_right
        ldx z:rB
        stx a:drawn_right+1
        ; E0D0 ADDD #$0140 ; ... and pretend a move of $140 pixels: 20 new columns
        tax
        clc
        lda z:rB
        adc #$40
        sta z:rB
        txa
        adc #$01
        ; E0D3 STD view_next_x
        sta a:view_next_x
        ldx z:rB
        stx a:view_next_x+1
        ; E0D6 JSR draw_columns ; draws from drawn_right to drawn_right + (view_next_x - view_x)
        jsr draw_columns
        ; E0D9 LDD view_next_x ; right edge of what is drawn now, exclusive
        ldx a:view_next_x+1
        stx z:rB
        lda a:view_next_x
        ; E0DC STD drawn_right
        sta a:drawn_right
        ldx z:rB
        stx a:drawn_right+1
        ; E0DF PULS A,B
        pla
        plx
        stx z:rB
        ; E0E1 STD view_x ; back to the real position
        sta a:view_x
        ldx z:rB
        stx a:view_x+1
        ; E0E4 JSR scroll_regs_write ; at once, the main loop does not run yet
        jsr far_n_scroll_regs_write
        ; E0E7 RTS
        rts

; Clear the scroll variables $0A41-$0A6A and cam_x / cam_y (start of mission 0)
view_clear:
        ; E0E8 LDX #view_state
        ldx #<(view_state)
        stx z:rX
        ldx #>(view_state)
        stx z:rX+1
loc_E0EB:
        ; E0EB CLR ,X+
        cla
        sta (rX)
        inc z:rX
        bne L845_
        inc z:rX+1
L845_:
        ; E0ED CMPX #$0A6B ; one behind drawn_top_frac
        ldx z:rX+1
        cpx #$0A
        bne L846_
        ldx z:rX
        cpx #$6B
L846_:
        ; E0F0 BNE loc_E0EB
        bne loc_E0EB
        ; E0F2 JSR cam_from_view ; view 0 gives camera 0
        jsr cam_from_view
        ; E0F5 RTS
        rts

; Scrolling, once per pass of the main loop ($83AF, opening scenes $8513, exit walk $861B): collect the wish of the players, apply the
; restrictions in a fixed order, move, draw the tiles that come into view, update cam_x / cam_y and the background palette.
scroll_update:
        ; E107 LDA ending_flags ; set by the ending only
        lda a:ending_flags
        ; E10A ANDA #$C0 ; b7 scene over, b6 fade to black over
        and #$C0
        ; E10C CMPA #$C0
        cmp #$C0
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; E10E BEQ loc_E146 ; ending faded out: the staff roll moves the picture itself
        beq loc_E146
        ; E110 JSR players_screen_pos ; screen position of both players
        jsr players_screen_pos
        ; E113 JSR scroll_wish_x ; view_vx: what the players want
        jsr scroll_wish_x
        ; E116 JSR scroll_wish_y ; view_vy: what the players want
        jsr scroll_wish_y
        ; E119 JSR far_area_advance ; bank 0: next segment of the scroll script
        jsr area_advance
        ; E11C JSR far_scroll_mode_apply ; bank 0: segment may forbid or force horizontal movement
        jsr scroll_mode_apply
        ; E11F JSR scroll_mission2_auto_y
        jsr scroll_mission2_auto_y
        ; E122 JSR scroll_mission2_no_up
        jsr scroll_mission2_no_up
        ; E125 JSR scroll_mission3_down
        jsr scroll_mission3_down
        ; E128 JSR scroll_restrict ; distance of two players, boss of mission 1 gone
        jsr scroll_restrict
        ; E12B JSR view_move_x ; view_next_x inside the limits of the map screens
        jsr view_move_x
        ; E12E JSR view_move_y ; view_next_y inside the limits of the map screens
        jsr view_move_y
        ; E131 JSR far_scroll_limit ; bank 0: clamp the new X position to the segment
        jsr scroll_limit
        ; E134 JSR view_commit_x ; new columns, view_x = view_next_x
        jsr view_commit_x
        ; E137 JSR view_commit_y ; new rows, view_y = view_next_y
        jsr view_commit_y
        ; E13A JSR cam_from_view ; the objects use cam_x / cam_y from the next pass on
        jsr cam_from_view
        ; E13D JSR scroll_regs_request ; the NMI writes the registers together with the sprites of this pass
        jsr far_n_scroll_regs_request
        ; E140 JSR bg_palette_by_x ; other palette rows when a region of the map begins
        jsr bg_palette_by_x
        ; E143 JSR stage_pal_patch ; mission 2 section 4 only
        jsr stage_pal_patch
loc_E146:
        ; E146 RTS
        rts

; draw the new columns, then view_x = view_next_x
view_commit_x:
        ; E147 JSR draw_columns ; also stores view_x itself when a column was drawn
        jsr draw_columns
        ; E14A LDD view_next_x ; needed when the view stayed inside a tile
        ldx a:view_next_x+1
        stx z:rB
        lda a:view_next_x
        ; E14D STD view_x
        sta a:view_x
        ldx z:rB
        stx a:view_x+1
        ; E150 LDA view_next_x_frac ; the fraction is moved even inside one pixel
        lda a:view_next_x_frac
        ; E153 STA view_x_frac
        sta a:view_x_frac
        ; E156 RTS
        rts

; draw the new rows, then view_y = view_next_y
view_commit_y:
        ; E157 JSR draw_rows ; also stores view_y itself when a row was drawn
        jsr draw_rows
        ; E15A LDD view_next_y
        ldx a:view_next_y+1
        stx z:rB
        lda a:view_next_y
        ; E15D STD view_y
        sta a:view_y
        ldx z:rB
        stx a:view_y+1
        ; E160 LDA view_next_y_frac ; the fraction is moved even inside one pixel
        lda a:view_next_y_frac
        ; E163 STA view_y_frac
        sta a:view_y_frac
        ; E166 RTS
        rts

; Screen positions of both players for the scroll decision, also of a player who does not take part (his votes are skipped later)
players_screen_pos:
        ; E167 LDX #player1 ; X = player 1
        ldx #<(player1)
        stx z:rX
        ldx #>(player1)
        stx z:rX+1
        ; E16A JSR object_screen_pos
        jsr object_screen_pos
        ; E16D LDX #player2 ; X = player 2
        ldx #<(player2)
        stx z:rX
        ldx #>(player2)
        stx z:rX+1
        ; E170 JSR object_screen_pos
        jsr object_screen_pos
        ; E173 RTS
        rts

; Out: +$38/39 = screen X, +$3A/3B = screen Y of depth + height, counted upwards, both 8.8 pixels. In: X = player, cam_x / cam_y.
; Only the low bytes are used, so the result is modulo 256: enough because player_update keeps the player inside the picture.
object_screen_pos:
        ; E174 LDD <cam_x_lo ; low byte and fraction = 8.8
        ldx z:cam_x_lo+1
        stx z:rB
        lda z:cam_x_lo
        ; E176 COMA  ; negate the camera position
        eor #$FF
        ; E177 COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; E178 ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
        ; E17B STD <tmp1 ; -camera, 8.8
        sta z:tmp1
        ldx z:rB
        stx z:tmp1+1
        ; E17D LDA <<5,X ; X low byte
        ldy #5
        lda (rX),y
        ; E17F LDB <<$0A,X ; X fraction
        tax
        ldy #10
        lda (rX),y
        sta z:rB
        sax
        ; E181 ADDD <tmp1 ; X - camera
        tax
        clc
        lda z:rB
        adc z:tmp1+1
        sta z:rB
        txa
        adc z:tmp1
        ; E183 STD <$38,X
        ldy #56
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; E186 LDD <cam_y_lo ; same for Y
        ldx z:cam_y_lo+1
        stx z:rB
        lda z:cam_y_lo
        ; E188 COMA
        eor #$FF
        ; E189 COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; E18A ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
        ; E18D STD <tmp1
        sta z:tmp1
        ldx z:rB
        stx z:tmp1+1
        ; E18F LDA <<7,X ; depth, low byte
        ldy #7
        lda (rX),y
        ; E191 LDB <<$0B,X ; depth fraction
        tax
        ldy #11
        lda (rX),y
        sta z:rB
        sax
        ; E193 STD <tmp3
        sta z:tmp3
        ldx z:rB
        stx z:tmp3+1
        ; E195 LDA <<9,X ; height, low byte
        ldy #9
        lda (rX),y
        ; E197 LDB <<$0C,X ; height fraction
        tax
        ldy #12
        lda (rX),y
        sta z:rB
        sax
        ; E199 ADDD <tmp3 ; depth and height both move the picture of an object up
        tax
        clc
        lda z:rB
        adc z:tmp3+1
        sta z:rB
        txa
        adc z:tmp3
        ; E19B ADDD <tmp1 ; - camera
        tax
        clc
        lda z:rB
        adc z:tmp1+1
        sta z:rB
        txa
        adc z:tmp1
        ; E19D STD <$3A,X
        ldy #58
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; E1A0 RTS
        rts

; Two players at the maximum distance: view speed 0. X limit 128, Y limit per mission. The compares are for EQUAL: from 129 pixels on
; scrolling is free again until both players are in opposite scroll bands (64 and 192), where their votes cancel out. $8CE9 keeps both
; between $30 and $C1, so nobody leaves the picture.
scroll_stop_if_apart:
        ; E1A1 LEAS <<-4,S ; +0 not used, +2 Y limit
        phx
        phx
        phx
        phx
        ; E1A3 LDA <player_mask ; b0 and b1 = players who joined
        lda z:player_mask
        ; E1A5 ANDA #$03
        and #$03
        ; E1A7 CMPA #$03 ; only when both joined
        cmp #$03
        ; E1A9 BNE loc_E1E6
        beq *+5
        jmp loc_E1E6
        ; E1AB PSHU X
        tay
        sec
        lda z:rU
        sbc #2
        sta z:rU
        bcs L847_
        dec z:rU+1
L847_:
        tya
        ldy #0
        lda z:rX+1
        sta (rU),y
        ldy #1
        lda z:rX
        sta (rU),y
        ; E1AD LDX #player_max_dy ; limit of this mission
        ldx #<(player_max_dy)
        stx z:rX
        ldx #>(player_max_dy)
        stx z:rX+1
        ; E1B0 LDA <mission ; word index
        lda z:mission
        ; E1B2 LSLA
        asl a
        ; E1B3 LDD A,X
        tay
        lda (rX),y
        tax
        iny
        lda (rX),y
        sta z:rB
        txa
        ; E1B5 STD <<2,S ; keep it, D is needed
        tsx
        sta a:$2101+2,x
        ldy z:rB
        say
        sta a:$2101+3,x
        say
        ; E1B7 PULU X
        ldy #0
        lda (rU),y
        sta z:rX+1
        ldy #1
        lda (rU),y
        sta z:rX
        lda z:rT
        inc z:rU
        bne L848_
        inc z:rU+1
L848_:
        inc z:rU
        bne L849_
        inc z:rU+1
L849_:
        ; E1B9 LDD p1_x ; X distance: p1_x - p2_x
        ldx a:p1_x+1
        stx z:rB
        lda a:p1_x
        ; E1BC SUBD p2_x ; whole pixels
        tax
        sec
        lda z:rB
        sbc a:p2_x+1
        sta z:rB
        txa
        sbc a:p2_x
        tax
        ; E1BF BPL loc_E1C4
        bpl loc_E1C4
        ; E1C1 JSR negate_d ; absolute value
        jsr negate_d
loc_E1C4:
        ; E1C4 CMPD #$0080 ; X distance exactly 128
        cmp #$00
        bne L850_
        ldx z:rB
        cpx #$80
L850_:
        ; E1C8 BNE loc_E1D0 ; closer, or further apart: scrolling allowed
        bne loc_E1D0
        ; E1CA LDD #$0000 ; nobody is pushed out at the other side
        stz z:rB
        lda #$00
        ; E1CD STD view_vx
        sta a:view_vx
        ldx z:rB
        stx a:view_vx+1
loc_E1D0:
        ; E1D0 LDD player1+$06 ; depth only, the height does not count
        ldx a:player1+$06+1
        stx z:rB
        lda a:player1+$06
        ; E1D3 SUBD player2+$06
        tax
        sec
        lda z:rB
        sbc a:player2+$06+1
        sta z:rB
        txa
        sbc a:player2+$06
        tax
        ; E1D6 BPL loc_E1DB
        bpl loc_E1DB
        ; E1D8 JSR negate_d ; absolute value
        jsr negate_d
loc_E1DB:
        ; E1DB CMPD <<2,S ; Y distance exactly at the limit of the mission
        tsx
        cmp a:$2101+2,x
        bne L851_
        tay
        lda z:rB
        cmp a:$2101+3,x
        say
L851_:
        ; E1DE BNE loc_E1E6 ; any other distance: scrolling allowed
        bne loc_E1E6
        ; E1E0 LDD #$0000 ; no vertical movement. Not seen in the runs: largest depth distance 84 in missions 0-2, 28 in mission 3
        stz z:rB
        lda #$00
        ; E1E3 STD view_vy
        sta a:view_vy
        ldx z:rB
        stx a:view_vy+1
loc_E1E6:
        ; E1E6 LEAS <<4,S
        plx
        plx
        plx
        plx
        ; E1E8 RTS
        rts

; Mission 2: vertical movement on the slopes in front of and behind the bridge is automatic: down to $128 at X $1000-$103F, up to $1E8 at
; X $12B0-$13FF. It replaces the wish of the players; the horizontal speed stays.
scroll_mission2_auto_y:
        ; E1F1 LDA <mission ; mission number 2 = third mission
        lda z:mission
        ; E1F3 CMPA #$02
        cmp #$02
        ; E1F5 BNE loc_E23D ; other missions: nothing
        beq *+5
        jmp loc_E23D
        ; E1F7 LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; E1F9 CMPD #$1000 ; in front of the first slope
        cmp #$10
        bne L852_
        ldx z:rB
        cpx #$00
L852_:
        ; E1FD BCS loc_E23D
        bcc loc_E23D
        ; E1FF CMPD #$1040 ; X $1000-$103F: going down
        cmp #$10
        bne L853_
        ldx z:rB
        cpx #$40
L853_:
        ; E203 BCS loc_E213
        bcc loc_E213
        ; E205 CMPD #$12B0 ; X $1040-$12AF: the players decide
        cmp #$12
        bne L854_
        ldx z:rB
        cpx #$B0
L854_:
        ; E209 BCS loc_E23D
        bcc loc_E23D
        ; E20B CMPD #$1400 ; X $12B0-$13FF: going up
        cmp #$14
        bne L855_
        ldx z:rB
        cpx #$00
L855_:
        ; E20F BCS loc_E229 ; $1400 and more: the players decide
        bcc loc_E229
        ; E211 BRA loc_E23D ; never taken in the runs: mission 2 ends before X $1400
        bra loc_E23D
loc_E213:
        ; E213 LDD #$0000 ; the players have no say here
        stz z:rB
        lda #$00
        ; E216 STD view_vy
        sta a:view_vy
        ldx z:rB
        stx a:view_vy+1
        ; E219 LDD <cam_y
        ldx z:cam_y+1
        stx z:rB
        lda z:cam_y
        ; E21B CMPD #$0128 ; low enough
        cmp #$01
        bne L856_
        ldx z:rB
        cpx #$28
L856_:
        ; E21F BCS loc_E23D
        bcc loc_E23D
        ; E221 LDD #$FF00 ; one pixel down
        stz z:rB
        lda #$FF
        ; E224 STD view_vy ; no matter what the players want
        sta a:view_vy
        ldx z:rB
        stx a:view_vy+1
        ; E227 BRA loc_E23D
        bra loc_E23D
loc_E229:
        ; E229 LDD #$0000 ; the players have no say here
        stz z:rB
        lda #$00
        ; E22C STD view_vy
        sta a:view_vy
        ldx z:rB
        stx a:view_vy+1
        ; E22F LDD <cam_y
        ldx z:cam_y+1
        stx z:rB
        lda z:cam_y
        ; E231 CMPD #$01E8 ; high enough
        cmp #$01
        bne L857_
        ldx z:rB
        cpx #$E8
L857_:
        ; E235 BCC loc_E23D
        bcs loc_E23D
        ; E237 LDD #$0100 ; one pixel up
        stz z:rB
        lda #$01
        ; E23A STD view_vy ; no matter what the players want
        sta a:view_vy
        ldx z:rB
        stx a:view_vy+1
loc_E23D:
        ; E23D RTS
        rts

; Mission 2, section 4 (behind the first slope): no scrolling up while view_x < $1161; down is allowed
scroll_mission2_no_up:
        ; E23E LDA <mission ; D = mission, section number
        lda z:mission
        ; E240 LDB <area_no
        ldx z:area_no
        stx z:rB
        ; E242 CMPD #$0204
        cmp #$02
        bne L858_
        ldx z:rB
        cpx #$04
L858_:
        ; E246 BNE loc_E25C ; other places: no restriction
        bne loc_E25C
        ; E248 LDD view_x ; position before this pass
        ldx a:view_x+1
        stx z:rB
        lda a:view_x
        ; E24B CMPD #$1161 ; from here on the path goes up again
        cmp #$11
        bne L859_
        ldx z:rB
        cpx #$61
L859_:
        ; E24F BCC loc_E25C
        bcs loc_E25C
        ; E251 LDD view_vy
        ldx a:view_vy+1
        stx z:rB
        lda a:view_vy
        tax
        ; E254 BMI loc_E25C ; downwards: allowed
        bmi loc_E25C
        ; E256 LDD #$0000 ; up: stop
        stz z:rB
        lda #$00
        ; E259 STD view_vy
        sta a:view_vy
        ldx z:rB
        stx a:view_vy+1
loc_E25C:
        ; E25C RTS
        rts

; Mission 3, two players: scroll down when one of them is less than 32 pixels above the bottom edge. Needed because the normal vote is
; skipped while somebody is in the air, and because opposite votes cancel out: the lower player must not leave the picture.
scroll_mission3_down:
        ; E25D LDA <mission
        lda z:mission
        ; E25F CMPA #$03 ; mission number 3 = last mission
        cmp #$03
        ; E261 BNE loc_E28D
        bne loc_E28D
        ; E263 LDA <player_mask
        lda z:player_mask
        ; E265 ANDA #$03 ; b0 and b1 both set
        and #$03
        ; E267 EORA #$03
        eor #$03
        ; E269 BNE loc_E28D ; one player alone: his own vote is enough
        bne loc_E28D
        ; E26B LDD player1+$06 ; Y+Z of player 1 relative to the camera
        ldx a:player1+$06+1
        stx z:rB
        lda a:player1+$06
        ; E26E ADDD p1_z
        tax
        clc
        lda z:rB
        adc a:p1_z+1
        sta z:rB
        txa
        adc a:p1_z
        ; E271 SUBD <cam_y ; depth + height - camera
        tax
        sec
        lda z:rB
        sbc z:cam_y+1
        sta z:rB
        txa
        sbc z:cam_y
        ; E273 CMPD #$0020 ; unsigned: also true for a player below the edge
        cmp #$00
        bne L860_
        ldx z:rB
        cpx #$20
L860_:
        ; E277 BCS loc_E287
        bcc loc_E287
        ; E279 LDD player2+$06 ; same for player 2
        ldx a:player2+$06+1
        stx z:rB
        lda a:player2+$06
        ; E27C ADDD player2+$08
        tax
        clc
        lda z:rB
        adc a:player2+$08+1
        sta z:rB
        txa
        adc a:player2+$08
        ; E27F SUBD <cam_y
        tax
        sec
        lda z:rB
        sbc z:cam_y+1
        sta z:rB
        txa
        sbc z:cam_y
        ; E281 CMPD #$0020 ; player 2 is high enough as well
        cmp #$00
        bne L861_
        ldx z:rB
        cpx #$20
L861_:
        ; E285 BCC loc_E28D
        bcs loc_E28D
loc_E287:
        ; E287 LDD #$FF00 ; one pixel down, whatever the other player wants
        stz z:rB
        lda #$FF
        ; E28A STD view_vy
        sta a:view_vy
        ldx z:rB
        stx a:view_vy+1
loc_E28D:
        ; E28D RTS
        rts

; cam_x / cam_y = view_x / view_y, with fractions. The view is the scroll state, the camera the copy used by all other code.
cam_from_view:
        ; E28E LDD view_x
        ldx a:view_x+1
        stx z:rB
        lda a:view_x
        ; E291 STD <cam_x
        sta z:cam_x
        ldx z:rB
        stx z:cam_x+1
        ; E293 LDA view_x_frac ; fraction separately
        lda a:view_x_frac
        ; E296 STA <cam_x_frac
        sta z:cam_x_frac
        ; E298 LDD view_y
        ldx a:view_y+1
        stx z:rB
        lda a:view_y
        ; E29B STD <cam_y
        sta z:cam_y
        ldx z:rB
        stx z:cam_y+1
        ; E29D LDA view_y_frac ; fraction separately
        lda a:view_y_frac
        ; E2A0 STA <cam_y_frac
        sta z:cam_y_frac
        ; E2A2 RTS
        rts

; view_vx from the screen positions of the players: +1, 0 or -1 pixel per pass. Out: view_vx, scroll_vote_p1/p2
scroll_wish_x:
        ; E2A3 LDD #$0000 ; no votes so far
        stz z:rB
        lda #$00
        ; E2A6 STD scroll_vote_p1
        sta a:scroll_vote_p1
        ldx z:rB
        stx a:scroll_vote_p1+1
        ; E2A9 STD scroll_vote_p2 ; the vote of a player who does not take part stays 0
        sta a:scroll_vote_p2
        ldx z:rB
        stx a:scroll_vote_p2+1
        ; E2AC LDX #player1 ; player 1 first: his hold decides for both
        ldx #<(player1)
        stx z:rX
        ldx #>(player1)
        stx z:rX+1
        ; E2AF JSR scroll_vote_hold ; a player in the hold with the other player decides alone
        jsr scroll_vote_hold
        ; E2B2 BCS loc_E2E9 ; carry: D is the decision
        bcs loc_E2E9
        ; E2B4 LDX #player2 ; same for player 2
        ldx #<(player2)
        stx z:rX
        ldx #>(player2)
        stx z:rX+1
        ; E2B7 JSR scroll_vote_hold
        jsr scroll_vote_hold
        ; E2BA BCS loc_E2E9
        bcs loc_E2E9
        ; E2BC LDX #player1 ; normal case: every player votes
        ldx #<(player1)
        stx z:rX
        ldx #>(player1)
        stx z:rX+1
        ; E2BF LDY #scroll_vote_p1
        ldx #<(scroll_vote_p1)
        stx z:rY
        ldx #>(scroll_vote_p1)
        stx z:rY+1
        ; E2C3 JSR scroll_vote_x ; vote into scroll_vote_p1
        jsr scroll_vote_x
        ; E2C6 LDX #player2
        ldx #<(player2)
        stx z:rX
        ldx #>(player2)
        stx z:rX+1
        ; E2C9 LDY #scroll_vote_p2
        ldx #<(scroll_vote_p2)
        stx z:rY
        ldx #>(scroll_vote_p2)
        stx z:rY+1
        ; E2CD JSR scroll_vote_x ; vote into scroll_vote_p2
        jsr scroll_vote_x
        ; E2D0 LDD scroll_vote_p1 ; opposite wishes cancel out
        ldx a:scroll_vote_p1+1
        stx z:rB
        lda a:scroll_vote_p1
        ; E2D3 ADDD scroll_vote_p2 ; $0100, $FF00, 0, $0200 or $FE00
        tax
        clc
        lda z:rB
        adc a:scroll_vote_p2+1
        sta z:rB
        txa
        adc a:scroll_vote_p2
        tax
        ora z:rB
        sax
        ; E2D6 BEQ loc_E2E9 ; sum 0: view stands still
        beq loc_E2E9
        ; E2D8 CMPD #$0100 ; one wish only: use as it is; two equal ones are limited to one pixel
        cmp #$01
        bne L862_
        ldx z:rB
        cpx #$00
L862_:
        ; E2DC BEQ loc_E2E9 ; one player to the right
        beq loc_E2E9
        ; E2DE TSTA  ; both the same way or one to the left
        tax
        ; E2DF BMI loc_E2E6
        bmi loc_E2E6
        ; E2E1 LDD #$0100 ; $200 becomes $100
        stz z:rB
        lda #$01
        ; E2E4 BRA loc_E2E9
        bra loc_E2E9
loc_E2E6:
        ; E2E6 LDD #$FF00 ; $FE00 becomes $FF00
        stz z:rB
        lda #$FF
loc_E2E9:
        ; E2E9 STD view_vx ; used by the restrictions that follow
        sta a:view_vx
        ldx z:rB
        stx a:view_vx+1
        ; E2EC RTS
        rts

; In: X = player, Y = his vote. Vote = right from screen X 192 on, left up to 64, 0 between. The position is kept at +2 (not read).
scroll_vote_x:
        ; E2ED PSHS Y,X,B,A
        ldx z:rB
        phx
        pha
        ; E2EF TST ,X ; not active: no vote
        lda (rX)
        ; E2F1 BPL loc_E313
        bpl loc_E313
        ; E2F3 LDD <$38,X ; screen X, 8.8
        ldy #57
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; E2F6 STD <<2,Y ; a copy nobody reads
        ldy #2
        sta (rY),y
        tax
        lda z:rB
        iny
        sta (rY),y
        sax
        ; E2F8 CMPD #$C000 ; 192 pixels
        cmp #$C0
        bne L863_
        ldx z:rB
        cpx #$00
L863_:
        ; E2FC BCC loc_E309
        bcs loc_E309
        ; E2FE CMPD #$4000 ; 64 pixels
        cmp #$40
        bne L864_
        ldx z:rB
        cpx #$00
L864_:
        ; E302 BLS loc_E30E
        bcc loc_E30E
        beq loc_E30E
        ; E304 LDD #$0000 ; in the middle: no wish
        stz z:rB
        lda #$00
        ; E307 BRA loc_E311
        bra loc_E311
loc_E309:
        ; E309 LDD #$0100 ; one pixel per pass to the right
        stz z:rB
        lda #$01
        ; E30C BRA loc_E311
        bra loc_E311
loc_E30E:
        ; E30E LDD #$FF00 ; one pixel per pass to the left
        stz z:rB
        lda #$FF
loc_E311:
        ; E311 STD ,Y ; +0 = the vote
        sta (rY)
        lda z:rB
        ldy #1
        sta (rY),y
loc_E313:
        ; E313 PULS A,B,X,Y,PC
        pla
        plx
        stx z:rB
        rts

; The two players hold each other (states $0A and $0C, partner +$2D is a player): the pair must stay near the middle.
; Out: carry set, D = +1 pixel from screen X 136 on, -1 up to 120; otherwise carry clear and the players vote.
scroll_vote_hold:
        ; E315 LDA <$1B,X ; state without b7 (initialised)
        ldy #27
        lda (rX),y
        ; E318 ANDA #$7F
        and #$7F
        ; E31A CMPA #$0C ; state $0C: drawn as part of the partner
        cmp #$0C
        ; E31C BEQ loc_E322 ; hidden partner of a hold
        beq loc_E322
        ; E31E CMPA #$0A ; state $0A: grappling, holds the partner
        cmp #$0A
        ; E320 BNE loc_E33B
        bne loc_E33B
loc_E322:
        ; E322 LDY <$2D,X ; the other one of the pair
        ldy #45
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; E326 LDA <<1,Y ; type of the partner
        ldy #1
        lda (rY),y
        ; E328 ANDA #$FE ; types 0 and 1 are the players
        and #$FE
        ; E32A BNE loc_E33B ; an enemy holds or is held: normal votes
        bne loc_E33B
        ; E32C LDD <$38,X ; screen X, 8.8
        ldy #57
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; E32F CMPD #$8800 ; 136 pixels
        cmp #$88
        bne L865_
        ldx z:rB
        cpx #$00
L865_:
        ; E333 BCC loc_E33F ; right of the middle
        bcs loc_E33F
        ; E335 CMPD #$7800 ; 120 pixels
        cmp #$78
        bne L866_
        ldx z:rB
        cpx #$00
L866_:
        ; E339 BLS loc_E346 ; left of the middle
        bcc loc_E346
        beq loc_E346
loc_E33B:
        ; E33B ANDCC #$FE ; no decision
        clc
        ; E33D BRA loc_E34B
        bra loc_E34B
loc_E33F:
        ; E33F LDD #$0100 ; to the right
        stz z:rB
        lda #$01
        ; E342 ORCC #$01 ; decided
        sec
        ; E344 BRA loc_E34B
        bra loc_E34B
loc_E346:
        ; E346 LDD #$FF00 ; to the left
        stz z:rB
        lda #$FF
        ; E349 ORCC #$01 ; decided
        sec
loc_E34B:
        ; E34B RTS
        rts

; view_vy from the heights of the players, same scheme as scroll_wish_x: +1 up, 0, -1 down. Out: view_vy
scroll_wish_y:
        ; E34C LDD #$0000 ; no votes so far
        stz z:rB
        lda #$00
        ; E34F STD scroll_vote_p1
        sta a:scroll_vote_p1
        ldx z:rB
        stx a:scroll_vote_p1+1
        ; E352 STD scroll_vote_p2
        sta a:scroll_vote_p2
        ldx z:rB
        stx a:scroll_vote_p2+1
        ; E355 LDX #player1
        ldx #<(player1)
        stx z:rX
        ldx #>(player1)
        stx z:rX+1
        ; E358 LDY #scroll_vote_p1
        ldx #<(scroll_vote_p1)
        stx z:rY
        ldx #>(scroll_vote_p1)
        stx z:rY+1
        ; E35C JSR scroll_vote_y ; vote into scroll_vote_p1
        jsr scroll_vote_y
        ; E35F LDX #player2
        ldx #<(player2)
        stx z:rX
        ldx #>(player2)
        stx z:rX+1
        ; E362 LDY #scroll_vote_p2
        ldx #<(scroll_vote_p2)
        stx z:rY
        ldx #>(scroll_vote_p2)
        stx z:rY+1
        ; E366 JSR scroll_vote_y ; vote into scroll_vote_p2
        jsr scroll_vote_y
        ; E369 LDD scroll_vote_p1 ; opposite wishes cancel out
        ldx a:scroll_vote_p1+1
        stx z:rB
        lda a:scroll_vote_p1
        ; E36C ADDD scroll_vote_p2 ; $0100, $FF00, 0, $0200 or $FE00
        tax
        clc
        lda z:rB
        adc a:scroll_vote_p2+1
        sta z:rB
        txa
        adc a:scroll_vote_p2
        tax
        ora z:rB
        sax
        ; E36F BEQ loc_E382
        beq loc_E382
        ; E371 CMPD #$0100 ; one player up
        cmp #$01
        bne L867_
        ldx z:rB
        cpx #$00
L867_:
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; E375 BEQ loc_E382
        beq loc_E382
        ; E377 TSTA  ; sign of the sum
        tax
        ; E378 BMI loc_E37F
        bmi loc_E37F
        ; E37A LDD #$0100 ; both up: one pixel only
        stz z:rB
        lda #$01
        ; E37D BRA loc_E382
        bra loc_E382
loc_E37F:
        ; E37F LDD #$FF00 ; down
        stz z:rB
        lda #$FF
loc_E382:
        ; E382 STD view_vy ; used by the restrictions that follow
        sta a:view_vy
        ldx z:rB
        stx a:view_vy+1
        ; E385 RTS
        rts

; In: X = player, Y = his vote: up from scroll_y_upper on, down up to scroll_y_lower, 0 between. The position is kept at +2 (not read).
scroll_vote_y:
        ; E386 PSHS Y,X,B,A
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ldx z:rB
        phx
        pha
        ; E388 LEAS <<-4,S ; +0 upper limit, +2 lower limit
        phx
        phx
        phx
        phx
        ; E38A TST ,X ; not active: no vote
        lda (rX)
        ; E38C BPL loc_E3DC
        bmi *+5
        jmp loc_E3DC
        ; E38E LDA <mission
        lda z:mission
        ; E390 CMPA #$03 ; mission 3 always looks at jumps
        cmp #$03
        ; E392 BEQ loc_E39C
        beq loc_E39C
        ; E394 LDA player1 ; b7 of both records
        lda a:player1
        ; E397 EORA player2 ; b7 differs = one player only
        eor a:player2
        ; E39A BMI loc_E3A6 ; only one player: he may scroll while he is in the air
        bmi loc_E3A6
loc_E39C:
        ; E39C LDA player1+$15 ; somebody is in the air (b6 of +$15): no vote, the picture must not jump with him
        lda a:player1+$15
        ; E39F ORA player2+$15
        ora a:player2+$15
        ; E3A2 ANDA #$40
        and #$40
        ; E3A4 BNE loc_E3DC
        beq *+5
        jmp loc_E3DC
loc_E3A6:
        ; E3A6 PSHU X
        tay
        sec
        lda z:rU
        sbc #2
        sta z:rU
        bcs L868_
        dec z:rU+1
L868_:
        tya
        ldy #0
        lda z:rX+1
        sta (rU),y
        ldy #1
        lda z:rX
        sta (rU),y
        ; E3A8 LDX #scroll_y_upper ; limits of the mission
        ldx #<(scroll_y_upper)
        stx z:rX
        ldx #>(scroll_y_upper)
        stx z:rX+1
        ; E3AB LDA <mission
        lda z:mission
        ; E3AD LSLA
        asl a
        ; E3AE LDD A,X ; upper limit of this mission
        tay
        lda (rX),y
        tax
        iny
        lda (rX),y
        sta z:rB
        txa
        ; E3B0 STD ,S ; +0 = upper limit
        tsx
        sta a:$2101+0,x
        ldy z:rB
        say
        sta a:$2101+1,x
        say
        ; E3B2 LDX #scroll_y_lower
        ldx #<(scroll_y_lower)
        stx z:rX
        ldx #>(scroll_y_lower)
        stx z:rX+1
        ; E3B5 LDA <mission
        lda z:mission
        ; E3B7 LSLA
        asl a
        ; E3B8 LDD A,X ; lower limit of this mission
        tay
        lda (rX),y
        tax
        iny
        lda (rX),y
        sta z:rB
        txa
        ; E3BA STD <<2,S ; +2 = lower limit
        tsx
        sta a:$2101+2,x
        ldy z:rB
        say
        sta a:$2101+3,x
        say
        ; E3BC PULU X
        ldy #0
        lda (rU),y
        sta z:rX+1
        ldy #1
        lda (rU),y
        sta z:rX
        lda z:rT
        inc z:rU
        bne L869_
        inc z:rU+1
L869_:
        inc z:rU
        bne L870_
        inc z:rU+1
L870_:
        ; E3BE LDD <$3A,X ; screen Y of depth + height, 8.8, counted upwards
        ldy #59
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; E3C1 STD <<2,Y ; a copy nobody reads
        ldy #2
        sta (rY),y
        tax
        lda z:rB
        iny
        sta (rY),y
        sax
        ; E3C3 CMPD ,S ; above the band
        tsx
        cmp a:$2101+0,x
        bne L871_
        tay
        lda z:rB
        cmp a:$2101+1,x
        say
L871_:
        ; E3C6 BCC loc_E3D2
        bcs loc_E3D2
        ; E3C8 CMPD <<2,S ; below the band
        tsx
        cmp a:$2101+2,x
        bne L872_
        tay
        lda z:rB
        cmp a:$2101+3,x
        say
L872_:
        ; E3CB BLS loc_E3D7
        bcc loc_E3D7
        beq loc_E3D7
        ; E3CD LDD #$0000 ; inside the band
        stz z:rB
        lda #$00
        ; E3D0 BRA loc_E3DA
        bra loc_E3DA
loc_E3D2:
        ; E3D2 LDD #$0100 ; one pixel up
        stz z:rB
        lda #$01
        ; E3D5 BRA loc_E3DA
        bra loc_E3DA
loc_E3D7:
        ; E3D7 LDD #$FF00 ; one pixel down
        stz z:rB
        lda #$FF
loc_E3DA:
        ; E3DA STD ,Y ; +0 = the vote
        sta (rY)
        lda z:rB
        ldy #1
        sta (rY),y
loc_E3DC:
        ; E3DC LEAS <<4,S
        plx
        plx
        plx
        plx
        ; E3DE PULS A,B,X,Y,PC
        pla
        plx
        stx z:rB
        plx
        stx z:rX+1
        plx
        stx z:rX
        rts

; view_next_x = view_x + view_vx, limited by the screen the view is in and by the one it enters (scroll_limits_tbl). In: view_vx 8.8.
; Stack: +0 new X (24 bit), +3/+5 max/min Y and +7/+9 min/max X of the current screen, +$0B..+$11 the same for the new screen
view_move_x:
        ; E3F0 LEAS <-$13,S
        tay
        tsx
        txa
        sec
        sbc #19
        tax
        txs
        tya
        ; E3F3 LDD view_vx
        ldx a:view_vx+1
        stx z:rB
        lda a:view_vx
        tax
        ora z:rB
        sax
        ; E3F6 LBEQ loc_E4BC ; speed 0: position stays
        bne *+5
        jmp loc_E4BC
        ; E3FA LDD view_vx
        ldx a:view_vx+1
        stx z:rB
        lda a:view_vx
        ; E3FD ADDD view_x_lo ; low byte and fraction
        tax
        clc
        lda z:rB
        adc a:view_x_lo+1
        sta z:rB
        txa
        adc a:view_x_lo
        ; E400 STD <<1,S ; new low byte and fraction
        tsx
        sta a:$2101+1,x
        ldy z:rB
        say
        sta a:$2101+2,x
        say
        ; E402 LDB view_vx
        ldx a:view_vx
        stx z:rB
        ; E405 SEX  ; sign extension of the speed
        cla
        ldx z:rB
        bpl L873_
        lda #$FF
L873_:
        ; E406 ADCA #$00 ; carry of the addition
        adc #$00
        ; E408 ADDA view_x ; high byte
        clc
        adc a:view_x
        ; E40B STA ,S
        tsx
        sta a:$2101+0,x
        tax
        ; E40D BPL loc_E419 ; negative: left of the world
        bpl loc_E419
        ; E40F LDD #$0000 ; never below 0
        stz z:rB
        lda #$00
        ; E412 STD ,S
        tsx
        sta a:$2101+0,x
        ldy z:rB
        say
        sta a:$2101+1,x
        say
        ; E414 STB <<2,S
        tsx
        lda z:rB
        sta a:$2101+2,x
        ; E416 LBRA loc_E4B0
        jmp loc_E4B0
loc_E419:
        ; E419 LDA view_x ; limits of the screen the lower left corner is in
        lda a:view_x
        ; E41C LDB view_y
        ldx a:view_y
        stx z:rB
        ; E41F JSR scroll_limits_get
        jsr scroll_limits_get
        ; E422 LDA view_y ; the record has low bytes only, the high byte is the one of the screen
        lda a:view_y
        ; E425 LDB ,X+ ; max Y
        tax
        lda (rX)
        sta z:rB
        sax
        inc z:rX
        bne L874_
        inc z:rX+1
L874_:
        ; E427 STD <<3,S ; +3 = max Y of the current screen
        tsx
        sta a:$2101+3,x
        ldy z:rB
        say
        sta a:$2101+4,x
        say
        ; E429 LDB ,X+ ; min Y
        tax
        lda (rX)
        sta z:rB
        sax
        inc z:rX
        bne L875_
        inc z:rX+1
L875_:
        ; E42B STD <<5,S ; +5 = min Y
        tsx
        sta a:$2101+5,x
        ldy z:rB
        say
        sta a:$2101+6,x
        say
        ; E42D LDA view_x
        lda a:view_x
        ; E430 LDB ,X+ ; min X
        tax
        lda (rX)
        sta z:rB
        sax
        inc z:rX
        bne L876_
        inc z:rX+1
L876_:
        ; E432 STD <<7,S ; +7 = min X
        tsx
        sta a:$2101+7,x
        ldy z:rB
        say
        sta a:$2101+8,x
        say
        ; E434 LDB ,X+ ; max X
        tax
        lda (rX)
        sta z:rB
        sax
        inc z:rX
        bne L877_
        inc z:rX+1
L877_:
        ; E436 STD <<9,S ; +9 = max X
        tsx
        sta a:$2101+9,x
        ldy z:rB
        say
        sta a:$2101+10,x
        say
        ; E438 LDA ,S ; same for the screen of the new position (often the same one)
        tsx
        lda a:$2101+0,x
        ; E43A LDB view_y
        ldx a:view_y
        stx z:rB
        ; E43D JSR scroll_limits_get ; X unchanged, only its high byte counts
        jsr scroll_limits_get
        ; E440 LDA view_y
        lda a:view_y
        ; E443 LDB ,X+ ; max Y
        tax
        lda (rX)
        sta z:rB
        sax
        inc z:rX
        bne L878_
        inc z:rX+1
L878_:
        ; E445 STD <<$0B,S
        tsx
        sta a:$2101+11,x
        ldy z:rB
        say
        sta a:$2101+12,x
        say
        ; E447 LDB ,X+ ; min Y
        tax
        lda (rX)
        sta z:rB
        sax
        inc z:rX
        bne L879_
        inc z:rX+1
L879_:
        ; E449 STD <<$0D,S
        tsx
        sta a:$2101+13,x
        ldy z:rB
        say
        sta a:$2101+14,x
        say
        ; E44B LDA ,S
        tsx
        lda a:$2101+0,x
        ; E44D LDB ,X+ ; min X
        tax
        lda (rX)
        sta z:rB
        sax
        inc z:rX
        bne L880_
        inc z:rX+1
L880_:
        ; E44F STD <<$0F,S
        tsx
        sta a:$2101+15,x
        ldy z:rB
        say
        sta a:$2101+16,x
        say
        ; E451 LDB ,X+ ; max X
        tax
        lda (rX)
        sta z:rB
        sax
        inc z:rX
        bne L881_
        inc z:rX+1
L881_:
        ; E453 STD <$11,S
        tsx
        sta a:$2101+17,x
        ldy z:rB
        say
        sta a:$2101+18,x
        say
        ; E456 TST view_vx ; direction
        ldx a:view_vx
        ; E459 BMI loc_E485
        bpl *+5
        jmp loc_E485
        ; E45B LDA view_x ; high byte = number of the screen column
        lda a:view_x
        ; E45E CMPA ,S ; still in the same screen column
        tsx
        cmp a:$2101+0,x
        ; E460 BNE loc_E46B
        bne loc_E46B
        ; E462 LDD <<9,S ; yes: stop at its right limit
        tsx
        ldy a:$2101+10,x
        sty z:rB
        lda a:$2101+9,x
        ; E464 CMPD ,S
        tsx
        cmp a:$2101+0,x
        bne L882_
        tay
        lda z:rB
        cmp a:$2101+1,x
        say
L882_:
        ; E467 BCS loc_E4CA ; beyond: use the limit
        bcs *+5
        jmp loc_E4CA
        ; E469 BRA loc_E4B0
        jmp loc_E4B0
loc_E46B:
        ; E46B LDD ,S ; no: enter the new screen only inside its limits
        tsx
        ldy a:$2101+1,x
        sty z:rB
        lda a:$2101+0,x
        ; E46D CMPD <<$0F,S ; past its left limit: refused. Reversed test; harmless, all left limits are 0 and the view arrives exactly there
        tsx
        cmp a:$2101+15,x
        bne L883_
        tay
        lda z:rB
        cmp a:$2101+16,x
        say
L883_:
        ; E470 BHI loc_E481
        beq L884_
        bcs loc_E481
L884_:
        ; E472 LDD view_y ; the present height must be possible in the new screen as well
        ldx a:view_y+1
        stx z:rB
        lda a:view_y
        ; E475 CMPD <<$0B,S ; above its upper limit
        tsx
        cmp a:$2101+11,x
        bne L885_
        tay
        lda z:rB
        cmp a:$2101+12,x
        say
L885_:
        ; E478 BHI loc_E481
        beq L886_
        bcs loc_E481
L886_:
        ; E47A CMPD <<$0D,S ; below its lower limit
        tsx
        cmp a:$2101+13,x
        bne L887_
        tay
        lda z:rB
        cmp a:$2101+14,x
        say
L887_:
        ; E47D BCS loc_E481
        bcc loc_E481
        ; E47F BRA loc_E4B0 ; entry allowed
        jmp loc_E4B0
loc_E481:
        ; E481 LDD <<9,S ; otherwise stop at the right limit of the current screen. Not seen in the runs: needs a height the next screen does not allow
        tsx
        ldy a:$2101+10,x
        sty z:rB
        lda a:$2101+9,x
        ; E483 BRA loc_E4CA
        jmp loc_E4CA
loc_E485:
        ; E485 LDA view_x ; moving left
        lda a:view_x
        ; E488 CMPA ,S ; still in the same screen column
        tsx
        cmp a:$2101+0,x
        ; E48A BNE loc_E495
        bne loc_E495
        ; E48C LDD <<7,S ; moving left: stop at the left limit
        tsx
        ldy a:$2101+8,x
        sty z:rB
        lda a:$2101+7,x
        ; E48E CMPD ,S ; beyond: use the limit
        tsx
        cmp a:$2101+0,x
        bne L888_
        tay
        lda z:rB
        cmp a:$2101+1,x
        say
L888_:
        ; E491 BHI loc_E4CA
        beq L889_
        bcs loc_E4CA
L889_:
        ; E493 BRA loc_E4B0
        bra loc_E4B0
loc_E495:
        ; E495 LDD ,S ; new screen: same test as above with its right limit
        tsx
        ldy a:$2101+1,x
        sty z:rB
        lda a:$2101+0,x
        ; E497 CMPD <$11,S
        tsx
        cmp a:$2101+17,x
        bne L890_
        tay
        lda z:rB
        cmp a:$2101+18,x
        say
L890_:
        ; E49B BHI loc_E4AC
        beq L891_
        bcs loc_E4AC
L891_:
        ; E49D LDD view_y ; the present height must be possible in the new screen as well
        ldx a:view_y+1
        stx z:rB
        lda a:view_y
        ; E4A0 CMPD <<$0B,S ; above its upper limit
        tsx
        cmp a:$2101+11,x
        bne L892_
        tay
        lda z:rB
        cmp a:$2101+12,x
        say
L892_:
        ; E4A3 BHI loc_E4AC
        beq L893_
        bcs loc_E4AC
L893_:
        ; E4A5 CMPD <<$0D,S ; below its lower limit
        tsx
        cmp a:$2101+13,x
        bne L894_
        tay
        lda z:rB
        cmp a:$2101+14,x
        say
L894_:
        ; E4A8 BCS loc_E4AC
        bcc loc_E4AC
        ; E4AA BRA loc_E4B0
        bra loc_E4B0
loc_E4AC:
        ; E4AC LDD <<7,S ; entry refused: left limit of the current screen. Not seen in the runs: needs a way back to a screen with other height limits
        tsx
        ldy a:$2101+8,x
        sty z:rB
        lda a:$2101+7,x
        ; E4AE BRA loc_E4CA
        bra loc_E4CA
loc_E4BC:
        ; E4BC LDD view_x ; no movement: next = current
        ldx a:view_x+1
        stx z:rB
        lda a:view_x
        ; E4BF STD view_next_x
        sta a:view_next_x
        ldx z:rB
        stx a:view_next_x+1
        ; E4C2 LDA view_x_frac
        lda a:view_x_frac
        ; E4C5 STA view_next_x_frac
        sta a:view_next_x_frac
        ; E4C8 BRA loc_E4D2
        bra loc_E4D2
loc_E4CA:
        ; E4CA STD view_next_x ; D = the limit, fraction 0
        sta a:view_next_x
        ldx z:rB
        stx a:view_next_x+1
        ; E4CD CLR view_next_x_frac
        stz a:view_next_x_frac
        ; E4D0 BRA loc_E4D2
        bra loc_E4D2
loc_E4B0:
        ; E4B0 LDD ,S ; take the new position with fraction
        tsx
        ldy a:$2101+1,x
        sty z:rB
        lda a:$2101+0,x
        ; E4B2 STD view_next_x
        sta a:view_next_x
        ldx z:rB
        stx a:view_next_x+1
        ; E4B5 LDA <<2,S
        tsx
        lda a:$2101+2,x
        ; E4B7 STA view_next_x_frac ; fraction only on this way
        sta a:view_next_x_frac
        ; E4BA BRA loc_E4D2
        bra loc_E4D2
loc_E4D2:
        ; E4D2 LEAS <$13,S
        tay
        tsx
        txa
        clc
        adc #19
        tax
        txs
        tya
        ; E4D5 RTS
        rts

; view_next_y = view_y + view_vy, same scheme and same stack layout as view_move_x. In: view_vy 8.8, positive = up. Uses the old view_x.
view_move_y:
        ; E4D6 LEAS <-$13,S
        tay
        tsx
        txa
        sec
        sbc #19
        tax
        txs
        tya
        ; E4D9 LDD view_vy
        ldx a:view_vy+1
        stx z:rB
        lda a:view_vy
        tax
        ora z:rB
        sax
        ; E4DC LBEQ loc_E5A3 ; speed 0: position stays
        bne *+5
        jmp loc_E5A3
        ; E4E0 LDD view_vy
        ldx a:view_vy+1
        stx z:rB
        lda a:view_vy
        ; E4E3 ADDD view_y_lo ; low byte and fraction
        tax
        clc
        lda z:rB
        adc a:view_y_lo+1
        sta z:rB
        txa
        adc a:view_y_lo
        ; E4E6 STD <<1,S
        tsx
        sta a:$2101+1,x
        ldy z:rB
        say
        sta a:$2101+2,x
        say
        ; E4E8 LDB view_vy
        ldx a:view_vy
        stx z:rB
        ; E4EB SEX  ; sign extension of the speed
        cla
        ldx z:rB
        bpl L895_
        lda #$FF
L895_:
        ; E4EC ADCA #$00
        adc #$00
        ; E4EE ADDA view_y ; high byte
        clc
        adc a:view_y
        ; E4F1 STA ,S
        tsx
        sta a:$2101+0,x
        tax
        ; E4F3 BPL loc_E4FF
        bpl loc_E4FF
        ; E4F5 LDD #$0000 ; never below 0
        stz z:rB
        lda #$00
        ; E4F8 STD ,S
        tsx
        sta a:$2101+0,x
        ldy z:rB
        say
        sta a:$2101+1,x
        say
        ; E4FA STB <<2,S
        tsx
        lda z:rB
        sta a:$2101+2,x
        ; E4FC LBRA loc_E597
        jmp loc_E597
loc_E4FF:
        ; E4FF LDA view_x ; limits of the current screen
        lda a:view_x
        ; E502 LDB view_y
        ldx a:view_y
        stx z:rB
        ; E505 JSR scroll_limits_get
        jsr scroll_limits_get
        ; E508 LDA view_y
        lda a:view_y
        ; E50B LDB ,X+ ; max Y
        tax
        lda (rX)
        sta z:rB
        sax
        inc z:rX
        bne L896_
        inc z:rX+1
L896_:
        ; E50D STD <<3,S ; +3 = max Y of the current screen
        tsx
        sta a:$2101+3,x
        ldy z:rB
        say
        sta a:$2101+4,x
        say
        ; E50F LDB ,X+ ; min Y
        tax
        lda (rX)
        sta z:rB
        sax
        inc z:rX
        bne L897_
        inc z:rX+1
L897_:
        ; E511 STD <<5,S ; +5 = min Y
        tsx
        sta a:$2101+5,x
        ldy z:rB
        say
        sta a:$2101+6,x
        say
        ; E513 LDA view_x
        lda a:view_x
        ; E516 LDB ,X+ ; min X
        tax
        lda (rX)
        sta z:rB
        sax
        inc z:rX
        bne L898_
        inc z:rX+1
L898_:
        ; E518 STD <<7,S ; +7 = min X
        tsx
        sta a:$2101+7,x
        ldy z:rB
        say
        sta a:$2101+8,x
        say
        ; E51A LDB ,X+ ; max X
        tax
        lda (rX)
        sta z:rB
        sax
        inc z:rX
        bne L899_
        inc z:rX+1
L899_:
        ; E51C STD <<9,S ; +9 = max X
        tsx
        sta a:$2101+9,x
        ldy z:rB
        say
        sta a:$2101+10,x
        say
        ; E51E LDA view_x ; screen of the new position
        lda a:view_x
        ; E521 LDB ,S
        tsx
        ldy a:$2101+0,x
        sty z:rB
        ; E523 JSR scroll_limits_get
        jsr scroll_limits_get
        ; E526 LDA ,S
        tsx
        lda a:$2101+0,x
        ; E528 LDB ,X+ ; max Y
        tax
        lda (rX)
        sta z:rB
        sax
        inc z:rX
        bne L900_
        inc z:rX+1
L900_:
        ; E52A STD <<$0B,S
        tsx
        sta a:$2101+11,x
        ldy z:rB
        say
        sta a:$2101+12,x
        say
        ; E52C LDB ,X+ ; min Y
        tax
        lda (rX)
        sta z:rB
        sax
        inc z:rX
        bne L901_
        inc z:rX+1
L901_:
        ; E52E STD <<$0D,S
        tsx
        sta a:$2101+13,x
        ldy z:rB
        say
        sta a:$2101+14,x
        say
        ; E530 LDA view_x
        lda a:view_x
        ; E533 LDB ,X+ ; min X
        tax
        lda (rX)
        sta z:rB
        sax
        inc z:rX
        bne L902_
        inc z:rX+1
L902_:
        ; E535 STD <<$0F,S
        tsx
        sta a:$2101+15,x
        ldy z:rB
        say
        sta a:$2101+16,x
        say
        ; E537 LDB ,X+ ; max X
        tax
        lda (rX)
        sta z:rB
        sax
        inc z:rX
        bne L903_
        inc z:rX+1
L903_:
        ; E539 STD <$11,S
        tsx
        sta a:$2101+17,x
        ldy z:rB
        say
        sta a:$2101+18,x
        say
        ; E53C TST view_vy ; direction
        ldx a:view_vy
        ; E53F BMI loc_E56C ; down
        bpl *+5
        jmp loc_E56C
        ; E541 LDA view_y ; high byte = number of the screen row
        lda a:view_y
        ; E544 CMPA ,S ; still in the same screen row
        tsx
        cmp a:$2101+0,x
        ; E546 BNE loc_E551
        bne loc_E551
        ; E548 LDD <<3,S ; moving up: stop at the upper limit
        tsx
        ldy a:$2101+4,x
        sty z:rB
        lda a:$2101+3,x
        ; E54A CMPD ,S
        tsx
        cmp a:$2101+0,x
        bne L904_
        tay
        lda z:rB
        cmp a:$2101+1,x
        say
L904_:
        ; E54D BCS loc_E5B1 ; beyond: use the limit
        bcs *+5
        jmp loc_E5B1
        ; E54F BRA loc_E597
        jmp loc_E597
loc_E551:
        ; E551 LDD ,S ; up into the next screen, not seen in the runs: the view climbs at most to $1E8 / $265. Reversed test as at $E46D
        tsx
        ldy a:$2101+1,x
        sty z:rB
        lda a:$2101+0,x
        ; E553 CMPD <<$0D,S
        tsx
        cmp a:$2101+13,x
        bne L905_
        tay
        lda z:rB
        cmp a:$2101+14,x
        say
L905_:
        ; E556 BHI loc_E568
        beq L906_
        bcs loc_E568
L906_:
        ; E558 LDD view_x ; the present X must be possible in the new screen as well
        ldx a:view_x+1
        stx z:rB
        lda a:view_x
        ; E55B CMPD <$11,S
        tsx
        cmp a:$2101+17,x
        bne L907_
        tay
        lda z:rB
        cmp a:$2101+18,x
        say
L907_:
        ; E55F BHI loc_E568
        beq L908_
        bcs loc_E568
L908_:
        ; E561 CMPD <<$0F,S ; left of its left limit
        tsx
        cmp a:$2101+15,x
        bne L909_
        tay
        lda z:rB
        cmp a:$2101+16,x
        say
L909_:
        ; E564 BCS loc_E568
        bcc loc_E568
        ; E566 BRA loc_E597
        jmp loc_E597
loc_E568:
        ; E568 LDD <<3,S ; entry refused: upper limit of the current screen. Not seen in the runs, see $E551
        tsx
        ldy a:$2101+4,x
        sty z:rB
        lda a:$2101+3,x
        ; E56A BRA loc_E5B1
        jmp loc_E5B1
loc_E56C:
        ; E56C LDA view_y ; moving down
        lda a:view_y
        ; E56F CMPA ,S ; still in the same screen row
        tsx
        cmp a:$2101+0,x
        ; E571 BNE loc_E57C
        bne loc_E57C
        ; E573 LDD <<5,S ; moving down: stop at the lower limit
        tsx
        ldy a:$2101+6,x
        sty z:rB
        lda a:$2101+5,x
        ; E575 CMPD ,S
        tsx
        cmp a:$2101+0,x
        bne L910_
        tay
        lda z:rB
        cmp a:$2101+1,x
        say
L910_:
        ; E578 BHI loc_E5B1 ; beyond: use the limit
        beq L911_
        bcs loc_E5B1
L911_:
        ; E57A BRA loc_E597
        bra loc_E597
loc_E57C:
        ; E57C LDD ,S ; moving down into the next screen: refused above its upper limit
        tsx
        ldy a:$2101+1,x
        sty z:rB
        lda a:$2101+0,x
        ; E57E CMPD <<$0B,S
        tsx
        cmp a:$2101+11,x
        bne L912_
        tay
        lda z:rB
        cmp a:$2101+12,x
        say
L912_:
        ; E581 BHI loc_E593
        beq L913_
        bcs loc_E593
L913_:
        ; E583 LDD view_x ; the present X must be possible in the new screen as well
        ldx a:view_x+1
        stx z:rB
        lda a:view_x
        ; E586 CMPD <$11,S
        tsx
        cmp a:$2101+17,x
        bne L914_
        tay
        lda z:rB
        cmp a:$2101+18,x
        say
L914_:
        ; E58A BHI loc_E593
        beq L915_
        bcs loc_E593
L915_:
        ; E58C CMPD <<$0F,S ; left of its left limit
        tsx
        cmp a:$2101+15,x
        bne L916_
        tay
        lda z:rB
        cmp a:$2101+16,x
        say
L916_:
        ; E58F BCS loc_E593
        bcc loc_E593
        ; E591 BRA loc_E597
        bra loc_E597
loc_E593:
        ; E593 LDD <<5,S ; entry refused: lower limit of the current screen. The normal case on the ground: the empty screens below refuse everything
        tsx
        ldy a:$2101+6,x
        sty z:rB
        lda a:$2101+5,x
        ; E595 BRA loc_E5B1
        bra loc_E5B1
loc_E5A3:
        ; E5A3 LDD view_y ; no movement: next = current
        ldx a:view_y+1
        stx z:rB
        lda a:view_y
        ; E5A6 STD view_next_y
        sta a:view_next_y
        ldx z:rB
        stx a:view_next_y+1
        ; E5A9 LDA view_y_frac
        lda a:view_y_frac
        ; E5AC STA view_next_y_frac
        sta a:view_next_y_frac
        ; E5AF BRA loc_E5B9
        bra loc_E5B9
loc_E5B1:
        ; E5B1 STD view_next_y ; D = the limit, fraction 0
        sta a:view_next_y
        ldx z:rB
        stx a:view_next_y+1
        ; E5B4 CLR view_next_y_frac
        stz a:view_next_y_frac
        ; E5B7 BRA loc_E5B9
        bra loc_E5B9
loc_E597:
        ; E597 LDD ,S ; take the new position with fraction
        tsx
        ldy a:$2101+1,x
        sty z:rB
        lda a:$2101+0,x
        ; E599 STD view_next_y
        sta a:view_next_y
        ldx z:rB
        stx a:view_next_y+1
        ; E59C LDA <<2,S
        tsx
        lda a:$2101+2,x
        ; E59E STA view_next_y_frac ; fraction only on this way
        sta a:view_next_y_frac
        ; E5A1 BRA loc_E5B9
        bra loc_E5B9
loc_E5B9:
        ; E5B9 LEAS <$13,S
        tay
        tsx
        txa
        clc
        adc #19
        tax
        txs
        tya
        ; E5BC RTS
        rts

; In: A/B = high bytes of a world X/Y. Out: X = the four scroll limits of that screen (max Y, min Y, min X, max X), A = first byte
; of the record, always 0 and not used. Empty parts of the map give record 0, whose limits refuse every movement into them.
scroll_limits_get:
        ; E79A JSR world_map_get ; A = mission the screen belongs to, B = its number there
        jsr world_map_get
        ; E79D LDX #scroll_limits_tbl
        ldx #<(scroll_limits_tbl)
        stx z:rX
        ldx #>(scroll_limits_tbl)
        stx z:rX+1
        ; E7A0 LSLA
        asl a
        ; E7A1 LDX A,X ; table of that mission
        tay
        lda (rX),y
        sta z:rT
        iny
        lda (rX),y
        sta z:rX
        lda z:rT
        sta z:rX+1
        ; E7A3 LDA #$05 ; 5 bytes per screen
        lda #$05
        ; E7A5 MUL
        jsr mul8
        ; E7A6 LEAX D,X
        tax
        clc
        lda z:rB
        adc z:rX
        sta z:rX
        txa
        adc z:rX+1
        sta z:rX+1
        ; E7A8 LDA ,X+ ; skip the unused byte
        lda (rX)
        inc z:rX
        bne L917_
        inc z:rX+1
L917_:
        ; E7AA RTS
        rts

; In: A/B = high bytes of a world X/Y. Out: A = mission, B = screen number inside the mission (0 = empty). X is kept.
world_map_get:
        ; E872 PSHS X
        ; E874 LEAS <<-2,S
        phx
        phx
        ; E876 STA ,S
        tsx
        sta a:$2101+0,x
        ; E878 STB <<1,S
        tsx
        lda z:rB
        sta a:$2101+1,x
        ; E87A LDX #world_map
        ldx #<(world_map)
        stx z:rX
        ldx #>(world_map)
        stx z:rX+1
        ; E87D LDD ,X++ ; A = width 28, B = height 6
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        inc z:rX
        bne L918_
        inc z:rX+1
L918_:
        inc z:rX
        bne L919_
        inc z:rX+1
L919_:
        ; E87F DECB  ; the top row comes first
        dec z:rB
        ; E880 SUBB <<1,S
        tsx
        tay
        lda z:rB
        sec
        sbc a:$2101+1,x
        sta z:rB
        say
        ; E882 MUL  ; row * width
        jsr mul8
        ; E883 ADDB ,S ; + column
        tsx
        tay
        lda z:rB
        clc
        adc a:$2101+0,x
        sta z:rB
        say
        ; E885 ADCA #$00
        adc #$00
        ; E887 LDD D,X ; only A is used
        tax
        clc
        lda z:rB
        adc z:rX
        sta z:rP
        txa
        adc z:rX+1
        sta z:rP+1
        txa
        lda (rP)
        tax
        ldy #1
        lda (rP),y
        sta z:rB
        txa
        ; E889 TFR A,B ; split mmmsssss
        sta z:rB
        ; E88B ANDA #$E0
        and #$E0
        ; E88D LSRA  ; mission bits down to b2-b0
        lsr a
        ; E88E LSRA
        lsr a
        ; E88F LSRA
        lsr a
        ; E890 LSRA
        lsr a
        ; E891 LSRA
        lsr a
        ; E892 ANDB #$1F ; screen number
        tax
        lda z:rB
        and #$1F
        sta z:rB
        sax
        ; E894 LEAS <<2,S
        plx
        plx
        ; E896 PULS X,PC
        rts

; D = -D
negate_d:
        ; E94F COMA
        eor #$FF
        ; E950 COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; E951 ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
        ; E954 RTS
        rts

; Choose the background palette set by view_x (bg_region_tbl) and load it when it changes. Each step changes rows that no visible
; tile uses at that moment, so the exchange is not seen.
bg_palette_by_x:
        ; E982 LEAS <<-1,S
        phx
        ; E984 CLR ,S
        tsx
        stz a:$2101+0,x
loc_E986:
        ; E986 LDB ,S ; count the records that start at or before view_x
        tsx
        ldy a:$2101+0,x
        sty z:rB
        ; E988 LSLB
        asl z:rB
        ; E989 LSLB
        asl z:rB
        ; E98A LDX #bg_region_tbl
        ldx #<(bg_region_tbl)
        stx z:rX
        ldx #>(bg_region_tbl)
        stx z:rX+1
        ; E98D LEAX B,X
        lda z:rB
        clx
        tay
        bpl L920_
        dex
L920_:
        clc
        adc z:rX
        sta z:rX
        txa
        adc z:rX+1
        sta z:rX+1
        ; E98F LDD view_x
        ldx a:view_x+1
        stx z:rB
        lda a:view_x
        ; E992 CMPD >0,X ; first X of the record
        cmp (rX)
        bne L921_
        tax
        lda z:rB
        ldy #1
        cmp (rX),y
        sax
L921_:
        ; E997 BCS loc_E99D ; this record starts further right
        bcc loc_E99D
        ; E999 INC ,S
        tsx
        inc a:$2101+0,x
        ; E99B BRA loc_E986 ; next record; the last one starts at $FFFF
        bra loc_E986
loc_E99D:
        ; E99D LDB ,S
        tsx
        ldy a:$2101+0,x
        sty z:rB
        ; E99F DECB  ; the last record that starts at or before view_x
        dec z:rB
        ; E9A0 STB view_region
        ldx z:rB
        stx a:view_region
        ; E9A3 CMPB >3,X ; meant to skip when nothing changed, but X points to the record behind; the values never match, the next test does the job
        tax
        lda z:rB
        ldy #3
        cmp (rX),y
        sax
        ; E9A7 BEQ loc_E9CB
        beq loc_E9CB
        ; E9A9 LSLB  ; 4 bytes per record
        asl z:rB
        ; E9AA LSLB
        asl z:rB
        ; E9AB LDX #bg_region_tbl
        ldx #<(bg_region_tbl)
        stx z:rX
        ldx #>(bg_region_tbl)
        stx z:rX+1
        ; E9AE LEAX B,X
        sta z:rT
        lda z:rB
        clx
        tay
        bpl L922_
        dex
L922_:
        clc
        adc z:rX
        sta z:rX
        txa
        adc z:rX+1
        sta z:rX+1
        lda z:rT
        ; E9B0 LDB >3,X ; palette set of the region
        tax
        ldy #3
        lda (rX),y
        sta z:rB
        sax
        ; E9B4 CMPB bg_pal_cur
        ldx z:rB
        cpx a:bg_pal_cur
        ; E9B7 BEQ loc_E9CB ; already in use
        beq loc_E9CB
        ; E9B9 STB bg_pal_new
        ldx z:rB
        stx a:bg_pal_new
        ; E9BC JSR bg_palette_change ; queue the rows
        jsr far_n_bg_palette_change
        ; E9BF LDA bg_pal_new
        lda a:bg_pal_new
        ; E9C2 STA bg_pal_cur
        sta a:bg_pal_cur
        ; E9C5 LDB view_region
        ldx a:view_region
        stx z:rB
        ; E9C8 STB view_region_old ; written only
        ldx z:rB
        stx a:view_region_old
loc_E9CB:
        ; E9CB LEAS <<1,S
        plx
        ; E9CD RTS
        rts
