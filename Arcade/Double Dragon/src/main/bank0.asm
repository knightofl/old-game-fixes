* bank0 - starts at $4000

* Entry vectors of bank 0, 3 bytes each, reached through the stubs at $FB44-$FB89, $F946, $FAF8 and $FFD3 which select the bank first.
* The stubs at $FE80-$FF06 assume that bank 0 is selected already and jump past these vectors.
v_input_read
        JMP    input_read               ; 4000 7e4449  the users of its stub at $FFD3 are the name entry (b3:6E0F); not executed in the recorded play, which never makes a high score

v_object_direction8
        JMP    object_direction8        ; 4003 7e46e0  X = object, tmp0 = other object; A = direction in steps of $20

v_object_delta_xy
        JMP    object_delta_xy          ; 4006 7e45d7  signed distances between two objects

v_object_move
        JMP    object_move              ; 4009 7e401e  add the speed to the position

v_ballistic_start
        JMP    ballistic_start          ; 400C 7e4804  A = preset 0-14: start a jump or a fall

v_speed_x_negate
        JMP    speed_x_negate           ; 400F 7e47db  turn the X speed round

v_random
        JMP    random                   ; 4012 7e45b1  A = random byte

v_object_on_screen
        JMP    object_on_screen         ; 4015 7e46a3  never executed: no caller of the stub at $FB80; the function is used through $FEFB
v_sound_play
        JMP    sound_play               ; 4018 7e44cd  never executed, no reference: callers use $FEB6 or the routine itself

v_score_add
        JMP    score_add                ; 401B 7e42d3  A = entry of score_tbl, X = player

* Move an object by its speed, once per frame. In: X = object. Out: position changed, all registers kept.
* The low nibble of the flags (+0) selects the motion mode through object_move_tbl.
* Positions are 16.8 fixed point: X = +4/+5 and fraction +$0A, Y = +6/+7 and +$0B, Z = +8/+9 and +$0C. Speeds are signed 8.8 pixels per frame.
object_move
        PSHS   U,Y,X,DP,B,A             ; 401E 347e
        CLRA                            ; 4020 4f  direct page 0 for tmp0-tmp3
        TFR    A,DP                     ; 4021 1f8b
        LDA    ,X                       ; 4023 a684
        ANDA   #$0F                     ; 4025 840f  b3-0 = motion mode; only 0-4 exist, there is no range check
        LSLA                            ; 4027 48  word index into the table
        LDY    #object_move_tbl         ; 4028 108e4030
        JSR    [A,Y]                    ; 402C adb6  the handlers get X = object
        PULS   A,B,DP,X,Y,U,PC          ; 402E 35fe
object_move_tbl
        FDB    move_xz                  ; 4030  mode 0: straight speeds in X and Z; only a record that has just been freed gets here
        FDB    move_angle_xy            ; 4032  mode 1: angle and speed on the ground (X and Y): walking, bullets
        FDB    move_ballistic           ; 4034  mode 2: ballistic, +$11 = speed upwards: jumps, throws, falls
        FDB    move_ballistic           ; 4036  mode 3: ballistic, +$11 = speed downwards; no code sets this mode
        FDB    move_angle_xz            ; 4038  mode 4: angle and speed in the X/Z plane; no code sets this mode

* Mode 0: X += speed +$0F, Z += speed +$11, both signed 8.8. In: X = object. No living object uses it; it runs only for the one call in which a routine
* has just freed its record (flags = 0) and still moves it, so nothing is seen of the result.
move_xz PSHS   U,Y,X,DP,B,A             ; 403A 347e
        LDA    <<5,X                    ; 403C a605  middle and low byte of the 24 bit X position
        LDB    <<$0A,X                  ; 403E e60a  fraction
        ADDD   <<$0F,X                  ; 4040 e30f  the carry goes on into the high byte
        STA    <<5,X                    ; 4042 a705
        STB    <<$0A,X                  ; 4044 e70a
        LDA    <<4,X                    ; 4046 a604  high byte of X
        ADCA   #$00                     ; 4048 8900  carry of the lower 16 bits
        STA    <<4,X                    ; 404A a704
        LDA    <<$0F,X                  ; 404C a60f  a negative speed needs its sign extended to the third byte
        BPL    b0_loc_4056              ; 404E 2a06  to the right: done
        LDA    <<4,X                    ; 4050 a604  sign extension: add $FF to the high byte. Not executed in the recorded play; needs a freed enemy record with a speed to the left
        ADDA   #$FF                     ; 4052 8bff
        STA    <<4,X                    ; 4054 a704
b0_loc_4056
        LDA    <<9,X                    ; 4056 a609  the same for Z (height)
        LDB    <<$0C,X                  ; 4058 e60c
        ADDD   <$11,X                   ; 405A e38811  plus speed upwards
        STA    <<9,X                    ; 405D a709
        STB    <<$0C,X                  ; 405F e70c
        LDA    <<8,X                    ; 4061 a608  high byte of Z
        ADCA   #$00                     ; 4063 8900
        STA    <<8,X                    ; 4065 a708
        LDA    <<$0F,X                  ; 4067 a60f  tests the X speed again instead of the Z speed +$11: wrong when the signs differ (original bug, never seen: see analysis/bugs/b0a.md)
        BPL    b0_loc_4071              ; 4069 2a06  not moving to the left: done
        LDA    <<8,X                    ; 406B a608  not executed in the recorded play, as $4050
        ADDA   #$FF                     ; 406D 8bff
        STA    <<8,X                    ; 406F a708
b0_loc_4071
        PULS   A,B,DP,X,Y,U,PC          ; 4071 35fe

* Mode 1: move X and Y by angle +$0D and speed +$0E ($10 = 2 pixels per frame straight on, see angle_to_velocity). In: X = object.
* Angle: 0 = +Y (away from the viewer), $40 = +X (right), $80 = -Y, $C0 = -X.
move_angle_xy
        PSHS   U,Y,X,DP,B,A             ; 4073 347e
        LDB    <<$0E,X                  ; 4075 e60e  B = speed, A = angle
        LDA    <<$0D,X                  ; 4077 a60d
        LBSR   angle_to_velocity        ; 4079 1700dd  tmp0 = X speed, tmp2 = Y speed, signed 8.8
        LDA    <<5,X                    ; 407C a605  X position + X speed, 24 bit
        LDB    <<$0A,X                  ; 407E e60a
        ADDD   <tmp0                    ; 4080 d300  plus X speed
        STB    <<$0A,X                  ; 4082 e70a
        STA    <<5,X                    ; 4084 a705
        LDA    <<4,X                    ; 4086 a604  carry into the high byte
        ADCA   #$00                     ; 4088 8900  carry of the lower 16 bits
        STA    <<4,X                    ; 408A a704
        LDA    <tmp0                    ; 408C 9600  speed to the left: extend the sign
        BPL    b0_loc_4096              ; 408E 2a06  to the right: done
        LDA    <<4,X                    ; 4090 a604
        ADDA   #$FF                     ; 4092 8bff  the high byte of a negative speed is $FF
        STA    <<4,X                    ; 4094 a704
b0_loc_4096
        LDB    <<$0B,X                  ; 4096 e60b  the same for Y (depth)
        LDA    <<7,X                    ; 4098 a607
        ADDD   <tmp2                    ; 409A d302  plus Y speed
        STB    <<$0B,X                  ; 409C e70b
        STA    <<7,X                    ; 409E a707
        LDA    <<6,X                    ; 40A0 a606  carry into the high byte
        ADCA   #$00                     ; 40A2 8900
        STA    <<6,X                    ; 40A4 a706
        LDA    <tmp2                    ; 40A6 9602  speed towards the viewer: extend the sign
        BPL    b0_loc_40B0              ; 40A8 2a06  away from the viewer: done
        LDA    <<6,X                    ; 40AA a606
        ADDA   #$FF                     ; 40AC 8bff
        STA    <<6,X                    ; 40AE a706
b0_loc_40B0
        PULS   A,B,DP,X,Y,U,PC          ; 40B0 35fe

* Modes 2 and 3: X += +$0F, Z += +$11 (mode 2) or Z -= +$11 (mode 3), then +$11 -= gravity +$0D. In: X = object.
* Y is not changed; landing is found by the caller (map collision), not here.
move_ballistic
        PSHS   U,Y,X,DP,B,A             ; 40B2 347e
        LDB    <<$0A,X                  ; 40B4 e60a  X position + X speed, 24 bit
        LDA    <<5,X                    ; 40B6 a605
        ADDD   <<$0F,X                  ; 40B8 e30f  plus X speed
        STB    <<$0A,X                  ; 40BA e70a
        STA    <<5,X                    ; 40BC a705
        LDA    <<4,X                    ; 40BE a604  carry into the high byte
        ADCA   #$00                     ; 40C0 8900
        STA    <<4,X                    ; 40C2 a704
        LDA    <<$0F,X                  ; 40C4 a60f  speed to the left: extend the sign
        BPL    b0_loc_40CE              ; 40C6 2a06  to the right: done
        LDA    <<4,X                    ; 40C8 a604
        ADDA   #$FF                     ; 40CA 8bff
        STA    <<4,X                    ; 40CC a704
b0_loc_40CE
        LDA    ,X                       ; 40CE a684  which of the two modes
        ANDA   #$0F                     ; 40D0 840f
        CMPA   #$03                     ; 40D2 8103  mode 3 counts Z down
        BNE    b0_loc_40F4              ; 40D4 261e  mode 2
        LDB    <<$0C,X                  ; 40D6 e60c  never executed: no code stores motion mode 3. Z -= Z speed
        LDA    <<9,X                    ; 40D8 a609
        SUBD   <$11,X                   ; 40DA a38811  minus the speed downwards
        STB    <<$0C,X                  ; 40DD e70c
        STA    <<9,X                    ; 40DF a709
        LDA    <<8,X                    ; 40E1 a608  borrow into the high byte
        SBCA   #$00                     ; 40E3 8200
        STA    <<8,X                    ; 40E5 a708
        LDA    <$11,X                   ; 40E7 a68811  negative speed: undo the borrow of the unsigned high byte
        BPL    b0_loc_4110              ; 40EA 2a24  positive speed: done
        LDA    <<8,X                    ; 40EC a608
        ADDA   #$01                     ; 40EE 8b01
        STA    <<8,X                    ; 40F0 a708
        BRA    b0_loc_4110              ; 40F2 201c
b0_loc_40F4
        LDB    <<$0C,X                  ; 40F4 e60c  mode 2: Z += Z speed
        LDA    <<9,X                    ; 40F6 a609
        ADDD   <$11,X                   ; 40F8 e38811  plus the speed upwards
        STB    <<$0C,X                  ; 40FB e70c
        STA    <<9,X                    ; 40FD a709
        LDA    <<8,X                    ; 40FF a608  carry into the high byte
        ADCA   #$00                     ; 4101 8900
        STA    <<8,X                    ; 4103 a708
        LDA    <$11,X                   ; 4105 a68811  on the way down: extend the sign
        BPL    b0_loc_4110              ; 4108 2a06  rising: done
        LDA    <<8,X                    ; 410A a608
        ADDA   #$FF                     ; 410C 8bff
        STA    <<8,X                    ; 410E a708
b0_loc_4110
        LDD    <$11,X                   ; 4110 ec8811  gravity: the Z speed falls by +$0D (1/256 pixel) in every frame, without a lowest value
        SUBD   <<$0D,X                  ; 4113 a30d
        STD    <$11,X                   ; 4115 ed8811  also written when the object lies on the ground; the landing code sets it again
        PULS   A,B,DP,X,Y,U,PC          ; 4118 35fe

* Mode 4: as move_angle_xy, but the second component moves Z (height) instead of Y. In: X = object. Never executed: no code sets mode 4.
move_angle_xz
        PSHS   U,Y,X,DP,B,A             ; 411A 347e
        LDB    <<$0E,X                  ; 411C e60e  B = speed, A = angle
        LDA    <<$0D,X                  ; 411E a60d
        LBSR   angle_to_velocity        ; 4120 170036  tmp0 = X speed, tmp2 = Z speed
        LDA    <<5,X                    ; 4123 a605  X position + X speed
        LDB    <<$0A,X                  ; 4125 e60a
        ADDD   <tmp0                    ; 4127 d300  plus X speed
        STB    <<$0A,X                  ; 4129 e70a
        STA    <<5,X                    ; 412B a705
        LDA    <<4,X                    ; 412D a604  carry into the high byte
        ADCA   #$00                     ; 412F 8900
        STA    <<4,X                    ; 4131 a704
        LDA    <tmp0                    ; 4133 9600  extend the sign
        BPL    b0_loc_413D              ; 4135 2a06
        LDA    <<4,X                    ; 4137 a604
        ADDA   #$FF                     ; 4139 8bff
        STA    <<4,X                    ; 413B a704
b0_loc_413D
        LDB    <<$0C,X                  ; 413D e60c  Z position + Z speed
        LDA    <<9,X                    ; 413F a609
        ADDD   <tmp2                    ; 4141 d302  plus Z speed
        STB    <<$0C,X                  ; 4143 e70c
        STA    <<9,X                    ; 4145 a709
        LDA    <<8,X                    ; 4147 a608  carry into the high byte
        ADCA   #$00                     ; 4149 8900
        STA    <<8,X                    ; 414B a708
        LDA    <tmp2                    ; 414D 9602  extend the sign
        BPL    b0_loc_4157              ; 414F 2a06  upwards: done
        LDA    <<8,X                    ; 4151 a608
        ADDA   #$FF                     ; 4153 8bff
        STA    <<8,X                    ; 4155 a708
b0_loc_4157
        PULS   A,B,DP,X,Y,U,PC          ; 4157 35fe

* Angle and speed to two components. In: A = angle (256 per turn), B = speed. Out: tmp0 = sine part (X), tmp2 = cosine part (Y or Z), signed 8.8.
* There is no sine table: in every octant one component is $20 * speed, the other a linear ramp 0-$20 * speed. Speed 8 = 1 pixel per frame
* straight on; diagonals are longer by the factor 1.41, so walk_speed_tbl ($8C86) uses 12 instead of 16 for them.
angle_to_velocity
        PSHS   Y,X,B,A                  ; 4159 3436
        LEAS   <<-8,S                   ; 415B 3278  work area: 0 octant, 1 position in the octant, 2 entry of octant_tbl, 3 X part, 4 Y part; 8 = angle, 9 = speed
        LSRA                            ; 415D 44  angle / 32 = octant 0-7
        LSRA                            ; 415E 44
        LSRA                            ; 415F 44
        LSRA                            ; 4160 44
        LSRA                            ; 4161 44
        STA    ,S                       ; 4162 a7e4  octant
        TFR    A,B                      ; 4164 1f89
        LDA    <<8,S                    ; 4166 a668  the angle again
        ANDA   #$1F                     ; 4168 841f
        STA    <<1,S                    ; 416A a761  position inside the octant, 0-31
        LDX    #octant_tbl              ; 416C 8e41b7  b0 = which component is the ramp, b7 = ramp falls
        LDB    B,X                      ; 416F e685
        STB    <<2,S                    ; 4171 e762
        ANDB   #$01                     ; 4173 c401
        ADDB   #$03                     ; 4175 cb03  stack slot of the ramp component: 3 = X, 4 = Y
        LDA    <<1,S                    ; 4177 a661
        TST    <<2,S                    ; 4179 6d62
        BPL    b0_loc_4181              ; 417B 2a04  ramp rises with the angle
        COMA                            ; 417D 43  odd octants count down: $20 - position
        ANDA   #$1F                     ; 417E 841f
        INCA                            ; 4180 4c  $1F - position + 1
b0_loc_4181
        STA    B,S                      ; 4181 a7e5  store the ramp
        EORB   #$07                     ; 4183 c807  the other slot (3 <-> 4) gets the constant $20
        LDA    #$20                     ; 4185 8620  $20 = full length
        STA    B,S                      ; 4187 a7e5
        LDA    <<4,S                    ; 4189 a664  Y part * speed
        LDB    <<9,S                    ; 418B e669
        MUL                             ; 418D 3d
        STD    <tmp2                    ; 418E dd02  tmp2 = second component
        LDA    <<3,S                    ; 4190 a663  X part * speed
        LDB    <<9,S                    ; 4192 e669
        MUL                             ; 4194 3d
        STD    <tmp0                    ; 4195 dd00  tmp0 = X component
        LDA    <<8,S                    ; 4197 a668  b7 of the angle = left half
        BPL    b0_loc_41A2              ; 4199 2a07  right half: positive
        LDD    #$0000                   ; 419B cc0000  angle $80-$FF: X component negative
        SUBD   <tmp0                    ; 419E 9300
        STD    <tmp0                    ; 41A0 dd00
b0_loc_41A2
        LDA    <<8,S                    ; 41A2 a668  $40-$BF = lower half
        CMPA   #$40                     ; 41A4 8140
        BCS    b0_loc_41B3              ; 41A6 250b  $00-$3F: positive
        CMPA   #$C0                     ; 41A8 81c0
        BCC    b0_loc_41B3              ; 41AA 2407  $C0-$FF: positive
        LDD    #$0000                   ; 41AC cc0000  angle $40-$BF: Y component negative
        SUBD   <tmp2                    ; 41AF 9302
        STD    <tmp2                    ; 41B1 dd02
b0_loc_41B3
        LEAS   <<8,S                    ; 41B3 3268
        PULS   A,B,X,Y,PC               ; 41B5 35b6

* Per octant: b0 = which component is the ramp, b7 = ramp falls
octant_tbl
        FCB    $00,$81,$01,$80,$00,$81,$01,$80 ; 41B7

* Clear memory. In: X = start, Y = number of bytes (0 would mean 65536). All registers kept.
mem_clear
        PSHS   Y,X,CC                   ; 41BF 3431
b0_loc_41C1
        CLR    ,X+                      ; 41C1 6f80  one byte per pass
        LEAY   <<-1,Y                   ; 41C3 313f
        BNE    b0_loc_41C1              ; 41C5 26fa
        PULS   CC,X,Y,PC                ; 41C7 35b1

* Clear RAM $0020-$0E72: everything except the scratch bytes $0000-$001F and the high score table. Called at power on and before the attract mode.
clear_zp_tail
        PSHS   Y,X,CC                   ; 41C9 3431
        LDX    #$0020                   ; 41CB 8e0020  the scratch bytes below keep their contents
        LDY    #$0E53                   ; 41CE 108e0e53  $E53 bytes
        BSR    mem_clear                ; 41D2 8deb
        PULS   CC,X,Y,PC                ; 41D4 35b1

* Clear the 2 KB of background map (tile 0 everywhere).
clear_bg_vram
        PSHS   Y,X,CC                   ; 41D6 3431
        LDX    #bg_vram                 ; 41D8 8e3000
        LDY    #$0800                   ; 41DB 108e0800  2 KB
        BSR    mem_clear                ; 41DF 8dde
        PULS   CC,X,Y,PC                ; 41E1 35b1

* Clear the 2 KB of text layer (tile 0 = blank).
clear_fg_vram
        PSHS   Y,X,CC                   ; 41E3 3431
        LDX    #fg_vram                 ; 41E5 8e1800
        LDY    #$0800                   ; 41E8 108e0800  2 KB
        BSR    mem_clear                ; 41EC 8dd1
        PULS   CC,X,Y,PC                ; 41EE 35b1

* Blank the sprites that the last list had and the new one does not have. In: B = sprites in the old list. Clears the entries
* com_sprite_n .. B-1 of the hardware sprite list in the shared RAM, from the end downwards; does nothing when the new list is as long.
sprites_hide_rest
        PSHS   U,X,B,A,CC               ; 41F0 3457
        TFR    B,A                      ; 41F2 1f98
        SUBB   com_sprite_n             ; 41F4 f021fd  B = number of entries to clear
        BLS    b0_loc_4211              ; 41F7 2318  the new list is not shorter
        PSHS   B                        ; 41F9 3404
        LDB    #$05                     ; 41FB c605  5 bytes per sprite
        MUL                             ; 41FD 3d
        LDU    #com_sprites             ; 41FE ce2081  one past the last entry to clear
        LEAU   D,U                      ; 4201 33cb
        PULS   B                        ; 4203 3504
        LDX    #$0000                   ; 4205 8e0000  X and A = 5 zero bytes pushed per entry (the user stack writes downwards)
        LDA    #$00                     ; 4208 8600
b0_loc_420A
        PSHU   X                        ; 420A 3610  5 bytes per sprite
        PSHU   X,A                      ; 420C 3612
        DECB                            ; 420E 5a
        BNE    b0_loc_420A              ; 420F 26f9
b0_loc_4211
        PULS   CC,A,B,X,U,PC            ; 4211 35d7

* Empty the sprite list ($4C entries), the draw list and the sprite RAM; also takes player 1 out of play (b7 of its flags).
clear_sprites
        PSHS   U,Y,X,B,A,CC             ; 4213 3477
        CLR    com_sprite_n             ; 4215 7f21fd  so that all entries count as left over
        CLR    draw_list_n              ; 4218 7f03a1  nothing to draw in the next frame
        CLR    player1                  ; 421B 7f03a2  player 1 only; player 2 is cleared by the caller at $8291
        LDB    #$4C                     ; 421E c64c  76 entries
        BSR    sprites_hide_rest        ; 4220 8dce  all entries of the list in the shared RAM
        LDD    #$0180                   ; 4222 cc0180  $180 bytes = 76 sprites of 5 bytes, rounded up
        LDX    #sprite_ram              ; 4225 8e2800
b0_loc_4228
        CLR    ,X+                      ; 4228 6f80
        SUBD   #$0001                   ; 422A 830001
        BNE    b0_loc_4228              ; 422D 26f9
        PULS   CC,A,B,X,Y,U,PC          ; 422F 35f7

* Copy the finished sprite list, $17C bytes = 76 sprites, from the shared RAM to the sprite RAM. Called by the NMI handler when a frame is ready.
copy_sprites
        LDX    #com_sprites             ; 4231 8e2081
        LDY    #sprite_ram              ; 4234 108e2800
b0_loc_4238
        LDD    ,X++                     ; 4238 ec81  two bytes per pass
        STD    ,Y++                     ; 423A eda1
        CMPX   #$21FD                   ; 423C 8c21fd  end of the list; com_sprite_n follows it
        BCS    b0_loc_4238              ; 423F 25f7
        RTS                             ; 4241 39

* Timed messages: run the first four msg_slots (4 bytes: text number, frames, X argument, Y argument), once per frame. A new entry prints its text and
* sets b7 of the number; when the frame count has run out the text is printed again with b7 set, which erases it, and the slot is freed.
* The slots are always empty in this version: only the unused routine at b0:488C fills them, so this is a loop over four zero bytes.
msg_slots_run
        PSHS   U,DP                     ; 4242 3448
        LEAS   <<-1,S                   ; 4244 327f
        CLRA                            ; 4246 4f
        TFR    A,DP                     ; 4247 1f8b
        STA    ,S                       ; 4249 a7e4  slot counter 0-3
b0_loc_424B
        LDA    ,S                       ; 424B a6e4  slot number * 4
        LDB    #$04                     ; 424D c604  4 bytes per slot
        MUL                             ; 424F 3d
        ADDD   #$0060                   ; 4250 c30060
        TFR    D,U                      ; 4253 1f03
        LDA    ,U                       ; 4255 a6c4  0 = free slot
        BEQ    b0_loc_4277              ; 4257 271e  always taken: nothing fills the slots
        BPL    b0_loc_425F              ; 4259 2a04  b7 clear = new entry, print it now. From here to $4275 never executed
        DEC    <<1,U                    ; 425B 6a41  shown already: count its frames
        BNE    b0_loc_4277              ; 425D 2618  time not over yet
b0_loc_425F
        LDB    <<2,U                    ; 425F e642  X argument
        CLRA                            ; 4261 4f
        TFR    D,X                      ; 4262 1f01
        LDB    <<3,U                    ; 4264 e643  Y argument; far_text_print ignores both
        TFR    D,Y                      ; 4266 1f02
        LDA    ,U                       ; 4268 a6c4  text number
        JSR    far_text_print           ; 426A bdfc50  print, or erase with b7 set
        LDA    ,U                       ; 426D a6c4
        EORA   #$80                     ; 426F 8880  change over between shown and free
        STA    ,U                       ; 4271 a7c4
        BMI    b0_loc_4277              ; 4273 2b02  now waiting for the erase
        CLR    ,U                       ; 4275 6fc4  erased: slot free again
b0_loc_4277
        INC    ,S                       ; 4277 6ce4  next slot
        LDB    ,S                       ; 4279 e6e4
        CMPB   #$04                     ; 427B c104  4 slots; the RAM has room for 8
        LBCS   b0_loc_424B              ; 427D 1025ffca
        LEAS   <<1,S                    ; 4281 3261
        PULS   DP,U,PC                  ; 4283 35c8

* Never executed, no caller. Sends a queue of codes (old_sound_queue, count old_sound_n) to $3A08. This board has no device there (MAME maps nothing,
* references/mame_ddragon.cpp); the test of the demo sound switch shows that it was the sound output of an earlier design. Nothing fills the queue.
sound_queue_old
        PSHS   Y,X,B,A,CC               ; 4285 3437
        LDB    <in_game                 ; 4287 d626  during a game all codes are sent
        BNE    b0_loc_4294              ; 4289 2609
        LDB    IO_DSW1                  ; 428B f63804  attract mode: only when the demo sound switch (DSW1 b2) is on
        ANDB   #$04                     ; 428E c404
        BNE    b0_loc_4294              ; 4290 2602  demo sound is on: send
        CLR    <old_sound_n             ; 4292 0f56  demo sound off: forget the queue
b0_loc_4294
        LDA    <old_sound_n             ; 4294 9656
        BEQ    b0_loc_42B2              ; 4296 271a  queue empty
b0_loc_4298
        LDA    <old_sound_queue         ; 4298 9658  first code of the queue
        STA    $3A08                    ; 429A b73a08  nothing answers at this address
        CLRB                            ; 429D 5f
        LDX    #$0059                   ; 429E 8e0059  move the other three down by one
        LDY    #$0058                   ; 42A1 108e0058
b0_loc_42A5
        LDA    B,X                      ; 42A5 a685
        STA    B,Y                      ; 42A7 a7a5
        INCB                            ; 42A9 5c
        CMPB   #$03                     ; 42AA c103
        BCS    b0_loc_42A5              ; 42AC 25f7
        DEC    <old_sound_n             ; 42AE 0a56  until the queue is empty
        BNE    b0_loc_4298              ; 42B0 26e6
b0_loc_42B2
        PULS   CC,A,B,X,Y,PC            ; 42B2 35b7

* Put the flip screen DIP switch (DSW0 b7) into b2 of the bank register: 1 = normal, 0 = upside down. Called with every mission start ($82A7).
flip_screen_set
        PSHS   B,A,CC                   ; 42B4 3407
        LDA    IO_DSW0                  ; 42B6 b63803
        COMA                            ; 42B9 43  switches are 0 when on; from here 1 = on
        LDB    #$01                     ; 42BA c601  b0 = picture upright
        BITA   #$40                     ; 42BC 8540  cabinet DIP switch: both paths load 1, so it has no effect (the controls of player 2 are always separate)
        BEQ    b0_loc_42C2              ; 42BE 2702
        LDB    #$01                     ; 42C0 c601  only with the switch on "cocktail"
b0_loc_42C2
        BITA   #$80                     ; 42C2 8580  flip screen DIP switch
        BEQ    b0_loc_42C8              ; 42C4 2702
        EORB   #$01                     ; 42C6 c801  only with the switch on: b2 = 0
b0_loc_42C8
        LSLB                            ; 42C8 58
        LSLB                            ; 42C9 58
        ORB    <bank_shadow             ; 42CA da3a  can only set b2, never clear it: a switch turned on during operation works after the RAM is cleared
        STB    <bank_shadow             ; 42CC d73a  keep the copy, the register cannot be read
        STB    IO_BANKSWITCH            ; 42CE f73808
        PULS   CC,A,B,PC                ; 42D1 3587

* Add points. In: A = index into score_tbl, X = player. Adds the BCD points, gives an extra life when the limit is passed, keeps the high score and
* prints all of it. Nothing happens in attract mode. All registers kept. Callers: hits, throws, items, the bonus at the end of a mission.
score_add
        PSHS   U,Y,X,B,A,CC             ; 42D3 3477
        LDB    <in_game                 ; 42D5 d626  attract mode: no score
        LBEQ   b0_loc_43B1              ; 42D7 102700d6
        LDB    #$03                     ; 42DB c603  3 BCD bytes per entry
        MUL                             ; 42DD 3d
        LDY    #score_tbl               ; 42DE 108e43bf
        LEAY   D,Y                      ; 42E2 31ab  Y = entry
        LDA    <<2,Y                    ; 42E4 a622  add the lowest two digits
        ADDA   <$4B,X                   ; 42E6 ab884b
        DAA                             ; 42E9 19  every byte is corrected to BCD
        STA    <$4B,X                   ; 42EA a7884b
        LDA    <<1,Y                    ; 42ED a621  middle digits
        ADCA   <$4A,X                   ; 42EF a9884a  plus carry
        DAA                             ; 42F2 19
        STA    <$4A,X                   ; 42F3 a7884a
        LDA    ,Y                       ; 42F6 a6a4  highest digits
        ADCA   <$49,X                   ; 42F8 a98849  plus carry
        DAA                             ; 42FB 19
        STA    <$49,X                   ; 42FC a78849
        BCC    b0_loc_430E              ; 42FF 240d  carry = more than 999999
        LDA    #$99                     ; 4301 8699  stop at 999990. Not reached in play; works when the score is forced to 999800
        STA    <$49,X                   ; 4303 a78849
        STA    <$4A,X                   ; 4306 a7884a  the lower digits too
        LDA    #$90                     ; 4309 8690
        STA    <$4B,X                   ; 430B a7884b
