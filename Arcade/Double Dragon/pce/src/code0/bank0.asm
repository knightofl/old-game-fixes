; CODE0: translated from the arcade code b0:401E - b0:5B6E

; Move an object by its speed, once per frame. In: X = object. Out: position changed, all registers kept.
; The low nibble of the flags (+0) selects the motion mode through object_move_tbl.
; Positions are 16.8 fixed point: X = +4/+5 and fraction +$0A, Y = +6/+7 and +$0B, Z = +8/+9 and +$0C. Speeds are signed 8.8 pixels per frame.
object_move:
        ; b0:401E PSHS U,Y,X,DP,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        pha
        ; b0:4020 CLRA  ; direct page 0 for tmp0-tmp3
        cla
        ; b0:4021 TFR A,DP
        ; b0:4023 LDA ,X
        lda (rX)
        ; b0:4025 ANDA #$0F ; b3-0 = motion mode; only 0-4 exist, there is no range check
        and #$0F
        ; b0:4027 LSLA  ; word index into the table
        asl a
        ; b0:4028 LDY #object_move_tbl
        ldx #<(object_move_tbl)
        stx z:rY
        ldx #>(object_move_tbl)
        stx z:rY+1
        ; b0:402C JSR [A,Y] ; the handlers get X = object
        tax
        jsr JT_b0_402C
        ; b0:402E PULS A,B,DP,X,Y,U,PC
        pla
        plx
        stx z:rY+1
        plx
        stx z:rY
        rts

; Mode 0: X += speed +$0F, Z += speed +$11, both signed 8.8. In: X = object. No living object uses it; it runs only for the one call in which a routine
; has just freed its record (flags = 0) and still moves it, so nothing is seen of the result.
move_xz:
        ; b0:403A PSHS U,Y,X,DP,B,A
        ldx z:rB
        phx
        ; b0:403C LDA <<5,X ; middle and low byte of the 24 bit X position
        ldy #5
        lda (rX),y
        ; b0:403E LDB <<$0A,X ; fraction
        tax
        ldy #10
        lda (rX),y
        sta z:rB
        sax
        ; b0:4040 ADDD <<$0F,X ; the carry goes on into the high byte
        tax
        clc
        lda z:rB
        ldy #16
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; b0:4042 STA <<5,X
        ldy #5
        sta (rX),y
        ; b0:4044 STB <<$0A,X
        lda z:rB
        ldy #10
        sta (rX),y
        ; b0:4046 LDA <<4,X ; high byte of X
        ldy #4
        lda (rX),y
        ; b0:4048 ADCA #$00 ; carry of the lower 16 bits
        adc #$00
        ; b0:404A STA <<4,X
        ldy #4
        sta (rX),y
        ; b0:404C LDA <<$0F,X ; a negative speed needs its sign extended to the third byte
        ldy #15
        lda (rX),y
        ; b0:404E BPL b0_loc_4056 ; to the right: done
        bpl b0_loc_4056
        ; b0:4050 LDA <<4,X ; sign extension: add $FF to the high byte. Not executed in the recorded play; needs a freed enemy record with a speed to the left
        ldy #4
        lda (rX),y
        ; b0:4052 ADDA #$FF
        clc
        adc #$FF
        ; b0:4054 STA <<4,X
        ldy #4
        sta (rX),y
b0_loc_4056:
        ; b0:4056 LDA <<9,X ; the same for Z (height)
        ldy #9
        lda (rX),y
        ; b0:4058 LDB <<$0C,X
        tax
        ldy #12
        lda (rX),y
        sta z:rB
        sax
        ; b0:405A ADDD <$11,X ; plus speed upwards
        tax
        clc
        lda z:rB
        ldy #18
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; b0:405D STA <<9,X
        ldy #9
        sta (rX),y
        ; b0:405F STB <<$0C,X
        lda z:rB
        ldy #12
        sta (rX),y
        ; b0:4061 LDA <<8,X ; high byte of Z
        ldy #8
        lda (rX),y
        ; b0:4063 ADCA #$00
        adc #$00
        ; b0:4065 STA <<8,X
        ldy #8
        sta (rX),y
        ; b0:4067 LDA <<$0F,X ; tests the X speed again instead of the Z speed +$11: wrong when the signs differ (original bug, never seen: see analysis/bugs/b0a.md)
        ldy #15
        lda (rX),y
        ; b0:4069 BPL b0_loc_4071 ; not moving to the left: done
        bpl b0_loc_4071
        ; b0:406B LDA <<8,X ; not executed in the recorded play, as $4050
        ldy #8
        lda (rX),y
        ; b0:406D ADDA #$FF
        clc
        adc #$FF
        ; b0:406F STA <<8,X
        ldy #8
        sta (rX),y
b0_loc_4071:
        ; b0:4071 PULS A,B,DP,X,Y,U,PC
        plx
        stx z:rB
        rts

; Modes 2 and 3: X += +$0F, Z += +$11 (mode 2) or Z -= +$11 (mode 3), then +$11 -= gravity +$0D. In: X = object.
; Y is not changed; landing is found by the caller (map collision), not here.
move_ballistic:
        ; b0:40B2 PSHS U,Y,X,DP,B,A
        ldx z:rB
        phx
        ; b0:40B4 LDB <<$0A,X ; X position + X speed, 24 bit
        ldy #10
        lda (rX),y
        sta z:rB
        ; b0:40B6 LDA <<5,X
        ldy #5
        lda (rX),y
        ; b0:40B8 ADDD <<$0F,X ; plus X speed
        tax
        clc
        lda z:rB
        ldy #16
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; b0:40BA STB <<$0A,X
        tax
        lda z:rB
        ldy #10
        sta (rX),y
        sax
        ; b0:40BC STA <<5,X
        ldy #5
        sta (rX),y
        ; b0:40BE LDA <<4,X ; carry into the high byte
        ldy #4
        lda (rX),y
        ; b0:40C0 ADCA #$00
        adc #$00
        ; b0:40C2 STA <<4,X
        ldy #4
        sta (rX),y
        ; b0:40C4 LDA <<$0F,X ; speed to the left: extend the sign
        ldy #15
        lda (rX),y
        ; b0:40C6 BPL b0_loc_40CE ; to the right: done
        bpl b0_loc_40CE
        ; b0:40C8 LDA <<4,X
        ldy #4
        lda (rX),y
        ; b0:40CA ADDA #$FF
        clc
        adc #$FF
        ; b0:40CC STA <<4,X
        ldy #4
        sta (rX),y
