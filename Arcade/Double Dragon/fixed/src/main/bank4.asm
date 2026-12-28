* bank4 - starts at $4000

* Map collision: keeps a moved object out of the solid boxes of the map and says what it stands on or touches.
* In: X = object, col_old_* and col_new_* = position before and after the move, col_facing, col_probes (12 bytes from load_hitbox,
* per pose; nearly all poses have one probe at the feet, climbing poses one at height 1 and one at 40). Out: col_out_x/y/z = corrected position; col_surface = type of the last special box touched (0 = none, list at $4251);
* col_floor, col_floor2 = support per probe; col_blocked = side that stopped the move last: 1 going +X, 4 going -X, 2 going +Y, 8 going -Y.
* Axes: X to the right, Y = depth into the picture, Z = height; ground is at Z $0100. On screen a point is at Y + Z, so the box lists
* are sorted by Y + Z, and Z is kept as Y + Z between $4028 and $4075. Called for every moving player, enemy and item, once per frame.
col_map_check
        PSHS   U,Y,X,DP,B,A             ; 4000 347e
        LDU    #col_surface             ; 4002 ce0b4a  U = result block for the whole call, used at $44E2
        LDA    #$0B                     ; 4005 860b  direct page $0B: col_* below are reached with short addresses
        TFR    A,DP                     ; 4007 1f8b
        SETDP  11
        CLR    <col_surface             ; 4009 0f4a  no special surface touched yet
        CLR    <col_blocked             ; 400B 0f4b  not stopped by a side
        CLR    <col_floor2              ; 400D 0f4c  no support by surface types 8-C
        CLR    <col_floor               ; 400F 0f4d  no support by ordinary floor
        CLR    <col_n_ramp              ; 4011 0f6e  four counters that nobody reads (left from testing)
        CLR    <col_n_top               ; 4013 0f6f
        CLR    <col_n_side              ; 4015 0f70
        CLR    <col_n_climb             ; 4017 0f71
        STX    <col_object              ; 4019 9f54  kept for the type tests that look at the object
        LDX    #col_old_x               ; 401B 8e0b31
        LDD    <col_old_z               ; 401E dc35
        ADDD   <col_old_y               ; 4020 d333  old height Z becomes Y + Z
        STD    <col_old_z               ; 4022 dd35
        LDD    <col_new_z               ; 4024 dc3b
        ADDD   <col_new_y               ; 4026 d339
        STD    <col_new_z               ; 4028 dd3b  new height Z becomes Y + Z
        LDA    <col_facing              ; 402A 963d
        ANDA   #$FF                     ; 402C 84ff  sets the flags only: 00 = faces right
        BEQ    b4_loc_4038              ; 402E 2708  probe offsets are stored for facing right
        NEG    <col_probes              ; 4030 003e  facing left: mirror the X offset of the four probes
        NEG    <col_probe2              ; 4032 0041
        NEG    <col_probe3              ; 4034 0044
        NEG    <col_probe4              ; 4036 0047
b4_loc_4038
        JSR    col_get_move_dir         ; 4038 bd407f  direction 0-8, selects the lookahead
        LDD    <col_new_x               ; 403B dc37
        ADDD   col_bias_x               ; 403D f34079  the point tested is 2 right of and 6 behind the object position
        STD    <col_out_x               ; 4040 dd4e  from here on col_out_* is the working position
        LDD    <col_new_y               ; 4042 dc39
        ADDD   col_bias_y               ; 4044 f3407b
        STD    <col_out_y               ; 4047 dd50
        LDD    <col_new_z               ; 4049 dc3b  Y + Z
        ADDD   col_bias_y               ; 404B f3407b
        ADDD   col_bias_z               ; 404E f3407d
        STD    <col_out_z               ; 4051 dd52  bias Y and bias height: the height itself is not moved
        JSR    col_test_map             ; 4053 bd40af  solid boxes of the map
        JSR    col_test_items           ; 4056 bd4507  lift and crates, with the position the map test left
        LDD    <col_out_x               ; 4059 dc4e  take the bias out again
        SUBD   col_bias_x               ; 405B b34079
        STD    <col_out_x               ; 405E dd4e  col_out_x
        LDD    <col_out_y               ; 4060 dc50  same for the depth
        SUBD   col_bias_y               ; 4062 b3407b
        STD    <col_out_y               ; 4065 dd50
        LDD    <col_out_z               ; 4067 dc52  and for Y + Z
        SUBD   col_bias_y               ; 4069 b3407b
        SUBD   col_bias_z               ; 406C b3407d
        STD    <col_out_z               ; 406F dd52  col_out_z
        LDD    <col_out_z               ; 4071 dc52  result Y + Z less result Y = height above the ground plane
        SUBD   <col_out_y               ; 4073 9350
        STD    <col_out_z               ; 4075 dd52  col_out_z
        PULS   A,B,DP,X,Y,U,PC          ; 4077 35fe

* constant offset between the object position and the point tested: X + 2
col_bias_x
        FDB    $0002                    ; 4079

* Y + 6
col_bias_y
        FDB    $0006                    ; 407B

* height + 0
col_bias_z
        FDB    $0000                    ; 407D

* col_move_dir from the signs of new - old: 0 none, 1 Y up, 2 Y and X up, 3 X up ... 8 Y up and X down
col_get_move_dir
        LDY    #col_dir_tbl             ; 407F 108e40a6  each row = one sign of the move in Y, each column = one sign in X
        LDD    <col_old_x               ; 4083 dc31
        CMPD   <col_new_x               ; 4085 109337
        BGE    b4_loc_408E              ; 4088 2c04  not moved to the right
        LEAY   <<2,Y                    ; 408A 3122  moved right: third column
        BRA    b4_loc_4092              ; 408C 2004
b4_loc_408E
        BNE    b4_loc_4092              ; 408E 2602  moved left: first column
        LEAY   <<1,Y                    ; 4090 3121  X unchanged: middle column
b4_loc_4092
        LDD    <col_old_y               ; 4092 dc33  now the depth
        CMPD   <col_new_y               ; 4094 109339
        BLE    b4_loc_409D              ; 4097 2f04  not moved to the front
        LEAY   <<6,Y                    ; 4099 3126  moved to the front (Y smaller): third row
        BRA    b4_loc_40A1              ; 409B 2004
b4_loc_409D
        BNE    b4_loc_40A1              ; 409D 2602  moved to the back: first row
        LEAY   <<3,Y                    ; 409F 3123  Y unchanged: middle row
b4_loc_40A1
        LDA    ,Y                       ; 40A1 a6a4  1-8 clockwise from "to the back", 0 = no move
        STA    <col_move_dir            ; 40A3 9759
        RTS                             ; 40A5 39

* rows: to the back, same depth, to the front; columns: left, same, right
col_dir_tbl
        FCB    $08,$01,$02              ; 40A6  back: back left, back, back right
        FCB    $07,$00,$03              ; 40A9  left, none, right
        FCB    $06,$05,$04              ; 40AC  front left, front, front right

* Tests the four probe points against every map box listed for their 8 line strip of the map.
* Each contact corrects col_out_* at once, so later boxes and probes work with the corrected position.
col_test_map
        LDB    #$01                     ; 40AF c601  probes are numbered from 1
        STB    <col_probe_n             ; 40B1 d758
b4_loc_40B3
        JSR    col_get_probe            ; 40B3 bd40e6
        TSTA                            ; 40B6 4d  0 = no such probe for this pose
        BEQ    b4_loc_40DD              ; 40B7 2724
        JSR    col_find_list            ; 40B9 bd4154  leaves the whole loop when the map has no boxes there
b4_loc_40BC
        LDY    [col_list_ptr]           ; 40BC 10ae9f0b56  box record
        JSR    col_load_box             ; 40C1 bd41a7  position of the box
        JSR    col_inside_box           ; 40C4 bd41e0
        TSTA                            ; 40C7 4d  0 = probe outside
        BEQ    b4_loc_40CD              ; 40C8 2703
        JSR    col_respond              ; 40CA bd4251  push out, support or zone
b4_loc_40CD
        LDX    <col_list_ptr            ; 40CD 9e56  next box of the list
        LEAX   <<2,X                    ; 40CF 3002
        STX    <col_list_ptr            ; 40D1 9f56
        LDD    [col_list_ptr]           ; 40D3 ec9f0b56  list ends with FFFF
        CMPD   #$FFFF                   ; 40D7 1083ffff
        BNE    b4_loc_40BC              ; 40DB 26df
b4_loc_40DD
        INC    <col_probe_n             ; 40DD 0c58
        LDB    <col_probe_n             ; 40DF d658  next probe
        CMPB   #$05                     ; 40E1 c105  4 probes done
        BCS    b4_loc_40B3              ; 40E3 25ce
        RTS                             ; 40E5 39

* Position of probe col_probe_n = working position + offset + a few pixels ahead in the direction of the move.
* Out: A = FF and col_probe_x/y/h, or A = 0: this probe is not used. The step ahead (6 in X, 4 in Y) makes the object stop
* before it touches a wall; it is not part of the result.
col_get_probe
        LDX    #col_old_x               ; 40E6 8e0b31
        LDA    #$03                     ; 40E9 8603  3 bytes per probe
        LDB    <col_probe_n             ; 40EB d658
        DECB                            ; 40ED 5a
        MUL                             ; 40EE 3d
        ADDB   #$0D                     ; 40EF cb0d  $0B31 + $0D + 3 * (n - 1) = col_probes entry
        ABX                             ; 40F1 3a  X = offsets of the probe less 0: X offset, Y offset, height offset
        LDA    ,X                       ; 40F2 a684
        ORA    <<1,X                    ; 40F4 aa01
        ORA    <<2,X                    ; 40F6 aa02
        BEQ    b4_loc_412F              ; 40F8 2735  all three offsets 0: not used
        LDB    ,X                       ; 40FA e684  offsets are signed bytes
        SEX                             ; 40FC 1d
        ADDD   <col_out_x               ; 40FD d34e  col_out_x
        STD    <col_probe_x             ; 40FF dd5a
        LDB    <<1,X                    ; 4101 e601  depth
        SEX                             ; 4103 1d
        ADDD   <col_out_y               ; 4104 d350
        STD    <col_probe_y             ; 4106 dd5e
        LDB    <<2,X                    ; 4108 e602  height
        SEX                             ; 410A 1d
        ADDD   <col_out_z               ; 410B d352  col_out_z
        SUBD   <col_probe_y             ; 410D 935e  Y + Z less Y = height above the ground plane
        SUBD   #$0001                   ; 410F 830001  the pixel below the feet: standing on a floor that ends at $0100 gives $00FF, inside the floor box
        STD    <col_probe_h             ; 4112 dd60
        LDX    #col_lookahead           ; 4114 8e4130  step ahead for the direction
        LDB    <col_move_dir            ; 4117 d659
        LSLB                            ; 4119 58  4 bytes per direction
        LSLB                            ; 411A 58
        ABX                             ; 411B 3a
        LDD    <col_probe_x             ; 411C dc5a
        ADDD   ,X                       ; 411E e384
        BPL    b4_loc_4125              ; 4120 2a03  left of the map
        LDD    #$0000                   ; 4122 cc0000  not below X = 0. Never seen: the camera limits keep players and enemies right of it
b4_loc_4125
        STD    <col_probe_x             ; 4125 dd5a
        LDD    <col_probe_y             ; 4127 dc5e  the height is not changed with the depth: the probe moves over the ground
        ADDD   <<2,X                    ; 4129 e302
        STD    <col_probe_y             ; 412B dd5e
        LDA    #$FF                     ; 412D 86ff  probe is valid
b4_loc_412F
        RTS                             ; 412F 39

* step ahead in X and Y for col_move_dir 0-8: 6 pixels across, 4 in depth
col_lookahead
        FDB    $0000,$0000              ; 4130  no move
        FDB    $0000,$0004              ; 4134  to the back
        FDB    $0006,$0004              ; 4138  back right
        FDB    $0006,$0000              ; 413C  right
        FDB    $0006,$FFFC              ; 4140  front right
        FDB    $0000,$FFFC              ; 4144  to the front
        FDB    $FFFA,$FFFC              ; 4148  front left
        FDB    $FFFA,$0000              ; 414C  left
        FDB    $FFFA,$0004              ; 4150  back left

* Finds the box list for the probe: grid = col_block_tbl[(Y + height) / 256 - 1][X / 128], list = grid[(Y + height) / 8 & 31].
* Out: col_list_ptr. The whole map test is given up when there is no grid, or when the object (not the probe) is outside the
* map: X from $2000, Y + Z below $0100 or from $0400. The limits are tested after the table read; the bad pointer is not used then.
* Objects falling below the map get there with a negative Y + height and read far outside of the table; it only changes the time needed.
col_find_list
        LDD    <col_probe_h             ; 4154 dc60  height of the probe in the picture = Y + height
        ADDD   <col_probe_y             ; 4156 d35e
        LDB    #$80                     ; 4158 c680  high byte * 128 = one row of 64 words
        MUL                             ; 415A 3d
        PSHS   B,A                      ; 415B 3406
        LDD    <col_probe_x             ; 415D dc5a  X / 128 = column
        LSLB                            ; 415F 58  X bit 7 into the high byte
        ROLA                            ; 4160 49
        LSLA                            ; 4161 48
        TFR    A,B                      ; 4162 1f89  * 2: words
        CLRA                            ; 4164 4f
        ADDD   ,S++                     ; 4165 e3e1
        ADDD   #col_block_tbl-$80       ; 4167 c34780  col_block_tbl less one row: there is no row for Y + height 00xx
        TFR    D,X                      ; 416A 1f01
        LDD    ,X                       ; 416C ec84  0: no boxes in this part of the map
        BNE    b4_loc_4173              ; 416E 2603
        JSR    col_give_up              ; 4170 bd41a1  does not come back
b4_loc_4173
        LDD    <col_probe_h             ; 4173 dc60  (Y + height) & $FF
        ADDD   <col_probe_y             ; 4175 d35e
        CLRA                            ; 4177 4f
        LSRB                            ; 4178 54  / 8: strip of 8 lines
        LSRB                            ; 4179 54
        LSRB                            ; 417A 54
        LSLB                            ; 417B 58  * 2: words
        ADDD   ,X                       ; 417C e384
        TFR    D,X                      ; 417E 1f01  X = entry of the grid, Y = list
        LDY    ,X                       ; 4180 10ae84
        STY    <col_list_ptr            ; 4183 109f56  col_test_map walks this pointer along the list
        LDX    #col_old_x               ; 4186 8e0b31
        LDA    <col_new_x               ; 4189 9637
        CMPA   #$20                     ; 418B 8120  new X from $2000: right of the last mission
        BCS    b4_loc_4192              ; 418D 2503
        JSR    col_give_up              ; 418F bd41a1  not reached: the last scroll area ends before that
b4_loc_4192
        LDA    <col_new_z               ; 4192 963b  high byte of new Y + Z
        BNE    b4_loc_4199              ; 4194 2603  0 = fallen below the map
        JSR    col_give_up              ; 4196 bd41a1
b4_loc_4199
        CMPA   #$04                     ; 4199 8104  above the map
        BCS    b4_loc_41A0              ; 419B 2503
        JSR    col_give_up              ; 419D bd41a1
b4_loc_41A0
        RTS                             ; 41A0 39

* Drops two return addresses: leaves col_find_list and its caller, back in col_map_check
col_give_up
        PULS   X                        ; 41A1 3510  return address into col_find_list
        NOP                             ; 41A3 12  no function
        PULS   X                        ; 41A4 3510  return address into col_test_map: its loop over the probes ends, too
        RTS                             ; 41A6 39

* Position of box Y (list record) into col_box_*, and the X of the probe in the same terms.
* The left and right sides of a box can lean like the edges in the picture: with X - Y (or X + Y) in place of X
* a leaning side becomes a constant, and the test stays a simple comparison. In: Y = box. Out: col_box_x/y/h, col_probe_edge.
col_load_box
        LDD    <<2,Y                    ; 41A7 ec22  front side
        STD    <col_box_y               ; 41A9 dd64
        LDD    <<4,Y                    ; 41AB ec24  the record holds Y + height, as seen in the picture
        SUBD   <col_box_y               ; 41AD 9364
        STD    <col_box_h               ; 41AF dd66  height of the bottom above the ground plane
        LDA    <<9,Y                    ; 41B1 a629  form in b7-b6
        ANDA   #$C0                     ; 41B3 84c0
        CMPA   #$40                     ; 41B5 8140
        BCC    b4_loc_41C7              ; 41B7 240e  form 1, 2 or 3
        LDD    ,Y                       ; 41B9 eca4  form 0: sides run to the right with the depth, X - Y is constant along them
        SUBD   <col_box_y               ; 41BB 9364
        STD    <col_box_x               ; 41BD dd62
        LDD    <col_probe_x             ; 41BF dc5a  the probe in the same measure
        SUBD   <col_probe_y             ; 41C1 935e
        STD    <col_probe_edge          ; 41C3 dd5c
        BRA    b4_loc_41DF              ; 41C5 2018
b4_loc_41C7
        BNE    b4_loc_41D7              ; 41C7 260e  forms 2 and 3: upright
        LDD    ,Y                       ; 41C9 eca4  form 1: sides run to the left with the depth, X + Y is constant
        ADDD   <col_box_y               ; 41CB d364
        STD    <col_box_x               ; 41CD dd62
        LDD    <col_probe_x             ; 41CF dc5a
        ADDD   <col_probe_y             ; 41D1 d35e
        STD    <col_probe_edge          ; 41D3 dd5c
        BRA    b4_loc_41DF              ; 41D5 2008
b4_loc_41D7
        LDD    ,Y                       ; 41D7 eca4  upright: plain X
        STD    <col_box_x               ; 41D9 dd62
        LDD    <col_probe_x             ; 41DB dc5a
        STD    <col_probe_edge          ; 41DD dd5c
b4_loc_41DF
        RTS                             ; 41DF 39

* Tests whether the probe is inside the box and how far it is from each of the six sides.
* In: Y = box, col_box_*, col_probe_*. Out: A = FF inside, 0 outside; col_dist_* (0 = on that side, valid only when inside).
col_inside_box
        CLRA                            ; 41E0 4f
        LDB    <<8,Y                    ; 41E1 e628  height, 0 = 256
        BNE    b4_loc_41E6              ; 41E3 2601
        INCA                            ; 41E5 4c  no box in the ROM has height 0
b4_loc_41E6
        PSHS   B,A                      ; 41E6 3406  4,S = size in height
        CLRA                            ; 41E8 4f
        LDB    <<7,Y                    ; 41E9 e627  size in depth, 0 = 256
        BNE    b4_loc_41EE              ; 41EB 2601
        INCA                            ; 41ED 4c  no box in the ROM has depth 0
b4_loc_41EE
        PSHS   B,A                      ; 41EE 3406  2,S = size in depth
        CLRA                            ; 41F0 4f
        LDB    <<6,Y                    ; 41F1 e626  size in X, 0 = 256: used by the long floors
        BNE    b4_loc_41F6              ; 41F3 2601
        INCA                            ; 41F5 4c
b4_loc_41F6
        PSHS   B,A                      ; 41F6 3406  0,S = size in X
        LDD    <col_box_x               ; 41F8 dc62
        CMPD   <col_probe_edge          ; 41FA 10935c  box starts right of the probe
        BGT    b4_loc_424D              ; 41FD 2e4e
        ADDD   ,S                       ; 41FF e3e4
        CMPD   <col_probe_edge          ; 4201 10935c  box ends left of it
        BLE    b4_loc_424D              ; 4204 2f47
        LDD    <col_box_y               ; 4206 dc64
        CMPD   <col_probe_y             ; 4208 10935e  same for the depth
        BGT    b4_loc_424D              ; 420B 2e40
        ADDD   <<2,S                    ; 420D e362
        CMPD   <col_probe_y             ; 420F 10935e
        BLE    b4_loc_424D              ; 4212 2f39
        LDD    <col_box_h               ; 4214 dc66
        CMPD   <col_probe_h             ; 4216 109360  same for the height
        BGT    b4_loc_424D              ; 4219 2e32
        ADDD   <<4,S                    ; 421B e364
        CMPD   <col_probe_h             ; 421D 109360
        BLE    b4_loc_424D              ; 4220 2f2b
        LDB    <col_probe_edge_lo       ; 4222 d65d  inside, so the low bytes are enough for the distances
        SUBB   <col_box_x_lo            ; 4224 d063  col_box_x, low byte
        STB    <col_dist_x0             ; 4226 d769
        LDB    <<6,Y                    ; 4228 e626  last column of the box, 0 - 1 = 255 for size 256
        DECB                            ; 422A 5a
        SUBB   <col_dist_x0             ; 422B d069
        STB    <col_dist_x1             ; 422D d76b
        LDB    <col_probe_y_lo          ; 422F d65f  depth: distance to the front and to the back side
        SUBB   <col_box_y_lo            ; 4231 d065  col_box_y, low byte
        STB    <col_dist_y0             ; 4233 d76a
        LDB    <<7,Y                    ; 4235 e627  last line in depth
        DECB                            ; 4237 5a
        SUBB   <col_dist_y0             ; 4238 d06a
        STB    <col_dist_y1             ; 423A d76c
        LDB    <col_probe_h_lo          ; 423C d661  height: distance to the bottom and to the top
        SUBB   <col_box_h_lo            ; 423E d067  col_box_h, low byte
        STB    <col_dist_bottom         ; 4240 d76d
        LDB    <<8,Y                    ; 4242 e628  0 = the feet are exactly on the top
        DECB                            ; 4244 5a
        SUBB   <col_dist_bottom         ; 4245 d06d
        STB    <col_dist_top            ; 4247 d768
        LDA    #$FF                     ; 4249 86ff
        BRA    b4_loc_424E              ; 424B 2001
b4_loc_424D
        CLRA                            ; 424D 4f  outside
b4_loc_424E
        LEAS   <<6,S                    ; 424E 3266  three size words
        RTS                             ; 4250 39

* Reaction to a contact. In: Y = box, col_dist_*, col_object. Box byte +A = sides that count: b0 top, b1 low X, b2 front (low Y),
* b3 high X, b4 back (high Y), b5 bottom. Box byte +9 low nibble = surface type; what it is on the screen:
* 0 = floor, wall, kerb: solid. 1 = ladder: climbed up and down only (missions 1, 2). 2 = wire fence: also sideways (mission 2).
* 3 = rock face behind the bridge (mission 3), climbed like the fence. 4 = hole to fall into: end of the conveyor belt (mission 2),
* the two holes in the forest path (mission 3). 5 = water under the broken bridge (mission 3). 6 = pit in front of the walk of
* mission 4. 7 = trap door at the left wall of the throne room (mission 4), no floor effect on persons, items fall in (b4:426E). 8 = top of the lift (item) and the wall behind the belt's
* end. 9 = conveyor belt. A = steps of the stacked boxes in the factory (mission 2), objects that land on it bounce. B = top of a crate (item kind 4).
* C, E = not used by any box. D = front of the statue walk (mission 4), lets enemies pass. F = upper edge of a ladder or rock face.
* Types 1-3 are climbable at the front side and ordinary floor on top; 4-7 are zones that only set col_surface.
col_respond
        LDB    #$06                     ; 4251 c606  six sides, in the order of the bits and of col_dist_top ... col_dist_bottom
        LDA    <<$0A,Y                  ; 4253 a62a
        LDX    #col_dist_top            ; 4255 8e0b68
b4_loc_4258
        LSRA                            ; 4258 44  b0 set: contact through this side counts
        BCS    b4_loc_425F              ; 4259 2504
        CLR    ,X                       ; 425B 6f84  side does not count: distance FF, so that it is never the nearest
        DEC    ,X                       ; 425D 6a84
b4_loc_425F
        LEAX   <<1,X                    ; 425F 3001
        DECB                            ; 4261 5a
        BNE    b4_loc_4258              ; 4262 26f4
        JSR    col_is_zone              ; 4264 bd4329  types 4-7
        TSTB                            ; 4267 5d
        BEQ    b4_loc_4282              ; 4268 2718  0 = something solid
        CMPA   #$07                     ; 426A 8107  only the trap door needs the test below
        BNE    b4_loc_427D              ; 426C 260f
        LDB    trap_door_flags          ; 426E f60af8  switch of type 7. Closed when b7, b6, b0 are all 0 or all 1. Only b3:7261 was meant to open it, but $0AF8 is also lift_enemies + 3 (b0:5D3D)
        ANDB   #$C1                     ; 4271 c4c1
        LBEQ   b4_loc_4316              ; 4273 1027009f  all 0, as after the start of a game: closed, no contact
        CMPB   #$C1                     ; 4277 c1c1  all 1: closed too. In play $B3 (enemy record $04B3, stored by b0:5D3D in mission 2) gives $81 here = open
        LBEQ   b4_loc_4316              ; 4279 10270099
b4_loc_427D
        STA    <col_surface             ; 427D 974a  zone: report the type, no push, no support. For type 7 only items ($CD0A) and the walk test of enemies (b1:475E) react to it
        JMP    b4_loc_4316              ; 427F 7e4316
b4_loc_4282
        LDA    #$01                     ; 4282 8601  look for the nearest side, start with the top
        LDX    #col_dist_top            ; 4284 8e0b68
        LDB    ,X                       ; 4287 e684
        BEQ    b4_loc_42A1              ; 4289 2716  already at the top: standing on it
b4_loc_428B
        CMPB   A,X                      ; 428B e186  top at most as far as side A: keep it
        BHI    b4_loc_42CE              ; 428D 223f  a side is nearer: push out sideways
        INCA                            ; 428F 4c
        CMPA   #$06                     ; 4290 8106  top, 3 sides, back and bottom compared
        BNE    b4_loc_428B              ; 4292 26f7
        CLRA                            ; 4294 4f  lift the object to the top
        PSHS   B,A                      ; 4295 3406
        ADDD   <col_out_z               ; 4297 d352  col_out_z
        STD    <col_out_z               ; 4299 dd52  col_out_z
        PULS   A,B                      ; 429B 3506
        ADDD   <col_probe_h             ; 429D d360  and the probe with it, for the boxes that follow
        STD    <col_probe_h             ; 429F dd60
b4_loc_42A1
        LDX    <col_object              ; 42A1 9e54
        LDA    <$15,X                   ; 42A3 a68815  standing on the box
        BITA   #$40                     ; 42A6 8540  +$15 b6 of the object: keep the lookahead displacement in X
        BEQ    b4_loc_42BE              ; 42A8 2714  on the ground already
        LDX    #col_lookahead           ; 42AA 8e4130  landing from a jump or fall: the step ahead becomes part of the position, so the object ends up well over the box
        LDB    <col_move_dir            ; 42AD d659
        LSLB                            ; 42AF 58
        LSLB                            ; 42B0 58
        ABX                             ; 42B1 3a
        LDD    <col_out_x               ; 42B2 dc4e  col_out_x
        ADDD   ,X                       ; 42B4 e384
        STD    <col_out_x               ; 42B6 dd4e  col_out_x
        LDD    <col_probe_x             ; 42B8 dc5a  the probe, too
        ADDD   ,X                       ; 42BA e384
        STD    <col_probe_x             ; 42BC dd5a
b4_loc_42BE
        LDA    <<9,Y                    ; 42BE a629  A = surface type for the report
        ANDA   #$0F                     ; 42C0 840f
        CMPA   #$04                     ; 42C2 8104  types 1-3 are ordinary floor when stood on
        BCC    b4_loc_42C7              ; 42C4 2401
        CLRA                            ; 42C6 4f  report type 0 = ordinary floor
b4_loc_42C7
        JSR    col_report               ; 42C7 bd44ca
        INC    <col_n_top               ; 42CA 0c6f  test counter
        BRA    b4_loc_4316              ; 42CC 2048
b4_loc_42CE
        LDA    <<9,Y                    ; 42CE a629  nearest side is not the top
        ANDA   #$0F                     ; 42D0 840f
        CMPA   #$0F                     ; 42D2 810f
        BNE    b4_loc_42DB              ; 42D4 2605  not the upper edge of a ladder
        JSR    col_ramp                 ; 42D6 bd449a
        BRA    b4_loc_4316              ; 42D9 203b
b4_loc_42DB
        CMPA   #$0E                     ; 42DB 810e  type E: not reached, no box has this type
        BNE    b4_loc_42E7              ; 42DD 2608
        LDX    <col_object              ; 42DF 9e54
        LDA    <<1,X                    ; 42E1 a601  stops players only
        CMPA   #$02                     ; 42E3 8102  type 2 and up = enemy
        BCC    b4_loc_4316              ; 42E5 242f
b4_loc_42E7
        LDA    <<9,Y                    ; 42E7 a629  type D lets enemies pass
        ANDA   #$0F                     ; 42E9 840f
        CMPA   #$0D                     ; 42EB 810d
        BNE    b4_loc_4309              ; 42ED 261a  solid for everybody
        LDX    <col_object              ; 42EF 9e54
        LDA    <<1,X                    ; 42F1 a601  players are always stopped
        CMPA   #$02                     ; 42F3 8102
        BCS    b4_loc_4309              ; 42F5 2512
        LDD    <col_probe_y             ; 42F7 dc5e  depth of an enemy
        CMPD   #$0048                   ; 42F9 10830048  from depth $48 on (behind the first 8 lines) the enemy is pushed as well
        BCC    b4_loc_4309              ; 42FD 240a
        LDA    <col_move_dir            ; 42FF 9659  in the first 8 lines he may go on along X
        CMPA   #$03                     ; 4301 8103  moving along X
        BEQ    b4_loc_4316              ; 4303 2711  to the right
        CMPA   #$07                     ; 4305 8107  to the left
        BEQ    b4_loc_4316              ; 4307 270d
b4_loc_4309
        JSR    col_push_nearest         ; 4309 bd4343  solid: out through the nearest side
        BRA    b4_loc_4316              ; 430C 2008
        LDX    #col_dir_reactions       ; 430E 8e4317  not reached: no path leads here. An older version: one reaction per direction of the move
        LDB    <col_move_dir            ; 4311 d659
        LSLB                            ; 4313 58
        JSR    [B,X]                    ; 4314 ad95
b4_loc_4316
        RTS                             ; 4316 39

* reaction per col_move_dir 0-7; used only by the unreachable code at $430E, and direction 8 is missing
col_dir_reactions
        FDB    col_push_nearest         ; 4317
        FDB    col_push_y_down          ; 4319
        FDB    col_push_xy_low          ; 431B
        FDB    col_push_x_down          ; 431D
        FDB    col_push_x_low_y_high    ; 431F
        FDB    col_push_y_up            ; 4321
        FDB    col_push_xy_high         ; 4323
        FDB    col_push_x_up            ; 4325
        FDB    col_push_x_high_y_low    ; 4327

* Looks the type of box Y up in the list of zone types. Out: A = type, B = FF for a zone (4-7), 0 for a solid box
col_is_zone
        LDX    #col_zone_types          ; 4329 8e433e  list of the zone types
        LDA    <<9,Y                    ; 432C a629
        ANDA   #$0F                     ; 432E 840f  low nibble = type
        LDB    #$FF                     ; 4330 c6ff  FF ends the list and is the result as well
b4_loc_4332
        CMPA   ,X                       ; 4332 a184
        BEQ    b4_loc_433D              ; 4334 2707  found: B is still FF
        LEAX   <<1,X                    ; 4336 3001
        CMPB   ,X                       ; 4338 e184
        BNE    b4_loc_4332              ; 433A 26f6
        CLRB                            ; 433C 5f  solid
b4_loc_433D
        RTS                             ; 433D 39
col_zone_types
        FCB    $04,$05,$06,$07,$FF      ; 433E

* Pushes the object out through the nearest of the four upright sides. On a tie the order is left, front, right, back.
* In: col_dist_* (FF = side that does not count). A box where no side counts never comes here: its type is a zone.
col_push_nearest
        LDX    #col_push_x_down         ; 4343 8e4406
        LDA    <col_dist_x0             ; 4346 9669  distance to the left side
        CMPA   <col_dist_y0             ; 4348 916a
        BLS    b4_loc_4351              ; 434A 2305
        LDX    #col_push_y_down         ; 434C 8e4363  the front is nearer
        LDA    <col_dist_y0             ; 434F 966a
b4_loc_4351
        CMPA   <col_dist_x1             ; 4351 916b  compare the best so far with the right side
        BLS    b4_loc_435A              ; 4353 2305
        LDX    #col_push_x_up           ; 4355 8e4470  the right side is nearer
        LDA    <col_dist_x1             ; 4358 966b
b4_loc_435A
        CMPA   <col_dist_y1             ; 435A 916c  and with the back
        BLS    b4_loc_4361              ; 435C 2303
        LDX    #col_push_y_up           ; 435E 8e442f  the back is nearer
b4_loc_4361
        JMP    ,X                       ; 4361 6e84  the push routine returns to col_respond

* Out through the front (low Y): the object came from the front and wanted to go back.
* Types 1-3: this is the climbable front. The object is lined up and reported at a ladder, not as blocked.
col_push_y_down
        CLRA                            ; 4363 4f
        LDB    <col_dist_y0             ; 4364 d66a  distance to the front
        CMPB   #$FF                     ; 4366 c1ff  FF = this side does not count
        BNE    b4_loc_436D              ; 4368 2603
        JSR    col_error_hang           ; 436A bd45cf  not reached: the nearest side was chosen, FF cannot win
b4_loc_436D
        PSHS   B,A                      ; 436D 3406  0,S = way back
        CMPY   #col_box_5773            ; 436F 108c5773  the ladder beside the striped wall of mission 2 (X $0618)
        BNE    b4_loc_437F              ; 4373 260a
        LDX    <col_object              ; 4375 9e54  is not felt by objects that fly or fall
        LDA    ,X                       ; 4377 a684
        ANDA   #$0F                     ; 4379 840f
        CMPA   #$02                     ; 437B 8102
        BEQ    b4_loc_43BB              ; 437D 273c  no push
b4_loc_437F
        LDA    <<9,Y                    ; 437F a629
        ANDA   #$0F                     ; 4381 840f  surface type
        BEQ    b4_loc_439D              ; 4383 2718  0: plain wall
        CMPA   #$04                     ; 4385 8104  8 and up: a wall as well
        BCC    b4_loc_439D              ; 4387 2414
        INC    <col_n_climb             ; 4389 0c71  types 1-3 climbable
        JSR    col_report               ; 438B bd44ca  col_surface = type, front bit in col_floor
        JSR    col_snap_ladder          ; 438E bd43be  line up with the ladder
        CMPY   #col_box_5773            ; 4391 108c5773  this box reports $0F in place of 1: marks it for the player code ($8DC2)
        BNE    b4_loc_43A9              ; 4395 2612
        LDA    #$0F                     ; 4397 860f
        STA    <col_surface             ; 4399 974a
        BRA    b4_loc_43A9              ; 439B 200c  col_surface was 1
b4_loc_439D
        INC    <col_n_side              ; 439D 0c70  wall: blocked going to the back
        LDA    #$02                     ; 439F 8602  bit for +Y; an earlier contact is overwritten
        STA    <col_blocked             ; 43A1 974b
        LDA    <<1,S                    ; 43A3 a661  one more pixel, clear of the box
        ADDA   #$01                     ; 43A5 8b01
        STA    <<1,S                    ; 43A7 a761
b4_loc_43A9
        LDD    <col_out_y               ; 43A9 dc50  working position to the front by that much
        SUBD   ,S                       ; 43AB a3e4
        STD    <col_out_y               ; 43AD dd50
        LDD    <col_probe_y             ; 43AF dc5e
        SUBD   ,S                       ; 43B1 a3e4
        STD    <col_probe_y             ; 43B3 dd5e
        LDD    <col_out_z               ; 43B5 dc52  Y + Z changes with Y: the height stays
        SUBD   ,S                       ; 43B7 a3e4
        STD    <col_out_z               ; 43B9 dd52  col_out_z
b4_loc_43BB
        LEAS   <<2,S                    ; 43BB 3262
        RTS                             ; 43BD 39

* Contact with a climbable front. In: Y = box. The boxes in col_ladder_tbl are narrow ladders: X is set to the middle of the ladder.
* The step ahead in Y (direction of the move) is added, as the push back that follows is counted from the probe.
col_snap_ladder
        LDX    #col_ladder_tbl          ; 43BE 8e43eb  list of ladders
        LDD    #$FFFF                   ; 43C1 ccffff
b4_loc_43C4
        CMPY   ,X                       ; 43C4 10ac84  look for this box in the list
        BEQ    b4_loc_43D2              ; 43C7 2709
        LEAX   <<4,X                    ; 43C9 3004
        CMPD   ,X                       ; 43CB 10a384  end of the list: fence or rock face, X stays
        BNE    b4_loc_43C4              ; 43CE 26f4
        BRA    b4_loc_43D6              ; 43D0 2004
b4_loc_43D2
        LDD    <<2,X                    ; 43D2 ec02  middle of the ladder
        STD    <col_out_x               ; 43D4 dd4e  col_out_x
b4_loc_43D6
        LDX    #col_lookahead           ; 43D6 8e4130  step ahead of this direction
        LDB    <col_move_dir            ; 43D9 d659
        LSLB                            ; 43DB 58
        LSLB                            ; 43DC 58
        ABX                             ; 43DD 3a
        LDD    <col_out_y               ; 43DE dc50  only the depth
        ADDD   <<2,X                    ; 43E0 e302
        STD    <col_out_y               ; 43E2 dd50
        LDD    <col_out_z               ; 43E4 dc52  Y + Z with it
        ADDD   <<2,X                    ; 43E6 e302
        STD    <col_out_z               ; 43E8 dd52  col_out_z
        RTS                             ; 43EA 39

* ladders: box, X the climber is set to; ends with FFFF
col_ladder_tbl
        FDB    col_box_4F75             ; 43EB  mission 1, left ladder of the building
        FDB    $020A                    ; 43ED
        FDB    col_box_4FC2             ; 43EF  mission 1, right ladder of the building
        FDB    $030A                    ; 43F1
        FDB    col_box_5844             ; 43F3  mission 2, ladder in the factory
        FDB    $07AE                    ; 43F5
        FDB    col_box_5773             ; 43F7  mission 2, narrow ladder right of the striped wall
        FDB    $0618                    ; 43F9
        FDB    $FFFF                    ; 43FB

* Not reached (only in col_dir_reactions): the nearer of left and front side
col_push_xy_low
        LDA    <col_dist_x0             ; 43FD 9669  unreachable: called from $430E only
        CMPA   <col_dist_y0             ; 43FF 916a
        BCS    col_push_x_down          ; 4401 2503
        JMP    col_push_y_down          ; 4403 7e4363

* Out through the left side (low X): object moved to the right into the box
col_push_x_down
        CLRA                            ; 4406 4f
        LDB    <col_dist_x0             ; 4407 d669  distance to the left side
        CMPB   #$FF                     ; 4409 c1ff
        BNE    b4_loc_4410              ; 440B 2603
        JSR    col_error_hang           ; 440D bd45cf  not reached, FF is never the nearest
b4_loc_4410
        ADDB   #$01                     ; 4410 cb01  one pixel clear of the box
        PSHS   B,A                      ; 4412 3406
        LDD    <col_out_x               ; 4414 dc4e  working X to the left
        SUBD   ,S                       ; 4416 a3e4
        STD    <col_out_x               ; 4418 dd4e  col_out_x
        LDD    <col_probe_x             ; 441A dc5a  probe as well, for the boxes that follow
        SUBD   ,S++                     ; 441C a3e1
        STD    <col_probe_x             ; 441E dd5a
        LDA    #$01                     ; 4420 8601  blocked going +X
        STA    <col_blocked             ; 4422 974b
        INC    <col_n_side              ; 4424 0c70
        RTS                             ; 4426 39

* Not reached (only in col_dir_reactions): the nearer of left and back side
col_push_x_low_y_high
        LDA    <col_dist_x0             ; 4427 9669  unreachable: called from $430E only
        CMPA   <col_dist_y1             ; 4429 916c
        BCS    col_push_x_down          ; 442B 25d9
        BRA    col_push_y_up            ; 442D 2000

* Out through the back (high Y): object moved to the front into the box; the front edge of all floors is made of such boxes
col_push_y_up
        LDB    <col_dist_y1             ; 442F d66c
        CMPB   #$FF                     ; 4431 c1ff
        BNE    b4_loc_4438              ; 4433 2603
        JSR    col_error_hang           ; 4435 bd45cf  not reached, FF is never the nearest
b4_loc_4438
        CMPY   #col_box_57CB            ; 4438 108c57cb  box in front of the ladder beside the striped wall, mission 2
        BNE    b4_loc_4448              ; 443C 260a
        LDX    <col_object              ; 443E 9e54  players and enemies in a jump pass (seen in play: jump kick from the ladder)
        LDA    ,X                       ; 4440 a684
        ANDA   #$0F                     ; 4442 840f
        CMPA   #$02                     ; 4444 8102
        BEQ    b4_loc_4467              ; 4446 271f  no push
b4_loc_4448
        CLRA                            ; 4448 4f
        ADDB   #$01                     ; 4449 cb01  one pixel clear of the box
        PSHS   B,A                      ; 444B 3406
        INC    <col_n_side              ; 444D 0c70
        LDD    <col_out_y               ; 444F dc50  to the back
        ADDD   ,S                       ; 4451 e3e4
        STD    <col_out_y               ; 4453 dd50
        LDD    <col_probe_y             ; 4455 dc5e
        ADDD   ,S                       ; 4457 e3e4
        STD    <col_probe_y             ; 4459 dd5e
        LDD    <col_out_z               ; 445B dc52  Y + Z with it: the height stays
        ADDD   ,S                       ; 445D e3e4
        STD    <col_out_z               ; 445F dd52  col_out_z
        LEAS   <<2,S                    ; 4461 3262
        LDA    #$08                     ; 4463 8608  blocked going -Y
        STA    <col_blocked             ; 4465 974b
b4_loc_4467
        RTS                             ; 4467 39

* Not reached (only in col_dir_reactions): the nearer of right and back side
col_push_xy_high
        LDA    <col_dist_y1             ; 4468 966c  unreachable: called from $430E only
        CMPA   <col_dist_x1             ; 446A 916b
        BCS    col_push_y_up            ; 446C 25c1
        BRA    col_push_x_up            ; 446E 2000

* Out through the right side (high X): object moved to the left into the box
col_push_x_up
        CLRA                            ; 4470 4f
        LDB    <col_dist_x1             ; 4471 d66b
        CMPB   #$FF                     ; 4473 c1ff
        BNE    b4_loc_447A              ; 4475 2603
        JSR    col_error_hang           ; 4477 bd45cf  not reached, FF is never the nearest
b4_loc_447A
        ADDB   #$01                     ; 447A cb01  one pixel clear of the box
        PSHS   B,A                      ; 447C 3406
        LDD    <col_out_x               ; 447E dc4e  working X to the right
        ADDD   ,S                       ; 4480 e3e4
        STD    <col_out_x               ; 4482 dd4e  col_out_x
        LDD    <col_probe_x             ; 4484 dc5a  probe as well
        ADDD   ,S++                     ; 4486 e3e1
        STD    <col_probe_x             ; 4488 dd5a
        LDA    #$04                     ; 448A 8604  blocked going -X
        STA    <col_blocked             ; 448C 974b
        INC    <col_n_side              ; 448E 0c70
        RTS                             ; 4490 39

* Not reached (only in col_dir_reactions): the nearer of right and front side
col_push_x_high_y_low
        LDA    <col_dist_x1             ; 4491 966b  unreachable: called from $430E only
        CMPA   <col_dist_y0             ; 4493 916a
        BCS    col_push_x_up            ; 4495 25d9
        JMP    col_push_y_down          ; 4497 7e4363

* Type F, a layer 1 pixel thick at the upper edge of a ladder, fence or rock face, in front of it: somebody who steps over the edge
* from above comes into it. He is put 1 pixel back and 1 pixel lower per frame, that is onto the climbable front below.
col_ramp
        LDB    <col_dist_y1             ; 449A d66c
        CMPB   #$FF                     ; 449C c1ff  this side must count, all type F boxes have it (+A = $10)
        BNE    b4_loc_44A3              ; 449E 2603
        JSR    col_error_hang           ; 44A0 bd45cf  not reached
b4_loc_44A3
        CLRA                            ; 44A3 4f
        ADDD   #$0001                   ; 44A4 c30001  constant 1; the distance is not used
        PSHS   B,A                      ; 44A7 3406
        INC    <col_n_ramp              ; 44A9 0c6e
        LDD    <col_out_y               ; 44AB dc50  depth + 1
        ADDD   ,S                       ; 44AD e3e4
        STD    <col_out_y               ; 44AF dd50
        LDD    <col_probe_y             ; 44B1 dc5e  probe the same
        ADDD   ,S                       ; 44B3 e3e4
        STD    <col_probe_y             ; 44B5 dd5e
        LDD    <col_out_z               ; 44B7 dc52  Y + Z: + 1 for the depth, - 1 for the height
        ADDD   ,S                       ; 44B9 e3e4
        SUBD   #$0001                   ; 44BB 830001
        STD    <col_out_z               ; 44BE dd52  col_out_z
        LDD    <col_probe_h             ; 44C0 dc60  probe 1 lower
        SUBD   #$0001                   ; 44C2 830001
        STD    <col_probe_h             ; 44C5 dd60
        LEAS   <<2,S                    ; 44C7 3262
        RTS                             ; 44C9 39

* Reports a contact of type A: col_surface = A (if not 0) and the bit of the probe in col_floor or col_floor2.
* In: A = type 0-F, U = col_surface, col_probe_n.
col_report
        TSTA                            ; 44CA 4d
        BEQ    b4_loc_44CF              ; 44CB 2702
        STA    <col_surface             ; 44CD 974a  the last special surface wins
b4_loc_44CF
        LDX    #col_report_tbl          ; 44CF 8e44e7
        LSLA                            ; 44D2 48  2 bytes per type
        LEAX   A,X                      ; 44D3 3086
        LDA    <<1,X                    ; 44D5 a601  bit of probe 1
        LDB    <col_probe_n             ; 44D7 d658  probe 1: as it is
        DECB                            ; 44D9 5a
        BEQ    b4_loc_44E0              ; 44DA 2704
b4_loc_44DC
        LSRA                            ; 44DC 44  one bit to the right for each further probe
        DECB                            ; 44DD 5a
        BNE    b4_loc_44DC              ; 44DE 26fc
b4_loc_44E0
        LDB    ,X                       ; 44E0 e684  offset of the result byte
        ORA    B,U                      ; 44E2 aac5
        STA    B,U                      ; 44E4 a7c5
        RTS                             ; 44E6 39

* per type: offset of the result byte from col_surface, bit of probe 1
col_report_tbl
        FCB    $03,$80                  ; 44E7  0 ordinary floor: col_floor b7-b4
        FCB    $03,$08                  ; 44E9  1-3 climbable front: col_floor b3-b0
        FCB    $03,$08                  ; 44EB
        FCB    $03,$08                  ; 44ED
        FCB    $00,$00                  ; 44EF  4-7 zones: nothing to report here
        FCB    $00,$00                  ; 44F1
        FCB    $00,$00                  ; 44F3
        FCB    $00,$00                  ; 44F5
        FCB    $02,$80                  ; 44F7  8-C special surface: col_floor2 b7-b4, tested by the callers next to col_floor
        FCB    $02,$80                  ; 44F9
        FCB    $02,$80                  ; 44FB
        FCB    $02,$80                  ; 44FD
        FCB    $02,$80                  ; 44FF
        FCB    $00,$00                  ; 4501  D-F: type only, no support bit
        FCB    $00,$00                  ; 4503
        FCB    $00,$00                  ; 4505

* Tests the object against the items that act as obstacles: the lift of mission 2 (kind 1) and boxes (kind 4).
* In: col_object, working position. The item record takes the place of the box list pointer.
col_test_items
        LDX    #items                   ; 4507 8e075b  16 item records
        STX    <col_list_ptr            ; 450A 9f56
        LDB    #$10                     ; 450C c610
b4_loc_450E
        PSHS   B                        ; 450E 3404
        TST    ,X                       ; 4510 6d84  b7 = item in use
        BPL    b4_loc_452E              ; 4512 2a1a
        LDA    <$17,X                   ; 4514 a68817  item kind
        LDX    #col_item_tbl            ; 4517 8e453b
        LDB    #$FF                     ; 451A c6ff
b4_loc_451C
        CMPA   ,X                       ; 451C a184  compare the kind of the item with the table
        BEQ    b4_loc_4528              ; 451E 2708
        LEAX   <<5,X                    ; 4520 3005
        CMPB   ,X                       ; 4522 e184  end of the table: no obstacle
        BNE    b4_loc_451C              ; 4524 26f6
        BRA    b4_loc_452E              ; 4526 2006
b4_loc_4528
        LDY    <<3,X                    ; 4528 10ae03  box of the kind
        JSR    [<1,X]                   ; 452B ad9801  test routine of the kind
b4_loc_452E
        LDX    <col_list_ptr            ; 452E 9e56
        LEAX   <$21,X                   ; 4530 308821  next item record, $21 bytes
        STX    <col_list_ptr            ; 4533 9f56
        PULS   B                        ; 4535 3504
        DECB                            ; 4537 5a
        BNE    b4_loc_450E              ; 4538 26d4
        RTS                             ; 453A 39

* 5 bytes per kind: item kind, routine, box relative to the item; ends with FF
col_item_tbl
        FCB    $01                      ; 453B  kind 1 = lift
        FDB    col_test_item            ; 453C
        FDB    col_item1_box            ; 453E
        FCB    $04                      ; 4540  kind 4 = crate
        FDB    col_test_item4           ; 4541
        FDB    col_item4_box            ; 4543
        FCB    $FF                      ; 4545

* The four probes against the box of one item. In: Y = box, col_list_ptr = item record
col_test_item
        LDB    #$01                     ; 4546 c601  from the first probe
        STB    <col_probe_n             ; 4548 d758
b4_loc_454A
        JSR    col_get_probe            ; 454A bd40e6
        TSTA                            ; 454D 4d  probe not used
        BEQ    b4_loc_455C              ; 454E 270c
        JSR    col_load_item_box        ; 4550 bd4565  box to the place of the item
        JSR    col_inside_box           ; 4553 bd41e0
        TSTA                            ; 4556 4d
        BEQ    b4_loc_455C              ; 4557 2703  not inside
        JSR    col_respond              ; 4559 bd4251  the same reactions as for map boxes
b4_loc_455C
        INC    <col_probe_n             ; 455C 0c58
        LDB    <col_probe_n             ; 455E d658
        CMPB   #$05                     ; 4560 c105  4 probes done
        BCS    b4_loc_454A              ; 4562 25e6
        RTS                             ; 4564 39

* Same as col_load_box, for a box relative to the item. In: Y = box, col_list_ptr = item record
col_load_item_box
        LDX    <col_list_ptr            ; 4565 9e56  X = item
        LDD    <<6,X                    ; 4567 ec06  item Y + front side of the box
        ADDD   <<2,Y                    ; 4569 e322
        STD    <col_box_y               ; 456B dd64
        LDD    <<8,X                    ; 456D ec08  item Z + bottom; the record holds a plain height, not Y + height
        ADDD   <<4,Y                    ; 456F e324
        SUBD   <col_box_y               ; 4571 9364  the subtraction and the addition cancel out
        ADDD   <col_box_y               ; 4573 d364
        STD    <col_box_h               ; 4575 dd66
        LDA    <<9,Y                    ; 4577 a629  form as in col_load_box
        ANDA   #$C0                     ; 4579 84c0
        CMPA   #$40                     ; 457B 8140
        BCC    b4_loc_458F              ; 457D 2410
        LDD    <<4,X                    ; 457F ec04  form 0: not reached, the two item boxes have form 1 and form 2
        ADDD   ,Y                       ; 4581 e3a4
        SUBD   <col_box_y               ; 4583 9364
        STD    <col_box_x               ; 4585 dd62
        LDD    <col_probe_x             ; 4587 dc5a
        SUBD   <col_probe_y             ; 4589 935e
        STD    <col_probe_edge          ; 458B dd5c
        BRA    b4_loc_45AB              ; 458D 201c
b4_loc_458F
        BNE    b4_loc_45A1              ; 458F 2610
        LDD    <<4,X                    ; 4591 ec04  form 1: X + Y (lift)
        ADDD   ,Y                       ; 4593 e3a4
        ADDD   <col_box_y               ; 4595 d364
        STD    <col_box_x               ; 4597 dd62
        LDD    <col_probe_x             ; 4599 dc5a  probe in the same measure
        ADDD   <col_probe_y             ; 459B d35e
        STD    <col_probe_edge          ; 459D dd5c
        BRA    b4_loc_45AB              ; 459F 200a
b4_loc_45A1
        LDD    <<4,X                    ; 45A1 ec04  upright (crate)
        ADDD   ,Y                       ; 45A3 e3a4
        STD    <col_box_x               ; 45A5 dd62
        LDD    <col_probe_x             ; 45A7 dc5a  plain X
        STD    <col_probe_edge          ; 45A9 dd5c
b4_loc_45AB
        RTS                             ; 45AB 39

* Item kind 4 (crate): an obstacle only while it stands (state 0), not when it is lifted, thrown or broken
col_test_item4
        LDX    <col_list_ptr            ; 45AC 9e56
        LDB    <$1B,X                   ; 45AE e6881b  state without its b7
        ANDB   #$7F                     ; 45B1 c47f
        BNE    b4_loc_45B8              ; 45B3 2603  carried, flying or broken
        JSR    col_test_item            ; 45B5 bd4546
b4_loc_45B8
        RTS                             ; 45B8 39

* box of the lift: X, Y, height relative to the item
col_item1_box
        FDB    $FFF4,$FFE4,$FFF0        ; 45B9  X - 12, Y - 28, height - 16
        FCB    $48,$1A,$10,$48,$01      ; 45BF  72 wide, 26 deep, 16 high; form 1, type 8; only the top counts

* box of a crate
col_item4_box
        FDB    $0000,$0000,$0000        ; 45C4
        FCB    $18,$10,$18,$8B,$1F      ; 45CA  24 wide, 16 deep, 24 high; upright, type B; all sides but the bottom count

* Error trap for a push through a side that does not count. Writes 25 32 32 (E, R, R in the letter code of the text) into the
* shared RAM at $21D0 and hangs. The caller's return address is in X, for a debugger. No push routine can be entered with FF.
        SETDP  0
col_error_hang
        PSHS   X,B,A                    ; 45CF 3416  never executed: FF is never the nearest side, and a box without any upright side is a zone, a ladder edge or has a near top
        LDX    <<4,S                    ; 45D1 ae64  address behind the call
        LDD    #$2532                   ; 45D3 cc2532  the text codes of E and R
        STD    com_ram+$1D0             ; 45D6 fd21d0
        STB    com_ram+$1D2             ; 45D9 f721d2
        PULS   A,B                      ; 45DC 3506
b4_loc_45DE
        NOP                             ; 45DE 12  endless loop
        NOP                             ; 45DF 12
        NOP                             ; 45E0 12
        JMP    b4_loc_45DE              ; 45E1 7e45de

* Leftover of an older build up to $47FF: not executed and not read
        FCB    $35,$10,$39,$8A,$02,$97,$00,$CC,$00,$00,$93,$03,$DD,$03,$EC,$24 ; 45E4
        FCB    $A3,$04,$DD,$01,$2A,$0D,$96,$00,$8A,$01,$97,$00,$CC,$00,$00,$93 ; 45F4
        FCB    $01,$DD,$01,$35,$FE,$34,$7E,$10,$9E,$00,$0F,$00,$EC,$26,$A3,$06 ; 4604
        FCB    $DD,$03,$2A,$0D,$96,$00,$8A,$02,$97,$00,$CC,$00,$00,$93,$03,$DD ; 4614
        FCB    $03,$EC,$24,$A3,$04,$DD,$01,$2A,$0D,$96,$00,$8A,$01,$97,$00,$CC ; 4624
        FCB    $00,$00,$93,$01,$DD,$01,$EC,$28,$A3,$08,$DD,$05,$2A,$0D,$96,$00 ; 4634
        FCB    $8A,$04,$97,$00,$CC,$00,$00,$93,$05,$DD,$05,$35,$FE,$34,$7E,$32 ; 4644
        FCB    $71,$BD,$45,$D6,$BD,$46,$A2,$25,$3D,$D6,$02,$0D,$01,$27,$02,$C6 ; 4654
        FCB    $FF,$4F,$ED,$E4,$D6,$04,$0D,$03,$27,$02,$C6,$FF,$4F,$ED,$62,$E3 ; 4664
        FCB    $E4,$ED,$64,$E6,$61,$96,$00,$27,$06,$81,$03,$27,$02,$E6,$63,$86 ; 4674
        FCB    $40,$3D,$10,$AE,$64,$BD,$48,$B0,$ED,$64,$10,$8E,$46,$9E,$96,$00 ; 4684
        FCB    $A6,$A6,$AB,$65,$1C,$FE,$32,$6F,$35,$FE,$00,$40,$C0,$80,$32,$7C ; 4694
        FCB    $EC,$04,$ED,$E4,$EC,$06,$E3,$08,$ED,$62,$EC,$E4,$C3,$00,$20,$81 ; 46A4
        FCB    $FF,$27,$25,$10,$93,$3C,$25,$20,$DC,$3C,$C3,$01,$20,$10,$A3,$E4 ; 46B4
        FCB    $25,$16,$EC,$62,$C3,$00,$20,$81,$FF,$27,$0D,$10,$93,$3F,$25,$08 ; 46C4
        FCB    $DC,$3F,$C3,$01,$20,$10,$A3,$62,$32,$64,$39,$34,$34,$32,$7B,$BD ; 46D4
        FCB    $45,$D6,$96,$00,$1F,$89,$48,$48,$48,$84,$08,$97,$00,$58,$C4,$04 ; 46E4
        FCB    $DA,$00,$D7,$00,$DC,$01,$10,$93,$03,$25,$0F,$0C,$00,$0C,$00,$44 ; 46F4
        FCB    $56,$10,$93,$03,$24,$0F,$0C,$00,$20,$0B,$DC,$03,$44,$56,$10,$93 ; 4704
        FCB    $01,$24,$02,$0C,$00,$10,$8E,$47,$25,$D6,$00,$A6,$A5,$32,$65,$35 ; 4714
        FCB    $B4,$00,$20,$40,$20,$80,$60,$40,$60,$00,$E0,$C0,$E0,$80,$A0,$C0 ; 4724
        FCB    $A0,$34,$66,$32,$7F,$EE,$88,$2D,$A6,$02,$84,$7F,$81,$7F,$10,$27 ; 4734
        FCB    $00,$7F,$10,$8E,$02,$81,$B6,$03,$A1,$81,$10,$10,$24,$00,$72,$C6 ; 4744
        FCB    $08,$3D,$31,$AB,$A6,$88,$16,$84,$06,$27,$0C,$E6,$41,$E7,$A4,$84 ; 4754
        FCB    $02,$27,$08,$A6,$42,$20,$06,$A6,$01,$A7,$A4,$A6,$02,$A7,$21,$EC ; 4764
        FCB    $04,$ED,$22,$EC,$06,$ED,$24,$EC,$08,$ED,$26,$A6,$88,$1B,$84,$3F ; 4774
        FCB    $81,$06,$27,$16,$81,$0A,$27,$12,$81,$08,$27,$0E,$86,$07,$26,$22 ; 4784
        FCB    $A6,$01,$81,$04,$25,$1C,$81,$08,$24,$18,$A6,$01,$81,$02,$25,$08 ; 4794
        FCB    $A6,$41,$81,$01,$26,$0C,$27,$04,$81,$00,$27,$06,$A6,$A4,$8A,$80 ; 47A4
        FCB    $A7,$A4,$CE,$03,$81,$B6,$03,$A1,$C6,$02,$3D,$10,$AF,$CB,$7C,$03 ; 47B4
        FCB    $A1,$32,$61,$35,$E6,$34,$36,$D6,$35,$C1,$04,$24,$07,$8E,$00,$31 ; 47C4
        FCB    $A7,$85,$0C,$35,$35,$B6,$CC,$00,$00,$A3,$0F,$ED,$0F,$39,$67,$0F ; 47D4
        FCB    $66,$88,$10,$39,$A6,$0F,$2B,$0A,$81,$01,$24,$12,$CC,$01,$00,$ED ; 47E4
        FCB    $0F,$39,$EC,$0F,$83,$00,$00,$25,$05,$CC,$FF,$00 ; 47F4

* LIVE DATA to $73E6: the boxes of the map collision, in four groups (missions 1-4), each group = grids, lists, boxes.
* How a position becomes boxes: v = Y + height of the probe. Row v / 256 (1-3) and column X / 128 give the pointer to a grid here,
* the grid gives one list for each strip of 8 lines of v, the list names the boxes that can matter there.
* col_block_tbl: 3 rows (v = 01xx, 02xx, 03xx) of 64 pointers, one per 128 pixels of X; 0 = no boxes here.
* col_grid_xxxx: 32 pointers to lists, entry = (v & $FF) / 8.
* col_list_xxxx: pointers to boxes, ends with FFFF; 382 lists for 100 grids. The order matters: each push changes the position for the next.
* col_box_xxxx, 11 bytes, 179 boxes:
* +0 word X of the left side at the front, +2 word Y of the front side, +4 word Y + height of the bottom,
* +6 size in X, +7 size in depth, +8 size in height (0 = 256; only +6 has that),
* +9 b7-b6 form: 0 = left and right side run to the right with the depth (45 degrees), 1 = to the left, 2 = upright, 3 not used;
* b5-b4 always 0; b3-b0 surface type 0-F, meaning of each at $4251 (used: 0-A, D, F),
* +A sides that push out or carry: b0 top, b1 left, b2 front, b3 right, b4 back, b5 bottom (no box has b5).
* Typical: $01 = floor (top $0100 = street level), $04 = house wall behind the street, $10 = front limit of the walk, $00 = zone.
* The boxes are the shapes seen in the picture: a wall box is drawn at Y + height, so its bottom line is the foot of the wall on the screen.
col_block_tbl
        FDB    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 4800
        FDB    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 4810
        FDB    col_grid_58F4            ; 4820  X 0800, Y+height 01xx
        FDB    col_grid_5934            ; 4822  X 0880, Y+height 01xx
        FDB    col_grid_5974            ; 4824  X 0900, Y+height 01xx
        FDB    col_grid_59B4            ; 4826  X 0980, Y+height 01xx
        FDB    col_grid_5A74            ; 4828  X 0A00, Y+height 01xx
        FDB    col_grid_5AB4            ; 482A  X 0A80, Y+height 01xx
        FDB    col_grid_5B74            ; 482C  X 0B00, Y+height 01xx
        FDB    col_grid_5BB4            ; 482E  X 0B80, Y+height 01xx
        FDB    col_grid_5C74            ; 4830  X 0C00, Y+height 01xx
        FDB    col_grid_5CB4            ; 4832  X 0C80, Y+height 01xx
        FDB    col_grid_5DF4            ; 4834  X 0D00, Y+height 01xx
        FDB    col_grid_5E34            ; 4836  X 0D80, Y+height 01xx
        FDB    col_grid_5E74            ; 4838  X 0E00, Y+height 01xx
        FDB    col_grid_5EB4            ; 483A  X 0E80, Y+height 01xx
        FDB    col_grid_5F74            ; 483C  X 0F00, Y+height 01xx
        FDB    col_grid_5FB4            ; 483E  X 0F80, Y+height 01xx
        FDB    col_grid_6074            ; 4840  X 1000, Y+height 01xx
        FDB    col_grid_60B4            ; 4842  X 1080, Y+height 01xx
        FDB    col_grid_6174            ; 4844  X 1100, Y+height 01xx
        FDB    col_grid_61B4            ; 4846  X 1180, Y+height 01xx
        FDB    col_grid_6274            ; 4848  X 1200, Y+height 01xx
        FDB    col_grid_62B4            ; 484A  X 1280, Y+height 01xx
        FDB    col_grid_6374            ; 484C  X 1300, Y+height 01xx
        FDB    col_grid_63B4            ; 484E  X 1380, Y+height 01xx
        FDB    col_grid_6474            ; 4850  X 1400, Y+height 01xx
        FDB    col_grid_64B4            ; 4852  X 1480, Y+height 01xx
        FDB    col_grid_6BFB            ; 4854  X 1500, Y+height 01xx
        FDB    col_grid_6C3B            ; 4856  X 1580, Y+height 01xx
        FDB    col_grid_6C7B            ; 4858  X 1600, Y+height 01xx
        FDB    col_grid_6CBB            ; 485A  X 1680, Y+height 01xx
        FDB    col_grid_6CFB            ; 485C  X 1700, Y+height 01xx
        FDB    col_grid_6D3B            ; 485E  X 1780, Y+height 01xx
        FDB    col_grid_6D7B            ; 4860  X 1800, Y+height 01xx
        FDB    col_grid_6DBB            ; 4862  X 1880, Y+height 01xx
        FDB    col_grid_6DFB            ; 4864  X 1900, Y+height 01xx
        FDB    col_grid_6E3B            ; 4866  X 1980, Y+height 01xx
        FDB    col_grid_6E7B            ; 4868  X 1A00, Y+height 01xx
        FDB    col_grid_6EBB            ; 486A  X 1A80, Y+height 01xx
        FDB    col_grid_6F7B            ; 486C  X 1B00, Y+height 01xx
        FDB    col_grid_6FBB            ; 486E  X 1B80, Y+height 01xx
        FDB    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 4870
        FDB    col_grid_4980            ; 4880  X 0000, Y+height 02xx
        FDB    col_grid_49C0            ; 4882  X 0080, Y+height 02xx
        FDB    col_grid_4A00            ; 4884  X 0100, Y+height 02xx
        FDB    col_grid_4A40            ; 4886  X 0180, Y+height 02xx
        FDB    col_grid_4B00            ; 4888  X 0200, Y+height 02xx
        FDB    col_grid_4B40            ; 488A  X 0280, Y+height 02xx
        FDB    col_grid_4C00            ; 488C  X 0300, Y+height 02xx
        FDB    col_grid_4C40            ; 488E  X 0380, Y+height 02xx
        FDB    col_grid_4D00            ; 4890  X 0400, Y+height 02xx
        FDB    col_grid_4D40            ; 4892  X 0480, Y+height 02xx
        FDB    col_grid_503B            ; 4894  X 0500, Y+height 02xx
        FDB    col_grid_507B            ; 4896  X 0580, Y+height 02xx
        FDB    col_grid_513B            ; 4898  X 0600, Y+height 02xx
        FDB    col_grid_517B            ; 489A  X 0680, Y+height 02xx
        FDB    col_grid_523B            ; 489C  X 0700, Y+height 02xx
        FDB    col_grid_527B            ; 489E  X 0780, Y+height 02xx
        FDB    col_grid_533B            ; 48A0  X 0800, Y+height 02xx
        FDB    col_grid_537B            ; 48A2  X 0880, Y+height 02xx
        FDB    col_grid_59F4            ; 48A4  X 0900, Y+height 02xx
        FDB    col_grid_5A34            ; 48A6  X 0980, Y+height 02xx
        FDB    col_grid_5AF4            ; 48A8  X 0A00, Y+height 02xx
        FDB    col_grid_5B34            ; 48AA  X 0A80, Y+height 02xx
        FDB    col_grid_5BF4            ; 48AC  X 0B00, Y+height 02xx
        FDB    col_grid_5C34            ; 48AE  X 0B80, Y+height 02xx
        FDB    col_grid_5CF4            ; 48B0  X 0C00, Y+height 02xx
        FDB    col_grid_5D34            ; 48B2  X 0C80, Y+height 02xx
        FDB    col_grid_5D74            ; 48B4  X 0D00, Y+height 02xx
        FDB    col_grid_5DB4            ; 48B6  X 0D80, Y+height 02xx
        FDB    col_grid_5EF4            ; 48B8  X 0E00, Y+height 02xx
        FDB    col_grid_5F34            ; 48BA  X 0E80, Y+height 02xx
        FDB    col_grid_5FF4            ; 48BC  X 0F00, Y+height 02xx
        FDB    col_grid_6034            ; 48BE  X 0F80, Y+height 02xx
        FDB    col_grid_60F4            ; 48C0  X 1000, Y+height 02xx
        FDB    col_grid_6134            ; 48C2  X 1080, Y+height 02xx
        FDB    col_grid_61F4            ; 48C4  X 1100, Y+height 02xx
        FDB    col_grid_6234            ; 48C6  X 1180, Y+height 02xx
        FDB    col_grid_62F4            ; 48C8  X 1200, Y+height 02xx
        FDB    col_grid_6334            ; 48CA  X 1280, Y+height 02xx
        FDB    col_grid_63F4            ; 48CC  X 1300, Y+height 02xx
        FDB    col_grid_6434            ; 48CE  X 1380, Y+height 02xx
        FDB    col_grid_64F4            ; 48D0  X 1400, Y+height 02xx
        FDB    col_grid_6534            ; 48D2  X 1480, Y+height 02xx
        FDB    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 48D4
        FDB    $0000,$0000              ; 48E4
        FDB    col_grid_6EFB            ; 48E8  X 1A00, Y+height 02xx
        FDB    col_grid_6F3B            ; 48EA  X 1A80, Y+height 02xx
        FDB    col_grid_6FFB            ; 48EC  X 1B00, Y+height 02xx
        FDB    col_grid_703B            ; 48EE  X 1B80, Y+height 02xx
        FDB    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 48F0
        FDB    $0000,$0000              ; 4900
        FDB    col_grid_4A80            ; 4904  X 0100, Y+height 03xx
        FDB    col_grid_4AC0            ; 4906  X 0180, Y+height 03xx
        FDB    col_grid_4B80            ; 4908  X 0200, Y+height 03xx
        FDB    col_grid_4BC0            ; 490A  X 0280, Y+height 03xx
        FDB    col_grid_4C80            ; 490C  X 0300, Y+height 03xx
        FDB    col_grid_4CC0            ; 490E  X 0380, Y+height 03xx
        FDB    $0000,$0000              ; 4910
        FDB    col_grid_50BB            ; 4914  X 0500, Y+height 03xx
        FDB    col_grid_50FB            ; 4916  X 0580, Y+height 03xx
        FDB    col_grid_51BB            ; 4918  X 0600, Y+height 03xx
        FDB    col_grid_51FB            ; 491A  X 0680, Y+height 03xx
        FDB    col_grid_52BB            ; 491C  X 0700, Y+height 03xx
        FDB    col_grid_52FB            ; 491E  X 0780, Y+height 03xx
        FDB    col_grid_53BB            ; 4920  X 0800, Y+height 03xx
        FDB    col_grid_53FB            ; 4922  X 0880, Y+height 03xx
        FDB    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 4924
        FDB    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 4934
        FDB    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 4944
        FDB    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 4954
        FDB    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 4964
        FDB    $0000,$0000,$0000,$0000,$0000,$0000 ; 4974

* X 0000-007F, Y+height 0200-02FF
col_grid_4980
        FDB    col_list_4D94            ; 4980
        FDB    col_list_4D8E            ; 4982
        FDB    col_list_4D8E            ; 4984
        FDB    col_list_4D8A            ; 4986
        FDB    col_list_4D8A            ; 4988
        FDB    col_list_4D8A            ; 498A
        FDB    col_list_4D8A            ; 498C
        FDB    col_list_4D84            ; 498E
        FDB    col_list_4D84            ; 4990
        FDB    col_list_4D80            ; 4992
        FDB    col_list_4D80            ; 4994
        FDB    col_list_4D80            ; 4996
        FDB    col_list_4D80            ; 4998
        FDB    col_list_4D80            ; 499A
        FDB    col_list_4D80            ; 499C
        FDB    col_list_4D80            ; 499E
        FDB    col_list_4D80            ; 49A0
        FDB    col_list_4D80            ; 49A2
        FDB    col_list_4D80            ; 49A4
        FDB    col_list_4D80            ; 49A6
        FDB    col_list_4D80            ; 49A8
        FDB    col_list_4D80            ; 49AA
        FDB    col_list_4D80            ; 49AC
        FDB    col_list_4D80            ; 49AE
        FDB    col_list_4D80            ; 49B0
        FDB    col_list_4D80            ; 49B2
        FDB    col_list_4D80            ; 49B4
        FDB    col_list_4D80            ; 49B6
        FDB    col_list_4D80            ; 49B8
        FDB    col_list_4D80            ; 49BA
        FDB    col_list_4D80            ; 49BC
        FDB    col_list_4D80            ; 49BE

* X 0080-00FF, Y+height 0200-02FF
col_grid_49C0
        FDB    col_list_4DAC            ; 49C0
        FDB    col_list_4DA6            ; 49C2
        FDB    col_list_4DA6            ; 49C4
        FDB    col_list_4DA2            ; 49C6
        FDB    col_list_4DA2            ; 49C8
        FDB    col_list_4DA2            ; 49CA
        FDB    col_list_4DA2            ; 49CC
        FDB    col_list_4D9C            ; 49CE
        FDB    col_list_4D9C            ; 49D0
        FDB    col_list_4D98            ; 49D2
        FDB    col_list_4D98            ; 49D4
        FDB    col_list_4D98            ; 49D6
        FDB    col_list_4D98            ; 49D8
        FDB    col_list_4D98            ; 49DA
        FDB    col_list_4D98            ; 49DC
        FDB    col_list_4D98            ; 49DE
        FDB    col_list_4D98            ; 49E0
        FDB    col_list_4D98            ; 49E2
        FDB    col_list_4D98            ; 49E4
        FDB    col_list_4D98            ; 49E6
        FDB    col_list_4D98            ; 49E8
        FDB    col_list_4D98            ; 49EA
        FDB    col_list_4D98            ; 49EC
        FDB    col_list_4D98            ; 49EE
        FDB    col_list_4D98            ; 49F0
        FDB    col_list_4D98            ; 49F2
        FDB    col_list_4D98            ; 49F4
        FDB    col_list_4D98            ; 49F6
        FDB    col_list_4D98            ; 49F8
        FDB    col_list_4D98            ; 49FA
        FDB    col_list_4D98            ; 49FC
        FDB    col_list_4D98            ; 49FE

* X 0100-017F, Y+height 0200-02FF
col_grid_4A00
        FDB    col_list_4DC4            ; 4A00
        FDB    col_list_4DBE            ; 4A02
        FDB    col_list_4DBE            ; 4A04
        FDB    col_list_4DBA            ; 4A06
        FDB    col_list_4DBA            ; 4A08
        FDB    col_list_4DBA            ; 4A0A
        FDB    col_list_4DBA            ; 4A0C
        FDB    col_list_4DB4            ; 4A0E
        FDB    col_list_4DB4            ; 4A10
        FDB    col_list_4DB0            ; 4A12
        FDB    col_list_4DB0            ; 4A14
        FDB    col_list_4DB0            ; 4A16
        FDB    col_list_4DB0            ; 4A18
        FDB    col_list_4DB0            ; 4A1A
        FDB    col_list_4DB0            ; 4A1C
        FDB    col_list_4DB0            ; 4A1E
        FDB    col_list_4DB0            ; 4A20
        FDB    col_list_4DB0            ; 4A22
        FDB    col_list_4DB0            ; 4A24
        FDB    col_list_4DB0            ; 4A26
        FDB    col_list_4DB0            ; 4A28
        FDB    col_list_4DB0            ; 4A2A
        FDB    col_list_4DB0            ; 4A2C
        FDB    col_list_4DB0            ; 4A2E
        FDB    col_list_4DB0            ; 4A30
        FDB    col_list_4DB0            ; 4A32
        FDB    col_list_4DB0            ; 4A34
        FDB    col_list_4DB0            ; 4A36
        FDB    col_list_4DB0            ; 4A38
        FDB    col_list_4DB0            ; 4A3A
        FDB    col_list_4DB0            ; 4A3C
        FDB    col_list_4DB0            ; 4A3E

* X 0180-01FF, Y+height 0200-02FF
col_grid_4A40
        FDB    col_list_4DEE            ; 4A40
        FDB    col_list_4DE8            ; 4A42
        FDB    col_list_4DE8            ; 4A44
        FDB    col_list_4DE4            ; 4A46
        FDB    col_list_4DE4            ; 4A48
        FDB    col_list_4DE4            ; 4A4A
        FDB    col_list_4DE4            ; 4A4C
        FDB    col_list_4DDC            ; 4A4E
        FDB    col_list_4DDC            ; 4A50
        FDB    col_list_4DD6            ; 4A52
        FDB    col_list_4DD6            ; 4A54
        FDB    col_list_4DD6            ; 4A56
        FDB    col_list_4DD6            ; 4A58
        FDB    col_list_4DD6            ; 4A5A
        FDB    col_list_4DD6            ; 4A5C
        FDB    col_list_4DD6            ; 4A5E
        FDB    col_list_4DD6            ; 4A60
        FDB    col_list_4DD6            ; 4A62
        FDB    col_list_4DD6            ; 4A64
        FDB    col_list_4DD6            ; 4A66
        FDB    col_list_4DD6            ; 4A68
        FDB    col_list_4DD6            ; 4A6A
        FDB    col_list_4DD6            ; 4A6C
        FDB    col_list_4DCE            ; 4A6E
        FDB    col_list_4DCE            ; 4A70
        FDB    col_list_4DC8            ; 4A72
        FDB    col_list_4DC8            ; 4A74
        FDB    col_list_4DC8            ; 4A76
        FDB    col_list_4DC8            ; 4A78
        FDB    col_list_4DC8            ; 4A7A
        FDB    col_list_4DC8            ; 4A7C
        FDB    col_list_4DC8            ; 4A7E

* X 0100-017F, Y+height 0300-03FF
col_grid_4A80
        FDB    col_list_4DF2            ; 4A80
        FDB    col_list_4DF2            ; 4A82
        FDB    col_list_4DF2            ; 4A84
        FDB    col_list_4DF2            ; 4A86
        FDB    col_list_4DF2            ; 4A88
        FDB    col_list_4DF2            ; 4A8A
        FDB    col_list_4DF2            ; 4A8C
        FDB    col_list_4DF2            ; 4A8E
        FDB    col_list_4DF2            ; 4A90
        FDB    col_list_4DF2            ; 4A92
        FDB    col_list_4DF2            ; 4A94
        FDB    col_list_4DF2            ; 4A96
        FDB    col_list_4DF2            ; 4A98
        FDB    col_list_4DF2            ; 4A9A
        FDB    col_list_4DF2            ; 4A9C
        FDB    col_list_4DF2            ; 4A9E
        FDB    col_list_4DF2            ; 4AA0
        FDB    col_list_4DF2            ; 4AA2
        FDB    col_list_4DF2            ; 4AA4
        FDB    col_list_4DF2            ; 4AA6
        FDB    col_list_4DF2            ; 4AA8
        FDB    col_list_4DF2            ; 4AAA
        FDB    col_list_4DF2            ; 4AAC
        FDB    col_list_4DF2            ; 4AAE
        FDB    col_list_4DF2            ; 4AB0
        FDB    col_list_4DF2            ; 4AB2
        FDB    col_list_4DF2            ; 4AB4
        FDB    col_list_4DF2            ; 4AB6
        FDB    col_list_4DF2            ; 4AB8
        FDB    col_list_4DF2            ; 4ABA
        FDB    col_list_4DF2            ; 4ABC
        FDB    col_list_4DF2            ; 4ABE

* X 0180-01FF, Y+height 0300-03FF
col_grid_4AC0
        FDB    col_list_4DF2            ; 4AC0
        FDB    col_list_4DF2            ; 4AC2
        FDB    col_list_4DF2            ; 4AC4
        FDB    col_list_4DF2            ; 4AC6
        FDB    col_list_4DF2            ; 4AC8
        FDB    col_list_4DF2            ; 4ACA
        FDB    col_list_4DF2            ; 4ACC
        FDB    col_list_4DF2            ; 4ACE
        FDB    col_list_4DF2            ; 4AD0
        FDB    col_list_4DF2            ; 4AD2
        FDB    col_list_4DF2            ; 4AD4
        FDB    col_list_4DF2            ; 4AD6
        FDB    col_list_4DF2            ; 4AD8
        FDB    col_list_4DF2            ; 4ADA
        FDB    col_list_4DF2            ; 4ADC
        FDB    col_list_4DF2            ; 4ADE
        FDB    col_list_4DF2            ; 4AE0
        FDB    col_list_4DF2            ; 4AE2
        FDB    col_list_4DF2            ; 4AE4
        FDB    col_list_4DF2            ; 4AE6
        FDB    col_list_4DF2            ; 4AE8
        FDB    col_list_4DF2            ; 4AEA
        FDB    col_list_4DF2            ; 4AEC
        FDB    col_list_4DF2            ; 4AEE
        FDB    col_list_4DF2            ; 4AF0
        FDB    col_list_4DF2            ; 4AF2
        FDB    col_list_4DF2            ; 4AF4
        FDB    col_list_4DF2            ; 4AF6
        FDB    col_list_4DF2            ; 4AF8
        FDB    col_list_4DF2            ; 4AFA
        FDB    col_list_4DF2            ; 4AFC
        FDB    col_list_4DF2            ; 4AFE

* X 0200-027F, Y+height 0200-02FF
col_grid_4B00
        FDB    col_list_4E22            ; 4B00
        FDB    col_list_4E1C            ; 4B02
        FDB    col_list_4E1C            ; 4B04
        FDB    col_list_4E18            ; 4B06
        FDB    col_list_4E18            ; 4B08
        FDB    col_list_4E18            ; 4B0A
        FDB    col_list_4E18            ; 4B0C
        FDB    col_list_4E10            ; 4B0E
        FDB    col_list_4E10            ; 4B10
        FDB    col_list_4E0A            ; 4B12
        FDB    col_list_4E0A            ; 4B14
        FDB    col_list_4E0A            ; 4B16
        FDB    col_list_4E0A            ; 4B18
        FDB    col_list_4E0A            ; 4B1A
        FDB    col_list_4E0A            ; 4B1C
        FDB    col_list_4E0A            ; 4B1E
        FDB    col_list_4E0A            ; 4B20
        FDB    col_list_4E0A            ; 4B22
        FDB    col_list_4E0A            ; 4B24
        FDB    col_list_4E02            ; 4B26
        FDB    col_list_4E02            ; 4B28
        FDB    col_list_4E02            ; 4B2A
        FDB    col_list_4E02            ; 4B2C
        FDB    col_list_4DFA            ; 4B2E
        FDB    col_list_4DFA            ; 4B30
        FDB    col_list_4DF6            ; 4B32
        FDB    col_list_4DF6            ; 4B34
        FDB    col_list_4DF6            ; 4B36
        FDB    col_list_4DF6            ; 4B38
        FDB    col_list_4DF6            ; 4B3A
        FDB    col_list_4DF6            ; 4B3C
        FDB    col_list_4DF6            ; 4B3E

* X 0280-02FF, Y+height 0200-02FF
col_grid_4B40
        FDB    col_list_4E44            ; 4B40
        FDB    col_list_4E3E            ; 4B42
        FDB    col_list_4E3E            ; 4B44
        FDB    col_list_4E3A            ; 4B46
        FDB    col_list_4E3A            ; 4B48
        FDB    col_list_4E3A            ; 4B4A
        FDB    col_list_4E3A            ; 4B4C
        FDB    col_list_4E34            ; 4B4E
        FDB    col_list_4E34            ; 4B50
        FDB    col_list_4E30            ; 4B52
        FDB    col_list_4E30            ; 4B54
        FDB    col_list_4E30            ; 4B56
        FDB    col_list_4E30            ; 4B58
        FDB    col_list_4E30            ; 4B5A
        FDB    col_list_4E30            ; 4B5C
        FDB    col_list_4E30            ; 4B5E
        FDB    col_list_4E30            ; 4B60
        FDB    col_list_4E30            ; 4B62
        FDB    col_list_4E30            ; 4B64
        FDB    col_list_4E30            ; 4B66
        FDB    col_list_4E30            ; 4B68
        FDB    col_list_4E30            ; 4B6A
        FDB    col_list_4E30            ; 4B6C
        FDB    col_list_4E2A            ; 4B6E
        FDB    col_list_4E2A            ; 4B70
        FDB    col_list_4E26            ; 4B72
        FDB    col_list_4E26            ; 4B74
        FDB    col_list_4E26            ; 4B76
        FDB    col_list_4E26            ; 4B78
        FDB    col_list_4E26            ; 4B7A
        FDB    col_list_4E26            ; 4B7C
        FDB    col_list_4E26            ; 4B7E

* X 0200-027F, Y+height 0300-03FF
col_grid_4B80
        FDB    col_list_4E48            ; 4B80
        FDB    col_list_4E48            ; 4B82
        FDB    col_list_4E48            ; 4B84
        FDB    col_list_4E48            ; 4B86
        FDB    col_list_4E48            ; 4B88
        FDB    col_list_4E48            ; 4B8A
        FDB    col_list_4E48            ; 4B8C
        FDB    col_list_4E48            ; 4B8E
        FDB    col_list_4E48            ; 4B90
        FDB    col_list_4E48            ; 4B92
        FDB    col_list_4E48            ; 4B94
        FDB    col_list_4E48            ; 4B96
        FDB    col_list_4E48            ; 4B98
        FDB    col_list_4E48            ; 4B9A
        FDB    col_list_4E48            ; 4B9C
        FDB    col_list_4E48            ; 4B9E
        FDB    col_list_4E48            ; 4BA0
        FDB    col_list_4E48            ; 4BA2
        FDB    col_list_4E48            ; 4BA4
        FDB    col_list_4E48            ; 4BA6
        FDB    col_list_4E48            ; 4BA8
        FDB    col_list_4E48            ; 4BAA
        FDB    col_list_4E48            ; 4BAC
        FDB    col_list_4E48            ; 4BAE
        FDB    col_list_4E48            ; 4BB0
        FDB    col_list_4E48            ; 4BB2
        FDB    col_list_4E48            ; 4BB4
        FDB    col_list_4E48            ; 4BB6
        FDB    col_list_4E48            ; 4BB8
        FDB    col_list_4E48            ; 4BBA
        FDB    col_list_4E48            ; 4BBC
        FDB    col_list_4E48            ; 4BBE

* X 0280-02FF, Y+height 0300-03FF
col_grid_4BC0
        FDB    col_list_4E48            ; 4BC0
        FDB    col_list_4E48            ; 4BC2
        FDB    col_list_4E48            ; 4BC4
        FDB    col_list_4E48            ; 4BC6
        FDB    col_list_4E48            ; 4BC8
        FDB    col_list_4E48            ; 4BCA
        FDB    col_list_4E48            ; 4BCC
        FDB    col_list_4E48            ; 4BCE
        FDB    col_list_4E48            ; 4BD0
        FDB    col_list_4E48            ; 4BD2
        FDB    col_list_4E48            ; 4BD4
        FDB    col_list_4E48            ; 4BD6
        FDB    col_list_4E48            ; 4BD8
        FDB    col_list_4E48            ; 4BDA
        FDB    col_list_4E48            ; 4BDC
        FDB    col_list_4E48            ; 4BDE
        FDB    col_list_4E48            ; 4BE0
        FDB    col_list_4E48            ; 4BE2
        FDB    col_list_4E48            ; 4BE4
        FDB    col_list_4E48            ; 4BE6
        FDB    col_list_4E48            ; 4BE8
        FDB    col_list_4E48            ; 4BEA
        FDB    col_list_4E48            ; 4BEC
        FDB    col_list_4E48            ; 4BEE
        FDB    col_list_4E48            ; 4BF0
        FDB    col_list_4E48            ; 4BF2
        FDB    col_list_4E48            ; 4BF4
        FDB    col_list_4E48            ; 4BF6
        FDB    col_list_4E48            ; 4BF8
        FDB    col_list_4E48            ; 4BFA
        FDB    col_list_4E48            ; 4BFC
        FDB    col_list_4E48            ; 4BFE

* X 0300-037F, Y+height 0200-02FF
col_grid_4C00
        FDB    col_list_4E98            ; 4C00
        FDB    col_list_4E92            ; 4C02
        FDB    col_list_4E92            ; 4C04
        FDB    col_list_4E8E            ; 4C06
        FDB    col_list_4E8E            ; 4C08
        FDB    col_list_4E8E            ; 4C0A
        FDB    col_list_4E8E            ; 4C0C
        FDB    col_list_4E86            ; 4C0E
        FDB    col_list_4E7C            ; 4C10
        FDB    col_list_4E70            ; 4C12
        FDB    col_list_4E70            ; 4C14
        FDB    col_list_4E66            ; 4C16
        FDB    col_list_4E66            ; 4C18
        FDB    col_list_4E66            ; 4C1A
        FDB    col_list_4E66            ; 4C1C
        FDB    col_list_4E66            ; 4C1E
        FDB    col_list_4E66            ; 4C20
        FDB    col_list_4E66            ; 4C22
        FDB    col_list_4E66            ; 4C24
        FDB    col_list_4E5A            ; 4C26
        FDB    col_list_4E5A            ; 4C28
        FDB    col_list_4E5A            ; 4C2A
        FDB    col_list_4E5A            ; 4C2C
        FDB    col_list_4E50            ; 4C2E
        FDB    col_list_4E50            ; 4C30
        FDB    col_list_4E4C            ; 4C32
        FDB    col_list_4E4C            ; 4C34
        FDB    col_list_4E4C            ; 4C36
        FDB    col_list_4E4C            ; 4C38
        FDB    col_list_4E4C            ; 4C3A
        FDB    col_list_4E4C            ; 4C3C
        FDB    col_list_4E4C            ; 4C3E

* X 0380-03FF, Y+height 0200-02FF
col_grid_4C40
        FDB    col_list_4EBA            ; 4C40
        FDB    col_list_4EB4            ; 4C42
        FDB    col_list_4EB4            ; 4C44
        FDB    col_list_4EB0            ; 4C46
        FDB    col_list_4EB0            ; 4C48
        FDB    col_list_4EB0            ; 4C4A
        FDB    col_list_4EB0            ; 4C4C
        FDB    col_list_4EB0            ; 4C4E
        FDB    col_list_4EB0            ; 4C50
        FDB    col_list_4EAA            ; 4C52
        FDB    col_list_4EAA            ; 4C54
        FDB    col_list_4EAA            ; 4C56
        FDB    col_list_4EAA            ; 4C58
        FDB    col_list_4EA2            ; 4C5A
        FDB    col_list_4EA2            ; 4C5C
        FDB    col_list_4E9C            ; 4C5E
        FDB    col_list_4E9C            ; 4C60
        FDB    col_list_4E9C            ; 4C62
        FDB    col_list_4E9C            ; 4C64
        FDB    col_list_4E9C            ; 4C66
        FDB    col_list_4E9C            ; 4C68
        FDB    col_list_4E9C            ; 4C6A
        FDB    col_list_4E9C            ; 4C6C
        FDB    col_list_4E9C            ; 4C6E
        FDB    col_list_4E9C            ; 4C70
        FDB    col_list_4E9C            ; 4C72
        FDB    col_list_4E9C            ; 4C74
        FDB    col_list_4E9C            ; 4C76
        FDB    col_list_4E9C            ; 4C78
        FDB    col_list_4E9C            ; 4C7A
        FDB    col_list_4E9C            ; 4C7C
        FDB    col_list_4E9C            ; 4C7E

* X 0300-037F, Y+height 0300-03FF
col_grid_4C80
        FDB    col_list_4EBE            ; 4C80
        FDB    col_list_4EBE            ; 4C82
        FDB    col_list_4EBE            ; 4C84
        FDB    col_list_4EBE            ; 4C86
        FDB    col_list_4EBE            ; 4C88
        FDB    col_list_4EBE            ; 4C8A
        FDB    col_list_4EBE            ; 4C8C
        FDB    col_list_4EBE            ; 4C8E
        FDB    col_list_4EBE            ; 4C90
        FDB    col_list_4EBE            ; 4C92
        FDB    col_list_4EBE            ; 4C94
        FDB    col_list_4EBE            ; 4C96
        FDB    col_list_4EBE            ; 4C98
        FDB    col_list_4EBE            ; 4C9A
        FDB    col_list_4EBE            ; 4C9C
        FDB    col_list_4EBE            ; 4C9E
        FDB    col_list_4EBE            ; 4CA0
        FDB    col_list_4EBE            ; 4CA2
        FDB    col_list_4EBE            ; 4CA4
        FDB    col_list_4EBE            ; 4CA6
        FDB    col_list_4EBE            ; 4CA8
        FDB    col_list_4EBE            ; 4CAA
        FDB    col_list_4EBE            ; 4CAC
        FDB    col_list_4EBE            ; 4CAE
        FDB    col_list_4EBE            ; 4CB0
        FDB    col_list_4EBE            ; 4CB2
        FDB    col_list_4EBE            ; 4CB4
        FDB    col_list_4EBE            ; 4CB6
        FDB    col_list_4EBE            ; 4CB8
        FDB    col_list_4EBE            ; 4CBA
        FDB    col_list_4EBE            ; 4CBC
        FDB    col_list_4EBE            ; 4CBE

* X 0380-03FF, Y+height 0300-03FF
col_grid_4CC0
        FDB    col_list_4EBE            ; 4CC0
        FDB    col_list_4EBE            ; 4CC2
        FDB    col_list_4EBE            ; 4CC4
        FDB    col_list_4EBE            ; 4CC6
        FDB    col_list_4EBE            ; 4CC8
        FDB    col_list_4EBE            ; 4CCA
        FDB    col_list_4EBE            ; 4CCC
        FDB    col_list_4EBE            ; 4CCE
        FDB    col_list_4EBE            ; 4CD0
        FDB    col_list_4EBE            ; 4CD2
        FDB    col_list_4EBE            ; 4CD4
        FDB    col_list_4EBE            ; 4CD6
        FDB    col_list_4EBE            ; 4CD8
        FDB    col_list_4EBE            ; 4CDA
        FDB    col_list_4EBE            ; 4CDC
        FDB    col_list_4EBE            ; 4CDE
        FDB    col_list_4EBE            ; 4CE0
        FDB    col_list_4EBE            ; 4CE2
        FDB    col_list_4EBE            ; 4CE4
        FDB    col_list_4EBE            ; 4CE6
        FDB    col_list_4EBE            ; 4CE8
        FDB    col_list_4EBE            ; 4CEA
        FDB    col_list_4EBE            ; 4CEC
        FDB    col_list_4EBE            ; 4CEE
        FDB    col_list_4EBE            ; 4CF0
        FDB    col_list_4EBE            ; 4CF2
        FDB    col_list_4EBE            ; 4CF4
        FDB    col_list_4EBE            ; 4CF6
        FDB    col_list_4EBE            ; 4CF8
        FDB    col_list_4EBE            ; 4CFA
        FDB    col_list_4EBE            ; 4CFC
        FDB    col_list_4EBE            ; 4CFE

* X 0400-047F, Y+height 0200-02FF
col_grid_4D00
        FDB    col_list_4ED6            ; 4D00
        FDB    col_list_4ED0            ; 4D02
        FDB    col_list_4ED0            ; 4D04
        FDB    col_list_4ECC            ; 4D06
        FDB    col_list_4ECC            ; 4D08
        FDB    col_list_4ECC            ; 4D0A
        FDB    col_list_4ECC            ; 4D0C
        FDB    col_list_4ECC            ; 4D0E
        FDB    col_list_4ECC            ; 4D10
        FDB    col_list_4ECC            ; 4D12
        FDB    col_list_4ECC            ; 4D14
        FDB    col_list_4ECC            ; 4D16
        FDB    col_list_4ECC            ; 4D18
        FDB    col_list_4EC6            ; 4D1A
        FDB    col_list_4EC6            ; 4D1C
        FDB    col_list_4EC2            ; 4D1E
        FDB    col_list_4EC2            ; 4D20
        FDB    col_list_4EC2            ; 4D22
        FDB    col_list_4EC2            ; 4D24
        FDB    col_list_4EC2            ; 4D26
        FDB    col_list_4EC2            ; 4D28
        FDB    col_list_4EC2            ; 4D2A
        FDB    col_list_4EC2            ; 4D2C
        FDB    col_list_4EC2            ; 4D2E
        FDB    col_list_4EC2            ; 4D30
        FDB    col_list_4EC2            ; 4D32
        FDB    col_list_4EC2            ; 4D34
        FDB    col_list_4EC2            ; 4D36
        FDB    col_list_4EC2            ; 4D38
        FDB    col_list_4EC2            ; 4D3A
        FDB    col_list_4EC2            ; 4D3C
        FDB    col_list_4EC2            ; 4D3E

* X 0480-04FF, Y+height 0200-02FF
col_grid_4D40
        FDB    col_list_4EF8            ; 4D40
        FDB    col_list_4EF2            ; 4D42
        FDB    col_list_4EF2            ; 4D44
        FDB    col_list_4EEE            ; 4D46
        FDB    col_list_4EEE            ; 4D48
        FDB    col_list_4EEE            ; 4D4A
        FDB    col_list_4EEE            ; 4D4C
        FDB    col_list_4EEE            ; 4D4E
        FDB    col_list_4EEE            ; 4D50
        FDB    col_list_4EE8            ; 4D52
        FDB    col_list_4EE8            ; 4D54
        FDB    col_list_4EE8            ; 4D56
        FDB    col_list_4EE8            ; 4D58
        FDB    col_list_4EE0            ; 4D5A
        FDB    col_list_4EE0            ; 4D5C
        FDB    col_list_4EDA            ; 4D5E
        FDB    col_list_4EDA            ; 4D60
        FDB    col_list_4EDA            ; 4D62
        FDB    col_list_4EDA            ; 4D64
        FDB    col_list_4EDA            ; 4D66
        FDB    col_list_4EDA            ; 4D68
        FDB    col_list_4EDA            ; 4D6A
        FDB    col_list_4EDA            ; 4D6C
        FDB    col_list_4EDA            ; 4D6E
        FDB    col_list_4EDA            ; 4D70
        FDB    col_list_4EDA            ; 4D72
        FDB    col_list_4EDA            ; 4D74
        FDB    col_list_4EDA            ; 4D76
        FDB    col_list_4EDA            ; 4D78
        FDB    col_list_4EDA            ; 4D7A
        FDB    col_list_4EDA            ; 4D7C
        FDB    col_list_4EDA            ; 4D7E
col_list_4D80
        FDB    col_box_4F12             ; 4D80
        FDB    $FFFF                    ; 4D82
col_list_4D84
        FDB    col_box_4F07             ; 4D84
        FDB    col_box_4F12             ; 4D86
        FDB    $FFFF                    ; 4D88
col_list_4D8A
        FDB    col_box_4F07             ; 4D8A
        FDB    $FFFF                    ; 4D8C
col_list_4D8E
        FDB    col_box_4EFC             ; 4D8E
        FDB    col_box_4F07             ; 4D90
        FDB    $FFFF                    ; 4D92
col_list_4D94
        FDB    col_box_4EFC             ; 4D94
        FDB    $FFFF                    ; 4D96
col_list_4D98
        FDB    col_box_4F12             ; 4D98
        FDB    $FFFF                    ; 4D9A
col_list_4D9C
        FDB    col_box_4F07             ; 4D9C
        FDB    col_box_4F12             ; 4D9E
        FDB    $FFFF                    ; 4DA0
col_list_4DA2
        FDB    col_box_4F07             ; 4DA2
        FDB    $FFFF                    ; 4DA4
col_list_4DA6
        FDB    col_box_4EFC             ; 4DA6
        FDB    col_box_4F07             ; 4DA8
        FDB    $FFFF                    ; 4DAA
col_list_4DAC
        FDB    col_box_4EFC             ; 4DAC
        FDB    $FFFF                    ; 4DAE
col_list_4DB0
        FDB    col_box_4F33             ; 4DB0
        FDB    $FFFF                    ; 4DB2
col_list_4DB4
        FDB    col_box_4F28             ; 4DB4
        FDB    col_box_4F33             ; 4DB6
        FDB    $FFFF                    ; 4DB8
col_list_4DBA
        FDB    col_box_4F28             ; 4DBA
        FDB    $FFFF                    ; 4DBC
col_list_4DBE
        FDB    col_box_4F1D             ; 4DBE
        FDB    col_box_4F28             ; 4DC0
        FDB    $FFFF                    ; 4DC2
col_list_4DC4
        FDB    col_box_4F1D             ; 4DC4
        FDB    $FFFF                    ; 4DC6
col_list_4DC8
        FDB    col_box_4F33             ; 4DC8
        FDB    col_box_4F49             ; 4DCA
        FDB    $FFFF                    ; 4DCC
col_list_4DCE
        FDB    col_box_4F33             ; 4DCE
        FDB    col_box_4F3E             ; 4DD0
        FDB    col_box_4F49             ; 4DD2
        FDB    $FFFF                    ; 4DD4
col_list_4DD6
        FDB    col_box_4F33             ; 4DD6
        FDB    col_box_4F3E             ; 4DD8
        FDB    $FFFF                    ; 4DDA
col_list_4DDC
        FDB    col_box_4F28             ; 4DDC
        FDB    col_box_4F33             ; 4DDE
        FDB    col_box_4F3E             ; 4DE0
        FDB    $FFFF                    ; 4DE2
col_list_4DE4
        FDB    col_box_4F28             ; 4DE4
        FDB    $FFFF                    ; 4DE6
col_list_4DE8
        FDB    col_box_4F1D             ; 4DE8
        FDB    col_box_4F28             ; 4DEA
        FDB    $FFFF                    ; 4DEC
col_list_4DEE
        FDB    col_box_4F1D             ; 4DEE
        FDB    $FFFF                    ; 4DF0
col_list_4DF2
        FDB    col_box_4F54             ; 4DF2
        FDB    $FFFF                    ; 4DF4
col_list_4DF6
        FDB    col_box_4F8B             ; 4DF6
        FDB    $FFFF                    ; 4DF8
col_list_4DFA
        FDB    col_box_4F75             ; 4DFA
        FDB    col_box_4F80             ; 4DFC
        FDB    col_box_4F8B             ; 4DFE
        FDB    $FFFF                    ; 4E00
col_list_4E02
        FDB    col_box_4F96             ; 4E02
        FDB    col_box_4F75             ; 4E04
        FDB    col_box_4F80             ; 4E06
        FDB    $FFFF                    ; 4E08
col_list_4E0A
        FDB    col_box_4F75             ; 4E0A
        FDB    col_box_4F80             ; 4E0C
        FDB    $FFFF                    ; 4E0E
col_list_4E10
        FDB    col_box_4F6A             ; 4E10
        FDB    col_box_4F75             ; 4E12
        FDB    col_box_4F80             ; 4E14
        FDB    $FFFF                    ; 4E16
col_list_4E18
        FDB    col_box_4F6A             ; 4E18
        FDB    $FFFF                    ; 4E1A
col_list_4E1C
        FDB    col_box_4F5F             ; 4E1C
        FDB    col_box_4F6A             ; 4E1E
        FDB    $FFFF                    ; 4E20
col_list_4E22
        FDB    col_box_4F5F             ; 4E22
        FDB    $FFFF                    ; 4E24
col_list_4E26
        FDB    col_box_4F8B             ; 4E26
        FDB    $FFFF                    ; 4E28
col_list_4E2A
        FDB    col_box_4F80             ; 4E2A
        FDB    col_box_4F8B             ; 4E2C
        FDB    $FFFF                    ; 4E2E
col_list_4E30
        FDB    col_box_4F80             ; 4E30
        FDB    $FFFF                    ; 4E32
col_list_4E34
        FDB    col_box_4F6A             ; 4E34
        FDB    col_box_4F80             ; 4E36
        FDB    $FFFF                    ; 4E38
col_list_4E3A
        FDB    col_box_4F6A             ; 4E3A
        FDB    $FFFF                    ; 4E3C
col_list_4E3E
        FDB    col_box_4F5F             ; 4E3E
        FDB    col_box_4F6A             ; 4E40
        FDB    $FFFF                    ; 4E42
col_list_4E44
        FDB    col_box_4F5F             ; 4E44
        FDB    $FFFF                    ; 4E46
col_list_4E48
        FDB    col_box_4FA1             ; 4E48
        FDB    $FFFF                    ; 4E4A
col_list_4E4C
        FDB    col_box_4FE3             ; 4E4C
        FDB    $FFFF                    ; 4E4E
col_list_4E50
        FDB    col_box_4FE3             ; 4E50
        FDB    col_box_4FD8             ; 4E52
        FDB    col_box_4FCD             ; 4E54
        FDB    col_box_4FC2             ; 4E56
        FDB    $FFFF                    ; 4E58
col_list_4E5A
        FDB    col_box_4FF9             ; 4E5A
        FDB    col_box_4FE3             ; 4E5C
        FDB    col_box_4FD8             ; 4E5E
        FDB    col_box_4FCD             ; 4E60
        FDB    col_box_4FC2             ; 4E62
        FDB    $FFFF                    ; 4E64
col_list_4E66
        FDB    col_box_4FE3             ; 4E66
        FDB    col_box_4FD8             ; 4E68
        FDB    col_box_4FCD             ; 4E6A
        FDB    col_box_4FC2             ; 4E6C
        FDB    $FFFF                    ; 4E6E
col_list_4E70
        FDB    col_box_4FE3             ; 4E70
        FDB    col_box_4FD8             ; 4E72
        FDB    col_box_4FCD             ; 4E74
        FDB    col_box_4FC2             ; 4E76
        FDB    col_box_4FB7             ; 4E78
        FDB    $FFFF                    ; 4E7A
col_list_4E7C
        FDB    col_box_4FD8             ; 4E7C
        FDB    col_box_4FCD             ; 4E7E
        FDB    col_box_4FC2             ; 4E80
        FDB    col_box_4FB7             ; 4E82
        FDB    $FFFF                    ; 4E84
col_list_4E86
        FDB    col_box_4FCD             ; 4E86
        FDB    col_box_4FC2             ; 4E88
        FDB    col_box_4FB7             ; 4E8A
        FDB    $FFFF                    ; 4E8C
col_list_4E8E
        FDB    col_box_4FB7             ; 4E8E
        FDB    $FFFF                    ; 4E90
col_list_4E92
        FDB    col_box_4FAC             ; 4E92
        FDB    col_box_4FB7             ; 4E94
        FDB    $FFFF                    ; 4E96
col_list_4E98
        FDB    col_box_4FAC             ; 4E98
        FDB    $FFFF                    ; 4E9A
col_list_4E9C
        FDB    col_box_4FE3             ; 4E9C
        FDB    col_box_4FEE             ; 4E9E
        FDB    $FFFF                    ; 4EA0
col_list_4EA2
        FDB    col_box_4FB7             ; 4EA2
        FDB    col_box_4FE3             ; 4EA4
        FDB    col_box_4FEE             ; 4EA6
        FDB    $FFFF                    ; 4EA8
col_list_4EAA
        FDB    col_box_4FB7             ; 4EAA
        FDB    col_box_4FE3             ; 4EAC
        FDB    $FFFF                    ; 4EAE
col_list_4EB0
        FDB    col_box_4FB7             ; 4EB0
        FDB    $FFFF                    ; 4EB2
col_list_4EB4
        FDB    col_box_4FAC             ; 4EB4
        FDB    col_box_4FB7             ; 4EB6
        FDB    $FFFF                    ; 4EB8
col_list_4EBA
        FDB    col_box_4FAC             ; 4EBA
        FDB    $FFFF                    ; 4EBC
col_list_4EBE
        FDB    col_box_5004             ; 4EBE
        FDB    $FFFF                    ; 4EC0
col_list_4EC2
        FDB    col_box_5025             ; 4EC2
        FDB    $FFFF                    ; 4EC4
col_list_4EC6
        FDB    col_box_5025             ; 4EC6
        FDB    col_box_501A             ; 4EC8
        FDB    $FFFF                    ; 4ECA
col_list_4ECC
        FDB    col_box_501A             ; 4ECC
        FDB    $FFFF                    ; 4ECE
col_list_4ED0
        FDB    col_box_501A             ; 4ED0
        FDB    col_box_500F             ; 4ED2
        FDB    $FFFF                    ; 4ED4
col_list_4ED6
        FDB    col_box_500F             ; 4ED6
        FDB    $FFFF                    ; 4ED8
col_list_4EDA
        FDB    col_box_5025             ; 4EDA
        FDB    col_box_5030             ; 4EDC
        FDB    $FFFF                    ; 4EDE
col_list_4EE0
        FDB    col_box_5030             ; 4EE0
        FDB    col_box_5025             ; 4EE2
        FDB    col_box_501A             ; 4EE4
        FDB    $FFFF                    ; 4EE6
col_list_4EE8
        FDB    col_box_501A             ; 4EE8
        FDB    col_box_5030             ; 4EEA
        FDB    $FFFF                    ; 4EEC
col_list_4EEE
        FDB    col_box_501A             ; 4EEE
        FDB    $FFFF                    ; 4EF0
col_list_4EF2
        FDB    col_box_501A             ; 4EF2
        FDB    col_box_500F             ; 4EF4
        FDB    $FFFF                    ; 4EF6
col_list_4EF8
        FDB    col_box_500F             ; 4EF8
        FDB    $FFFF                    ; 4EFA
col_box_4EFC
        FDB    $0000,$0100,$01F0        ; 4EFC  X 0000 Y 0100 height 00F0
        FCB    $00,$10,$FF,$80,$10      ; 4F02  256 x 16 x 255, upright, type 0
col_box_4F07
        FDB    $0000,$0100,$01F0        ; 4F07  X 0000 Y 0100 height 00F0
        FCB    $00,$50,$10,$80,$01      ; 4F0D  256 x 80 x 16, upright, type 0
col_box_4F12
        FDB    $0000,$0140,$0230        ; 4F12  X 0000 Y 0140 height 00F0
        FCB    $00,$10,$D0,$80,$04      ; 4F18  256 x 16 x 208, upright, type 0
col_box_4F1D
        FDB    $0100,$0100,$01F0        ; 4F1D  X 0100 Y 0100 height 00F0
        FCB    $00,$10,$FF,$80,$10      ; 4F23  256 x 16 x 255, upright, type 0
col_box_4F28
        FDB    $0100,$0100,$01F0        ; 4F28  X 0100 Y 0100 height 00F0
        FCB    $00,$50,$10,$80,$01      ; 4F2E  256 x 80 x 16, upright, type 0
col_box_4F33
        FDB    $00F0,$0140,$0230        ; 4F33  X 00F0 Y 0140 height 00F0
        FCB    $F0,$20,$D0,$00,$0C      ; 4F39  240 x 32 x 208, slant X-Y, type 0
col_box_4F3E
        FDB    $01D0,$0140,$0230        ; 4F3E  X 01D0 Y 0140 height 00F0
        FCB    $30,$20,$80,$00,$05      ; 4F44  48 x 32 x 128, slant X-Y, type 0
col_box_4F49
        FDB    $01E0,$0150,$02B0        ; 4F49  X 01E0 Y 0150 height 0160
        FCB    $20,$10,$50,$80,$04      ; 4F4F  32 x 16 x 80, upright, type 0
col_box_4F54
        FDB    $0100,$0150,$0300        ; 4F54  X 0100 Y 0150 height 01B0
        FCB    $00,$10,$FF,$80,$04      ; 4F5A  256 x 16 x 255, upright, type 0
col_box_4F5F
        FDB    $0200,$0100,$01F0        ; 4F5F  X 0200 Y 0100 height 00F0
        FCB    $00,$10,$FF,$80,$10      ; 4F65  256 x 16 x 255, upright, type 0
col_box_4F6A
        FDB    $0200,$0100,$01F0        ; 4F6A  X 0200 Y 0100 height 00F0
        FCB    $00,$50,$10,$80,$01      ; 4F70  256 x 80 x 16, upright, type 0
col_box_4F75
        FDB    $0200,$0140,$0230        ; 4F75  X 0200 Y 0140 height 00F0
        FCB    $14,$20,$80,$81,$05      ; 4F7B  20 x 32 x 128, upright, type 1
col_box_4F80
        FDB    $0214,$0140,$0230        ; 4F80  X 0214 Y 0140 height 00F0
        FCB    $EC,$20,$80,$80,$05      ; 4F86  236 x 32 x 128, upright, type 0
col_box_4F8B
        FDB    $0200,$0150,$02B0        ; 4F8B  X 0200 Y 0150 height 0160
        FCB    $00,$10,$50,$80,$04      ; 4F91  256 x 16 x 80, upright, type 0
col_box_4F96
        FDB    $0200,$0130,$029F        ; 4F96  X 0200 Y 0130 height 016F
        FCB    $14,$10,$01,$8F,$10      ; 4F9C  20 x 16 x 1, upright, type F
col_box_4FA1
        FDB    $0200,$0150,$0300        ; 4FA1  X 0200 Y 0150 height 01B0
        FCB    $00,$10,$FF,$80,$04      ; 4FA7  256 x 16 x 255, upright, type 0
col_box_4FAC
        FDB    $0300,$0100,$01F0        ; 4FAC  X 0300 Y 0100 height 00F0
        FCB    $00,$10,$FF,$80,$10      ; 4FB2  256 x 16 x 255, upright, type 0
col_box_4FB7
        FDB    $0300,$0100,$01F0        ; 4FB7  X 0300 Y 0100 height 00F0
        FCB    $00,$90,$10,$80,$01      ; 4FBD  256 x 144 x 16, upright, type 0
col_box_4FC2
        FDB    $02F0,$0140,$0230        ; 4FC2  X 02F0 Y 0140 height 00F0
        FCB    $24,$20,$80,$01,$05      ; 4FC8  36 x 32 x 128, slant X-Y, type 1
col_box_4FCD
        FDB    $0314,$0140,$0230        ; 4FCD  X 0314 Y 0140 height 00F0
        FCB    $2C,$08,$80,$00,$0D      ; 4FD3  44 x 8 x 128, slant X-Y, type 0
col_box_4FD8
        FDB    $031C,$0148,$0238        ; 4FD8  X 031C Y 0148 height 00F0
        FCB    $3C,$18,$80,$00,$0D      ; 4FDE  60 x 24 x 128, slant X-Y, type 0
col_box_4FE3
        FDB    $02F0,$0150,$0240        ; 4FE3  X 02F0 Y 0150 height 00F0
        FCB    $D0,$40,$C0,$00,$0C      ; 4FE9  208 x 64 x 192, slant X-Y, type 0
col_box_4FEE
        FDB    $03D0,$0170,$0260        ; 4FEE  X 03D0 Y 0170 height 00F0
        FCB    $30,$10,$FF,$80,$04      ; 4FF4  48 x 16 x 255, upright, type 0
col_box_4FF9
        FDB    $0300,$0130,$029F        ; 4FF9  X 0300 Y 0130 height 016F
        FCB    $14,$10,$01,$8F,$10      ; 4FFF  20 x 16 x 1, upright, type F
col_box_5004
        FDB    $0300,$0150,$0300        ; 5004  X 0300 Y 0150 height 01B0
        FCB    $00,$10,$FF,$80,$04      ; 500A  256 x 16 x 255, upright, type 0
col_box_500F
        FDB    $0400,$0100,$01F0        ; 500F  X 0400 Y 0100 height 00F0
        FCB    $00,$10,$FF,$80,$10      ; 5015  256 x 16 x 255, upright, type 0
col_box_501A
        FDB    $0400,$0100,$01F0        ; 501A  X 0400 Y 0100 height 00F0
        FCB    $00,$90,$10,$80,$01      ; 5020  256 x 144 x 16, upright, type 0
col_box_5025
        FDB    $0400,$0170,$0260        ; 5025  X 0400 Y 0170 height 00F0
        FCB    $F0,$10,$FF,$80,$04      ; 502B  240 x 16 x 255, upright, type 0
col_box_5030
        FDB    $0500,$0150,$0240        ; 5030  X 0500 Y 0150 height 00F0
        FCB    $10,$40,$FF,$40,$02      ; 5036  16 x 64 x 255, slant X+Y, type 0

* X 0500-057F, Y+height 0200-02FF
col_grid_503B
        FDB    col_list_5471            ; 503B
        FDB    col_list_546B            ; 503D
        FDB    col_list_546B            ; 503F
        FDB    col_list_5467            ; 5041
        FDB    col_list_5467            ; 5043
        FDB    col_list_5467            ; 5045
        FDB    col_list_5467            ; 5047
        FDB    col_list_5467            ; 5049
        FDB    col_list_5467            ; 504B
        FDB    col_list_545D            ; 504D
        FDB    col_list_545D            ; 504F
        FDB    col_list_5455            ; 5051
        FDB    col_list_5455            ; 5053
        FDB    col_list_5455            ; 5055
        FDB    col_list_5455            ; 5057
        FDB    col_list_5455            ; 5059
        FDB    col_list_5455            ; 505B
        FDB    col_list_5455            ; 505D
        FDB    col_list_5455            ; 505F
        FDB    col_list_5455            ; 5061
        FDB    col_list_5455            ; 5063
        FDB    col_list_544B            ; 5065
        FDB    col_list_544B            ; 5067
        FDB    col_list_544B            ; 5069
        FDB    col_list_544B            ; 506B
        FDB    col_list_5441            ; 506D
        FDB    col_list_5441            ; 506F
        FDB    col_list_543B            ; 5071
        FDB    col_list_543B            ; 5073
        FDB    col_list_543B            ; 5075
        FDB    col_list_543B            ; 5077
        FDB    col_list_543B            ; 5079

* X 0580-05FF, Y+height 0200-02FF
col_grid_507B
        FDB    col_list_54C1            ; 507B
        FDB    col_list_54B9            ; 507D
        FDB    col_list_54B9            ; 507F
        FDB    col_list_54B3            ; 5081
        FDB    col_list_54B3            ; 5083
        FDB    col_list_54AB            ; 5085
        FDB    col_list_54AB            ; 5087
        FDB    col_list_54A5            ; 5089
        FDB    col_list_54A5            ; 508B
        FDB    col_list_549D            ; 508D
        FDB    col_list_549D            ; 508F
        FDB    col_list_5497            ; 5091
        FDB    col_list_5497            ; 5093
        FDB    col_list_5497            ; 5095
        FDB    col_list_5497            ; 5097
        FDB    col_list_548F            ; 5099
        FDB    col_list_548F            ; 509B
        FDB    col_list_5489            ; 509D
        FDB    col_list_5489            ; 509F
        FDB    col_list_5489            ; 50A1
        FDB    col_list_5489            ; 50A3
        FDB    col_list_5481            ; 50A5
        FDB    col_list_5481            ; 50A7
        FDB    col_list_5481            ; 50A9
        FDB    col_list_5481            ; 50AB
        FDB    col_list_5479            ; 50AD
        FDB    col_list_5479            ; 50AF
        FDB    col_list_5475            ; 50B1
        FDB    col_list_5475            ; 50B3
        FDB    col_list_5475            ; 50B5
        FDB    col_list_5475            ; 50B7
        FDB    col_list_5475            ; 50B9

* X 0500-057F, Y+height 0300-03FF
col_grid_50BB
        FDB    col_list_54C5            ; 50BB
        FDB    col_list_54C5            ; 50BD
        FDB    col_list_54C5            ; 50BF
        FDB    col_list_54C5            ; 50C1
        FDB    col_list_54C5            ; 50C3
        FDB    col_list_54C5            ; 50C5
        FDB    col_list_54C5            ; 50C7
        FDB    col_list_54C5            ; 50C9
        FDB    col_list_54C5            ; 50CB
        FDB    col_list_54C5            ; 50CD
        FDB    col_list_54C5            ; 50CF
        FDB    col_list_54C5            ; 50D1
        FDB    col_list_54C5            ; 50D3
        FDB    col_list_54C5            ; 50D5
        FDB    col_list_54C5            ; 50D7
        FDB    col_list_54C5            ; 50D9
        FDB    col_list_54C5            ; 50DB
        FDB    col_list_54C5            ; 50DD
        FDB    col_list_54C5            ; 50DF
        FDB    col_list_54C5            ; 50E1
        FDB    col_list_54C5            ; 50E3
        FDB    col_list_54C5            ; 50E5
        FDB    col_list_54C5            ; 50E7
        FDB    col_list_54C5            ; 50E9
        FDB    col_list_54C5            ; 50EB
        FDB    col_list_54C5            ; 50ED
        FDB    col_list_54C5            ; 50EF
        FDB    col_list_54C5            ; 50F1
        FDB    col_list_54C5            ; 50F3
        FDB    col_list_54C5            ; 50F5
        FDB    col_list_54C5            ; 50F7
        FDB    col_list_54C5            ; 50F9

* X 0580-05FF, Y+height 0300-03FF
col_grid_50FB
        FDB    col_list_54C5            ; 50FB
        FDB    col_list_54C5            ; 50FD
        FDB    col_list_54C5            ; 50FF
        FDB    col_list_54C5            ; 5101
        FDB    col_list_54C5            ; 5103
        FDB    col_list_54C5            ; 5105
        FDB    col_list_54C5            ; 5107
        FDB    col_list_54C5            ; 5109
        FDB    col_list_54C5            ; 510B
        FDB    col_list_54C5            ; 510D
        FDB    col_list_54C5            ; 510F
        FDB    col_list_54C5            ; 5111
        FDB    col_list_54C5            ; 5113
        FDB    col_list_54C5            ; 5115
        FDB    col_list_54C5            ; 5117
        FDB    col_list_54C5            ; 5119
        FDB    col_list_54C5            ; 511B
        FDB    col_list_54C5            ; 511D
        FDB    col_list_54C5            ; 511F
        FDB    col_list_54C5            ; 5121
        FDB    col_list_54C5            ; 5123
        FDB    col_list_54C5            ; 5125
        FDB    col_list_54C5            ; 5127
        FDB    col_list_54C5            ; 5129
        FDB    col_list_54C5            ; 512B
        FDB    col_list_54C5            ; 512D
        FDB    col_list_54C5            ; 512F
        FDB    col_list_54C5            ; 5131
        FDB    col_list_54C5            ; 5133
        FDB    col_list_54C5            ; 5135
        FDB    col_list_54C5            ; 5137
        FDB    col_list_54C5            ; 5139

* X 0600-067F, Y+height 0200-02FF
col_grid_513B
        FDB    col_list_5523            ; 513B
        FDB    col_list_5523            ; 513D
        FDB    col_list_5523            ; 513F
        FDB    col_list_5523            ; 5141
        FDB    col_list_5523            ; 5143
        FDB    col_list_551D            ; 5145
        FDB    col_list_551D            ; 5147
        FDB    col_list_5517            ; 5149
        FDB    col_list_5517            ; 514B
        FDB    col_list_5517            ; 514D
        FDB    col_list_5517            ; 514F
        FDB    col_list_5517            ; 5151
        FDB    col_list_5517            ; 5153
        FDB    col_list_5517            ; 5155
        FDB    col_list_5517            ; 5157
        FDB    col_list_550D            ; 5159
        FDB    col_list_550D            ; 515B
        FDB    col_list_5505            ; 515D
        FDB    col_list_5505            ; 515F
        FDB    col_list_5505            ; 5161
        FDB    col_list_5505            ; 5163
        FDB    col_list_54F9            ; 5165
        FDB    col_list_54F9            ; 5167
        FDB    col_list_54ED            ; 5169
        FDB    col_list_54DF            ; 516B
        FDB    col_list_54D3            ; 516D
        FDB    col_list_54D3            ; 516F
        FDB    col_list_54C9            ; 5171
        FDB    col_list_54C9            ; 5173
        FDB    col_list_54C9            ; 5175
        FDB    col_list_54C9            ; 5177
        FDB    col_list_54C9            ; 5179

* X 0680-06FF, Y+height 0200-02FF
col_grid_517B
        FDB    col_list_5567            ; 517B
        FDB    col_list_5567            ; 517D
        FDB    col_list_5567            ; 517F
        FDB    col_list_5567            ; 5181
        FDB    col_list_5567            ; 5183
        FDB    col_list_5567            ; 5185
        FDB    col_list_5567            ; 5187
        FDB    col_list_5567            ; 5189
        FDB    col_list_5567            ; 518B
        FDB    col_list_5567            ; 518D
        FDB    col_list_5567            ; 518F
        FDB    col_list_5567            ; 5191
        FDB    col_list_5567            ; 5193
        FDB    col_list_5567            ; 5195
        FDB    col_list_5567            ; 5197
        FDB    col_list_5561            ; 5199
        FDB    col_list_5561            ; 519B
        FDB    col_list_5559            ; 519D
        FDB    col_list_5559            ; 519F
        FDB    col_list_554F            ; 51A1
        FDB    col_list_554F            ; 51A3
        FDB    col_list_5543            ; 51A5
        FDB    col_list_5539            ; 51A7
        FDB    col_list_5531            ; 51A9
        FDB    col_list_5531            ; 51AB
        FDB    col_list_552B            ; 51AD
        FDB    col_list_552B            ; 51AF
        FDB    col_list_552B            ; 51B1
        FDB    col_list_552B            ; 51B3
        FDB    col_list_552B            ; 51B5
        FDB    col_list_552B            ; 51B7
        FDB    col_list_5527            ; 51B9

* X 0600-067F, Y+height 0300-03FF
col_grid_51BB
        FDB    col_list_556B            ; 51BB
        FDB    col_list_556B            ; 51BD
        FDB    col_list_556B            ; 51BF
        FDB    col_list_556B            ; 51C1
        FDB    col_list_556B            ; 51C3
        FDB    col_list_556B            ; 51C5
        FDB    col_list_556B            ; 51C7
        FDB    col_list_556B            ; 51C9
        FDB    col_list_556B            ; 51CB
        FDB    col_list_556B            ; 51CD
        FDB    col_list_556B            ; 51CF
        FDB    col_list_556B            ; 51D1
        FDB    col_list_556B            ; 51D3
        FDB    col_list_556B            ; 51D5
        FDB    col_list_556B            ; 51D7
        FDB    col_list_556B            ; 51D9
        FDB    col_list_556B            ; 51DB
        FDB    col_list_556B            ; 51DD
        FDB    col_list_556B            ; 51DF
        FDB    col_list_556B            ; 51E1
        FDB    col_list_556B            ; 51E3
        FDB    col_list_556B            ; 51E5
        FDB    col_list_556B            ; 51E7
        FDB    col_list_556B            ; 51E9
        FDB    col_list_556B            ; 51EB
        FDB    col_list_556B            ; 51ED
        FDB    col_list_556B            ; 51EF
        FDB    col_list_556B            ; 51F1
        FDB    col_list_556B            ; 51F3
        FDB    col_list_556B            ; 51F5
        FDB    col_list_556B            ; 51F7
        FDB    col_list_556B            ; 51F9

* X 0680-06FF, Y+height 0300-03FF
col_grid_51FB
        FDB    col_list_556B            ; 51FB
        FDB    col_list_556B            ; 51FD
        FDB    col_list_556B            ; 51FF
        FDB    col_list_556B            ; 5201
        FDB    col_list_556B            ; 5203
        FDB    col_list_556B            ; 5205
        FDB    col_list_556B            ; 5207
        FDB    col_list_556B            ; 5209
        FDB    col_list_556B            ; 520B
        FDB    col_list_556B            ; 520D
        FDB    col_list_556B            ; 520F
        FDB    col_list_556B            ; 5211
        FDB    col_list_556B            ; 5213
        FDB    col_list_556B            ; 5215
        FDB    col_list_556B            ; 5217
        FDB    col_list_556B            ; 5219
        FDB    col_list_556B            ; 521B
        FDB    col_list_556B            ; 521D
        FDB    col_list_556B            ; 521F
        FDB    col_list_556B            ; 5221
        FDB    col_list_556B            ; 5223
        FDB    col_list_556B            ; 5225
        FDB    col_list_556B            ; 5227
        FDB    col_list_556B            ; 5229
        FDB    col_list_556B            ; 522B
        FDB    col_list_556B            ; 522D
        FDB    col_list_556B            ; 522F
        FDB    col_list_556B            ; 5231
        FDB    col_list_556B            ; 5233
        FDB    col_list_556B            ; 5235
        FDB    col_list_556B            ; 5237
        FDB    col_list_556B            ; 5239

* X 0700-077F, Y+height 0200-02FF
col_grid_523B
        FDB    col_list_55AB            ; 523B
        FDB    col_list_55A5            ; 523D
        FDB    col_list_55A5            ; 523F
        FDB    col_list_55A5            ; 5241
        FDB    col_list_55A5            ; 5243
        FDB    col_list_55A5            ; 5245
        FDB    col_list_55A5            ; 5247
        FDB    col_list_55A5            ; 5249
        FDB    col_list_55A5            ; 524B
        FDB    col_list_55A5            ; 524D
        FDB    col_list_55A5            ; 524F
        FDB    col_list_55A5            ; 5251
        FDB    col_list_55A5            ; 5253
        FDB    col_list_559D            ; 5255
        FDB    col_list_559D            ; 5257
        FDB    col_list_559D            ; 5259
        FDB    col_list_559D            ; 525B
        FDB    col_list_5595            ; 525D
        FDB    col_list_5595            ; 525F
        FDB    col_list_558B            ; 5261
        FDB    col_list_5583            ; 5263
        FDB    col_list_5583            ; 5265
        FDB    col_list_557D            ; 5267
        FDB    col_list_557D            ; 5269
        FDB    col_list_557D            ; 526B
        FDB    col_list_557D            ; 526D
        FDB    col_list_557D            ; 526F
        FDB    col_list_557D            ; 5271
        FDB    col_list_557D            ; 5273
        FDB    col_list_5575            ; 5275
        FDB    col_list_5575            ; 5277
        FDB    col_list_556F            ; 5279

* X 0780-07FF, Y+height 0200-02FF
col_grid_527B
        FDB    col_list_55B1            ; 527B
        FDB    col_list_55B1            ; 527D
        FDB    col_list_55B1            ; 527F
        FDB    col_list_55B1            ; 5281
        FDB    col_list_55B1            ; 5283
        FDB    col_list_55B1            ; 5285
        FDB    col_list_55B1            ; 5287
        FDB    col_list_55B1            ; 5289
        FDB    col_list_55B1            ; 528B
        FDB    col_list_55B1            ; 528D
        FDB    col_list_55B1            ; 528F
        FDB    col_list_55B1            ; 5291
        FDB    col_list_55B1            ; 5293
        FDB    col_list_55B1            ; 5295
        FDB    col_list_55B1            ; 5297
        FDB    col_list_55B1            ; 5299
        FDB    col_list_55B1            ; 529B
        FDB    col_list_55B1            ; 529D
        FDB    col_list_55B1            ; 529F
        FDB    col_list_55B1            ; 52A1
        FDB    col_list_55B1            ; 52A3
        FDB    col_list_55B1            ; 52A5
        FDB    col_list_55B1            ; 52A7
        FDB    col_list_55B1            ; 52A9
        FDB    col_list_55B1            ; 52AB
        FDB    col_list_55B1            ; 52AD
        FDB    col_list_55B1            ; 52AF
        FDB    col_list_55B1            ; 52B1
        FDB    col_list_55B1            ; 52B3
        FDB    col_list_55B1            ; 52B5
        FDB    col_list_55B1            ; 52B7
        FDB    col_list_55B1            ; 52B9

* X 0700-077F, Y+height 0300-03FF
col_grid_52BB
        FDB    col_list_55FB            ; 52BB
        FDB    col_list_55F1            ; 52BD
        FDB    col_list_55F1            ; 52BF
        FDB    col_list_55EB            ; 52C1
        FDB    col_list_55EB            ; 52C3
        FDB    col_list_55E3            ; 52C5
        FDB    col_list_55E3            ; 52C7
        FDB    col_list_55E3            ; 52C9
        FDB    col_list_55D9            ; 52CB
        FDB    col_list_55D1            ; 52CD
        FDB    col_list_55D1            ; 52CF
        FDB    col_list_55C7            ; 52D1
        FDB    col_list_55BF            ; 52D3
        FDB    col_list_55BF            ; 52D5
        FDB    col_list_55BF            ; 52D7
        FDB    col_list_55B9            ; 52D9
        FDB    col_list_55B9            ; 52DB
        FDB    col_list_55B9            ; 52DD
        FDB    col_list_55B9            ; 52DF
        FDB    col_list_55B5            ; 52E1
        FDB    col_list_55B5            ; 52E3
        FDB    col_list_55B5            ; 52E5
        FDB    col_list_55B5            ; 52E7
        FDB    col_list_55B5            ; 52E9
        FDB    col_list_55B5            ; 52EB
        FDB    col_list_55B5            ; 52ED
        FDB    col_list_55B5            ; 52EF
        FDB    col_list_55B5            ; 52F1
        FDB    col_list_55B5            ; 52F3
        FDB    col_list_55B5            ; 52F5
        FDB    col_list_55B5            ; 52F7
        FDB    col_list_55B5            ; 52F9

* X 0780-07FF, Y+height 0300-03FF
col_grid_52FB
        FDB    col_list_5623            ; 52FB
        FDB    col_list_561B            ; 52FD
        FDB    col_list_561B            ; 52FF
        FDB    col_list_561B            ; 5301
        FDB    col_list_561B            ; 5303
        FDB    col_list_561B            ; 5305
        FDB    col_list_561B            ; 5307
        FDB    col_list_561B            ; 5309
        FDB    col_list_561B            ; 530B
        FDB    col_list_561B            ; 530D
        FDB    col_list_561B            ; 530F
        FDB    col_list_561B            ; 5311
        FDB    col_list_561B            ; 5313
        FDB    col_list_5611            ; 5315
        FDB    col_list_5611            ; 5317
        FDB    col_list_5611            ; 5319
        FDB    col_list_5611            ; 531B
        FDB    col_list_5607            ; 531D
        FDB    col_list_5607            ; 531F
        FDB    col_list_5603            ; 5321
        FDB    col_list_5603            ; 5323
        FDB    col_list_5603            ; 5325
        FDB    col_list_5603            ; 5327
        FDB    col_list_5603            ; 5329
        FDB    col_list_5603            ; 532B
        FDB    col_list_5603            ; 532D
        FDB    col_list_5603            ; 532F
        FDB    col_list_5603            ; 5331
        FDB    col_list_5603            ; 5333
        FDB    col_list_5603            ; 5335
        FDB    col_list_5603            ; 5337
        FDB    col_list_5603            ; 5339

* X 0800-087F, Y+height 0200-02FF
col_grid_533B
        FDB    col_list_5657            ; 533B
        FDB    col_list_5653            ; 533D
        FDB    col_list_5653            ; 533F
        FDB    col_list_5653            ; 5341
        FDB    col_list_5653            ; 5343
        FDB    col_list_5653            ; 5345
        FDB    col_list_5653            ; 5347
        FDB    col_list_5653            ; 5349
        FDB    col_list_5653            ; 534B
        FDB    col_list_5653            ; 534D
        FDB    col_list_5653            ; 534F
        FDB    col_list_5653            ; 5351
        FDB    col_list_5653            ; 5353
        FDB    col_list_5653            ; 5355
        FDB    col_list_5653            ; 5357
        FDB    col_list_5653            ; 5359
        FDB    col_list_5653            ; 535B
        FDB    col_list_5653            ; 535D
        FDB    col_list_5653            ; 535F
        FDB    col_list_5653            ; 5361
        FDB    col_list_5653            ; 5363
        FDB    col_list_5653            ; 5365
        FDB    col_list_564D            ; 5367
        FDB    col_list_564D            ; 5369
        FDB    col_list_564D            ; 536B
        FDB    col_list_564D            ; 536D
        FDB    col_list_564D            ; 536F
        FDB    col_list_5643            ; 5371
        FDB    col_list_5643            ; 5373
        FDB    col_list_5639            ; 5375
        FDB    col_list_5639            ; 5377
        FDB    col_list_562F            ; 5379

* X 0880-08FF, Y+height 0200-02FF
col_grid_537B
        FDB    col_list_568D            ; 537B
        FDB    col_list_5687            ; 537D
        FDB    col_list_5687            ; 537F
        FDB    col_list_5687            ; 5381
        FDB    col_list_5687            ; 5383
        FDB    col_list_5687            ; 5385
        FDB    col_list_5687            ; 5387
        FDB    col_list_5687            ; 5389
        FDB    col_list_5687            ; 538B
        FDB    col_list_5687            ; 538D
        FDB    col_list_5687            ; 538F
        FDB    col_list_5687            ; 5391
        FDB    col_list_5687            ; 5393
        FDB    col_list_5687            ; 5395
        FDB    col_list_5687            ; 5397
        FDB    col_list_567F            ; 5399
        FDB    col_list_567F            ; 539B
        FDB    col_list_567F            ; 539D
        FDB    col_list_567F            ; 539F
        FDB    col_list_567F            ; 53A1
        FDB    col_list_567F            ; 53A3
        FDB    col_list_5677            ; 53A5
        FDB    col_list_5677            ; 53A7
        FDB    col_list_5677            ; 53A9
        FDB    col_list_5677            ; 53AB
        FDB    col_list_5677            ; 53AD
        FDB    col_list_5677            ; 53AF
        FDB    col_list_566D            ; 53B1
        FDB    col_list_566D            ; 53B3
        FDB    col_list_5665            ; 53B5
        FDB    col_list_5665            ; 53B7
        FDB    col_list_565D            ; 53B9

* X 0800-087F, Y+height 0300-03FF
col_grid_53BB
        FDB    col_list_56D7            ; 53BB
        FDB    col_list_56D1            ; 53BD
        FDB    col_list_56D1            ; 53BF
        FDB    col_list_56C7            ; 53C1
        FDB    col_list_56C7            ; 53C3
        FDB    col_list_56C7            ; 53C5
        FDB    col_list_56BB            ; 53C7
        FDB    col_list_56B1            ; 53C9
        FDB    col_list_56B1            ; 53CB
        FDB    col_list_56B1            ; 53CD
        FDB    col_list_56A9            ; 53CF
        FDB    col_list_56A9            ; 53D1
        FDB    col_list_56A9            ; 53D3
        FDB    col_list_56A3            ; 53D5
        FDB    col_list_56A3            ; 53D7
        FDB    col_list_56A3            ; 53D9
        FDB    col_list_56A3            ; 53DB
        FDB    col_list_569B            ; 53DD
        FDB    col_list_569B            ; 53DF
        FDB    col_list_5695            ; 53E1
        FDB    col_list_5695            ; 53E3
        FDB    col_list_5695            ; 53E5
        FDB    col_list_5695            ; 53E7
        FDB    col_list_5695            ; 53E9
        FDB    col_list_5695            ; 53EB
        FDB    col_list_5695            ; 53ED
        FDB    col_list_5695            ; 53EF
        FDB    col_list_5695            ; 53F1
        FDB    col_list_5695            ; 53F3
        FDB    col_list_5695            ; 53F5
        FDB    col_list_5695            ; 53F7
        FDB    col_list_5695            ; 53F9

* X 0880-08FF, Y+height 0300-03FF
col_grid_53FB
        FDB    col_list_56EB            ; 53FB
        FDB    col_list_56EB            ; 53FD
        FDB    col_list_56EB            ; 53FF
        FDB    col_list_56E5            ; 5401
        FDB    col_list_56E5            ; 5403
        FDB    col_list_56E1            ; 5405
        FDB    col_list_56E1            ; 5407
        FDB    col_list_56E1            ; 5409
        FDB    col_list_56E1            ; 540B
        FDB    col_list_56E1            ; 540D
        FDB    col_list_56E1            ; 540F
        FDB    col_list_56E1            ; 5411
        FDB    col_list_56E1            ; 5413
        FDB    col_list_56E1            ; 5415
        FDB    col_list_56E1            ; 5417
        FDB    col_list_56E1            ; 5419
        FDB    col_list_56E1            ; 541B
        FDB    col_list_56E1            ; 541D
        FDB    col_list_56E1            ; 541F
        FDB    col_list_56E1            ; 5421
        FDB    col_list_56E1            ; 5423
        FDB    col_list_56E1            ; 5425
        FDB    col_list_56E1            ; 5427
        FDB    col_list_56E1            ; 5429
        FDB    col_list_56E1            ; 542B
        FDB    col_list_56E1            ; 542D
        FDB    col_list_56E1            ; 542F
        FDB    col_list_56E1            ; 5431
        FDB    col_list_56E1            ; 5433
        FDB    col_list_56E1            ; 5435
        FDB    col_list_56E1            ; 5437
        FDB    col_list_56E1            ; 5439
col_list_543B
        FDB    col_box_5710             ; 543B
        FDB    col_box_5731             ; 543D
        FDB    $FFFF                    ; 543F
col_list_5441
        FDB    col_box_5710             ; 5441
        FDB    col_box_571B             ; 5443
        FDB    col_box_5726             ; 5445
        FDB    col_box_5731             ; 5447
        FDB    $FFFF                    ; 5449
col_list_544B
        FDB    col_box_5752             ; 544B
        FDB    col_box_5710             ; 544D
        FDB    col_box_571B             ; 544F
        FDB    col_box_5726             ; 5451
        FDB    $FFFF                    ; 5453
col_list_5455
        FDB    col_box_5710             ; 5455
        FDB    col_box_571B             ; 5457
        FDB    col_box_5726             ; 5459
        FDB    $FFFF                    ; 545B
col_list_545D
        FDB    col_box_56FA             ; 545D
        FDB    col_box_5710             ; 545F
        FDB    col_box_571B             ; 5461
        FDB    col_box_5726             ; 5463
        FDB    $FFFF                    ; 5465
col_list_5467
        FDB    col_box_56FA             ; 5467
        FDB    $FFFF                    ; 5469
col_list_546B
        FDB    col_box_56FA             ; 546B
        FDB    col_box_56EF             ; 546D
        FDB    $FFFF                    ; 546F
col_list_5471
        FDB    col_box_56EF             ; 5471
        FDB    $FFFF                    ; 5473
col_list_5475
        FDB    col_box_5731             ; 5475
        FDB    $FFFF                    ; 5477
col_list_5479
        FDB    col_box_5731             ; 5479
        FDB    col_box_573C             ; 547B
        FDB    col_box_5726             ; 547D
        FDB    $FFFF                    ; 547F
col_list_5481
        FDB    col_box_5752             ; 5481
        FDB    col_box_573C             ; 5483
        FDB    col_box_5726             ; 5485
        FDB    $FFFF                    ; 5487
col_list_5489
        FDB    col_box_573C             ; 5489
        FDB    col_box_5726             ; 548B
        FDB    $FFFF                    ; 548D
col_list_548F
        FDB    col_box_573C             ; 548F
        FDB    col_box_5747             ; 5491
        FDB    col_box_5726             ; 5493
        FDB    $FFFF                    ; 5495
col_list_5497
        FDB    col_box_5747             ; 5497
        FDB    col_box_5726             ; 5499
        FDB    $FFFF                    ; 549B
col_list_549D
        FDB    col_box_5747             ; 549D
        FDB    col_box_5726             ; 549F
        FDB    col_box_56FA             ; 54A1
        FDB    $FFFF                    ; 54A3
col_list_54A5
        FDB    col_box_5747             ; 54A5
        FDB    col_box_56FA             ; 54A7
        FDB    $FFFF                    ; 54A9
col_list_54AB
        FDB    col_box_5747             ; 54AB
        FDB    col_box_56FA             ; 54AD
        FDB    col_box_5705             ; 54AF
        FDB    $FFFF                    ; 54B1
col_list_54B3
        FDB    col_box_56FA             ; 54B3
        FDB    col_box_5705             ; 54B5
        FDB    $FFFF                    ; 54B7
col_list_54B9
        FDB    col_box_56EF             ; 54B9
        FDB    col_box_56FA             ; 54BB
        FDB    col_box_5705             ; 54BD
        FDB    $FFFF                    ; 54BF
col_list_54C1
        FDB    col_box_56EF             ; 54C1
        FDB    $FFFF                    ; 54C3
col_list_54C5
        FDB    col_box_575D             ; 54C5
        FDB    $FFFF                    ; 54C7
col_list_54C9
        FDB    col_box_57B5             ; 54C9
        FDB    col_box_577E             ; 54CB
        FDB    col_box_57CB             ; 54CD
        FDB    col_box_5773             ; 54CF
        FDB    $FFFF                    ; 54D1
col_list_54D3
        FDB    col_box_57B5             ; 54D3
        FDB    col_box_577E             ; 54D5
        FDB    col_box_573C             ; 54D7
        FDB    col_box_57CB             ; 54D9
        FDB    col_box_5773             ; 54DB
        FDB    $FFFF                    ; 54DD
col_list_54DF
        FDB    col_box_57B5             ; 54DF
        FDB    col_box_57C0             ; 54E1
        FDB    col_box_577E             ; 54E3
        FDB    col_box_573C             ; 54E5
        FDB    col_box_57CB             ; 54E7
        FDB    col_box_5773             ; 54E9
        FDB    $FFFF                    ; 54EB
col_list_54ED
        FDB    col_box_57C0             ; 54ED
        FDB    col_box_577E             ; 54EF
        FDB    col_box_573C             ; 54F1
        FDB    col_box_57CB             ; 54F3
        FDB    col_box_5773             ; 54F5
        FDB    $FFFF                    ; 54F7
col_list_54F9
        FDB    col_box_5768             ; 54F9
        FDB    col_box_577E             ; 54FB
        FDB    col_box_573C             ; 54FD
        FDB    col_box_57CB             ; 54FF
        FDB    col_box_5773             ; 5501
        FDB    $FFFF                    ; 5503
col_list_5505
        FDB    col_box_5768             ; 5505
        FDB    col_box_573C             ; 5507
        FDB    col_box_5773             ; 5509
        FDB    $FFFF                    ; 550B
col_list_550D
        FDB    col_box_5768             ; 550D
        FDB    col_box_573C             ; 550F
        FDB    col_box_5747             ; 5511
        FDB    col_box_5773             ; 5513
        FDB    $FFFF                    ; 5515
col_list_5517
        FDB    col_box_5768             ; 5517
        FDB    col_box_5747             ; 5519
        FDB    $FFFF                    ; 551B
col_list_551D
        FDB    col_box_5768             ; 551D
        FDB    col_box_5747             ; 551F
        FDB    $FFFF                    ; 5521
col_list_5523
        FDB    col_box_5768             ; 5523
        FDB    $FFFF                    ; 5525
col_list_5527
        FDB    col_box_5789             ; 5527
        FDB    $FFFF                    ; 5529
col_list_552B
        FDB    col_box_5789             ; 552B
        FDB    col_box_57AA             ; 552D
        FDB    $FFFF                    ; 552F
col_list_5531
        FDB    col_box_5789             ; 5531
        FDB    col_box_5794             ; 5533
        FDB    col_box_57AA             ; 5535
        FDB    $FFFF                    ; 5537
col_list_5539
        FDB    col_box_5789             ; 5539
        FDB    col_box_5768             ; 553B
        FDB    col_box_5794             ; 553D
        FDB    col_box_57AA             ; 553F
        FDB    $FFFF                    ; 5541
col_list_5543
        FDB    col_box_5789             ; 5543
        FDB    col_box_5768             ; 5545
        FDB    col_box_5794             ; 5547
        FDB    col_box_579F             ; 5549
        FDB    col_box_57AA             ; 554B
        FDB    $FFFF                    ; 554D
col_list_554F
        FDB    col_box_5768             ; 554F
        FDB    col_box_5794             ; 5551
        FDB    col_box_579F             ; 5553
        FDB    col_box_57AA             ; 5555
        FDB    $FFFF                    ; 5557
col_list_5559
        FDB    col_box_5768             ; 5559
        FDB    col_box_5794             ; 555B
        FDB    col_box_579F             ; 555D
        FDB    $FFFF                    ; 555F
col_list_5561
        FDB    col_box_5768             ; 5561
        FDB    col_box_579F             ; 5563
        FDB    $FFFF                    ; 5565
col_list_5567
        FDB    col_box_5768             ; 5567
        FDB    $FFFF                    ; 5569
col_list_556B
        FDB    col_box_57E1             ; 556B
        FDB    $FFFF                    ; 556D
col_list_556F
        FDB    col_box_5802             ; 556F
        FDB    col_box_5789             ; 5571
        FDB    $FFFF                    ; 5573
col_list_5575
        FDB    col_box_5802             ; 5575
        FDB    col_box_57AA             ; 5577
        FDB    col_box_5789             ; 5579
        FDB    $FFFF                    ; 557B
col_list_557D
        FDB    col_box_5802             ; 557D
        FDB    col_box_57AA             ; 557F
        FDB    $FFFF                    ; 5581
col_list_5583
        FDB    col_box_5802             ; 5583
        FDB    col_box_57AA             ; 5585
        FDB    col_box_579F             ; 5587
        FDB    $FFFF                    ; 5589
col_list_558B
        FDB    col_box_5802             ; 558B
        FDB    col_box_57AA             ; 558D
        FDB    col_box_579F             ; 558F
        FDB    col_box_57F7             ; 5591
        FDB    $FFFF                    ; 5593
col_list_5595
        FDB    col_box_5802             ; 5595
        FDB    col_box_579F             ; 5597
        FDB    col_box_57F7             ; 5599
        FDB    $FFFF                    ; 559B
col_list_559D
        FDB    col_box_5802             ; 559D
        FDB    col_box_57F7             ; 559F
        FDB    col_box_5768             ; 55A1
        FDB    $FFFF                    ; 55A3
col_list_55A5
        FDB    col_box_5802             ; 55A5
        FDB    col_box_5768             ; 55A7
        FDB    $FFFF                    ; 55A9
col_list_55AB
        FDB    col_box_5768             ; 55AB
        FDB    col_box_5802             ; 55AD
        FDB    $FFFF                    ; 55AF
col_list_55B1
        FDB    col_box_580D             ; 55B1
        FDB    $FFFF                    ; 55B3
col_list_55B5
        FDB    col_box_585A             ; 55B5
        FDB    $FFFF                    ; 55B7
col_list_55B9
        FDB    col_box_585A             ; 55B9
        FDB    col_box_5839             ; 55BB
        FDB    $FFFF                    ; 55BD
col_list_55BF
        FDB    col_box_585A             ; 55BF
        FDB    col_box_5839             ; 55C1
        FDB    col_box_582E             ; 55C3
        FDB    $FFFF                    ; 55C5
col_list_55C7
        FDB    col_box_585A             ; 55C7
        FDB    col_box_5839             ; 55C9
        FDB    col_box_582E             ; 55CB
        FDB    col_box_5823             ; 55CD
        FDB    $FFFF                    ; 55CF
col_list_55D1
        FDB    col_box_585A             ; 55D1
        FDB    col_box_582E             ; 55D3
        FDB    col_box_5823             ; 55D5
        FDB    $FFFF                    ; 55D7
col_list_55D9
        FDB    col_box_585A             ; 55D9
        FDB    col_box_582E             ; 55DB
        FDB    col_box_5823             ; 55DD
        FDB    col_box_5818             ; 55DF
        FDB    $FFFF                    ; 55E1
col_list_55E3
        FDB    col_box_585A             ; 55E3
        FDB    col_box_5823             ; 55E5
        FDB    col_box_5818             ; 55E7
        FDB    $FFFF                    ; 55E9
col_list_55EB
        FDB    col_box_585A             ; 55EB
        FDB    col_box_5818             ; 55ED
        FDB    $FFFF                    ; 55EF
col_list_55F1
        FDB    col_box_585A             ; 55F1
        FDB    col_box_5818             ; 55F3
        FDB    col_box_5802             ; 55F5
        FDB    col_box_5789             ; 55F7
        FDB    $FFFF                    ; 55F9
col_list_55FB
        FDB    col_box_5818             ; 55FB
        FDB    col_box_5802             ; 55FD
        FDB    col_box_5789             ; 55FF
        FDB    $FFFF                    ; 5601
col_list_5603
        FDB    col_box_585A             ; 5603
        FDB    $FFFF                    ; 5605
col_list_5607
        FDB    col_box_585A             ; 5607
        FDB    col_box_5839             ; 5609
        FDB    col_box_5844             ; 560B
        FDB    col_box_584F             ; 560D
        FDB    $FFFF                    ; 560F
col_list_5611
        FDB    col_box_5865             ; 5611
        FDB    col_box_5839             ; 5613
        FDB    col_box_5844             ; 5615
        FDB    col_box_584F             ; 5617
        FDB    $FFFF                    ; 5619
col_list_561B
        FDB    col_box_5839             ; 561B
        FDB    col_box_5844             ; 561D
        FDB    col_box_584F             ; 561F
        FDB    $FFFF                    ; 5621
col_list_5623
        FDB    col_box_5818             ; 5623
        FDB    col_box_5839             ; 5625
        FDB    col_box_5844             ; 5627
        FDB    col_box_584F             ; 5629
        FDB    col_box_580D             ; 562B
        FDB    $FFFF                    ; 562D
col_list_562F
        FDB    col_box_5886             ; 562F
        FDB    col_box_58BD             ; 5631
        FDB    col_box_587B             ; 5633
        FDB    col_box_58B2             ; 5635
        FDB    $FFFF                    ; 5637
col_list_5639
        FDB    col_box_5886             ; 5639
        FDB    col_box_58BD             ; 563B
        FDB    col_box_587B             ; 563D
        FDB    col_box_58B2             ; 563F
        FDB    $FFFF                    ; 5641
col_list_5643
        FDB    col_box_587B             ; 5643
        FDB    col_box_5870             ; 5645
        FDB    col_box_5886             ; 5647
        FDB    col_box_58B2             ; 5649
        FDB    $FFFF                    ; 564B
col_list_564D
        FDB    col_box_5870             ; 564D
        FDB    col_box_58B2             ; 564F
        FDB    $FFFF                    ; 5651
col_list_5653
        FDB    col_box_5870             ; 5653
        FDB    $FFFF                    ; 5655
col_list_5657
        FDB    col_box_5870             ; 5657
        FDB    col_box_58A7             ; 5659
        FDB    $FFFF                    ; 565B
col_list_565D
        FDB    col_box_587B             ; 565D
        FDB    col_box_5891             ; 565F
        FDB    col_box_58B2             ; 5661
        FDB    $FFFF                    ; 5663
col_list_5665
        FDB    col_box_587B             ; 5665
        FDB    col_box_5891             ; 5667
        FDB    col_box_58B2             ; 5669
        FDB    $FFFF                    ; 566B
col_list_566D
        FDB    col_box_587B             ; 566D
        FDB    col_box_5870             ; 566F
        FDB    col_box_5891             ; 5671
        FDB    col_box_58B2             ; 5673
        FDB    $FFFF                    ; 5675
col_list_5677
        FDB    col_box_5870             ; 5677
        FDB    col_box_5891             ; 5679
        FDB    col_box_58B2             ; 567B
        FDB    $FFFF                    ; 567D
col_list_567F
        FDB    col_box_5870             ; 567F
        FDB    col_box_5891             ; 5681
        FDB    col_box_589C             ; 5683
        FDB    $FFFF                    ; 5685
col_list_5687
        FDB    col_box_5870             ; 5687
        FDB    col_box_589C             ; 5689
        FDB    $FFFF                    ; 568B
col_list_568D
        FDB    col_box_5870             ; 568D
        FDB    col_box_589C             ; 568F
        FDB    col_box_58A7             ; 5691
        FDB    $FFFF                    ; 5693
col_list_5695
        FDB    col_box_58DE             ; 5695
        FDB    col_box_58E9             ; 5697
        FDB    $FFFF                    ; 5699
col_list_569B
        FDB    col_box_58DE             ; 569B
        FDB    col_box_584F             ; 569D
        FDB    col_box_58E9             ; 569F
        FDB    $FFFF                    ; 56A1
col_list_56A3
        FDB    col_box_584F             ; 56A3
        FDB    col_box_58E9             ; 56A5
        FDB    $FFFF                    ; 56A7
col_list_56A9
        FDB    col_box_584F             ; 56A9
        FDB    col_box_58D3             ; 56AB
        FDB    col_box_58E9             ; 56AD
        FDB    $FFFF                    ; 56AF
col_list_56B1
        FDB    col_box_584F             ; 56B1
        FDB    col_box_58C8             ; 56B3
        FDB    col_box_58D3             ; 56B5
        FDB    col_box_58E9             ; 56B7
        FDB    $FFFF                    ; 56B9
col_list_56BB
        FDB    col_box_584F             ; 56BB
        FDB    col_box_58BD             ; 56BD
        FDB    col_box_58C8             ; 56BF
        FDB    col_box_58D3             ; 56C1
        FDB    col_box_58E9             ; 56C3
        FDB    $FFFF                    ; 56C5
col_list_56C7
        FDB    col_box_584F             ; 56C7
        FDB    col_box_58BD             ; 56C9
        FDB    col_box_58C8             ; 56CB
        FDB    col_box_58E9             ; 56CD
        FDB    $FFFF                    ; 56CF
col_list_56D1
        FDB    col_box_584F             ; 56D1
        FDB    col_box_58BD             ; 56D3
        FDB    $FFFF                    ; 56D5
col_list_56D7
        FDB    col_box_5886             ; 56D7
        FDB    col_box_584F             ; 56D9
        FDB    col_box_58BD             ; 56DB
        FDB    col_box_587B             ; 56DD
        FDB    $FFFF                    ; 56DF
col_list_56E1
        FDB    col_box_58E9             ; 56E1
        FDB    $FFFF                    ; 56E3
col_list_56E5
        FDB    col_box_58E9             ; 56E5
        FDB    col_box_5891             ; 56E7
        FDB    $FFFF                    ; 56E9
col_list_56EB
        FDB    col_box_5891             ; 56EB
        FDB    $FFFF                    ; 56ED
col_box_56EF
        FDB    $0500,$0100,$01F0        ; 56EF  X 0500 Y 0100 height 00F0
        FCB    $00,$10,$FF,$80,$10      ; 56F5  256 x 16 x 255, upright, type 0
col_box_56FA
        FDB    $0500,$0100,$01F0        ; 56FA  X 0500 Y 0100 height 00F0
        FCB    $EC,$60,$10,$80,$01      ; 5700  236 x 96 x 16, upright, type 0
col_box_5705
        FDB    $05E0,$0100,$01F0        ; 5705  X 05E0 Y 0100 height 00F0
        FCB    $30,$24,$10,$40,$01      ; 570B  48 x 36 x 16, slant X+Y, type 0
col_box_5710
        FDB    $0500,$0150,$0240        ; 5710  X 0500 Y 0150 height 00F0
        FCB    $28,$20,$C0,$80,$0C      ; 5716  40 x 32 x 192, upright, type 0
col_box_571B
        FDB    $0520,$0150,$0240        ; 571B  X 0520 Y 0150 height 00F0
        FCB    $20,$20,$80,$80,$05      ; 5721  32 x 32 x 128, upright, type 0
col_box_5726
        FDB    $0540,$0150,$0240        ; 5726  X 0540 Y 0150 height 00F0
        FCB    $80,$20,$80,$82,$05      ; 572C  128 x 32 x 128, upright, type 2
col_box_5731
        FDB    $0510,$0160,$02C0        ; 5731  X 0510 Y 0160 height 0160
        FCB    $F0,$10,$FF,$80,$04      ; 5737  240 x 16 x 255, upright, type 0
col_box_573C
        FDB    $05C0,$0150,$0240        ; 573C  X 05C0 Y 0150 height 00F0
        FCB    $50,$20,$80,$40,$05      ; 5742  80 x 32 x 128, slant X+Y, type 0
col_box_5747
        FDB    $05E0,$0130,$0220        ; 5747  X 05E0 Y 0130 height 00F0
        FCB    $70,$30,$40,$40,$07      ; 574D  112 x 48 x 64, slant X+Y, type 0
col_box_5752
        FDB    $0540,$0140,$02AF        ; 5752  X 0540 Y 0140 height 016F
        FCB    $80,$10,$01,$8F,$10      ; 5758  128 x 16 x 1, upright, type F
col_box_575D
        FDB    $0500,$0160,$0300        ; 575D  X 0500 Y 0160 height 01A0
        FCB    $00,$10,$FF,$80,$04      ; 5763  256 x 16 x 255, upright, type 0
col_box_5768
        FDB    $0670,$0100,$0200        ; 5768  X 0670 Y 0100 height 0100
        FCB    $F0,$60,$60,$40,$07      ; 576E  240 x 96 x 96, slant X+Y, type 0
col_box_5773
        FDB    $0610,$0150,$0270        ; 5773  X 0610 Y 0150 height 0120
        FCB    $10,$08,$90,$41,$04      ; 5779  16 x 8 x 144, slant X+Y, type 1
col_box_577E
        FDB    $0620,$0150,$0270        ; 577E  X 0620 Y 0150 height 0120
        FCB    $60,$FF,$FF,$40,$04      ; 5784  96 x 255 x 255, slant X+Y, type 0
col_box_5789
        FDB    $0680,$014C,$029C        ; 5789  X 0680 Y 014C height 0150
        FCB    $84,$FF,$FF,$40,$04      ; 578F  132 x 255 x 255, slant X+Y, type 0
col_box_5794
        FDB    $069C,$0130,$0280        ; 5794  X 069C Y 0130 height 0150
        FCB    $A4,$2C,$24,$40,$07      ; 579A  164 x 44 x 36, slant X+Y, type 0
col_box_579F
        FDB    $06E0,$0120,$0270        ; 579F  X 06E0 Y 0120 height 0150
        FCB    $60,$10,$24,$40,$07      ; 57A5  96 x 16 x 36, slant X+Y, type 0
col_box_57AA
        FDB    $06EC,$0130,$0280        ; 57AA  X 06EC Y 0130 height 0150
        FCB    $44,$20,$54,$40,$07      ; 57B0  68 x 32 x 84, slant X+Y, type 0
col_box_57B5
        FDB    $0608,$0158,$02B8        ; 57B5  X 0608 Y 0158 height 0160
        FCB    $10,$FF,$48,$40,$02      ; 57BB  16 x 255 x 72, slant X+Y, type 0
col_box_57C0
        FDB    $0600,$0150,$02B8        ; 57C0  X 0600 Y 0150 height 0168
        FCB    $10,$01,$08,$40,$01      ; 57C6  16 x 1 x 8, slant X+Y, type 0
col_box_57CB
        FDB    $0618,$0140,$0270        ; 57CB  X 0618 Y 0140 height 0130
        FCB    $10,$10,$80,$40,$10      ; 57D1  16 x 16 x 128, slant X+Y, type 0
        FCB    $06,$18,$01,$40,$02,$F8,$10,$20,$10,$40,$20 ; 57D6
col_box_57E1
        FDB    $0600,$014C,$0300        ; 57E1  X 0600 Y 014C height 01B4
        FCB    $00,$10,$FF,$80,$04      ; 57E7  256 x 16 x 255, upright, type 0
col_box_57EC
        FDB    $0700,$00F0,$01E0        ; 57EC  X 0700 Y 00F0 height 00F0, in no list
        FCB    $00,$10,$FF,$80,$10      ; 57F2  256 x 16 x 255, upright, type 0
col_box_57F7
        FDB    $0710,$0110,$0260        ; 57F7  X 0710 Y 0110 height 0150
        FCB    $40,$10,$24,$40,$07      ; 57FD  64 x 16 x 36, slant X+Y, type 0
col_box_5802
        FDB    $0750,$0100,$01F0        ; 5802  X 0750 Y 0100 height 00F0
        FCB    $B0,$60,$D0,$40,$07      ; 5808  176 x 96 x 208, slant X+Y, type 0
col_box_580D
        FDB    $0780,$0100,$01F0        ; 580D  X 0780 Y 0100 height 00F0
        FCB    $FF,$60,$D0,$40,$05      ; 5813  255 x 96 x 208, slant X+Y, type 0
col_box_5818
        FDB    $0738,$0140,$02F0        ; 5818  X 0738 Y 0140 height 01B0
        FCB    $58,$20,$40,$4A,$07      ; 581E  88 x 32 x 64, slant X+Y, type A
col_box_5823
        FDB    $0750,$0140,$02F0        ; 5823  X 0750 Y 0140 height 01B0
        FCB    $30,$20,$58,$4A,$07      ; 5829  48 x 32 x 88, slant X+Y, type A
col_box_582E
        FDB    $0768,$0140,$02F0        ; 582E  X 0768 Y 0140 height 01B0
        FCB    $28,$20,$70,$4A,$07      ; 5834  40 x 32 x 112, slant X+Y, type A
col_box_5839
        FDB    $0780,$0140,$02F0        ; 5839  X 0780 Y 0140 height 01B0
        FCB    $25,$20,$90,$40,$07      ; 583F  37 x 32 x 144, slant X+Y, type 0
col_box_5844
        FDB    $07A5,$0140,$02F0        ; 5844  X 07A5 Y 0140 height 01B0
        FCB    $13,$20,$90,$41,$05      ; 584A  19 x 32 x 144, slant X+Y, type 1
col_box_584F
        FDB    $07B8,$0140,$02F0        ; 584F  X 07B8 Y 0140 height 01B0
        FCB    $B8,$20,$90,$40,$05      ; 5855  184 x 32 x 144, slant X+Y, type 0
col_box_585A
        FDB    $0700,$0150,$0300        ; 585A  X 0700 Y 0150 height 01B0
        FCB    $00,$10,$FF,$80,$04      ; 5860  256 x 16 x 255, upright, type 0
col_box_5865
        FDB    $07A5,$0130,$036F        ; 5865  X 07A5 Y 0130 height 023F
        FCB    $13,$10,$01,$8F,$10      ; 586B  19 x 16 x 1, upright, type F
col_box_5870
        FDB    $0800,$0100,$01F0        ; 5870  X 0800 Y 0100 height 00F0
        FCB    $C0,$20,$D0,$40,$05      ; 5876  192 x 32 x 208, slant X+Y, type 0
col_box_587B
        FDB    $0830,$0120,$02D0        ; 587B  X 0830 Y 0120 height 01B0
        FCB    $58,$10,$20,$49,$07      ; 5881  88 x 16 x 32, slant X+Y, type 9
col_box_5886
        FDB    $0800,$0120,$0210        ; 5886  X 0800 Y 0120 height 00F0
        FCB    $80,$30,$D0,$40,$01      ; 588C  128 x 48 x 208, slant X+Y, type 0
col_box_5891
        FDB    $08C0,$00E0,$0280        ; 5891  X 08C0 Y 00E0 height 01A0
        FCB    $50,$40,$A0,$48,$06      ; 5897  80 x 64 x 160, slant X+Y, type 8
col_box_589C
        FDB    $08D0,$00E0,$01D0        ; 589C  X 08D0 Y 00E0 height 00F0
        FCB    $40,$40,$B0,$40,$06      ; 58A2  64 x 64 x 176, slant X+Y, type 0
col_box_58A7
        FDB    $0800,$00F0,$01E0        ; 58A7  X 0800 Y 00F0 height 00F0
        FCB    $FF,$20,$10,$80,$01      ; 58AD  255 x 32 x 16, upright, type 0
col_box_58B2
        FDB    $0888,$0120,$02B0        ; 58B2  X 0888 Y 0120 height 0190
        FCB    $30,$10,$41,$44,$00      ; 58B8  48 x 16 x 65, slant X+Y, type 4
col_box_58BD
        FDB    $0828,$0130,$02E0        ; 58BD  X 0828 Y 0130 height 01B0
        FCB    $58,$20,$40,$4A,$07      ; 58C3  88 x 32 x 64, slant X+Y, type A
col_box_58C8
        FDB    $0840,$0130,$0310        ; 58C8  X 0840 Y 0130 height 01E0
        FCB    $40,$20,$28,$4A,$07      ; 58CE  64 x 32 x 40, slant X+Y, type A
col_box_58D3
        FDB    $0858,$0130,$0328        ; 58D3  X 0858 Y 0130 height 01F8
        FCB    $28,$20,$28,$4A,$07      ; 58D9  40 x 32 x 40, slant X+Y, type A
col_box_58DE
        FDB    $0800,$0150,$0300        ; 58DE  X 0800 Y 0150 height 01B0
        FCB    $FF,$FF,$FF,$80,$04      ; 58E4  255 x 255 x 255, upright, type 0
col_box_58E9
        FDB    $0880,$0120,$0320        ; 58E9  X 0880 Y 0120 height 0200
        FCB    $FF,$FF,$FF,$40,$06      ; 58EF  255 x 255 x 255, slant X+Y, type 0

* X 0800-087F, Y+height 0100-01FF
col_grid_58F4
        FDB    col_list_657E            ; 58F4
        FDB    col_list_657E            ; 58F6
        FDB    col_list_657E            ; 58F8
        FDB    col_list_657E            ; 58FA
        FDB    col_list_657E            ; 58FC
        FDB    col_list_657E            ; 58FE
        FDB    col_list_657E            ; 5900
        FDB    col_list_657E            ; 5902
        FDB    col_list_657E            ; 5904
        FDB    col_list_657E            ; 5906
        FDB    col_list_657E            ; 5908
        FDB    col_list_657E            ; 590A
        FDB    col_list_657E            ; 590C
        FDB    col_list_657E            ; 590E
        FDB    col_list_657E            ; 5910
        FDB    col_list_657E            ; 5912
        FDB    col_list_657E            ; 5914
        FDB    col_list_657E            ; 5916
        FDB    col_list_657E            ; 5918
        FDB    col_list_657A            ; 591A
        FDB    col_list_657A            ; 591C
        FDB    col_list_657A            ; 591E
        FDB    col_list_657A            ; 5920
        FDB    col_list_657A            ; 5922
        FDB    col_list_657A            ; 5924
        FDB    col_list_657A            ; 5926
        FDB    col_list_657A            ; 5928
        FDB    col_list_657A            ; 592A
        FDB    col_list_657A            ; 592C
        FDB    col_list_657A            ; 592E
        FDB    col_list_657A            ; 5930
        FDB    col_list_6574            ; 5932

* X 0880-08FF, Y+height 0100-01FF
col_grid_5934
        FDB    col_list_6596            ; 5934
        FDB    col_list_6596            ; 5936
        FDB    col_list_6596            ; 5938
        FDB    col_list_6596            ; 593A
        FDB    col_list_6596            ; 593C
        FDB    col_list_6596            ; 593E
        FDB    col_list_6596            ; 5940
        FDB    col_list_6596            ; 5942
        FDB    col_list_6596            ; 5944
        FDB    col_list_6596            ; 5946
        FDB    col_list_6596            ; 5948
        FDB    col_list_6596            ; 594A
        FDB    col_list_6596            ; 594C
        FDB    col_list_6596            ; 594E
        FDB    col_list_6596            ; 5950
        FDB    col_list_6596            ; 5952
        FDB    col_list_6596            ; 5954
        FDB    col_list_6596            ; 5956
        FDB    col_list_6596            ; 5958
        FDB    col_list_6592            ; 595A
        FDB    col_list_6592            ; 595C
        FDB    col_list_6592            ; 595E
        FDB    col_list_6592            ; 5960
        FDB    col_list_6592            ; 5962
        FDB    col_list_6592            ; 5964
        FDB    col_list_6592            ; 5966
        FDB    col_list_6592            ; 5968
        FDB    col_list_658C            ; 596A
        FDB    col_list_658C            ; 596C
        FDB    col_list_658C            ; 596E
        FDB    col_list_658C            ; 5970
        FDB    col_list_6584            ; 5972

* X 0900-097F, Y+height 0100-01FF
col_grid_5974
        FDB    col_list_65AA            ; 5974
        FDB    col_list_65AA            ; 5976
        FDB    col_list_65AA            ; 5978
        FDB    col_list_65AA            ; 597A
        FDB    col_list_65AA            ; 597C
        FDB    col_list_65AA            ; 597E
        FDB    col_list_65AA            ; 5980
        FDB    col_list_65AA            ; 5982
        FDB    col_list_65AA            ; 5984
        FDB    col_list_65AA            ; 5986
        FDB    col_list_65AA            ; 5988
        FDB    col_list_65AA            ; 598A
        FDB    col_list_65AA            ; 598C
        FDB    col_list_65AA            ; 598E
        FDB    col_list_65AA            ; 5990
        FDB    col_list_65AA            ; 5992
        FDB    col_list_65AA            ; 5994
        FDB    col_list_65AA            ; 5996
        FDB    col_list_65AA            ; 5998
        FDB    col_list_65A6            ; 599A
        FDB    col_list_65A6            ; 599C
        FDB    col_list_65A6            ; 599E
        FDB    col_list_65A6            ; 59A0
        FDB    col_list_65A6            ; 59A2
        FDB    col_list_65A6            ; 59A4
        FDB    col_list_65A6            ; 59A6
        FDB    col_list_65A6            ; 59A8
        FDB    col_list_65A0            ; 59AA
        FDB    col_list_65A0            ; 59AC
        FDB    col_list_659C            ; 59AE
        FDB    col_list_659C            ; 59B0
        FDB    col_list_659C            ; 59B2

* X 0980-09FF, Y+height 0100-01FF
col_grid_59B4
        FDB    col_list_65BE            ; 59B4
        FDB    col_list_65BE            ; 59B6
        FDB    col_list_65BE            ; 59B8
        FDB    col_list_65BE            ; 59BA
        FDB    col_list_65BE            ; 59BC
        FDB    col_list_65BE            ; 59BE
        FDB    col_list_65BE            ; 59C0
        FDB    col_list_65BE            ; 59C2
        FDB    col_list_65BE            ; 59C4
        FDB    col_list_65BE            ; 59C6
        FDB    col_list_65BE            ; 59C8
        FDB    col_list_65BE            ; 59CA
        FDB    col_list_65BE            ; 59CC
        FDB    col_list_65BE            ; 59CE
        FDB    col_list_65BE            ; 59D0
        FDB    col_list_65BE            ; 59D2
        FDB    col_list_65BE            ; 59D4
        FDB    col_list_65BE            ; 59D6
        FDB    col_list_65BE            ; 59D8
        FDB    col_list_65BA            ; 59DA
        FDB    col_list_65BA            ; 59DC
        FDB    col_list_65BA            ; 59DE
        FDB    col_list_65BA            ; 59E0
        FDB    col_list_65BA            ; 59E2
        FDB    col_list_65BA            ; 59E4
        FDB    col_list_65BA            ; 59E6
        FDB    col_list_65BA            ; 59E8
        FDB    col_list_65B4            ; 59EA
        FDB    col_list_65B4            ; 59EC
        FDB    col_list_65B0            ; 59EE
        FDB    col_list_65B0            ; 59F0
        FDB    col_list_65B0            ; 59F2

* X 0900-097F, Y+height 0200-02FF
col_grid_59F4
        FDB    col_list_65C4            ; 59F4
        FDB    col_list_65C4            ; 59F6
        FDB    col_list_65C4            ; 59F8
        FDB    col_list_65C4            ; 59FA
        FDB    col_list_65C4            ; 59FC
        FDB    col_list_65C4            ; 59FE
        FDB    col_list_65C4            ; 5A00
        FDB    col_list_65C4            ; 5A02
        FDB    col_list_65C4            ; 5A04
        FDB    col_list_65C4            ; 5A06
        FDB    col_list_65C4            ; 5A08
        FDB    col_list_65C4            ; 5A0A
        FDB    col_list_65C4            ; 5A0C
        FDB    col_list_65C4            ; 5A0E
        FDB    col_list_65C4            ; 5A10
        FDB    col_list_65C4            ; 5A12
        FDB    col_list_65C4            ; 5A14
        FDB    col_list_65C4            ; 5A16
        FDB    col_list_65C4            ; 5A18
        FDB    col_list_65C4            ; 5A1A
        FDB    col_list_65C4            ; 5A1C
        FDB    col_list_65C4            ; 5A1E
        FDB    col_list_65C4            ; 5A20
        FDB    col_list_65C4            ; 5A22
        FDB    col_list_65C4            ; 5A24
        FDB    col_list_65C4            ; 5A26
        FDB    col_list_65C4            ; 5A28
        FDB    col_list_65C4            ; 5A2A
        FDB    col_list_65C4            ; 5A2C
        FDB    col_list_65C4            ; 5A2E
        FDB    col_list_65C4            ; 5A30
        FDB    col_list_65C4            ; 5A32

* X 0980-09FF, Y+height 0200-02FF
col_grid_5A34
        FDB    col_list_65C4            ; 5A34
        FDB    col_list_65C4            ; 5A36
        FDB    col_list_65C4            ; 5A38
        FDB    col_list_65C4            ; 5A3A
        FDB    col_list_65C4            ; 5A3C
        FDB    col_list_65C4            ; 5A3E
        FDB    col_list_65C4            ; 5A40
        FDB    col_list_65C4            ; 5A42
        FDB    col_list_65C4            ; 5A44
        FDB    col_list_65C4            ; 5A46
        FDB    col_list_65C4            ; 5A48
        FDB    col_list_65C4            ; 5A4A
        FDB    col_list_65C4            ; 5A4C
        FDB    col_list_65C4            ; 5A4E
        FDB    col_list_65C4            ; 5A50
        FDB    col_list_65C4            ; 5A52
        FDB    col_list_65C4            ; 5A54
        FDB    col_list_65C4            ; 5A56
        FDB    col_list_65C4            ; 5A58
        FDB    col_list_65C4            ; 5A5A
        FDB    col_list_65C4            ; 5A5C
        FDB    col_list_65C4            ; 5A5E
        FDB    col_list_65C4            ; 5A60
        FDB    col_list_65C4            ; 5A62
        FDB    col_list_65C4            ; 5A64
        FDB    col_list_65C4            ; 5A66
        FDB    col_list_65C4            ; 5A68
        FDB    col_list_65C4            ; 5A6A
        FDB    col_list_65C4            ; 5A6C
        FDB    col_list_65C4            ; 5A6E
        FDB    col_list_65C4            ; 5A70
        FDB    col_list_65C4            ; 5A72

* X 0A00-0A7F, Y+height 0100-01FF
col_grid_5A74
        FDB    col_list_65D6            ; 5A74
        FDB    col_list_65D6            ; 5A76
        FDB    col_list_65D6            ; 5A78
        FDB    col_list_65D6            ; 5A7A
        FDB    col_list_65D6            ; 5A7C
        FDB    col_list_65D6            ; 5A7E
        FDB    col_list_65D6            ; 5A80
        FDB    col_list_65D6            ; 5A82
        FDB    col_list_65D6            ; 5A84
        FDB    col_list_65D6            ; 5A86
        FDB    col_list_65D6            ; 5A88
        FDB    col_list_65D6            ; 5A8A
        FDB    col_list_65D6            ; 5A8C
        FDB    col_list_65D6            ; 5A8E
        FDB    col_list_65D6            ; 5A90
        FDB    col_list_65D6            ; 5A92
        FDB    col_list_65D6            ; 5A94
        FDB    col_list_65D6            ; 5A96
        FDB    col_list_65D6            ; 5A98
        FDB    col_list_65D2            ; 5A9A
        FDB    col_list_65D2            ; 5A9C
        FDB    col_list_65D2            ; 5A9E
        FDB    col_list_65D2            ; 5AA0
        FDB    col_list_65D2            ; 5AA2
        FDB    col_list_65D2            ; 5AA4
        FDB    col_list_65D2            ; 5AA6
        FDB    col_list_65D2            ; 5AA8
        FDB    col_list_65CC            ; 5AAA
        FDB    col_list_65CC            ; 5AAC
        FDB    col_list_65C8            ; 5AAE
        FDB    col_list_65C8            ; 5AB0
        FDB    col_list_65C8            ; 5AB2

* X 0A80-0AFF, Y+height 0100-01FF
col_grid_5AB4
        FDB    col_list_65EA            ; 5AB4
        FDB    col_list_65EA            ; 5AB6
        FDB    col_list_65EA            ; 5AB8
        FDB    col_list_65EA            ; 5ABA
        FDB    col_list_65EA            ; 5ABC
        FDB    col_list_65EA            ; 5ABE
        FDB    col_list_65EA            ; 5AC0
        FDB    col_list_65EA            ; 5AC2
        FDB    col_list_65EA            ; 5AC4
        FDB    col_list_65EA            ; 5AC6
        FDB    col_list_65EA            ; 5AC8
        FDB    col_list_65EA            ; 5ACA
        FDB    col_list_65EA            ; 5ACC
        FDB    col_list_65EA            ; 5ACE
        FDB    col_list_65EA            ; 5AD0
        FDB    col_list_65EA            ; 5AD2
        FDB    col_list_65EA            ; 5AD4
        FDB    col_list_65EA            ; 5AD6
        FDB    col_list_65EA            ; 5AD8
        FDB    col_list_65E6            ; 5ADA
        FDB    col_list_65E6            ; 5ADC
        FDB    col_list_65E6            ; 5ADE
        FDB    col_list_65E6            ; 5AE0
        FDB    col_list_65E6            ; 5AE2
        FDB    col_list_65E6            ; 5AE4
        FDB    col_list_65E6            ; 5AE6
        FDB    col_list_65E6            ; 5AE8
        FDB    col_list_65E0            ; 5AEA
        FDB    col_list_65E0            ; 5AEC
        FDB    col_list_65DC            ; 5AEE
        FDB    col_list_65DC            ; 5AF0
        FDB    col_list_65DC            ; 5AF2

* X 0A00-0A7F, Y+height 0200-02FF
col_grid_5AF4
        FDB    col_list_65F0            ; 5AF4
        FDB    col_list_65F0            ; 5AF6
        FDB    col_list_65F0            ; 5AF8
        FDB    col_list_65F0            ; 5AFA
        FDB    col_list_65F0            ; 5AFC
        FDB    col_list_65F0            ; 5AFE
        FDB    col_list_65F0            ; 5B00
        FDB    col_list_65F0            ; 5B02
        FDB    col_list_65F0            ; 5B04
        FDB    col_list_65F0            ; 5B06
        FDB    col_list_65F0            ; 5B08
        FDB    col_list_65F0            ; 5B0A
        FDB    col_list_65F0            ; 5B0C
        FDB    col_list_65F0            ; 5B0E
        FDB    col_list_65F0            ; 5B10
        FDB    col_list_65F0            ; 5B12
        FDB    col_list_65F0            ; 5B14
        FDB    col_list_65F0            ; 5B16
        FDB    col_list_65F0            ; 5B18
        FDB    col_list_65F0            ; 5B1A
        FDB    col_list_65F0            ; 5B1C
        FDB    col_list_65F0            ; 5B1E
        FDB    col_list_65F0            ; 5B20
        FDB    col_list_65F0            ; 5B22
        FDB    col_list_65F0            ; 5B24
        FDB    col_list_65F0            ; 5B26
        FDB    col_list_65F0            ; 5B28
        FDB    col_list_65F0            ; 5B2A
        FDB    col_list_65F0            ; 5B2C
        FDB    col_list_65F0            ; 5B2E
        FDB    col_list_65F0            ; 5B30
        FDB    col_list_65F0            ; 5B32

* X 0A80-0AFF, Y+height 0200-02FF
col_grid_5B34
        FDB    col_list_65F4            ; 5B34
        FDB    col_list_65F4            ; 5B36
        FDB    col_list_65F4            ; 5B38
        FDB    col_list_65F4            ; 5B3A
        FDB    col_list_65F4            ; 5B3C
        FDB    col_list_65F4            ; 5B3E
        FDB    col_list_65F4            ; 5B40
        FDB    col_list_65F4            ; 5B42
        FDB    col_list_65F4            ; 5B44
        FDB    col_list_65F4            ; 5B46
        FDB    col_list_65F4            ; 5B48
        FDB    col_list_65F4            ; 5B4A
        FDB    col_list_65F4            ; 5B4C
        FDB    col_list_65F4            ; 5B4E
        FDB    col_list_65F4            ; 5B50
        FDB    col_list_65F4            ; 5B52
        FDB    col_list_65F4            ; 5B54
        FDB    col_list_65F4            ; 5B56
        FDB    col_list_65F4            ; 5B58
        FDB    col_list_65F4            ; 5B5A
        FDB    col_list_65F4            ; 5B5C
        FDB    col_list_65F4            ; 5B5E
        FDB    col_list_65F4            ; 5B60
        FDB    col_list_65F4            ; 5B62
        FDB    col_list_65F4            ; 5B64
        FDB    col_list_65F4            ; 5B66
        FDB    col_list_65F4            ; 5B68
        FDB    col_list_65F4            ; 5B6A
        FDB    col_list_65F4            ; 5B6C
        FDB    col_list_65F4            ; 5B6E
        FDB    col_list_65F4            ; 5B70
        FDB    col_list_65F4            ; 5B72

* X 0B00-0B7F, Y+height 0100-01FF
col_grid_5B74
        FDB    col_list_6626            ; 5B74
        FDB    col_list_6626            ; 5B76
        FDB    col_list_6626            ; 5B78
        FDB    col_list_6626            ; 5B7A
        FDB    col_list_6626            ; 5B7C
        FDB    col_list_6626            ; 5B7E
        FDB    col_list_6626            ; 5B80
        FDB    col_list_6626            ; 5B82
        FDB    col_list_6626            ; 5B84
        FDB    col_list_6626            ; 5B86
        FDB    col_list_6626            ; 5B88
        FDB    col_list_6626            ; 5B8A
        FDB    col_list_6626            ; 5B8C
        FDB    col_list_6626            ; 5B8E
        FDB    col_list_6626            ; 5B90
        FDB    col_list_6626            ; 5B92
        FDB    col_list_6626            ; 5B94
        FDB    col_list_6626            ; 5B96
        FDB    col_list_6626            ; 5B98
        FDB    col_list_6622            ; 5B9A
        FDB    col_list_6622            ; 5B9C
        FDB    col_list_6622            ; 5B9E
        FDB    col_list_6622            ; 5BA0
        FDB    col_list_6622            ; 5BA2
        FDB    col_list_6622            ; 5BA4
        FDB    col_list_661A            ; 5BA6
        FDB    col_list_661A            ; 5BA8
        FDB    col_list_660C            ; 5BAA
        FDB    col_list_660C            ; 5BAC
        FDB    col_list_6600            ; 5BAE
        FDB    col_list_6600            ; 5BB0
        FDB    col_list_65F8            ; 5BB2

* X 0B80-0BFF, Y+height 0100-01FF
col_grid_5BB4
        FDB    col_list_6656            ; 5BB4
        FDB    col_list_6656            ; 5BB6
        FDB    col_list_6656            ; 5BB8
        FDB    col_list_6656            ; 5BBA
        FDB    col_list_6656            ; 5BBC
        FDB    col_list_6656            ; 5BBE
        FDB    col_list_6656            ; 5BC0
        FDB    col_list_6656            ; 5BC2
        FDB    col_list_6656            ; 5BC4
        FDB    col_list_6656            ; 5BC6
        FDB    col_list_6656            ; 5BC8
        FDB    col_list_6656            ; 5BCA
        FDB    col_list_6656            ; 5BCC
        FDB    col_list_6656            ; 5BCE
        FDB    col_list_6656            ; 5BD0
        FDB    col_list_6656            ; 5BD2
        FDB    col_list_6656            ; 5BD4
        FDB    col_list_6656            ; 5BD6
        FDB    col_list_6656            ; 5BD8
        FDB    col_list_6650            ; 5BDA
        FDB    col_list_6650            ; 5BDC
        FDB    col_list_664A            ; 5BDE
        FDB    col_list_664A            ; 5BE0
        FDB    col_list_664A            ; 5BE2
        FDB    col_list_664A            ; 5BE4
        FDB    col_list_6644            ; 5BE6
        FDB    col_list_6644            ; 5BE8
        FDB    col_list_663A            ; 5BEA
        FDB    col_list_663A            ; 5BEC
        FDB    col_list_6632            ; 5BEE
        FDB    col_list_6632            ; 5BF0
        FDB    col_list_662C            ; 5BF2

* X 0B00-0B7F, Y+height 0200-02FF
col_grid_5BF4
        FDB    col_list_6662            ; 5BF4
        FDB    col_list_665E            ; 5BF6
        FDB    col_list_665E            ; 5BF8
        FDB    col_list_665E            ; 5BFA
        FDB    col_list_665E            ; 5BFC
        FDB    col_list_665E            ; 5BFE
        FDB    col_list_665E            ; 5C00
        FDB    col_list_665E            ; 5C02
        FDB    col_list_665E            ; 5C04
        FDB    col_list_665E            ; 5C06
        FDB    col_list_665E            ; 5C08
        FDB    col_list_665E            ; 5C0A
        FDB    col_list_665E            ; 5C0C
        FDB    col_list_665E            ; 5C0E
        FDB    col_list_665E            ; 5C10
        FDB    col_list_665E            ; 5C12
        FDB    col_list_665E            ; 5C14
        FDB    col_list_665E            ; 5C16
        FDB    col_list_665E            ; 5C18
        FDB    col_list_665E            ; 5C1A
        FDB    col_list_665E            ; 5C1C
        FDB    col_list_665E            ; 5C1E
        FDB    col_list_665E            ; 5C20
        FDB    col_list_665E            ; 5C22
        FDB    col_list_665E            ; 5C24
        FDB    col_list_665E            ; 5C26
        FDB    col_list_665E            ; 5C28
        FDB    col_list_665E            ; 5C2A
        FDB    col_list_665E            ; 5C2C
        FDB    col_list_665E            ; 5C2E
        FDB    col_list_665E            ; 5C30
        FDB    col_list_665E            ; 5C32

* X 0B80-0BFF, Y+height 0200-02FF
col_grid_5C34
        FDB    col_list_666C            ; 5C34
        FDB    col_list_666A            ; 5C36
        FDB    col_list_666A            ; 5C38
        FDB    col_list_666A            ; 5C3A
        FDB    col_list_666A            ; 5C3C
        FDB    col_list_666A            ; 5C3E
        FDB    col_list_666A            ; 5C40
        FDB    col_list_666A            ; 5C42
        FDB    col_list_666A            ; 5C44
        FDB    col_list_666A            ; 5C46
        FDB    col_list_666A            ; 5C48
        FDB    col_list_666A            ; 5C4A
        FDB    col_list_666A            ; 5C4C
        FDB    col_list_666A            ; 5C4E
        FDB    col_list_666A            ; 5C50
        FDB    col_list_666A            ; 5C52
        FDB    col_list_666A            ; 5C54
        FDB    col_list_666A            ; 5C56
        FDB    col_list_666A            ; 5C58
        FDB    col_list_666A            ; 5C5A
        FDB    col_list_666A            ; 5C5C
        FDB    col_list_666A            ; 5C5E
        FDB    col_list_666A            ; 5C60
        FDB    col_list_666A            ; 5C62
        FDB    col_list_666A            ; 5C64
        FDB    col_list_666A            ; 5C66
        FDB    col_list_666A            ; 5C68
        FDB    col_list_666A            ; 5C6A
        FDB    col_list_666A            ; 5C6C
        FDB    col_list_666A            ; 5C6E
        FDB    col_list_666A            ; 5C70
        FDB    col_list_666A            ; 5C72

* X 0C00-0C7F, Y+height 0100-01FF
col_grid_5C74
        FDB    col_list_66B0            ; 5C74
        FDB    col_list_66B0            ; 5C76
        FDB    col_list_66B0            ; 5C78
        FDB    col_list_66B0            ; 5C7A
        FDB    col_list_66B0            ; 5C7C
        FDB    col_list_66B0            ; 5C7E
        FDB    col_list_66B0            ; 5C80
        FDB    col_list_66B0            ; 5C82
        FDB    col_list_66B0            ; 5C84
        FDB    col_list_66B0            ; 5C86
        FDB    col_list_66B0            ; 5C88
        FDB    col_list_66B0            ; 5C8A
        FDB    col_list_66B0            ; 5C8C
        FDB    col_list_66B0            ; 5C8E
        FDB    col_list_66B0            ; 5C90
        FDB    col_list_66B0            ; 5C92
        FDB    col_list_66B0            ; 5C94
        FDB    col_list_66B0            ; 5C96
        FDB    col_list_66B0            ; 5C98
        FDB    col_list_66AA            ; 5C9A
        FDB    col_list_66AA            ; 5C9C
        FDB    col_list_66A4            ; 5C9E
        FDB    col_list_669A            ; 5CA0
        FDB    col_list_669A            ; 5CA2
        FDB    col_list_6692            ; 5CA4
        FDB    col_list_6688            ; 5CA6
        FDB    col_list_6680            ; 5CA8
        FDB    col_list_6678            ; 5CAA
        FDB    col_list_6678            ; 5CAC
        FDB    col_list_6672            ; 5CAE
        FDB    col_list_6672            ; 5CB0
        FDB    col_list_6672            ; 5CB2

* X 0C80-0CFF, Y+height 0100-01FF
col_grid_5CB4
        FDB    col_list_66C8            ; 5CB4
        FDB    col_list_66C8            ; 5CB6
        FDB    col_list_66C8            ; 5CB8
        FDB    col_list_66C8            ; 5CBA
        FDB    col_list_66C8            ; 5CBC
        FDB    col_list_66C8            ; 5CBE
        FDB    col_list_66C8            ; 5CC0
        FDB    col_list_66C8            ; 5CC2
        FDB    col_list_66C8            ; 5CC4
        FDB    col_list_66C8            ; 5CC6
        FDB    col_list_66C8            ; 5CC8
        FDB    col_list_66C8            ; 5CCA
        FDB    col_list_66C8            ; 5CCC
        FDB    col_list_66C8            ; 5CCE
        FDB    col_list_66C8            ; 5CD0
        FDB    col_list_66C8            ; 5CD2
        FDB    col_list_66C8            ; 5CD4
        FDB    col_list_66C8            ; 5CD6
        FDB    col_list_66C8            ; 5CD8
        FDB    col_list_66C8            ; 5CDA
        FDB    col_list_66C8            ; 5CDC
        FDB    col_list_66C8            ; 5CDE
        FDB    col_list_66C2            ; 5CE0
        FDB    col_list_66BC            ; 5CE2
        FDB    col_list_66BC            ; 5CE4
        FDB    col_list_66BC            ; 5CE6
        FDB    col_list_66BC            ; 5CE8
        FDB    col_list_66B8            ; 5CEA
        FDB    col_list_66B8            ; 5CEC
        FDB    col_list_66B8            ; 5CEE
        FDB    col_list_66B8            ; 5CF0
        FDB    col_list_66B8            ; 5CF2

* X 0C00-0C7F, Y+height 0200-02FF
col_grid_5CF4
        FDB    col_list_66CC            ; 5CF4
        FDB    col_list_66CC            ; 5CF6
        FDB    col_list_66CC            ; 5CF8
        FDB    col_list_66CC            ; 5CFA
        FDB    col_list_66CC            ; 5CFC
        FDB    col_list_66CC            ; 5CFE
        FDB    col_list_66CC            ; 5D00
        FDB    col_list_66CC            ; 5D02
        FDB    col_list_66CC            ; 5D04
        FDB    col_list_66CC            ; 5D06
        FDB    col_list_66CC            ; 5D08
        FDB    col_list_66CC            ; 5D0A
        FDB    col_list_66CC            ; 5D0C
        FDB    col_list_66CC            ; 5D0E
        FDB    col_list_66CC            ; 5D10
        FDB    col_list_66CC            ; 5D12
        FDB    col_list_66CC            ; 5D14
        FDB    col_list_66CC            ; 5D16
        FDB    col_list_66CC            ; 5D18
        FDB    col_list_66CC            ; 5D1A
        FDB    col_list_66CC            ; 5D1C
        FDB    col_list_66CC            ; 5D1E
        FDB    col_list_66CC            ; 5D20
        FDB    col_list_66CC            ; 5D22
        FDB    col_list_66CC            ; 5D24
        FDB    col_list_66CC            ; 5D26
        FDB    col_list_66CC            ; 5D28
        FDB    col_list_66CC            ; 5D2A
        FDB    col_list_66CC            ; 5D2C
        FDB    col_list_66CC            ; 5D2E
        FDB    col_list_66CC            ; 5D30
        FDB    col_list_66CC            ; 5D32

* X 0C80-0CFF, Y+height 0200-02FF
col_grid_5D34
        FDB    col_list_66D2            ; 5D34
        FDB    col_list_66D2            ; 5D36
        FDB    col_list_66D2            ; 5D38
        FDB    col_list_66D2            ; 5D3A
        FDB    col_list_66D2            ; 5D3C
        FDB    col_list_66D2            ; 5D3E
        FDB    col_list_66D2            ; 5D40
        FDB    col_list_66D2            ; 5D42
        FDB    col_list_66D2            ; 5D44
        FDB    col_list_66D2            ; 5D46
        FDB    col_list_66D2            ; 5D48
        FDB    col_list_66D2            ; 5D4A
        FDB    col_list_66D2            ; 5D4C
        FDB    col_list_66D2            ; 5D4E
        FDB    col_list_66D2            ; 5D50
        FDB    col_list_66D2            ; 5D52
        FDB    col_list_66D2            ; 5D54
        FDB    col_list_66D2            ; 5D56
        FDB    col_list_66D2            ; 5D58
        FDB    col_list_66D2            ; 5D5A
        FDB    col_list_66D2            ; 5D5C
        FDB    col_list_66D2            ; 5D5E
        FDB    col_list_66D2            ; 5D60
        FDB    col_list_66D2            ; 5D62
        FDB    col_list_66D2            ; 5D64
        FDB    col_list_66D2            ; 5D66
        FDB    col_list_66D2            ; 5D68
        FDB    col_list_66D2            ; 5D6A
        FDB    col_list_66D2            ; 5D6C
        FDB    col_list_66D2            ; 5D6E
        FDB    col_list_66D2            ; 5D70
        FDB    col_list_66D2            ; 5D72

* X 0D00-0D7F, Y+height 0200-02FF
col_grid_5D74
        FDB    col_list_66D6            ; 5D74
        FDB    col_list_66D6            ; 5D76
        FDB    col_list_66D6            ; 5D78
        FDB    col_list_66D6            ; 5D7A
        FDB    col_list_66D6            ; 5D7C
        FDB    col_list_66D6            ; 5D7E
        FDB    col_list_66D6            ; 5D80
        FDB    col_list_66D6            ; 5D82
        FDB    col_list_66D6            ; 5D84
        FDB    col_list_66D6            ; 5D86
        FDB    col_list_66D6            ; 5D88
        FDB    col_list_66D6            ; 5D8A
        FDB    col_list_66D6            ; 5D8C
        FDB    col_list_66D6            ; 5D8E
        FDB    col_list_66D6            ; 5D90
        FDB    col_list_66D6            ; 5D92
        FDB    col_list_66D6            ; 5D94
        FDB    col_list_66D6            ; 5D96
        FDB    col_list_66D6            ; 5D98
        FDB    col_list_66D6            ; 5D9A
        FDB    col_list_66D6            ; 5D9C
        FDB    col_list_66D6            ; 5D9E
        FDB    col_list_66D6            ; 5DA0
        FDB    col_list_66D6            ; 5DA2
        FDB    col_list_66D6            ; 5DA4
        FDB    col_list_66D6            ; 5DA6
        FDB    col_list_66D6            ; 5DA8
        FDB    col_list_66D6            ; 5DAA
        FDB    col_list_66D6            ; 5DAC
        FDB    col_list_66D6            ; 5DAE
        FDB    col_list_66D6            ; 5DB0
        FDB    col_list_66D6            ; 5DB2

* X 0D80-0DFF, Y+height 0200-02FF
col_grid_5DB4
        FDB    col_list_66D6            ; 5DB4
        FDB    col_list_66D6            ; 5DB6
        FDB    col_list_66D6            ; 5DB8
        FDB    col_list_66D6            ; 5DBA
        FDB    col_list_66D6            ; 5DBC
        FDB    col_list_66D6            ; 5DBE
        FDB    col_list_66D6            ; 5DC0
        FDB    col_list_66D6            ; 5DC2
        FDB    col_list_66D6            ; 5DC4
        FDB    col_list_66D6            ; 5DC6
        FDB    col_list_66D6            ; 5DC8
        FDB    col_list_66D6            ; 5DCA
        FDB    col_list_66D6            ; 5DCC
        FDB    col_list_66D6            ; 5DCE
        FDB    col_list_66D6            ; 5DD0
        FDB    col_list_66D6            ; 5DD2
        FDB    col_list_66D6            ; 5DD4
        FDB    col_list_66D6            ; 5DD6
        FDB    col_list_66D6            ; 5DD8
        FDB    col_list_66D6            ; 5DDA
        FDB    col_list_66D6            ; 5DDC
        FDB    col_list_66D6            ; 5DDE
        FDB    col_list_66D6            ; 5DE0
        FDB    col_list_66D6            ; 5DE2
        FDB    col_list_66D6            ; 5DE4
        FDB    col_list_66D6            ; 5DE6
        FDB    col_list_66D6            ; 5DE8
        FDB    col_list_66D6            ; 5DEA
        FDB    col_list_66D6            ; 5DEC
        FDB    col_list_66D6            ; 5DEE
        FDB    col_list_66D6            ; 5DF0
        FDB    col_list_66D6            ; 5DF2

* X 0D00-0D7F, Y+height 0100-01FF
col_grid_5DF4
        FDB    col_list_6706            ; 5DF4
        FDB    col_list_6706            ; 5DF6
        FDB    col_list_6706            ; 5DF8
        FDB    col_list_6706            ; 5DFA
        FDB    col_list_6706            ; 5DFC
        FDB    col_list_6706            ; 5DFE
        FDB    col_list_6706            ; 5E00
        FDB    col_list_6706            ; 5E02
        FDB    col_list_6706            ; 5E04
        FDB    col_list_6706            ; 5E06
        FDB    col_list_6706            ; 5E08
        FDB    col_list_6706            ; 5E0A
        FDB    col_list_6706            ; 5E0C
        FDB    col_list_6706            ; 5E0E
        FDB    col_list_6706            ; 5E10
        FDB    col_list_6706            ; 5E12
        FDB    col_list_6706            ; 5E14
        FDB    col_list_6706            ; 5E16
        FDB    col_list_6706            ; 5E18
        FDB    col_list_6706            ; 5E1A
        FDB    col_list_6700            ; 5E1C
        FDB    col_list_66F8            ; 5E1E
        FDB    col_list_66EC            ; 5E20
        FDB    col_list_66EC            ; 5E22
        FDB    col_list_66E4            ; 5E24
        FDB    col_list_66E4            ; 5E26
        FDB    col_list_66DE            ; 5E28
        FDB    col_list_66DA            ; 5E2A
        FDB    col_list_66DA            ; 5E2C
        FDB    col_list_66DA            ; 5E2E
        FDB    col_list_66DA            ; 5E30
        FDB    col_list_66DA            ; 5E32

* X 0D80-0DFF, Y+height 0100-01FF
col_grid_5E34
        FDB    col_list_6726            ; 5E34
        FDB    col_list_6726            ; 5E36
        FDB    col_list_6726            ; 5E38
        FDB    col_list_6726            ; 5E3A
        FDB    col_list_6726            ; 5E3C
        FDB    col_list_6726            ; 5E3E
        FDB    col_list_6726            ; 5E40
        FDB    col_list_6726            ; 5E42
        FDB    col_list_6726            ; 5E44
        FDB    col_list_6726            ; 5E46
        FDB    col_list_6726            ; 5E48
        FDB    col_list_6726            ; 5E4A
        FDB    col_list_6726            ; 5E4C
        FDB    col_list_6726            ; 5E4E
        FDB    col_list_6726            ; 5E50
        FDB    col_list_6726            ; 5E52
        FDB    col_list_6726            ; 5E54
        FDB    col_list_6726            ; 5E56
        FDB    col_list_6726            ; 5E58
        FDB    col_list_6722            ; 5E5A
        FDB    col_list_6722            ; 5E5C
        FDB    col_list_6722            ; 5E5E
        FDB    col_list_671C            ; 5E60
        FDB    col_list_671C            ; 5E62
        FDB    col_list_6718            ; 5E64
        FDB    col_list_6712            ; 5E66
        FDB    col_list_6712            ; 5E68
        FDB    col_list_670E            ; 5E6A
        FDB    col_list_670E            ; 5E6C
        FDB    col_list_670E            ; 5E6E
        FDB    col_list_670E            ; 5E70
        FDB    col_list_670E            ; 5E72

* X 0E00-0E7F, Y+height 0100-01FF
col_grid_5E74
        FDB    col_list_674C            ; 5E74
        FDB    col_list_674C            ; 5E76
        FDB    col_list_674C            ; 5E78
        FDB    col_list_674C            ; 5E7A
        FDB    col_list_674C            ; 5E7C
        FDB    col_list_674C            ; 5E7E
        FDB    col_list_674C            ; 5E80
        FDB    col_list_674C            ; 5E82
        FDB    col_list_674C            ; 5E84
        FDB    col_list_674C            ; 5E86
        FDB    col_list_674C            ; 5E88
        FDB    col_list_674C            ; 5E8A
        FDB    col_list_674C            ; 5E8C
        FDB    col_list_674C            ; 5E8E
        FDB    col_list_674C            ; 5E90
        FDB    col_list_674C            ; 5E92
        FDB    col_list_674C            ; 5E94
        FDB    col_list_674C            ; 5E96
        FDB    col_list_674C            ; 5E98
        FDB    col_list_6746            ; 5E9A
        FDB    col_list_6746            ; 5E9C
        FDB    col_list_6742            ; 5E9E
        FDB    col_list_6742            ; 5EA0
        FDB    col_list_673A            ; 5EA2
        FDB    col_list_673A            ; 5EA4
        FDB    col_list_6732            ; 5EA6
        FDB    col_list_6732            ; 5EA8
        FDB    col_list_672C            ; 5EAA
        FDB    col_list_672C            ; 5EAC
        FDB    col_list_672C            ; 5EAE
        FDB    col_list_672C            ; 5EB0
        FDB    col_list_672C            ; 5EB2

* X 0E80-0EFF, Y+height 0100-01FF
col_grid_5EB4
        FDB    col_list_677A            ; 5EB4
        FDB    col_list_677A            ; 5EB6
        FDB    col_list_677A            ; 5EB8
        FDB    col_list_677A            ; 5EBA
        FDB    col_list_677A            ; 5EBC
        FDB    col_list_677A            ; 5EBE
        FDB    col_list_677A            ; 5EC0
        FDB    col_list_677A            ; 5EC2
        FDB    col_list_677A            ; 5EC4
        FDB    col_list_677A            ; 5EC6
        FDB    col_list_677A            ; 5EC8
        FDB    col_list_677A            ; 5ECA
        FDB    col_list_677A            ; 5ECC
        FDB    col_list_677A            ; 5ECE
        FDB    col_list_677A            ; 5ED0
        FDB    col_list_677A            ; 5ED2
        FDB    col_list_677A            ; 5ED4
        FDB    col_list_677A            ; 5ED6
        FDB    col_list_677A            ; 5ED8
        FDB    col_list_6776            ; 5EDA
        FDB    col_list_6776            ; 5EDC
        FDB    col_list_6770            ; 5EDE
        FDB    col_list_6770            ; 5EE0
        FDB    col_list_6766            ; 5EE2
        FDB    col_list_6766            ; 5EE4
        FDB    col_list_675E            ; 5EE6
        FDB    col_list_675E            ; 5EE8
        FDB    col_list_6758            ; 5EEA
        FDB    col_list_6758            ; 5EEC
        FDB    col_list_6754            ; 5EEE
        FDB    col_list_6754            ; 5EF0
        FDB    col_list_6754            ; 5EF2

* X 0E00-0E7F, Y+height 0200-02FF
col_grid_5EF4
        FDB    col_list_6780            ; 5EF4
        FDB    col_list_6780            ; 5EF6
        FDB    col_list_6780            ; 5EF8
        FDB    col_list_6780            ; 5EFA
        FDB    col_list_6780            ; 5EFC
        FDB    col_list_6780            ; 5EFE
        FDB    col_list_6780            ; 5F00
        FDB    col_list_6780            ; 5F02
        FDB    col_list_6780            ; 5F04
        FDB    col_list_6780            ; 5F06
        FDB    col_list_6780            ; 5F08
        FDB    col_list_6780            ; 5F0A
        FDB    col_list_6780            ; 5F0C
        FDB    col_list_6780            ; 5F0E
        FDB    col_list_6780            ; 5F10
        FDB    col_list_6780            ; 5F12
        FDB    col_list_6780            ; 5F14
        FDB    col_list_6780            ; 5F16
        FDB    col_list_6780            ; 5F18
        FDB    col_list_6780            ; 5F1A
        FDB    col_list_6780            ; 5F1C
        FDB    col_list_6780            ; 5F1E
        FDB    col_list_6780            ; 5F20
        FDB    col_list_6780            ; 5F22
        FDB    col_list_6780            ; 5F24
        FDB    col_list_6780            ; 5F26
        FDB    col_list_6780            ; 5F28
        FDB    col_list_6780            ; 5F2A
        FDB    col_list_6780            ; 5F2C
        FDB    col_list_6780            ; 5F2E
        FDB    col_list_6780            ; 5F30
        FDB    col_list_6780            ; 5F32

* X 0E80-0EFF, Y+height 0200-02FF
col_grid_5F34
        FDB    col_list_6786            ; 5F34
        FDB    col_list_6786            ; 5F36
        FDB    col_list_6786            ; 5F38
        FDB    col_list_6786            ; 5F3A
        FDB    col_list_6786            ; 5F3C
        FDB    col_list_6786            ; 5F3E
        FDB    col_list_6786            ; 5F40
        FDB    col_list_6786            ; 5F42
        FDB    col_list_6786            ; 5F44
        FDB    col_list_6786            ; 5F46
        FDB    col_list_6786            ; 5F48
        FDB    col_list_6786            ; 5F4A
        FDB    col_list_6786            ; 5F4C
        FDB    col_list_6786            ; 5F4E
        FDB    col_list_6786            ; 5F50
        FDB    col_list_6786            ; 5F52
        FDB    col_list_6786            ; 5F54
        FDB    col_list_6786            ; 5F56
        FDB    col_list_6786            ; 5F58
        FDB    col_list_6786            ; 5F5A
        FDB    col_list_6786            ; 5F5C
        FDB    col_list_6786            ; 5F5E
        FDB    col_list_6786            ; 5F60
        FDB    col_list_6786            ; 5F62
        FDB    col_list_6786            ; 5F64
        FDB    col_list_6786            ; 5F66
        FDB    col_list_6786            ; 5F68
        FDB    col_list_6786            ; 5F6A
        FDB    col_list_6786            ; 5F6C
        FDB    col_list_6786            ; 5F6E
        FDB    col_list_6786            ; 5F70
        FDB    col_list_6786            ; 5F72

* X 0F00-0F7F, Y+height 0100-01FF
col_grid_5F74
        FDB    col_list_67A2            ; 5F74
        FDB    col_list_67A2            ; 5F76
        FDB    col_list_67A2            ; 5F78
        FDB    col_list_67A2            ; 5F7A
        FDB    col_list_67A2            ; 5F7C
        FDB    col_list_67A2            ; 5F7E
        FDB    col_list_67A2            ; 5F80
        FDB    col_list_67A2            ; 5F82
        FDB    col_list_67A2            ; 5F84
        FDB    col_list_67A2            ; 5F86
        FDB    col_list_67A2            ; 5F88
        FDB    col_list_67A2            ; 5F8A
        FDB    col_list_67A2            ; 5F8C
        FDB    col_list_67A2            ; 5F8E
        FDB    col_list_67A2            ; 5F90
        FDB    col_list_67A2            ; 5F92
        FDB    col_list_67A2            ; 5F94
        FDB    col_list_67A2            ; 5F96
        FDB    col_list_67A2            ; 5F98
        FDB    col_list_679E            ; 5F9A
        FDB    col_list_679E            ; 5F9C
        FDB    col_list_679E            ; 5F9E
        FDB    col_list_679E            ; 5FA0
        FDB    col_list_6798            ; 5FA2
        FDB    col_list_6798            ; 5FA4
        FDB    col_list_6790            ; 5FA6
        FDB    col_list_6790            ; 5FA8
        FDB    col_list_678A            ; 5FAA
        FDB    col_list_678A            ; 5FAC
        FDB    col_list_678A            ; 5FAE
        FDB    col_list_678A            ; 5FB0
        FDB    col_list_678A            ; 5FB2

* X 0F80-0FFF, Y+height 0100-01FF
col_grid_5FB4
        FDB    col_list_67B6            ; 5FB4
        FDB    col_list_67B6            ; 5FB6
        FDB    col_list_67B6            ; 5FB8
        FDB    col_list_67B6            ; 5FBA
        FDB    col_list_67B6            ; 5FBC
        FDB    col_list_67B6            ; 5FBE
        FDB    col_list_67B6            ; 5FC0
        FDB    col_list_67B6            ; 5FC2
        FDB    col_list_67B6            ; 5FC4
        FDB    col_list_67B6            ; 5FC6
        FDB    col_list_67B6            ; 5FC8
        FDB    col_list_67B6            ; 5FCA
        FDB    col_list_67B6            ; 5FCC
        FDB    col_list_67B6            ; 5FCE
        FDB    col_list_67B6            ; 5FD0
        FDB    col_list_67B6            ; 5FD2
        FDB    col_list_67B6            ; 5FD4
        FDB    col_list_67B6            ; 5FD6
        FDB    col_list_67B6            ; 5FD8
        FDB    col_list_67B2            ; 5FDA
        FDB    col_list_67B2            ; 5FDC
        FDB    col_list_67B2            ; 5FDE
        FDB    col_list_67B2            ; 5FE0
        FDB    col_list_67B2            ; 5FE2
        FDB    col_list_67B2            ; 5FE4
        FDB    col_list_67AC            ; 5FE6
        FDB    col_list_67AC            ; 5FE8
        FDB    col_list_67A8            ; 5FEA
        FDB    col_list_67A8            ; 5FEC
        FDB    col_list_67A8            ; 5FEE
        FDB    col_list_67A8            ; 5FF0
        FDB    col_list_67A8            ; 5FF2

* X 0F00-0F7F, Y+height 0200-02FF
col_grid_5FF4
        FDB    col_list_67BC            ; 5FF4
        FDB    col_list_67BC            ; 5FF6
        FDB    col_list_67BC            ; 5FF8
        FDB    col_list_67BC            ; 5FFA
        FDB    col_list_67BC            ; 5FFC
        FDB    col_list_67BC            ; 5FFE
        FDB    col_list_67BC            ; 6000
        FDB    col_list_67BC            ; 6002
        FDB    col_list_67BC            ; 6004
        FDB    col_list_67BC            ; 6006
        FDB    col_list_67BC            ; 6008
        FDB    col_list_67BC            ; 600A
        FDB    col_list_67BC            ; 600C
        FDB    col_list_67BC            ; 600E
        FDB    col_list_67BC            ; 6010
        FDB    col_list_67BC            ; 6012
        FDB    col_list_67BC            ; 6014
        FDB    col_list_67BC            ; 6016
        FDB    col_list_67BC            ; 6018
        FDB    col_list_67BC            ; 601A
        FDB    col_list_67BC            ; 601C
        FDB    col_list_67BC            ; 601E
        FDB    col_list_67BC            ; 6020
        FDB    col_list_67BC            ; 6022
        FDB    col_list_67BC            ; 6024
        FDB    col_list_67BC            ; 6026
        FDB    col_list_67BC            ; 6028
        FDB    col_list_67BC            ; 602A
        FDB    col_list_67BC            ; 602C
        FDB    col_list_67BC            ; 602E
        FDB    col_list_67BC            ; 6030
        FDB    col_list_67BC            ; 6032

* X 0F80-0FFF, Y+height 0200-02FF
col_grid_6034
        FDB    col_list_67C2            ; 6034
        FDB    col_list_67C2            ; 6036
        FDB    col_list_67C2            ; 6038
        FDB    col_list_67C2            ; 603A
        FDB    col_list_67C2            ; 603C
        FDB    col_list_67C2            ; 603E
        FDB    col_list_67C2            ; 6040
        FDB    col_list_67C2            ; 6042
        FDB    col_list_67C2            ; 6044
        FDB    col_list_67C2            ; 6046
        FDB    col_list_67C2            ; 6048
        FDB    col_list_67C2            ; 604A
        FDB    col_list_67C2            ; 604C
        FDB    col_list_67C2            ; 604E
        FDB    col_list_67C2            ; 6050
        FDB    col_list_67C2            ; 6052
        FDB    col_list_67C2            ; 6054
        FDB    col_list_67C2            ; 6056
        FDB    col_list_67C2            ; 6058
        FDB    col_list_67C2            ; 605A
        FDB    col_list_67C2            ; 605C
        FDB    col_list_67C2            ; 605E
        FDB    col_list_67C2            ; 6060
        FDB    col_list_67C2            ; 6062
        FDB    col_list_67C2            ; 6064
        FDB    col_list_67C2            ; 6066
        FDB    col_list_67C2            ; 6068
        FDB    col_list_67C2            ; 606A
        FDB    col_list_67C2            ; 606C
        FDB    col_list_67C2            ; 606E
        FDB    col_list_67C2            ; 6070
        FDB    col_list_67C2            ; 6072

* X 1000-107F, Y+height 0100-01FF
col_grid_6074
        FDB    col_list_67D0            ; 6074
        FDB    col_list_67D0            ; 6076
        FDB    col_list_67D0            ; 6078
        FDB    col_list_67D0            ; 607A
        FDB    col_list_67D0            ; 607C
        FDB    col_list_67D0            ; 607E
        FDB    col_list_67D0            ; 6080
        FDB    col_list_67D0            ; 6082
        FDB    col_list_67D0            ; 6084
        FDB    col_list_67D0            ; 6086
        FDB    col_list_67D0            ; 6088
        FDB    col_list_67D0            ; 608A
        FDB    col_list_67D0            ; 608C
        FDB    col_list_67D0            ; 608E
        FDB    col_list_67D0            ; 6090
        FDB    col_list_67D0            ; 6092
        FDB    col_list_67D0            ; 6094
        FDB    col_list_67D0            ; 6096
        FDB    col_list_67D0            ; 6098
        FDB    col_list_67D0            ; 609A
        FDB    col_list_67D0            ; 609C
        FDB    col_list_67D0            ; 609E
        FDB    col_list_67D0            ; 60A0
        FDB    col_list_67D0            ; 60A2
        FDB    col_list_67D0            ; 60A4
        FDB    col_list_67CA            ; 60A6
        FDB    col_list_67CA            ; 60A8
        FDB    col_list_67C6            ; 60AA
        FDB    col_list_67C6            ; 60AC
        FDB    col_list_67C6            ; 60AE
        FDB    col_list_67C6            ; 60B0
        FDB    col_list_67C6            ; 60B2

* X 1080-10FF, Y+height 0100-01FF
col_grid_60B4
        FDB    col_list_67F8            ; 60B4
        FDB    col_list_67F8            ; 60B6
        FDB    col_list_67F8            ; 60B8
        FDB    col_list_67F8            ; 60BA
        FDB    col_list_67F8            ; 60BC
        FDB    col_list_67F8            ; 60BE
        FDB    col_list_67F8            ; 60C0
        FDB    col_list_67F8            ; 60C2
        FDB    col_list_67F8            ; 60C4
        FDB    col_list_67F8            ; 60C6
        FDB    col_list_67F8            ; 60C8
        FDB    col_list_67F8            ; 60CA
        FDB    col_list_67F8            ; 60CC
        FDB    col_list_67F8            ; 60CE
        FDB    col_list_67F8            ; 60D0
        FDB    col_list_67F8            ; 60D2
        FDB    col_list_67F8            ; 60D4
        FDB    col_list_67F8            ; 60D6
        FDB    col_list_67F8            ; 60D8
        FDB    col_list_67F8            ; 60DA
        FDB    col_list_67F8            ; 60DC
        FDB    col_list_67F8            ; 60DE
        FDB    col_list_67F8            ; 60E0
        FDB    col_list_67F8            ; 60E2
        FDB    col_list_67F8            ; 60E4
        FDB    col_list_67F2            ; 60E6
        FDB    col_list_67F2            ; 60E8
        FDB    col_list_67EA            ; 60EA
        FDB    col_list_67EA            ; 60EC
        FDB    col_list_67E0            ; 60EE
        FDB    col_list_67E0            ; 60F0
        FDB    col_list_67D4            ; 60F2

* X 1000-107F, Y+height 0200-02FF
col_grid_60F4
        FDB    col_list_67FC            ; 60F4
        FDB    col_list_67FC            ; 60F6
        FDB    col_list_67FC            ; 60F8
        FDB    col_list_67FC            ; 60FA
        FDB    col_list_67FC            ; 60FC
        FDB    col_list_67FC            ; 60FE
        FDB    col_list_67FC            ; 6100
        FDB    col_list_67FC            ; 6102
        FDB    col_list_67FC            ; 6104
        FDB    col_list_67FC            ; 6106
        FDB    col_list_67FC            ; 6108
        FDB    col_list_67FC            ; 610A
        FDB    col_list_67FC            ; 610C
        FDB    col_list_67FC            ; 610E
        FDB    col_list_67FC            ; 6110
        FDB    col_list_67FC            ; 6112
        FDB    col_list_67FC            ; 6114
        FDB    col_list_67FC            ; 6116
        FDB    col_list_67FC            ; 6118
        FDB    col_list_67FC            ; 611A
        FDB    col_list_67FC            ; 611C
        FDB    col_list_67FC            ; 611E
        FDB    col_list_67FC            ; 6120
        FDB    col_list_67FC            ; 6122
        FDB    col_list_67FC            ; 6124
        FDB    col_list_67FC            ; 6126
        FDB    col_list_67FC            ; 6128
        FDB    col_list_67FC            ; 612A
        FDB    col_list_67FC            ; 612C
        FDB    col_list_67FC            ; 612E
        FDB    col_list_67FC            ; 6130
        FDB    col_list_67FC            ; 6132

* X 1080-10FF, Y+height 0200-02FF
col_grid_6134
        FDB    col_list_680A            ; 6134
        FDB    col_list_680A            ; 6136
        FDB    col_list_680A            ; 6138
        FDB    col_list_6800            ; 613A
        FDB    col_list_6800            ; 613C
        FDB    col_list_6800            ; 613E
        FDB    col_list_6800            ; 6140
        FDB    col_list_6800            ; 6142
        FDB    col_list_6800            ; 6144
        FDB    col_list_6800            ; 6146
        FDB    col_list_6800            ; 6148
        FDB    col_list_6800            ; 614A
        FDB    col_list_6800            ; 614C
        FDB    col_list_6800            ; 614E
        FDB    col_list_6800            ; 6150
        FDB    col_list_6800            ; 6152
        FDB    col_list_6800            ; 6154
        FDB    col_list_6800            ; 6156
        FDB    col_list_6800            ; 6158
        FDB    col_list_6800            ; 615A
        FDB    col_list_6800            ; 615C
        FDB    col_list_6800            ; 615E
        FDB    col_list_6800            ; 6160
        FDB    col_list_6800            ; 6162
        FDB    col_list_6800            ; 6164
        FDB    col_list_6800            ; 6166
        FDB    col_list_6800            ; 6168
        FDB    col_list_6800            ; 616A
        FDB    col_list_6800            ; 616C
        FDB    col_list_6800            ; 616E
        FDB    col_list_6800            ; 6170
        FDB    col_list_6800            ; 6172

* X 1100-117F, Y+height 0100-01FF
col_grid_6174
        FDB    col_list_6824            ; 6174
        FDB    col_list_6824            ; 6176
        FDB    col_list_6824            ; 6178
        FDB    col_list_6824            ; 617A
        FDB    col_list_6824            ; 617C
        FDB    col_list_6824            ; 617E
        FDB    col_list_6824            ; 6180
        FDB    col_list_6824            ; 6182
        FDB    col_list_6824            ; 6184
        FDB    col_list_6824            ; 6186
        FDB    col_list_6824            ; 6188
        FDB    col_list_6824            ; 618A
        FDB    col_list_6824            ; 618C
        FDB    col_list_681C            ; 618E
        FDB    col_list_681C            ; 6190
        FDB    col_list_6816            ; 6192
        FDB    col_list_6816            ; 6194
        FDB    col_list_6816            ; 6196
        FDB    col_list_6816            ; 6198
        FDB    col_list_6816            ; 619A
        FDB    col_list_6816            ; 619C
        FDB    col_list_6816            ; 619E
        FDB    col_list_6816            ; 61A0
        FDB    col_list_6816            ; 61A2
        FDB    col_list_6816            ; 61A4
        FDB    col_list_6816            ; 61A6
        FDB    col_list_6816            ; 61A8
        FDB    col_list_6816            ; 61AA
        FDB    col_list_6816            ; 61AC
        FDB    col_list_6816            ; 61AE
        FDB    col_list_6816            ; 61B0
        FDB    col_list_6816            ; 61B2

* X 1180-11FF, Y+height 0100-01FF
col_grid_61B4
        FDB    col_list_6834            ; 61B4
        FDB    col_list_6834            ; 61B6
        FDB    col_list_6834            ; 61B8
        FDB    col_list_6834            ; 61BA
        FDB    col_list_6834            ; 61BC
        FDB    col_list_6834            ; 61BE
        FDB    col_list_6834            ; 61C0
        FDB    col_list_6834            ; 61C2
        FDB    col_list_6834            ; 61C4
        FDB    col_list_6834            ; 61C6
        FDB    col_list_6834            ; 61C8
        FDB    col_list_6834            ; 61CA
        FDB    col_list_6834            ; 61CC
        FDB    col_list_682E            ; 61CE
        FDB    col_list_682E            ; 61D0
        FDB    col_list_682A            ; 61D2
        FDB    col_list_682A            ; 61D4
        FDB    col_list_682A            ; 61D6
        FDB    col_list_682A            ; 61D8
        FDB    col_list_682A            ; 61DA
        FDB    col_list_682A            ; 61DC
        FDB    col_list_682A            ; 61DE
        FDB    col_list_682A            ; 61E0
        FDB    col_list_682A            ; 61E2
        FDB    col_list_682A            ; 61E4
        FDB    col_list_682A            ; 61E6
        FDB    col_list_682A            ; 61E8
        FDB    col_list_682A            ; 61EA
        FDB    col_list_682A            ; 61EC
        FDB    col_list_682A            ; 61EE
        FDB    col_list_682A            ; 61F0
        FDB    col_list_682A            ; 61F2

* X 1100-117F, Y+height 0200-02FF
col_grid_61F4
        FDB    col_list_6846            ; 61F4
        FDB    col_list_683E            ; 61F6
        FDB    col_list_683E            ; 61F8
        FDB    col_list_6838            ; 61FA
        FDB    col_list_6838            ; 61FC
        FDB    col_list_6838            ; 61FE
        FDB    col_list_6838            ; 6200
        FDB    col_list_6838            ; 6202
        FDB    col_list_6838            ; 6204
        FDB    col_list_6838            ; 6206
        FDB    col_list_6838            ; 6208
        FDB    col_list_6838            ; 620A
        FDB    col_list_6838            ; 620C
        FDB    col_list_6838            ; 620E
        FDB    col_list_6838            ; 6210
        FDB    col_list_6838            ; 6212
        FDB    col_list_6838            ; 6214
        FDB    col_list_6838            ; 6216
        FDB    col_list_6838            ; 6218
        FDB    col_list_6838            ; 621A
        FDB    col_list_6838            ; 621C
        FDB    col_list_6838            ; 621E
        FDB    col_list_6838            ; 6220
        FDB    col_list_6838            ; 6222
        FDB    col_list_6838            ; 6224
        FDB    col_list_6838            ; 6226
        FDB    col_list_6838            ; 6228
        FDB    col_list_6838            ; 622A
        FDB    col_list_6838            ; 622C
        FDB    col_list_6838            ; 622E
        FDB    col_list_6838            ; 6230
        FDB    col_list_6838            ; 6232

* X 1180-11FF, Y+height 0200-02FF
col_grid_6234
        FDB    col_list_684C            ; 6234
        FDB    col_list_684C            ; 6236
        FDB    col_list_684C            ; 6238
        FDB    col_list_684C            ; 623A
        FDB    col_list_684C            ; 623C
        FDB    col_list_684C            ; 623E
        FDB    col_list_684C            ; 6240
        FDB    col_list_684C            ; 6242
        FDB    col_list_684C            ; 6244
        FDB    col_list_684C            ; 6246
        FDB    col_list_684C            ; 6248
        FDB    col_list_684C            ; 624A
        FDB    col_list_684C            ; 624C
        FDB    col_list_684C            ; 624E
        FDB    col_list_684C            ; 6250
        FDB    col_list_684C            ; 6252
        FDB    col_list_684C            ; 6254
        FDB    col_list_684C            ; 6256
        FDB    col_list_684C            ; 6258
        FDB    col_list_684C            ; 625A
        FDB    col_list_684C            ; 625C
        FDB    col_list_684C            ; 625E
        FDB    col_list_684C            ; 6260
        FDB    col_list_684C            ; 6262
        FDB    col_list_684C            ; 6264
        FDB    col_list_684C            ; 6266
        FDB    col_list_684C            ; 6268
        FDB    col_list_684C            ; 626A
        FDB    col_list_684C            ; 626C
        FDB    col_list_684C            ; 626E
        FDB    col_list_684C            ; 6270
        FDB    col_list_684C            ; 6272

* X 1200-127F, Y+height 0100-01FF
col_grid_6274
        FDB    col_list_685A            ; 6274
        FDB    col_list_685A            ; 6276
        FDB    col_list_685A            ; 6278
        FDB    col_list_685A            ; 627A
        FDB    col_list_685A            ; 627C
        FDB    col_list_685A            ; 627E
        FDB    col_list_685A            ; 6280
        FDB    col_list_685A            ; 6282
        FDB    col_list_685A            ; 6284
        FDB    col_list_685A            ; 6286
        FDB    col_list_685A            ; 6288
        FDB    col_list_685A            ; 628A
        FDB    col_list_685A            ; 628C
        FDB    col_list_6854            ; 628E
        FDB    col_list_6854            ; 6290
        FDB    col_list_6850            ; 6292
        FDB    col_list_6850            ; 6294
        FDB    col_list_6850            ; 6296
        FDB    col_list_6850            ; 6298
        FDB    col_list_6850            ; 629A
        FDB    col_list_6850            ; 629C
        FDB    col_list_6850            ; 629E
        FDB    col_list_6850            ; 62A0
        FDB    col_list_6850            ; 62A2
        FDB    col_list_6850            ; 62A4
        FDB    col_list_6850            ; 62A6
        FDB    col_list_6850            ; 62A8
        FDB    col_list_6850            ; 62AA
        FDB    col_list_6850            ; 62AC
        FDB    col_list_6850            ; 62AE
        FDB    col_list_6850            ; 62B0
        FDB    col_list_6850            ; 62B2

* X 1280-12FF, Y+height 0100-01FF
col_grid_62B4
        FDB    col_list_6886            ; 62B4
        FDB    col_list_6886            ; 62B6
        FDB    col_list_6886            ; 62B8
        FDB    col_list_6886            ; 62BA
        FDB    col_list_6886            ; 62BC
        FDB    col_list_6886            ; 62BE
        FDB    col_list_6886            ; 62C0
        FDB    col_list_6886            ; 62C2
        FDB    col_list_6886            ; 62C4
        FDB    col_list_6886            ; 62C6
        FDB    col_list_6886            ; 62C8
        FDB    col_list_6886            ; 62CA
        FDB    col_list_6886            ; 62CC
        FDB    col_list_687A            ; 62CE
        FDB    col_list_687A            ; 62D0
        FDB    col_list_6870            ; 62D2
        FDB    col_list_6870            ; 62D4
        FDB    col_list_6870            ; 62D6
        FDB    col_list_6870            ; 62D8
        FDB    col_list_6870            ; 62DA
        FDB    col_list_6870            ; 62DC
        FDB    col_list_6868            ; 62DE
        FDB    col_list_6868            ; 62E0
        FDB    col_list_6868            ; 62E2
        FDB    col_list_6868            ; 62E4
        FDB    col_list_6868            ; 62E6
        FDB    col_list_6868            ; 62E8
        FDB    col_list_6868            ; 62EA
        FDB    col_list_6868            ; 62EC
        FDB    col_list_6868            ; 62EE
        FDB    col_list_6868            ; 62F0
        FDB    col_list_685E            ; 62F2

* X 1200-127F, Y+height 0200-02FF
col_grid_62F4
        FDB    col_list_688A            ; 62F4
        FDB    col_list_688A            ; 62F6
        FDB    col_list_688A            ; 62F8
        FDB    col_list_688A            ; 62FA
        FDB    col_list_688A            ; 62FC
        FDB    col_list_688A            ; 62FE
        FDB    col_list_688A            ; 6300
        FDB    col_list_688A            ; 6302
        FDB    col_list_688A            ; 6304
        FDB    col_list_688A            ; 6306
        FDB    col_list_688A            ; 6308
        FDB    col_list_688A            ; 630A
        FDB    col_list_688A            ; 630C
        FDB    col_list_688A            ; 630E
        FDB    col_list_688A            ; 6310
        FDB    col_list_688A            ; 6312
        FDB    col_list_688A            ; 6314
        FDB    col_list_688A            ; 6316
        FDB    col_list_688A            ; 6318
        FDB    col_list_688A            ; 631A
        FDB    col_list_688A            ; 631C
        FDB    col_list_688A            ; 631E
        FDB    col_list_688A            ; 6320
        FDB    col_list_688A            ; 6322
        FDB    col_list_688A            ; 6324
        FDB    col_list_688A            ; 6326
        FDB    col_list_688A            ; 6328
        FDB    col_list_688A            ; 632A
        FDB    col_list_688A            ; 632C
        FDB    col_list_688A            ; 632E
        FDB    col_list_688A            ; 6330
        FDB    col_list_688A            ; 6332

* X 1280-12FF, Y+height 0200-02FF
col_grid_6334
        FDB    col_list_68A4            ; 6334
        FDB    col_list_68A4            ; 6336
        FDB    col_list_68A4            ; 6338
        FDB    col_list_689C            ; 633A
        FDB    col_list_689C            ; 633C
        FDB    col_list_6892            ; 633E
        FDB    col_list_6892            ; 6340
        FDB    col_list_688E            ; 6342
        FDB    col_list_688E            ; 6344
        FDB    col_list_688E            ; 6346
        FDB    col_list_688E            ; 6348
        FDB    col_list_688E            ; 634A
        FDB    col_list_688E            ; 634C
        FDB    col_list_688E            ; 634E
        FDB    col_list_688E            ; 6350
        FDB    col_list_688E            ; 6352
        FDB    col_list_688E            ; 6354
        FDB    col_list_688E            ; 6356
        FDB    col_list_688E            ; 6358
        FDB    col_list_688E            ; 635A
        FDB    col_list_688E            ; 635C
        FDB    col_list_688E            ; 635E
        FDB    col_list_688E            ; 6360
        FDB    col_list_688E            ; 6362
        FDB    col_list_688E            ; 6364
        FDB    col_list_688E            ; 6366
        FDB    col_list_688E            ; 6368
        FDB    col_list_688E            ; 636A
        FDB    col_list_688E            ; 636C
        FDB    col_list_688E            ; 636E
        FDB    col_list_688E            ; 6370
        FDB    col_list_688E            ; 6372

* X 1300-137F, Y+height 0100-01FF
col_grid_6374
        FDB    col_list_68AE            ; 6374
        FDB    col_list_68AE            ; 6376
        FDB    col_list_68AE            ; 6378
        FDB    col_list_68AE            ; 637A
        FDB    col_list_68AE            ; 637C
        FDB    col_list_68AE            ; 637E
        FDB    col_list_68AE            ; 6380
        FDB    col_list_68AE            ; 6382
        FDB    col_list_68AE            ; 6384
        FDB    col_list_68AE            ; 6386
        FDB    col_list_68AE            ; 6388
        FDB    col_list_68AE            ; 638A
        FDB    col_list_68AE            ; 638C
        FDB    col_list_68AE            ; 638E
        FDB    col_list_68AE            ; 6390
        FDB    col_list_68AE            ; 6392
        FDB    col_list_68AE            ; 6394
        FDB    col_list_68AE            ; 6396
        FDB    col_list_68AE            ; 6398
        FDB    col_list_68AE            ; 639A
        FDB    col_list_68AE            ; 639C
        FDB    col_list_68AE            ; 639E
        FDB    col_list_68AE            ; 63A0
        FDB    col_list_68AE            ; 63A2
        FDB    col_list_68AE            ; 63A4
        FDB    col_list_68AE            ; 63A6
        FDB    col_list_68AE            ; 63A8
        FDB    col_list_68AE            ; 63AA
        FDB    col_list_68AE            ; 63AC
        FDB    col_list_68AE            ; 63AE
        FDB    col_list_68AE            ; 63B0
        FDB    col_list_68AE            ; 63B2

* X 1380-13FF, Y+height 0100-01FF
col_grid_63B4
        FDB    col_list_68AE            ; 63B4
        FDB    col_list_68AE            ; 63B6
        FDB    col_list_68AE            ; 63B8
        FDB    col_list_68AE            ; 63BA
        FDB    col_list_68AE            ; 63BC
        FDB    col_list_68AE            ; 63BE
        FDB    col_list_68AE            ; 63C0
        FDB    col_list_68AE            ; 63C2
        FDB    col_list_68AE            ; 63C4
        FDB    col_list_68AE            ; 63C6
        FDB    col_list_68AE            ; 63C8
        FDB    col_list_68AE            ; 63CA
        FDB    col_list_68AE            ; 63CC
        FDB    col_list_68AE            ; 63CE
        FDB    col_list_68AE            ; 63D0
        FDB    col_list_68AE            ; 63D2
        FDB    col_list_68AE            ; 63D4
        FDB    col_list_68AE            ; 63D6
        FDB    col_list_68AE            ; 63D8
        FDB    col_list_68AE            ; 63DA
        FDB    col_list_68AE            ; 63DC
        FDB    col_list_68AE            ; 63DE
        FDB    col_list_68AE            ; 63E0
        FDB    col_list_68AE            ; 63E2
        FDB    col_list_68AE            ; 63E4
        FDB    col_list_68AE            ; 63E6
        FDB    col_list_68AE            ; 63E8
        FDB    col_list_68AE            ; 63EA
        FDB    col_list_68AE            ; 63EC
        FDB    col_list_68AE            ; 63EE
        FDB    col_list_68AE            ; 63F0
        FDB    col_list_68AE            ; 63F2

* X 1300-137F, Y+height 0200-02FF
col_grid_63F4
        FDB    col_list_68D4            ; 63F4
        FDB    col_list_68D4            ; 63F6
        FDB    col_list_68D4            ; 63F8
        FDB    col_list_68D4            ; 63FA
        FDB    col_list_68D4            ; 63FC
        FDB    col_list_68CE            ; 63FE
        FDB    col_list_68CE            ; 6400
        FDB    col_list_68C6            ; 6402
        FDB    col_list_68C6            ; 6404
        FDB    col_list_68C0            ; 6406
        FDB    col_list_68C0            ; 6408
        FDB    col_list_68C0            ; 640A
        FDB    col_list_68C0            ; 640C
        FDB    col_list_68C0            ; 640E
        FDB    col_list_68B8            ; 6410
        FDB    col_list_68B8            ; 6412
        FDB    col_list_68B2            ; 6414
        FDB    col_list_68B2            ; 6416
        FDB    col_list_68B2            ; 6418
        FDB    col_list_68B2            ; 641A
        FDB    col_list_68B2            ; 641C
        FDB    col_list_68B2            ; 641E
        FDB    col_list_68B2            ; 6420
        FDB    col_list_68B2            ; 6422
        FDB    col_list_68B2            ; 6424
        FDB    col_list_68B2            ; 6426
        FDB    col_list_68B2            ; 6428
        FDB    col_list_68B2            ; 642A
        FDB    col_list_68B2            ; 642C
        FDB    col_list_68B2            ; 642E
        FDB    col_list_68B2            ; 6430
        FDB    col_list_68B2            ; 6432

* X 1380-13FF, Y+height 0200-02FF
col_grid_6434
        FDB    col_list_68FE            ; 6434
        FDB    col_list_68FE            ; 6436
        FDB    col_list_68FE            ; 6438
        FDB    col_list_68FE            ; 643A
        FDB    col_list_68FE            ; 643C
        FDB    col_list_68FE            ; 643E
        FDB    col_list_68FE            ; 6440
        FDB    col_list_68F8            ; 6442
        FDB    col_list_68F8            ; 6444
        FDB    col_list_68F8            ; 6446
        FDB    col_list_68F0            ; 6448
        FDB    col_list_68E6            ; 644A
        FDB    col_list_68E6            ; 644C
        FDB    col_list_68DE            ; 644E
        FDB    col_list_68DE            ; 6450
        FDB    col_list_68DE            ; 6452
        FDB    col_list_68D8            ; 6454
        FDB    col_list_68D8            ; 6456
        FDB    col_list_68D8            ; 6458
        FDB    col_list_68D8            ; 645A
        FDB    col_list_68D8            ; 645C
        FDB    col_list_68D8            ; 645E
        FDB    col_list_68D8            ; 6460
        FDB    col_list_68D8            ; 6462
        FDB    col_list_68D8            ; 6464
        FDB    col_list_68D8            ; 6466
        FDB    col_list_68D8            ; 6468
        FDB    col_list_68D8            ; 646A
        FDB    col_list_68D8            ; 646C
        FDB    col_list_68D8            ; 646E
        FDB    col_list_68D8            ; 6470
        FDB    col_list_68D8            ; 6472

* X 1400-147F, Y+height 0100-01FF
col_grid_6474
        FDB    col_list_6902            ; 6474
        FDB    col_list_6902            ; 6476
        FDB    col_list_6902            ; 6478
        FDB    col_list_6902            ; 647A
        FDB    col_list_6902            ; 647C
        FDB    col_list_6902            ; 647E
        FDB    col_list_6902            ; 6480
        FDB    col_list_6902            ; 6482
        FDB    col_list_6902            ; 6484
        FDB    col_list_6902            ; 6486
        FDB    col_list_6902            ; 6488
        FDB    col_list_6902            ; 648A
        FDB    col_list_6902            ; 648C
        FDB    col_list_6902            ; 648E
        FDB    col_list_6902            ; 6490
        FDB    col_list_6902            ; 6492
        FDB    col_list_6902            ; 6494
        FDB    col_list_6902            ; 6496
        FDB    col_list_6902            ; 6498
        FDB    col_list_6902            ; 649A
        FDB    col_list_6902            ; 649C
        FDB    col_list_6902            ; 649E
        FDB    col_list_6902            ; 64A0
        FDB    col_list_6902            ; 64A2
        FDB    col_list_6902            ; 64A4
        FDB    col_list_6902            ; 64A6
        FDB    col_list_6902            ; 64A8
        FDB    col_list_6902            ; 64AA
        FDB    col_list_6902            ; 64AC
        FDB    col_list_6902            ; 64AE
        FDB    col_list_6902            ; 64B0
        FDB    col_list_6902            ; 64B2

* X 1480-14FF, Y+height 0100-01FF
col_grid_64B4
        FDB    col_list_6902            ; 64B4
        FDB    col_list_6902            ; 64B6
        FDB    col_list_6902            ; 64B8
        FDB    col_list_6902            ; 64BA
        FDB    col_list_6902            ; 64BC
        FDB    col_list_6902            ; 64BE
        FDB    col_list_6902            ; 64C0
        FDB    col_list_6902            ; 64C2
        FDB    col_list_6902            ; 64C4
        FDB    col_list_6902            ; 64C6
        FDB    col_list_6902            ; 64C8
        FDB    col_list_6902            ; 64CA
        FDB    col_list_6902            ; 64CC
        FDB    col_list_6902            ; 64CE
        FDB    col_list_6902            ; 64D0
        FDB    col_list_6902            ; 64D2
        FDB    col_list_6902            ; 64D4
        FDB    col_list_6902            ; 64D6
        FDB    col_list_6902            ; 64D8
        FDB    col_list_6902            ; 64DA
        FDB    col_list_6902            ; 64DC
        FDB    col_list_6902            ; 64DE
        FDB    col_list_6902            ; 64E0
        FDB    col_list_6902            ; 64E2
        FDB    col_list_6902            ; 64E4
        FDB    col_list_6902            ; 64E6
        FDB    col_list_6902            ; 64E8
        FDB    col_list_6902            ; 64EA
        FDB    col_list_6902            ; 64EC
        FDB    col_list_6902            ; 64EE
        FDB    col_list_6902            ; 64F0
        FDB    col_list_6902            ; 64F2

* X 1400-147F, Y+height 0200-02FF
col_grid_64F4
        FDB    col_list_6912            ; 64F4
        FDB    col_list_6912            ; 64F6
        FDB    col_list_6912            ; 64F8
        FDB    col_list_6912            ; 64FA
        FDB    col_list_6912            ; 64FC
        FDB    col_list_6912            ; 64FE
        FDB    col_list_6912            ; 6500
        FDB    col_list_6912            ; 6502
        FDB    col_list_6912            ; 6504
        FDB    col_list_6912            ; 6506
        FDB    col_list_6912            ; 6508
        FDB    col_list_690C            ; 650A
        FDB    col_list_690C            ; 650C
        FDB    col_list_6908            ; 650E
        FDB    col_list_6908            ; 6510
        FDB    col_list_6908            ; 6512
        FDB    col_list_6908            ; 6514
        FDB    col_list_6908            ; 6516
        FDB    col_list_6908            ; 6518
        FDB    col_list_6908            ; 651A
        FDB    col_list_6908            ; 651C
        FDB    col_list_6908            ; 651E
        FDB    col_list_6908            ; 6520
        FDB    col_list_6908            ; 6522
        FDB    col_list_6908            ; 6524
        FDB    col_list_6908            ; 6526
        FDB    col_list_6908            ; 6528
        FDB    col_list_6908            ; 652A
        FDB    col_list_6908            ; 652C
        FDB    col_list_6908            ; 652E
        FDB    col_list_6908            ; 6530
        FDB    col_list_6908            ; 6532

* X 1480-14FF, Y+height 0200-02FF
col_grid_6534
        FDB    col_list_6916            ; 6534
        FDB    col_list_6916            ; 6536
        FDB    col_list_6916            ; 6538
        FDB    col_list_6916            ; 653A
        FDB    col_list_6916            ; 653C
        FDB    col_list_6916            ; 653E
        FDB    col_list_6916            ; 6540
        FDB    col_list_6916            ; 6542
        FDB    col_list_6916            ; 6544
        FDB    col_list_6916            ; 6546
        FDB    col_list_6916            ; 6548
        FDB    col_list_6916            ; 654A
        FDB    col_list_6916            ; 654C
        FDB    col_list_6916            ; 654E
        FDB    col_list_6916            ; 6550
        FDB    col_list_6916            ; 6552
        FDB    col_list_6916            ; 6554
        FDB    col_list_6916            ; 6556
        FDB    col_list_6916            ; 6558
        FDB    col_list_6916            ; 655A
        FDB    col_list_6916            ; 655C
        FDB    col_list_6916            ; 655E
        FDB    col_list_6916            ; 6560
        FDB    col_list_6916            ; 6562
        FDB    col_list_6916            ; 6564
        FDB    col_list_6916            ; 6566
        FDB    col_list_6916            ; 6568
        FDB    col_list_6916            ; 656A
        FDB    col_list_6916            ; 656C
        FDB    col_list_6916            ; 656E
        FDB    col_list_6916            ; 6570
        FDB    col_list_6916            ; 6572
col_list_6574
        FDB    col_box_693B             ; 6574
        FDB    col_box_6925             ; 6576
        FDB    $FFFF                    ; 6578
col_list_657A
        FDB    col_box_6925             ; 657A
        FDB    $FFFF                    ; 657C
col_list_657E
        FDB    col_box_6925             ; 657E
        FDB    col_box_691A             ; 6580
        FDB    $FFFF                    ; 6582
col_list_6584
        FDB    col_box_693B             ; 6584
        FDB    col_box_6930             ; 6586
        FDB    col_box_6925             ; 6588
        FDB    $FFFF                    ; 658A
col_list_658C
        FDB    col_box_6930             ; 658C
        FDB    col_box_6925             ; 658E
        FDB    $FFFF                    ; 6590
col_list_6592
        FDB    col_box_6925             ; 6592
        FDB    $FFFF                    ; 6594
col_list_6596
        FDB    col_box_6925             ; 6596
        FDB    col_box_691A             ; 6598
        FDB    $FFFF                    ; 659A
col_list_659C
        FDB    col_box_695C             ; 659C
        FDB    $FFFF                    ; 659E
col_list_65A0
        FDB    col_box_695C             ; 65A0
        FDB    col_box_6951             ; 65A2
        FDB    $FFFF                    ; 65A4
col_list_65A6
        FDB    col_box_6951             ; 65A6
        FDB    $FFFF                    ; 65A8
col_list_65AA
        FDB    col_box_6951             ; 65AA
        FDB    col_box_6946             ; 65AC
        FDB    $FFFF                    ; 65AE
col_list_65B0
        FDB    col_box_695C             ; 65B0
        FDB    $FFFF                    ; 65B2
col_list_65B4
        FDB    col_box_695C             ; 65B4
        FDB    col_box_6951             ; 65B6
        FDB    $FFFF                    ; 65B8
col_list_65BA
        FDB    col_box_6951             ; 65BA
        FDB    $FFFF                    ; 65BC
col_list_65BE
        FDB    col_box_6951             ; 65BE
        FDB    col_box_6946             ; 65C0
        FDB    $FFFF                    ; 65C2
col_list_65C4
        FDB    col_box_695C             ; 65C4
        FDB    $FFFF                    ; 65C6
col_list_65C8
        FDB    col_box_697D             ; 65C8
        FDB    $FFFF                    ; 65CA
col_list_65CC
        FDB    col_box_697D             ; 65CC
        FDB    col_box_6972             ; 65CE
        FDB    $FFFF                    ; 65D0
col_list_65D2
        FDB    col_box_6972             ; 65D2
        FDB    $FFFF                    ; 65D4
col_list_65D6
        FDB    col_box_6972             ; 65D6
        FDB    col_box_6967             ; 65D8
        FDB    $FFFF                    ; 65DA
col_list_65DC
        FDB    col_box_697D             ; 65DC
        FDB    $FFFF                    ; 65DE
col_list_65E0
        FDB    col_box_697D             ; 65E0
        FDB    col_box_6972             ; 65E2
        FDB    $FFFF                    ; 65E4
col_list_65E6
        FDB    col_box_6972             ; 65E6
        FDB    $FFFF                    ; 65E8
col_list_65EA
        FDB    col_box_6972             ; 65EA
        FDB    col_box_6967             ; 65EC
        FDB    $FFFF                    ; 65EE
col_list_65F0
        FDB    col_box_697D             ; 65F0
        FDB    $FFFF                    ; 65F2
col_list_65F4
        FDB    col_box_697D             ; 65F4
        FDB    $FFFF                    ; 65F6
col_list_65F8
        FDB    col_box_69A9             ; 65F8
        FDB    col_box_69BF             ; 65FA
        FDB    col_box_69D5             ; 65FC
        FDB    $FFFF                    ; 65FE
col_list_6600
        FDB    col_box_69A9             ; 6600
        FDB    col_box_69BF             ; 6602
        FDB    col_box_69D5             ; 6604
        FDB    col_box_69B4             ; 6606
        FDB    col_box_69CA             ; 6608
        FDB    $FFFF                    ; 660A
col_list_660C
        FDB    col_box_69A9             ; 660C
        FDB    col_box_69BF             ; 660E
        FDB    col_box_69D5             ; 6610
        FDB    col_box_69B4             ; 6612
        FDB    col_box_69CA             ; 6614
        FDB    col_box_6993             ; 6616
        FDB    $FFFF                    ; 6618
col_list_661A
        FDB    col_box_69B4             ; 661A
        FDB    col_box_69CA             ; 661C
        FDB    col_box_6993             ; 661E
        FDB    $FFFF                    ; 6620
col_list_6622
        FDB    col_box_6993             ; 6622
        FDB    $FFFF                    ; 6624
col_list_6626
        FDB    col_box_6993             ; 6626
        FDB    col_box_6988             ; 6628
        FDB    $FFFF                    ; 662A
col_list_662C
        FDB    col_box_69A9             ; 662C
        FDB    col_box_69D5             ; 662E
        FDB    $FFFF                    ; 6630
col_list_6632
        FDB    col_box_69A9             ; 6632
        FDB    col_box_69D5             ; 6634
        FDB    col_box_69CA             ; 6636
        FDB    $FFFF                    ; 6638
col_list_663A
        FDB    col_box_69A9             ; 663A
        FDB    col_box_69D5             ; 663C
        FDB    col_box_69CA             ; 663E
        FDB    col_box_6993             ; 6640
        FDB    $FFFF                    ; 6642
col_list_6644
        FDB    col_box_69CA             ; 6644
        FDB    col_box_6993             ; 6646
        FDB    $FFFF                    ; 6648
col_list_664A
        FDB    col_box_6993             ; 664A
        FDB    col_box_699E             ; 664C
        FDB    $FFFF                    ; 664E
col_list_6650
        FDB    col_box_6993             ; 6650
        FDB    col_box_699E             ; 6652
        FDB    $FFFF                    ; 6654
col_list_6656
        FDB    col_box_6993             ; 6656
        FDB    col_box_699E             ; 6658
        FDB    col_box_6988             ; 665A
        FDB    $FFFF                    ; 665C
col_list_665E
        FDB    col_box_69A9             ; 665E
        FDB    $FFFF                    ; 6660
col_list_6662
        FDB    col_box_69A9             ; 6662
        FDB    col_box_69BF             ; 6664
        FDB    col_box_69D5             ; 6666
        FDB    $FFFF                    ; 6668
col_list_666A
        FDB    col_box_69A9             ; 666A
col_list_666C
        FDB    col_box_69A9             ; 666C
        FDB    col_box_69D5             ; 666E
        FDB    $FFFF                    ; 6670
col_list_6672
        FDB    col_box_6A22             ; 6672
        FDB    col_box_6A01             ; 6674
        FDB    $FFFF                    ; 6676
col_list_6678
        FDB    col_box_6A01             ; 6678
        FDB    col_box_6A22             ; 667A
        FDB    col_box_6A2D             ; 667C
        FDB    $FFFF                    ; 667E
col_list_6680
        FDB    col_box_6A01             ; 6680
        FDB    col_box_69F6             ; 6682
        FDB    col_box_6A2D             ; 6684
        FDB    $FFFF                    ; 6686
col_list_6688
        FDB    col_box_6A0C             ; 6688
        FDB    col_box_6A01             ; 668A
        FDB    col_box_69F6             ; 668C
        FDB    col_box_6A2D             ; 668E
        FDB    $FFFF                    ; 6690
col_list_6692
        FDB    col_box_6A0C             ; 6692
        FDB    col_box_69F6             ; 6694
        FDB    col_box_6A2D             ; 6696
        FDB    $FFFF                    ; 6698
col_list_669A
        FDB    col_box_6A0C             ; 669A
        FDB    col_box_69F6             ; 669C
        FDB    col_box_6A2D             ; 669E
        FDB    col_box_69EB             ; 66A0
        FDB    $FFFF                    ; 66A2
col_list_66A4
        FDB    col_box_6A0C             ; 66A4
        FDB    col_box_69EB             ; 66A6
        FDB    $FFFF                    ; 66A8
col_list_66AA
        FDB    col_box_69EB             ; 66AA
        FDB    col_box_6A17             ; 66AC
        FDB    $FFFF                    ; 66AE
col_list_66B0
        FDB    col_box_69EB             ; 66B0
        FDB    col_box_69E0             ; 66B2
        FDB    col_box_6A17             ; 66B4
        FDB    $FFFF                    ; 66B6
col_list_66B8
        FDB    col_box_6A01             ; 66B8
        FDB    $FFFF                    ; 66BA
col_list_66BC
        FDB    col_box_6A01             ; 66BC
        FDB    col_box_69F6             ; 66BE
        FDB    $FFFF                    ; 66C0
col_list_66C2
        FDB    col_box_69F6             ; 66C2
        FDB    col_box_6A17             ; 66C4
        FDB    $FFFF                    ; 66C6
col_list_66C8
        FDB    col_box_6A17             ; 66C8
        FDB    $FFFF                    ; 66CA
col_list_66CC
        FDB    col_box_6A22             ; 66CC
        FDB    col_box_6A01             ; 66CE
        FDB    $FFFF                    ; 66D0
col_list_66D2
        FDB    col_box_6A01             ; 66D2
        FDB    $FFFF                    ; 66D4
col_list_66D6
        FDB    col_box_6A59             ; 66D6
        FDB    $FFFF                    ; 66D8
col_list_66DA
        FDB    col_box_6A59             ; 66DA
        FDB    $FFFF                    ; 66DC
col_list_66DE
        FDB    col_box_6A59             ; 66DE
        FDB    col_box_6A43             ; 66E0
        FDB    $FFFF                    ; 66E2
col_list_66E4
        FDB    col_box_6A64             ; 66E4
        FDB    col_box_6A59             ; 66E6
        FDB    col_box_6A43             ; 66E8
        FDB    $FFFF                    ; 66EA
col_list_66EC
        FDB    col_box_6A64             ; 66EC
        FDB    col_box_6A59             ; 66EE
        FDB    col_box_6A6F             ; 66F0
        FDB    col_box_6A43             ; 66F2
        FDB    col_box_6A4E             ; 66F4
        FDB    $FFFF                    ; 66F6
col_list_66F8
        FDB    col_box_6A64             ; 66F8
        FDB    col_box_6A6F             ; 66FA
        FDB    col_box_6A4E             ; 66FC
        FDB    $FFFF                    ; 66FE
col_list_6700
        FDB    col_box_6A6F             ; 6700
        FDB    col_box_6A4E             ; 6702
        FDB    $FFFF                    ; 6704
col_list_6706
        FDB    col_box_6A6F             ; 6706
        FDB    col_box_6A4E             ; 6708
        FDB    col_box_6A38             ; 670A
        FDB    $FFFF                    ; 670C
col_list_670E
        FDB    col_box_6A59             ; 670E
        FDB    $FFFF                    ; 6710
col_list_6712
        FDB    col_box_6A59             ; 6712
        FDB    col_box_6A43             ; 6714
        FDB    $FFFF                    ; 6716
col_list_6718
        FDB    col_box_6A43             ; 6718
        FDB    $FFFF                    ; 671A
col_list_671C
        FDB    col_box_6A43             ; 671C
        FDB    col_box_6A4E             ; 671E
        FDB    $FFFF                    ; 6720
col_list_6722
        FDB    col_box_6A4E             ; 6722
        FDB    $FFFF                    ; 6724
col_list_6726
        FDB    col_box_6A4E             ; 6726
        FDB    col_box_6A38             ; 6728
        FDB    $FFFF                    ; 672A
col_list_672C
        FDB    col_box_6A9B             ; 672C
        FDB    col_box_6AA6             ; 672E
        FDB    $FFFF                    ; 6730
col_list_6732
        FDB    col_box_6A9B             ; 6732
        FDB    col_box_6AA6             ; 6734
        FDB    col_box_6A85             ; 6736
        FDB    $FFFF                    ; 6738
col_list_673A
        FDB    col_box_6A9B             ; 673A
        FDB    col_box_6AA6             ; 673C
        FDB    col_box_6A85             ; 673E
        FDB    $FFFF                    ; 6740
col_list_6742
        FDB    col_box_6A85             ; 6742
        FDB    $FFFF                    ; 6744
col_list_6746
        FDB    col_box_6A85             ; 6746
        FDB    col_box_6A90             ; 6748
        FDB    $FFFF                    ; 674A
col_list_674C
        FDB    col_box_6A85             ; 674C
        FDB    col_box_6A90             ; 674E
        FDB    col_box_6A7A             ; 6750
        FDB    $FFFF                    ; 6752
col_list_6754
        FDB    col_box_6AA6             ; 6754
        FDB    $FFFF                    ; 6756
col_list_6758
        FDB    col_box_6AA6             ; 6758
        FDB    col_box_6ABC             ; 675A
        FDB    $FFFF                    ; 675C
col_list_675E
        FDB    col_box_6AA6             ; 675E
        FDB    col_box_6ABC             ; 6760
        FDB    col_box_6AB1             ; 6762
        FDB    $FFFF                    ; 6764
col_list_6766
        FDB    col_box_6AA6             ; 6766
        FDB    col_box_6ABC             ; 6768
        FDB    col_box_6AB1             ; 676A
        FDB    col_box_6A85             ; 676C
        FDB    $FFFF                    ; 676E
col_list_6770
        FDB    col_box_6AB1             ; 6770
        FDB    col_box_6A85             ; 6772
        FDB    $FFFF                    ; 6774
col_list_6776
        FDB    col_box_6A85             ; 6776
        FDB    $FFFF                    ; 6778
col_list_677A
        FDB    col_box_6A85             ; 677A
        FDB    col_box_6A7A             ; 677C
        FDB    $FFFF                    ; 677E
col_list_6780
        FDB    col_box_6A9B             ; 6780
        FDB    col_box_6AA6             ; 6782
        FDB    $FFFF                    ; 6784
col_list_6786
        FDB    col_box_6AA6             ; 6786
        FDB    $FFFF                    ; 6788
col_list_678A
        FDB    col_box_6ADD             ; 678A
        FDB    col_box_6AE8             ; 678C
        FDB    $FFFF                    ; 678E
col_list_6790
        FDB    col_box_6ADD             ; 6790
        FDB    col_box_6AE8             ; 6792
        FDB    col_box_6AD2             ; 6794
        FDB    $FFFF                    ; 6796
col_list_6798
        FDB    col_box_6ADD             ; 6798
        FDB    col_box_6AD2             ; 679A
        FDB    $FFFF                    ; 679C
col_list_679E
        FDB    col_box_6AD2             ; 679E
        FDB    $FFFF                    ; 67A0
col_list_67A2
        FDB    col_box_6AD2             ; 67A2
        FDB    col_box_6AC7             ; 67A4
        FDB    $FFFF                    ; 67A6
col_list_67A8
        FDB    col_box_6AE8             ; 67A8
        FDB    $FFFF                    ; 67AA
col_list_67AC
        FDB    col_box_6AE8             ; 67AC
        FDB    col_box_6AD2             ; 67AE
        FDB    $FFFF                    ; 67B0
col_list_67B2
        FDB    col_box_6AD2             ; 67B2
        FDB    $FFFF                    ; 67B4
col_list_67B6
        FDB    col_box_6AD2             ; 67B6
        FDB    col_box_6AC7             ; 67B8
        FDB    $FFFF                    ; 67BA
col_list_67BC
        FDB    col_box_6ADD             ; 67BC
        FDB    col_box_6AE8             ; 67BE
        FDB    $FFFF                    ; 67C0
col_list_67C2
        FDB    col_box_6AE8             ; 67C2
        FDB    $FFFF                    ; 67C4
col_list_67C6
        FDB    col_box_6AFE             ; 67C6
        FDB    $FFFF                    ; 67C8
col_list_67CA
        FDB    col_box_6AFE             ; 67CA
        FDB    col_box_6AF3             ; 67CC
        FDB    $FFFF                    ; 67CE
col_list_67D0
        FDB    col_box_6AF3             ; 67D0
        FDB    $FFFF                    ; 67D2
col_list_67D4
        FDB    col_box_6AF3             ; 67D4
        FDB    col_box_6AFE             ; 67D6
        FDB    col_box_6B09             ; 67D8
        FDB    col_box_6B14             ; 67DA
        FDB    col_box_6B1F             ; 67DC
        FDB    $FFFF                    ; 67DE
col_list_67E0
        FDB    col_box_6AF3             ; 67E0
        FDB    col_box_6AFE             ; 67E2
        FDB    col_box_6B09             ; 67E4
        FDB    col_box_6B14             ; 67E6
        FDB    $FFFF                    ; 67E8
col_list_67EA
        FDB    col_box_6AF3             ; 67EA
        FDB    col_box_6AFE             ; 67EC
        FDB    col_box_6B09             ; 67EE
        FDB    $FFFF                    ; 67F0
col_list_67F2
        FDB    col_box_6AF3             ; 67F2
        FDB    col_box_6AFE             ; 67F4
        FDB    $FFFF                    ; 67F6
col_list_67F8
        FDB    col_box_6AF3             ; 67F8
        FDB    $FFFF                    ; 67FA
col_list_67FC
        FDB    col_box_6AFE             ; 67FC
        FDB    $FFFF                    ; 67FE
col_list_6800
        FDB    col_box_6AFE             ; 6800
        FDB    col_box_6B09             ; 6802
        FDB    col_box_6B14             ; 6804
        FDB    col_box_6B1F             ; 6806
        FDB    $FFFF                    ; 6808
col_list_680A
        FDB    col_box_6AF3             ; 680A
        FDB    col_box_6AFE             ; 680C
        FDB    col_box_6B09             ; 680E
        FDB    col_box_6B14             ; 6810
        FDB    col_box_6B1F             ; 6812
        FDB    $FFFF                    ; 6814
col_list_6816
        FDB    col_box_6B2A             ; 6816
        FDB    col_box_6B40             ; 6818
        FDB    $FFFF                    ; 681A
col_list_681C
        FDB    col_box_6B2A             ; 681C
        FDB    col_box_6B40             ; 681E
        FDB    col_box_6B35             ; 6820
        FDB    $FFFF                    ; 6822
col_list_6824
        FDB    col_box_6B2A             ; 6824
        FDB    col_box_6B35             ; 6826
        FDB    $FFFF                    ; 6828
col_list_682A
        FDB    col_box_6B40             ; 682A
        FDB    $FFFF                    ; 682C
col_list_682E
        FDB    col_box_6B40             ; 682E
        FDB    col_box_6B35             ; 6830
        FDB    $FFFF                    ; 6832
col_list_6834
        FDB    col_box_6B35             ; 6834
        FDB    $FFFF                    ; 6836
col_list_6838
        FDB    col_box_6B4B             ; 6838
        FDB    col_box_6B40             ; 683A
        FDB    $FFFF                    ; 683C
col_list_683E
        FDB    col_box_6B4B             ; 683E
        FDB    col_box_6B2A             ; 6840
        FDB    col_box_6B40             ; 6842
        FDB    $FFFF                    ; 6844
col_list_6846
        FDB    col_box_6B2A             ; 6846
        FDB    col_box_6B40             ; 6848
        FDB    $FFFF                    ; 684A
col_list_684C
        FDB    col_box_6B40             ; 684C
        FDB    $FFFF                    ; 684E
col_list_6850
        FDB    col_box_6B61             ; 6850
        FDB    $FFFF                    ; 6852
col_list_6854
        FDB    col_box_6B61             ; 6854
        FDB    col_box_6B8D             ; 6856
        FDB    $FFFF                    ; 6858
col_list_685A
        FDB    col_box_6B8D             ; 685A
        FDB    $FFFF                    ; 685C
col_list_685E
        FDB    col_box_6B6C             ; 685E
        FDB    col_box_6B77             ; 6860
        FDB    col_box_6B82             ; 6862
        FDB    col_box_6B98             ; 6864
        FDB    $FFFF                    ; 6866
col_list_6868
        FDB    col_box_6B6C             ; 6868
        FDB    col_box_6B77             ; 686A
        FDB    col_box_6B82             ; 686C
        FDB    $FFFF                    ; 686E
col_list_6870
        FDB    col_box_6B61             ; 6870
        FDB    col_box_6B6C             ; 6872
        FDB    col_box_6B77             ; 6874
        FDB    col_box_6B82             ; 6876
        FDB    $FFFF                    ; 6878
col_list_687A
        FDB    col_box_6B56             ; 687A
        FDB    col_box_6B61             ; 687C
        FDB    col_box_6B6C             ; 687E
        FDB    col_box_6B77             ; 6880
        FDB    col_box_6B82             ; 6882
        FDB    $FFFF                    ; 6884
col_list_6886
        FDB    col_box_6B56             ; 6886
        FDB    $FFFF                    ; 6888
col_list_688A
        FDB    col_box_6BA3             ; 688A
        FDB    $FFFF                    ; 688C
col_list_688E
        FDB    col_box_6BA3             ; 688E
        FDB    $FFFF                    ; 6890
col_list_6892
        FDB    col_box_6BA3             ; 6892
        FDB    col_box_6B6C             ; 6894
        FDB    col_box_6B82             ; 6896
        FDB    col_box_6B77             ; 6898
        FDB    $FFFF                    ; 689A
col_list_689C
        FDB    col_box_6B6C             ; 689C
        FDB    col_box_6B82             ; 689E
        FDB    col_box_6B77             ; 68A0
        FDB    $FFFF                    ; 68A2
col_list_68A4
        FDB    col_box_6B6C             ; 68A4
        FDB    col_box_6B82             ; 68A6
        FDB    col_box_6B77             ; 68A8
        FDB    col_box_6B98             ; 68AA
        FDB    $FFFF                    ; 68AC
col_list_68AE
        FDB    col_box_6BAE             ; 68AE
        FDB    $FFFF                    ; 68B0
col_list_68B2
        FDB    col_box_6BB9             ; 68B2
        FDB    col_box_6BC4             ; 68B4
        FDB    $FFFF                    ; 68B6
col_list_68B8
        FDB    col_box_6BB9             ; 68B8
        FDB    col_box_6BC4             ; 68BA
        FDB    col_box_6BDA             ; 68BC
        FDB    $FFFF                    ; 68BE
col_list_68C0
        FDB    col_box_6BB9             ; 68C0
        FDB    col_box_6BDA             ; 68C2
        FDB    $FFFF                    ; 68C4
col_list_68C6
        FDB    col_box_6BAE             ; 68C6
        FDB    col_box_6BB9             ; 68C8
        FDB    col_box_6BDA             ; 68CA
        FDB    $FFFF                    ; 68CC
col_list_68CE
        FDB    col_box_6BB9             ; 68CE
        FDB    col_box_6BAE             ; 68D0
        FDB    $FFFF                    ; 68D2
col_list_68D4
        FDB    col_box_6BAE             ; 68D4
        FDB    $FFFF                    ; 68D6
col_list_68D8
        FDB    col_box_6BC4             ; 68D8
        FDB    col_box_6BCF             ; 68DA
        FDB    $FFFF                    ; 68DC
col_list_68DE
        FDB    col_box_6BC4             ; 68DE
        FDB    col_box_6BCF             ; 68E0
        FDB    col_box_6BDA             ; 68E2
        FDB    $FFFF                    ; 68E4
col_list_68E6
        FDB    col_box_6BC4             ; 68E6
        FDB    col_box_6BCF             ; 68E8
        FDB    col_box_6BDA             ; 68EA
        FDB    col_box_6BAE             ; 68EC
        FDB    $FFFF                    ; 68EE
col_list_68F0
        FDB    col_box_6BC4             ; 68F0
        FDB    col_box_6BDA             ; 68F2
        FDB    col_box_6BAE             ; 68F4
        FDB    $FFFF                    ; 68F6
col_list_68F8
        FDB    col_box_6BDA             ; 68F8
        FDB    col_box_6BAE             ; 68FA
        FDB    $FFFF                    ; 68FC
col_list_68FE
        FDB    col_box_6BAE             ; 68FE
        FDB    $FFFF                    ; 6900
col_list_6902
        FDB    col_box_6BE5             ; 6902
        FDB    col_box_6BF0             ; 6904
        FDB    $FFFF                    ; 6906
col_list_6908
        FDB    col_box_6BF0             ; 6908
        FDB    $FFFF                    ; 690A
col_list_690C
        FDB    col_box_6BF0             ; 690C
        FDB    col_box_6BE5             ; 690E
        FDB    $FFFF                    ; 6910
col_list_6912
        FDB    col_box_6BE5             ; 6912
        FDB    $FFFF                    ; 6914
col_list_6916
        FDB    col_box_6BF0             ; 6916
        FDB    $FFFF                    ; 6918
col_box_691A
        FDB    $0800,$0080,$0170        ; 691A  X 0800 Y 0080 height 00F0
        FCB    $00,$10,$FF,$80,$10      ; 6920  256 x 16 x 255, upright, type 0
col_box_6925
        FDB    $0800,$0080,$0170        ; 6925  X 0800 Y 0080 height 00F0
        FCB    $00,$FF,$10,$80,$01      ; 692B  256 x 255 x 16, upright, type 0
col_box_6930
        FDB    $08D0,$00E0,$01D0        ; 6930  X 08D0 Y 00E0 height 00F0
        FCB    $40,$40,$FF,$40,$06      ; 6936  64 x 64 x 255, slant X+Y, type 0
col_box_693B
        FDB    $0800,$0100,$00F0        ; 693B  X 0800 Y 0100 height FFF0
        FCB    $FF,$FF,$FF,$80,$04      ; 6941  255 x 255 x 255, upright, type 0
col_box_6946
        FDB    $0900,$0080,$0170        ; 6946  X 0900 Y 0080 height 00F0
        FCB    $00,$10,$FF,$80,$10      ; 694C  256 x 16 x 255, upright, type 0
col_box_6951
        FDB    $0900,$0080,$0170        ; 6951  X 0900 Y 0080 height 00F0
        FCB    $00,$FF,$10,$80,$01      ; 6957  256 x 255 x 16, upright, type 0
col_box_695C
        FDB    $0900,$00E0,$01D0        ; 695C  X 0900 Y 00E0 height 00F0
        FCB    $00,$FF,$FF,$80,$04      ; 6962  256 x 255 x 255, upright, type 0
col_box_6967
        FDB    $0A00,$0080,$0170        ; 6967  X 0A00 Y 0080 height 00F0
        FCB    $00,$10,$FF,$80,$10      ; 696D  256 x 16 x 255, upright, type 0
col_box_6972
        FDB    $0A00,$0080,$0170        ; 6972  X 0A00 Y 0080 height 00F0
        FCB    $00,$FF,$10,$80,$01      ; 6978  256 x 255 x 16, upright, type 0
col_box_697D
        FDB    $0A00,$00E0,$01D0        ; 697D  X 0A00 Y 00E0 height 00F0
        FCB    $00,$FF,$FF,$80,$04      ; 6983  256 x 255 x 255, upright, type 0
col_box_6988
        FDB    $0B00,$0080,$0170        ; 6988  X 0B00 Y 0080 height 00F0
        FCB    $00,$10,$FF,$80,$10      ; 698E  256 x 16 x 255, upright, type 0
col_box_6993
        FDB    $0B00,$0080,$0170        ; 6993  X 0B00 Y 0080 height 00F0
        FCB    $00,$FF,$10,$80,$01      ; 6999  256 x 255 x 16, upright, type 0
col_box_699E
        FDB    $0BCC,$0090,$0150        ; 699E  X 0BCC Y 0090 height 00C0
        FCB    $18,$10,$41,$84,$00      ; 69A4  24 x 16 x 65, upright, type 4
col_box_69A9
        FDB    $0B00,$00E0,$01D0        ; 69A9  X 0B00 Y 00E0 height 00F0
        FCB    $00,$FF,$FF,$80,$04      ; 69AF  256 x 255 x 255, upright, type 0
col_box_69B4
        FDB    $0B08,$00D0,$01C0        ; 69B4  X 0B08 Y 00D0 height 00F0
        FCB    $30,$28,$20,$80,$0E      ; 69BA  48 x 40 x 32, upright, type 0
col_box_69BF
        FDB    $0B10,$00D0,$01C0        ; 69BF  X 0B10 Y 00D0 height 00F0
        FCB    $20,$28,$30,$80,$0F      ; 69C5  32 x 40 x 48, upright, type 0
col_box_69CA
        FDB    $0B68,$00D0,$01C0        ; 69CA  X 0B68 Y 00D0 height 00F0
        FCB    $30,$28,$20,$80,$0E      ; 69D0  48 x 40 x 32, upright, type 0
col_box_69D5
        FDB    $0B70,$00D0,$01C0        ; 69D5  X 0B70 Y 00D0 height 00F0
        FCB    $20,$28,$30,$80,$0F      ; 69DB  32 x 40 x 48, upright, type 0
col_box_69E0
        FDB    $0C00,$0098,$0170        ; 69E0  X 0C00 Y 0098 height 00D8
        FCB    $40,$10,$FF,$80,$10      ; 69E6  64 x 16 x 255, upright, type 0
col_box_69EB
        FDB    $0BC8,$0080,$0158        ; 69EB  X 0BC8 Y 0080 height 00D8
        FCB    $38,$38,$28,$00,$01      ; 69F1  56 x 56 x 40, slant X-Y, type 0
col_box_69F6
        FDB    $0C48,$00B8,$0190        ; 69F6  X 0C48 Y 00B8 height 00D8
        FCB    $A0,$28,$28,$00,$01      ; 69FC  160 x 40 x 40, slant X-Y, type 0
col_box_6A01
        FDB    $0C60,$00D0,$01A8        ; 6A01  X 0C60 Y 00D0 height 00D8
        FCB    $B0,$FF,$FF,$80,$04      ; 6A07  176 x 255 x 255, upright, type 0
col_box_6A0C
        FDB    $0C30,$00B0,$0188        ; 6A0C  X 0C30 Y 00B0 height 00D8
        FCB    $3C,$08,$38,$00,$12      ; 6A12  60 x 8 x 56, slant X-Y, type 0
col_box_6A17
        FDB    $0C00,$0058,$0100        ; 6A17  X 0C00 Y 0058 height 00A8
        FCB    $00,$FF,$40,$85,$00      ; 6A1D  256 x 255 x 64, upright, type 5
col_box_6A22
        FDB    $0C00,$00E0,$01D0        ; 6A22  X 0C00 Y 00E0 height 00F0
        FCB    $70,$FF,$FF,$80,$04      ; 6A28  112 x 255 x 255, upright, type 0
col_box_6A2D
        FDB    $0C00,$00B8,$0190        ; 6A2D  X 0C00 Y 00B8 height 00D8
        FCB    $70,$38,$28,$80,$01      ; 6A33  112 x 56 x 40, upright, type 0
col_box_6A38
        FDB    $0D60,$0080,$0170        ; 6A38  X 0D60 Y 0080 height 00F0
        FCB    $A0,$10,$FF,$80,$10      ; 6A3E  160 x 16 x 255, upright, type 0
col_box_6A43
        FDB    $0D14,$00B8,$0190        ; 6A43  X 0D14 Y 00B8 height 00D8
        FCB    $FF,$FF,$28,$80,$01      ; 6A49  255 x 255 x 40, upright, type 0
col_box_6A4E
        FDB    $0D70,$0058,$0100        ; 6A4E  X 0D70 Y 0058 height 00A8
        FCB    $FF,$60,$58,$80,$01      ; 6A54  255 x 96 x 88, upright, type 0
col_box_6A59
        FDB    $0D00,$00D0,$01A8        ; 6A59  X 0D00 Y 00D0 height 00D8
        FCB    $00,$FF,$FF,$80,$04      ; 6A5F  256 x 255 x 255, upright, type 0
col_box_6A64
        FDB    $0D50,$00B0,$0188        ; 6A64  X 0D50 Y 00B0 height 00D8
        FCB    $28,$08,$38,$80,$1C      ; 6A6A  40 x 8 x 56, upright, type 0
col_box_6A6F
        FDB    $0D00,$0058,$0100        ; 6A6F  X 0D00 Y 0058 height 00A8
        FCB    $80,$88,$40,$85,$00      ; 6A75  128 x 136 x 64, upright, type 5
col_box_6A7A
        FDB    $0E00,$0080,$0170        ; 6A7A  X 0E00 Y 0080 height 00F0
        FCB    $00,$10,$FF,$80,$10      ; 6A80  256 x 16 x 255, upright, type 0
col_box_6A85
        FDB    $0E00,$0080,$0170        ; 6A85  X 0E00 Y 0080 height 00F0
        FCB    $00,$FF,$10,$80,$01      ; 6A8B  256 x 255 x 16, upright, type 0
col_box_6A90
        FDB    $0E1C,$0090,$0150        ; 6A90  X 0E1C Y 0090 height 00C0
        FCB    $20,$10,$41,$84,$00      ; 6A96  32 x 16 x 65, upright, type 4
col_box_6A9B
        FDB    $0E00,$00D0,$01C0        ; 6A9B  X 0E00 Y 00D0 height 00F0
        FCB    $58,$FF,$FF,$80,$04      ; 6AA1  88 x 255 x 255, upright, type 0
col_box_6AA6
        FDB    $0E48,$00C0,$01B0        ; 6AA6  X 0E48 Y 00C0 height 00F0
        FCB    $FF,$FF,$FF,$80,$06      ; 6AAC  255 x 255 x 255, upright, type 0
col_box_6AB1
        FDB    $0E88,$00B0,$01A0        ; 6AB1  X 0E88 Y 00B0 height 00F0
        FCB    $30,$28,$20,$80,$0E      ; 6AB7  48 x 40 x 32, upright, type 0
col_box_6ABC
        FDB    $0E90,$00B0,$01A0        ; 6ABC  X 0E90 Y 00B0 height 00F0
        FCB    $20,$28,$30,$80,$0F      ; 6AC2  32 x 40 x 48, upright, type 0
col_box_6AC7
        FDB    $0F00,$0080,$0170        ; 6AC7  X 0F00 Y 0080 height 00F0
        FCB    $00,$10,$FF,$80,$10      ; 6ACD  256 x 16 x 255, upright, type 0
col_box_6AD2
        FDB    $0F00,$0080,$0170        ; 6AD2  X 0F00 Y 0080 height 00F0
        FCB    $00,$FF,$10,$80,$01      ; 6AD8  256 x 255 x 16, upright, type 0
col_box_6ADD
        FDB    $0EF0,$00C0,$01B0        ; 6ADD  X 0EF0 Y 00C0 height 00F0
        FCB    $30,$FF,$FF,$00,$0C      ; 6AE3  48 x 255 x 255, slant X-Y, type 0
col_box_6AE8
        FDB    $0F20,$00D0,$01C0        ; 6AE8  X 0F20 Y 00D0 height 00F0
        FCB    $FF,$FF,$FF,$80,$04      ; 6AEE  255 x 255 x 255, upright, type 0
col_box_6AF3
        FDB    $1000,$0070,$0100        ; 6AF3  X 1000 Y 0070 height 0090
        FCB    $00,$FF,$70,$80,$01      ; 6AF9  256 x 255 x 112, upright, type 0
col_box_6AFE
        FDB    $0FF0,$00D0,$01C0        ; 6AFE  X 0FF0 Y 00D0 height 00F0
        FCB    $A0,$20,$FF,$00,$0C      ; 6B04  160 x 32 x 255, slant X-Y, type 0
col_box_6B09
        FDB    $1090,$00E0,$01D0        ; 6B09  X 1090 Y 00E0 height 00F0
        FCB    $20,$20,$FF,$00,$0C      ; 6B0F  32 x 32 x 255, slant X-Y, type 0
col_box_6B14
        FDB    $10B0,$00F0,$01E0        ; 6B14  X 10B0 Y 00F0 height 00F0
        FCB    $20,$FF,$FF,$00,$0C      ; 6B1A  32 x 255 x 255, slant X-Y, type 0
col_box_6B1F
        FDB    $10D0,$0100,$01F0        ; 6B1F  X 10D0 Y 0100 height 00F0
        FCB    $30,$FF,$FF,$80,$0C      ; 6B25  48 x 255 x 255, upright, type 0
col_box_6B2A
        FDB    $1010,$0070,$00C0        ; 6B2A  X 1010 Y 0070 height 0050
        FCB    $E8,$FF,$B0,$00,$09      ; 6B30  232 x 255 x 176, slant X-Y, type 0
col_box_6B35
        FDB    $1128,$00B0,$0100        ; 6B35  X 1128 Y 00B0 height 0050
        FCB    $FF,$40,$40,$00,$01      ; 6B3B  255 x 64 x 64, slant X-Y, type 0
col_box_6B40
        FDB    $1150,$00E0,$0160        ; 6B40  X 1150 Y 00E0 height 0080
        FCB    $FF,$FF,$FF,$80,$06      ; 6B46  255 x 255 x 255, upright, type 0
col_box_6B4B
        FDB    $1100,$0110,$0200        ; 6B4B  X 1100 Y 0110 height 00F0
        FCB    $80,$FF,$FF,$00,$0C      ; 6B51  128 x 255 x 255, slant X-Y, type 0
col_box_6B56
        FDB    $1240,$00B0,$0100        ; 6B56  X 1240 Y 00B0 height 0050
        FCB    $90,$40,$40,$00,$01      ; 6B5C  144 x 64 x 64, slant X-Y, type 0
col_box_6B61
        FDB    $1200,$00E0,$0160        ; 6B61  X 1200 Y 00E0 height 0080
        FCB    $88,$10,$30,$80,$04      ; 6B67  136 x 16 x 48, upright, type 0
col_box_6B6C
        FDB    $1288,$00E0,$0160        ; 6B6C  X 1288 Y 00E0 height 0080
        FCB    $28,$30,$B0,$80,$05      ; 6B72  40 x 48 x 176, upright, type 0
col_box_6B77
        FDB    $12E0,$00E0,$0160        ; 6B77  X 12E0 Y 00E0 height 0080
        FCB    $30,$30,$B0,$80,$05      ; 6B7D  48 x 48 x 176, upright, type 0
col_box_6B82
        FDB    $12B0,$00E0,$0160        ; 6B82  X 12B0 Y 00E0 height 0080
        FCB    $30,$30,$B0,$83,$05      ; 6B88  48 x 48 x 176, upright, type 3
col_box_6B8D
        FDB    $1200,$00B0,$0100        ; 6B8D  X 1200 Y 00B0 height 0050
        FCB    $80,$40,$40,$80,$01      ; 6B93  128 x 64 x 64, upright, type 0
col_box_6B98
        FDB    $12B0,$00D0,$01FF        ; 6B98  X 12B0 Y 00D0 height 012F
        FCB    $30,$10,$01,$8F,$10      ; 6B9E  48 x 16 x 1, upright, type F
col_box_6BA3
        FDB    $1288,$0100,$0200        ; 6BA3  X 1288 Y 0100 height 0100
        FCB    $FF,$FF,$FF,$80,$04      ; 6BA9  255 x 255 x 255, upright, type 0
col_box_6BAE
        FDB    $1300,$00E0,$0120        ; 6BAE  X 1300 Y 00E0 height 0040
        FCB    $00,$FF,$F0,$80,$01      ; 6BB4  256 x 255 x 240, upright, type 0
col_box_6BB9
        FDB    $12F0,$0100,$0220        ; 6BB9  X 12F0 Y 0100 height 0120
        FCB    $40,$FF,$FF,$00,$0C      ; 6BBF  64 x 255 x 255, slant X-Y, type 0
col_box_6BC4
        FDB    $1348,$0128,$0248        ; 6BC4  X 1348 Y 0128 height 0120
        FCB    $58,$FF,$FF,$00,$0C      ; 6BCA  88 x 255 x 255, slant X-Y, type 0
col_box_6BCF
        FDB    $1398,$0130,$0250        ; 6BCF  X 1398 Y 0130 height 0120
        FCB    $FF,$FF,$FF,$80,$04      ; 6BD5  255 x 255 x 255, upright, type 0
col_box_6BDA
        FDB    $1330,$0110,$0230        ; 6BDA  X 1330 Y 0110 height 0120
        FCB    $50,$28,$30,$00,$0D      ; 6BE0  80 x 40 x 48, slant X-Y, type 0
col_box_6BE5
        FDB    $1380,$00E0,$0180        ; 6BE5  X 1380 Y 00E0 height 00A0
        FCB    $90,$60,$90,$00,$01      ; 6BEB  144 x 96 x 144, slant X-Y, type 0
col_box_6BF0
        FDB    $1400,$0130,$0200        ; 6BF0  X 1400 Y 0130 height 00D0
        FCB    $FF,$FF,$FF,$80,$04      ; 6BF6  255 x 255 x 255, upright, type 0

* X 1500-157F, Y+height 0100-01FF
col_grid_6BFB
        FDB    col_list_7093            ; 6BFB
        FDB    col_list_7093            ; 6BFD
        FDB    col_list_7093            ; 6BFF
        FDB    col_list_708F            ; 6C01
        FDB    col_list_708F            ; 6C03
        FDB    col_list_708F            ; 6C05
        FDB    col_list_708F            ; 6C07
        FDB    col_list_708F            ; 6C09
        FDB    col_list_708F            ; 6C0B
        FDB    col_list_7089            ; 6C0D
        FDB    col_list_7089            ; 6C0F
        FDB    col_list_7081            ; 6C11
        FDB    col_list_7081            ; 6C13
        FDB    col_list_707B            ; 6C15
        FDB    col_list_707B            ; 6C17
        FDB    col_list_707B            ; 6C19
        FDB    col_list_707B            ; 6C1B
        FDB    col_list_707B            ; 6C1D
        FDB    col_list_707B            ; 6C1F
        FDB    col_list_707B            ; 6C21
        FDB    col_list_707B            ; 6C23
        FDB    col_list_707B            ; 6C25
        FDB    col_list_707B            ; 6C27
        FDB    col_list_707B            ; 6C29
        FDB    col_list_707B            ; 6C2B
        FDB    col_list_707B            ; 6C2D
        FDB    col_list_707B            ; 6C2F
        FDB    col_list_707B            ; 6C31
        FDB    col_list_707B            ; 6C33
        FDB    col_list_707B            ; 6C35
        FDB    col_list_707B            ; 6C37
        FDB    col_list_707B            ; 6C39

* X 1580-15FF, Y+height 0100-01FF
col_grid_6C3B
        FDB    col_list_70B7            ; 6C3B
        FDB    col_list_70B7            ; 6C3D
        FDB    col_list_70B7            ; 6C3F
        FDB    col_list_70B3            ; 6C41
        FDB    col_list_70B3            ; 6C43
        FDB    col_list_70B3            ; 6C45
        FDB    col_list_70B3            ; 6C47
        FDB    col_list_70AB            ; 6C49
        FDB    col_list_70AB            ; 6C4B
        FDB    col_list_70AB            ; 6C4D
        FDB    col_list_70AB            ; 6C4F
        FDB    col_list_70A1            ; 6C51
        FDB    col_list_70A1            ; 6C53
        FDB    col_list_7099            ; 6C55
        FDB    col_list_7099            ; 6C57
        FDB    col_list_7099            ; 6C59
        FDB    col_list_7099            ; 6C5B
        FDB    col_list_7099            ; 6C5D
        FDB    col_list_7099            ; 6C5F
        FDB    col_list_7099            ; 6C61
        FDB    col_list_7099            ; 6C63
        FDB    col_list_7099            ; 6C65
        FDB    col_list_7099            ; 6C67
        FDB    col_list_7099            ; 6C69
        FDB    col_list_7099            ; 6C6B
        FDB    col_list_7099            ; 6C6D
        FDB    col_list_7099            ; 6C6F
        FDB    col_list_7099            ; 6C71
        FDB    col_list_7099            ; 6C73
        FDB    col_list_7099            ; 6C75
        FDB    col_list_7099            ; 6C77
        FDB    col_list_7099            ; 6C79

* X 1600-167F, Y+height 0100-01FF
col_grid_6C7B
        FDB    col_list_70CF            ; 6C7B
        FDB    col_list_70CF            ; 6C7D
        FDB    col_list_70CF            ; 6C7F
        FDB    col_list_70CB            ; 6C81
        FDB    col_list_70CB            ; 6C83
        FDB    col_list_70CB            ; 6C85
        FDB    col_list_70CB            ; 6C87
        FDB    col_list_70C3            ; 6C89
        FDB    col_list_70C3            ; 6C8B
        FDB    col_list_70BD            ; 6C8D
        FDB    col_list_70BD            ; 6C8F
        FDB    col_list_70BD            ; 6C91
        FDB    col_list_70BD            ; 6C93
        FDB    col_list_70BD            ; 6C95
        FDB    col_list_70BD            ; 6C97
        FDB    col_list_70BD            ; 6C99
        FDB    col_list_70BD            ; 6C9B
        FDB    col_list_70BD            ; 6C9D
        FDB    col_list_70BD            ; 6C9F
        FDB    col_list_70BD            ; 6CA1
        FDB    col_list_70BD            ; 6CA3
        FDB    col_list_70BD            ; 6CA5
        FDB    col_list_70BD            ; 6CA7
        FDB    col_list_70BD            ; 6CA9
        FDB    col_list_70BD            ; 6CAB
        FDB    col_list_70BD            ; 6CAD
        FDB    col_list_70BD            ; 6CAF
        FDB    col_list_70BD            ; 6CB1
        FDB    col_list_70BD            ; 6CB3
        FDB    col_list_70BD            ; 6CB5
        FDB    col_list_70BD            ; 6CB7
        FDB    col_list_70BD            ; 6CB9

* X 1680-16FF, Y+height 0100-01FF
col_grid_6CBB
        FDB    col_list_70E7            ; 6CBB
        FDB    col_list_70E7            ; 6CBD
        FDB    col_list_70E7            ; 6CBF
        FDB    col_list_70E3            ; 6CC1
        FDB    col_list_70E3            ; 6CC3
        FDB    col_list_70E3            ; 6CC5
        FDB    col_list_70E3            ; 6CC7
        FDB    col_list_70DB            ; 6CC9
        FDB    col_list_70DB            ; 6CCB
        FDB    col_list_70D5            ; 6CCD
        FDB    col_list_70D5            ; 6CCF
        FDB    col_list_70D5            ; 6CD1
        FDB    col_list_70D5            ; 6CD3
        FDB    col_list_70D5            ; 6CD5
        FDB    col_list_70D5            ; 6CD7
        FDB    col_list_70D5            ; 6CD9
        FDB    col_list_70D5            ; 6CDB
        FDB    col_list_70D5            ; 6CDD
        FDB    col_list_70D5            ; 6CDF
        FDB    col_list_70D5            ; 6CE1
        FDB    col_list_70D5            ; 6CE3
        FDB    col_list_70D5            ; 6CE5
        FDB    col_list_70D5            ; 6CE7
        FDB    col_list_70D5            ; 6CE9
        FDB    col_list_70D5            ; 6CEB
        FDB    col_list_70D5            ; 6CED
        FDB    col_list_70D5            ; 6CEF
        FDB    col_list_70D5            ; 6CF1
        FDB    col_list_70D5            ; 6CF3
        FDB    col_list_70D5            ; 6CF5
        FDB    col_list_70D5            ; 6CF7
        FDB    col_list_70D5            ; 6CF9

* X 1700-177F, Y+height 0100-01FF
col_grid_6CFB
        FDB    col_list_7105            ; 6CFB
        FDB    col_list_7105            ; 6CFD
        FDB    col_list_7105            ; 6CFF
        FDB    col_list_70FF            ; 6D01
        FDB    col_list_70F7            ; 6D03
        FDB    col_list_70F7            ; 6D05
        FDB    col_list_70F7            ; 6D07
        FDB    col_list_70F1            ; 6D09
        FDB    col_list_70F1            ; 6D0B
        FDB    col_list_70ED            ; 6D0D
        FDB    col_list_70ED            ; 6D0F
        FDB    col_list_70ED            ; 6D11
        FDB    col_list_70ED            ; 6D13
        FDB    col_list_70ED            ; 6D15
        FDB    col_list_70ED            ; 6D17
        FDB    col_list_70ED            ; 6D19
        FDB    col_list_70ED            ; 6D1B
        FDB    col_list_70ED            ; 6D1D
        FDB    col_list_70ED            ; 6D1F
        FDB    col_list_70ED            ; 6D21
        FDB    col_list_70ED            ; 6D23
        FDB    col_list_70ED            ; 6D25
        FDB    col_list_70ED            ; 6D27
        FDB    col_list_70ED            ; 6D29
        FDB    col_list_70ED            ; 6D2B
        FDB    col_list_70ED            ; 6D2D
        FDB    col_list_70ED            ; 6D2F
        FDB    col_list_70ED            ; 6D31
        FDB    col_list_70ED            ; 6D33
        FDB    col_list_70ED            ; 6D35
        FDB    col_list_70ED            ; 6D37
        FDB    col_list_70ED            ; 6D39

* X 1780-17FF, Y+height 0100-01FF
col_grid_6D3B
        FDB    col_list_7121            ; 6D3B
        FDB    col_list_7121            ; 6D3D
        FDB    col_list_7121            ; 6D3F
        FDB    col_list_711D            ; 6D41
        FDB    col_list_7117            ; 6D43
        FDB    col_list_7117            ; 6D45
        FDB    col_list_7117            ; 6D47
        FDB    col_list_7111            ; 6D49
        FDB    col_list_7111            ; 6D4B
        FDB    col_list_710D            ; 6D4D
        FDB    col_list_710D            ; 6D4F
        FDB    col_list_710D            ; 6D51
        FDB    col_list_710D            ; 6D53
        FDB    col_list_710D            ; 6D55
        FDB    col_list_710D            ; 6D57
        FDB    col_list_710D            ; 6D59
        FDB    col_list_710D            ; 6D5B
        FDB    col_list_710D            ; 6D5D
        FDB    col_list_710D            ; 6D5F
        FDB    col_list_710D            ; 6D61
        FDB    col_list_710D            ; 6D63
        FDB    col_list_710D            ; 6D65
        FDB    col_list_710D            ; 6D67
        FDB    col_list_710D            ; 6D69
        FDB    col_list_710D            ; 6D6B
        FDB    col_list_710D            ; 6D6D
        FDB    col_list_710D            ; 6D6F
        FDB    col_list_710D            ; 6D71
        FDB    col_list_710D            ; 6D73
        FDB    col_list_710D            ; 6D75
        FDB    col_list_710D            ; 6D77
        FDB    col_list_710D            ; 6D79

* X 1800-187F, Y+height 0100-01FF
col_grid_6D7B
        FDB    col_list_7135            ; 6D7B
        FDB    col_list_7135            ; 6D7D
        FDB    col_list_7135            ; 6D7F
        FDB    col_list_7135            ; 6D81
        FDB    col_list_7131            ; 6D83
        FDB    col_list_7131            ; 6D85
        FDB    col_list_7131            ; 6D87
        FDB    col_list_712B            ; 6D89
        FDB    col_list_712B            ; 6D8B
        FDB    col_list_7127            ; 6D8D
        FDB    col_list_7127            ; 6D8F
        FDB    col_list_7127            ; 6D91
        FDB    col_list_7127            ; 6D93
        FDB    col_list_7127            ; 6D95
        FDB    col_list_7127            ; 6D97
        FDB    col_list_7127            ; 6D99
        FDB    col_list_7127            ; 6D9B
        FDB    col_list_7127            ; 6D9D
        FDB    col_list_7127            ; 6D9F
        FDB    col_list_7127            ; 6DA1
        FDB    col_list_7127            ; 6DA3
        FDB    col_list_7127            ; 6DA5
        FDB    col_list_7127            ; 6DA7
        FDB    col_list_7127            ; 6DA9
        FDB    col_list_7127            ; 6DAB
        FDB    col_list_7127            ; 6DAD
        FDB    col_list_7127            ; 6DAF
        FDB    col_list_7127            ; 6DB1
        FDB    col_list_7127            ; 6DB3
        FDB    col_list_7127            ; 6DB5
        FDB    col_list_7127            ; 6DB7
        FDB    col_list_7127            ; 6DB9

* X 1880-18FF, Y+height 0100-01FF
col_grid_6DBB
        FDB    col_list_7157            ; 6DBB
        FDB    col_list_7157            ; 6DBD
        FDB    col_list_7157            ; 6DBF
        FDB    col_list_7157            ; 6DC1
        FDB    col_list_7151            ; 6DC3
        FDB    col_list_7151            ; 6DC5
        FDB    col_list_714D            ; 6DC7
        FDB    col_list_7147            ; 6DC9
        FDB    col_list_7147            ; 6DCB
        FDB    col_list_7147            ; 6DCD
        FDB    col_list_7147            ; 6DCF
        FDB    col_list_713F            ; 6DD1
        FDB    col_list_713F            ; 6DD3
        FDB    col_list_7139            ; 6DD5
        FDB    col_list_7139            ; 6DD7
        FDB    col_list_7139            ; 6DD9
        FDB    col_list_7139            ; 6DDB
        FDB    col_list_7139            ; 6DDD
        FDB    col_list_7139            ; 6DDF
        FDB    col_list_7139            ; 6DE1
        FDB    col_list_7139            ; 6DE3
        FDB    col_list_7139            ; 6DE5
        FDB    col_list_7139            ; 6DE7
        FDB    col_list_7139            ; 6DE9
        FDB    col_list_7139            ; 6DEB
        FDB    col_list_7139            ; 6DED
        FDB    col_list_7139            ; 6DEF
        FDB    col_list_7139            ; 6DF1
        FDB    col_list_7139            ; 6DF3
        FDB    col_list_7139            ; 6DF5
        FDB    col_list_7139            ; 6DF7
        FDB    col_list_7139            ; 6DF9

* X 1900-197F, Y+height 0100-01FF
col_grid_6DFB
        FDB    col_list_7169            ; 6DFB
        FDB    col_list_7169            ; 6DFD
        FDB    col_list_7169            ; 6DFF
        FDB    col_list_7169            ; 6E01
        FDB    col_list_7169            ; 6E03
        FDB    col_list_7169            ; 6E05
        FDB    col_list_7165            ; 6E07
        FDB    col_list_7165            ; 6E09
        FDB    col_list_7165            ; 6E0B
        FDB    col_list_7165            ; 6E0D
        FDB    col_list_7165            ; 6E0F
        FDB    col_list_715F            ; 6E11
        FDB    col_list_715F            ; 6E13
        FDB    col_list_715B            ; 6E15
        FDB    col_list_715B            ; 6E17
        FDB    col_list_715B            ; 6E19
        FDB    col_list_715B            ; 6E1B
        FDB    col_list_715B            ; 6E1D
        FDB    col_list_715B            ; 6E1F
        FDB    col_list_715B            ; 6E21
        FDB    col_list_715B            ; 6E23
        FDB    col_list_715B            ; 6E25
        FDB    col_list_715B            ; 6E27
        FDB    col_list_715B            ; 6E29
        FDB    col_list_715B            ; 6E2B
        FDB    col_list_715B            ; 6E2D
        FDB    col_list_715B            ; 6E2F
        FDB    col_list_715B            ; 6E31
        FDB    col_list_715B            ; 6E33
        FDB    col_list_715B            ; 6E35
        FDB    col_list_715B            ; 6E37
        FDB    col_list_715B            ; 6E39

* X 1980-19FF, Y+height 0100-01FF
col_grid_6E3B
        FDB    col_list_717B            ; 6E3B
        FDB    col_list_717B            ; 6E3D
        FDB    col_list_717B            ; 6E3F
        FDB    col_list_717B            ; 6E41
        FDB    col_list_717B            ; 6E43
        FDB    col_list_717B            ; 6E45
        FDB    col_list_7177            ; 6E47
        FDB    col_list_7177            ; 6E49
        FDB    col_list_7177            ; 6E4B
        FDB    col_list_7177            ; 6E4D
        FDB    col_list_7177            ; 6E4F
        FDB    col_list_7171            ; 6E51
        FDB    col_list_7171            ; 6E53
        FDB    col_list_716D            ; 6E55
        FDB    col_list_716D            ; 6E57
        FDB    col_list_716D            ; 6E59
        FDB    col_list_716D            ; 6E5B
        FDB    col_list_716D            ; 6E5D
        FDB    col_list_716D            ; 6E5F
        FDB    col_list_716D            ; 6E61
        FDB    col_list_716D            ; 6E63
        FDB    col_list_716D            ; 6E65
        FDB    col_list_716D            ; 6E67
        FDB    col_list_716D            ; 6E69
        FDB    col_list_716D            ; 6E6B
        FDB    col_list_716D            ; 6E6D
        FDB    col_list_716D            ; 6E6F
        FDB    col_list_716D            ; 6E71
        FDB    col_list_716D            ; 6E73
        FDB    col_list_716D            ; 6E75
        FDB    col_list_716D            ; 6E77
        FDB    col_list_716D            ; 6E79

* X 1A00-1A7F, Y+height 0100-01FF
col_grid_6E7B
        FDB    col_list_71A1            ; 6E7B
        FDB    col_list_71A1            ; 6E7D
        FDB    col_list_71A1            ; 6E7F
        FDB    col_list_71A1            ; 6E81
        FDB    col_list_71A1            ; 6E83
        FDB    col_list_71A1            ; 6E85
        FDB    col_list_719D            ; 6E87
        FDB    col_list_719D            ; 6E89
        FDB    col_list_719D            ; 6E8B
        FDB    col_list_719D            ; 6E8D
        FDB    col_list_719D            ; 6E8F
        FDB    col_list_7197            ; 6E91
        FDB    col_list_7197            ; 6E93
        FDB    col_list_7197            ; 6E95
        FDB    col_list_7197            ; 6E97
        FDB    col_list_718F            ; 6E99
        FDB    col_list_718F            ; 6E9B
        FDB    col_list_718F            ; 6E9D
        FDB    col_list_718F            ; 6E9F
        FDB    col_list_718F            ; 6EA1
        FDB    col_list_718F            ; 6EA3
        FDB    col_list_7185            ; 6EA5
        FDB    col_list_7185            ; 6EA7
        FDB    col_list_717F            ; 6EA9
        FDB    col_list_717F            ; 6EAB
        FDB    col_list_717F            ; 6EAD
        FDB    col_list_717F            ; 6EAF
        FDB    col_list_717F            ; 6EB1
        FDB    col_list_717F            ; 6EB3
        FDB    col_list_717F            ; 6EB5
        FDB    col_list_717F            ; 6EB7
        FDB    col_list_717F            ; 6EB9

* X 1A80-1AFF, Y+height 0100-01FF
col_grid_6EBB
        FDB    col_list_71C9            ; 6EBB
        FDB    col_list_71C9            ; 6EBD
        FDB    col_list_71C9            ; 6EBF
        FDB    col_list_71C9            ; 6EC1
        FDB    col_list_71C9            ; 6EC3
        FDB    col_list_71C9            ; 6EC5
        FDB    col_list_71C5            ; 6EC7
        FDB    col_list_71C5            ; 6EC9
        FDB    col_list_71C5            ; 6ECB
        FDB    col_list_71C5            ; 6ECD
        FDB    col_list_71C5            ; 6ECF
        FDB    col_list_71C5            ; 6ED1
        FDB    col_list_71C5            ; 6ED3
        FDB    col_list_71C5            ; 6ED5
        FDB    col_list_71C5            ; 6ED7
        FDB    col_list_71C5            ; 6ED9
        FDB    col_list_71C5            ; 6EDB
        FDB    col_list_71C5            ; 6EDD
        FDB    col_list_71C5            ; 6EDF
        FDB    col_list_71C5            ; 6EE1
        FDB    col_list_71C5            ; 6EE3
        FDB    col_list_71B9            ; 6EE5
        FDB    col_list_71B9            ; 6EE7
        FDB    col_list_71AD            ; 6EE9
        FDB    col_list_71AD            ; 6EEB
        FDB    col_list_71A5            ; 6EED
        FDB    col_list_71A5            ; 6EEF
        FDB    col_list_71A5            ; 6EF1
        FDB    col_list_71A5            ; 6EF3
        FDB    col_list_71A5            ; 6EF5
        FDB    col_list_71A5            ; 6EF7
        FDB    col_list_71A5            ; 6EF9

* X 1A00-1A7F, Y+height 0200-02FF
col_grid_6EFB
        FDB    col_list_71CF            ; 6EFB
        FDB    col_list_71CF            ; 6EFD
        FDB    col_list_71CF            ; 6EFF
        FDB    col_list_71CF            ; 6F01
        FDB    col_list_71CF            ; 6F03
        FDB    col_list_71CF            ; 6F05
        FDB    col_list_71CF            ; 6F07
        FDB    col_list_71CF            ; 6F09
        FDB    col_list_71CF            ; 6F0B
        FDB    col_list_71CF            ; 6F0D
        FDB    col_list_71CF            ; 6F0F
        FDB    col_list_71CF            ; 6F11
        FDB    col_list_71CF            ; 6F13
        FDB    col_list_71CF            ; 6F15
        FDB    col_list_71CF            ; 6F17
        FDB    col_list_71CF            ; 6F19
        FDB    col_list_71CF            ; 6F1B
        FDB    col_list_71CF            ; 6F1D
        FDB    col_list_71CF            ; 6F1F
        FDB    col_list_71CF            ; 6F21
        FDB    col_list_71CF            ; 6F23
        FDB    col_list_71CF            ; 6F25
        FDB    col_list_71CF            ; 6F27
        FDB    col_list_71CF            ; 6F29
        FDB    col_list_71CF            ; 6F2B
        FDB    col_list_71CF            ; 6F2D
        FDB    col_list_71CF            ; 6F2F
        FDB    col_list_71CF            ; 6F31
        FDB    col_list_71CF            ; 6F33
        FDB    col_list_71CF            ; 6F35
        FDB    col_list_71CF            ; 6F37
        FDB    col_list_71CF            ; 6F39

* X 1A80-1AFF, Y+height 0200-02FF
col_grid_6F3B
        FDB    col_list_71CF            ; 6F3B
        FDB    col_list_71CF            ; 6F3D
        FDB    col_list_71CF            ; 6F3F
        FDB    col_list_71CF            ; 6F41
        FDB    col_list_71CF            ; 6F43
        FDB    col_list_71CF            ; 6F45
        FDB    col_list_71CF            ; 6F47
        FDB    col_list_71CF            ; 6F49
        FDB    col_list_71CF            ; 6F4B
        FDB    col_list_71CF            ; 6F4D
        FDB    col_list_71CF            ; 6F4F
        FDB    col_list_71CF            ; 6F51
        FDB    col_list_71CF            ; 6F53
        FDB    col_list_71CF            ; 6F55
        FDB    col_list_71CF            ; 6F57
        FDB    col_list_71CF            ; 6F59
        FDB    col_list_71CF            ; 6F5B
        FDB    col_list_71CF            ; 6F5D
        FDB    col_list_71CF            ; 6F5F
        FDB    col_list_71CF            ; 6F61
        FDB    col_list_71CF            ; 6F63
        FDB    col_list_71CF            ; 6F65
        FDB    col_list_71CF            ; 6F67
        FDB    col_list_71CF            ; 6F69
        FDB    col_list_71CF            ; 6F6B
        FDB    col_list_71CF            ; 6F6D
        FDB    col_list_71CF            ; 6F6F
        FDB    col_list_71CF            ; 6F71
        FDB    col_list_71CF            ; 6F73
        FDB    col_list_71CF            ; 6F75
        FDB    col_list_71CF            ; 6F77
        FDB    col_list_71CF            ; 6F79

* X 1B00-1B7F, Y+height 0100-01FF
col_grid_6F7B
        FDB    col_list_7205            ; 6F7B
        FDB    col_list_7205            ; 6F7D
        FDB    col_list_7205            ; 6F7F
        FDB    col_list_7205            ; 6F81
        FDB    col_list_7205            ; 6F83
        FDB    col_list_7205            ; 6F85
        FDB    col_list_7201            ; 6F87
        FDB    col_list_7201            ; 6F89
        FDB    col_list_7201            ; 6F8B
        FDB    col_list_7201            ; 6F8D
        FDB    col_list_7201            ; 6F8F
        FDB    col_list_7201            ; 6F91
        FDB    col_list_7201            ; 6F93
        FDB    col_list_7201            ; 6F95
        FDB    col_list_7201            ; 6F97
        FDB    col_list_7201            ; 6F99
        FDB    col_list_7201            ; 6F9B
        FDB    col_list_71FB            ; 6F9D
        FDB    col_list_71FB            ; 6F9F
        FDB    col_list_71FB            ; 6FA1
        FDB    col_list_71FB            ; 6FA3
        FDB    col_list_71F1            ; 6FA5
        FDB    col_list_71F1            ; 6FA7
        FDB    col_list_71E7            ; 6FA9
        FDB    col_list_71E7            ; 6FAB
        FDB    col_list_71DD            ; 6FAD
        FDB    col_list_71DD            ; 6FAF
        FDB    col_list_71DD            ; 6FB1
        FDB    col_list_71D3            ; 6FB3
        FDB    col_list_71D3            ; 6FB5
        FDB    col_list_71D3            ; 6FB7
        FDB    col_list_71D3            ; 6FB9

* X 1B80-1BFF, Y+height 0100-01FF
col_grid_6FBB
        FDB    col_list_7227            ; 6FBB
        FDB    col_list_7227            ; 6FBD
        FDB    col_list_7227            ; 6FBF
        FDB    col_list_7227            ; 6FC1
        FDB    col_list_7227            ; 6FC3
        FDB    col_list_7227            ; 6FC5
        FDB    col_list_7221            ; 6FC7
        FDB    col_list_7221            ; 6FC9
        FDB    col_list_7221            ; 6FCB
        FDB    col_list_7221            ; 6FCD
        FDB    col_list_7221            ; 6FCF
        FDB    col_list_7219            ; 6FD1
        FDB    col_list_7219            ; 6FD3
        FDB    col_list_7219            ; 6FD5
        FDB    col_list_7219            ; 6FD7
        FDB    col_list_7219            ; 6FD9
        FDB    col_list_7219            ; 6FDB
        FDB    col_list_7219            ; 6FDD
        FDB    col_list_7219            ; 6FDF
        FDB    col_list_7213            ; 6FE1
        FDB    col_list_7213            ; 6FE3
        FDB    col_list_7213            ; 6FE5
        FDB    col_list_7213            ; 6FE7
        FDB    col_list_7213            ; 6FE9
        FDB    col_list_7213            ; 6FEB
        FDB    col_list_720B            ; 6FED
        FDB    col_list_720B            ; 6FEF
        FDB    col_list_720B            ; 6FF1
        FDB    col_list_720B            ; 6FF3
        FDB    col_list_720B            ; 6FF5
        FDB    col_list_720B            ; 6FF7
        FDB    col_list_720B            ; 6FF9

* X 1B00-1B7F, Y+height 0200-02FF
col_grid_6FFB
        FDB    col_list_7233            ; 6FFB
        FDB    col_list_722D            ; 6FFD
        FDB    col_list_722D            ; 6FFF
        FDB    col_list_722D            ; 7001
        FDB    col_list_722D            ; 7003
        FDB    col_list_722D            ; 7005
        FDB    col_list_722D            ; 7007
        FDB    col_list_722D            ; 7009
        FDB    col_list_722D            ; 700B
        FDB    col_list_722D            ; 700D
        FDB    col_list_722D            ; 700F
        FDB    col_list_722D            ; 7011
        FDB    col_list_722D            ; 7013
        FDB    col_list_722D            ; 7015
        FDB    col_list_722D            ; 7017
        FDB    col_list_722D            ; 7019
        FDB    col_list_722D            ; 701B
        FDB    col_list_722D            ; 701D
        FDB    col_list_722D            ; 701F
        FDB    col_list_722D            ; 7021
        FDB    col_list_722D            ; 7023
        FDB    col_list_722D            ; 7025
        FDB    col_list_722D            ; 7027
        FDB    col_list_722D            ; 7029
        FDB    col_list_722D            ; 702B
        FDB    col_list_722D            ; 702D
        FDB    col_list_722D            ; 702F
        FDB    col_list_722D            ; 7031
        FDB    col_list_722D            ; 7033
        FDB    col_list_722D            ; 7035
        FDB    col_list_722D            ; 7037
        FDB    col_list_722D            ; 7039

* X 1B80-1BFF, Y+height 0200-02FF
col_grid_703B
        FDB    col_list_723F            ; 703B
        FDB    col_list_723B            ; 703D
        FDB    col_list_723B            ; 703F
        FDB    col_list_723B            ; 7041
        FDB    col_list_723B            ; 7043
        FDB    col_list_723B            ; 7045
        FDB    col_list_723B            ; 7047
        FDB    col_list_723B            ; 7049
        FDB    col_list_723B            ; 704B
        FDB    col_list_723B            ; 704D
        FDB    col_list_723B            ; 704F
        FDB    col_list_723B            ; 7051
        FDB    col_list_723B            ; 7053
        FDB    col_list_723B            ; 7055
        FDB    col_list_723B            ; 7057
        FDB    col_list_723B            ; 7059
        FDB    col_list_723B            ; 705B
        FDB    col_list_723B            ; 705D
        FDB    col_list_723B            ; 705F
        FDB    col_list_723B            ; 7061
        FDB    col_list_723B            ; 7063
        FDB    col_list_723B            ; 7065
        FDB    col_list_723B            ; 7067
        FDB    col_list_723B            ; 7069
        FDB    col_list_723B            ; 706B
        FDB    col_list_723B            ; 706D
        FDB    col_list_723B            ; 706F
        FDB    col_list_723B            ; 7071
        FDB    col_list_723B            ; 7073
        FDB    col_list_723B            ; 7075
        FDB    col_list_723B            ; 7077
        FDB    col_list_723B            ; 7079
col_list_707B
        FDB    col_box_725B             ; 707B
        FDB    col_box_7266             ; 707D
        FDB    $FFFF                    ; 707F
col_list_7081
        FDB    col_box_7250             ; 7081
        FDB    col_box_725B             ; 7083
        FDB    col_box_7266             ; 7085
        FDB    $FFFF                    ; 7087
col_list_7089
        FDB    col_box_725B             ; 7089
        FDB    col_box_7250             ; 708B
        FDB    $FFFF                    ; 708D
col_list_708F
        FDB    col_box_7250             ; 708F
        FDB    $FFFF                    ; 7091
col_list_7093
        FDB    col_box_7250             ; 7093
        FDB    col_box_7245             ; 7095
        FDB    $FFFF                    ; 7097
col_list_7099
        FDB    col_box_7266             ; 7099
        FDB    col_box_7271             ; 709B
        FDB    col_box_7245             ; 709D
        FDB    $FFFF                    ; 709F
col_list_70A1
        FDB    col_box_7266             ; 70A1
        FDB    col_box_7271             ; 70A3
        FDB    col_box_7250             ; 70A5
        FDB    col_box_7245             ; 70A7
        FDB    $FFFF                    ; 70A9
col_list_70AB
        FDB    col_box_7271             ; 70AB
        FDB    col_box_7250             ; 70AD
        FDB    col_box_7245             ; 70AF
        FDB    $FFFF                    ; 70B1
col_list_70B3
        FDB    col_box_7250             ; 70B3
        FDB    $FFFF                    ; 70B5
col_list_70B7
        FDB    col_box_7250             ; 70B7
        FDB    col_box_7245             ; 70B9
        FDB    $FFFF                    ; 70BB
col_list_70BD
        FDB    col_box_727C             ; 70BD
        FDB    col_box_7292             ; 70BF
        FDB    $FFFF                    ; 70C1
col_list_70C3
        FDB    col_box_727C             ; 70C3
        FDB    col_box_7287             ; 70C5
        FDB    col_box_7292             ; 70C7
        FDB    $FFFF                    ; 70C9
col_list_70CB
        FDB    col_box_7287             ; 70CB
        FDB    $FFFF                    ; 70CD
col_list_70CF
        FDB    col_box_727C             ; 70CF
        FDB    col_box_7287             ; 70D1
        FDB    $FFFF                    ; 70D3
col_list_70D5
        FDB    col_box_727C             ; 70D5
        FDB    col_box_7292             ; 70D7
        FDB    $FFFF                    ; 70D9
col_list_70DB
        FDB    col_box_727C             ; 70DB
        FDB    col_box_7287             ; 70DD
        FDB    col_box_7292             ; 70DF
        FDB    $FFFF                    ; 70E1
col_list_70E3
        FDB    col_box_7287             ; 70E3
        FDB    $FFFF                    ; 70E5
col_list_70E7
        FDB    col_box_727C             ; 70E7
        FDB    col_box_7287             ; 70E9
        FDB    $FFFF                    ; 70EB
col_list_70ED
        FDB    col_box_72B3             ; 70ED
        FDB    $FFFF                    ; 70EF
col_list_70F1
        FDB    col_box_72B3             ; 70F1
        FDB    col_box_72A8             ; 70F3
        FDB    $FFFF                    ; 70F5
col_list_70F7
        FDB    col_box_72A8             ; 70F7
        FDB    col_box_72BE             ; 70F9
        FDB    col_box_729D             ; 70FB
        FDB    $FFFF                    ; 70FD
col_list_70FF
        FDB    col_box_72BE             ; 70FF
        FDB    col_box_72C9             ; 7101
        FDB    $FFFF                    ; 7103
col_list_7105
        FDB    col_box_72BE             ; 7105
        FDB    col_box_72C9             ; 7107
        FDB    col_box_729D             ; 7109
        FDB    $FFFF                    ; 710B
col_list_710D
        FDB    col_box_72B3             ; 710D
        FDB    $FFFF                    ; 710F
col_list_7111
        FDB    col_box_72B3             ; 7111
        FDB    col_box_72A8             ; 7113
        FDB    $FFFF                    ; 7115
col_list_7117
        FDB    col_box_72A8             ; 7117
        FDB    col_box_729D             ; 7119
        FDB    $FFFF                    ; 711B
col_list_711D
        FDB    col_box_72C9             ; 711D
        FDB    $FFFF                    ; 711F
col_list_7121
        FDB    col_box_72C9             ; 7121
        FDB    col_box_729D             ; 7123
        FDB    $FFFF                    ; 7125
col_list_7127
        FDB    col_box_72DF             ; 7127
        FDB    $FFFF                    ; 7129
col_list_712B
        FDB    col_box_72EA             ; 712B
        FDB    col_box_72DF             ; 712D
        FDB    $FFFF                    ; 712F
col_list_7131
        FDB    col_box_72EA             ; 7131
        FDB    $FFFF                    ; 7133
col_list_7135
        FDB    col_box_7300             ; 7135
        FDB    $FFFF                    ; 7137
col_list_7139
        FDB    col_box_72D4             ; 7139
        FDB    col_box_72DF             ; 713B
        FDB    $FFFF                    ; 713D
col_list_713F
        FDB    col_box_72D4             ; 713F
        FDB    col_box_72DF             ; 7141
        FDB    col_box_72F5             ; 7143
        FDB    $FFFF                    ; 7145
col_list_7147
        FDB    col_box_72DF             ; 7147
        FDB    col_box_72F5             ; 7149
        FDB    $FFFF                    ; 714B
col_list_714D
        FDB    col_box_72F5             ; 714D
        FDB    $FFFF                    ; 714F
col_list_7151
        FDB    col_box_72F5             ; 7151
        FDB    col_box_7300             ; 7153
        FDB    $FFFF                    ; 7155
col_list_7157
        FDB    col_box_7300             ; 7157
        FDB    $FFFF                    ; 7159
col_list_715B
        FDB    col_box_7316             ; 715B
        FDB    $FFFF                    ; 715D
col_list_715F
        FDB    col_box_7316             ; 715F
        FDB    col_box_730B             ; 7161
        FDB    $FFFF                    ; 7163
col_list_7165
        FDB    col_box_730B             ; 7165
        FDB    $FFFF                    ; 7167
col_list_7169
        FDB    col_box_7321             ; 7169
        FDB    $FFFF                    ; 716B
col_list_716D
        FDB    col_box_734D             ; 716D
        FDB    $FFFF                    ; 716F
col_list_7171
        FDB    col_box_734D             ; 7171
        FDB    col_box_730B             ; 7173
        FDB    $FFFF                    ; 7175
col_list_7177
        FDB    col_box_730B             ; 7177
        FDB    $FFFF                    ; 7179
col_list_717B
        FDB    col_box_7321             ; 717B
        FDB    $FFFF                    ; 717D
col_list_717F
        FDB    col_box_7342             ; 717F
        FDB    col_box_734D             ; 7181
        FDB    $FFFF                    ; 7183
col_list_7185
        FDB    col_box_7337             ; 7185
        FDB    col_box_7342             ; 7187
        FDB    col_box_734D             ; 7189
        FDB    col_box_7358             ; 718B
        FDB    $FFFF                    ; 718D
col_list_718F
        FDB    col_box_7337             ; 718F
        FDB    col_box_734D             ; 7191
        FDB    col_box_7358             ; 7193
        FDB    $FFFF                    ; 7195
col_list_7197
        FDB    col_box_734D             ; 7197
        FDB    col_box_7337             ; 7199
        FDB    $FFFF                    ; 719B
col_list_719D
        FDB    col_box_7337             ; 719D
        FDB    $FFFF                    ; 719F
col_list_71A1
        FDB    col_box_732C             ; 71A1
        FDB    $FFFF                    ; 71A3
col_list_71A5
        FDB    col_box_7342             ; 71A5
        FDB    col_box_7363             ; 71A7
        FDB    col_box_7384             ; 71A9
        FDB    $FFFF                    ; 71AB
col_list_71AD
        FDB    col_box_7342             ; 71AD
        FDB    col_box_7363             ; 71AF
        FDB    col_box_7384             ; 71B1
        FDB    col_box_7379             ; 71B3
        FDB    col_box_736E             ; 71B5
        FDB    $FFFF                    ; 71B7
col_list_71B9
        FDB    col_box_7342             ; 71B9
        FDB    col_box_7363             ; 71BB
        FDB    col_box_7379             ; 71BD
        FDB    col_box_736E             ; 71BF
        FDB    col_box_7337             ; 71C1
        FDB    $FFFF                    ; 71C3
col_list_71C5
        FDB    col_box_7337             ; 71C5
        FDB    $FFFF                    ; 71C7
col_list_71C9
        FDB    col_box_7337             ; 71C9
        FDB    col_box_732C             ; 71CB
        FDB    $FFFF                    ; 71CD
col_list_71CF
        FDB    col_box_738F             ; 71CF
        FDB    $FFFF                    ; 71D1
col_list_71D3
        FDB    col_box_73B0             ; 71D3
        FDB    col_box_73C6             ; 71D5
        FDB    col_box_7363             ; 71D7
        FDB    col_box_7384             ; 71D9
        FDB    $FFFF                    ; 71DB
col_list_71DD
        FDB    col_box_73B0             ; 71DD
        FDB    col_box_73C6             ; 71DF
        FDB    col_box_7363             ; 71E1
        FDB    col_box_7384             ; 71E3
        FDB    $FFFF                    ; 71E5
col_list_71E7
        FDB    col_box_73B0             ; 71E7
        FDB    col_box_7363             ; 71E9
        FDB    col_box_7384             ; 71EB
        FDB    col_box_7379             ; 71ED
        FDB    $FFFF                    ; 71EF
col_list_71F1
        FDB    col_box_73B0             ; 71F1
        FDB    col_box_7363             ; 71F3
        FDB    col_box_7379             ; 71F5
        FDB    col_box_73A5             ; 71F7
        FDB    $FFFF                    ; 71F9
col_list_71FB
        FDB    col_box_73B0             ; 71FB
        FDB    col_box_73A5             ; 71FD
        FDB    $FFFF                    ; 71FF
col_list_7201
        FDB    col_box_73A5             ; 7201
        FDB    $FFFF                    ; 7203
col_list_7205
        FDB    col_box_73A5             ; 7205
        FDB    col_box_739A             ; 7207
        FDB    $FFFF                    ; 7209
col_list_720B
        FDB    col_box_73B0             ; 720B
        FDB    col_box_73BB             ; 720D
        FDB    col_box_73C6             ; 720F
        FDB    $FFFF                    ; 7211
col_list_7213
        FDB    col_box_73B0             ; 7213
        FDB    col_box_73BB             ; 7215
        FDB    $FFFF                    ; 7217
col_list_7219
        FDB    col_box_73B0             ; 7219
        FDB    col_box_73BB             ; 721B
        FDB    col_box_73A5             ; 721D
        FDB    $FFFF                    ; 721F
col_list_7221
        FDB    col_box_73A5             ; 7221
        FDB    col_box_73BB             ; 7223
        FDB    $FFFF                    ; 7225
col_list_7227
        FDB    col_box_73BB             ; 7227
        FDB    col_box_739A             ; 7229
        FDB    $FFFF                    ; 722B
col_list_722D
        FDB    col_box_73DC             ; 722D
        FDB    col_box_73D1             ; 722F
        FDB    $FFFF                    ; 7231
col_list_7233
        FDB    col_box_73DC             ; 7233
        FDB    col_box_73D1             ; 7235
        FDB    col_box_73C6             ; 7237
        FDB    $FFFF                    ; 7239
col_list_723B
        FDB    col_box_73D1             ; 723B
        FDB    $FFFF                    ; 723D
col_list_723F
        FDB    col_box_73D1             ; 723F
        FDB    col_box_73C6             ; 7241
        FDB    $FFFF                    ; 7243
col_box_7245
        FDB    $1500,$0000,$00F0        ; 7245  X 1500 Y 0000 height 00F0
        FCB    $00,$10,$FF,$80,$10      ; 724B  256 x 16 x 255, upright, type 0
col_box_7250
        FDB    $1500,$0000,$00F0        ; 7250  X 1500 Y 0000 height 00F0
        FCB    $00,$70,$10,$80,$01      ; 7256  256 x 112 x 16, upright, type 0
col_box_725B
        FDB    $14F0,$0050,$0140        ; 725B  X 14F0 Y 0050 height 00F0
        FCB    $10,$20,$FF,$00,$08      ; 7261  16 x 32 x 255, slant X-Y, type 0
col_box_7266
        FDB    $1500,$0060,$0150        ; 7266  X 1500 Y 0060 height 00F0
        FCB    $C0,$10,$FF,$80,$04      ; 726C  192 x 16 x 255, upright, type 0
col_box_7271
        FDB    $15D0,$0040,$0130        ; 7271  X 15D0 Y 0040 height 00F0
        FCB    $FF,$30,$FF,$40,$06      ; 7277  255 x 48 x 255, slant X+Y, type 0
col_box_727C
        FDB    $1600,$0000,$00F0        ; 727C  X 1600 Y 0000 height 00F0
        FCB    $00,$10,$FF,$80,$10      ; 7282  256 x 16 x 255, upright, type 0
col_box_7287
        FDB    $1600,$0000,$00F0        ; 7287  X 1600 Y 0000 height 00F0
        FCB    $00,$50,$10,$80,$01      ; 728D  256 x 80 x 16, upright, type 0
col_box_7292
        FDB    $1600,$0040,$0130        ; 7292  X 1600 Y 0040 height 00F0
        FCB    $00,$10,$FF,$80,$04      ; 7298  256 x 16 x 255, upright, type 0
col_box_729D
        FDB    $1700,$0000,$00F0        ; 729D  X 1700 Y 0000 height 00F0
        FCB    $00,$10,$FF,$80,$10      ; 72A3  256 x 16 x 255, upright, type 0
col_box_72A8
        FDB    $1700,$0030,$0100        ; 72A8  X 1700 Y 0030 height 00D0
        FCB    $00,$40,$30,$80,$01      ; 72AE  256 x 64 x 48, upright, type 0
col_box_72B3
        FDB    $1700,$0040,$0130        ; 72B3  X 1700 Y 0040 height 00F0
        FCB    $00,$30,$FF,$8D,$0C      ; 72B9  256 x 48 x 255, upright, type D
col_box_72BE
        FDB    $16D0,$0000,$00D0        ; 72BE  X 16D0 Y 0000 height 00D0
        FCB    $30,$30,$30,$00,$01      ; 72C4  48 x 48 x 48, slant X-Y, type 0
col_box_72C9
        FDB    $1700,$FFF0,$00D0        ; 72C9  X 1700 Y FFF0 height 00E0
        FCB    $00,$30,$10,$86,$00      ; 72CF  256 x 48 x 16, upright, type 6
col_box_72D4
        FDB    $1800,$0060,$0150        ; 72D4  X 1800 Y 0060 height 00F0
        FCB    $00,$10,$FF,$80,$04      ; 72DA  256 x 16 x 255, upright, type 0
col_box_72DF
        FDB    $1800,$0040,$0130        ; 72DF  X 1800 Y 0040 height 00F0
        FCB    $E0,$30,$FF,$8D,$0C      ; 72E5  224 x 48 x 255, upright, type D
col_box_72EA
        FDB    $1800,$0030,$0100        ; 72EA  X 1800 Y 0030 height 00D0
        FCB    $80,$40,$30,$80,$01      ; 72F0  128 x 64 x 48, upright, type 0
col_box_72F5
        FDB    $1840,$0030,$0100        ; 72F5  X 1840 Y 0030 height 00D0
        FCB    $B0,$40,$30,$00,$01      ; 72FB  176 x 64 x 48, slant X-Y, type 0
col_box_7300
        FDB    $1800,$0010,$00F0        ; 7300  X 1800 Y 0010 height 00E0
        FCB    $00,$30,$10,$86,$00      ; 7306  256 x 48 x 16, upright, type 6
col_box_730B
        FDB    $1900,$0040,$0100        ; 730B  X 1900 Y 0040 height 00C0
        FCB    $00,$30,$40,$80,$01      ; 7311  256 x 48 x 64, upright, type 0
col_box_7316
        FDB    $1900,$0060,$0150        ; 7316  X 1900 Y 0060 height 00F0
        FCB    $00,$10,$FF,$80,$04      ; 731C  256 x 16 x 255, upright, type 0
col_box_7321
        FDB    $1900,$0010,$00F0        ; 7321  X 1900 Y 0010 height 00E0
        FCB    $00,$30,$10,$86,$00      ; 7327  256 x 48 x 16, upright, type 6
col_box_732C
        FDB    $1A00,$0010,$00F0        ; 732C  X 1A00 Y 0010 height 00E0
        FCB    $00,$30,$10,$86,$00      ; 7332  256 x 48 x 16, upright, type 6
col_box_7337
        FDB    $1A00,$0040,$0100        ; 7337  X 1A00 Y 0040 height 00C0
        FCB    $00,$80,$40,$80,$01      ; 733D  256 x 128 x 64, upright, type 0
col_box_7342
        FDB    $1A40,$00B0,$0190        ; 7342  X 1A40 Y 00B0 height 00E0
        FCB    $80,$30,$FF,$80,$04      ; 7348  128 x 48 x 255, upright, type 0
col_box_734D
        FDB    $1910,$0060,$0150        ; 734D  X 1910 Y 0060 height 00F0
        FCB    $F0,$60,$FF,$00,$0C      ; 7353  240 x 96 x 255, slant X-Y, type 0
col_box_7358
        FDB    $1A20,$0080,$0140        ; 7358  X 1A20 Y 0080 height 00C0
        FCB    $20,$30,$41,$07,$00      ; 735E  32 x 48 x 65, slant X-Y, type 7
col_box_7363
        FDB    $1AF0,$00B0,$0190        ; 7363  X 1AF0 Y 00B0 height 00E0
        FCB    $80,$10,$FF,$80,$14      ; 7369  128 x 16 x 255, upright, type 0
col_box_736E
        FDB    $1AC0,$00B0,$0180        ; 736E  X 1AC0 Y 00B0 height 00D0
        FCB    $30,$10,$30,$80,$04      ; 7374  48 x 16 x 48, upright, type 0
col_box_7379
        FDB    $1AC0,$00B0,$0180        ; 7379  X 1AC0 Y 00B0 height 00D0
        FCB    $A0,$30,$20,$80,$01      ; 737F  160 x 48 x 32, upright, type 0
col_box_7384
        FDB    $1AC0,$00D0,$0180        ; 7384  X 1AC0 Y 00D0 height 00B0
        FCB    $B0,$10,$FF,$80,$04      ; 738A  176 x 16 x 255, upright, type 0
col_box_738F
        FDB    $1A00,$00D0,$01F0        ; 738F  X 1A00 Y 00D0 height 0120
        FCB    $00,$10,$FF,$80,$04      ; 7395  256 x 16 x 255, upright, type 0
col_box_739A
        FDB    $1B00,$0010,$00F0        ; 739A  X 1B00 Y 0010 height 00E0
        FCB    $C0,$30,$10,$86,$00      ; 73A0  192 x 48 x 16, upright, type 6
col_box_73A5
        FDB    $1B00,$0040,$0100        ; 73A5  X 1B00 Y 0040 height 00C0
        FCB    $C0,$80,$40,$80,$05      ; 73AB  192 x 128 x 64, upright, type 0
col_box_73B0
        FDB    $1BC0,$0050,$0140        ; 73B0  X 1BC0 Y 0050 height 00F0
        FCB    $10,$70,$FF,$40,$02      ; 73B6  16 x 112 x 255, slant X+Y, type 0
col_box_73BB
        FDB    $1BB0,$0010,$00F0        ; 73BB  X 1BB0 Y 0010 height 00E0
        FCB    $50,$60,$FF,$80,$02      ; 73C1  80 x 96 x 255, upright, type 0
col_box_73C6
        FDB    $1B80,$0088,$01D8        ; 73C6  X 1B80 Y 0088 height 0150
        FCB    $FF,$18,$10,$40,$01      ; 73CC  255 x 24 x 16, slant X+Y, type 0
col_box_73D1
        FDB    $1B40,$00A0,$01F0        ; 73D1  X 1B40 Y 00A0 height 0150
        FCB    $FF,$20,$FF,$40,$06      ; 73D7  255 x 32 x 255, slant X+Y, type 0
col_box_73DC
        FDB    $1B00,$00B0,$0200        ; 73DC  X 1B00 Y 00B0 height 0150
        FCB    $40,$10,$FF,$80,$04      ; 73E2  64 x 16 x 255, upright, type 0

* Leftover of an older build up to $77FF: not executed and not read
        FCB    $E7,$F3,$6F,$E9,$73,$F3,$6F,$E9,$73,$FB,$6F,$E9,$01,$01,$77,$D5 ; 73E7
        FCB    $78,$81,$74,$03,$00,$00,$77,$D5,$78,$49,$6F,$F1,$FF,$03,$00,$01 ; 73F7
        FCB    $01,$FD,$74,$15,$6F,$E9,$74,$15,$6F,$E9,$74,$15,$6F,$E9,$00,$00 ; 7407
        FCB    $77,$A1,$78,$49,$6F,$F1,$74,$29,$6F,$E9,$74,$29,$6F,$E9,$74,$29 ; 7417
        FCB    $6F,$E9,$00,$00,$77,$D1,$78,$49,$6F,$F1,$74,$3D,$6F,$E9,$74,$3D ; 7427
        FCB    $6F,$E9,$74,$3D,$6F,$E9,$00,$00,$77,$A5,$78,$49,$6F,$F1,$74,$51 ; 7437
        FCB    $6F,$E9,$74,$51,$6F,$E9,$74,$51,$6F,$E9,$00,$00,$77,$D9,$78,$49 ; 7447
        FCB    $6F,$F1,$6F,$E9,$6F,$E9,$74,$65,$6F,$E9,$6F,$E9,$6F,$E9,$00,$00 ; 7457
        FCB    $77,$FD,$78,$49,$6F,$F1,$6F,$E9,$6F,$E9,$6F,$E9,$74,$79,$6F,$E9 ; 7467
        FCB    $6F,$E9,$00,$00,$78,$11,$78,$49,$6F,$F1,$74,$8D,$6F,$E9,$74,$8D ; 7477
        FCB    $74,$95,$6F,$E9,$6F,$E9,$00,$00,$77,$B5,$78,$49,$6F,$F1,$00,$00 ; 7487
        FCB    $78,$11,$78,$49,$6F,$F1,$74,$A9,$6F,$E9,$74,$A9,$74,$B1,$6F,$E9 ; 7497
        FCB    $6F,$E9,$01,$03,$77,$B5,$78,$71,$74,$B9,$00,$00,$78,$11,$78,$49 ; 74A7
        FCB    $6F,$F1,$FF,$01,$00,$01,$01,$FD,$74,$CB,$6F,$E9,$74,$CB,$6F,$E9 ; 74B7
        FCB    $6F,$E9,$6F,$E9,$00,$00,$77,$D1,$78,$49,$6F,$F1,$74,$DF,$6F,$E9 ; 74C7
        FCB    $74,$DF,$6F,$E9,$6F,$E9,$6F,$E9,$00,$00,$77,$F1,$78,$49,$6F,$F1 ; 74D7
        FCB    $74,$F3,$6F,$E9,$74,$FB,$6F,$E9,$6F,$E9,$6F,$E9,$01,$04,$77,$F5 ; 74E7
        FCB    $78,$75,$75,$09,$01,$04,$77,$F5,$78,$75,$75,$03,$FF,$01,$00,$01 ; 74F7
        FCB    $01,$FD,$FF,$01,$00,$01,$01,$FD,$75,$1B,$6F,$E9,$75,$1B,$6F,$E9 ; 7507
        FCB    $6F,$E9,$6F,$E9,$00,$00,$77,$D5,$78,$49,$6F,$F1,$75,$2F,$6F,$E9 ; 7517
        FCB    $75,$2F,$6F,$E9,$75,$2F,$6F,$E9,$00,$00,$77,$E9,$78,$49,$6F,$F1 ; 7527
        FCB    $75,$43,$6F,$E9,$75,$43,$75,$4B,$75,$43,$6F,$E9,$00,$00,$77,$A1 ; 7537
        FCB    $78,$49,$6F,$F1,$00,$00,$78,$09,$78,$49,$6F,$F1,$75,$5F,$6F,$E9 ; 7547
        FCB    $75,$5F,$75,$67,$75,$5F,$6F,$E9,$00,$00,$77,$A1,$78,$49,$6F,$F1 ; 7557
        FCB    $00,$00,$77,$F9,$78,$49,$6F,$F1,$75,$7B,$6F,$E9,$75,$7B,$6F,$E9 ; 7567
        FCB    $75,$7B,$6F,$E9,$01,$05,$77,$C5,$78,$79,$75,$83,$03,$59,$01,$01 ; 7577
        FCB    $FC,$00,$08,$59,$01,$01,$FC,$00,$09,$59,$01,$01,$FC,$00,$22,$59 ; 7587
        FCB    $01,$01,$FC,$00,$23,$59,$01,$01,$FC,$00,$03,$5B,$01,$01,$FC,$00 ; 7597
        FCB    $08,$5B,$01,$01,$FC,$00,$09,$5B,$01,$01,$FC,$00,$22,$5B,$01,$01 ; 75A7
        FCB    $FC,$00,$23,$5B,$01,$01,$FC,$00,$FF,$01,$00,$01,$01,$FD,$75,$D1 ; 75B7
        FCB    $6F,$E9,$75,$D1,$75,$D9,$75,$D1,$6F,$E9,$00,$00,$77,$A1,$78,$49 ; 75C7
        FCB    $6F,$F1,$01,$01,$78,$01,$78,$8D,$75,$E1,$FF,$01,$00,$01,$01,$FD ; 75D7
        FCB    $75,$F3,$6F,$E9,$75,$F3,$75,$FB,$75,$F3,$6F,$E9,$00,$00,$77,$E1 ; 75E7
        FCB    $78,$49,$6F,$F1,$00,$00,$78,$15,$78,$49,$6F,$F1,$76,$0F,$6F,$E9 ; 75F7
        FCB    $76,$0F,$76,$17,$76,$0F,$6F,$E9,$00,$00,$77,$E5,$78,$49,$6F,$F1 ; 7607
        FCB    $00,$00,$78,$19,$78,$49,$6F,$F1,$76,$2B,$6F,$E9,$76,$2B,$76,$33 ; 7617
        FCB    $76,$2B,$6F,$E9,$00,$00,$77,$C5,$78,$49,$6F,$F1,$00,$00,$78,$25 ; 7627
        FCB    $78,$49,$6F,$F1,$76,$47,$6F,$E9,$76,$47,$76,$4F,$76,$47,$6F,$E9 ; 7637
        FCB    $00,$00,$77,$D5,$78,$49,$6F,$F1,$00,$00,$78,$1D,$78,$49,$6F,$F1 ; 7647
        FCB    $76,$63,$6F,$E9,$76,$63,$76,$4F,$76,$63,$6F,$E9,$00,$00,$77,$D5 ; 7657
        FCB    $78,$49,$6F,$F1,$76,$77,$6F,$E9,$76,$77,$76,$4F,$76,$77,$6F,$E9 ; 7667
        FCB    $00,$00,$77,$D5,$78,$49,$6F,$F1,$76,$8B,$6F,$E9,$76,$8B,$76,$4F ; 7677
        FCB    $76,$8B,$6F,$E9,$00,$00,$77,$D5,$78,$49,$6F,$F1,$76,$9F,$6F,$E9 ; 7687
        FCB    $76,$9F,$76,$4F,$76,$9F,$6F,$E9,$00,$00,$77,$D5,$78,$49,$6F,$F1 ; 7697
        FCB    $76,$B3,$6F,$E9,$76,$B3,$76,$4F,$76,$B3,$6F,$E9,$00,$00,$77,$D5 ; 76A7
        FCB    $78,$49,$6F,$F1,$76,$C7,$6F,$E9,$76,$C7,$76,$4F,$76,$C7,$6F,$E9 ; 76B7
        FCB    $00,$00,$77,$D5,$78,$49,$6F,$F1,$76,$DB,$6F,$E9,$76,$DB,$76,$4F ; 76C7
        FCB    $76,$DB,$6F,$E9,$00,$00,$77,$D5,$78,$49,$6F,$F1,$76,$EF,$6F,$E9 ; 76D7
        FCB    $76,$EF,$76,$4F,$76,$EF,$6F,$E9,$00,$00,$77,$B9,$78,$49,$6F,$F1 ; 76E7
        FCB    $77,$3B,$6F,$E9,$77,$3B,$6F,$E9,$77,$3B,$6F,$E9,$00,$00,$77,$95 ; 76F7
        FCB    $78,$49,$6F,$F1,$6F,$E9,$6F,$E9,$6F,$E9,$6F,$E9,$6F,$E9,$6F,$E9 ; 7707
        FCB    $6F,$E9,$6F,$E9,$6F,$E9,$6F,$E9,$6F,$E9,$6F,$E9,$6F,$E9,$6F,$E9 ; 7717
        FCB    $6F,$E9,$6F,$E9,$6F,$E9,$6F,$E9,$77,$3B,$6F,$E9,$77,$3B,$6F,$E9 ; 7727
        FCB    $77,$3B,$6F,$E9,$00,$00,$77,$BD,$78,$49,$6F,$F1,$77,$3B,$6F,$E9 ; 7737
        FCB    $77,$3B,$6F,$E9,$77,$3B,$6F,$E9,$77,$3B,$6F,$E9,$77,$3B,$6F,$E9 ; 7747
        FCB    $77,$3B,$6F,$E9,$77,$3B,$6F,$E9,$77,$3B,$6F,$E9,$77,$3B,$6F,$E9 ; 7757
        FCB    $6F,$E9,$6F,$E9,$77,$73,$6F,$E9,$77,$73,$6F,$E9,$01,$04,$77,$BD ; 7767
        FCB    $78,$49,$6F,$F1,$6F,$E9,$6F,$E9,$77,$87,$6F,$E9,$77,$87,$6F,$E9 ; 7777
        FCB    $01,$04,$77,$BD,$78,$7D,$77,$8F,$FF,$03,$00,$03,$01,$FD,$00,$00 ; 7787
        FCB    $00,$00,$08,$00,$20,$0C,$00,$10,$0C,$38,$00,$00,$0C,$38,$00,$00 ; 7797
        FCB    $08,$38,$00,$10,$0C,$28,$00,$10,$10,$28,$00,$00,$08,$38,$00,$20 ; 77A7
        FCB    $10,$10,$00,$10,$10,$20,$00,$00,$08,$38,$FC,$00,$0C,$38,$FC,$00 ; 77B7
        FCB    $08,$38,$F8,$00,$28,$38,$F8,$10,$10,$18,$F8,$00,$08,$38,$F8,$00 ; 77C7
        FCB    $10,$38,$FA,$08,$0A,$2A,$F8,$18,$0C,$20,$F8,$00,$10,$20,$F8,$00 ; 77D7
        FCB    $10,$30,$F8,$08,$10,$18,$F0,$10,$10,$18,$F0,$00,$10,$38,$F0,$18 ; 77E7
        FCB    $10,$20,$04,$10,$10,$30,$00,$00,$10 ; 77F7

* Vector: fade to black in the ending, called once per frame of the ending scene (b3:7180)
b4_fade_update
        JMP    fade_update              ; 7800 7e780c

* Vector: colours of the title letters for step $0AF8, called from b0:49DC and b0:49F7
b4_intro_palette
        JMP    intro_palette_load       ; 7803 7e7bbe

* Vector: same as $7803; its bank call stub at $FFBF has no caller
b4_intro_palette_2
        JMP    intro_palette_load       ; 7806 7e7bbe  never executed: no caller

* Vector: the two fires in the wall niches at the start of mission 4
b4_bg_anim_update
        JMP    bg_anim_update           ; 7809 7e7d9d

* Fade to black at the end of the ending: waits until the pair scene is over (ending_flags b7), then one step every 32 frames.
* fade_state: b7 = started, b0 = finished. Out: ending_flags b6 when finished.
fade_update
        LDA    ending_flags             ; 780C b60b03
        BITA   #$80                     ; 780F 8580  $0B03 b7: the ending scene has finished
        BPL    b4_loc_782F              ; 7811 2a1c  b7 of ending_flags is the sign: scene still running
        LDA    fade_state               ; 7813 b60b11
        BITA   #$01                     ; 7816 8501  already done
        BNE    b4_loc_782F              ; 7818 2615  finished
        BITA   #$80                     ; 781A 8580
        BNE    b4_loc_782C              ; 781C 260e  running
        CLR    fade_timer               ; 781E 7f0b12  first frame: start with step 0
        CLR    fade_step                ; 7821 7f0b13
        LDA    fade_state               ; 7824 b60b11
        ORA    #$80                     ; 7827 8a80
        STA    fade_state               ; 7829 b70b11
b4_loc_782C
        JSR    fade_tick                ; 782C bd7830
b4_loc_782F
        RTS                             ; 782F 39

* One frame of the fade: every 32 frames the next darker set of the five palette rows 0, 2, 5, 6, 7 of the background.
* The first call of step n loads set n (1-5); set 0 is never loaded. After 6 * 32 frames ending_flags b6 = fade finished.
fade_tick
        INC    fade_timer               ; 7830 7c0b12
        LDA    fade_timer               ; 7833 b60b12
        CMPA   #$20                     ; 7836 8120  32 frames per step
        BNE    b4_loc_7886              ; 7838 264c
        CLR    fade_timer               ; 783A 7f0b12  next step
        INC    fade_step                ; 783D 7c0b13
        LDA    fade_step                ; 7840 b60b13
        CMPA   #$06                     ; 7843 8106  step 6: all sets shown
        BCS    b4_loc_7859              ; 7845 2512
        LDA    fade_state               ; 7847 b60b11
        ORA    #$01                     ; 784A 8a01  fade finished
        STA    fade_state               ; 784C b70b11
        LDA    ending_flags             ; 784F b60b03
        ORA    #$40                     ; 7852 8a40  lets the staff roll start (b3:7590)
        STA    ending_flags             ; 7854 b70b03
        BRA    b4_loc_7886              ; 7857 202d
b4_loc_7859
        LDX    #fade_sets               ; 7859 8e7892  X = colours of the step
        LDB    fade_step                ; 785C f60b13
        LSLB                            ; 785F 58
        LDX    B,X                      ; 7860 ae85
        LDY    #fade_rows               ; 7862 108e7887
        LDA    ,Y+                      ; 7866 a6a0  5 rows
        STA    <tmp0                    ; 7868 9700
b4_loc_786A
        LDD    ,Y++                     ; 786A eca1  palette address of the row
        PSHS   Y                        ; 786C 3420
        TFR    D,Y                      ; 786E 1f02
        LDA    #$10                     ; 7870 8610  16 colours per row
        STA    <tmp1                    ; 7872 9701
b4_loc_7874
        LDD    ,X++                     ; 7874 ec81  A = green and red, B = blue
        STB    >pal_offset,Y            ; 7876 e7a90200  blue half of the palette, $200 above
        STA    ,Y+                      ; 787A a7a0  green and red
        DEC    <tmp1                    ; 787C 0a01
        BNE    b4_loc_7874              ; 787E 26f4
        PULS   Y                        ; 7880 3520
        DEC    <tmp0                    ; 7882 0a00  next row
        BNE    b4_loc_786A              ; 7884 26e4
b4_loc_7886
        RTS                             ; 7886 39

* number of rows, then their palette addresses ($1100 = background row 0, $10 per row)
fade_rows
        FCB    $05                      ; 7887
        FDB    $1100,$1120,$1150,$1160,$1170 ; 7888

* colour sets for steps 0-5: 5 rows of 16 colours, 2 bytes per colour: green * 16 + red, blue. Step 0 is not used: the step is
* counted up before the first load
fade_sets
        FDB    fade_set_1               ; 7892
        FDB    fade_set_1               ; 7894
        FDB    fade_set_2               ; 7896
        FDB    fade_set_3               ; 7898
        FDB    fade_set_4               ; 789A
        FDB    fade_set_5               ; 789C

* step 1 = 1/6 darker than the normal colours; per row the 16 colours of rows 0, 2, 5, 6, 7
fade_set_1
        FCB    $00,$00,$00,$00,$AC,$06,$8B,$04,$6A,$03,$58,$02,$47,$02,$36,$02 ; 789E
        FCB    $25,$01,$14,$00,$13,$00,$02,$00,$01,$00,$BB,$0C,$55,$06,$88,$09 ; 78AE
        FCB    $00,$00,$00,$00,$11,$00,$22,$01,$33,$02,$44,$03,$55,$04,$66,$05 ; 78BE
        FCB    $77,$06,$88,$07,$BB,$0A,$99,$08,$BB,$0D,$DB,$0D,$09,$02,$4D,$06 ; 78CE
        FCB    $00,$00,$06,$00,$07,$00,$08,$00,$09,$00,$0A,$00,$0B,$00,$8B,$04 ; 78DE
        FCB    $6A,$03,$58,$02,$47,$02,$36,$02,$25,$01,$14,$00,$13,$00,$01,$00 ; 78EE
        FCB    $00,$00,$00,$00,$DD,$0B,$DD,$01,$9C,$00,$6B,$02,$79,$03,$69,$03 ; 78FE
        FCB    $57,$03,$46,$02,$35,$01,$24,$01,$13,$00,$01,$00,$DD,$07,$0D,$00 ; 790E
        FCB    $00,$00,$00,$00,$DD,$0B,$DD,$01,$9C,$00,$6B,$02,$79,$03,$D6,$0C ; 791E
        FCB    $57,$03,$46,$02,$35,$01,$24,$01,$13,$00,$01,$00,$DD,$07,$0D,$00 ; 792E
fade_set_2
        FCB    $00,$00,$00,$00,$8A,$03,$69,$02,$48,$01,$36,$00,$25,$00,$14,$00 ; 793E
        FCB    $03,$00,$02,$00,$01,$00,$00,$00,$00,$00,$99,$0A,$33,$04,$66,$07 ; 794E
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$11,$00,$22,$01,$33,$02,$44,$03 ; 795E
        FCB    $55,$04,$66,$05,$99,$08,$77,$06,$99,$0B,$B9,$0B,$07,$00,$2B,$04 ; 796E
        FCB    $00,$00,$04,$00,$05,$00,$06,$00,$07,$00,$08,$00,$09,$00,$69,$02 ; 797E
        FCB    $48,$01,$36,$00,$25,$00,$14,$00,$03,$00,$02,$00,$01,$00,$00,$00 ; 798E
        FCB    $00,$00,$00,$00,$BB,$09,$BB,$00,$7A,$00,$49,$00,$57,$01,$47,$01 ; 799E
        FCB    $35,$01,$24,$00,$13,$00,$02,$00,$01,$00,$00,$00,$BB,$05,$0B,$00 ; 79AE
        FCB    $00,$00,$00,$00,$BB,$09,$BB,$00,$7A,$00,$49,$00,$57,$01,$B4,$0A ; 79BE
        FCB    $35,$01,$24,$00,$13,$00,$02,$00,$01,$00,$00,$00,$BB,$05,$0B,$00 ; 79CE
fade_set_3
        FCB    $00,$00,$00,$00,$68,$01,$47,$00,$26,$00,$14,$00,$03,$00,$02,$00 ; 79DE
        FCB    $01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$77,$08,$11,$02,$44,$05 ; 79EE
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$11,$00,$22,$01 ; 79FE
        FCB    $33,$02,$44,$03,$77,$06,$55,$04,$77,$09,$97,$09,$05,$00,$09,$02 ; 7A0E
        FCB    $00,$00,$02,$00,$03,$00,$04,$00,$05,$00,$06,$00,$07,$00,$47,$00 ; 7A1E
        FCB    $26,$00,$14,$00,$03,$00,$02,$00,$01,$00,$00,$00,$00,$00,$00,$00 ; 7A2E
        FCB    $00,$00,$00,$00,$99,$07,$99,$00,$58,$00,$27,$00,$35,$00,$25,$00 ; 7A3E
        FCB    $13,$00,$02,$00,$01,$00,$00,$00,$00,$00,$00,$00,$99,$03,$09,$00 ; 7A4E
        FCB    $00,$00,$00,$00,$99,$07,$99,$00,$58,$00,$27,$00,$35,$00,$92,$08 ; 7A5E
        FCB    $13,$00,$02,$00,$01,$00,$00,$00,$00,$00,$00,$00,$99,$03,$09,$00 ; 7A6E
fade_set_4
        FCB    $00,$00,$00,$00,$46,$00,$25,$00,$04,$00,$02,$00,$01,$00,$00,$00 ; 7A7E
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$55,$06,$00,$00,$22,$03 ; 7A8E
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7A9E
        FCB    $11,$00,$22,$01,$55,$04,$33,$02,$55,$07,$75,$07,$03,$00,$07,$00 ; 7AAE
        FCB    $00,$00,$00,$00,$01,$00,$02,$00,$03,$00,$04,$00,$05,$00,$25,$00 ; 7ABE
        FCB    $04,$00,$02,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7ACE
        FCB    $00,$00,$00,$00,$77,$05,$77,$00,$36,$00,$05,$00,$13,$00,$03,$00 ; 7ADE
        FCB    $01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$77,$01,$07,$00 ; 7AEE
        FCB    $00,$00,$00,$00,$77,$05,$77,$00,$36,$00,$05,$00,$13,$00,$70,$06 ; 7AFE
        FCB    $01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$77,$01,$07,$00 ; 7B0E
fade_set_5
        FCB    $00,$00,$00,$00,$24,$00,$03,$00,$02,$00,$00,$00,$00,$00,$00,$00 ; 7B1E
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$33,$04,$00,$00,$00,$01 ; 7B2E
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7B3E
        FCB    $00,$00,$00,$00,$33,$02,$11,$00,$33,$05,$53,$05,$01,$00,$05,$00 ; 7B4E
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$01,$00,$02,$00,$03,$00,$03,$00 ; 7B5E
        FCB    $02,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7B6E
        FCB    $00,$00,$00,$00,$55,$03,$55,$00,$14,$00,$03,$00,$01,$00,$50,$04 ; 7B7E
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$55,$00,$05,$00 ; 7B8E
        FCB    $00,$00,$00,$00,$55,$03,$55,$00,$14,$00,$03,$00,$01,$00,$50,$04 ; 7B9E
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$55,$00,$05,$00 ; 7BAE

* Loads the colours of the title letters for brightness step $0AF8 (0-5) into the palette rows $1010 and $1070, straight into
* the palette RAM. Used for the fade in of the title (b0:49CE), one step every 12 frames.
intro_palette_load
        LDX    #intro_pal_row1          ; 7BBE 8e7c05  row 1
        LDB    trap_door_flags          ; 7BC1 f60af8  step
        LSLB                            ; 7BC4 58
        LDX    B,X                      ; 7BC5 ae85
        LDY    #palette_lo+$10          ; 7BC7 108e1010
b4_loc_7BCB
        LDD    ,X++                     ; 7BCB ec81  0GRB: A = green, B = red and blue
        STB    >pal_offset,Y            ; 7BCD e7a90200  blue in the low nibble
        LSLB                            ; 7BD1 58  shift D left by 4: A = green * 16 + red
        ROLA                            ; 7BD2 49
        LSLB                            ; 7BD3 58
        ROLA                            ; 7BD4 49
        LSLB                            ; 7BD5 58
        ROLA                            ; 7BD6 49
        LSLB                            ; 7BD7 58
        ROLA                            ; 7BD8 49
        STA    ,Y+                      ; 7BD9 a7a0  green and red half of the palette
        CMPY   #$1020                   ; 7BDB 108c1020  16 colours
        BNE    b4_loc_7BCB              ; 7BDF 26ea
        LDX    #intro_pal_row7          ; 7BE1 8e7c11  the same for row 7 with its own table, which names the same colours
        LDB    trap_door_flags          ; 7BE4 f60af8
        LSLB                            ; 7BE7 58
        LDX    B,X                      ; 7BE8 ae85
        LDY    #palette_lo+$70          ; 7BEA 108e1070
b4_loc_7BEE
        LDD    ,X++                     ; 7BEE ec81
        STB    >pal_offset,Y            ; 7BF0 e7a90200
        LSLB                            ; 7BF4 58  shift D left by 4
        ROLA                            ; 7BF5 49
        LSLB                            ; 7BF6 58
        ROLA                            ; 7BF7 49
        LSLB                            ; 7BF8 58
        ROLA                            ; 7BF9 49
        LSLB                            ; 7BFA 58
        ROLA                            ; 7BFB 49
        STA    ,Y+                      ; 7BFC a7a0
        CMPY   #$1080                   ; 7BFE 108c1080  16 colours
        BNE    b4_loc_7BEE              ; 7C02 26ea
        RTS                             ; 7C04 39
intro_pal_row1
        FDB    intro_pal_0              ; 7C05
        FDB    intro_pal_1              ; 7C07
        FDB    intro_pal_2              ; 7C09
        FDB    intro_pal_3              ; 7C0B
        FDB    intro_pal_4              ; 7C0D
        FDB    intro_pal_5              ; 7C0F

* colours of row 7: the same six rows as above
intro_pal_row7
        FDB    intro_pal_0              ; 7C11
        FDB    intro_pal_1              ; 7C13
        FDB    intro_pal_2              ; 7C15
        FDB    intro_pal_3              ; 7C17
        FDB    intro_pal_4              ; 7C19
        FDB    intro_pal_5              ; 7C1B

* 16 colours as words 0GRB, one row per step: dark brown in step 0 to the full yellow and white of the title in step 5
intro_pal_0
        FDB    $0341,$0442,$0443,$0000,$0000,$0000,$0000,$0000 ; 7C1D
        FDB    $0000,$0000,$0010,$0010,$0110,$0130,$0240,$0000 ; 7C2D
intro_pal_1
        FDB    $0000,$0553,$0553,$0553,$0000,$0000,$0000,$0000 ; 7C3D
        FDB    $0100,$0010,$0020,$0020,$0120,$0240,$0351,$0000 ; 7C4D
intro_pal_2
        FDB    $0000,$0775,$0775,$0775,$0000,$0000,$0000,$0010 ; 7C5D
        FDB    $0010,$0020,$0130,$0130,$0230,$0351,$0462,$0000 ; 7C6D
intro_pal_3
        FDB    $0000,$0998,$0998,$0998,$0000,$0010,$0010,$0120 ; 7C7D
        FDB    $0120,$0130,$0241,$0241,$0351,$0462,$0572,$0000 ; 7C8D
intro_pal_4
        FDB    $0000,$0BB7,$0BB9,$0CCA,$0010,$0120,$0120,$0130 ; 7C9D
        FDB    $0241,$0251,$0362,$0362,$0583,$0794,$09B4,$0000 ; 7CAD
intro_pal_5
        FDB    $0000,$0EFA,$0FFD,$0FFF,$0130,$0241,$0352,$0362 ; 7CBD
        FDB    $0473,$0584,$0694,$07A4,$08C5,$0AD6,$0CE8,$0000 ; 7CCD

* Six more rows in the same format, violet to pink; no reference in the program. Same order as intro_pal_0 to 5, so probably the
* first colours of row 7
intro_pal_unused
        FDB    $0000,$0212,$0222,$0222,$0000,$0000,$0000,$0000 ; 7CDD
        FDB    $0000,$0102,$0102,$0213,$0213,$0000,$0112,$0000 ; 7CED
        FDB    $0000,$0435,$0445,$0445,$0000,$0000,$0000,$0000 ; 7CFD
        FDB    $0102,$0213,$0213,$0324,$0324,$0112,$0324,$0000 ; 7D0D
        FDB    $0000,$0546,$0667,$0667,$0102,$0102,$0102,$0102 ; 7D1D
        FDB    $0213,$0324,$0324,$0435,$0435,$0435,$0435,$0000 ; 7D2D
        FDB    $0000,$0768,$099A,$099A,$0213,$0213,$0213,$0213 ; 7D3D
        FDB    $0324,$0435,$0435,$0546,$0546,$0546,$0657,$0000 ; 7D4D
        FDB    $0000,$098A,$0CCD,$0CCD,$0324,$0324,$0324,$0324 ; 7D5D
        FDB    $0435,$0546,$0546,$0657,$0768,$0768,$0879,$0000 ; 7D6D
        FDB    $0000,$0CBD,$0FEF,$0FFF,$0324,$0914,$0324,$0435 ; 7D7D
        FDB    $0546,$0657,$0768,$0879,$098A,$0A9B,$0BAC,$0CBD ; 7D8D

* Animated fires in the background of mission 4, once per frame while mission 4 runs. bg_anim_state b7 = records set up.
bg_anim_update
        JSR    bg_anim_init             ; 7D9D bd7daf  sets the records up when the camera is there
        LDA    bg_anim_state            ; 7DA0 b60abc
        BPL    b4_loc_7DAE              ; 7DA3 2a09  not yet
        JSR    bg_anim_visible          ; 7DA5 bd7de3  which of the two are in the view
        JSR    bg_anim_step             ; 7DA8 bd7e14
        JSR    bg_anim_draw             ; 7DAB bd7e3b
b4_loc_7DAE
        RTS                             ; 7DAE 39

* Once, from cam_x $1500 on (the start of mission 4): sets up the two animated objects, each 2 x 3 tiles.
* Record, 8 bytes: +0 b7 used, b6 = left edge not right of the view, b5 = right edge not left of the view;
* +1 word X, +3 word Y (lower edge), +5 frame counter, +6 animation step 0-3, +7 width $20
bg_anim_init
        LDD    <cam_x                   ; 7DAF dc3c
        CMPD   #$1500                   ; 7DB1 10831500  left limit of mission 4
        BCS    b4_loc_7DE2              ; 7DB5 252b
        LDA    bg_anim_state            ; 7DB7 b60abc
        BMI    b4_loc_7DE2              ; 7DBA 2b26  already done
        LDX    #bg_anim_recs            ; 7DBC 8e0abd  X = record, Y = positions
        LDY    #bg_anim_pos             ; 7DBF 108e7ea5
b4_loc_7DC3
        LDA    #$80                     ; 7DC3 8680  in use
        STA    ,X                       ; 7DC5 a784
        LDD    ,Y++                     ; 7DC7 eca1  X of the object
        STD    <<1,X                    ; 7DC9 ed01
        LDD    ,Y++                     ; 7DCB eca1  Y of the object
        STD    <<3,X                    ; 7DCD ed03
        LDA    #$20                     ; 7DCF 8620  width in pixels
        STA    <<7,X                    ; 7DD1 a707
        LEAX   <<8,X                    ; 7DD3 3008
        CMPX   #$0ACD                   ; 7DD5 8c0acd  end of the 2 records
        BNE    b4_loc_7DC3              ; 7DD8 26e9
        LDA    bg_anim_state            ; 7DDA b60abc  done
        ORA    #$80                     ; 7DDD 8a80
        STA    bg_anim_state            ; 7DDF b70abc
b4_loc_7DE2
        RTS                             ; 7DE2 39

* Sets b6 and b5 of the records from cam_x; both set = object at least partly in the view
bg_anim_visible
        LDX    #bg_anim_recs            ; 7DE3 8e0abd
b4_loc_7DE6
        LDA    ,X                       ; 7DE6 a684
        ANDA   #$9F                     ; 7DE8 849f  clear b6 and b5
        STA    ,X                       ; 7DEA a784
        LDD    <<1,X                    ; 7DEC ec01  distance from the left side of the view, unsigned: also false when the object starts left of it
        SUBD   <cam_x                   ; 7DEE 933c
        CMPD   #$0100                   ; 7DF0 10830100
        BHI    b4_loc_7DFC              ; 7DF4 2206  more than 256 pixels
        LDA    ,X                       ; 7DF6 a684
        ORA    #$40                     ; 7DF8 8a40  left edge inside the view
        STA    ,X                       ; 7DFA a784
b4_loc_7DFC
        CLRA                            ; 7DFC 4f  right edge = X + width
        LDB    <<7,X                    ; 7DFD e607
        ADDD   <<1,X                    ; 7DFF e301
        CMPD   <cam_x                   ; 7E01 10933c
        BCS    b4_loc_7E0C              ; 7E04 2506  already scrolled out on the left
        LDA    ,X                       ; 7E06 a684
        ORA    #$20                     ; 7E08 8a20  right edge not passed
        STA    ,X                       ; 7E0A a784
b4_loc_7E0C
        LEAX   <<8,X                    ; 7E0C 3008
        CMPX   #$0ACD                   ; 7E0E 8c0acd  2 records
        BNE    b4_loc_7DE6              ; 7E11 26d3
        RTS                             ; 7E13 39

* Objects with both bits set: next animation step every 5 frames, 4 steps (pictures 0, 1, 2, 1)
bg_anim_step
        LDX    #bg_anim_recs            ; 7E14 8e0abd
b4_loc_7E17
        LDA    ,X                       ; 7E17 a684
        EORA   #$60                     ; 7E19 8860  0 when both visibility bits are set
        ANDA   #$60                     ; 7E1B 8460
        BNE    b4_loc_7E33              ; 7E1D 2614  not fully in the view: the picture stands still
        INC    <<5,X                    ; 7E1F 6c05  frame counter
        LDA    <<5,X                    ; 7E21 a605
        CMPA   #$05                     ; 7E23 8105  5 frames per step
        BNE    b4_loc_7E33              ; 7E25 260c
        CLR    <<5,X                    ; 7E27 6f05
        INC    <<6,X                    ; 7E29 6c06  next step, 0-3 for ever
        LDA    <<6,X                    ; 7E2B a606
        CMPA   #$04                     ; 7E2D 8104
        BNE    b4_loc_7E33              ; 7E2F 2602
        CLR    <<6,X                    ; 7E31 6f06
b4_loc_7E33
        LEAX   <<8,X                    ; 7E33 3008
        CMPX   #$0ACD                   ; 7E35 8c0acd  2 records
        BNE    b4_loc_7E17              ; 7E38 26dd
        RTS                             ; 7E3A 39

* On even frames writes the 6 tiles of the current step of each object into the background video RAM.
* Locals: 0,S X and 2,S Y of the tile, 4,S video address, 6,S position in the tile list. tmp0 = tile 0-5, tmp1 = record.
bg_anim_draw
        LEAS   <<-8,S                   ; 7E3B 3278
        LDA    <frame_count             ; 7E3D 9651
        ANDA   #$01                     ; 7E3F 8401  odd frames: nothing, half the work is enough
        BNE    b4_loc_7EA2              ; 7E41 265f
        LDX    #bg_anim_recs            ; 7E43 8e0abd
b4_loc_7E46
        LDA    ,X                       ; 7E46 a684
        BITA   #$40                     ; 7E48 8540  left edge in the view; b5 is not tested, but an object left of the view fails this one as well
        BEQ    b4_loc_7E9B              ; 7E4A 274f
        CLR    <tmp0                    ; 7E4C 0f00  first tile
        LDY    #bg_anim_steps           ; 7E4E 108e7ead
        LDA    <<6,X                    ; 7E52 a606  animation step
        LSLA                            ; 7E54 48
        LDY    A,Y                      ; 7E55 10aea6
        STY    <<6,S                    ; 7E58 10af66  list of 6 tile words
b4_loc_7E5B
        LDY    #bg_anim_offsets         ; 7E5B 108e7ed9  offset of this tile
        LDB    <tmp0                    ; 7E5F d600
        LSLB                            ; 7E61 58  2 bytes per tile
        LDD    B,Y                      ; 7E62 eca5
        STA    <<1,S                    ; 7E64 a761  low bytes of two words; X and Y are at most $20
        STB    <<3,S                    ; 7E66 e763
        CLR    ,S                       ; 7E68 6fe4  their high bytes
        CLR    <<2,S                    ; 7E6A 6f62
        LDD    <<1,X                    ; 7E6C ec01  X of the tile in the world
        ADDD   ,S                       ; 7E6E e3e4
        STD    ,S                       ; 7E70 ede4
        LDD    <<3,X                    ; 7E72 ec03  Y of the tile
        ADDD   <<2,S                    ; 7E74 e362
        STD    <<2,S                    ; 7E76 ed62
        STX    <tmp1                    ; 7E78 9f01  X is needed for the call
        LDX    ,S                       ; 7E7A aee4
        LDY    <<2,S                    ; 7E7C 10ae62
        JSR    far_bg_vram_address      ; 7E7F bdfe30  in X, Y = world position; out D = video address
        STD    <<4,S                    ; 7E82 ed64
        LDX    <tmp1                    ; 7E84 9e01  back to the record
        LDY    <<6,S                    ; 7E86 10ae66
        LDD    ,Y++                     ; 7E89 eca1  tile word, attribute first
        STY    <<6,S                    ; 7E8B 10af66
        LDY    <<4,S                    ; 7E8E 10ae64
        STD    ,Y                       ; 7E91 eda4  into the video RAM
        INC    <tmp0                    ; 7E93 0c00
        LDB    <tmp0                    ; 7E95 d600
        CMPB   #$06                     ; 7E97 c106  6 tiles
        BNE    b4_loc_7E5B              ; 7E99 26c0
b4_loc_7E9B
        LEAX   <<8,X                    ; 7E9B 3008
        CMPX   #$0ACD                   ; 7E9D 8c0acd  2 records
        BNE    b4_loc_7E46              ; 7EA0 26a4
b4_loc_7EA2
        LEAS   <<8,S                    ; 7EA2 3268
        RTS                             ; 7EA4 39

* X, Y of the two fires in the niches
bg_anim_pos
        FDB    $1600,$01B0              ; 7EA5  left niche
        FDB    $16F0,$01B0              ; 7EA9  right niche

* tile list per step: to and fro
bg_anim_steps
        FDB    bg_anim_tiles_0          ; 7EAD
        FDB    bg_anim_tiles_1          ; 7EAF
        FDB    bg_anim_tiles_2          ; 7EB1
        FDB    bg_anim_tiles_1          ; 7EB3

* tile words in video RAM format, 2 x 3 from the top left
bg_anim_tiles_0
        FDB    $1447,$1448,$144D,$144E,$1453,$1454 ; 7EB5
bg_anim_tiles_1
        FDB    $1449,$144A,$144F,$1450,$1455,$1456 ; 7EC1
bg_anim_tiles_2
        FDB    $144B,$144C,$1451,$1452,$1457,$1458 ; 7ECD

* X and Y offset of the 6 tiles, top row first (Y counts upwards)
bg_anim_offsets
        FCB    $00,$20                  ; 7ED9
        FCB    $10,$20                  ; 7EDB
        FCB    $00,$10                  ; 7EDD
        FCB    $10,$10                  ; 7EDF
        FCB    $00,$00                  ; 7EE1
        FCB    $10,$00                  ; 7EE3

* Leftover data, no reference found: 6 byte boxes and a pointer table for $7E6F-$7FD5 that does not fit this build
        FCB    $E5,$ED,$FA,$FC,$00,$0C,$08,$06,$F1,$F1,$F1,$1E,$1E,$1E,$7E,$6F ; 7EE5
        FCB    $7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F ; 7EF5
        FCB    $7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F ; 7F05
        FCB    $7F,$25,$7F,$25,$7F,$25,$7F,$25,$7F,$25,$7E,$6F,$7E,$6F,$7E,$6F ; 7F15
        FCB    $FA,$FA,$FE,$0C,$0C,$08,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F ; 7F25
        FCB    $7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7F,$4B,$7E,$6F,$7E,$6F ; 7F35
        FCB    $7E,$6F,$7E,$6F,$7E,$6F,$F4,$FC,$00,$18,$08,$08,$7E,$6F,$7F,$57 ; 7F45
        FCB    $7E,$6F,$90,$F0,$B0,$18,$18,$10,$7E,$6F,$7E,$6F,$7F,$6B,$7F,$71 ; 7F55
        FCB    $7F,$77,$7F,$7D,$7F,$83,$10,$F8,$DB,$14,$0C,$25,$14,$F0,$DB,$14 ; 7F65
        FCB    $14,$25,$18,$E8,$DB,$14,$1C,$25,$1C,$E0,$DB,$14,$24,$25,$20,$D8 ; 7F75
        FCB    $DB,$14,$2C,$25,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F ; 7F85
        FCB    $7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F ; 7F95
        FCB    $7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7F,$BD,$7E,$6F,$7E,$6F ; 7FA5
        FCB    $7F,$B7,$F4,$FC,$00,$18,$08,$08,$F6,$FD,$00,$0F,$05,$16,$7F,$D5 ; 7FB5
        FCB    $7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F,$7E,$6F ; 7FC5
        FCB    $FC,$FC,$FC,$08,$08,$08,$DB,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7FD5
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7FE5
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7FF5