b0_loc_430E
        LDA    <in_game                 ; 430E 9626  always true here, tested at $42D5 already
        LBEQ   b0_loc_43B1              ; 4310 1027009d
        CLRA                            ; 4314 4f
        JSR    far_print_number_fc78    ; 4315 bdfc78  number field 0 = score of player 1 (b5:64C7); both scores are printed whoever scored
        LDA    #$05                     ; 4318 8605
        JSR    far_print_number_fc78    ; 431A bdfc78  number field 5 = score of player 2
        LDA    IO_DSW1                  ; 431D b63804  bonus life setting 0-3 = DSW1 b5/b4 inverted
        COMA                            ; 4320 43
        ANDA   #$30                     ; 4321 8430  two bits of the switch
        LSRA                            ; 4323 44  to b1-b0
        LSRA                            ; 4324 44
        LSRA                            ; 4325 44
        LSRA                            ; 4326 44
        TST    <$4D,X                   ; 4327 6d884d  +$4D = extra lives given so far
        BNE    b0_loc_4335              ; 432A 2609  at least one was given already
        LSLA                            ; 432C 48  no extra life yet: limit = entry of bonus_first_tbl
        LDY    #bonus_first_tbl         ; 432D 108e43b3
        LDD    A,Y                      ; 4331 eca6  falls to the comparison with D = limit
        BRA    b0_loc_436B              ; 4333 2036  D = upper two BCD bytes of the limit
b0_loc_4335
        TFR    A,B                      ; 4335 1f89  second and later extra lives (a score above 90000 or 120000)
        BITB   #$02                     ; 4337 c502  settings 2 and 3 give one extra life only
        BEQ    b0_loc_4342              ; 4339 2707  settings 0 and 1 go on without end
        LDA    <$4D,X                   ; 433B a6884d  settings 2 and 3 only (not the delivered switches, so not executed in the recorded play)
        CMPA   #$01                     ; 433E 8101  one was given: done
        BCC    b0_loc_4391              ; 4340 244f  no further life
b0_loc_4342
        LDY    #bonus_step_tbl          ; 4342 108e43bb  Y = step for the setting
        LEAY   A,Y                      ; 4346 31a6
        LEAS   <<-3,S                   ; 4348 327d  work area: 0 = counter, 1-2 = limit
        LDA    <$4D,X                   ; 434A a6884d
        STA    ,S                       ; 434D a7e4  counter = lives given
        LSLB                            ; 434F 58  word index for the first limit
        PSHS   Y                        ; 4350 3420
        LDY    #bonus_first_tbl         ; 4352 108e43b3
        LDD    B,Y                      ; 4356 eca5  D = first limit
        PULS   Y                        ; 4358 3520
        STD    <<1,S                    ; 435A ed61
b0_loc_435C
        LDA    <<1,S                    ; 435C a661  next limit = first limit + step * lives given; the carry of the top byte is lost, so from 990000 points on (setting 1: 920000) every score gives a life (original bug)
        ADDA   ,Y                       ; 435E aba4  only the top byte grows
        DAA                             ; 4360 19
        STA    <<1,S                    ; 4361 a761
        DEC    ,S                       ; 4363 6ae4  once per life given
        BNE    b0_loc_435C              ; 4365 26f5  next step
        LDD    <<1,S                    ; 4367 ec61  D = limit
        LEAS   <<3,S                    ; 4369 3263
b0_loc_436B
        LEAS   <<-2,S                   ; 436B 327e
        STD    ,S                       ; 436D ede4
        LDD    <$49,X                   ; 436F ec8849  upper four digits of the score
        CMPD   ,S                       ; 4372 10a3e4  score against limit, without the lowest two digits
        LEAS   <<2,S                    ; 4375 3262
        BCS    b0_loc_4391              ; 4377 2518  limit not reached
        LDA    <$48,X                   ; 4379 a68848  +$48 = spare lives, BCD
        ADDA   #$01                     ; 437C 8b01
        DAA                             ; 437E 19  BCD
        BCC    b0_loc_4383              ; 437F 2402
        LDA    #$99                     ; 4381 8699  at most 99 lives; also keeps the setting "endless" ($99) as it is
b0_loc_4383
        STA    <$48,X                   ; 4383 a78848
        INC    <$4D,X                   ; 4386 6c884d  one more extra life given (reset at the start of a game, $8233)
        LDA    #$04                     ; 4389 8604  sound 4: extra life
        JSR    sound_play               ; 438B bd44cd
        JSR    far_hud_draw_lives       ; 438E bdfa70  redraw the lives
b0_loc_4391
        LDA    <hiscore_low             ; 4391 9625  compare with the high score, 3 bytes, lowest first
        SUBA   <$4B,X                   ; 4393 a0884b
        LDA    <hiscore_mid             ; 4396 9624  borrow goes on
        SBCA   <$4A,X                   ; 4398 a2884a
        LDA    <hiscore                 ; 439B 9623
        SBCA   <$49,X                   ; 439D a28849  carry set = the score is higher
        BCC    b0_loc_43B1              ; 43A0 240f  not better
        LDD    <$49,X                   ; 43A2 ec8849  new high score
        STD    <hiscore                 ; 43A5 dd23
        LDA    <$4B,X                   ; 43A7 a6884b
        STA    <hiscore_low             ; 43AA 9725
        LDA    #$01                     ; 43AC 8601
        JSR    far_print_number_fc78    ; 43AE bdfc78  number field 1 = high score
b0_loc_43B1
        PULS   CC,A,B,X,Y,U,PC          ; 43B1 35f7

* Upper two BCD bytes of the first extra life limit by setting: 30000, 40000, 20000, 40000
bonus_first_tbl
        FDB    $0300,$0400,$0200,$0400  ; 43B3  DSW1 b5/b4 = 11 (delivered setting), 10, 01, 00

* Distance to the next extra life in 10000 points: 60000 for setting 0, 80000 for setting 1; the last two are never used
bonus_step_tbl
        FCB    $06,$08,$08,$08          ; 43BB

* Points, 3 BCD bytes per entry, 46 entries. Entries 0-$2A are a scale, the last four fill gaps of it.
score_tbl
        FCB    $00,$00,$00              ; 43BF  $00: no points
        FCB    $00,$00,$10              ; 43C2
        FCB    $00,$00,$20              ; 43C5
        FCB    $00,$00,$30              ; 43C8
        FCB    $00,$00,$40              ; 43CB
        FCB    $00,$00,$50              ; 43CE  $05: 50 (punch, throw, knee)
        FCB    $00,$00,$60              ; 43D1
        FCB    $00,$00,$70              ; 43D4
        FCB    $00,$00,$80              ; 43D7
        FCB    $00,$00,$90              ; 43DA
        FCB    $00,$01,$00              ; 43DD  $0A: 100
        FCB    $00,$02,$00              ; 43E0  $0B: 200
        FCB    $00,$03,$00              ; 43E3  $0C: 300
        FCB    $00,$04,$00              ; 43E6
        FCB    $00,$05,$00              ; 43E9
        FCB    $00,$06,$00              ; 43EC
        FCB    $00,$07,$00              ; 43EF
        FCB    $00,$08,$00              ; 43F2
        FCB    $00,$09,$00              ; 43F5
        FCB    $00,$10,$00              ; 43F8
        FCB    $00,$20,$00              ; 43FB
        FCB    $00,$30,$00              ; 43FE  $15: 3000, bonus for mission 0
        FCB    $00,$40,$00              ; 4401
        FCB    $00,$50,$00              ; 4404  $17: 5000, bonus for mission 1
        FCB    $00,$60,$00              ; 4407
        FCB    $00,$70,$00              ; 440A
        FCB    $00,$80,$00              ; 440D  $1A: 8000, bonus for mission 2
        FCB    $00,$90,$00              ; 4410
        FCB    $01,$00,$00              ; 4413
        FCB    $02,$00,$00              ; 4416
        FCB    $03,$00,$00              ; 4419
        FCB    $04,$00,$00              ; 441C
        FCB    $05,$00,$00              ; 441F
        FCB    $06,$00,$00              ; 4422
        FCB    $07,$00,$00              ; 4425
        FCB    $08,$00,$00              ; 4428
        FCB    $09,$00,$00              ; 442B
        FCB    $10,$00,$00              ; 442E
        FCB    $20,$00,$00              ; 4431
        FCB    $30,$00,$00              ; 4434
        FCB    $40,$00,$00              ; 4437  $28: 400000
        FCB    $00,$01,$50              ; 443A  $29: 150
        FCB    $00,$15,$00              ; 443D  $2A: 1500
        FCB    $50,$00,$00              ; 4440  $2B: 500000
        FCB    $00,$01,$20              ; 4443  $2C: 120
        FCB    $00,$01,$80              ; 4446  $2D: 180

* Read the controls of the current player. In: X = player, cur_player. Out: A = buttons, 1 = pressed: b0 down, b1 up, b2 left, b3 right,
* b4 and b5 = button 1 and 2, b6 = button 3. In attract mode the input is replayed from the recording in bank 1 ($7000):
* +$5A = input, +$5C = frames left. Changes B and Y.
input_read
        LDA    <in_game                 ; 4449 9626
        BNE    b0_loc_445E              ; 444B 2611  a game is running: read the hardware
        LDA    <$5C,X                   ; 444D a6885c  frames the recorded input still lasts
        BEQ    b0_loc_4457              ; 4450 2705  last frame of the pair is over
        DEC    <$5C,X                   ; 4452 6a885c  same input for one more frame
        BRA    b0_loc_445A              ; 4455 2003
b0_loc_4457
        LBSR   far_demo_input_read      ; 4457 17b646  used up: fetch the next recorded pair (input, frames)
b0_loc_445A
        LDA    <$5A,X                   ; 445A a6885a
        RTS                             ; 445D 39
b0_loc_445E
        LDY    #IO_P1                   ; 445E 108e3800  $3800 = player 1, $3801 = player 2
        LDB    <cur_player              ; 4462 d62a  0 or 1
        LDA    B,Y                      ; 4464 a6a5  port of this player
        COMA                            ; 4466 43  switches are 0 when pressed
        ANDA   #$3F                     ; 4467 843f  b7/b6 are the start and coin switches
        TFR    A,B                      ; 4469 1f89  b4/b5 = buttons 1 and 2
        ANDA   #$30                     ; 446B 8430  buttons 1 and 2 stay at b4 and b5
        PSHS   A                        ; 446D 3402  buttons wait on the stack
        CLRA                            ; 446F 4f  the port has b0 right ... b3 down: reverse the four direction bits
        LSRB                            ; 4470 54  lowest bit out, in at the top of A: four times
        ROLA                            ; 4471 49
        LSRB                            ; 4472 54
        ROLA                            ; 4473 49
        LSRB                            ; 4474 54
        ROLA                            ; 4475 49
        LSRB                            ; 4476 54
        ROLA                            ; 4477 49
        ORA    ,S                       ; 4478 aae4  A = buttons and directions
        STA    ,S                       ; 447A a7e4
        LDA    IO_EXTRA                 ; 447C b63802  button 3 of both players is on a port of its own
        COMA                            ; 447F 43
        ANDA   #$06                     ; 4480 8406  b1 = player 1, b2 = player 2
        LSRA                            ; 4482 44  two shifts right through the carry and two rotations bring b1 to b6 ...
        LSRA                            ; 4483 44
        RORA                            ; 4484 46
        RORA                            ; 4485 46
        TST    <cur_player              ; 4486 0d2a  ... player 2 (b2) needs one more shift
        BEQ    b0_loc_448B              ; 4488 2701  player 1: done
        RORA                            ; 448A 46
b0_loc_448B
        ANDA   #$40                     ; 448B 8440  b6 = button 3
        ORA    ,S                       ; 448D aae4
        LEAS   <<1,S                    ; 448F 3261
        RTS                             ; 4491 39

* Never executed, no caller. Recorder for the attract mode input: A = input of this frame, X = player; run length coded into the table in bank 1,
* which was RAM in the development system and is ROM here. +$5A = input, +$5B = input being counted, +$5C = its extra frames, +$33:+$5D = write index.
input_record
        STA    <$5A,X                   ; 4492 a7885a
        CMPA   <$5B,X                   ; 4495 a1885b  still the same input: count
        BNE    b0_loc_44A8              ; 4498 260e  the input has changed
        INC    <$5C,X                   ; 449A 6c885c  one frame longer
        LDA    <$5C,X                   ; 449D a6885c
        CMPA   #$FF                     ; 44A0 81ff  255 frames are the longest run
        BEQ    b0_loc_44A8              ; 44A2 2704
b0_loc_44A4
        LDA    <$5A,X                   ; 44A4 a6885a
        RTS                             ; 44A7 39
b0_loc_44A8
        LBSR   far_demo_input_write     ; 44A8 17b60d  input changed or run full: store the pair
        CLR    <$5C,X                   ; 44AB 6f885c  start counting the new input
        LDA    <$5A,X                   ; 44AE a6885a
        STA    <$5B,X                   ; 44B1 a7885b  becomes the input to count
        LDB    <$5D,X                   ; 44B4 e6885d  next pair, 16 bit index in two separate bytes
        ADDB   #$01                     ; 44B7 cb01
        STB    <$5D,X                   ; 44B9 e7885d
        LDA    <$33,X                   ; 44BC a68833
        ADCA   #$00                     ; 44BF 8900
        STA    <$33,X                   ; 44C1 a78833  A = high byte, B = low byte of the index
        CMPD   #$0400                   ; 44C4 10830400  $400 pairs recorded
        BCS    b0_loc_44A4              ; 44C8 25da  room left
b0_loc_44CA
        JMP    b0_loc_44CA              ; 44CA 7e44ca  recording full: stop here for ever

* Send a sound code to the sound CPU. In: A = code. Changes B. In attract mode silent unless the demo sound switch (DSW1 b2) is on.
sound_play
        LDB    <in_game                 ; 44CD d626
        BNE    b0_loc_44D8              ; 44CF 2607  a game is running: always
        LDB    IO_DSW1                  ; 44D1 f63804  bit 2 of the second switch bank
        ANDB   #$04                     ; 44D4 c404  switch on = 0 = no sound in the demo
        BEQ    b0_loc_44DB              ; 44D6 2703  demo without sound: drop the code
b0_loc_44D8
        STA    IO_SOUNDLATCH            ; 44D8 b7380e  raises the interrupt of the sound CPU
b0_loc_44DB
        RTS                             ; 44DB 39

* Queue a palette change; the NMI handler writes it in the next vertical blank. In: tmp0 = pointer to the colours (words $0GRB), tmp2 = b0-1 group
* (0 sprites, 1 background, 2 text), b7 = whole row of 16, tmp3 = row, tmp4 = colour inside the row (single colour only).
* A full queue (16 entries) drops the request without a sign. All registers kept.
palette_queue_add
        PSHS   U,Y,X,B,A                ; 44DC 3476
        LEAS   <<-8,S                   ; 44DE 3278
        LDX    <tmp0                    ; 44E0 9e00  X = source colours
        LDA    <tmp2                    ; 44E2 9602
        ANDA   #$03                     ; 44E4 8403  b0-1 = group
        LDY    #palette_group_tbl       ; 44E6 108e4560  start address of the group
        LSLA                            ; 44EA 48
        LDY    A,Y                      ; 44EB 10aea6  palette address of the group
        TFR    Y,U                      ; 44EE 1f23  U = palette address, built up below
        TST    <tmp2                    ; 44F0 0d02  whole row or single colour
        BMI    b0_loc_4528              ; 44F2 2b34  b7 set: 16 colours
        LDA    pal_queue_n              ; 44F4 b60bc0
        CMPA   #$10                     ; 44F7 8110  16 entries at most
        LBCC   b0_loc_455C              ; 44F9 1024005f  full: drop it
        INC    pal_queue_n              ; 44FD 7c0bc0  count first, fill in later: safe, the NMI handler copies only when the main loop waits for it
        LDB    #$04                     ; 4500 c604  4 bytes per entry: address, two colour bytes
        MUL                             ; 4502 3d  Y = free entry
        LDY    #pal_queue               ; 4503 108e0b80
        LEAY   D,Y                      ; 4507 31ab
        LDA    <tmp3                    ; 4509 9603  row * 16 + colour number
        LDB    #$10                     ; 450B c610
        MUL                             ; 450D 3d
        LEAU   D,U                      ; 450E 33cb
        LDA    <tmp4                    ; 4510 9604
        LEAU   A,U                      ; 4512 33c6  U = palette address of the colour
        STU    ,Y++                     ; 4514 efa1  address of the first palette plane
        LDD    ,X++                     ; 4516 ec81  D = $0G,$RB
        PSHS   B                        ; 4518 3404  B = $RB, kept for the second plane: blue in b0-3, the rest is ignored by the hardware
        LSLB                            ; 451A 58  shift by 4: A = $GR, the first plane
        ROLA                            ; 451B 49
        LSLB                            ; 451C 58
        ROLA                            ; 451D 49
        LSLB                            ; 451E 58
        ROLA                            ; 451F 49
        LSLB                            ; 4520 58
        ROLA                            ; 4521 49
        PULS   B                        ; 4522 3504
        STD    ,Y                       ; 4524 eda4  both bytes ready for the two planes
        BRA    b0_loc_455C              ; 4526 2034
b0_loc_4528
        LDA    pal_queue16_n            ; 4528 b60de1  whole row of 16 colours
        CMPA   #$10                     ; 452B 8110
        BCC    b0_loc_455C              ; 452D 242d  full: drop it
        INC    pal_queue16_n            ; 452F 7c0de1  as above
        LDB    #$22                     ; 4532 c622  $22 bytes per entry: address and 16 colours
        MUL                             ; 4534 3d  Y = free entry
        LDY    #pal_queue16             ; 4535 108e0bc1
        LEAY   D,Y                      ; 4539 31ab
        LDA    <tmp3                    ; 453B 9603  row * 16
        LDB    #$10                     ; 453D c610
        MUL                             ; 453F 3d
        LEAU   D,U                      ; 4540 33cb
        STU    ,Y++                     ; 4542 efa1  address of the first colour of the row
        LDA    #$10                     ; 4544 8610  16 colours
        STA    <<2,S                    ; 4546 a762
b0_loc_4548
        LDD    ,X++                     ; 4548 ec81  next colour of the source
        PSHS   B                        ; 454A 3404  as at $4518
        LSLB                            ; 454C 58
        ROLA                            ; 454D 49
        LSLB                            ; 454E 58
        ROLA                            ; 454F 49  high plane keeps $RB, low plane gets $GR
        LSLB                            ; 4550 58
        ROLA                            ; 4551 49
        LSLB                            ; 4552 58
        ROLA                            ; 4553 49
        PULS   B                        ; 4554 3504
        STD    ,Y++                     ; 4556 eda1  first plane, second plane
        DEC    <<2,S                    ; 4558 6a62
        BNE    b0_loc_4548              ; 455A 26ec  16 times
b0_loc_455C
        LEAS   <<8,S                    ; 455C 3268
        PULS   A,B,X,Y,U,PC             ; 455E 35f6

* Palette RAM start by group: 0 = sprites, 1 = background, 2 = text
palette_group_tbl
        FDB    $1080,$1100,$1000        ; 4560

* Write both palette queues into the palette RAM, last entry first, and empty them. Called by the NMI handler during vertical blank.
palette_queue_flush
        PSHS   U,Y,X,B,A                ; 4566 3476
b0_loc_4568
        LDA    pal_queue_n              ; 4568 b60bc0  single colours first
        BEQ    b0_loc_4588              ; 456B 271b  no single colours left
        LDX    #pal_queue               ; 456D 8e0b80
        LDB    #$04                     ; 4570 c604  entry number queue length - 1
        DECA                            ; 4572 4a
        MUL                             ; 4573 3d
        LEAX   D,X                      ; 4574 308b  X = last entry
        LDY    ,X++                     ; 4576 10ae81  Y = address in the first plane
        LDA    ,X+                      ; 4579 a680  green and red
        STA    ,Y                       ; 457B a7a4
        LDA    ,X+                      ; 457D a680  blue
        STA    >pal_offset,Y            ; 457F a7a90200  second plane, $200 higher
        DEC    pal_queue_n              ; 4583 7a0bc0  until the queue is empty
        BRA    b0_loc_4568              ; 4586 20e0
b0_loc_4588
        LDA    pal_queue16_n            ; 4588 b60de1  then the whole rows
        BEQ    b0_loc_45AF              ; 458B 2722  no rows left
        LDX    #pal_queue16             ; 458D 8e0bc1
        LDB    #$22                     ; 4590 c622  $22 bytes per entry
        DECA                            ; 4592 4a
        MUL                             ; 4593 3d
        LEAX   D,X                      ; 4594 308b  X = last entry
        LDY    ,X++                     ; 4596 10ae81  address of the row
        LDB    #$10                     ; 4599 c610  16 colours
b0_loc_459B
        LDA    ,X+                      ; 459B a680  as above, for each colour
        STA    ,Y                       ; 459D a7a4
        LDA    ,X+                      ; 459F a680
        STA    >pal_offset,Y            ; 45A1 a7a90200
        LEAY   <<1,Y                    ; 45A5 3121  next colour
        DECB                            ; 45A7 5a
        BNE    b0_loc_459B              ; 45A8 26f1
        DEC    pal_queue16_n            ; 45AA 7a0de1  until the queue is empty
        BRA    b0_loc_4588              ; 45AD 20d9
b0_loc_45AF
        PULS   A,B,X,Y,U,PC             ; 45AF 35f6

* Pseudo random number. Out: A = value 0-255, other registers kept; steps rng_0-rng_3 four times. Also called with every read of a joystick ($8B8F),
* so the sequence depends on the number of frames played.
random  PSHS   DP,B                     ; 45B1 340c
        CLRA                            ; 45B3 4f  also clears the carry that goes into the first rotation
        TFR    A,DP                     ; 45B4 1f8b
        LDB    #$04                     ; 45B6 c604  four steps
        INC    <rng_0                   ; 45B8 0c43  two bytes are counted, so the generator cannot stick at zero
        INC    <rng_2                   ; 45BA 0c45
b0_loc_45BC
        ROR    <rng_1                   ; 45BC 0644  24 bit shift through rng_1, rng_2, rng_3 with the carry of the step before
        ROR    <rng_2                   ; 45BE 0645
        ROR    <rng_3                   ; 45C0 0646
        BCS    b0_loc_45CA              ; 45C2 2506  bit 1 fell out: next step, it goes in again at the top
        LDA    <rng_2                   ; 45C4 9645  bit 0: mix in the counter byte
        ADCA   <rng_0                   ; 45C6 9943
        STA    <rng_2                   ; 45C8 9745
b0_loc_45CA
        DECB                            ; 45CA 5a
        BNE    b0_loc_45BC              ; 45CB 26ef  carry is kept for the next rotation
        LDA    <rng_1                   ; 45CD 9644  the result is the sum of all three bytes
        ADCA   <rng_3                   ; 45CF 9946
        STA    <rng_3                   ; 45D1 9746  the state changes with the result
        ADCA   <rng_2                   ; 45D3 9945  A = rng_1 + rng_3 + rng_2 with carries
        PULS   B,DP,PC                  ; 45D5 358c

* Distances between two objects. In: X = object, tmp0 (word) = other object. Out: tmp1 (word) = |dX|, tmp3 (word) = |dY|,
* tmp0 (byte) = signs: b0 = the other one is further left, b1 = nearer to the viewer (smaller Y). All registers kept.
object_delta_xy
        PSHS   U,Y,X,DP,B,A             ; 45D7 347e
        LDY    <tmp0                    ; 45D9 109e00
        CLR    <tmp0                    ; 45DC 0f00  the byte becomes the result
        LDD    <<6,Y                    ; 45DE ec26  other Y - own Y
        SUBD   <<6,X                    ; 45E0 a306
        STD    <tmp3                    ; 45E2 dd03
        BPL    b0_loc_45F3              ; 45E4 2a0d  the other one is further away or at the same depth
        LDA    <tmp0                    ; 45E6 9600  negative: note it and make it positive
        ORA    #$02                     ; 45E8 8a02
        STA    <tmp0                    ; 45EA 9700
        LDD    #$0000                   ; 45EC cc0000
        SUBD   <tmp3                    ; 45EF 9303
        STD    <tmp3                    ; 45F1 dd03  distance
b0_loc_45F3
        LDD    <<4,Y                    ; 45F3 ec24  other X - own X
        SUBD   <<4,X                    ; 45F5 a304
        STD    <tmp1                    ; 45F7 dd01
        BPL    b0_loc_4608              ; 45F9 2a0d  the other one is to the right or level
        LDA    <tmp0                    ; 45FB 9600  negative: note it and make it positive
        ORA    #$01                     ; 45FD 8a01
        STA    <tmp0                    ; 45FF 9700
        LDD    #$0000                   ; 4601 cc0000
        SUBD   <tmp1                    ; 4604 9301
        STD    <tmp1                    ; 4606 dd01  distance
b0_loc_4608
        PULS   A,B,DP,X,Y,U,PC          ; 4608 35fe

* Never executed, no caller. As object_delta_xy, also with tmp5 (word) = |dZ| and b2 = the other one is lower.
object_delta_xyz
        PSHS   U,Y,X,DP,B,A             ; 460A 347e
        LDY    <tmp0                    ; 460C 109e00  Y = other object
        CLR    <tmp0                    ; 460F 0f00
        LDD    <<6,Y                    ; 4611 ec26  other Y - own Y
        SUBD   <<6,X                    ; 4613 a306
        STD    <tmp3                    ; 4615 dd03
        BPL    b0_loc_4626              ; 4617 2a0d  positive
        LDA    <tmp0                    ; 4619 9600  negative: note it and make it positive
        ORA    #$02                     ; 461B 8a02
        STA    <tmp0                    ; 461D 9700
        LDD    #$0000                   ; 461F cc0000
        SUBD   <tmp3                    ; 4622 9303
        STD    <tmp3                    ; 4624 dd03
b0_loc_4626
        LDD    <<4,Y                    ; 4626 ec24  other X - own X
        SUBD   <<4,X                    ; 4628 a304
        STD    <tmp1                    ; 462A dd01
        BPL    b0_loc_463B              ; 462C 2a0d  positive
        LDA    <tmp0                    ; 462E 9600  negative: note it and make it positive
        ORA    #$01                     ; 4630 8a01
        STA    <tmp0                    ; 4632 9700
        LDD    #$0000                   ; 4634 cc0000
        SUBD   <tmp1                    ; 4637 9301
        STD    <tmp1                    ; 4639 dd01
b0_loc_463B
        LDD    <<8,Y                    ; 463B ec28  other Z - own Z
        SUBD   <<8,X                    ; 463D a308
        STD    <tmp5                    ; 463F dd05
        BPL    b0_loc_4650              ; 4641 2a0d  the other one is higher or level
        LDA    <tmp0                    ; 4643 9600  negative: note it and make it positive
        ORA    #$04                     ; 4645 8a04
        STA    <tmp0                    ; 4647 9700
        LDD    #$0000                   ; 4649 cc0000
        SUBD   <tmp5                    ; 464C 9305
        STD    <tmp5                    ; 464E dd05
b0_loc_4650
        PULS   A,B,DP,X,Y,U,PC          ; 4650 35fe

* Never executed; only the unused stub $FE83 leads here. Works out the angle from X to the object in tmp0 by a division, but the final PULS restores A,
* so only the carry survives (set = X is off screen).
object_angle_old
        PSHS   U,Y,X,DP,B,A             ; 4652 347e
        LEAS   <<-$0F,S                 ; 4654 3271
        JSR    object_delta_xy          ; 4656 bd45d7  tmp1 = |dX|, tmp3 = |dY|, tmp0 = signs = quadrant
        JSR    object_on_screen         ; 4659 bd46a3  off screen test
        BCS    b0_loc_469B              ; 465C 253d  off screen: no angle
        LDB    <tmp2                    ; 465E d602
        TST    <tmp1                    ; 4660 0d01  distances are limited to 255
        BEQ    b0_loc_4666              ; 4662 2702  |dX| below 256
        LDB    #$FF                     ; 4664 c6ff
b0_loc_4666
        CLRA                            ; 4666 4f  distances are limited to 255
        STD    ,S                       ; 4667 ede4
        LDB    <tmp4                    ; 4669 d604  the same for |dY|
        TST    <tmp3                    ; 466B 0d03
        BEQ    b0_loc_4671              ; 466D 2702  |dY| below 256
        LDB    #$FF                     ; 466F c6ff
b0_loc_4671
        CLRA                            ; 4671 4f
        STD    <<2,S                    ; 4672 ed62
        ADDD   ,S                       ; 4674 e3e4  |dX| + |dY|
        STD    <<4,S                    ; 4676 ed64
        LDB    <<1,S                    ; 4678 e661  same signs: use |dX|, different signs: |dY|
        LDA    <tmp0                    ; 467A 9600
        BEQ    b0_loc_4684              ; 467C 2706  quadrant 0
        CMPA   #$03                     ; 467E 8103
        BEQ    b0_loc_4684              ; 4680 2702  quadrant 3
        LDB    <<3,S                    ; 4682 e663