b0_loc_40CE:
        ; b0:40CE LDA ,X ; which of the two modes
        lda (rX)
        ; b0:40D0 ANDA #$0F
        and #$0F
        ; b0:40D2 CMPA #$03 ; mode 3 counts Z down
        cmp #$03
        ; b0:40D4 BNE b0_loc_40F4 ; mode 2
        bne b0_loc_40F4
        ; b0:40D6 LDB <<$0C,X ; never executed: no code stores motion mode 3. Z -= Z speed
        ldy #12
        lda (rX),y
        sta z:rB
        ; b0:40D8 LDA <<9,X
        ldy #9
        lda (rX),y
        ; b0:40DA SUBD <$11,X ; minus the speed downwards
        tax
        sec
        lda z:rB
        ldy #18
        sbc (rX),y
        sta z:rB
        txa
        dey
        sbc (rX),y
        ; b0:40DD STB <<$0C,X
        tax
        lda z:rB
        ldy #12
        sta (rX),y
        sax
        ; b0:40DF STA <<9,X
        ldy #9
        sta (rX),y
        ; b0:40E1 LDA <<8,X ; borrow into the high byte
        ldy #8
        lda (rX),y
        ; b0:40E3 SBCA #$00
        sbc #$00
        ; b0:40E5 STA <<8,X
        ldy #8
        sta (rX),y
        ; b0:40E7 LDA <$11,X ; negative speed: undo the borrow of the unsigned high byte
        ldy #17
        lda (rX),y
        ; b0:40EA BPL b0_loc_4110 ; positive speed: done
        bpl b0_loc_4110
        ; b0:40EC LDA <<8,X
        ldy #8
        lda (rX),y
        ; b0:40EE ADDA #$01
        clc
        adc #$01
        ; b0:40F0 STA <<8,X
        ldy #8
        sta (rX),y
        ; b0:40F2 BRA b0_loc_4110
        bra b0_loc_4110
b0_loc_40F4:
        ; b0:40F4 LDB <<$0C,X ; mode 2: Z += Z speed
        ldy #12
        lda (rX),y
        sta z:rB
        ; b0:40F6 LDA <<9,X
        ldy #9
        lda (rX),y
        ; b0:40F8 ADDD <$11,X ; plus the speed upwards
        tax
        clc
        lda z:rB
        ldy #18
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; b0:40FB STB <<$0C,X
        tax
        lda z:rB
        ldy #12
        sta (rX),y
        sax
        ; b0:40FD STA <<9,X
        ldy #9
        sta (rX),y
        ; b0:40FF LDA <<8,X ; carry into the high byte
        ldy #8
        lda (rX),y
        ; b0:4101 ADCA #$00
        adc #$00
        ; b0:4103 STA <<8,X
        ldy #8
        sta (rX),y
        ; b0:4105 LDA <$11,X ; on the way down: extend the sign
        ldy #17
        lda (rX),y
        ; b0:4108 BPL b0_loc_4110 ; rising: done
        bpl b0_loc_4110
        ; b0:410A LDA <<8,X
        ldy #8
        lda (rX),y
        ; b0:410C ADDA #$FF
        clc
        adc #$FF
        ; b0:410E STA <<8,X
        ldy #8
        sta (rX),y
b0_loc_4110:
        ; b0:4110 LDD <$11,X ; gravity: the Z speed falls by +$0D (1/256 pixel) in every frame, without a lowest value
        ldy #18
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b0:4113 SUBD <<$0D,X
        tax
        sec
        lda z:rB
        ldy #14
        sbc (rX),y
        sta z:rB
        txa
        dey
        sbc (rX),y
        ; b0:4115 STD <$11,X ; also written when the object lies on the ground; the landing code sets it again
        ldy #17
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b0:4118 PULS A,B,DP,X,Y,U,PC
        plx
        stx z:rB
        rol a
        eor #1
        ror a
        rts

; Mode 4: as move_angle_xy, but the second component moves Z (height) instead of Y. In: X = object. Never executed: no code sets mode 4.
move_angle_xz:
        ; b0:411A PSHS U,Y,X,DP,B,A
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ldx z:rB
        phx
        ; b0:411C LDB <<$0E,X ; B = speed, A = angle
        ldy #14
        lda (rX),y
        sta z:rB
        ; b0:411E LDA <<$0D,X
        ldy #13
        lda (rX),y
        ; b0:4120 LBSR angle_to_velocity ; tmp0 = X speed, tmp2 = Z speed
        jsr far_s_angle_to_velocity
        ; b0:4123 LDA <<5,X ; X position + X speed
        ldy #5
        lda (rX),y
        ; b0:4125 LDB <<$0A,X
        tax
        ldy #10
        lda (rX),y
        sta z:rB
        sax
        ; b0:4127 ADDD <tmp0 ; plus X speed
        tax
        clc
        lda z:rB
        adc z:tmp0+1
        sta z:rB
        txa
        adc z:tmp0
        ; b0:4129 STB <<$0A,X
        tax
        lda z:rB
        ldy #10
        sta (rX),y
        sax
        ; b0:412B STA <<5,X
        ldy #5
        sta (rX),y
        ; b0:412D LDA <<4,X ; carry into the high byte
        ldy #4
        lda (rX),y
        ; b0:412F ADCA #$00
        adc #$00
        ; b0:4131 STA <<4,X
        ldy #4
        sta (rX),y
        ; b0:4133 LDA <tmp0 ; extend the sign
        lda z:tmp0
        ; b0:4135 BPL b0_loc_413D
        bpl b0_loc_413D
        ; b0:4137 LDA <<4,X
        ldy #4
        lda (rX),y
        ; b0:4139 ADDA #$FF
        clc
        adc #$FF
        ; b0:413B STA <<4,X
        ldy #4
        sta (rX),y
b0_loc_413D:
        ; b0:413D LDB <<$0C,X ; Z position + Z speed
        ldy #12
        lda (rX),y
        sta z:rB
        ; b0:413F LDA <<9,X
        ldy #9
        lda (rX),y
        ; b0:4141 ADDD <tmp2 ; plus Z speed
        tax
        clc
        lda z:rB
        adc z:tmp2+1
        sta z:rB
        txa
        adc z:tmp2
        ; b0:4143 STB <<$0C,X
        tax
        lda z:rB
        ldy #12
        sta (rX),y
        sax
        ; b0:4145 STA <<9,X
        ldy #9
        sta (rX),y
        ; b0:4147 LDA <<8,X ; carry into the high byte
        ldy #8
        lda (rX),y
        ; b0:4149 ADCA #$00
        adc #$00
        ; b0:414B STA <<8,X
        ldy #8
        sta (rX),y
        ; b0:414D LDA <tmp2 ; extend the sign
        lda z:tmp2
        ; b0:414F BPL b0_loc_4157 ; upwards: done
        bpl b0_loc_4157
        ; b0:4151 LDA <<8,X
        ldy #8
        lda (rX),y
        ; b0:4153 ADDA #$FF
        clc
        adc #$FF
        ; b0:4155 STA <<8,X
        ldy #8
        sta (rX),y