b0_loc_4684
        LDA    #$40                     ; 4684 8640  angle inside the quadrant = $40 * distance / sum
        MUL                             ; 4686 3d
        LDY    <<4,S                    ; 4687 10ae64
        JSR    div16                    ; 468A bd48b1
        STD    <<4,S                    ; 468D ed64
        LDY    #angle_quadrant_tbl      ; 468F 108e469f  start angle of the quadrant
        LDA    <tmp0                    ; 4693 9600
        LDA    A,Y                      ; 4695 a6a6
        ADDA   <<5,S                    ; 4697 ab65  A = angle, lost at the PULS below
        ANDCC  #$FE                     ; 4699 1cfe  carry clear = result valid
b0_loc_469B
        LEAS   <<$0F,S                  ; 469B 326f
        PULS   A,B,DP,X,Y,U,PC          ; 469D 35fe

* Start angle by signs: b0 = left, b1 = towards the viewer
angle_quadrant_tbl
        FCB    $00,$40,$C0,$80          ; 469F

* Is the object in the picture? In: X = object. Out: carry clear = the point (X, Y+Z) is in the view or at most $20 pixels outside, carry set = further away.
* Changes D. An X between -$120 and -$21 counts as visible whatever the camera shows (only possible at the start of mission 0).
object_on_screen
        LEAS   <<-4,S                   ; 46A3 327c
        LDD    <<4,X                    ; 46A5 ec04  0,S = X
        STD    ,S                       ; 46A7 ede4
        LDD    <<6,X                    ; 46A9 ec06  2,S = Y + Z = height in the picture
        ADDD   <<8,X                    ; 46AB e308
        STD    <<2,S                    ; 46AD ed62
        LDD    ,S                       ; 46AF ece4
        ADDD   #$0020                   ; 46B1 c30020  $20 pixels of margin
        CMPA   #$FF                     ; 46B4 81ff  slightly negative position: counts as visible (the compare leaves the carry clear)
        BEQ    b0_loc_46DD              ; 46B6 2725  done, visible
        CMPD   <cam_x                   ; 46B8 10933c  left edge of the view
        BCS    b0_loc_46DD              ; 46BB 2520  carry set = left of the picture
        LDD    <cam_x                   ; 46BD dc3c
        ADDD   #$0120                   ; 46BF c30120  view width 256 + margin
        CMPD   ,S                       ; 46C2 10a3e4  right edge
        BCS    b0_loc_46DD              ; 46C5 2516  carry set = right of the picture
        LDD    <<2,S                    ; 46C7 ec62  the same for the height
        ADDD   #$0020                   ; 46C9 c30020
        CMPA   #$FF                     ; 46CC 81ff
        BEQ    b0_loc_46DD              ; 46CE 270d  slightly below 0: visible
        CMPD   <cam_y                   ; 46D0 10933f  below the picture
        BCS    b0_loc_46DD              ; 46D3 2508
        LDD    <cam_y                   ; 46D5 dc3f
        ADDD   #$0120                   ; 46D7 c30120  view height + margin
        CMPD   <<2,S                    ; 46DA 10a362  above the picture; the carry of this compare is the result
b0_loc_46DD
        LEAS   <<4,S                    ; 46DD 3264
        RTS                             ; 46DF 39

* Direction to another object in 8 steps. In: X = object, tmp0 (word) = other object. Out: A = $20 * step: 0 = away (+Y), $40 = right, $80 = to the viewer,
* $C0 = left; tmp1, tmp3 = distances. Other registers kept.
object_direction8
        PSHS   Y,X,B                    ; 46E0 3434
        LEAS   <<-5,S                   ; 46E2 327b
        JSR    object_delta_xy          ; 46E4 bd45d7  tmp1 = |dX|, tmp3 = |dY|, tmp0 = signs
        LDA    <tmp0                    ; 46E7 9600
        TFR    A,B                      ; 46E9 1f89
        LSLA                            ; 46EB 48
        LSLA                            ; 46EC 48
        LSLA                            ; 46ED 48
        ANDA   #$08                     ; 46EE 8408  b3 = the other one is to the left
        STA    <tmp0                    ; 46F0 9700
        LSLB                            ; 46F2 58  b1 of the signs to b2
        ANDB   #$04                     ; 46F3 c404  b2 = it is nearer to the viewer
        ORB    <tmp0                    ; 46F5 da00
        STB    <tmp0                    ; 46F7 d700  index so far: signs in b3-2
        LDD    <tmp1                    ; 46F9 dc01
        CMPD   <tmp3                    ; 46FB 109303  b0-1: 0 mostly Y, 1 and 3 diagonal, 2 mostly X
        BCS    b0_loc_470F              ; 46FE 250f  |dY| is larger
        INC    <tmp0                    ; 4700 0c00  |dX| is the larger one or equal: class 2
        INC    <tmp0                    ; 4702 0c00
        LSRA                            ; 4704 44  |dX| / 2
        RORB                            ; 4705 56
        CMPD   <tmp3                    ; 4706 109303  diagonal when the smaller distance is more than half of the larger one
        BCC    b0_loc_471A              ; 4709 240f  |dY| is at most half: straight
        INC    <tmp0                    ; 470B 0c00  class 3
        BRA    b0_loc_471A              ; 470D 200b
b0_loc_470F
        LDD    <tmp3                    ; 470F dc03  |dY| is larger
        LSRA                            ; 4711 44  |dY| / 2
        RORB                            ; 4712 56
        CMPD   <tmp1                    ; 4713 109301  at most half of it to the side: straight
        BCC    b0_loc_471A              ; 4716 2402  |dX| is at most half: straight
        INC    <tmp0                    ; 4718 0c00  class 1: diagonal
b0_loc_471A
        LDY    #direction8_tbl          ; 471A 108e4726  signs and class to direction
        LDB    <tmp0                    ; 471E d600
        LDA    B,Y                      ; 4720 a6a5  A = direction
        LEAS   <<5,S                    ; 4722 3265
        PULS   B,X,Y,PC                 ; 4724 35b4

* Index: b3 = to the left, b2 = towards the viewer, b0-1 = class: 0 mostly Y, 1 and 3 diagonal, 2 mostly X
direction8_tbl
        FCB    $00,$20,$40,$20          ; 4726  right, away
        FCB    $80,$60,$40,$60          ; 472A  right, towards the viewer
        FCB    $00,$E0,$C0,$E0          ; 472E  left, away
        FCB    $80,$A0,$C0,$A0          ; 4732  left, towards the viewer

* Never executed; only the unused stub $FEBC leads here, the game uses b1:4100. Older way to queue an object for drawing: copies 8 bytes
* (type, pose, X, Y, Z) to $0281 and lists the copy at $0381. Limit 16 objects, pose $7F = invisible. In: X = object.
draw_list_add_old
        PSHS   U,Y,B,A                  ; 4736 3466
        LEAS   <<-1,S                   ; 4738 327f
        LDU    <$2D,X                   ; 473A ee882d  partner in a hold
        LDA    <<2,X                    ; 473D a602  b7 of the pose is the facing
        ANDA   #$7F                     ; 473F 847f
        CMPA   #$7F                     ; 4741 817f
        LBEQ   b0_loc_47C6              ; 4743 1027007f  invisible: do not list
        LDY    #draw_copy_old           ; 4747 108e0281
        LDA    draw_list_n              ; 474B b603a1
        CMPA   #$10                     ; 474E 8110  the counter counts entries here, bytes in b1:4100
        LBCC   b0_loc_47C6              ; 4750 10240072  list full
        LDB    #$08                     ; 4754 c608  8 bytes per copy
        MUL                             ; 4756 3d
        LEAY   D,Y                      ; 4757 31ab
        LDA    <$16,X                   ; 4759 a68816
        ANDA   #$06                     ; 475C 8406  b1/b2 set: type or pose come from the partner, as at b1:4176
        BEQ    b0_loc_476C              ; 475E 270c  alone
        LDB    <<1,U                    ; 4760 e641  type of the partner
        STB    ,Y                       ; 4762 e7a4
        ANDA   #$02                     ; 4764 8402  b1 set: the pose too
        BEQ    b0_loc_4770              ; 4766 2708  only the type
        LDA    <<2,U                    ; 4768 a642
        BRA    b0_loc_4772              ; 476A 2006
b0_loc_476C
        LDA    <<1,X                    ; 476C a601  own type
        STA    ,Y                       ; 476E a7a4
b0_loc_4770
        LDA    <<2,X                    ; 4770 a602  own pose
b0_loc_4772
        STA    <<1,Y                    ; 4772 a721  pose
        LDD    <<4,X                    ; 4774 ec04  position X, Y, Z
        STD    <<2,Y                    ; 4776 ed22
        LDD    <<6,X                    ; 4778 ec06
        STD    <<4,Y                    ; 477A ed24
        LDD    <<8,X                    ; 477C ec08
        STD    <<6,Y                    ; 477E ed26
        LDA    <$1B,X                   ; 4780 a6881b  states 6, 8 and $0A are holds: the picture shows a pair
        ANDA   #$3F                     ; 4783 843f
        CMPA   #$06                     ; 4785 8106
        BEQ    b0_loc_479F              ; 4787 2716  hold
        CMPA   #$0A                     ; 4789 810a
        BEQ    b0_loc_479F              ; 478B 2712
        CMPA   #$08                     ; 478D 8108
        BEQ    b0_loc_479F              ; 478F 270e
        LDA    #$07                     ; 4791 8607
        BNE    b0_loc_47B7              ; 4793 2622  always taken, the next lines are dead; b1:41A2 has the working test for state 7
        LDA    <<1,X                    ; 4795 a601  state 7 of types 4-7 (dead code)
        CMPA   #$04                     ; 4797 8104
        BCS    b0_loc_47B7              ; 4799 251c
        CMPA   #$08                     ; 479B 8108
        BCC    b0_loc_47B7              ; 479D 2418
b0_loc_479F
        LDA    <<1,X                    ; 479F a601  find the player of the pair
        CMPA   #$02                     ; 47A1 8102
        BCS    b0_loc_47AD              ; 47A3 2508  the object itself is a player
        LDA    <<1,U                    ; 47A5 a641  an enemy: its partner must be player 2
        CMPA   #$01                     ; 47A7 8101
        BNE    b0_loc_47B7              ; 47A9 260c  partner is player 1: no mark
        BEQ    b0_loc_47B1              ; 47AB 2704
b0_loc_47AD
        CMPA   #$00                     ; 47AD 8100  player 1 needs no mark
        BEQ    b0_loc_47B7              ; 47AF 2706
b0_loc_47B1
        LDA    ,Y                       ; 47B1 a6a4  b7 of the type = the pair contains player 2: the sprite CPU takes the other clothes
        ORA    #$80                     ; 47B3 8a80
        STA    ,Y                       ; 47B5 a7a4
b0_loc_47B7
        LDU    #draw_list               ; 47B7 ce0381  list the copy
        LDA    draw_list_n              ; 47BA b603a1
        LDB    #$02                     ; 47BD c602
        MUL                             ; 47BF 3d
        STY    D,U                      ; 47C0 10afcb  pointer to the copy
        INC    draw_list_n              ; 47C3 7c03a1
b0_loc_47C6
        LEAS   <<1,S                    ; 47C6 3261
        PULS   A,B,Y,U,PC               ; 47C8 35e6

* Never executed, no caller. Append A to a four byte queue at $0031, count in old_byte_queue_n; nothing reads the queue.
byte_queue_old_add
        PSHS   Y,X,B,A                  ; 47CA 3436
        LDB    <old_byte_queue_n        ; 47CC d635
        CMPB   #$04                     ; 47CE c104  full: drop it
        BCC    b0_loc_47D9              ; 47D0 2407
        LDX    #$0031                   ; 47D2 8e0031
        STA    B,X                      ; 47D5 a785  behind the last byte
        INC    <old_byte_queue_n        ; 47D7 0c35
b0_loc_47D9
        PULS   A,B,X,Y,PC               ; 47D9 35b6

* Turn the X speed (+$0F) round. In: X = object. The presets of ballistic_tbl are for facing right; callers use this for the left. Changes D.
speed_x_negate
        LDD    #$0000                   ; 47DB cc0000
        SUBD   <<$0F,X                  ; 47DE a30f
        STD    <<$0F,X                  ; 47E0 ed0f
        RTS                             ; 47E2 39

* Never executed; only the unused stub $FECB leads here. Halve the X speed.
speed_x_halve
        ASR    <<$0F,X                  ; 47E3 670f  arithmetic shift keeps the sign
        ROR    <$10,X                   ; 47E5 668810  low byte
        RTS                             ; 47E8 39

* Never executed; only the unused stub $FECE leads here. Raise a positive X speed to at least 1.0; a negative one is always set to -1.0.
speed_x_min_one
        LDA    <<$0F,X                  ; 47E9 a60f
        BMI    b0_loc_47F7              ; 47EB 2b0a  moving to the left
        CMPA   #$01                     ; 47ED 8101  1.0 or more: leave it
        BCC    b0_loc_4803              ; 47EF 2412
        LDD    #$0100                   ; 47F1 cc0100  1.0
        STD    <<$0F,X                  ; 47F4 ed0f
        RTS                             ; 47F6 39
b0_loc_47F7
        LDD    <<$0F,X                  ; 47F7 ec0f
        SUBD   #$0000                   ; 47F9 830000  subtracts 0, so the carry is never set; $FF00 was probably meant
        BCS    b0_loc_4803              ; 47FC 2505
        LDD    #$FF00                   ; 47FE ccff00  -1.0
        STD    <<$0F,X                  ; 4801 ed0f
b0_loc_4803
        RTS                             ; 4803 39

* Start a ballistic movement (jump, throw, knock back, fall). In: A = index 0-14 into ballistic_tbl, X = object. Out: Z speed, X speed and gravity set,
* motion mode 2. All registers kept. X speeds are for facing right; the caller turns them round with speed_x_negate.
ballistic_start
        PSHS   U,Y,X,DP,B,A             ; 4804 347e
        STA    <tmp0                    ; 4806 9700
        LDB    <tmp0                    ; 4808 d600
        LSLB                            ; 480A 58  6 bytes per entry: index * 4 + index + index
        LSLB                            ; 480B 58
        ADDB   <tmp0                    ; 480C db00
        ADDB   <tmp0                    ; 480E db00  D = offset
        CLRA                            ; 4810 4f
        LDY    #ballistic_tbl           ; 4811 108e482e
        LEAY   D,Y                      ; 4815 31ab
        LDD    ,Y++                     ; 4817 eca1  Z speed, upwards
        STD    <$11,X                   ; 4819 ed8811
        LDD    ,Y++                     ; 481C eca1  X speed, to the right
        STD    <<$0F,X                  ; 481E ed0f
        LDD    ,Y++                     ; 4820 eca1  gravity; the bytes are angle and speed in mode 1
        STD    <<$0D,X                  ; 4822 ed0d
        LDA    ,X                       ; 4824 a684
        ANDA   #$F0                     ; 4826 84f0  b7-4 of the flags stay
        ORA    #$02                     ; 4828 8a02  motion mode 2
        STA    ,X                       ; 482A a784
        PULS   A,B,DP,X,Y,U,PC          ; 482C 35fe

* 15 presets: Z speed +$11, X speed +$0F, gravity +$0D, all 8.8. The user is given where one is known.
ballistic_tbl
        FDB    $0100,$0100,$0090        ; 482E
        FDB    $0100,$FF00,$0090        ; 4834
        FDB    $0100,$0000,$0090        ; 483A
        FDB    $0800,$0300,$00C0        ; 4840
        FDB    $0100,$0000,$0090        ; 4846
        FDB    $0600,$0200,$0090        ; 484C
        FDB    $0100,$0300,$0090        ; 4852
        FDB    $0000,$0000,$0050        ; 4858  7: drop, pits of missions 0, 2 and 3 ($A390)
        FDB    $0A00,$0200,$00D0        ; 485E  8: jump of an enemy over an item ($AC2D)
        FDB    $0900,$0200,$0100        ; 4864  9: jump kick of an enemy ($ACCD)
        FDB    $0700,$0000,$00E0        ; 486A
        FDB    $09F0,$0200,$0100        ; 4870  $0B: jump of a player ($9530)
        FDB    $0700,$0000,$00E0        ; 4876  $0C: jump on the spot ($967C)
        FDB    $0700,$0000,$00E0        ; 487C
        FDB    $0000,$0180,$0050        ; 4882  $0E: pit of mission 1 ($A390), away from the edge

* Unreferenced; decodes as PSHS X,DP,B,A,CC / PULS CC,A,B,DP,X,PC, an empty routine
        FCB    $34,$1F,$35,$9F          ; 4888

* Never executed; only the unused stub $FF04 leads here. Queue a timed message in msg_slots. In: A = text number (b6 set = X and Y hold arguments),
* B = frames, X and Y = arguments (low bytes).
msg_slot_add_old
        PSHS   Y,X,B,A,CC               ; 488C 3437
        LDX    #$0060                   ; 488E 8e0060
b0_loc_4891
        TST    ,X                       ; 4891 6d84  look for a free slot
        BNE    b0_loc_48A7              ; 4893 2612  slot in use
        STA    ,X                       ; 4895 a784  number; b7 clear = not yet printed
        STB    <<1,X                    ; 4897 e701
        ANDA   #$40                     ; 4899 8440  without arguments: done
        BEQ    b0_loc_48AF              ; 489B 2712
        LDA    <<4,S                    ; 489D a664  low byte of X from the stack
        STA    <<2,X                    ; 489F a702
        LDA    <<6,S                    ; 48A1 a666  low byte of Y
        STA    <<3,X                    ; 48A3 a703
        PULS   CC,A,B,X,Y,PC            ; 48A5 35b7
b0_loc_48A7
        LDB    #$04                     ; 48A7 c604  destroys the frame count in B when the first slot is busy
        ABX                             ; 48A9 3a
        CMPX   #$0080                   ; 48AA 8c0080  searches 8 slots, but msg_slots_run handles only 4
        BCS    b0_loc_4891              ; 48AD 25e2
b0_loc_48AF
        PULS   CC,A,B,X,Y,PC            ; 48AF 35b7

* Never executed: far_div16 has no caller and object_angle_old is unused. D / Y: D = quotient, Y = remainder. A zero operand returns D = X = 0.
div16   CMPD   #$0000                   ; 48B1 10830000
        BEQ    b0_loc_48E4              ; 48B5 272d  0 / Y
        CMPY   #$0000                   ; 48B7 108c0000
        BEQ    b0_loc_48E4              ; 48BB 2727  D / 0
        LEAS   <<-5,S                   ; 48BD 327b  work area: 0-1 dividend and quotient, 2-3 divisor, 4 bit counter
        STD    ,S                       ; 48BF ede4
        STY    <<2,S                    ; 48C1 10af62
        LDA    #$10                     ; 48C4 8610
        STA    <<4,S                    ; 48C6 a764
        CLRA                            ; 48C8 4f  D = remainder
        CLRB                            ; 48C9 5f
b0_loc_48CA
        LSL    <<1,S                    ; 48CA 6861  next bit of the dividend into the remainder
        ROL    ,S                       ; 48CC 69e4
        ROLB                            ; 48CE 59
        ROLA                            ; 48CF 49
        CMPD   <<2,S                    ; 48D0 10a362  compare with the divisor
        BCS    b0_loc_48D9              ; 48D3 2504  no: quotient bit 0
        SUBD   <<2,S                    ; 48D5 a362  yes: quotient bit 1
        INC    <<1,S                    ; 48D7 6c61
b0_loc_48D9
        DEC    <<4,S                    ; 48D9 6a64  16 bits
        BNE    b0_loc_48CA              ; 48DB 26ed
        TFR    D,Y                      ; 48DD 1f02  Y = remainder
        LDD    ,S                       ; 48DF ece4
        LEAS   <<5,S                    ; 48E1 3265
        RTS                             ; 48E3 39
b0_loc_48E4
        LDX    #$0000                   ; 48E4 8e0000  dividend or divisor 0
        LDD    #$0000                   ; 48E7 cc0000
        RTS                             ; 48EA 39

* Never executed; only the unused stub $FE92 leads here. X / B: X = quotient, Y = remainder.
div16_8 CMPX   #$0000                   ; 48EB 8c0000
        BEQ    b0_loc_4919              ; 48EE 2729  0 / B
        CMPB   #$00                     ; 48F0 c100
        BEQ    b0_loc_4919              ; 48F2 2725  X / 0
        LEAS   <<-$0F,S                 ; 48F4 3271  0-1 dividend and quotient, 2 divisor, 3 bit counter
        STX    ,S                       ; 48F6 afe4
        STB    <<2,S                    ; 48F8 e762
        LDA    #$10                     ; 48FA 8610
        STA    <<3,S                    ; 48FC a763
        CLRA                            ; 48FE 4f
        CLRB                            ; 48FF 5f
b0_loc_4900
        LSL    <<1,S                    ; 4900 6861  next bit of the dividend into the remainder D
        ROL    ,S                       ; 4902 69e4
        ROLB                            ; 4904 59
        ROLA                            ; 4905 49
        CMPB   <<2,S                    ; 4906 e162  compares the low byte only: enough as long as the divisor is below $80
        BCS    b0_loc_490E              ; 4908 2504  no: quotient bit 0
        SUBB   <<2,S                    ; 490A e062
        INC    <<1,S                    ; 490C 6c61
b0_loc_490E
        DEC    <<3,S                    ; 490E 6a63  16 bits
        BNE    b0_loc_4900              ; 4910 26ee
        TFR    D,Y                      ; 4912 1f02  Y = remainder
        LDX    ,S                       ; 4914 aee4
        LEAS   <<$0F,S                  ; 4916 326f
        RTS                             ; 4918 39
b0_loc_4919
        LDX    #$0000                   ; 4919 8e0000  dividend or divisor 0
        LDY    #$0000                   ; 491C 108e0000
        RTS                             ; 4920 39

* Never executed, no caller. B / A: A = quotient, B = remainder.
div8    CMPA   #$00                     ; 4921 8100
        BEQ    b0_loc_494D              ; 4923 2728
        CMPB   #$00                     ; 4925 c100
        BEQ    b0_loc_494D              ; 4927 2724  0 / A
        LEAS   <<-$0F,S                 ; 4929 3271  0 divisor, 2 bit counter, 3 quotient
        STA    ,S                       ; 492B a7e4
        STB    <<1,S                    ; 492D e761
        LDA    #$08                     ; 492F 8608
        STA    <<2,S                    ; 4931 a762
        CLR    <<3,S                    ; 4933 6f63
        CLRA                            ; 4935 4f
b0_loc_4936
        LSL    <<3,S                    ; 4936 6863  next bit of the dividend into the remainder A
        LSLB                            ; 4938 58
        ROLA                            ; 4939 49
        CMPA   ,S                       ; 493A a1e4
        BCS    b0_loc_4942              ; 493C 2504  no: quotient bit 0
        SUBA   ,S                       ; 493E a0e4  fits: quotient bit 1
        INC    <<3,S                    ; 4940 6c63
b0_loc_4942
        DEC    <<2,S                    ; 4942 6a62  8 bits
        BNE    b0_loc_4936              ; 4944 26f0
        TFR    A,B                      ; 4946 1f89  B = remainder
        LDA    <<3,S                    ; 4948 a663
        LEAS   <<$0F,S                  ; 494A 326f
        RTS                             ; 494C 39
b0_loc_494D
        CLRA                            ; 494D 4f  dividend or divisor 0
        CLRB                            ; 494E 5f
        RTS                             ; 494F 39

* Never executed, no caller. X * Y: Y:X = 32 bit product.
mul16   CMPX   #$0000                   ; 4950 8c0000
        BEQ    b0_loc_4998              ; 4953 2743
        CMPY   #$0000                   ; 4955 108c0000
        BEQ    b0_loc_4998              ; 4959 273d  0 as a factor
        LEAS   <<-$0F,S                 ; 495B 3271  0-1 first, 2-3 second factor, 4-7 product
        CLR    <<4,S                    ; 495D 6f64
        CLR    <<5,S                    ; 495F 6f65
        CLR    <<6,S                    ; 4961 6f66
        CLR    <<7,S                    ; 4963 6f67
        STX    ,S                       ; 4965 afe4
        STY    <<2,S                    ; 4967 10af62
        LDA    <<1,S                    ; 496A a661  low * low
        LDB    <<3,S                    ; 496C e663
        MUL                             ; 496E 3d
        STD    <<6,S                    ; 496F ed66
        LDA    ,S                       ; 4971 a6e4  high * low, one byte higher
        LDB    <<3,S                    ; 4973 e663
        MUL                             ; 4975 3d
        ADDD   <<5,S                    ; 4976 e365  cannot overflow
        STD    <<5,S                    ; 4978 ed65
        LDA    <<1,S                    ; 497A a661  low * high, may carry into the top byte
        LDB    <<2,S                    ; 497C e662
        MUL                             ; 497E 3d
        ADDD   <<5,S                    ; 497F e365
        STD    <<5,S                    ; 4981 ed65
        BCC    b0_loc_4987              ; 4983 2402  no carry
        INC    <<4,S                    ; 4985 6c64
b0_loc_4987
        LDA    ,S                       ; 4987 a6e4  high * high
        LDB    <<2,S                    ; 4989 e662
        MUL                             ; 498B 3d
        ADDD   <<4,S                    ; 498C e364
        STD    <<4,S                    ; 498E ed64
        LDY    <<4,S                    ; 4990 10ae64  Y = upper, X = lower word
        LDX    <<6,S                    ; 4993 ae66
        LEAS   <<$0F,S                  ; 4995 326f
        RTS                             ; 4997 39
b0_loc_4998
        LDX    #$0000                   ; 4998 8e0000  a factor is 0
        LDY    #$0000                   ; 499B 108e0000
        RTS                             ; 499F 39

* Title picture of the attract mode: draw it, fade the letters in, let one colour flash. Returns when both steps are done, after about 132 frames.
* $0AF5 b7 = step initialised, title_step_n = step, $0AF7 = frame counter, $0AF8 = palette or colour number. Mission 1 uses the same bytes otherwise.
title_sequence
        CLR    lift_enemies             ; 49A0 7f0af5  step not initialised
        CLR    title_step_n             ; 49A3 7f0af6
        JSR    title_draw_dark          ; 49A6 bd4a58  picture without letters
        LDA    #$20                     ; 49A9 8620  32 frames with the picture alone
        JSR    far_delay_frames         ; 49AB bdfe23
b0_loc_49AE
        JSR    title_step               ; 49AE bd49c0  one step call per frame
        LDA    title_step_n             ; 49B1 b60af6
        CMPA   #$02                     ; 49B4 8102  both steps done
        BEQ    b0_loc_49BF              ; 49B6 2707
        LDA    #$01                     ; 49B8 8601
        JSR    far_delay_frames         ; 49BA bdfe23  wait for the next frame
        BRA    b0_loc_49AE              ; 49BD 20ef
b0_loc_49BF
        RTS                             ; 49BF 39

* Run the current step of the title animation.
title_step
        LDX    #title_step_tbl          ; 49C0 8e49ca
        LDB    title_step_n             ; 49C3 f60af6
        LSLB                            ; 49C6 58  word index
        JSR    [B,X]                    ; 49C7 ad95
        RTS                             ; 49C9 39
title_step_tbl
        FDB    title_step_fade_in       ; 49CA
        FDB    title_step_flash         ; 49CC

* Step 0: draw the letters in black, then load the next brighter of 6 letter palettes every 12 frames.
title_step_fade_in
        LDA    lift_enemies             ; 49CE b60af5
        BMI    title_fade_wait          ; 49D1 2b14  initialised already
        CLR    title_timer              ; 49D3 7f0af7
        CLR    trap_door_flags          ; 49D6 7f0af8  palette number 0 = darkest
        JSR    title_letters_draw       ; 49D9 bd4b2e  invisible as long as their palette is black
        JSR    far_intro_palette_load   ; 49DC bdffb5  loads palette number $0AF8
        LDA    lift_enemies             ; 49DF b60af5  b7 = initialised
        ORA    #$80                     ; 49E2 8a80
        STA    lift_enemies             ; 49E4 b70af5
title_fade_wait
        INC    title_timer              ; 49E7 7c0af7  count frames
        LDA    title_timer              ; 49EA b60af7
        CMPA   #$0C                     ; 49ED 810c  12 frames per palette
        BNE    b0_loc_4A07              ; 49EF 2616  not yet
        CLR    title_timer              ; 49F1 7f0af7
        INC    trap_door_flags          ; 49F4 7c0af8  next brighter palette
        JSR    far_intro_palette_load   ; 49F7 bdffb5  load it
        LDA    trap_door_flags          ; 49FA b60af8
        CMPA   #$05                     ; 49FD 8105  number 5 = full brightness, last one
        BNE    b0_loc_4A07              ; 49FF 2606  more to come
        INC    title_step_n             ; 4A01 7c0af6  go on with step 1
        CLR    lift_enemies             ; 4A04 7f0af5  step 1 has to initialise itself
b0_loc_4A07
        RTS                             ; 4A07 39

* Step 1: change the flash colour every 4 frames, 10 times; ends with black (number 10 is even).
title_step_flash
        LDA    lift_enemies             ; 4A08 b60af5
        BMI    title_flash_wait         ; 4A0B 2b0e  initialised already
        CLR    title_timer              ; 4A0D 7f0af7
        CLR    trap_door_flags          ; 4A10 7f0af8  colour number
        LDA    lift_enemies             ; 4A13 b60af5  b7 = initialised
        ORA    #$80                     ; 4A16 8a80
        STA    lift_enemies             ; 4A18 b70af5
title_flash_wait
        INC    title_timer              ; 4A1B 7c0af7  count frames
        LDA    title_timer              ; 4A1E b60af7
        CMPA   #$04                     ; 4A21 8104  4 frames per colour
        BNE    b0_loc_4A3B              ; 4A23 2616  not yet
        CLR    title_timer              ; 4A25 7f0af7
        INC    trap_door_flags          ; 4A28 7c0af8  the other colour
        JSR    title_flash_colour       ; 4A2B bd4a3c  write the colour
        LDA    trap_door_flags          ; 4A2E b60af8
        CMPA   #$0A                     ; 4A31 810a  10 changes
        BNE    b0_loc_4A07              ; 4A33 26d2
        INC    title_step_n             ; 4A35 7c0af6  step 2 = finished
        CLR    lift_enemies             ; 4A38 7f0af5
b0_loc_4A3B
        RTS                             ; 4A3B 39

* Write one of two colours, by b0 of $0AF8, into colour 12 of the first background row and of the first sprite row.
title_flash_colour
        LDX    #title_flash_tbl         ; 4A3C 8e4a54
        LDB    trap_door_flags          ; 4A3F f60af8
        ANDB   #$01                     ; 4A42 c401  even = black, odd = yellow
        LSLB                            ; 4A44 58  2 bytes per colour
        LDD    B,X                      ; 4A45 ec85
        STA    palette_lo+$10C          ; 4A47 b7110c  background row 0, colour 12
        STB    palette_hi+$10C          ; 4A4A f7130c  second plane
        STA    palette_lo+$8C           ; 4A4D b7108c  sprite row 0, colour 12
        STB    palette_hi+$8C           ; 4A50 f7128c
        RTS                             ; 4A53 39

* Low plane byte GGGGRRRR, high plane byte with blue
title_flash_tbl
        FCB    $00,$00                  ; 4A54  black
        FCB    $FF,$04                  ; 4A56  yellow: red and green $F, blue 4

* Draw the title picture with the letter palettes black, letters still missing.
title_draw_dark
        JSR    title_bg_blank           ; 4A58 bd4a97  same parts as title_draw, but no letters and their palette black
        JSR    scroll_home              ; 4A5B bd4aa5
        JSR    title_palettes           ; 4A5E bd4ab7
        JSR    title_letters_black      ; 4A61 bd4a7e  text palette rows 1 and 7 to black
        JSR    title_bg_draw            ; 4A64 bd4ac7
        JSR    title_sprites_draw       ; 4A67 bd4ae4
        RTS                             ; 4A6A 39

* Draw the complete title picture at once.
title_draw
        JSR    title_bg_blank           ; 4A6B bd4a97  for the start page after a coin, without animation
        JSR    scroll_home              ; 4A6E bd4aa5  view at 0,0
        JSR    title_palettes           ; 4A71 bd4ab7
        JSR    title_bg_draw            ; 4A74 bd4ac7
        JSR    title_sprites_draw       ; 4A77 bd4ae4
        JSR    title_letters_draw       ; 4A7A bd4b2e  letters in the colours loaded by title_palettes
        RTS                             ; 4A7D 39

* Clear the text palette rows 1 and 7 used by the letters.
title_letters_black
        LDX    #palette_lo+$10          ; 4A7E 8e1010
        LDY    #palette_lo+$70          ; 4A81 108e1070  $1070 = text row 7
b0_loc_4A85
        CLR    >pal_offset,X            ; 4A85 6f890200  blue plane, then green and red plane
        CLR    ,X+                      ; 4A89 6f80
        CLR    >pal_offset,Y            ; 4A8B 6fa90200
        CLR    ,Y+                      ; 4A8F 6fa0
        CMPX   #$1020                   ; 4A91 8c1020  16 colours
        BNE    b0_loc_4A85              ; 4A94 26ef
        RTS                             ; 4A96 39

* Fill the background map with the empty tile $07FF.
title_bg_blank
        LDX    #bg_vram                 ; 4A97 8e3000
        LDD    #$07FF                   ; 4A9A cc07ff  tile $7FF is empty
b0_loc_4A9D
        STD    ,X++                     ; 4A9D ed81
        CMPX   #$3800                   ; 4A9F 8c3800  end of the background map
        BNE    b0_loc_4A9D              ; 4AA2 26f9
        RTS                             ; 4AA4 39

* Set both scroll registers to 0.
scroll_home
        LDB    #$00                     ; 4AA5 c600
        STB    IO_SCROLLX_LO            ; 4AA7 f73809  low bytes of the scroll position
        STB    IO_SCROLLY_LO            ; 4AAA f7380a
        LDA    <bank_shadow             ; 4AAD 963a
        ANDA   #$FC                     ; 4AAF 84fc  b0/b1 = high bits of the scroll position
        STA    <bank_shadow             ; 4AB1 973a
        STA    IO_BANKSWITCH            ; 4AB3 b73808
        RTS                             ; 4AB6 39

* Select and load the palette sets of the title picture: sprites 4, text 0, background 10.
title_palettes
        LDA    #$04                     ; 4AB7 8604  sprite palette set 4
        STA    <pal_set_spr             ; 4AB9 974b
        LDA    #$00                     ; 4ABB 8600  text palette set 0
        STA    <pal_set_fg              ; 4ABD 974d
        LDA    #$0A                     ; 4ABF 860a  background palette set 10
        STA    <pal_set_bg              ; 4AC1 974f
        JSR    far_palette_sets_load_fe36 ; 4AC3 bdfe36  loads the sets that changed
        RTS                             ; 4AC6 39

* Draw the background part of the title picture, 9 rows of 4 tiles, from title_bg_tbl.
title_bg_draw
        LDX    #title_bg_tbl            ; 4AC7 8e4d16
        LDB    #$09                     ; 4ACA c609  9 rows
        STB    <tmp0                    ; 4ACC d700
b0_loc_4ACE
        LDB    #$04                     ; 4ACE c604  4 tiles per row
        STB    <tmp1                    ; 4AD0 d701
        LDY    ,X++                     ; 4AD2 10ae81  address in the background map
        LDA    #$07                     ; 4AD5 8607  tile attribute, tiles $7xx
b0_loc_4AD7
        LDB    ,X+                      ; 4AD7 e680  low byte of the tile
        STD    ,Y++                     ; 4AD9 eda1  $FF gives tile $7FF = empty
        DEC    <tmp1                    ; 4ADB 0a01
        BNE    b0_loc_4AD7              ; 4ADD 26f8
        DEC    <tmp0                    ; 4ADF 0a00
        BNE    b0_loc_4ACE              ; 4AE1 26eb  next row
        RTS                             ; 4AE3 39

* Write the sprite part of the title picture straight into the sprite RAM: 9 rows of 9 cells, 16 pixels apart.
title_sprites_draw
        LEAS   <<-2,S                   ; 4AE4 327e  0,S = row, 1,S = column, both count down from 13 to 5
        LDX    #title_sprite_tbl        ; 4AE6 8e4d4c
        LDY    #sprite_ram              ; 4AE9 108e2800
        LDA    #$0D                     ; 4AED 860d  first row: 13
        STA    ,S                       ; 4AEF a7e4
b0_loc_4AF1
        LDA    #$0D                     ; 4AF1 860d  first column: 13
        STA    <<1,S                    ; 4AF3 a761
b0_loc_4AF5
        LDA    ,X                       ; 4AF5 a684  low byte of the code
        CMPA   #$FF                     ; 4AF7 81ff  $FF = empty cell
        BNE    b0_loc_4AFF              ; 4AF9 2604
        LEAX   <<1,X                    ; 4AFB 3001
        BRA    b0_loc_4B1B              ; 4AFD 201c  empty cells take no sprite
b0_loc_4AFF
        LDA    ,S                       ; 4AFF a6e4  byte 0: Y = row * 16
        LSLA                            ; 4B01 48
        LSLA                            ; 4B02 48
        LSLA                            ; 4B03 48
        LSLA                            ; 4B04 48
        STA    ,Y+                      ; 4B05 a7a0
        LDA    #$80                     ; 4B07 8680  byte 1: attribute, b7 = sprite on, 16 x 16
        STA    ,Y+                      ; 4B09 a7a0
        LDA    #$03                     ; 4B0B 8603  byte 2: high part of the code, colour 0
        STA    ,Y+                      ; 4B0D a7a0
        LDA    ,X+                      ; 4B0F a680  byte 3: low part of the code
        STA    ,Y+                      ; 4B11 a7a0
        LDA    <<1,S                    ; 4B13 a661  byte 4: X = column * 16
        LSLA                            ; 4B15 48
        LSLA                            ; 4B16 48
        LSLA                            ; 4B17 48
        LSLA                            ; 4B18 48
        STA    ,Y+                      ; 4B19 a7a0
b0_loc_4B1B
        DEC    <<1,S                    ; 4B1B 6a61  next column
        LDA    <<1,S                    ; 4B1D a661
        CMPA   #$04                     ; 4B1F 8104  9 columns
        BNE    b0_loc_4AF5              ; 4B21 26d2
        DEC    ,S                       ; 4B23 6ae4  next row
        LDA    ,S                       ; 4B25 a6e4
        CMPA   #$04                     ; 4B27 8104  9 rows
        BNE    b0_loc_4AF1              ; 4B29 26c6
        LEAS   <<2,S                    ; 4B2B 3262
        RTS                             ; 4B2D 39

* Draw the four blocks of title_block_tbl on the text layer.
title_letters_draw
        CLRB                            ; 4B2E 5f
        LDY    #title_block_tbl         ; 4B2F 108e4b3e
b0_loc_4B33
        LDX    ,Y++                     ; 4B33 aea1  X = block
        JSR    text_block_draw          ; 4B35 bd4b46
        INCB                            ; 4B38 5c  four blocks: DOUBLE and DRAGON as pictures, the line below
        CMPB   #$04                     ; 4B39 c104
        BNE    b0_loc_4B33              ; 4B3B 26f6
        RTS                             ; 4B3D 39

* The four letter blocks. 1 and 2 use colour 1 (tiles $1xx), 3 (tiles $2xx) also colour 1, 4 colour 7.
title_block_tbl
        FDB    title_block_1            ; 4B3E
        FDB    title_block_2            ; 4B40
        FDB    title_block_3            ; 4B42
        FDB    title_block_4            ; 4B44

* Draw a block of tiles on the text layer. In: X = block: screen address, width, height, attribute, then width * height tile codes; $FF = blank.
* All registers kept; uses tmp0-tmp6.
text_block_draw
        PSHS   Y,X,B,A                  ; 4B46 3436
        LDD    ,X++                     ; 4B48 ec81
        STD    <tmp0                    ; 4B4A dd00  address of the row
        LDD    ,X++                     ; 4B4C ec81  A = width, B = height
        STD    <tmp2                    ; 4B4E dd02  tmp2 = width, tmp3 = height
        STD    <tmp4                    ; 4B50 dd04  tmp4 = columns left, tmp5 = rows left
        LDA    ,X+                      ; 4B52 a680
        STA    <tmp6                    ; 4B54 9706  attribute: b7-5 colour, b2-0 high bits of the tile
b0_loc_4B56
        LDY    <tmp0                    ; 4B56 109e00  Y = first cell of the row
b0_loc_4B59
        LDA    <tmp6                    ; 4B59 9606
        LDB    ,X+                      ; 4B5B e680
        CMPB   #$FF                     ; 4B5D c1ff  blank cell
        BNE    b0_loc_4B63              ; 4B5F 2602
        CLRA                            ; 4B61 4f  tile 0
        CLRB                            ; 4B62 5f
b0_loc_4B63
        STD    ,Y++                     ; 4B63 eda1  one cell
        DEC    <tmp4                    ; 4B65 0a04
        BNE    b0_loc_4B59              ; 4B67 26f0
        LDA    <tmp2                    ; 4B69 9602  reload the width
        STA    <tmp4                    ; 4B6B 9704
        LDD    <tmp0                    ; 4B6D dc00
        ADDD   #$0040                   ; 4B6F c30040  next text row: 32 cells of 2 bytes
        STD    <tmp0                    ; 4B72 dd00
        DEC    <tmp5                    ; 4B74 0a05  rows left
        BNE    b0_loc_4B56              ; 4B76 26de
        PULS   A,B,X,Y,PC               ; 4B78 35b6

* Screen address; width, height, attribute; tiles
title_block_1
        FDB    $1BC2                    ; 4B7A
        FCB    $09,$0B,$21              ; 4B7C
        FCB    $FF,$FF,$00,$01,$02,$FF,$FF,$FF,$FF ; 4B7F
        FCB    $03,$04,$05,$06,$07,$08,$FF,$FF,$FF ; 4B88
        FCB    $09,$0A,$0B,$0C,$0D,$0E,$0F,$10,$FF ; 4B91
        FCB    $FF,$11,$12,$13,$14,$15,$16,$17,$FF ; 4B9A
        FCB    $FF,$FF,$18,$19,$1A,$1B,$1C,$1D,$1E ; 4BA3
        FCB    $FF,$1F,$20,$21,$22,$FF,$23,$24,$25 ; 4BAC
        FCB    $26,$27,$28,$29,$2A,$2B,$2C,$2D,$2E ; 4BB5
        FCB    $2F,$30,$31,$32,$33,$34,$35,$36,$FF ; 4BBE
        FCB    $37,$38,$39,$3A,$3B,$3C,$3D,$3E,$3F ; 4BC7
        FCB    $40,$41,$42,$43,$44,$45,$46,$47,$48 ; 4BD0
        FCB    $FF,$49,$FF,$FF,$FF,$4A,$4B,$4C,$4D ; 4BD9
title_block_2
        FDB    $1B96                    ; 4BE2
        FCB    $09,$0C,$21              ; 4BE4
        FCB    $FF,$FF,$FF,$FF,$4E,$FF,$FF,$FF,$FF ; 4BE7
        FCB    $FF,$4F,$50,$51,$52,$53,$54,$55,$FF ; 4BF0
        FCB    $56,$57,$58,$59,$5A,$5B,$5C,$5D,$FF ; 4BF9
        FCB    $5E,$5F,$60,$61,$62,$63,$64,$65,$FF ; 4C02
        FCB    $66,$67,$68,$69,$6A,$6B,$6C,$6D,$FF ; 4C0B
        FCB    $6E,$6F,$70,$71,$72,$73,$74,$FF,$FF ; 4C14
        FCB    $75,$76,$77,$78,$79,$7A,$7B,$7C,$FF ; 4C1D
        FCB    $7D,$7E,$7F,$80,$81,$82,$83,$84,$FF ; 4C26
        FCB    $FF,$85,$86,$87,$88,$89,$8A,$8B,$8C ; 4C2F
        FCB    $FF,$8D,$8E,$8F,$90,$91,$92,$93,$94 ; 4C38
        FCB    $95,$96,$97,$98,$99,$9A,$9B,$9C,$9D ; 4C41
        FCB    $9E,$9F,$A0,$A1,$A2,$FF,$A3,$A4,$A5 ; 4C4A
title_block_3
        FDB    $1BEA                    ; 4C53
        FCB    $0A,$0B,$22              ; 4C55
        FCB    $FF,$00,$01,$02,$FF,$03,$04,$FF,$FF,$FF ; 4C58
        FCB    $FF,$05,$06,$07,$08,$09,$0A,$0B,$FF,$FF ; 4C62
        FCB    $0C,$0D,$0E,$0F,$10,$11,$12,$13,$14,$FF ; 4C6C
        FCB    $FF,$15,$16,$17,$18,$19,$1A,$1B,$FF,$FF ; 4C76
        FCB    $1C,$1D,$1E,$1F,$20,$21,$22,$23,$24,$FF ; 4C80
        FCB    $25,$26,$27,$28,$29,$2A,$2B,$2C,$2D,$FF ; 4C8A
        FCB    $FF,$2E,$2F,$30,$31,$32,$33,$34,$35,$FF ; 4C94
        FCB    $FF,$36,$37,$38,$39,$3A,$3B,$3C,$3D,$FF ; 4C9E
        FCB    $FF,$3E,$3F,$40,$41,$42,$43,$44,$45,$46 ; 4CA8
        FCB    $FF,$47,$48,$49,$4A,$4B,$4C,$4D,$4E,$4F ; 4CB2
        FCB    $FF,$50,$51,$52,$53,$54,$55,$56,$57,$58 ; 4CBC
title_block_4
        FDB    $1AC8                    ; 4CC6
        FCB    $19,$03,$E2              ; 4CC8
        FCB    $59,$5A,$5B,$5C,$5D,$5E,$5F,$60,$61,$62,$63,$64,$7D,$7E,$7F,$80,$81,$82,$83,$84,$95,$96,$97,$98,$99 ; 4CCB
        FCB    $65,$66,$67,$68,$69,$6A,$6B,$6C,$6D,$6E,$6F,$70,$85,$86,$87,$88,$89,$8A,$8B,$8C,$9A,$9B,$9C,$9D,$9E ; 4CE4
        FCB    $71,$72,$73,$74,$75,$76,$77,$78,$79,$7A,$7B,$7C,$8D,$8E,$8F,$90,$91,$92,$93,$94,$9F,$A0,$A1,$A2,$A3 ; 4CFD

* Background address and 4 tile codes per row
title_bg_tbl
        FCB    $30,$96,$E8,$E9,$EA,$FF  ; 4D16
        FCB    $30,$B6,$EB,$EC,$ED,$FF  ; 4D1C
        FCB    $30,$D6,$EE,$EF,$F0,$FF  ; 4D22
        FCB    $30,$F6,$FF,$F1,$F2,$FF  ; 4D28
        FCB    $31,$16,$FF,$F3,$F4,$FF  ; 4D2E
        FCB    $31,$36,$F5,$F6,$FF,$F7  ; 4D34
        FCB    $31,$56,$F8,$F9,$FA,$FF  ; 4D3A
        FCB    $31,$76,$FB,$FC,$FF,$FF  ; 4D40
        FCB    $31,$96,$FD,$FE,$FF,$FF  ; 4D46

* Low byte of the sprite codes $3xx, 9 per row, $FF = none
title_sprite_tbl
        FCB    $FF,$CA,$CB,$98,$99,$9A,$9B,$FF,$FF ; 4D4C
        FCB    $FF,$CE,$CF,$9C,$9D,$9E,$9F,$A0,$FF ; 4D55
        FCB    $FF,$D3,$D4,$A1,$A2,$A3,$A4,$A5,$A6 ; 4D5E
        FCB    $FF,$C8,$C9,$A7,$A8,$A9,$AA,$AB,$AC ; 4D67
        FCB    $FF,$CC,$CD,$AD,$AE,$AF,$B0,$B1,$B2 ; 4D70
        FCB    $D0,$D1,$D2,$B3,$B4,$B5,$B6,$B7,$B8 ; 4D79
        FCB    $D5,$D6,$D7,$B9,$BA,$BB,$BC,$BD,$BE ; 4D82
        FCB    $FF,$FF,$FF,$BF,$C0,$C1,$C2,$C3,$C4 ; 4D8B
        FCB    $FF,$FF,$FF,$FF,$FF,$FF,$C5,$C6,$C7 ; 4D94

* Load the scroll area of the mission and forget its events. Called at every mission start; with area_no 0 it goes back to the first scroll area,
* otherwise (second part of mission 2, or a restart in it) area_index is kept.
areas_init
        LDB    <area_no                 ; 4D9D d638
        BNE    b0_loc_4DAD              ; 4D9F 260c  not the start of a mission: keep the scroll area
        CLR    area_index               ; 4DA1 7f0a55  first area of the mission
        CLR    scroll_script_flags      ; 4DA4 7f0b02  flags of the scripted scrolling
        CLR    gate_boss_flags          ; 4DA7 7f0af1
        CLR    gate_flags               ; 4DAA 7f0aec
b0_loc_4DAD
        CLR    <tmp0                    ; 4DAD 0f00
        CLR    final_spawn_n            ; 4DAF 7f0b22  the rest are the once-only flags of the mission events
        CLR    bg_anim_state            ; 4DB2 7f0abc  animated background of mission 3
        CLR    gate_flags               ; 4DB5 7f0aec  gate or lift
        CLR    door_flags               ; 4DB8 7f0afb  door has not opened yet
        CLR    fade_state               ; 4DBB 7f0b11  final fade
        CLR    credits_state            ; 4DBE 7f0b14  staff roll
        CLR    wall_enemies_counted     ; 4DC1 7f0b19  enemies behind the walls of mission 3
        CLR    unused_0B1B              ; 4DC4 7f0b1b  $0B1B-$0B1E: cleared here and used nowhere
        CLR    unused_0B1C              ; 4DC7 7f0b1c
        CLR    unused_0B1D              ; 4DCA 7f0b1d
        CLR    unused_0B1E              ; 4DCD 7f0b1e
        CLR    go_sign_shown            ; 4DD0 7f0b1f  go sign allowed
        CLR    mission3_music_done      ; 4DD3 7f0b21
        CLR    stage_pal_done           ; 4DD6 7f0b20  palette change of mission 2
        JSR    area_load                ; 4DD9 bd4e56  set mode and limits of the area
        RTS                             ; 4DDC 39

* Events of the current mission, once per frame; off when $0B03 has b7 and b6 set (ending: scene over and faded to black).
mission_events_run
        LDA    ending_flags             ; 4DDD b60b03
        ANDA   #$C0                     ; 4DE0 84c0
        CMPA   #$C0                     ; 4DE2 81c0  both bits
        BEQ    b0_loc_4DEE              ; 4DE4 2708  the staff roll runs: no events
        LDX    #mission_events_tbl      ; 4DE6 8e4def
        LDA    <mission                 ; 4DE9 9636  handler by mission
        LSLA                            ; 4DEB 48
        JSR    [A,X]                    ; 4DEC ad96  runs in bank 0
b0_loc_4DEE
        RTS                             ; 4DEE 39
mission_events_tbl
        FDB    mission0_events          ; 4DEF
        FDB    mission1_events          ; 4DF1
        FDB    mission2_events          ; 4DF3
        FDB    mission3_events          ; 4DF5

* Mission 0: area triggers, moving scenery, enemies from the door.
mission0_events
        JSR    area_triggers_m0         ; 4DF7 bd506c  end of the scroll area, go sign
        JSR    wall_holes_draw          ; 4DFA bd5b1f  hole of the wall that is just breaking
        JSR    wall_event               ; 4DFD bd588f  the wall an enemy breaks through
        JSR    door_spawn_run           ; 4E00 bd51e5  door at X $0220
        RTS                             ; 4E03 39

* Mission 1: area triggers, colour cycling of the background ($ECE6), enemies from the lift.
mission1_events
        JSR    area_triggers_m1         ; 4E04 bd5071
        JSR    far_col_cycle_update     ; 4E07 bdfe33  lights in the background
        JSR    lift_event               ; 4E0A bd5c93  enemies come with the lift
        RTS                             ; 4E0D 39

* Mission 2: area triggers, enemies from the door, gate of the base.
mission2_events
        JSR    area_triggers_m2         ; 4E0E bd5076
        JSR    door_spawn_run           ; 4E11 bd51e5  door at X $09A0
        JSR    gate_run                 ; 4E14 bd54b3  gate at X $13A0
        RTS                             ; 4E17 39

* Mission 3: area triggers; before the first clear (area_no not 1) the scenery events, after it the gate of the last boss and his music.
mission3_events
        JSR    area_triggers_m3         ; 4E18 bd507b
        LDA    <area_no                 ; 4E1B 9638
        CMPA   #$01                     ; 4E1D 8101  area_no 1 = in the hall of the last boss
        BEQ    b0_loc_4E2C              ; 4E1F 270b  yes: the boss is there
        JSR    wall_holes_draw          ; 4E21 bd5b1f  holes of the broken walls
        JSR    wall_event               ; 4E24 bd588f  two walls with enemies behind them
        JSR    far_bg_anim_update       ; 4E27 bdffab  animated background, b4:7D9D
        BRA    b0_loc_4E32              ; 4E2A 2006
b0_loc_4E2C
        JSR    gate_run                 ; 4E2C bd54b3  gate at X $1AC0
        JSR    mission3_music           ; 4E2F bd4e33
b0_loc_4E32
        RTS                             ; 4E32 39

* Start song 1 once when cam_x reaches $1960, on the way to the last boss.
mission3_music
        LDA    mission3_music_done      ; 4E33 b60b21
        BMI    b0_loc_4E4A              ; 4E36 2b12  b7 = started already
        LDD    <cam_x                   ; 4E38 dc3c
        CMPD   #$1960                   ; 4E3A 10831960
        BCS    b0_loc_4E4A              ; 4E3E 250a  not there yet
        LDA    #$01                     ; 4E40 8601  song 1
        JSR    sound_play               ; 4E42 bd44cd
        LDA    #$80                     ; 4E45 8680  done flag
        STA    mission3_music_done      ; 4E47 b70b21
b0_loc_4E4A
        RTS                             ; 4E4A 39

* Go to the next scroll area when area_done is set. Called at the start of the scrolling code, once per frame.
area_advance
        TST    area_done                ; 4E4B 7d0a54
        BEQ    b0_loc_4E75              ; 4E4E 2725  area not finished
        CLR    area_done                ; 4E50 7f0a54  request accepted
        INC    area_index               ; 4E53 7c0a55  falls into the loading of the next record

* Copy the 5 byte record of area_index into scroll_mode, scroll_min_x and scroll_max_x. There is no check of the index: mission 2 has 13 records,
* and after its last area (seen in play) the first record of mission 3 is used, scrolling to the right without a useful limit.
area_load
        LDX    #area_tbl                ; 4E56 8e4fba
        LDB    <mission                 ; 4E59 d636  table by mission
        LSLB                            ; 4E5B 58
        LDX    B,X                      ; 4E5C ae85  X = list of the mission
        LDA    #$05                     ; 4E5E 8605  5 bytes per area
        LDB    area_index               ; 4E60 f60a55
        MUL                             ; 4E63 3d
        LEAX   D,X                      ; 4E64 308b  X = record
        LDA    ,X+                      ; 4E66 a680
        STA    scroll_mode              ; 4E68 b70a56  mode, see scroll_mode_apply
        LDD    ,X++                     ; 4E6B ec81
        STD    scroll_min_x             ; 4E6D fd0a57  left limit
        LDD    ,X++                     ; 4E70 ec81
        STD    scroll_max_x             ; 4E72 fd0a59  right limit
b0_loc_4E75
        RTS                             ; 4E75 39

* Limit the horizontal scroll speed (view_vx) by scroll_mode: 0 none, 1 right only, 2 left only, 3 free, 4 scripted. $FF (end of the lists) = free.
scroll_mode_apply
        LDB    scroll_mode              ; 4E76 f60a56
        CMPB   #$00                     ; 4E79 c100  mode 0
        BNE    b0_loc_4E85              ; 4E7B 2608
        LDD    #$0000                   ; 4E7D cc0000  stand still: a wave has to be beaten
        STD    view_vx                  ; 4E80 fd0a42  no horizontal movement
        BRA    b0_loc_4EBC              ; 4E83 2037
b0_loc_4E85
        LDB    scroll_mode              ; 4E85 f60a56
        CMPB   #$01                     ; 4E88 c101  mode 1
        BNE    b0_loc_4E99              ; 4E8A 260d
        TST    view_vx                  ; 4E8C 7d0a42  right only: a negative speed becomes 0
        BPL    b0_loc_4EBC              ; 4E8F 2a2b  to the right or standing: allowed
        LDD    #$0000                   ; 4E91 cc0000
        STD    view_vx                  ; 4E94 fd0a42
        BRA    b0_loc_4EBC              ; 4E97 2023
b0_loc_4E99
        LDB    scroll_mode              ; 4E99 f60a56
        CMPB   #$02                     ; 4E9C c102  mode 2
        BNE    b0_loc_4EAD              ; 4E9E 260d
        TST    view_vx                  ; 4EA0 7d0a42  left only. Never executed: no area record has mode 2
        BMI    b0_loc_4EBC              ; 4EA3 2b17  to the left: allowed
        LDD    #$0000                   ; 4EA5 cc0000
        STD    view_vx                  ; 4EA8 fd0a42
        BRA    b0_loc_4EBC              ; 4EAB 200f
b0_loc_4EAD
        LDB    scroll_mode              ; 4EAD f60a56
        CMPB   #$04                     ; 4EB0 c104  modes 3 and $FF: speed as wished by the players
        BNE    b0_loc_4EBC              ; 4EB2 2608
        LDX    #scroll_script_tbl       ; 4EB4 8e4ebd  mode 4: the mission moves the view itself
        LDB    <mission                 ; 4EB7 d636
        LSLB                            ; 4EB9 58
        JSR    [B,X]                    ; 4EBA ad95  routine by mission; it writes view_vx and view_vy
b0_loc_4EBC
        RTS                             ; 4EBC 39
scroll_script_tbl
        FDB    scroll_script_m0         ; 4EBD
        FDB    scroll_script_m1         ; 4EBF
        FDB    scroll_script_m2         ; 4EC1
        FDB    scroll_script_m3         ; 4EC3

* Mission 0, way out: scroll right at 1.0 up to view_x $0500, then stop. The stage end sequence waits for the stop.
scroll_script_m0
        LDD    view_x                   ; 4EC5 fc0a5f
        CMPD   #$0500                   ; 4EC8 10830500  end of the picture with the exit
        BCC    b0_loc_4ED6              ; 4ECC 2408  there
        LDD    #$0100                   ; 4ECE cc0100  1 pixel per frame
        STD    view_vx                  ; 4ED1 fd0a42
        BRA    b0_loc_4ED9              ; 4ED4 2003
b0_loc_4ED6
        CLR    scroll_mode              ; 4ED6 7f0a56  mode 0: the sequence at $AF5D goes on
b0_loc_4ED9
        RTS                             ; 4ED9 39