b0_loc_4157:
        ; b0:4157 PULS A,B,DP,X,Y,U,PC
        plx
        stx z:rB
        plx
        stx z:rX+1
        plx
        stx z:rX
        rts

; Timed messages: run the first four msg_slots (4 bytes: text number, frames, X argument, Y argument), once per frame. A new entry prints its text and
; sets b7 of the number; when the frame count has run out the text is printed again with b7 set, which erases it, and the slot is freed.
; The slots are always empty in this version: only the unused routine at b0:488C fills them, so this is a loop over four zero bytes.
msg_slots_run:
        ; b0:4242 PSHS U,DP
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; b0:4244 LEAS <<-1,S
        phx
        ; b0:4246 CLRA
        cla
        ; b0:4247 TFR A,DP
        ; b0:4249 STA ,S ; slot counter 0-3
        tsx
        sta a:$2101+0,x
b0_loc_424B:
        ; b0:424B LDA ,S ; slot number * 4
        tsx
        lda a:$2101+0,x
        ; b0:424D LDB #$04 ; 4 bytes per slot
        ldx #$04
        stx z:rB
        ; b0:424F MUL
        jsr mul8
        ; b0:4250 ADDD #$0060
        tax
        clc
        lda z:rB
        adc #$60
        sta z:rB
        txa
        adc #$00
        ; b0:4253 TFR D,U
        ldx z:rB
        stx z:rU
        sta z:rU+1
        ; b0:4255 LDA ,U ; 0 = free slot
        lda (rU)
        ; b0:4257 BEQ b0_loc_4277 ; always taken: nothing fills the slots
        beq b0_loc_4277
        ; b0:4259 BPL b0_loc_425F ; b7 clear = new entry, print it now. From here to $4275 never executed
        bpl b0_loc_425F
        ; b0:425B DEC <<1,U ; shown already: count its frames
        ldy #1
        tax
        lda (rU),y
        dec a
        sta (rU),y
        sax
        ; b0:425D BNE b0_loc_4277 ; time not over yet
        bne b0_loc_4277
b0_loc_425F:
        ; b0:425F LDB <<2,U ; X argument
        ldy #2
        lda (rU),y
        sta z:rB
        ; b0:4261 CLRA
        cla
        clc
        ; b0:4262 TFR D,X
        ldx z:rB
        stx z:rX
        sta z:rX+1
        ; b0:4264 LDB <<3,U ; Y argument; far_text_print ignores both
        tax
        ldy #3
        lda (rU),y
        sta z:rB
        sax
        ; b0:4266 TFR D,Y
        ldx z:rB
        stx z:rY
        sta z:rY+1
        ; b0:4268 LDA ,U ; text number
        lda (rU)
        ; b0:426A JSR far_text_print ; print, or erase with b7 set
        jsr far_text_print
        ; b0:426D LDA ,U
        lda (rU)
        ; b0:426F EORA #$80 ; change over between shown and free
        eor #$80
        ; b0:4271 STA ,U
        sta (rU)
        tax
        ; b0:4273 BMI b0_loc_4277 ; now waiting for the erase
        bmi b0_loc_4277
        ; b0:4275 CLR ,U ; erased: slot free again
        tax
        cla
        sta (rU)
        sax
b0_loc_4277:
        ; b0:4277 INC ,S ; next slot
        tsx
        inc a:$2101+0,x
        ; b0:4279 LDB ,S
        tsx
        ldy a:$2101+0,x
        sty z:rB
        ; b0:427B CMPB #$04 ; 4 slots; the RAM has room for 8
        ldx z:rB
        cpx #$04
        ; b0:427D LBCS b0_loc_424B
        bcc b0_loc_424B
        ; b0:4281 LEAS <<1,S
        plx
        ; b0:4283 PULS DP,U,PC
        plx
        stx z:rU+1
        plx
        stx z:rU
        rol a
        eor #1
        ror a
        rts

; Read the controls of the current player. In: X = player, cur_player. Out: A = buttons, 1 = pressed: b0 down, b1 up, b2 left, b3 right,
; b4 and b5 = button 1 and 2, b6 = button 3. In attract mode the input is replayed from the recording in bank 1 ($7000):
; +$5A = input, +$5C = frames left. Changes B and Y.
input_read:
        ; b0:4449 LDA <in_game
        lda z:in_game
        ; b0:444B BNE b0_loc_445E ; a game is running: read the hardware
        bne b0_loc_445E
        ; b0:444D LDA <$5C,X ; frames the recorded input still lasts
        ldy #92
        lda (rX),y
        ; b0:4450 BEQ b0_loc_4457 ; last frame of the pair is over
        beq b0_loc_4457
        ; b0:4452 DEC <$5C,X ; same input for one more frame
        ldy #92
        lda (rX),y
        dec a
        sta (rX),y
        ; b0:4455 BRA b0_loc_445A
        bra b0_loc_445A
b0_loc_4457:
        ; b0:4457 LBSR far_demo_input_read ; used up: fetch the next recorded pair (input, frames)
        jsr far_s_far_demo_input_read
b0_loc_445A:
        ; b0:445A LDA <$5A,X
        ldy #90
        lda (rX),y
        ; b0:445D RTS
        rts
b0_loc_445E:
        ; b0:445E LDY #IO_P1 ; $3800 = player 1, $3801 = player 2
        ldx z:cur_player
        lda a:joy,x
        rts

; Pseudo random number. Out: A = value 0-255, other registers kept; steps rng_0-rng_3 four times. Also called with every read of a joystick ($8B8F),
; so the sequence depends on the number of frames played.
random:
        ; b0:45B1 PSHS DP,B
        ldx z:rB
        phx
        ; b0:45B3 CLRA  ; also clears the carry that goes into the first rotation
        cla
        clc
        ; b0:45B4 TFR A,DP
        ; b0:45B6 LDB #$04 ; four steps
        ldx #$04
        stx z:rB
        ; b0:45B8 INC <rng_0 ; two bytes are counted, so the generator cannot stick at zero
        inc z:rng_0
        ; b0:45BA INC <rng_2
        inc z:rng_2