* Mission 1, way out: right to view_x $0800, down to view_y $0270, wait until both players stand on the lift, ride down to $0180, stop.
scroll_script_m1
        LDD    #$0000                   ; 4EDA cc0000
        STD    view_vx                  ; 4EDD fd0a42  the players do not move the view
        STD    view_vy                  ; 4EE0 fd0a44  the wish of the players is thrown away
        LDD    view_x                   ; 4EE3 fc0a5f
        CMPD   #$0800                   ; 4EE6 10830800  the lift is at the right edge of this view
        BCC    b0_loc_4EF4              ; 4EEA 2408  arrived
        LDD    #$0100                   ; 4EEC cc0100  1 pixel per frame to the right
        STD    view_vx                  ; 4EEF fd0a42
        BRA    b0_loc_4F35              ; 4EF2 2041
b0_loc_4EF4
        LDA    scroll_script_flags      ; 4EF4 b60b02
        BMI    b0_loc_4EFE              ; 4EF7 2b05  flag set already
        ORA    #$80                     ; 4EF9 8a80  view has arrived; read by the stage end sequence ($AFBC)
        STA    scroll_script_flags      ; 4EFB b70b02
b0_loc_4EFE
        LDD    view_y                   ; 4EFE fc0a62
        CMPD   #$0270                   ; 4F01 10830270  upper floor
        BLS    scroll_m1_ride           ; 4F05 2308  yes: wait for the players
        LDD    #$FF00                   ; 4F07 ccff00  view_y falls by 1 pixel per frame; only when the players bring the view in higher than $0270
        STD    view_vy                  ; 4F0A fd0a44
        BRA    b0_loc_4F35              ; 4F0D 2026
scroll_m1_ride
        LDD    view_x                   ; 4F0F fc0a5f
        CMPD   #$0800                   ; 4F12 10830800
        BCS    b0_loc_4F35              ; 4F16 251d  never taken, view_x was tested above
        LDA    lift_flags               ; 4F18 b60e1a  b0/b1 = players 1 and 2 are on the lift ($AFC9)
        ANDA   #$03                     ; 4F1B 8403  both bits needed, also when only one player is in the game (the missing one counts as arrived)
        CMPA   #$03                     ; 4F1D 8103
        BNE    b0_loc_4F35              ; 4F1F 2614  wait for them
        LDD    view_y                   ; 4F21 fc0a62
        CMPD   #$0180                   ; 4F24 10830180  end of the ride
        BLS    b0_loc_4F32              ; 4F28 2308  arrived
        LDD    #$FF00                   ; 4F2A ccff00  ride: 1 pixel per frame down
        STD    view_vy                  ; 4F2D fd0a44
        BRA    b0_loc_4F35              ; 4F30 2003
b0_loc_4F32
        CLR    scroll_mode              ; 4F32 7f0a56  mode 0: the sequence at $AFEB goes on
b0_loc_4F35
        RTS                             ; 4F35 39

* Mission 2, way between its two parts: right to view_x $1102, then down to view_y $0128, then the next area.
scroll_script_m2
        LDA    scroll_script_flags      ; 4F36 b60b02
        BITA   #$01                     ; 4F39 8501  first part done
        BNE    b0_loc_4F56              ; 4F3B 2619
        LDD    view_x                   ; 4F3D fc0a5f
        CMPD   #$1102                   ; 4F40 10831102  above the way down
        BCC    b0_loc_4F4E              ; 4F44 2408  arrived
        LDD    #$0100                   ; 4F46 cc0100  1 pixel per frame to the right
        STD    view_vx                  ; 4F49 fd0a42
        BRA    b0_loc_4F6A              ; 4F4C 201c
b0_loc_4F4E
        LDA    scroll_script_flags      ; 4F4E b60b02  reached: b0 = go on downwards
        ORA    #$01                     ; 4F51 8a01  first part done
        STA    scroll_script_flags      ; 4F53 b70b02
b0_loc_4F56
        LDD    view_y                   ; 4F56 fc0a62
        CMPD   #$0128                   ; 4F59 10830128  lower level
        BLS    b0_loc_4F67              ; 4F5D 2308  arrived
        LDD    #$FF00                   ; 4F5F ccff00  1 pixel per frame down. Not executed: scroll_mission2_auto_y ($E1F1) has brought view_y to $0127 long before
        STD    view_vy                  ; 4F62 fd0a44
        BRA    b0_loc_4F6A              ; 4F65 2003
b0_loc_4F67
        COM    area_done                ; 4F67 730a54  next area
b0_loc_4F6A
        RTS                             ; 4F6A 39

* Mission 3, ending with one player: scroll left at 2.0 back to view_x $1A05, then the next area (mode 0). Started at $B0D2.
* Not executed in the recorded play, which has two players; seen with a forced start in the hall of the last boss.
scroll_script_m3
        LDD    view_x                   ; 4F6B fc0a5f
        CMPD   #$1A05                   ; 4F6E 10831a05  where area 2 of this mission ended
        BLS    b0_loc_4F7C              ; 4F72 2308  there
        LDD    #$FE00                   ; 4F74 ccfe00  2 pixels per frame to the left
        STD    view_vx                  ; 4F77 fd0a42
        BRA    b0_loc_4F7F              ; 4F7A 2003
b0_loc_4F7C
        COM    area_done                ; 4F7C 730a54  next area: stand still
b0_loc_4F7F
        RTS                             ; 4F7F 39

* Clamp view_next_x to the limits of the area: mode 1 right limit, mode 2 left limit, mode 3 both. Called after the speed was added.
scroll_limit
        LDB    scroll_mode              ; 4F80 f60a56
        CMPB   #$01                     ; 4F83 c101  right only: the left side is closed by the mode itself
        BNE    b0_loc_4F8C              ; 4F85 2605
        JSR    scroll_limit_right       ; 4F87 bd4fa0  mode 1
        BRA    b0_loc_4F9F              ; 4F8A 2013
b0_loc_4F8C
        CMPB   #$02                     ; 4F8C c102
        BNE    b0_loc_4F95              ; 4F8E 2605
        JSR    scroll_limit_left        ; 4F90 bd4fad  never executed: no area record has mode 2
        BRA    b0_loc_4F9F              ; 4F93 200a
b0_loc_4F95
        CMPB   #$03                     ; 4F95 c103  free between both limits
        BNE    b0_loc_4F9F              ; 4F97 2606  modes 0, 4 and $FF: no limit
        JSR    scroll_limit_right       ; 4F99 bd4fa0  mode 3: right limit first
        JSR    scroll_limit_left        ; 4F9C bd4fad
b0_loc_4F9F
        RTS                             ; 4F9F 39

* view_next_x = min(view_next_x, scroll_max_x)
scroll_limit_right
        LDD    scroll_max_x             ; 4FA0 fc0a59
        CMPD   view_next_x              ; 4FA3 10b30a46
        BCC    b0_loc_4FAC              ; 4FA7 2403  still left of the limit
        STD    view_next_x              ; 4FA9 fd0a46  stop at the limit
b0_loc_4FAC
        RTS                             ; 4FAC 39

* view_next_x = max(view_next_x, scroll_min_x)
scroll_limit_left
        LDD    scroll_min_x             ; 4FAD fc0a57
        CMPD   view_next_x              ; 4FB0 10b30a46
        BLS    b0_loc_4FB9              ; 4FB4 2303  still right of the limit
        STD    view_next_x              ; 4FB6 fd0a46  stop at the limit
b0_loc_4FB9
        RTS                             ; 4FB9 39

* Scroll area records per mission: scroll_mode, scroll_min_x, scroll_max_x (5 bytes). The condition that ends each area is in area_trig_tbl_m0-m3.
area_tbl
        FDB    areas_m0                 ; 4FBA
        FDB    areas_m1                 ; 4FBC
        FDB    areas_m2                 ; 4FBE
        FDB    areas_m3                 ; 4FC0

* Mission 0. An unused limit is 0 or $FFFF.
areas_m0
        FCB    $01,$00,$00,$00,$D4      ; 4FC2  0: to the right; ends at cam_x $00D4
        FCB    $00,$00,$00,$FF,$FF      ; 4FC7  1: stand still; ends when the enemies are dead
        FCB    $01,$00,$D4,$01,$CE      ; 4FCC  2: to the right; ends at $01CE
        FCB    $03,$01,$CE,$02,$C8      ; 4FD1  3: free over 250 pixels (conveyor belt); ends when the enemies are dead
        FCB    $01,$00,$00,$FF,$FF      ; 4FD6  4: to the right; ends at $0380
        FCB    $03,$03,$80,$04,$00      ; 4FDB  5: fight with the boss; the stage end sequence ($AF44) ends it
        FCB    $04,$00,$00,$FF,$FF      ; 4FE0  6: scripted way out
        FCB    $FF,$00,$00,$FF,$FF      ; 4FE5  7: end of the list, not used
areas_m1
        FCB    $01,$05,$00,$FF,$FF      ; 4FEA  0: to the right; ends at view_x $057C
        FCB    $03,$05,$7C,$06,$1E      ; 4FEF  1: free; ends when the enemies are dead
        FCB    $03,$05,$7C,$FF,$FF      ; 4FF4  2: free to the right; ends at $0750
        FCB    $03,$07,$50,$08,$00      ; 4FF9  3: lift, fight with the boss; the stage end sequence ends it
        FCB    $04,$00,$00,$FF,$FF      ; 4FFE  4: scripted, ride on the lift
        FCB    $FF,$00,$00,$FF,$FF      ; 5003  5: end of the list, not used
areas_m2
        FCB    $01,$08,$00,$09,$09      ; 5008  0: to the right; ends at view_x $0909
        FCB    $00,$00,$00,$FF,$FF      ; 500D  1: stand still at the door; ends when the enemies are dead
        FCB    $01,$09,$09,$0B,$10      ; 5012  2: to the right; ends at cam_x $0B10
        FCB    $00,$00,$00,$FF,$FF      ; 5017  3: stand still; ends when the enemies are dead
        FCB    $01,$00,$00,$0D,$E6      ; 501C  4: to the right; ends at $0DE6
        FCB    $03,$0D,$E6,$0E,$29      ; 5021  5: free; ends when the enemies are dead
        FCB    $01,$00,$00,$10,$00      ; 5026  6: to the right; ends at $1000
        FCB    $03,$10,$00,$10,$22      ; 502B  7: last wave of the first part; the stage end sequence ends it
        FCB    $04,$00,$00,$FF,$FF      ; 5030  8: scripted way down
        FCB    $01,$00,$00,$12,$00      ; 5035  9: to the right; ends at $1200
        FCB    $03,$12,$00,$12,$41      ; 503A  10: ends at $1241, the right limit
        FCB    $01,$00,$00,$13,$08      ; 503F  11: to the right; ends at $1308
        FCB    $03,$13,$08,$13,$29      ; 5044  12: gate with the boss; ends when the enemies are dead; there is no record 13
areas_m3
        FCB    $01,$00,$00,$18,$DE      ; 5049  0: to the right; ends at view_x $18DE
        FCB    $03,$18,$DE,$19,$05      ; 504E  1: free over 39 pixels; ends when the enemies are dead
        FCB    $01,$00,$00,$1A,$05      ; 5053  2: to the right; ends at $1A05
        FCB    $03,$1A,$05,$FF,$FF      ; 5058  3: hall of the last boss
        FCB    $04,$00,$00,$FF,$FF      ; 505D  4: ending with one player: scripted to the left
        FCB    $00,$00,$00,$FF,$FF      ; 5062  5: stand still during the ending
        FCB    $FF,$00,$00,$FF,$FF      ; 5067  6: end of the list, not used

* Test the end condition of the current scroll area of mission 0 and the go sign, once per frame. One entry point per mission.
area_triggers_m0
        LDX    #area_trig_tbl_m0        ; 506C 8e508a
        BRA    area_trigger_run         ; 506F 200f

* The same for mission 1.
area_triggers_m1
        LDX    #area_trig_tbl_m1        ; 5071 8e509a
        BRA    area_trigger_run         ; 5074 200a

* The same for mission 2.
area_triggers_m2
        LDX    #area_trig_tbl_m2        ; 5076 8e50a4
        BRA    area_trigger_run         ; 5079 2005

* The same for mission 3.
area_triggers_m3
        LDX    #area_trig_tbl_m3        ; 507B 8e50c0
        BRA    area_trigger_run         ; 507E 2000
area_trigger_run
        JSR    go_sign_check            ; 5080 bd51ab  the blinking hand that tells to go on
        LDB    area_index               ; 5083 f60a55  one handler per area
        LSLB                            ; 5086 58
        JSR    [B,X]                    ; 5087 ad95  the handler may set area_done
        RTS                             ; 5089 39

* End condition by area. cam_x is the view position of the last frame, view_x the one of this frame; both have the same value here.
area_trig_tbl_m0
        FDB    area_trig_cam_00D4       ; 508A
        FDB    area_trig_enemies_dead   ; 508C
        FDB    area_trig_cam_01CE       ; 508E
        FDB    area_trig_enemies_dead   ; 5090
        FDB    area_trig_cam_0380       ; 5092
        FDB    no_event                 ; 5094  area 5: nothing, the sequence at the stage end goes on
        FDB    no_event                 ; 5096
        FDB    no_event                 ; 5098
area_trig_tbl_m1
        FDB    area_trig_view_057C      ; 509A
        FDB    area_trig_enemies_dead   ; 509C
        FDB    area_trig_view_0750      ; 509E
        FDB    no_event                 ; 50A0  lift and boss
        FDB    no_event                 ; 50A2
area_trig_tbl_m2
        FDB    area_trig_view_0909      ; 50A4
        FDB    area_trig_enemies_dead   ; 50A6
        FDB    area_trig_cam_0B10       ; 50A8
        FDB    area_trig_enemies_dead   ; 50AA
        FDB    area_trig_cam_0DE6       ; 50AC
        FDB    area_trig_enemies_dead   ; 50AE
        FDB    area_trig_cam_1000       ; 50B0
        FDB    area_trig_m2_wave_end    ; 50B2
        FDB    no_event                 ; 50B4  scripted
        FDB    area_trig_cam_1200       ; 50B6
        FDB    area_trig_cam_1241       ; 50B8
        FDB    area_trig_cam_1308       ; 50BA
        FDB    area_trig_enemies_dead_same_wave ; 50BC
        FDB    no_event                 ; 50BE  area 13, after the last one
area_trig_tbl_m3
        FDB    area_trig_view_18DE      ; 50C0
        FDB    area_trig_enemies_dead   ; 50C2
        FDB    area_trig_view_1A05      ; 50C4
        FDB    no_event                 ; 50C6  hall of the last boss and ending
        FDB    no_event                 ; 50C8
        FDB    no_event                 ; 50CA
        FDB    no_event                 ; 50CC

* Area ends when cam_x reaches $00D4.
area_trig_cam_00D4
        LDD    <cam_x                   ; 50CE dc3c
        CMPD   #$00D4                   ; 50D0 108300d4
        BCS    b0_loc_50D9              ; 50D4 2503  not there yet
        COM    area_done                ; 50D6 730a54  COM of 0 = $FF: area finished
b0_loc_50D9
        RTS                             ; 50D9 39

* Area ends when no enemy is left; also starts the next wave.
area_trig_enemies_dead
        LDA    enemy_count              ; 50DA b609ef
        BNE    b0_loc_50E7              ; 50DD 2608  somebody is still alive
        COM    area_done                ; 50DF 730a54  next scroll area

* Next wave: count area_no up, which makes the spawn code use the next list, and allow the go sign again.
wave_next
        INC    <area_no                 ; 50E2 0c38
        CLR    go_sign_shown            ; 50E4 7f0b1f  the wave gets its own go sign
b0_loc_50E7
        RTS                             ; 50E7 39

* Area ends when cam_x reaches $01CE.
area_trig_cam_01CE
        LDD    <cam_x                   ; 50E8 dc3c
        CMPD   #$01CE                   ; 50EA 108301ce
        BCS    b0_loc_50F3              ; 50EE 2503
        COM    area_done                ; 50F0 730a54
b0_loc_50F3
        RTS                             ; 50F3 39

* Area ends when cam_x reaches $0380.
area_trig_cam_0380
        LDD    <cam_x                   ; 50F4 dc3c
        CMPD   #$0380                   ; 50F6 10830380
        BCS    b0_loc_50FF              ; 50FA 2503
        COM    area_done                ; 50FC 730a54
b0_loc_50FF
        RTS                             ; 50FF 39

* Area ends when view_x reaches $057C.
area_trig_view_057C
        LDD    view_x                   ; 5100 fc0a5f
        CMPD   #$057C                   ; 5103 1083057c
        BCS    b0_loc_510C              ; 5107 2503
        COM    area_done                ; 5109 730a54
b0_loc_510C
        RTS                             ; 510C 39

* Area ends when view_x reaches $0750.
area_trig_view_0750
        LDD    view_x                   ; 510D fc0a5f
        CMPD   #$0750                   ; 5110 10830750
        BCS    b0_loc_5119              ; 5114 2503
        COM    area_done                ; 5116 730a54
b0_loc_5119
        RTS                             ; 5119 39

* Area ends when view_x reaches $0909.
area_trig_view_0909
        LDD    view_x                   ; 511A fc0a5f
        CMPD   #$0909                   ; 511D 10830909
        BCS    b0_loc_5126              ; 5121 2503
        COM    area_done                ; 5123 730a54
b0_loc_5126
        RTS                             ; 5126 39

* Area ends when cam_x reaches $0B10.
area_trig_cam_0B10
        LDD    <cam_x                   ; 5127 dc3c
        CMPD   #$0B10                   ; 5129 10830b10
        BCS    b0_loc_5132              ; 512D 2503
        COM    area_done                ; 512F 730a54
b0_loc_5132
        RTS                             ; 5132 39

* Area ends when cam_x reaches $0DE6.
area_trig_cam_0DE6
        LDD    <cam_x                   ; 5133 dc3c
        CMPD   #$0DE6                   ; 5135 10830de6
        BCS    b0_loc_5132              ; 5139 25f7
        COM    area_done                ; 513B 730a54
        RTS                             ; 513E 39

* Area ends when cam_x reaches $1000.
area_trig_cam_1000
        LDD    <cam_x                   ; 513F dc3c
        CMPD   #$1000                   ; 5141 10831000
        BCS    b0_loc_5132              ; 5145 25eb
        COM    area_done                ; 5147 730a54
        RTS                             ; 514A 39

* Mission 2, area 7: when the enemies are dead start the next wave once and set b7 of stage_flags, which starts the stage end sequence of the first part.
* The area itself is ended by that sequence at $AF44.
area_trig_m2_wave_end
        TST    enemy_count              ; 514B 7d09ef
        BNE    b0_loc_5160              ; 514E 2610  somebody is still alive
        TST    stage_flags              ; 5150 7d09f2
        BMI    b0_loc_5160              ; 5153 2b0b  done already
        JSR    wave_next                ; 5155 bd50e2  area_no 3 to 4
        LDA    stage_flags              ; 5158 b609f2
        ORA    #$80                     ; 515B 8a80  b7 = the part is won
        STA    stage_flags              ; 515D b709f2
b0_loc_5160
        RTS                             ; 5160 39

* Area ends when cam_x reaches $1200.
area_trig_cam_1200
        LDD    <cam_x                   ; 5161 dc3c
        CMPD   #$1200                   ; 5163 10831200
        BCS    b0_loc_516C              ; 5167 2503
        COM    area_done                ; 5169 730a54
b0_loc_516C
        RTS                             ; 516C 39

* Area ends when cam_x reaches $1241.
area_trig_cam_1241
        LDD    <cam_x                   ; 516D dc3c
        CMPD   #$1241                   ; 516F 10831241
        BCS    b0_loc_5178              ; 5173 2503
        COM    area_done                ; 5175 730a54
b0_loc_5178
        RTS                             ; 5178 39

* Area ends when cam_x reaches $1308.
area_trig_cam_1308
        LDD    <cam_x                   ; 5179 dc3c
        CMPD   #$1308                   ; 517B 10831308
        BCS    b0_loc_5184              ; 517F 2503
        COM    area_done                ; 5181 730a54
b0_loc_5184
        RTS                             ; 5184 39

* Area ends when no enemy is left; area_no is not counted, there is no further wave.
area_trig_enemies_dead_same_wave
        LDA    enemy_count              ; 5185 b609ef
        BNE    b0_loc_5190              ; 5188 2606  somebody is still alive
        COM    area_done                ; 518A 730a54  next scroll area
        CLR    go_sign_shown            ; 518D 7f0b1f  allows the go sign again; the pair 2/4 never shows it
b0_loc_5190
        RTS                             ; 5190 39

* Area ends when view_x reaches $18DE.
area_trig_view_18DE
        LDD    view_x                   ; 5191 fc0a5f
        CMPD   #$18DE                   ; 5194 108318de
        BCS    b0_loc_519D              ; 5198 2503
        COM    area_done                ; 519A 730a54
b0_loc_519D
        RTS                             ; 519D 39

* Area ends when view_x reaches $1A05.
area_trig_view_1A05
        LDD    view_x                   ; 519E fc0a5f
        CMPD   #$1A05                   ; 51A1 10831a05
        BCS    b0_loc_51AA              ; 51A5 2503
        COM    area_done                ; 51A7 730a54
b0_loc_51AA
        RTS                             ; 51AA 39

* Start the blinking go sign once per wave when all enemies are dead, except in the last wave of a mission, where the stage end sequence follows.
go_sign_check
        LDA    stage_flags              ; 51AB b609f2
        BMI    b0_loc_51E4              ; 51AE 2b34  the part is won, no sign
        LDA    <mission                 ; 51B0 9636
        LDB    <area_no                 ; 51B2 d638
        CMPD   #$0301                   ; 51B4 10830301  (mission, area_no) without the sign: 3/1 and later: hall of the last boss
        BCC    b0_loc_51E4              ; 51B8 242a
        CMPD   #$0002                   ; 51BA 10830002  0/2: last wave of mission 0
        BEQ    b0_loc_51E4              ; 51BE 2724  no sign
        CMPD   #$0101                   ; 51C0 10830101  1/1: lift
        BEQ    b0_loc_51E4              ; 51C4 271e  no sign
        CMPD   #$0203                   ; 51C6 10830203  2/3: last wave of the first part
        BEQ    b0_loc_51E4              ; 51CA 2718  no sign
        CMPD   #$0204                   ; 51CC 10830204  2/4: second part
        BEQ    b0_loc_51E4              ; 51D0 2712  no sign
        TST    go_sign_shown            ; 51D2 7d0b1f  already shown for this wave
        BNE    b0_loc_51E4              ; 51D5 260d  once is enough
        TST    enemy_count              ; 51D7 7d09ef  enemies left
        BNE    b0_loc_51E4              ; 51DA 2608
        INC    go_sign_shown            ; 51DC 7c0b1f  once per wave
        LDA    #$01                     ; 51DF 8601  the sign code of bank 5 takes it from here
        STA    sign_active              ; 51E1 b70e3f
b0_loc_51E4
        RTS                             ; 51E4 39

* Door in the background that opens once and lets one enemy out, while it is inside the view (missions 0 and 2). Runs a list of 5 steps.
door_spawn_run
        LDA    door_flags               ; 51E5 b60afb
        BITA   #$01                     ; 51E8 8501  finished
        BNE    b0_loc_5210              ; 51EA 2624  nothing left to do
        BITA   #$80                     ; 51EC 8580  initialised
        BNE    b0_loc_51F3              ; 51EE 2603
        JSR    door_spawn_init          ; 51F0 bd5211  first call in this mission
b0_loc_51F3
        LDX    #door_place_tbl          ; 51F3 8e540b
        LDA    <mission                 ; 51F6 9636
        LSLA                            ; 51F8 48
        LDX    A,X                      ; 51F9 ae86  X = left edge, right edge, bottom of the door
        LDD    <cam_x                   ; 51FB dc3c
        CMPD   <<2,X                    ; 51FD 10a302  camera has passed the door
        BCC    b0_loc_5210              ; 5200 240e  not in the picture any more
        ADDD   #$00C0                   ; 5202 c300c0  door not yet in view: less than 192 pixels from the left edge
        CMPD   ,X                       ; 5205 10a384  left edge of the door
        BCS    b0_loc_5210              ; 5208 2506
        JSR    door_spawn_step_run      ; 520A bd5223  the steps stand still while the door is out of the view
        JSR    door_tiles_draw          ; 520D bd53b0  also in the last frames, after the step was changed
b0_loc_5210
        RTS                             ; 5210 39

* Reset the door variables.
door_spawn_init
        CLR    door_step                ; 5211 7f0afc
        CLR    door_timer               ; 5214 7f0afd
        CLR    door_enemy_n             ; 5217 7f0b0f
        CLR    door_released_n          ; 521A 7f0b10
        LDA    #$80                     ; 521D 8680  initialised, not finished
        STA    door_flags               ; 521F b70afb
        RTS                             ; 5222 39

* Run the current step of the door.
door_spawn_step_run
        LDX    #door_spawn_tbl          ; 5223 8e522d
        LDB    door_step                ; 5226 f60afc
        LSLB                            ; 5229 58
        JSR    [B,X]                    ; 522A ad95  five steps
        RTS                             ; 522C 39
door_spawn_tbl
        FDB    door_step_open           ; 522D
        FDB    door_step_release        ; 522F
        FDB    door_step_close          ; 5231
        FDB    door_step_wait_closed    ; 5233
        FDB    door_step_end            ; 5235

* Step 0: create the enemy behind the door and ask for the opening animation (b5:59DB). Tries again every frame while no enemy record is free.
door_step_open
        LDA    door_timer               ; 5237 b60afd
        BNE    b0_loc_5254              ; 523A 2618  door_timer is 0 here
        JSR    door_enemies_create      ; 523C bd5258
        BCC    b0_loc_5257              ; 523F 2416  no free record: next frame again
        LDA    #$80                     ; 5241 8680  b7 = open, low bits = door number: 0 in mission 0, 1 in the others
        LDB    <mission                 ; 5243 d636
        BEQ    b0_loc_5249              ; 5245 2702
        ORA    #$01                     ; 5247 8a01
b0_loc_5249
        STA    door_request             ; 5249 b70e17  served by bank 5 in the same frame or the next
        INC    door_step                ; 524C 7c0afc  wait for the opening
        CLR    door_timer               ; 524F 7f0afd
        BRA    b0_loc_5257              ; 5252 2003
b0_loc_5254
        DEC    door_timer               ; 5254 7a0afd  never executed: nothing gives this step a waiting time
b0_loc_5257
        RTS                             ; 5257 39

* Create enemies behind the door in free records and list them at door_enemies. Out: carry set = at least one was created. They stand still (b6 of the flags
* clear) until step 1 releases them. Written for several enemies; the number is fixed to 1, so only the first type of a row and the first position are used.
door_enemies_create
        LEAS   <<-8,S                   ; 5258 3278  0,S type pointer, 2,S position pointer, 4,S enemies still to create
        CLR    door_enemy_n             ; 525A 7f0b0f
        LDY    #door_type_tbl           ; 525D 108e5304  table of types
        JSR    random                   ; 5261 bd45b1  one of 8 rows of types; as every row begins with $0A, the enemy is always of type $0A
        ANDA   #$07                     ; 5264 8407
        LDB    #$03                     ; 5266 c603
        MUL                             ; 5268 3d
        LEAY   D,Y                      ; 5269 31ab  Y = row
        STY    ,S                       ; 526B 10afe4
        LDY    #door_pos_tbl_m0         ; 526E 108e531c  position by mission
        LDA    <mission                 ; 5272 9636
        BEQ    b0_loc_527A              ; 5274 2704
        LDY    #door_pos_tbl_m2         ; 5276 108e532e  mission 2
b0_loc_527A
        STY    <<2,S                    ; 527A 10af62
        LDA    #$01                     ; 527D 8601  number of enemies to create: 1
        STA    <<4,S                    ; 527F a764
        LDX    #enemies                 ; 5281 8e045e  first enemy record
b0_loc_5284
        TST    ,X                       ; 5284 6d84  look for a free record
        BPL    b0_loc_5292              ; 5286 2a0a  record is free
        LEAX   <$55,X                   ; 5288 308855  enemy records are $55 bytes apart
        CMPX   #$0706                   ; 528B 8c0706  end of the 8 normal records, the ninth at $0706 is for the boss
        BNE    b0_loc_5284              ; 528E 26f4
        BRA    b0_loc_52F6              ; 5290 2064  all records in use. Not reached in play: at the door there are never 8 enemies
b0_loc_5292
        LDA    #$81                     ; 5292 8681  active, motion mode 1, b6 clear = not in play yet
        STA    ,X                       ; 5294 a784
        JSR    object_reset             ; 5296 bd6350  clears hold, carried item, last attacker and counters, sets pose 7
        CLR    <$45,X                   ; 5299 6f8845
        LDY    ,S                       ; 529C 10aee4  next type of the row
        LDA    ,Y+                      ; 529F a6a0  type
        STA    <<1,X                    ; 52A1 a701
        JSR    type_to_index            ; 52A3 bd6480
        SUBA   #$02                     ; 52A6 8002
        STA    <$17,X                   ; 52A8 a78817  +$17 = kind of enemy: type - 2, types $22 and $23 count as $0B and $0C
        STY    ,S                       ; 52AB 10afe4
        LDA    #$57                     ; 52AE 8657  state $17 (comes in from outside), b6 set
        STA    <$1B,X                   ; 52B0 a7881b
        LDY    <<2,S                    ; 52B3 10ae62
        LDD    ,Y++                     ; 52B6 eca1  position X, Y, Z
        STD    <<4,X                    ; 52B8 ed04
        LDD    ,Y++                     ; 52BA eca1
        STD    <<6,X                    ; 52BC ed06
        LDD    ,Y++                     ; 52BE eca1
        STD    <<8,X                    ; 52C0 ed08
        STY    <<2,S                    ; 52C2 10af62
        LDA    <<1,X                    ; 52C5 a601  energy by type, mission and difficulty
        JSR    enemy_energy             ; 52C7 bd6419
        STB    <$1F,X                   ; 52CA e7881f  energy
        LDA    door_enemy_n             ; 52CD b60b0f
        BNE    b0_loc_52DE              ; 52D0 260c
        LDA    <$17,X                   ; 52D2 a68817  kind 8 (type $0A) gets item code 7, the whip; the first enemy only
        CMPA   #$08                     ; 52D5 8108
        BNE    b0_loc_52DE              ; 52D7 2605
        LDA    #$07                     ; 52D9 8607
        JSR    give_item                ; 52DB bd6394  whip in the hand
b0_loc_52DE
        LDA    door_enemy_n             ; 52DE b60b0f  list the record for the release
        LSLA                            ; 52E1 48
        LDY    #door_enemies            ; 52E2 108e0b06
        LEAY   A,Y                      ; 52E6 31a6
        STX    ,Y                       ; 52E8 afa4
        INC    enemy_count              ; 52EA 7c09ef  counts as alive at once, so the wave cannot end before it has come out
        INC    door_enemy_n             ; 52ED 7c0b0f
        DEC    <<4,S                    ; 52F0 6a64
        LDA    <<4,S                    ; 52F2 a664
        BNE    b0_loc_5284              ; 52F4 268e  further enemies (never)
b0_loc_52F6
        LDA    door_enemy_n             ; 52F6 b60b0f  carry set = there is an enemy
        BEQ    b0_loc_52FF              ; 52F9 2704  none created
        ORCC   #$01                     ; 52FB 1a01
        BRA    b0_loc_5301              ; 52FD 2002
b0_loc_52FF
        ANDCC  #$FE                     ; 52FF 1cfe  never executed, see $5290
b0_loc_5301
        LEAS   <<8,S                    ; 5301 3268
        RTS                             ; 5303 39

* 8 rows of three enemy types, chosen at random. The door uses the first type of a row only, the lift ($5D0B) all three.
door_type_tbl
        FCB    $0A,$09,$08              ; 5304
        FCB    $0A,$09,$08              ; 5307
        FCB    $0A,$08,$09              ; 530A
        FCB    $0A,$08,$09              ; 530D
        FCB    $0A,$0A,$09              ; 5310
        FCB    $0A,$0A,$09              ; 5313
        FCB    $0A,$0A,$08              ; 5316
        FCB    $0A,$09,$09              ; 5319

* X, Y, Z start positions for mission 0; only the first one is used
door_pos_tbl_m0
        FDB    $0238,$0140,$0100        ; 531C
        FDB    $023B,$0140,$0100        ; 5322
        FDB    $0235,$0140,$0100        ; 5328

* X, Y, Z start positions for mission 2; only the first one is used
door_pos_tbl_m2
        FDB    $09B8,$00E0,$0100        ; 532E
        FDB    $09BB,$00E0,$0100        ; 5334
        FDB    $09B5,$00E0,$0100        ; 533A

* Step 1: when the door is open release the enemies, $20 frames apart if there are several.
door_step_release
        LDA    door_is_open             ; 5340 b60e18
        BITA   #$01                     ; 5343 8501  b0 set by the door item of bank 5 when the animation has ended
        BEQ    b0_loc_537A              ; 5345 2733  still moving
        LDA    door_timer               ; 5347 b60afd
        BNE    b0_loc_536D              ; 534A 2621  pause between two enemies (never used)
        LDX    #door_enemies            ; 534C 8e0b06
        LDA    door_released_n          ; 534F b60b10
        LSLA                            ; 5352 48
        LDX    A,X                      ; 5353 ae86  next enemy of the list
        LDA    ,X                       ; 5355 a684
        ORA    #$40                     ; 5357 8a40  b6: enemy is in play and may act
        STA    ,X                       ; 5359 a784
        INC    door_released_n          ; 535B 7c0b10  one more is out
        LDA    door_released_n          ; 535E b60b10
        CMPA   door_enemy_n             ; 5361 b10b0f  all released
        BEQ    b0_loc_5372              ; 5364 270c
        LDA    #$20                     ; 5366 8620  never executed: there is only one enemy. Pause before the next one
        STA    door_timer               ; 5368 b70afd
        BRA    b0_loc_537A              ; 536B 200d
b0_loc_536D
        DEC    door_timer               ; 536D 7a0afd
        BRA    b0_loc_537A              ; 5370 2008
b0_loc_5372
        INC    door_step                ; 5372 7c0afc
        LDA    #$80                     ; 5375 8680  keep the door open for $80 frames
        STA    door_timer               ; 5377 b70afd
b0_loc_537A
        RTS                             ; 537A 39

* Step 2: wait, then ask for the closing animation.
door_step_close
        DEC    door_timer               ; 537B 7a0afd
        BNE    b0_loc_538E              ; 537E 260e  $80 frames, see $5375
        LDA    #$40                     ; 5380 8640  b6 = close, low bits = door number
        LDB    <mission                 ; 5382 d636
        BEQ    b0_loc_5388              ; 5384 2702
        ORA    #$01                     ; 5386 8a01  door of mission 2
b0_loc_5388
        STA    door_request             ; 5388 b70e17
        INC    door_step                ; 538B 7c0afc
b0_loc_538E
        RTS                             ; 538E 39

* Step 3: wait for the end of the closing animation.
door_step_wait_closed
        LDA    door_is_open             ; 538F b60e18
        BITA   #$01                     ; 5392 8501  still open
        BNE    b0_loc_539E              ; 5394 2608  wait
        LDA    #$FF                     ; 5396 86ff  $FF frames for step 4
        STA    door_timer               ; 5398 b70afd
        INC    door_step                ; 539B 7c0afc
b0_loc_539E
        RTS                             ; 539E 39

* Step 4: draw the closed door for $FF more frames, then mark it as finished.
door_step_end
        DEC    door_timer               ; 539F 7a0afd
        BNE    b0_loc_53AF              ; 53A2 260b  not over yet
        CLR    door_step                ; 53A4 7f0afc
        LDA    door_flags               ; 53A7 b60afb  b0 = finished, door_spawn_run does nothing from now on
        ORA    #$01                     ; 53AA 8a01
        STA    door_flags               ; 53AC b70afb
b0_loc_53AF
        RTS                             ; 53AF 39

* Every 4 frames write the 3 x 5 tiles of the door into the background map: closed in the steps 0 and 4, open in between.
* The repetition repairs the door after the scrolling code has drawn over it.
door_tiles_draw
        LEAS   <<-7,S                   ; 53B0 3279
        LDA    <frame_count             ; 53B2 9651  0,S left X, 2,S bottom Y, 4,S map address, 6,S tile number
        ANDA   #$03                     ; 53B4 8403  every fourth frame
        BNE    b0_loc_5408              ; 53B6 2650  not this frame
        LDX    #door_place_tbl          ; 53B8 8e540b
        LDA    <mission                 ; 53BB 9636
        LSLA                            ; 53BD 48
        LDX    A,X                      ; 53BE ae86  X = door record
        LDD    ,X                       ; 53C0 ec84  left edge of the door
        STD    ,S                       ; 53C2 ede4
        LDD    <<4,X                    ; 53C4 ec04  bottom edge
        STD    <<2,S                    ; 53C6 ed62
        CLR    <<6,S                    ; 53C8 6f66
b0_loc_53CA
        LDA    <<6,S                    ; 53CA a666  loop over the tiles
        LSLA                            ; 53CC 48
        LDY    #door_cell_tbl           ; 53CD 108e541f
        LEAY   A,Y                      ; 53D1 31a6  Y = offsets of the tile
        CLRA                            ; 53D3 4f
        LDB    ,Y+                      ; 53D4 e6a0  X offset
        ADDD   ,S                       ; 53D6 e3e4
        TFR    D,X                      ; 53D8 1f01
        CLRA                            ; 53DA 4f
        LDB    ,Y+                      ; 53DB e6a0  Y offset
        ADDD   <<2,S                    ; 53DD e362
        TFR    D,Y                      ; 53DF 1f02
        JSR    far_bg_vram_address      ; 53E1 bdfe30  world position X, Y to background map address
        STD    <<4,S                    ; 53E4 ed64
        LDY    #door_tiles_tbl          ; 53E6 108e543d  tile list by mission and step
        LDA    <mission                 ; 53EA 9636
        LSLA                            ; 53EC 48
        LDY    A,Y                      ; 53ED 10aea6  list of the mission
        LDA    door_step                ; 53F0 b60afc
        LSLA                            ; 53F3 48
        LDY    A,Y                      ; 53F4 10aea6  tiles of the step
        LDA    <<6,S                    ; 53F7 a666  tile of this cell
        LSLA                            ; 53F9 48
        LDD    A,Y                      ; 53FA eca6
        LDX    <<4,S                    ; 53FC ae64
        STD    ,X                       ; 53FE ed84  put it into the map
        INC    <<6,S                    ; 5400 6c66  next tile
        LDA    <<6,S                    ; 5402 a666
        CMPA   #$0F                     ; 5404 810f  15 tiles
        BNE    b0_loc_53CA              ; 5406 26c2
b0_loc_5408
        LEAS   <<7,S                    ; 5408 3267
        RTS                             ; 540A 39

* Door by mission; missions 1 and 3 have none, their entries are not used
door_place_tbl
        FDB    door_place_a             ; 540B
        FDB    door_place_a             ; 540D
        FDB    door_place_b             ; 540F
        FDB    door_place_b             ; 5411

* Left edge X, X where it is out of the view, bottom Y
door_place_a
        FDB    $0220,$0250,$0240        ; 5413
door_place_b
        FDB    $09A0,$09D0,$01E0        ; 5419

* X and Y offset of the 15 tiles in pixels, top row first
door_cell_tbl
        FCB    $00,$40,$10,$40,$20,$40  ; 541F
        FCB    $00,$30,$10,$30,$20,$30  ; 5425
        FCB    $00,$20,$10,$20,$20,$20  ; 542B
        FCB    $00,$10,$10,$10,$20,$10  ; 5431
        FCB    $00,$00,$10,$00,$20,$00  ; 5437

* Tiles by mission; again only missions 0 and 2 count
door_tiles_tbl
        FDB    door_tiles_a             ; 543D
        FDB    door_tiles_a             ; 543F
        FDB    door_tiles_b             ; 5441
        FDB    door_tiles_b             ; 5443

* Tile set per door step
door_tiles_a
        FDB    door_closed_a            ; 5445  step 0: closed
        FDB    door_open                ; 5447  steps 1-3: open
        FDB    door_open                ; 5449
        FDB    door_open                ; 544B
        FDB    door_closed_a            ; 544D  step 4: closed
door_tiles_b
        FDB    door_closed_b            ; 544F
        FDB    door_open                ; 5451
        FDB    door_open                ; 5453
        FDB    door_open                ; 5455
        FDB    door_closed_b            ; 5457

* Tiles of the closed door of mission 0
door_closed_a
        FDB    $0011,$0012,$0013        ; 5459
        FDB    $0014,$0015,$0016        ; 545F
        FDB    $0017,$0018,$0019        ; 5465
        FDB    $001A,$001B,$001C        ; 546B
        FDB    $001D,$001E,$001F        ; 5471

* Tiles of the closed door of mission 2: the same picture with colour 1
door_closed_b
        FDB    $0811,$0812,$0813        ; 5477
        FDB    $0814,$0815,$0816        ; 547D
        FDB    $0817,$0818,$0819        ; 5483
        FDB    $081A,$081B,$081C        ; 5489
        FDB    $081D,$081E,$081F        ; 548F

* Open door: tile 0 everywhere, the door item of bank 5 is seen in its place
door_open
        FDB    $0000,$0000,$0000        ; 5495
        FDB    $0000,$0000,$0000        ; 549B
        FDB    $0000,$0000,$0000        ; 54A1
        FDB    $0000,$0000,$0000        ; 54A7
        FDB    $0000,$0000,$0000        ; 54AD

* Gate in the background, once per frame in missions 2 and 3. It works in the waves (mission, area_no) 2/4 (gate of the base, the boss comes out of it)
* and 3/1 (gate behind the last boss), and during the stage end sequence.
gate_run
        LDD    spawn_mission            ; 54B3 fc0b04
        CMPD   #$0204                   ; 54B6 10830204  enemy lists of the second part of mission 2
        BEQ    b0_loc_54D1              ; 54BA 2715
        CMPD   #$0301                   ; 54BC 10830301  enemy lists of the hall of the last boss
        BEQ    b0_loc_54D1              ; 54C0 270f
        LDA    <mission                 ; 54C2 9636
        LDB    <area_no                 ; 54C4 d638
        CMPD   #$0301                   ; 54C6 10830301  3/1 also when the enemy lists are not yet switched
        BEQ    b0_loc_54D1              ; 54CA 2705
        LDA    stage_end_phase          ; 54CC b60e2d  also during the stage end sequence
        BEQ    b0_loc_54DA              ; 54CF 2709  no gate now
b0_loc_54D1
        JSR    gate_boss_run            ; 54D1 bd54db  set up, entrance of the boss
        JSR    gate_animate             ; 54D4 bd5614  animation
        JSR    gate_draw                ; 54D7 bd567b  picture
b0_loc_54DA
        RTS                             ; 54DA 39

* Set the gate up when its wave begins; in missions 0-2 also run the entrance of the boss.
gate_boss_run
        LDA    gate_boss_flags          ; 54DB b60af1
        BMI    b0_loc_54FA              ; 54DE 2b1a  set up already
        LDD    spawn_mission            ; 54E0 fc0b04
        CMPD   #$0301                   ; 54E3 10830301  the waves with a gate; 3/2 does not exist
        BEQ    b0_loc_54F7              ; 54E7 270e
        CMPD   #$0204                   ; 54E9 10830204  second part of mission 2
        BEQ    b0_loc_54F7              ; 54ED 2708
        CMPD   #$0302                   ; 54EF 10830302
        BEQ    b0_loc_54F7              ; 54F3 2702
        BRA    b0_loc_5509              ; 54F5 2012
b0_loc_54F7
        JSR    gate_init                ; 54F7 bd550a  first frame of the wave
b0_loc_54FA
        LDA    <mission                 ; 54FA 9636
        CMPA   #$03                     ; 54FC 8103  mission 3: the enemy code itself asks for the gate (b1:4949, b1:56B4)
        BCC    b0_loc_5509              ; 54FE 2409
        JSR    gate_boss_trigger        ; 5500 bd553e  open the gate at the right moment
        JSR    gate_boss_step_run       ; 5503 bd5573  let the boss out, close the gate
        JSR    gate_animate             ; 5506 bd5614  gate_animate runs a second time in this frame from gate_run, so this gate opens in 32 frames instead of 64
b0_loc_5509
        RTS                             ; 5509 39

* Reset the gate variables and select the gate record by spawn_mission.
gate_init
        CLR    gate_flags               ; 550A 7f0aec
        CLR    gate_timer               ; 550D 7f0aed
        CLR    gate_frame               ; 5510 7f0aee
        CLR    gate_boss_step           ; 5513 7f0af2
        LDX    #gate_tbl                ; 5516 8e56ec  gate_index_tbl gives the entry of gate_tbl
        LDB    spawn_mission            ; 5519 f60b04
        LDY    #gate_index_tbl          ; 551C 108e5538
        LDB    B,Y                      ; 5520 e6a5
        LSLB                            ; 5522 58
        LDX    B,X                      ; 5523 ae85
        STX    gate_rec                 ; 5525 bf0aef  gate_a or gate_b
        LDB    spawn_mission            ; 5528 f60b04  mission 2 only
        CMPB   #$02                     ; 552B c102
        BNE    b0_loc_5532              ; 552D 2603  the boss of mission 3 was counted by boss_spawn (b0:64E0)
        INC    enemy_count              ; 552F 7c09ef  the boss behind the gate counts as an enemy from now on
b0_loc_5532
        LDA    #$80                     ; 5532 8680  b7 = set up
        STA    gate_boss_flags          ; 5534 b70af1
        RTS                             ; 5537 39

* Entry of gate_tbl by mission; only the entries 2 and 3 are used, the table has room for 6 missions
gate_index_tbl
        FCB    $02,$02,$02,$03,$03,$03  ; 5538

* Once: when the view has passed X = $1300 in mission 2 and at most 7 enemies are left, start song 3 and open the gate.
gate_boss_trigger
        LDA    gate_boss_flags          ; 553E b60af1
        BITA   #$40                     ; 5541 8540  b6 = done
        BNE    b0_loc_5572              ; 5543 262d  done before
        LDA    <mission                 ; 5545 9636
        CMPA   #$02                     ; 5547 8102
        BNE    b0_loc_5564              ; 5549 2619  other missions: only mark it as done
        LDD    #$1300                   ; 554B cc1300
        CMPD   <cam_x                   ; 554E 10933c
        BCC    b0_loc_5572              ; 5551 241f  not there yet
        LDA    enemy_count              ; 5553 b609ef
        CMPA   #$07                     ; 5556 8107
        BHI    b0_loc_5572              ; 5558 2218  too many enemies: wait
        LDA    #$03                     ; 555A 8603  song 3, as for the boss of mission 0 at $64DA
        JSR    sound_play               ; 555C bd44cd
        LDA    #$80                     ; 555F 8680  b7 = please move the gate
        STA    gate_flags               ; 5561 b70aec
b0_loc_5564
        CLR    gate_timer               ; 5564 7f0aed  also ends a running count
        CLR    gate_boss_step           ; 5567 7f0af2
        LDA    gate_boss_flags          ; 556A b60af1
        ORA    #$40                     ; 556D 8a40  b6 = entrance started
        STA    gate_boss_flags          ; 556F b70af1
b0_loc_5572
        RTS                             ; 5572 39

* Run the current step of the boss entrance.
gate_boss_step_run
        LDA    gate_boss_flags          ; 5573 b60af1
        BPL    b0_loc_5581              ; 5576 2a09  gate not set up
        LDA    gate_boss_step           ; 5578 b60af2
        LSLA                            ; 557B 48
        LDX    #gate_boss_tbl           ; 557C 8e5582  create, close, wait for the end
        JSR    [A,X]                    ; 557F ad96
b0_loc_5581
        RTS                             ; 5581 39
gate_boss_tbl
        FDB    gate_boss_enter          ; 5582
        FDB    gate_boss_wait           ; 5584  close the gate behind him
        FDB    gate_boss_end            ; 5586  wait until it is closed

* Step 0: when the gate is open create the boss.
gate_boss_enter
        LDA    gate_flags               ; 5588 b60aec
        BITA   #$01                     ; 558B 8501  b0 = open
        BEQ    b0_loc_559A              ; 558D 270b  still closed or moving
        JSR    boss_create              ; 558F bd55c1
        BCC    b0_loc_559A              ; 5592 2406  ninth record in use: next frame again
        INC    gate_boss_step           ; 5594 7c0af2  he is out: next step
        CLR    gate_timer               ; 5597 7f0aed
b0_loc_559A
        RTS                             ; 559A 39

* Step 1: after $80 frames move the gate again (close it).
gate_boss_wait
        INC    gate_timer               ; 559B 7c0aed
        LDA    gate_timer               ; 559E b60aed
        CMPA   #$80                     ; 55A1 8180  128 frames for the boss to come out
        BCS    b0_loc_55B0              ; 55A3 250b
        LDA    gate_flags               ; 55A5 b60aec
        ORA    #$80                     ; 55A8 8a80  b7 = please move the gate
        STA    gate_flags               ; 55AA b70aec
        INC    gate_boss_step           ; 55AD 7c0af2  wait for the closing
b0_loc_55B0
        RTS                             ; 55B0 39

* Step 2: when the gate is closed mark the entrance as finished. The step number stays 2.
gate_boss_end
        LDA    gate_flags               ; 55B1 b60aec
        BITA   #$01                     ; 55B4 8501  still open
        BNE    b0_loc_55C0              ; 55B6 2608  wait
        LDA    gate_boss_flags          ; 55B8 b60af1
        ORA    #$01                     ; 55BB 8a01  b0 = finished; no code reads it
        STA    gate_boss_flags          ; 55BD b70af1
b0_loc_55C0
        RTS                             ; 55C0 39

* Create the boss of mission 2 from gate_boss_pos in the ninth enemy record. Out: carry set = created, clear = the record is in use.
boss_create
        PSHS   Y,X                      ; 55C1 3430
        LDX    #enemy9                  ; 55C3 8e0706
        TST    ,X                       ; 55C6 6d84  b7 = record in use
        BPL    b0_loc_55CE              ; 55C8 2a04  record is free
        ANDCC  #$FE                     ; 55CA 1cfe  never executed: the record is always free here
        BRA    b0_loc_560B              ; 55CC 203d
b0_loc_55CE
        LDY    #gate_boss_pos           ; 55CE 108e560d
        JSR    object_reset             ; 55D2 bd6350  clears hold, carried item and counters
        CLR    <$45,X                   ; 55D5 6f8845
        LDA    #$C1                     ; 55D8 86c1  active, in play, motion mode 1
        STA    ,X                       ; 55DA a784
        LDA    #$57                     ; 55DC 8657
        STA    <$1B,X                   ; 55DE a7881b  state $17, b6 set
        LDA    ,Y+                      ; 55E1 a6a0  type 7
        STA    <<1,X                    ; 55E3 a701
        JSR    type_to_index            ; 55E5 bd6480  no change for type 7
        SUBA   #$02                     ; 55E8 8002  +$17 = type - 2 = 5
        STA    <$17,X                   ; 55EA a78817
        LDD    ,Y++                     ; 55ED eca1  position X, Y, Z
        STD    <<4,X                    ; 55EF ed04
        LDD    ,Y++                     ; 55F1 eca1
        STD    <<6,X                    ; 55F3 ed06
        LDD    ,Y++                     ; 55F5 eca1
        STD    <<8,X                    ; 55F7 ed08
        LDA    <<1,X                    ; 55F9 a601  energy by type, mission and difficulty
        JSR    enemy_energy             ; 55FB bd6419
        STB    <$1F,X                   ; 55FE e7881f  energy
        LDA    <$17,X                   ; 5601 a68817
        ORA    #$80                     ; 5604 8a80  b7 of +$17 = boss: his end finishes the mission
        STA    <$17,X                   ; 5606 a78817
        ORCC   #$01                     ; 5609 1a01  created
b0_loc_560B
        PULS   X,Y,PC                   ; 560B 35b0

* Type 7, then X $13C8, Y $0138, Z $0130 (inside the gate)
gate_boss_pos
        FCB    $07,$13,$C8,$01,$38,$01,$30 ; 560D

* Start and run the gate animation, once per frame (twice in mission 2). gate_flags: b7 = start request, b6 = running, b0 = open.
gate_animate
        LDA    gate_flags               ; 5614 b60aec
        BITA   #$40                     ; 5617 8540  running
        BNE    b0_loc_562F              ; 5619 2614  go on with it
        BITA   #$80                     ; 561B 8580  no request
        BEQ    b0_loc_5632              ; 561D 2713  gate stands still
        LDA    gate_flags               ; 561F b60aec
        ORA    #$40                     ; 5622 8a40  b6 = running
        STA    gate_flags               ; 5624 b70aec
        JSR    gate_anim_reset          ; 5627 bd564c  first frame, first tick
        JSR    gate_in_view             ; 562A bd5633
        BCC    b0_loc_5632              ; 562D 2403  out of the picture: the first tick is skipped, the later ones are not
b0_loc_562F
        JSR    gate_anim_step           ; 562F bd5653
b0_loc_5632
        RTS                             ; 5632 39

* Test the view. Out: carry set = the gate is inside it, X = gate record.
gate_in_view
        LDX    gate_rec                 ; 5633 be0aef
        LDD    <cam_x                   ; 5636 dc3c
        CMPD   <<4,X                    ; 5638 10a304  right edge is left of the view
        BCC    b0_loc_5649              ; 563B 240c
        ADDD   #$0100                   ; 563D c30100  right edge of the view, 256 pixels
        CMPD   ,X                       ; 5640 10a384
        BCS    b0_loc_5649              ; 5643 2504  left edge is right of the view
        ORCC   #$01                     ; 5645 1a01  visible
        BRA    b0_loc_564B              ; 5647 2002
b0_loc_5649
        ANDCC  #$FE                     ; 5649 1cfe
b0_loc_564B
        RTS                             ; 564B 39

* Reset the animation counters.
gate_anim_reset
        CLR    gate_frame               ; 564C 7f0aee
        CLR    gate_timer               ; 564F 7f0aed
        RTS                             ; 5652 39

* One tick of the animation: next frame after +6 ticks; after +7 frames toggle b0 (open/closed) and drop the other flags.
gate_anim_step
        INC    gate_timer               ; 5653 7c0aed
        LDA    gate_timer               ; 5656 b60aed
        LDX    gate_rec                 ; 5659 be0aef
        CMPA   <<6,X                    ; 565C a106  ticks per frame
        BCS    b0_loc_567A              ; 565E 251a  frame stays
        CLR    gate_timer               ; 5660 7f0aed
        INC    gate_frame               ; 5663 7c0aee  next frame
        LDA    gate_frame               ; 5666 b60aee
        CMPA   <<7,X                    ; 5669 a107  number of frames
        BCS    b0_loc_567A              ; 566B 250d  more frames to come
        LDA    gate_flags               ; 566D b60aec  last frame shown: the gate has changed its state
        EORA   #$01                     ; 5670 8801  closed to open or back
        ANDA   #$01                     ; 5672 8401  clears b7 and b6: ready for the next request
        STA    gate_flags               ; 5674 b70aec
        CLR    gate_frame               ; 5677 7f0aee  the last frame of one direction is the first of the other
b0_loc_567A
        RTS                             ; 567A 39

* Every 4 frames write the tiles of the current gate frame into the background map, while the gate is visible.
gate_draw
        LEAS   <<-$0F,S                 ; 567B 3271  1,S tile pointer, 3,S cell pointer, 5,S counter, 6,S tiles, 7,S left X, 9,S bottom Y, $0B,S X, $0D,S Y
        LDA    <frame_count             ; 567D 9651
        ANDA   #$03                     ; 567F 8403  every fourth frame
        BNE    b0_loc_56E9              ; 5681 2666
        JSR    gate_in_view             ; 5683 bd5633
        BCC    b0_loc_56E9              ; 5686 2461  not visible
        LDX    gate_rec                 ; 5688 be0aef
        LDA    gate_frame               ; 568B b60aee  0 when the gate stands still
        LDB    gate_flags               ; 568E f60aec
        BITB   #$01                     ; 5691 c501
        BEQ    b0_loc_5698              ; 5693 2703  closed or opening: frames in order
        COMA                            ; 5695 43  open: number of frames - 1 - frame, so it stays on the last frame and closes backwards
        ADDA   <<7,X                    ; 5696 ab07
b0_loc_5698
        STA    ,S                       ; 5698 a7e4  frame number to show
        LSLA                            ; 569A 48
        ADDA   #$0B                     ; 569B 8b0b  frame pointers start at +$0B
        LDY    A,X                      ; 569D 10ae86
        STY    <<1,S                    ; 56A0 10af61  tiles of the frame
        LDY    <<9,X                    ; 56A3 10ae09  cell offsets
        STY    <<3,S                    ; 56A6 10af63
        CLR    <<5,S                    ; 56A9 6f65
        LDA    <<8,X                    ; 56AB a608  tiles per frame
        STA    <<6,S                    ; 56AD a766
        LDD    ,X                       ; 56AF ec84  left X and bottom Y
        STD    <<7,S                    ; 56B1 ed67
        LDD    <<2,X                    ; 56B3 ec02
        STD    <<9,S                    ; 56B5 ed69
b0_loc_56B7
        LDX    <<3,S                    ; 56B7 ae63  loop over the tiles
        CLRA                            ; 56B9 4f
        LDB    ,X                       ; 56BA e684
        ANDB   #$F0                     ; 56BC c4f0  high nibble = X offset in tiles of 16 pixels
        ADDD   <<7,S                    ; 56BE e367  plus left edge
        STD    <<$0B,S                  ; 56C0 ed6b
        CLRA                            ; 56C2 4f
        LDB    ,X+                      ; 56C3 e680  low nibble = Y offset
        LSLB                            ; 56C5 58
        LSLB                            ; 56C6 58
        LSLB                            ; 56C7 58
        LSLB                            ; 56C8 58
        ADDD   <<9,S                    ; 56C9 e369  times 16 plus bottom edge
        STD    <<$0D,S                  ; 56CB ed6d
        STX    <<3,S                    ; 56CD af63  next cell
        LDX    <<$0B,S                  ; 56CF ae6b
        LDY    <<$0D,S                  ; 56D1 10ae6d
        JSR    far_bg_vram_address      ; 56D4 bdfe30  world position to background map address
        TFR    D,Y                      ; 56D7 1f02
        LDX    <<1,S                    ; 56D9 ae61
        LDD    ,X++                     ; 56DB ec81  next tile of the frame
        STX    <<1,S                    ; 56DD af61
        STD    ,Y                       ; 56DF eda4  put the tile into the map
        INC    <<5,S                    ; 56E1 6c65
        LDA    <<5,S                    ; 56E3 a665
        CMPA   <<6,S                    ; 56E5 a166  all tiles
        BNE    b0_loc_56B7              ; 56E7 26ce
b0_loc_56E9
        LEAS   <<$0F,S                  ; 56E9 326f
        RTS                             ; 56EB 39