b0_loc_45BC:
        ; b0:45BC ROR <rng_1 ; 24 bit shift through rng_1, rng_2, rng_3 with the carry of the step before
        ror z:rng_1
        ; b0:45BE ROR <rng_2
        ror z:rng_2
        ; b0:45C0 ROR <rng_3
        ror z:rng_3
        ; b0:45C2 BCS b0_loc_45CA ; bit 1 fell out: next step, it goes in again at the top
        bcs b0_loc_45CA
        ; b0:45C4 LDA <rng_2 ; bit 0: mix in the counter byte
        lda z:rng_2
        ; b0:45C6 ADCA <rng_0
        adc z:rng_0
        ; b0:45C8 STA <rng_2
        sta z:rng_2
b0_loc_45CA:
        ; b0:45CA DECB
        dec z:rB
        ; b0:45CB BNE b0_loc_45BC ; carry is kept for the next rotation
        bne b0_loc_45BC
        ; b0:45CD LDA <rng_1 ; the result is the sum of all three bytes
        lda z:rng_1
        ; b0:45CF ADCA <rng_3
        adc z:rng_3
        ; b0:45D1 STA <rng_3 ; the state changes with the result
        sta z:rng_3
        ; b0:45D3 ADCA <rng_2 ; A = rng_1 + rng_3 + rng_2 with carries
        adc z:rng_2
        ; b0:45D5 PULS B,DP,PC
        plx
        stx z:rB
        rts

; Is the object in the picture? In: X = object. Out: carry clear = the point (X, Y+Z) is in the view or at most $20 pixels outside, carry set = further away.
; Changes D. An X between -$120 and -$21 counts as visible whatever the camera shows (only possible at the start of mission 0).
object_on_screen:
        ; b0:46A3 LEAS <<-4,S
        phx
        phx
        phx
        phx
        ; b0:46A5 LDD <<4,X ; 0,S = X
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b0:46A7 STD ,S
        tsx
        sta a:$2101+0,x
        ldy z:rB
        say
        sta a:$2101+1,x
        say
        ; b0:46A9 LDD <<6,X ; 2,S = Y + Z = height in the picture
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b0:46AB ADDD <<8,X
        tax
        clc
        lda z:rB
        ldy #9
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; b0:46AD STD <<2,S
        tsx
        sta a:$2101+2,x
        ldy z:rB
        say
        sta a:$2101+3,x
        say
        ; b0:46AF LDD ,S
        tsx
        ldy a:$2101+1,x
        sty z:rB
        lda a:$2101+0,x
        ; b0:46B1 ADDD #$0020 ; $20 pixels of margin
        tax
        clc
        lda z:rB
        adc #$20
        sta z:rB
        txa
        adc #$00
        ; b0:46B4 CMPA #$FF ; slightly negative position: counts as visible (the compare leaves the carry clear)
        cmp #$FF
        ; b0:46B6 BEQ b0_loc_46DD ; done, visible
        beq b0_loc_46DD
        ; b0:46B8 CMPD <cam_x ; left edge of the view
        cmp z:cam_x
        bne L14_
        ldx z:rB
        cpx z:cam_x+1
L14_:
        ; b0:46BB BCS b0_loc_46DD ; carry set = left of the picture
        bcc b0_loc_46DD
        ; b0:46BD LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b0:46BF ADDD #$0120 ; view width 256 + margin
        tax
        clc
        lda z:rB
        adc #$20
        sta z:rB
        txa
        adc #$01
        ; b0:46C2 CMPD ,S ; right edge
        tsx
        cmp a:$2101+0,x
        bne L15_
        tay
        lda z:rB
        cmp a:$2101+1,x
        say
L15_:
        ; b0:46C5 BCS b0_loc_46DD ; carry set = right of the picture
        bcc b0_loc_46DD
        ; b0:46C7 LDD <<2,S ; the same for the height
        tsx
        ldy a:$2101+3,x
        sty z:rB
        lda a:$2101+2,x
        ; b0:46C9 ADDD #$0020
        tax
        clc
        lda z:rB
        adc #$20
        sta z:rB
        txa
        adc #$00
        ; b0:46CC CMPA #$FF
        cmp #$FF
        ; b0:46CE BEQ b0_loc_46DD ; slightly below 0: visible
        beq b0_loc_46DD
        ; b0:46D0 CMPD <cam_y ; below the picture
        cmp z:cam_y
        bne L16_
        ldx z:rB
        cpx z:cam_y+1
L16_:
        ; b0:46D3 BCS b0_loc_46DD
        bcc b0_loc_46DD
        ; b0:46D5 LDD <cam_y
        ldx z:cam_y+1
        stx z:rB
        lda z:cam_y
        ; b0:46D7 ADDD #$0120 ; view height + margin
        tax
        clc
        lda z:rB
        adc #$20
        sta z:rB
        txa
        adc #$01
        ; b0:46DA CMPD <<2,S ; above the picture; the carry of this compare is the result
        tsx
        cmp a:$2101+2,x
        bne L17_
        tay
        lda z:rB
        cmp a:$2101+3,x
        say
L17_:
b0_loc_46DD:
        ; b0:46DD LEAS <<4,S
        plx
        plx
        plx
        plx
        ; b0:46DF RTS
        rol a
        eor #1
        ror a
        rts

; Events of the current mission, once per frame; off when $0B03 has b7 and b6 set (ending: scene over and faded to black).
mission_events_run:
        ; b0:4DDD LDA ending_flags
        lda a:ending_flags
        ; b0:4DE0 ANDA #$C0
        and #$C0
        ; b0:4DE2 CMPA #$C0 ; both bits
        cmp #$C0
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b0:4DE4 BEQ b0_loc_4DEE ; the staff roll runs: no events
        beq b0_loc_4DEE
        ; b0:4DE6 LDX #mission_events_tbl
        ldx #<(mission_events_tbl)
        stx z:rX
        ldx #>(mission_events_tbl)
        stx z:rX+1
        ; b0:4DE9 LDA <mission ; handler by mission
        lda z:mission
        ; b0:4DEB LSLA
        asl a
        ; b0:4DEC JSR [A,X] ; runs in bank 0
        tax
        jsr JT_b0_4DEC
b0_loc_4DEE:
        ; b0:4DEE RTS
        rts