* By gate_index_tbl: gate of mission 2 (three times), gate of mission 3
gate_tbl
        FDB    gate_a                   ; 56EC
        FDB    gate_a                   ; 56EE
        FDB    gate_a                   ; 56F0
        FDB    gate_b                   ; 56F2

* Gate of mission 2: left X, bottom Y, right X; ticks per frame, frames, tiles; list of cell offsets, then the frames
gate_a  FDB    $13A0,$0270,$13F0        ; 56F4
        FCB    $10,$04,$1E              ; 56FA  16 ticks, 4 frames, 30 tiles
        FDB    gate_a_cells             ; 56FD  cell offsets
        FDB    gate_a_frame0            ; 56FF  frames, closed to open
        FDB    gate_a_frame1            ; 5701
        FDB    gate_a_frame2            ; 5703
        FDB    gate_a_frame3            ; 5705

* Gate of mission 3, behind the last boss; same format
gate_b  FDB    $1AC0,$01B0,$1AF0        ; 5707
        FCB    $10,$03,$0F              ; 570D  16 ticks, 3 frames, 15 tiles
        FDB    gate_b_cells             ; 5710  cell offsets
        FDB    gate_b_frame0            ; 5712  frames, closed to open
        FDB    gate_b_frame1            ; 5714
        FDB    gate_b_frame2            ; 5716

* Cell offsets, high nibble X, low nibble Y in tiles; 5 x 6 tiles, top row first
gate_a_cells
        FCB    $05,$15,$25,$35,$45      ; 5718
        FCB    $04,$14,$24,$34,$44      ; 571D
        FCB    $03,$13,$23,$33,$43      ; 5722
        FCB    $02,$12,$22,$32,$42      ; 5727
        FCB    $01,$11,$21,$31,$41      ; 572C
        FCB    $00,$10,$20,$30,$40      ; 5731

* 3 x 5 tiles, top row first
gate_b_cells
        FCB    $04,$14,$24              ; 5736
        FCB    $03,$13,$23              ; 5739
        FCB    $02,$12,$22              ; 573C
        FCB    $01,$11,$21              ; 573F
        FCB    $00,$10,$20              ; 5742

* Tile words of the gate frames, in the order of gate_a_cells. Frame 0: closed. gate_b continues at $5835
gate_a_frame0
        FDB    $3770,$3771,$3772,$3773,$3774 ; 5745
        FDB    $3775,$3776,$3777,$3778,$3779 ; 574F
        FDB    $377A,$377B,$377C,$377D,$377E ; 5759
        FDB    $377F,$3780,$3781,$3782,$3783 ; 5763
        FDB    $3784,$3785,$3786,$3787,$3788 ; 576D
        FDB    $3789,$378A,$378B,$378C,$378D ; 5777

* Frame 1: one third open; b6 of the high byte mirrors the tile for the right half
gate_a_frame1
        FDB    $378E,$378F,$37AC,$778F,$778E ; 5781
        FDB    $3793,$3794,$37AC,$7794,$7793 ; 578B
        FDB    $3798,$3799,$37AC,$7799,$7798 ; 5795
        FDB    $379D,$379E,$37AC,$779E,$779D ; 579F
        FDB    $37A2,$37A3,$37AC,$77A3,$77A2 ; 57A9
        FDB    $37A7,$37A8,$37AC,$77A8,$77A7 ; 57B3

* Frame 2: two thirds open
gate_a_frame2
        FDB    $3790,$3791,$37AC,$7791,$7790 ; 57BD
        FDB    $3795,$3796,$37AC,$7796,$7795 ; 57C7
        FDB    $379A,$379B,$37AC,$779B,$779A ; 57D1
        FDB    $379F,$37A0,$37AC,$77A0,$779F ; 57DB
        FDB    $37A4,$37A5,$37AC,$77A5,$77A4 ; 57E5
        FDB    $37A9,$37AA,$37AC,$77AA,$77A9 ; 57EF

* Frame 3: open, only the edges are left
gate_a_frame3
        FDB    $3792,$3700,$3700,$3700,$7792 ; 57F9
        FDB    $3797,$3700,$3700,$3700,$7797 ; 5803
        FDB    $379C,$3700,$3700,$3700,$779C ; 580D
        FDB    $37A1,$3700,$3700,$3700,$77A1 ; 5817
        FDB    $37A6,$3700,$3700,$3700,$77A6 ; 5821
        FDB    $37AB,$3700,$3700,$3700,$77AB ; 582B

* Background tiles of gate_b (b0:5707), 3 frames of 15 tiles.
gate_b_frame0
        FDB    $57D8,$17D7,$17D8        ; 5835
        FDB    $57DB,$17DA,$17DB        ; 583B
        FDB    $57DE,$17DD,$17DE        ; 5841
        FDB    $57E1,$17E0,$17E1        ; 5847
        FDB    $57E4,$17E3,$17E4        ; 584D
gate_b_frame1
        FDB    $57D9,$17E5,$17D9        ; 5853
        FDB    $57DC,$17E5,$17DC        ; 5859
        FDB    $57DF,$17E5,$17DF        ; 585F
        FDB    $57E2,$17E5,$17E2        ; 5865
        FDB    $57E6,$17E5,$17E6        ; 586B
gate_b_frame2
        FDB    $17E5,$17E5,$17E5        ; 5871
        FDB    $17E5,$17E5,$17E5        ; 5877
        FDB    $17E5,$17E5,$17E5        ; 587D
        FDB    $17E5,$17E5,$17E5        ; 5883
        FDB    $17E5,$17E5,$17E5        ; 5889

* Enemies that break through a wall: mission 0 area 1 (one enemy) and mission 3 area 0 (two). Called once per pass by mission0_events and mission3_events.
* Adds them to enemy_count once in advance, so that the area cannot count as cleared before they have come.
wall_event
        LDA    wall_enemies_counted     ; 588F b60b19  b7 = counted already
        BMI    b0_loc_58C0              ; 5892 2b2c
        LDA    <mission                 ; 5894 9636  A:B = mission and area
        LDB    <area_no                 ; 5896 d638
        CMPD   #$0001                   ; 5898 10830001  mission 0, area 1
        BEQ    b0_loc_58A6              ; 589C 2708
        CMPD   #$0300                   ; 589E 10830300  mission 3, area 0
        BEQ    b0_loc_58B0              ; 58A2 270c
        BRA    b0_loc_58E9              ; 58A4 2043  anywhere else no enemy hides behind a wall
b0_loc_58A6
        LDA    enemy_count              ; 58A6 b609ef
        ADDA   #$01                     ; 58A9 8b01  one enemy
        STA    enemy_count              ; 58AB b709ef  far less than 9 enemies are alive here
        BRA    b0_loc_58B8              ; 58AE 2008
b0_loc_58B0
        LDA    enemy_count              ; 58B0 b609ef
        ADDA   #$02                     ; 58B3 8b02  two enemies
        STA    enemy_count              ; 58B5 b709ef
b0_loc_58B8
        LDA    wall_enemies_counted     ; 58B8 b60b19
        ORA    #$80                     ; 58BB 8a80  count only once per game mission
        STA    wall_enemies_counted     ; 58BD b70b19
b0_loc_58C0
        LDA    <mission                 ; 58C0 9636  from here on: start the walls
        CMPA   #$00                     ; 58C2 8100
        BNE    b0_loc_58DF              ; 58C4 2619  not mission 0
        LDA    wall_broken              ; 58C6 b60e15
        BITA   #$02                     ; 58C9 8502  b1 = wall 1 is broken: done
        BNE    b0_loc_58E9              ; 58CB 261c  nothing left to do in this area
        LDA    wall_break_req2          ; 58CD b60e14
        ANDA   #$41                     ; 58D0 8441  slot 1 of the requests belongs to wall 1
        CMPA   #$41                     ; 58D2 8141  b6 and wall 1: the break is running
        BEQ    b0_loc_58E9              ; 58D4 2713  the wall is falling: wait
        LDA    #$01                     ; 58D6 8601  wall 1; wall 0 is never requested although its data exist
        STA    <tmp0                    ; 58D8 9700
        JSR    wall_event_m0            ; 58DA bd58ea
        BRA    b0_loc_58E9              ; 58DD 200a
b0_loc_58DF
        CMPA   #$03                     ; 58DF 8103  mission 3
        BNE    b0_loc_58E9              ; 58E1 2606  missions 1 and 2 have no such walls
        JSR    walls_pick_m3            ; 58E3 bd59dd  choose the walls once
        JSR    walls_run_m3             ; 58E6 bd5a47  then run them
b0_loc_58E9
        RTS                             ; 58E9 39

* Mission 0: break wall 1 as soon as a player stands within 40 pixels of it in x. In: tmp0 = wall number.
wall_event_m0
        LDY    #wall1_enemy_pos         ; 58EA 108e5995  x of the wall enemy: $02E8
        LDX    #player1                 ; 58EE 8e03a2  player 1 first
        JSR    wall_player_near         ; 58F1 bd5907
        BCC    b0_loc_58FB              ; 58F4 2405  player 1 is not there, or no free enemy record
        JSR    wall_break_start         ; 58F6 bd5935
        BRA    b0_loc_5906              ; 58F9 200b  one player is enough
b0_loc_58FB
        LDX    #player2                 ; 58FB 8e0400
        JSR    wall_player_near         ; 58FE bd5907
        BCC    b0_loc_5906              ; 5901 2403  player 2 neither
        JSR    wall_break_start         ; 5903 bd5935
b0_loc_5906
        RTS                             ; 5906 39

* In: X player, Y position (x, y, z). Out: carry set = closer than 40 pixels in x and an enemy record is free, tmp1 = that record. X, Y kept.
* Neither the depth nor the state of the player is looked at.
wall_player_near
        PSHS   X                        ; 5907 3410
        LDD    <<4,X                    ; 5909 ec04
        SUBD   ,Y                       ; 590B a3a4  distance in x
        BPL    b0_loc_5914              ; 590D 2a05
        COMA                            ; 590F 43  absolute value
        COMB                            ; 5910 53
        ADDD   #$0001                   ; 5911 c30001
b0_loc_5914
        CMPD   #$0028                   ; 5914 10830028  40 pixels
        BCC    b0_loc_5931              ; 5918 2417  too far away
        LDX    #enemies                 ; 591A 8e045e  look for a record for the enemy
b0_loc_591D
        TST    ,X                       ; 591D 6d84  b7 = record in use
        BPL    b0_loc_592B              ; 591F 2a0a
        LEAX   <$55,X                   ; 5921 308855
        CMPX   #$0706                   ; 5924 8c0706  records 0-7, the ninth is kept for the boss
        BNE    b0_loc_591D              ; 5927 26f4  try the next one
        BRA    b0_loc_5931              ; 5929 2006  all 8 records in use: no break in this pass. Not reached in play, mission 0 never has 8 enemies
b0_loc_592B
        STX    <tmp1                    ; 592B 9f01  result: the free record
        ORCC   #$01                     ; 592D 1a01
        BRA    b0_loc_5933              ; 592F 2002  X is restored, so the record is passed in tmp1
b0_loc_5931
        ANDCC  #$FE                     ; 5931 1cfe  carry clear: do not start
b0_loc_5933
        PULS   X,PC                     ; 5933 3590

* Request the break of wall tmp0 (0 or 1) and create the enemy behind it in the record tmp1. In: Y is replaced. X, Y kept.
wall_break_start
        PSHS   Y,X                      ; 5935 3430
        LDX    #wall_break_req          ; 5937 8e0e13  tmp0 also selects the slot
        LDA    <tmp0                    ; 593A 9600
        LEAX   A,X                      ; 593C 3086  request slot = wall number
        ANDA   #$01                     ; 593E 8401  the number goes into the low bits
        ORA    #$80                     ; 5940 8a80  b7 = request; b5:5880 creates the breaking wall from it
        STA    ,X                       ; 5942 a784
        LDX    #wall_rec1               ; 5944 8e0a98
        LDY    #wall_rec_init1          ; 5947 108e5984
        LDA    <tmp0                    ; 594B 9600
        BEQ    b0_loc_5956              ; 594D 2707  wall 0
        LDX    #wall_rec2               ; 594F 8e0a9e  wall 1
        LDY    #wall_rec_init2          ; 5952 108e5988
b0_loc_5956
        LDA    ,X                       ; 5956 a684  b7 = the enemy exists already
        BMI    b0_loc_5964              ; 5958 2b0a  do not create it twice
        PSHS   Y,X                      ; 595A 3430
        LDY    <<2,Y                    ; 595C 10ae22  start position from the ROM record
        JSR    wall_enemy_create        ; 595F bd599e
        PULS   X,Y                      ; 5962 3530
b0_loc_5964
        LDA    #$80                     ; 5964 8680  mark the enemy as created
        STA    ,X                       ; 5966 a784
        CLR    <<1,X                    ; 5968 6f01
        LDA    ,Y                       ; 596A a6a4
        STA    <<2,X                    ; 596C a702  the other fields are only written, nobody reads them
        LDA    <<1,Y                    ; 596E a621
        STA    <<3,X                    ; 5970 a703
        CMPA   #$01                     ; 5972 8101
        BLS    b0_loc_597C              ; 5974 2306  always taken, the count is 1 in both records
        LDA    ,X                       ; 5976 a684
        ORA    #$20                     ; 5978 8a20  more than one enemy: b5. Not reached with the data of the ROM
        STA    ,X                       ; 597A a784
b0_loc_597C
        LDY    <<2,Y                    ; 597C 10ae22  position for a further enemy
        STY    <<4,X                    ; 597F 10af04
        PULS   X,Y,PC                   ; 5982 35b0

* For wall_rec: 0, count, pointer to the start position of the enemy (x, y, z).
wall_rec_init1
        FCB    $00,$01                  ; 5984
        FDB    wall0_enemy_pos          ; 5986  wall 0 is never requested, so this enemy never appears
wall_rec_init2
        FCB    $00,$01                  ; 5988
        FDB    wall1_enemy_pos          ; 598A
wall0_enemy_pos
        FDB    $0258,$014C,$0170        ; 598C  x, y, z of the enemy
        FCB    $00,$00,$00              ; 5992  not used
wall1_enemy_pos
        FDB    $02E8,$0140,$0100        ; 5995  x also serves as the place where the player starts the break
        FCB    $00,$00,$00              ; 599B  not used

* Create the enemy that comes through a wall. In: Y start position (x, y, z), tmp1 enemy record. Out: X = record. enemy_count is not changed (b0:588F did it).
wall_enemy_create
        LDX    <tmp1                    ; 599E 9e01  X = the free record
        LDA    #$C1                     ; 59A0 86c1  active, in play, motion mode 1
        STA    ,X                       ; 59A2 a784
        LDA    #$04                     ; 59A4 8604  mission 0: type 4
        LDB    <mission                 ; 59A6 d636
        BEQ    b0_loc_59AC              ; 59A8 2702
        LDA    #$07                     ; 59AA 8607  mission 3: type 7
b0_loc_59AC
        STA    <<1,X                    ; 59AC a701
        SUBA   #$02                     ; 59AE 8002  +$17 = type index
        STA    <$17,X                   ; 59B0 a78817  +$17 = index of the type, here type - 2
        LDA    #$17                     ; 59B3 8617  state $17: poses $20/$21 in turn for 32 calls, then idle (b1:5061)
        STA    <$1B,X                   ; 59B5 a7881b
        LDA    #$00                     ; 59B8 8600  looks to the right
        STA    <<3,X                    ; 59BA a703
        LDD    ,Y++                     ; 59BC eca1  x
        STD    <<4,X                    ; 59BE ed04
        LDD    ,Y++                     ; 59C0 eca1  depth
        STD    <<6,X                    ; 59C2 ed06
        LDD    ,Y++                     ; 59C4 eca1  height
        STD    <<8,X                    ; 59C6 ed08
        CLR    <<$0A,X                  ; 59C8 6f0a  fractions of the position
        CLR    <<$0B,X                  ; 59CA 6f0b
        CLR    <<$0C,X                  ; 59CC 6f0c
        LDA    <<1,X                    ; 59CE a601
        JSR    enemy_energy             ; 59D0 bd6419  B = energy for this type and mission
        STB    <$1F,X                   ; 59D3 e7881f  energy
        JSR    object_reset             ; 59D6 bd6350
        CLR    <$45,X                   ; 59D9 6f8845  not camera relative
        RTS                             ; 59DC 39

* Mission 3: once cam_x reaches $18C0 choose two different walls of 2-5 at random and put them into the request slots, without b7.
walls_pick_m3
        LDA    wall_pick_done           ; 59DD b60a95  b7 = chosen already
        BMI    b0_loc_5A16              ; 59E0 2b34  nothing left to choose
        LDD    <cam_x                   ; 59E2 dc3c
        CMPD   #$18C0                   ; 59E4 108318c0  the walls stand at x $1920-$19E0, right of the picture
        BCS    b0_loc_5A16              ; 59E8 252c  walls are not near yet
        JSR    random                   ; 59EA bd45b1
        ANDA   #$1F                     ; 59ED 841f  32 entries give the 8 pairs different weights
        LDX    #wall_pair_weights       ; 59EF 8e5a27
        LDA    A,X                      ; 59F2 a686  A = number of the pair, 0-7
        LDX    #wall_pairs              ; 59F4 8e5a17
        LSLA                            ; 59F7 48  2 bytes per pair
        LEAX   A,X                      ; 59F8 3086
        LDA    ,X+                      ; 59FA a680  first wall
        STA    wall_break_req           ; 59FC b70e13
        LDA    #$00                     ; 59FF 8600  the first enemy comes at once
        STA    wall_delay1              ; 5A01 b70a96
        LDB    ,X                       ; 5A04 e684  second wall
        STB    wall_break_req2          ; 5A06 f70e14
        LDB    #$80                     ; 5A09 c680  the second one 128 passes later
        STB    wall_delay2              ; 5A0B f70a97
        LDA    wall_pick_done           ; 5A0E b60a95
        ORA    #$80                     ; 5A11 8a80  only once
        STA    wall_pick_done           ; 5A13 b70a95
b0_loc_5A16
        RTS                             ; 5A16 39

* Pairs of walls: first to break, second to break.
wall_pairs
        FCB    $03,$02                  ; 5A17  pair 0, chosen in 5 of 32 cases
        FCB    $04,$02                  ; 5A19  pair 1, 7 of 32
        FCB    $05,$02                  ; 5A1B  pair 2, 5 of 32
        FCB    $03,$04                  ; 5A1D  pair 3, 1 of 32
        FCB    $04,$03                  ; 5A1F  pair 4, 4 of 32
        FCB    $03,$05                  ; 5A21  pair 5, 3 of 32
        FCB    $02,$04                  ; 5A23  pair 6, 2 of 32
        FCB    $05,$03                  ; 5A25  pair 7, 5 of 32

* Pair number by random value 0-31.
wall_pair_weights
        FCB    $00,$00,$00,$00,$00,$01,$01,$01,$01,$01,$01,$01,$02,$02,$02,$02 ; 5A27
        FCB    $02,$03,$04,$04,$04,$04,$05,$05,$05,$06,$06,$07,$07,$07,$07,$07 ; 5A37

* Mission 3: run the delay and the start of each chosen wall that is neither broken nor requested. Called every pass.
walls_run_m3
        LDA    wall_pick_done           ; 5A47 b60a95  not chosen yet
        BPL    b0_loc_5A8A              ; 5A4A 2a3e  cam_x has not reached the walls
        LDA    wall_break_req           ; 5A4C b60e13
        ANDA   #$07                     ; 5A4F 8407  wall number 2-5
        LDX    #wall_bits               ; 5A51 8e5a8b
        LDA    A,X                      ; 5A54 a686  its bit in wall_broken
        PSHS   A                        ; 5A56 3402
        LDA    wall_broken              ; 5A58 b60e15
        BITA   ,S+                      ; 5A5B a5e0  broken already: done
        BNE    b0_loc_5A6B              ; 5A5D 260c  go on with the second wall
        LDA    wall_break_req           ; 5A5F b60e13
        BITA   #$C0                     ; 5A62 85c0  b7 requested, b6 running
        BNE    b0_loc_5A6B              ; 5A64 2605
        CLR    <tmp0                    ; 5A66 0f00  slot number; the routine does not use it
        JSR    wall_start_1             ; 5A68 bd5a91
b0_loc_5A6B
        LDA    wall_break_req2          ; 5A6B b60e14  the same for the second wall
        ANDA   #$07                     ; 5A6E 8407
        LDX    #wall_bits               ; 5A70 8e5a8b
        LDA    A,X                      ; 5A73 a686
        PSHS   A                        ; 5A75 3402
        LDA    wall_broken              ; 5A77 b60e15
        BITA   ,S+                      ; 5A7A a5e0  broken already
        BNE    b0_loc_5A8A              ; 5A7C 260c
        LDA    wall_break_req2          ; 5A7E b60e14
        BITA   #$C0                     ; 5A81 85c0  requested or running
        BNE    b0_loc_5A8A              ; 5A83 2605
        LDA    #$01                     ; 5A85 8601  slot number, not used
        JSR    wall_start_2             ; 5A87 bd5abb
b0_loc_5A8A
        RTS                             ; 5A8A 39

* Bit in wall_broken by wall number 0-5. Walls 0 and 1 are not looked up here; bank 5 has its own table at b5:5E1D.
wall_bits
        FCB    $00,$00,$01,$02,$04,$08  ; 5A8B

* First chosen wall: count its delay down, then create the enemy behind it and request the break.
wall_start_1
        LDA    wall_delay1              ; 5A91 b60a96
        BNE    b0_loc_5AB7              ; 5A94 2621  still waiting
        JSR    enemy_find_free          ; 5A96 bd5ae5
        BCC    b0_loc_5ABA              ; 5A99 241f  no free record: try again in the next pass
        STX    <tmp1                    ; 5A9B 9f01
        LDY    #wall_enemy_pos_tbl      ; 5A9D 108e5afb
        LDA    wall_break_req           ; 5AA1 b60e13
        ANDA   #$07                     ; 5AA4 8407  wall number
        LSLA                            ; 5AA6 48
        LDY    A,Y                      ; 5AA7 10aea6  Y = position of the enemy behind this wall
        JSR    wall_enemy_create        ; 5AAA bd599e
        LDA    wall_break_req           ; 5AAD b60e13
        ORA    #$80                     ; 5AB0 8a80  b7 = request, served by b5:5880 in the same pass or the next
        STA    wall_break_req           ; 5AB2 b70e13
        BRA    b0_loc_5ABA              ; 5AB5 2003
b0_loc_5AB7
        DEC    wall_delay1              ; 5AB7 7a0a96  never executed: the delay of the first wall is always 0
b0_loc_5ABA
        RTS                             ; 5ABA 39

* The same for the second chosen wall. Its enemy starts 128 passes after the first one.
wall_start_2
        LDA    wall_delay2              ; 5ABB b60a97
        BNE    b0_loc_5AE1              ; 5ABE 2621  still waiting
        JSR    enemy_find_free          ; 5AC0 bd5ae5
        BCC    b0_loc_5AE4              ; 5AC3 241f  no free record: try again in the next pass
        STX    <tmp1                    ; 5AC5 9f01
        LDY    #wall_enemy_pos_tbl      ; 5AC7 108e5afb
        LDA    wall_break_req2          ; 5ACB b60e14
        ANDA   #$07                     ; 5ACE 8407  wall number
        LSLA                            ; 5AD0 48
        LDY    A,Y                      ; 5AD1 10aea6  Y = position of the enemy
        JSR    wall_enemy_create        ; 5AD4 bd599e
        LDA    wall_break_req2          ; 5AD7 b60e14
        ORA    #$80                     ; 5ADA 8a80  b7 = request
        STA    wall_break_req2          ; 5ADC b70e14
        BRA    b0_loc_5AE4              ; 5ADF 2003
b0_loc_5AE1
        DEC    wall_delay2              ; 5AE1 7a0a97  one pass less
b0_loc_5AE4
        RTS                             ; 5AE4 39

* Out: carry set and X = first free record of the enemies 0-7; carry clear = all in use. The ninth record is kept for the boss.
enemy_find_free
        LDX    #enemies                 ; 5AE5 8e045e
b0_loc_5AE8
        TST    ,X                       ; 5AE8 6d84  b7 = in use
        BPL    b0_loc_5AF8              ; 5AEA 2a0c
        LEAX   <$55,X                   ; 5AEC 308855
        CMPX   #$0706                   ; 5AEF 8c0706  record 9 = boss
        BNE    b0_loc_5AE8              ; 5AF2 26f4
        ANDCC  #$FE                     ; 5AF4 1cfe  all 8 in use. Not reached in play: few enemies are alive when the walls break
        BRA    b0_loc_5AFA              ; 5AF6 2002
b0_loc_5AF8
        ORCC   #$01                     ; 5AF8 1a01
b0_loc_5AFA
        RTS                             ; 5AFA 39

* Start position (x, y, z) by wall number. 0-2 share one entry.
wall_enemy_pos_tbl
        FDB    wall2_enemy_pos          ; 5AFB
        FDB    wall2_enemy_pos          ; 5AFD
        FDB    wall2_enemy_pos          ; 5AFF
        FDB    wall3_enemy_pos          ; 5B01
        FDB    wall4_enemy_pos          ; 5B03
        FDB    wall5_enemy_pos          ; 5B05
wall2_enemy_pos
        FDB    $1938,$0058,$0100        ; 5B07
wall3_enemy_pos
        FDB    $1968,$0058,$0100        ; 5B0D
wall4_enemy_pos
        FDB    $1998,$0058,$0100        ; 5B13
wall5_enemy_pos
        FDB    $19C8,$0058,$0100        ; 5B19

* Draw the holes of the broken walls of mission 3 and of the walls that are breaking right now. Called every pass in missions 0 and 3.
* Bug: hole_index is raised by 2 for a broken wall and not put back. With walls 4 and 5 the end value 4 is jumped over: 258 turns per pass,
* measured 1.44 instead of 1.08 frames per pass. The picture stays right only because b5:5DFD never sets a second bit of wall_broken.
wall_holes_draw
        CLR    hole_index               ; 5B1F 7f0a92
        LDA    #$01                     ; 5B22 8601  bit 0 = wall 2 in mission 3
        STA    hole_mask                ; 5B24 b70a93
b0_loc_5B27
        LDA    wall_broken              ; 5B27 b60e15
        ANDA   hole_mask                ; 5B2A b40a93  bit of this wall
        BEQ    b0_loc_5B3E              ; 5B2D 270f  no: nothing to draw
        TST    <mission                 ; 5B2F 0d36  mission 0 draws only while the wall breaks
        BEQ    b0_loc_5B3E              ; 5B31 270b  mission 0 draws only while the wall breaks
        LDA    hole_index               ; 5B33 b60a92
        ADDA   #$02                     ; 5B36 8b02  bits 0-3 are the walls 2-5; the 2 is never taken off again
        STA    hole_index               ; 5B38 b70a92  the counter of the loop itself is changed
        JSR    wall_hole_draw           ; 5B3B bd5b73
b0_loc_5B3E
        LSL    hole_mask                ; 5B3E 780a93  next wall
        INC    hole_index               ; 5B41 7c0a92
        LDX    #wall_count_tbl          ; 5B44 8e5b6f
        LDA    <mission                 ; 5B47 9636
        LDA    A,X                      ; 5B49 a686  end value for the mission
        CMPA   hole_index               ; 5B4B b10a92  only equality ends the loop
        BNE    b0_loc_5B27              ; 5B4E 26d7  also after the end value was jumped over
        LDA    wall_break_req           ; 5B50 b60e13
        BITA   #$40                     ; 5B53 8540  first slot: b6 = the wall is breaking
        BEQ    b0_loc_5B5F              ; 5B55 2708  first wall is not breaking now
        ANDA   #$0F                     ; 5B57 840f  wall number
        STA    hole_index               ; 5B59 b70a92
        JSR    wall_hole_draw           ; 5B5C bd5b73
b0_loc_5B5F
        LDA    wall_break_req2          ; 5B5F b60e14
        BITA   #$40                     ; 5B62 8540  second slot; its b6 is never cleared (b5:5DFD), so this wall is drawn for the rest of the area
        BEQ    b0_loc_5B6E              ; 5B64 2708  second wall was never started
        ANDA   #$0F                     ; 5B66 840f  wall number
        STA    hole_index               ; 5B68 b70a92
        JSR    wall_hole_draw           ; 5B6B bd5b73
b0_loc_5B6E
        RTS                             ; 5B6E 39

* End value of the loop by mission; the routine is not called in missions 1 and 2.
wall_count_tbl
        FCB    $02,$00,$00,$04          ; 5B6F

* In every 8th pass write the 3 x 5 background tiles of hole hole_index if its range is in the picture. In: hole_index. X, Y, U changed.
wall_hole_draw
        LEAS   <<-6,S                   ; 5B73 327a  locals: 0 x, 2 y, 4 address in bg_vram
        LDA    <frame_count             ; 5B75 9651
        ANDA   #$07                     ; 5B77 8407  every 8th pass is enough; also after a scroll redrew the wall
        BNE    b0_loc_5BE8              ; 5B79 266d
        LDX    #wall_hole_tbl           ; 5B7B 8e5beb
        LDA    hole_index               ; 5B7E b60a92
        LSLA                            ; 5B81 48
        LDX    A,X                      ; 5B82 ae86  X = record of the hole
        CLR    hole_visible             ; 5B84 7f0a94
        LDD    <cam_x                   ; 5B87 dc3c  right edge of the picture
        ADDD   #$0100                   ; 5B89 c30100
        CMPD   ,X                       ; 5B8C 10a384  against the left end of the range
        BCS    b0_loc_5B99              ; 5B8F 2508  the hole is further right
        LDA    hole_visible             ; 5B91 b60a94
        ORA    #$40                     ; 5B94 8a40  b6: left end is seen
        STA    hole_visible             ; 5B96 b70a94
b0_loc_5B99
        LDD    <<2,X                    ; 5B99 ec02  right end of the range
        CMPD   <cam_x                   ; 5B9B 10933c  left edge of the picture
        BCS    b0_loc_5BA8              ; 5B9E 2508  the picture is past it
        LDA    hole_visible             ; 5BA0 b60a94
        ORA    #$20                     ; 5BA3 8a20  b5: right end is seen
        STA    hole_visible             ; 5BA5 b70a94
b0_loc_5BA8
        LDA    hole_visible             ; 5BA8 b60a94
        EORA   #$60                     ; 5BAB 8860  both must be set
        BNE    b0_loc_5BE8              ; 5BAD 2639  hole is outside of the picture
        LDA    <<6,X                    ; 5BAF a606  last tile number, $0E
        STA    <tmp0                    ; 5BB1 9700
b0_loc_5BB3
        LDY    <<7,X                    ; 5BB3 10ae07  loop over the tiles, last one first
        LDA    <tmp0                    ; 5BB6 9600
        LSLA                            ; 5BB8 48  2 bytes per offset pair
        LEAY   A,Y                      ; 5BB9 31a6
        CLRA                            ; 5BBB 4f
        LDB    ,Y                       ; 5BBC e6a4
        ADDD   ,X                       ; 5BBE e384  x of the tile
        STD    ,S                       ; 5BC0 ede4
        CLRA                            ; 5BC2 4f
        LDB    <<1,Y                    ; 5BC3 e621
        ADDD   <<4,X                    ; 5BC5 e304  y of the tile, counted upwards
        STD    <<2,S                    ; 5BC7 ed62
        PSHU   Y,X                      ; 5BC9 3630  keep the pointers on the user stack
        LDX    ,S                       ; 5BCB aee4
        LDY    <<2,S                    ; 5BCD 10ae62
        JSR    far_bg_vram_address      ; 5BD0 bdfe30  out: D = address in bg_vram
        STD    <<4,S                    ; 5BD3 ed64
        PULU   X,Y                      ; 5BD5 3730
        LDY    <<9,X                    ; 5BD7 10ae09  list of the tile words
        LDA    <tmp0                    ; 5BDA 9600
        LSLA                            ; 5BDC 48
        LDD    A,Y                      ; 5BDD eca6  attribute and tile number
        LDY    <<4,S                    ; 5BDF 10ae64
        STD    ,Y                       ; 5BE2 eda4  straight into the background map
        DEC    <tmp0                    ; 5BE4 0a00
        BPL    b0_loc_5BB3              ; 5BE6 2acb  all 15 tiles
b0_loc_5BE8
        LEAS   <<6,S                    ; 5BE8 3266
        RTS                             ; 5BEA 39

* By wall number 0-5.
wall_hole_tbl
        FDB    wall_hole_0              ; 5BEB
        FDB    wall_hole_1              ; 5BED
        FDB    wall_hole_2              ; 5BEF
        FDB    wall_hole_3              ; 5BF1
        FDB    wall_hole_4              ; 5BF3
        FDB    wall_hole_5              ; 5BF5

* Hole record: x range (left, right), y of the lowest row, number of tiles - 1, pointer to the tile offsets, pointer to the tile words.
wall_hole_0
        FDB    $0240,$0270,$02C0        ; 5BF7  wall 0, mission 0: never broken
        FCB    $0E                      ; 5BFD
        FDB    hole_offsets             ; 5BFE
        FDB    hole_tiles_m0            ; 5C00
wall_hole_1
        FDB    $02D0,$0300,$0240        ; 5C02  wall 1, mission 0
        FCB    $0E                      ; 5C08
        FDB    hole_offsets             ; 5C09
        FDB    hole_tiles_m0            ; 5C0B
wall_hole_2
        FDB    $1920,$1950,$0160        ; 5C0D  walls 2-5, mission 3: 48 pixels each, side by side
        FCB    $0E                      ; 5C13
        FDB    hole_offsets             ; 5C14
        FDB    hole_tiles_m3            ; 5C16
wall_hole_3
        FDB    $1950,$1980,$0160        ; 5C18
        FCB    $0E                      ; 5C1E
        FDB    hole_offsets             ; 5C1F
        FDB    hole_tiles_m3            ; 5C21
wall_hole_4
        FDB    $1980,$19B0,$0160        ; 5C23
        FCB    $0E                      ; 5C29
        FDB    hole_offsets             ; 5C2A
        FDB    hole_tiles_m3            ; 5C2C
wall_hole_5
        FDB    $19B0,$19E0,$0160        ; 5C2E
        FCB    $0E                      ; 5C34
        FDB    hole_offsets             ; 5C35
        FDB    hole_tiles_m3            ; 5C37

* x and y offset of 15 tiles of 16 x 16 pixels, 3 per row, top row first.
hole_offsets
        FCB    $00,$40,$10,$40,$20,$40  ; 5C39
        FCB    $00,$30,$10,$30,$20,$30  ; 5C3F
        FCB    $00,$20,$10,$20,$20,$20  ; 5C45
        FCB    $00,$10,$10,$10,$20,$10  ; 5C4B
        FCB    $00,$00,$10,$00,$20,$00  ; 5C51

* Tile words of the hole in mission 0; 0 = black tile.
hole_tiles_m0
        FDB    $27C9,$27CA,$27CB        ; 5C57
        FDB    $27CC,$0000,$27CD        ; 5C5D
        FDB    $27CE,$0000,$27CF        ; 5C63
        FDB    $27D0,$0000,$27D1        ; 5C69
        FDB    $27D4,$27D5,$27D6        ; 5C6F

* Tile words of the hole in mission 3.
hole_tiles_m3
        FDB    $03DB,$03DC,$03DD        ; 5C75
        FDB    $03DE,$03DF,$03E0        ; 5C7B
        FDB    $03E1,$03E2,$03E3        ; 5C81
        FDB    $03E4,$03E5,$03E6        ; 5C87
        FDB    $03E7,$03E8,$03E9        ; 5C8D

* Mission 1, from cam_x $0750 on: enemies come up with the lift, 2 waves for one player and 3 for two. Called every pass by mission1_events.
* gate_flags: b7 initialised, b6 no enemies left, b4 step initialised, b2 all waves done, b1-0 wave.
* gate_frame = step 0-6, gate_boss_flags = floor lamp that is lit, 0-2, gate_timer = passes in the step.
lift_event
        LDA    gate_flags               ; 5C93 b60aec
        BITA   #$04                     ; 5C96 8504  all waves are done
        BNE    b0_loc_5CA5              ; 5C98 260b  nobody comes any more
        LDA    gate_flags               ; 5C9A b60aec
        BMI    b0_loc_5CA2              ; 5C9D 2b03  initialised already
        JSR    lift_event_init          ; 5C9F bd5ca6
b0_loc_5CA2
        JSR    lift_event_run           ; 5CA2 bd5cb5
b0_loc_5CA5
        RTS                             ; 5CA5 39

* Step 0, lamp 0, wave 0.
lift_event_init
        CLR    gate_frame               ; 5CA6 7f0aee  step 0
        CLR    gate_boss_flags          ; 5CA9 7f0af1  lamp of the lowest floor
        JSR    lift_lamps               ; 5CAC bd5cd5
        LDA    #$80                     ; 5CAF 8680  b7 = initialised, wave 0
        STA    gate_flags               ; 5CB1 b70aec
        RTS                             ; 5CB4 39

* Refresh the lamps and, with the camera at the lift, run the current step.
lift_event_run
        JSR    lift_lamps               ; 5CB5 bd5cd5
        JSR    lift_in_view             ; 5CB8 bd5cec
        BCC    b0_loc_5CC6              ; 5CBB 2409  camera is not there yet
        LDX    #lift_steps              ; 5CBD 8e5cc7
        LDA    gate_frame               ; 5CC0 b60aee
        LSLA                            ; 5CC3 48
        JSR    [A,X]                    ; 5CC4 ad96  one step per pass
b0_loc_5CC6
        RTS                             ; 5CC6 39
lift_steps
        FDB    lift_step0_create        ; 5CC7  0: create the wave
        FDB    lift_step1_up            ; 5CC9  1: lamps run up
        FDB    lift_step2_open          ; 5CCB  2: open the door
        FDB    lift_step3_release       ; 5CCD  3: let the enemies out
        FDB    lift_step4_close         ; 5CCF  4: close the door
        FDB    lift_step5_down          ; 5CD1  5: lamps run down
        FDB    lift_step6_next          ; 5CD3  6: next wave

* Put the lit floor lamp into b2-0 of lift_door_ctl (no reader found) and queue the lamp colours. Every pass.
lift_lamps
        LDA    lift_door_ctl            ; 5CD5 b60e16
        ANDA   #$F8                     ; 5CD8 84f8  keep the door bits
        LDX    #lift_lamp_bits          ; 5CDA 8e5ce9
        LDB    gate_boss_flags          ; 5CDD f60af1
        ORA    B,X                      ; 5CE0 aa85  one bit per floor
        STA    lift_door_ctl            ; 5CE2 b70e16
        JSR    lift_lamp_colors         ; 5CE5 bd5f2b
        RTS                             ; 5CE8 39

* Bit by lamp number.
lift_lamp_bits
        FCB    $04,$02,$01              ; 5CE9

* Carry set = cam_x is $0750 or more.
lift_in_view
        LDD    <cam_x                   ; 5CEC dc3c
        CMPD   #$0750                   ; 5CEE 10830750  lift is at x $07E0
        BCS    b0_loc_5CF8              ; 5CF2 2504  not at the lift yet
        ORCC   #$01                     ; 5CF4 1a01
        BRA    b0_loc_5CFA              ; 5CF6 2002
b0_loc_5CF8
        ANDCC  #$FE                     ; 5CF8 1cfe
b0_loc_5CFA
        RTS                             ; 5CFA 39

* Step 0: with 2 or fewer enemies alive create the next wave behind the closed door, active but not yet in play.
lift_step0_create
        LEAS   <<-1,S                   ; 5CFB 327f  local 0: size of the wave
        LDA    enemy_count              ; 5CFD b609ef
        CMPA   #$02                     ; 5D00 8102  wait until most of the others are beaten
        BHI    b0_loc_5D5C              ; 5D02 2258  not yet: same step again in the next pass
        JSR    lift_wave_size           ; 5D04 bd5d6f
        STA    ,S                       ; 5D07 a7e4
        BEQ    b0_loc_5D5F              ; 5D09 2754  no more waves
        LDY    #door_type_tbl           ; 5D0B 108e5304  the groups of the doors are used here too (b0:5304)
        JSR    random                   ; 5D0F bd45b1
        ANDA   #$07                     ; 5D12 8407  one of 8 groups of three enemy types
        LDB    #$03                     ; 5D14 c603  three bytes per group
        MUL                             ; 5D16 3d
        LEAY   D,Y                      ; 5D17 31ab
        STY    <tmp0                    ; 5D19 109f00  tmp0 = list of the types
        LDY    #lift_enemy_x            ; 5D1C 108e5dff  three x positions
        STY    <tmp2                    ; 5D20 109f02  tmp2 = list of the x positions
        LDD    #$0000                   ; 5D23 cc0000
        STD    lift_enemies             ; 5D26 fd0af5  forget the enemies of the last wave
        STD    title_timer              ; 5D29 fd0af7
        STD    lift_enemies_3           ; 5D2C fd0af9
        LDY    #lift_enemies            ; 5D2F 108e0af5  Y = next entry of the list
        CLR    lift_enemy_n             ; 5D33 7f0af3
        LDX    #enemies                 ; 5D36 8e045e
b0_loc_5D39
        TST    ,X                       ; 5D39 6d84  b7 = record in use
        BMI    b0_loc_5D4C              ; 5D3B 2b0f  yes: next one
        STX    ,Y++                     ; 5D3D afa1  remember the enemy for step 3
        JSR    lift_enemy_create        ; 5D3F bd5d90
        INC    lift_enemy_n             ; 5D42 7c0af3
        LDA    lift_enemy_n             ; 5D45 b60af3
        CMPA   ,S                       ; 5D48 a1e4  wave complete
        BEQ    b0_loc_5D59              ; 5D4A 270d
b0_loc_5D4C
        LEAX   <$55,X                   ; 5D4C 308855
        CMPX   #$0706                   ; 5D4F 8c0706  the ninth record is kept for the boss
        BNE    b0_loc_5D39              ; 5D52 26e5  next record
        LDA    lift_enemy_n             ; 5D54 b60af3  fewer records free than needed. Not reached: with 2 enemies alive at least 6 are free
        BEQ    b0_loc_5D5C              ; 5D57 2703
b0_loc_5D59
        INC    gate_frame               ; 5D59 7c0aee  wave complete: step 1
b0_loc_5D5C
        LEAS   <<1,S                    ; 5D5C 3261
        RTS                             ; 5D5E 39
b0_loc_5D5F
        LDA    gate_flags               ; 5D5F b60aec  wave 2 with one player: only if the other one drops out between two waves; happens nowhere else
        ORA    #$40                     ; 5D62 8a40  b6 = no enemies left
        STA    gate_flags               ; 5D64 b70aec
        CLR    gate_frame               ; 5D67 7f0aee  b2 is not set, so this runs again in every pass, without effect
        CLR    lift_released_n          ; 5D6A 7f0af4
        BRA    b0_loc_5D5C              ; 5D6D 20ed

* Out: A = number of enemies of the wave gate_flags b1-0; 0 = no such wave. X kept.
lift_wave_size
        PSHS   X                        ; 5D6F 3410
        LDA    <player_mask             ; 5D71 9629
        EORA   #$03                     ; 5D73 8803
        ANDA   #$03                     ; 5D75 8403  0 = both players take part
        BEQ    b0_loc_5D7E              ; 5D77 2705  both players joined
        LDX    #lift_wave_sizes_1p      ; 5D79 8e5d8a
        BRA    b0_loc_5D81              ; 5D7C 2003
b0_loc_5D7E
        LDX    #lift_wave_sizes_2p      ; 5D7E 8e5d8d
b0_loc_5D81
        LDA    gate_flags               ; 5D81 b60aec
        ANDA   #$03                     ; 5D84 8403  number of the wave
        LDA    A,X                      ; 5D86 a686
        PULS   X,PC                     ; 5D88 3590

* Enemies of wave 0, 1, 2 with one player.
lift_wave_sizes_1p
        FCB    $03,$02,$00              ; 5D8A

* The same with two players.
lift_wave_sizes_2p
        FCB    $03,$02,$02              ; 5D8D

* Create enemy lift_enemy_n of the wave. In: tmp0 = type list, tmp2 = x position list, both are advanced. A, B, X, Y kept.
lift_enemy_create
        PSHS   Y,X,B,A                  ; 5D90 3436
        LDA    lift_enemy_n             ; 5D92 b60af3
        LSLA                            ; 5D95 48  2 bytes per pointer
        LDX    #lift_enemies            ; 5D96 8e0af5
        LDX    A,X                      ; 5D99 ae86  X = record chosen by the caller
        LDA    #$81                     ; 5D9B 8681  active, not in play
        STA    ,X                       ; 5D9D a784
        INC    enemy_count              ; 5D9F 7c09ef
        PSHS   Y                        ; 5DA2 3420
        LDY    <tmp0                    ; 5DA4 109e00
        LDA    ,Y+                      ; 5DA7 a6a0  next type of the group
        STY    <tmp0                    ; 5DA9 109f00
        PULS   Y                        ; 5DAC 3520
        STA    <<1,X                    ; 5DAE a701
        JSR    type_to_index            ; 5DB0 bd6480  types $22 and up count on from $0B
        SUBA   #$02                     ; 5DB3 8002  +$17 = type index, 0 = type 2
        STA    <$17,X                   ; 5DB5 a78817
        LDA    #$57                     ; 5DB8 8657  state $17 with b6: skips the walk, idle as soon as it is in play
        STA    <$1B,X                   ; 5DBA a7881b
        PSHS   Y                        ; 5DBD 3420
        LDY    <tmp2                    ; 5DBF 109e02
        LDD    ,Y++                     ; 5DC2 eca1  next x position
        STY    <tmp2                    ; 5DC4 109f02
        PULS   Y                        ; 5DC7 3520
        STD    <<4,X                    ; 5DC9 ed04
        LDD    #$0140                   ; 5DCB cc0140  depth inside the lift
        STD    <<6,X                    ; 5DCE ed06
        LDD    #$01C0                   ; 5DD0 cc01c0  height of the upper floor
        STD    <<8,X                    ; 5DD3 ed08
        LDA    <<1,X                    ; 5DD5 a601
        JSR    enemy_energy             ; 5DD7 bd6419
        STB    <$1F,X                   ; 5DDA e7881f  energy
        JSR    object_reset             ; 5DDD bd6350
        CLR    <$45,X                   ; 5DE0 6f8845  not camera relative
        CMPX   lift_enemies             ; 5DE3 bc0af5  only the first enemy of the wave can carry something
        BNE    b0_loc_5DFD              ; 5DE6 2615
        LDA    gate_flags               ; 5DE8 b60aec
        ANDA   #$03                     ; 5DEB 8403
        CMPA   #$02                     ; 5DED 8102  waves 0 and 1 only
        BCC    b0_loc_5DFD              ; 5DEF 240c  the third wave brings none
        LDA    <$17,X                   ; 5DF1 a68817
        CMPA   #$08                     ; 5DF4 8108  +$17 = 8 is type $0A
        BNE    b0_loc_5DFD              ; 5DF6 2605
        LDA    #$07                     ; 5DF8 8607  item code 7: the whip
        JSR    give_item                ; 5DFA bd6394
b0_loc_5DFD
        PULS   A,B,X,Y,PC               ; 5DFD 35b6

* x of the three enemies in the lift.
lift_enemy_x
        FDB    $07E6,$07EC,$07E0        ; 5DFF

* Step 2: request the opening of the door. The RTS is missing: runs on into step 1 with gate_frame at 3 already. That sets b4 of
* gate_flags and gate_timer = 1, so step 3 skips its set-up and lets the first enemy out 47 passes after the door is open instead of at once.
lift_step2_open
        LDA    lift_door_ctl            ; 5E05 b60e16
        ANDA   #$C7                     ; 5E08 84c7  no closing, not moving
        ORA    #$10                     ; 5E0A 8a10  b4 = open; served by b5:5EB4
        STA    lift_door_ctl            ; 5E0C b70e16
        INC    gate_frame               ; 5E0F 7c0aee  step 3

* Step 1: light the next lamp every 24 passes; when lamp 2 is lit the lift has arrived: step 2.
lift_step1_up
        LDA    gate_flags               ; 5E12 b60aec
        BITA   #$10                     ; 5E15 8510  b4 = step is set up
        BNE    b0_loc_5E24              ; 5E17 260b
        CLR    gate_timer               ; 5E19 7f0aed
        LDA    gate_flags               ; 5E1C b60aec
        ORA    #$10                     ; 5E1F 8a10  set-up done
        STA    gate_flags               ; 5E21 b70aec
b0_loc_5E24
        INC    gate_timer               ; 5E24 7c0aed
        LDA    gate_timer               ; 5E27 b60aed
        CMPA   #$18                     ; 5E2A 8118  24 passes per floor
        BCS    b0_loc_5E46              ; 5E2C 2518  lamp stays
        CLR    gate_timer               ; 5E2E 7f0aed
        INC    gate_boss_flags          ; 5E31 7c0af1  next floor
        LDA    gate_boss_flags          ; 5E34 b60af1
        CMPA   #$02                     ; 5E37 8102  the third lamp is the last
        BCS    b0_loc_5E46              ; 5E39 250b  not there yet
        INC    gate_frame               ; 5E3B 7c0aee  step 2
        LDA    gate_flags               ; 5E3E b60aec
        ANDA   #$EF                     ; 5E41 84ef  the next step has to set itself up
        STA    gate_flags               ; 5E43 b70aec
b0_loc_5E46
        RTS                             ; 5E46 39

* Step 3: with the door fully open put the enemies of the wave into play, one every 48 passes; after the last one step 4.
lift_step3_release
        LDA    lift_enemy_n             ; 5E47 b60af3
        BEQ    b0_loc_5E97              ; 5E4A 274b  no enemy was created
        LDA    lift_door_ctl            ; 5E4C b60e16
        BPL    b0_loc_5E97              ; 5E4F 2a46  b7 = door fully open
        LDA    gate_flags               ; 5E51 b60aec
        BITA   #$10                     ; 5E54 8510  always set here, see b0:5E05
        BNE    b0_loc_5E66              ; 5E56 260e
        CLR    lift_released_n          ; 5E58 7f0af4  the set-up is never executed for that reason; lift_released_n was cleared by step 6
        CLR    gate_timer               ; 5E5B 7f0aed
        LDA    gate_flags               ; 5E5E b60aec
        ORA    #$10                     ; 5E61 8a10  set-up done
        STA    gate_flags               ; 5E63 b70aec
b0_loc_5E66
        LDA    gate_timer               ; 5E66 b60aed
        BNE    b0_loc_5E85              ; 5E69 261a  not yet time for the next one
        LDA    lift_released_n          ; 5E6B b60af4
        LSLA                            ; 5E6E 48
        LDX    #lift_enemies            ; 5E6F 8e0af5
        LDX    A,X                      ; 5E72 ae86  X = enemy
        LDA    ,X                       ; 5E74 a684
        ORA    #$40                     ; 5E76 8a40  b6 = in play; its state $17 with b6 turns idle at once
        STA    ,X                       ; 5E78 a784
        INC    lift_released_n          ; 5E7A 7c0af4
        LDA    lift_released_n          ; 5E7D b60af4
        CMPA   lift_enemy_n             ; 5E80 b10af3
        BEQ    b0_loc_5E94              ; 5E83 270f  that was the last one
b0_loc_5E85
        INC    gate_timer               ; 5E85 7c0aed
        LDA    gate_timer               ; 5E88 b60aed
        CMPA   #$30                     ; 5E8B 8130  48 passes between two enemies
        BNE    b0_loc_5E97              ; 5E8D 2608  not yet
        CLR    gate_timer               ; 5E8F 7f0aed
        BRA    b0_loc_5E97              ; 5E92 2003
b0_loc_5E94
        INC    gate_frame               ; 5E94 7c0aee  step 4
b0_loc_5E97
        RTS                             ; 5E97 39

* Step 4: request the closing of the door, then step 5.
lift_step4_close
        LDA    lift_door_ctl            ; 5E98 b60e16
        ANDA   #$C7                     ; 5E9B 84c7  no opening, not moving
        ORA    #$08                     ; 5E9D 8a08  b3 = close
        STA    lift_door_ctl            ; 5E9F b70e16
        INC    gate_frame               ; 5EA2 7c0aee  step 5
        LDA    gate_flags               ; 5EA5 b60aec
        ANDA   #$EF                     ; 5EA8 84ef
        STA    gate_flags               ; 5EAA b70aec
        RTS                             ; 5EAD 39

* Step 5: when the door is closed move the lamp back every 24 passes; past lamp 0 step 6.
lift_step5_down
        LDA    lift_door_ctl            ; 5EAE b60e16
        BMI    b0_loc_5EEB              ; 5EB1 2b38  b7 = still open
        LDA    gate_flags               ; 5EB3 b60aec
        BITA   #$10                     ; 5EB6 8510  b4 = step is set up
        BNE    b0_loc_5ECB              ; 5EB8 2611
        CLR    gate_timer               ; 5EBA 7f0aed
        LDD    #lift_rec                ; 5EBD cc5f7d
        STD    gate_rec                 ; 5EC0 fd0aef  no reader in mission 1
        LDA    gate_flags               ; 5EC3 b60aec
        ORA    #$10                     ; 5EC6 8a10  set-up done
        STA    gate_flags               ; 5EC8 b70aec
b0_loc_5ECB
        INC    gate_timer               ; 5ECB 7c0aed
        LDA    gate_timer               ; 5ECE b60aed
        CMPA   #$18                     ; 5ED1 8118  24 passes per floor
        BCS    b0_loc_5EEB              ; 5ED3 2516  lamp stays
        CLR    gate_timer               ; 5ED5 7f0aed
        DEC    gate_boss_flags          ; 5ED8 7a0af1  one floor down
        BPL    b0_loc_5EEB              ; 5EDB 2a0e  below the lowest floor: done
        INC    gate_frame               ; 5EDD 7c0aee  step 6
        CLR    gate_boss_flags          ; 5EE0 7f0af1  lamp 0 stays lit
        LDA    gate_flags               ; 5EE3 b60aec
        ANDA   #$EF                     ; 5EE6 84ef
        STA    gate_flags               ; 5EE8 b70aec
b0_loc_5EEB
        RTS                             ; 5EEB 39

* Step 6: count the wave; back to step 0, or b2 of gate_flags = all waves done.
lift_step6_next
        LEAS   <<-1,S                   ; 5EEC 327f
        INC    gate_flags               ; 5EEE 7c0aec  b1-0 = wave
        LDA    gate_flags               ; 5EF1 b60aec
        ANDA   #$03                     ; 5EF4 8403
        CMPA   #$03                     ; 5EF6 8103  3 waves are the limit in any case
        BEQ    b0_loc_5F08              ; 5EF8 270e
        JSR    lift_wave_count          ; 5EFA bd5f19
        STA    ,S                       ; 5EFD a7e4
        LDA    gate_flags               ; 5EFF b60aec
        ANDA   #$03                     ; 5F02 8403
        CMPA   ,S                       ; 5F04 a1e4  waves for this number of players
        BCS    b0_loc_5F10              ; 5F06 2508  not all done
b0_loc_5F08
        LDA    gate_flags               ; 5F08 b60aec
        ORA    #$04                     ; 5F0B 8a04  b2 = lift_event does nothing from now on
        STA    gate_flags               ; 5F0D b70aec
b0_loc_5F10
        CLR    gate_frame               ; 5F10 7f0aee  step 0
        CLR    lift_released_n          ; 5F13 7f0af4
        LEAS   <<1,S                    ; 5F16 3261
        RTS                             ; 5F18 39

* Out: A = number of waves: 2 for one player, 3 for two. X kept.
lift_wave_count
        PSHS   X                        ; 5F19 3410
        LDA    <player_mask             ; 5F1B 9629
        EORA   #$03                     ; 5F1D 8803
        ANDA   #$03                     ; 5F1F 8403  0 = both players take part
        BEQ    b0_loc_5F27              ; 5F21 2704
        LDA    #$02                     ; 5F23 8602
        BRA    b0_loc_5F29              ; 5F25 2002
b0_loc_5F27
        LDA    #$03                     ; 5F27 8603
b0_loc_5F29
        PULS   X,PC                     ; 5F29 3590

* Queue the colours of the three lamps, every pass: background palette row 1, colours $0D-$0F.
lift_lamp_colors
        LEAS   <<-1,S                   ; 5F2B 327f
        LDA    #$02                     ; 5F2D 8602  local 0: lamp 2, 1, 0
        STA    ,S                       ; 5F2F a7e4
b0_loc_5F31
        LDA    #$01                     ; 5F31 8601  one colour per call
        STA    <tmp2                    ; 5F33 9702
        LDX    #lift_lamp_entries       ; 5F35 8e5f77
        LDA    ,S                       ; 5F38 a6e4
        LSLA                            ; 5F3A 48  2 bytes per entry
        LEAX   A,X                      ; 5F3B 3086
        LDA    ,X                       ; 5F3D a684
        STA    <tmp3                    ; 5F3F 9703  palette row
        LDA    <<1,X                    ; 5F41 a601
        STA    <tmp4                    ; 5F43 9704  first colour
        LDX    #lift_lamp_color_tbl     ; 5F45 8e5f5f  three words per lit lamp
        LDA    gate_boss_flags          ; 5F48 b60af1  which lamp is lit
        LSLA                            ; 5F4B 48
        LDX    A,X                      ; 5F4C ae86
        LDA    ,S                       ; 5F4E a6e4  colour of this lamp
        LSLA                            ; 5F50 48
        LEAX   A,X                      ; 5F51 3086
        STX    <tmp0                    ; 5F53 9f00  tmp0 = pointer to the colour word
        JSR    palette_queue_add        ; 5F55 bd44dc  out to the palette at the next blanking
        DEC    ,S                       ; 5F58 6ae4
        BPL    b0_loc_5F31              ; 5F5A 2ad5
        LEAS   <<1,S                    ; 5F5C 3261
        RTS                             ; 5F5E 39

* Colour words by lit lamp: $0FF0 lit, $0777 dark.
lift_lamp_color_tbl
        FDB    lift_lamp_lit0           ; 5F5F
        FDB    lift_lamp_lit1           ; 5F61
        FDB    lift_lamp_lit2           ; 5F63
lift_lamp_lit0
        FDB    $0FF0,$0777,$0777        ; 5F65
lift_lamp_lit1
        FDB    $0777,$0FF0,$0777        ; 5F6B
lift_lamp_lit2
        FDB    $0777,$0777,$0FF0        ; 5F71

* Palette row and colour number of lamp 0-2.
lift_lamp_entries
        FCB    $01,$0D                  ; 5F77
        FCB    $01,$0E                  ; 5F79
        FCB    $01,$0F                  ; 5F7B

* Stored in gate_rec at b0:5EC0; the mission 1 code does not read it.
lift_rec
        FDB    $07E0,$0135,$01C0,$0800  ; 5F7D