; Mission 0: area triggers, moving scenery, enemies from the door.
mission0_events:
        ; b0:4DF7 JSR area_triggers_m0 ; end of the scroll area, go sign
        jsr area_triggers_m0
        ; b0:4DFA JSR wall_holes_draw ; hole of the wall that is just breaking
        jsr wall_holes_draw
        ; b0:4DFD JSR wall_event ; the wall an enemy breaks through
        jsr wall_event
        ; b0:4E00 JSR door_spawn_run ; door at X $0220
        jsr door_spawn_run
        ; b0:4E03 RTS
        rts

; Mission 1: area triggers, colour cycling of the background ($ECE6), enemies from the lift.
mission1_events:
        ; b0:4E04 JSR area_triggers_m1
        jsr area_triggers_m1
        ; b0:4E07 JSR far_col_cycle_update ; lights in the background
        jsr col_cycle_update
        ; b0:4E0A JSR lift_event ; enemies come with the lift
        jsr far_s_lift_event
        ; b0:4E0D RTS
        rts

; Mission 2: area triggers, enemies from the door, gate of the base.
mission2_events:
        ; b0:4E0E JSR area_triggers_m2
        jsr area_triggers_m2
        ; b0:4E11 JSR door_spawn_run ; door at X $09A0
        jsr door_spawn_run
        ; b0:4E14 JSR gate_run ; gate at X $13A0
        jsr gate_run
        ; b0:4E17 RTS
        rts

; Mission 3: area triggers; before the first clear (area_no not 1) the scenery events, after it the gate of the last boss and his music.
mission3_events:
        ; b0:4E18 JSR area_triggers_m3
        jsr area_triggers_m3
        ; b0:4E1B LDA <area_no
        lda z:area_no
        ; b0:4E1D CMPA #$01 ; area_no 1 = in the hall of the last boss
        cmp #$01
        ; b0:4E1F BEQ b0_loc_4E2C ; yes: the boss is there
        beq b0_loc_4E2C
        ; b0:4E21 JSR wall_holes_draw ; holes of the broken walls
        jsr wall_holes_draw
        ; b0:4E24 JSR wall_event ; two walls with enemies behind them
        jsr wall_event
        ; b0:4E27 JSR far_bg_anim_update ; animated background, b4:7D9D
        jsr far_bg_anim_update
        ; b0:4E2A BRA b0_loc_4E32
        bra b0_loc_4E32
b0_loc_4E2C:
        ; b0:4E2C JSR gate_run ; gate at X $1AC0
        jsr gate_run
        ; b0:4E2F JSR mission3_music
        jsr far_s_mission3_music
b0_loc_4E32:
        ; b0:4E32 RTS
        rts

; Test the end condition of the current scroll area of mission 0 and the go sign, once per frame. One entry point per mission.
area_triggers_m0:
        ; b0:506C LDX #area_trig_tbl_m0
        ldx #<(area_trig_tbl_m0)
        stx z:rX
        ldx #>(area_trig_tbl_m0)
        stx z:rX+1
        ; b0:506F BRA area_trigger_run
        bra area_trigger_run

; The same for mission 1.
area_triggers_m1:
        ; b0:5071 LDX #area_trig_tbl_m1
        ldx #<(area_trig_tbl_m1)
        stx z:rX
        ldx #>(area_trig_tbl_m1)
        stx z:rX+1
        ; b0:5074 BRA area_trigger_run
        bra area_trigger_run

; The same for mission 2.
area_triggers_m2:
        ; b0:5076 LDX #area_trig_tbl_m2
        ldx #<(area_trig_tbl_m2)
        stx z:rX
        ldx #>(area_trig_tbl_m2)
        stx z:rX+1
        ; b0:5079 BRA area_trigger_run
        bra area_trigger_run

; The same for mission 3.
area_triggers_m3:
        ; b0:507B LDX #area_trig_tbl_m3
        ldx #<(area_trig_tbl_m3)
        stx z:rX
        ldx #>(area_trig_tbl_m3)
        stx z:rX+1
        ; b0:507E BRA area_trigger_run
        bra area_trigger_run
area_trigger_run:
        ; b0:5080 JSR go_sign_check ; the blinking hand that tells to go on
        jsr go_sign_check
        ; b0:5083 LDB area_index ; one handler per area
        ldx a:area_index
        stx z:rB
        ; b0:5086 LSLB
        asl z:rB
        ; b0:5087 JSR [B,X] ; the handler may set area_done
        lda z:rX
        sec
        sbc #<area_trig_tbl_m0
        clc
        adc z:rB
        sta z:rB
        ldx z:rB
        jsr JT_b0_5087
        ; b0:5089 RTS
        rts

; Area ends when no enemy is left; also starts the next wave.
area_trig_enemies_dead:
        ; b0:50DA LDA enemy_count
        lda a:enemy_count
        ; b0:50DD BNE b0_loc_50E7 ; somebody is still alive
        bne b0_loc_50E7
        ; b0:50DF COM area_done ; next scroll area
        lda a:area_done
        eor #$FF
        sta a:area_done

; Next wave: count area_no up, which makes the spawn code use the next list, and allow the go sign again.
wave_next:
        ; b0:50E2 INC <area_no
        inc z:area_no
        ; b0:50E4 CLR go_sign_shown ; the wave gets its own go sign
        stz a:go_sign_shown
        clc
b0_loc_50E7:
        ; b0:50E7 RTS
        rts

; Start the blinking go sign once per wave when all enemies are dead, except in the last wave of a mission, where the stage end sequence follows.
go_sign_check:
        ; b0:51AB LDA stage_flags
        lda a:stage_flags
        ; b0:51AE BMI b0_loc_51E4 ; the part is won, no sign
        bmi b0_loc_51E4
        ; b0:51B0 LDA <mission
        lda z:mission
        ; b0:51B2 LDB <area_no
        ldx z:area_no
        stx z:rB
        ; b0:51B4 CMPD #$0301 ; (mission, area_no) without the sign: 3/1 and later: hall of the last boss
        cmp #$03
        bne L60_
        ldx z:rB
        cpx #$01
L60_:
        ; b0:51B8 BCC b0_loc_51E4
        bcs b0_loc_51E4
        ; b0:51BA CMPD #$0002 ; 0/2: last wave of mission 0
        cmp #$00
        bne L61_
        ldx z:rB
        cpx #$02
L61_:
        ; b0:51BE BEQ b0_loc_51E4 ; no sign
        beq b0_loc_51E4
        ; b0:51C0 CMPD #$0101 ; 1/1: lift
        cmp #$01
        bne L62_
        ldx z:rB
        cpx #$01
L62_:
        ; b0:51C4 BEQ b0_loc_51E4 ; no sign
        beq b0_loc_51E4
        ; b0:51C6 CMPD #$0203 ; 2/3: last wave of the first part
        cmp #$02
        bne L63_
        ldx z:rB
        cpx #$03
L63_:
        ; b0:51CA BEQ b0_loc_51E4 ; no sign
        beq b0_loc_51E4
        ; b0:51CC CMPD #$0204 ; 2/4: second part
        cmp #$02
        bne L64_
        ldx z:rB
        cpx #$04
L64_:
        ; b0:51D0 BEQ b0_loc_51E4 ; no sign
        beq b0_loc_51E4
        ; b0:51D2 TST go_sign_shown ; already shown for this wave
        ldx a:go_sign_shown
        ; b0:51D5 BNE b0_loc_51E4 ; once is enough
        bne b0_loc_51E4
        ; b0:51D7 TST enemy_count ; enemies left
        ldx a:enemy_count
        ; b0:51DA BNE b0_loc_51E4
        bne b0_loc_51E4
        ; b0:51DC INC go_sign_shown ; once per wave
        inc a:go_sign_shown
        ; b0:51DF LDA #$01 ; the sign code of bank 5 takes it from here
        lda #$01
        ; b0:51E1 STA sign_active
        sta a:sign_active
b0_loc_51E4:
        ; b0:51E4 RTS
        rts

; Door in the background that opens once and lets one enemy out, while it is inside the view (missions 0 and 2). Runs a list of 5 steps.
door_spawn_run:
        ; b0:51E5 LDA door_flags
        lda a:door_flags
        ; b0:51E8 BITA #$01 ; finished
        bit #$01
        ; b0:51EA BNE b0_loc_5210 ; nothing left to do
        bne b0_loc_5210
        ; b0:51EC BITA #$80 ; initialised
        bit #$80
        ; b0:51EE BNE b0_loc_51F3
        bne b0_loc_51F3
        ; b0:51F0 JSR door_spawn_init ; first call in this mission
        jsr far_s_door_spawn_init
b0_loc_51F3:
        ; b0:51F3 LDX #door_place_tbl
        ldx #<(door_place_tbl)
        stx z:rX
        ldx #>(door_place_tbl)
        stx z:rX+1
        ; b0:51F6 LDA <mission
        lda z:mission
        ; b0:51F8 LSLA
        asl a
        ; b0:51F9 LDX A,X ; X = left edge, right edge, bottom of the door
        tay
        lda (rX),y
        sta z:rT
        iny
        lda (rX),y
        sta z:rX
        lda z:rT
        sta z:rX+1
        ; b0:51FB LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b0:51FD CMPD <<2,X ; camera has passed the door
        ldy #2
        cmp (rX),y
        bne L65_
        tax
        lda z:rB
        iny
        cmp (rX),y
        sax
L65_:
        rol a
        eor #1
        ror a
        ; b0:5200 BCC b0_loc_5210 ; not in the picture any more
        bcc b0_loc_5210
        ; b0:5202 ADDD #$00C0 ; door not yet in view: less than 192 pixels from the left edge
        tax
        clc
        lda z:rB
        adc #$C0
        sta z:rB
        txa
        adc #$00
        ; b0:5205 CMPD ,X ; left edge of the door
        cmp (rX)
        bne L66_
        tax
        lda z:rB
        ldy #1
        cmp (rX),y
        sax
L66_:
        rol a
        eor #1
        ror a
        ; b0:5208 BCS b0_loc_5210
        bcs b0_loc_5210
        ; b0:520A JSR door_spawn_step_run ; the steps stand still while the door is out of the view
        jsr far_s_door_spawn_step_run
        ; b0:520D JSR door_tiles_draw ; also in the last frames, after the step was changed
        jsr far_s_door_tiles_draw
b0_loc_5210:
        ; b0:5210 RTS
        rts

; Gate in the background, once per frame in missions 2 and 3. It works in the waves (mission, area_no) 2/4 (gate of the base, the boss comes out of it)
; and 3/1 (gate behind the last boss), and during the stage end sequence.
gate_run:
        ; b0:54B3 LDD spawn_mission
        ldx a:spawn_mission+1
        stx z:rB
        lda a:spawn_mission
        ; b0:54B6 CMPD #$0204 ; enemy lists of the second part of mission 2
        cmp #$02
        bne L80_
        ldx z:rB
        cpx #$04
L80_:
        ; b0:54BA BEQ b0_loc_54D1
        beq b0_loc_54D1
        ; b0:54BC CMPD #$0301 ; enemy lists of the hall of the last boss
        cmp #$03
        bne L81_
        ldx z:rB
        cpx #$01
L81_:
        ; b0:54C0 BEQ b0_loc_54D1
        beq b0_loc_54D1
        ; b0:54C2 LDA <mission
        lda z:mission
        ; b0:54C4 LDB <area_no
        ldx z:area_no
        stx z:rB
        ; b0:54C6 CMPD #$0301 ; 3/1 also when the enemy lists are not yet switched
        cmp #$03
        bne L82_
        ldx z:rB
        cpx #$01
L82_:
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b0:54CA BEQ b0_loc_54D1
        beq b0_loc_54D1
        ; b0:54CC LDA stage_end_phase ; also during the stage end sequence
        lda a:stage_end_phase
        ; b0:54CF BEQ b0_loc_54DA ; no gate now
        beq b0_loc_54DA
b0_loc_54D1:
        ; b0:54D1 JSR gate_boss_run ; set up, entrance of the boss
        jsr far_s_gate_boss_run
        ; b0:54D4 JSR gate_animate ; animation
        jsr far_s_gate_animate
        ; b0:54D7 JSR gate_draw ; picture
        jsr far_s_gate_draw
b0_loc_54DA:
        ; b0:54DA RTS
        rts

; Enemies that break through a wall: mission 0 area 1 (one enemy) and mission 3 area 0 (two). Called once per pass by mission0_events and mission3_events.
; Adds them to enemy_count once in advance, so that the area cannot count as cleared before they have come.
wall_event:
        ; b0:588F LDA wall_enemies_counted ; b7 = counted already
        lda a:wall_enemies_counted
        ; b0:5892 BMI b0_loc_58C0
        bmi b0_loc_58C0
        ; b0:5894 LDA <mission ; A:B = mission and area
        lda z:mission
        ; b0:5896 LDB <area_no
        ldx z:area_no
        stx z:rB
        ; b0:5898 CMPD #$0001 ; mission 0, area 1
        cmp #$00
        bne L100_
        ldx z:rB
        cpx #$01
L100_:
        ; b0:589C BEQ b0_loc_58A6
        beq b0_loc_58A6
        ; b0:589E CMPD #$0300 ; mission 3, area 0
        cmp #$03
        bne L101_
        ldx z:rB
        cpx #$00
L101_:
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b0:58A2 BEQ b0_loc_58B0
        beq b0_loc_58B0
        ; b0:58A4 BRA b0_loc_58E9 ; anywhere else no enemy hides behind a wall
        bra b0_loc_58E9
b0_loc_58A6:
        ; b0:58A6 LDA enemy_count
        lda a:enemy_count
        ; b0:58A9 ADDA #$01 ; one enemy
        clc
        adc #$01
        ; b0:58AB STA enemy_count ; far less than 9 enemies are alive here
        sta a:enemy_count
        ; b0:58AE BRA b0_loc_58B8
        bra b0_loc_58B8
b0_loc_58B0:
        ; b0:58B0 LDA enemy_count
        lda a:enemy_count
        ; b0:58B3 ADDA #$02 ; two enemies
        clc
        adc #$02
        ; b0:58B5 STA enemy_count
        sta a:enemy_count
b0_loc_58B8:
        ; b0:58B8 LDA wall_enemies_counted
        lda a:wall_enemies_counted
        ; b0:58BB ORA #$80 ; count only once per game mission
        ora #$80
        ; b0:58BD STA wall_enemies_counted
        sta a:wall_enemies_counted
b0_loc_58C0:
        ; b0:58C0 LDA <mission ; from here on: start the walls
        lda z:mission
        ; b0:58C2 CMPA #$00
        cmp #$00
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b0:58C4 BNE b0_loc_58DF ; not mission 0
        bne b0_loc_58DF
        ; b0:58C6 LDA wall_broken
        lda a:wall_broken
        ; b0:58C9 BITA #$02 ; b1 = wall 1 is broken: done
        bit #$02
        ; b0:58CB BNE b0_loc_58E9 ; nothing left to do in this area
        bne b0_loc_58E9
        ; b0:58CD LDA wall_break_req2
        lda a:wall_break_req2
        ; b0:58D0 ANDA #$41 ; slot 1 of the requests belongs to wall 1
        and #$41
        ; b0:58D2 CMPA #$41 ; b6 and wall 1: the break is running
        cmp #$41
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b0:58D4 BEQ b0_loc_58E9 ; the wall is falling: wait
        beq b0_loc_58E9
        ; b0:58D6 LDA #$01 ; wall 1; wall 0 is never requested although its data exist
        lda #$01
        ; b0:58D8 STA <tmp0
        sta z:tmp0
        ; b0:58DA JSR wall_event_m0
        jsr far_s_wall_event_m0
        ; b0:58DD BRA b0_loc_58E9
        bra b0_loc_58E9
b0_loc_58DF:
        ; b0:58DF CMPA #$03 ; mission 3
        cmp #$03
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b0:58E1 BNE b0_loc_58E9 ; missions 1 and 2 have no such walls
        bne b0_loc_58E9
        ; b0:58E3 JSR walls_pick_m3 ; choose the walls once
        jsr walls_pick_m3
        ; b0:58E6 JSR walls_run_m3 ; then run them
        jsr walls_run_m3
b0_loc_58E9:
        ; b0:58E9 RTS
        rts

; Mission 3: once cam_x reaches $18C0 choose two different walls of 2-5 at random and put them into the request slots, without b7.
walls_pick_m3:
        ; b0:59DD LDA wall_pick_done ; b7 = chosen already
        lda a:wall_pick_done
        ; b0:59E0 BMI b0_loc_5A16 ; nothing left to choose
        bmi b0_loc_5A16
        ; b0:59E2 LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b0:59E4 CMPD #$18C0 ; the walls stand at x $1920-$19E0, right of the picture
        cmp #$18
        bne L112_
        ldx z:rB
        cpx #$C0
L112_:
        rol a
        eor #1
        ror a
        ; b0:59E8 BCS b0_loc_5A16 ; walls are not near yet
        bcs b0_loc_5A16
        ; b0:59EA JSR random
        jsr random
        ; b0:59ED ANDA #$1F ; 32 entries give the 8 pairs different weights
        and #$1F
        ; b0:59EF LDX #wall_pair_weights
        ldx #<(wall_pair_weights)
        stx z:rX
        ldx #>(wall_pair_weights)
        stx z:rX+1
        ; b0:59F2 LDA A,X ; A = number of the pair, 0-7
        tay
        lda (rX),y
        ; b0:59F4 LDX #wall_pairs
        ldx #<(wall_pairs)
        stx z:rX
        ldx #>(wall_pairs)
        stx z:rX+1
        ; b0:59F7 LSLA  ; 2 bytes per pair
        asl a
        ; b0:59F8 LEAX A,X
        php
        clx
        tay
        bpl L113_
        dex
L113_:
        clc
        adc z:rX
        sta z:rX
        txa
        adc z:rX+1
        sta z:rX+1
        plp
        ; b0:59FA LDA ,X+ ; first wall
        lda (rX)
        inc z:rX
        bne L114_
        inc z:rX+1
L114_:
        ; b0:59FC STA wall_break_req
        sta a:wall_break_req
        ; b0:59FF LDA #$00 ; the first enemy comes at once
        lda #$00
        ; b0:5A01 STA wall_delay1
        sta a:wall_delay1
        ; b0:5A04 LDB ,X ; second wall
        lda (rX)
        sta z:rB
        ; b0:5A06 STB wall_break_req2
        ldx z:rB
        stx a:wall_break_req2
        ; b0:5A09 LDB #$80 ; the second one 128 passes later
        ldx #$80
        stx z:rB
        ; b0:5A0B STB wall_delay2
        ldx z:rB
        stx a:wall_delay2
        ; b0:5A0E LDA wall_pick_done
        lda a:wall_pick_done
        ; b0:5A11 ORA #$80 ; only once
        ora #$80
        ; b0:5A13 STA wall_pick_done
        sta a:wall_pick_done
b0_loc_5A16:
        ; b0:5A16 RTS
        rts

; Mission 3: run the delay and the start of each chosen wall that is neither broken nor requested. Called every pass.
walls_run_m3:
        ; b0:5A47 LDA wall_pick_done ; not chosen yet
        lda a:wall_pick_done
        ; b0:5A4A BPL b0_loc_5A8A ; cam_x has not reached the walls
        bpl b0_loc_5A8A
        ; b0:5A4C LDA wall_break_req
        lda a:wall_break_req
        ; b0:5A4F ANDA #$07 ; wall number 2-5
        and #$07
        ; b0:5A51 LDX #wall_bits
        ldx #<(wall_bits)
        stx z:rX
        ldx #>(wall_bits)
        stx z:rX+1
        ; b0:5A54 LDA A,X ; its bit in wall_broken
        tay
        lda (rX),y
        ; b0:5A56 PSHS A
        pha
        ; b0:5A58 LDA wall_broken
        lda a:wall_broken
        ; b0:5A5B BITA ,S+ ; broken already: done
        plx
        stx z:rT
        tay
        and z:rT
        say
        ; b0:5A5D BNE b0_loc_5A6B ; go on with the second wall
        bne b0_loc_5A6B
        ; b0:5A5F LDA wall_break_req
        lda a:wall_break_req
        ; b0:5A62 BITA #$C0 ; b7 requested, b6 running
        bit #$C0
        ; b0:5A64 BNE b0_loc_5A6B
        bne b0_loc_5A6B
        ; b0:5A66 CLR <tmp0 ; slot number; the routine does not use it
        stz z:tmp0
        clc
        ; b0:5A68 JSR wall_start_1
        jsr far_s_wall_start_1
b0_loc_5A6B:
        ; b0:5A6B LDA wall_break_req2 ; the same for the second wall
        lda a:wall_break_req2
        ; b0:5A6E ANDA #$07
        and #$07
        ; b0:5A70 LDX #wall_bits
        ldx #<(wall_bits)
        stx z:rX
        ldx #>(wall_bits)
        stx z:rX+1
        ; b0:5A73 LDA A,X
        tay
        lda (rX),y
        ; b0:5A75 PSHS A
        pha
        ; b0:5A77 LDA wall_broken
        lda a:wall_broken
        ; b0:5A7A BITA ,S+ ; broken already
        plx
        stx z:rT
        tay
        and z:rT
        say
        ; b0:5A7C BNE b0_loc_5A8A
        bne b0_loc_5A8A
        ; b0:5A7E LDA wall_break_req2
        lda a:wall_break_req2
        ; b0:5A81 BITA #$C0 ; requested or running
        bit #$C0
        ; b0:5A83 BNE b0_loc_5A8A
        bne b0_loc_5A8A
        ; b0:5A85 LDA #$01 ; slot number, not used
        lda #$01
        ; b0:5A87 JSR wall_start_2
        jsr far_s_wall_start_2
b0_loc_5A8A:
        ; b0:5A8A RTS
        rts

; Draw the holes of the broken walls of mission 3 and of the walls that are breaking right now. Called every pass in missions 0 and 3.
; Bug: hole_index is raised by 2 for a broken wall and not put back. With walls 4 and 5 the end value 4 is jumped over: 258 turns per pass,
; measured 1.44 instead of 1.08 frames per pass. The picture stays right only because b5:5DFD never sets a second bit of wall_broken.
wall_holes_draw:
        ; b0:5B1F CLR hole_index
        stz a:hole_index
        ; b0:5B22 LDA #$01 ; bit 0 = wall 2 in mission 3
        lda #$01
        ; b0:5B24 STA hole_mask
        sta a:hole_mask
b0_loc_5B27:
        ; b0:5B27 LDA wall_broken
        lda a:wall_broken
        ; b0:5B2A ANDA hole_mask ; bit of this wall
        and a:hole_mask
        ; b0:5B2D BEQ b0_loc_5B3E ; no: nothing to draw
        beq b0_loc_5B3E
        ; b0:5B2F TST <mission ; mission 0 draws only while the wall breaks
        ldx z:mission
        ; b0:5B31 BEQ b0_loc_5B3E ; mission 0 draws only while the wall breaks
        beq b0_loc_5B3E
        ; b0:5B33 LDA hole_index
        lda a:hole_index
        ; b0:5B36 ADDA #$02 ; bits 0-3 are the walls 2-5; the 2 is never taken off again
        clc
        adc #$02
        ; b0:5B38 STA hole_index ; the counter of the loop itself is changed
        sta a:hole_index
        ; b0:5B3B JSR wall_hole_draw
        jsr far_s_wall_hole_draw
b0_loc_5B3E:
        ; b0:5B3E LSL hole_mask ; next wall
        asl a:hole_mask
        ; b0:5B41 INC hole_index
        inc a:hole_index
        ; b0:5B44 LDX #wall_count_tbl
        ldx #<(wall_count_tbl)
        stx z:rX
        ldx #>(wall_count_tbl)
        stx z:rX+1
        ; b0:5B47 LDA <mission
        lda z:mission
        ; b0:5B49 LDA A,X ; end value for the mission
        tay
        lda (rX),y
        ; b0:5B4B CMPA hole_index ; only equality ends the loop
        cmp a:hole_index
        ; b0:5B4E BNE b0_loc_5B27 ; also after the end value was jumped over
        bne b0_loc_5B27
        ; b0:5B50 LDA wall_break_req
        lda a:wall_break_req
        ; b0:5B53 BITA #$40 ; first slot: b6 = the wall is breaking
        bit #$40
        ; b0:5B55 BEQ b0_loc_5B5F ; first wall is not breaking now
        beq b0_loc_5B5F
        ; b0:5B57 ANDA #$0F ; wall number
        and #$0F
        ; b0:5B59 STA hole_index
        sta a:hole_index
        ; b0:5B5C JSR wall_hole_draw
        jsr far_s_wall_hole_draw
b0_loc_5B5F:
        ; b0:5B5F LDA wall_break_req2
        lda a:wall_break_req2
        ; b0:5B62 BITA #$40 ; second slot; its b6 is never cleared (b5:5DFD), so this wall is drawn for the rest of the area
        bit #$40
        ; b0:5B64 BEQ b0_loc_5B6E ; second wall was never started
        beq b0_loc_5B6E
        ; b0:5B66 ANDA #$0F ; wall number
        and #$0F
        ; b0:5B68 STA hole_index
        sta a:hole_index
        ; b0:5B6B JSR wall_hole_draw
        jsr far_s_wall_hole_draw
b0_loc_5B6E:
        ; b0:5B6E RTS
        rts
