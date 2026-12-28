* bank1_bank1_move - starts at $512B

* Direction +$0D towards the target in x: $40 right, $C0 left. In: X enemy. All other registers kept.
heading_to_target_x
        PSHS   Y,B,A                    ; 512B 3426
        LDA    target_side              ; 512D b60e4a  b0 = target on the left
        LDY    #heading_x_tbl           ; 5130 108e513c
        ANDA   #$01                     ; 5134 8401  0 = target on the right, 1 = left
        LDA    A,Y                      ; 5136 a6a6
        STA    <<$0D,X                  ; 5138 a70d
        PULS   A,B,Y,PC                 ; 513A 35a6
heading_x_tbl
        FCB    $40,$C0                  ; 513C

* Turn the direction +$0D by 180 degrees.
heading_reverse
        LDA    <<$0D,X                  ; 513E a60d
        EORA   #$80                     ; 5140 8880
        STA    <<$0D,X                  ; 5142 a70d
        RTS                             ; 5144 39

* Direction +$0D up or down, whichever leads to the middle of the picture (more room there). In: X enemy.
heading_to_middle
        LEAS   <<-1,S                   ; 5145 327f
        CLR    ,S                       ; 5147 6fe4  $00 = up
        LDD    <<6,X                    ; 5149 ec06  height on the screen = y + z - cam_y
        ADDD   <<8,X                    ; 514B e308  y + z
        SUBD   <cam_y                   ; 514D 933f
        CMPD   #$0080                   ; 514F 10830080  more than 128 pixels up: down
        BCS    b1_loc_5159              ; 5153 2504
        LDA    #$80                     ; 5155 8680
        STA    ,S                       ; 5157 a7e4
b1_loc_5159
        LDA    ,S                       ; 5159 a6e4
        STA    <<$0D,X                  ; 515B a70d
        LEAS   <<1,S                    ; 515D 3261
        RTS                             ; 515F 39

* Direction +$0D towards the target in depth: $00 up (+y), $80 down.
heading_to_target_y
        LDA    target_side              ; 5160 b60e4a
        ANDA   #$02                     ; 5163 8402  b1 = target at lower y
        LSRA                            ; 5165 44  b1 to b0
        LDY    #heading_y_tbl           ; 5166 108e516f
        LDA    A,Y                      ; 516A a6a6
        STA    <<$0D,X                  ; 516C a70d
        RTS                             ; 516E 39
heading_y_tbl
        FCB    $00,$80                  ; 516F

* Turn X towards the partner at +$2D: opposite of the partner's facing. In: X object, target_side. Out: Y partner, B offset (unused).
face_partner
        PSHS   U                        ; 5171 3440
        LDY    <$2D,X                   ; 5173 10ae882d
        LDA    target_side              ; 5177 b60e4a  b0 = target on the left
        ANDA   #$01                     ; 517A 8401
        LDB    <<1,X                    ; 517C e601
        CMPB   #$02                     ; 517E c102  target_side belongs to the enemy; for a player as X it is inverted
        BCC    b1_loc_5184              ; 5180 2402
        EORA   #$01                     ; 5182 8801
b1_loc_5184
        LDU    #face_partner_tbl        ; 5184 ce5197
        LSLA                            ; 5187 48  2 bytes per side
        LDB    A,U                      ; 5188 e6c6
        STB    <<3,X                    ; 518A e703  replaced at b1:5193
        INCA                            ; 518C 4c
        LDB    A,U                      ; 518D e6c6  offset to the partner in B, not used by the callers
        LDA    <<3,Y                    ; 518F a623  facing of the partner decides
        EORA   #$80                     ; 5191 8880
        STA    <<3,X                    ; 5193 a703
        PULS   U,PC                     ; 5195 35c0  the table value is lost

* Pairs facing, x offset (+$18, -$18), by side of the partner. The result is overwritten, so the table has no effect.
face_partner_tbl
        FCB    $80,$18                  ; 5197
        FCB    $00,$E8                  ; 5199

* Unreached RTS
        FCB    $39                      ; 519B

* Every 32 frames: for every free item in the picture send the first idle enemy that can use its kind to fetch it (AI mode 3).
enemies_seek_items
        PSHS   U,Y,X,DP,B,A             ; 519C 347e
        LDX    #items                   ; 519E 8e075b
        CLR    <tmp1                    ; 51A1 0f01  tmp1 = item counter
b1_loc_51A3
        LDA    ,X                       ; 51A3 a684
        LBPL   b1_loc_525D              ; 51A5 102a00b4  record not in use
        LDA    <$17,X                   ; 51A9 a68817
        BEQ    b1_loc_51BE              ; 51AC 2710  kinds 0, $0E and 3-7
        CMPA   #$0E                     ; 51AE 810e
        BEQ    b1_loc_51BE              ; 51B0 270c
        CMPA   #$03                     ; 51B2 8103
        LBCS   b1_loc_525D              ; 51B4 102500a5  kinds 1 and 2 are no weapons
        CMPA   #$08                     ; 51B8 8108
        LBCC   b1_loc_525D              ; 51BA 1024009f  kinds 8-$0D: effects and scenery
b1_loc_51BE
        LDA    <$1B,X                   ; 51BE a6881b  state of the item
        ANDA   #$3F                     ; 51C1 843f
        CMPA   #$05                     ; 51C3 8105  5 = lies still
        LBNE   b1_loc_525D              ; 51C5 10260094
        LDA    <$16,X                   ; 51C9 a68816
        LBMI   b1_loc_525D              ; 51CC 102b008d  b7 = carried by somebody
        LDD    <cam_x                   ; 51D0 dc3c
        CMPD   <<4,X                    ; 51D2 10a304  inside the picture
        LBCC   b1_loc_525D              ; 51D5 10240084  left of the picture
        ADDD   #$0100                   ; 51D9 c30100  right edge
        CMPD   <<4,X                    ; 51DC 10a304
        BCS    b1_loc_525D              ; 51DF 257c  more than 256 pixels right of the left edge
        LDY    #enemies                 ; 51E1 108e045e  look for an enemy, first record first, not the nearest
        CLR    <tmp0                    ; 51E5 0f00  tmp0 = enemy counter
b1_loc_51E7
        LDA    <$17,Y                   ; 51E7 a6a817
        BITA   #$20                     ; 51EA 8520  b5 = was created with a knife or dynamite (b0:63FD), b7 = boss: never fetch anything
        BNE    b1_loc_5252              ; 51EC 2664
        TSTA                            ; 51EE 4d
        BMI    b1_loc_5252              ; 51EF 2b61
        LDA    <$1B,Y                   ; 51F1 a6a81b  state
        ANDA   #$3F                     ; 51F4 843f
        CMPA   #$00                     ; 51F6 8100  only while it thinks
        BNE    b1_loc_5252              ; 51F8 2658
        LDA    <$38,Y                   ; 51FA a6a838  AI mode
        ANDA   #$0F                     ; 51FD 840f
        CMPA   #$03                     ; 51FF 8103  already fetching something
        BEQ    b1_loc_5252              ; 5201 274f
        LDA    <$37,Y                   ; 5203 a6a837
        CMPA   #$02                     ; 5206 8102  on a ladder
        BCC    b1_loc_5252              ; 5208 2448
        LDA    <$21,Y                   ; 520A a6a821
        BNE    b1_loc_5252              ; 520D 2643  carries an item
        LDA    ,Y                       ; 520F a6a4
        ANDA   #$C0                     ; 5211 84c0  b7 and b6
        CMPA   #$C0                     ; 5213 81c0
        BNE    b1_loc_5252              ; 5215 263b
        LDA    <<1,Y                    ; 5217 a621  list of the kinds for the type
        CMPA   #$22                     ; 5219 8122
        BCS    b1_loc_521F              ; 521B 2502
        SUBA   #$17                     ; 521D 8017  types $22 and up follow after type $0A
b1_loc_521F
        SUBA   #$02                     ; 521F 8002
        LDU    #item_kinds_tbl          ; 5221 ce526c
        LSLA                            ; 5224 48
        LDU    A,U                      ; 5225 eec6
b1_loc_5227
        LDA    ,U                       ; 5227 a6c4  next kind in the list
        CMPA   #$FF                     ; 5229 81ff  end of the list: cannot use it
        BEQ    b1_loc_5252              ; 522B 2725  type cannot use it
        LDA    <$17,X                   ; 522D a68817  kind of the item
        ANDA   #$1F                     ; 5230 841f
        CMPA   ,U+                      ; 5232 a1c0
        BNE    b1_loc_5227              ; 5234 26f1
        LDA    <$1B,Y                   ; 5236 a6a81b  tested above already
        ANDA   #$3F                     ; 5239 843f
        CMPA   #$00                     ; 523B 8100
        BNE    b1_loc_5252              ; 523D 2613
        LDD    <<8,Y                    ; 523F ec28
        CMPD   <<8,X                    ; 5241 10a308  same height as the item
        BNE    b1_loc_5252              ; 5244 260c
        LDA    #$0D                     ; 5246 860d  state $0D would pick up; not stored, mode 3 does that
        STX    <$41,Y                   ; 5248 afa841  item to fetch
        LDA    #$03                     ; 524B 8603  AI mode 3, b7 and b4 clear: starts with a new direction
        STA    <$38,Y                   ; 524D a7a838
        BRA    b1_loc_525D              ; 5250 200b  this item is given away: next item
b1_loc_5252
        LEAY   <$55,Y                   ; 5252 31a855  size of an enemy record is $55
        INC    <tmp0                    ; 5255 0c00
        LDA    <tmp0                    ; 5257 9600
        CMPA   #$09                     ; 5259 8109  9 enemies
        BCS    b1_loc_51E7              ; 525B 258a
b1_loc_525D
        LDB    #$21                     ; 525D c621
        ABX                             ; 525F 3a
        INC    <tmp1                    ; 5260 0c01
        LDA    <tmp1                    ; 5262 9601  next item
        CMPA   #$10                     ; 5264 8110  16 items of $21 bytes
        LBCS   b1_loc_51A3              ; 5266 1025ff39
        PULS   A,B,DP,X,Y,U,PC          ; 526A 35fe

* Usable item kinds by enemy type 2-$0A, $22, $23, as pointers. Lists end with $FF. Kinds: 5 dynamite, 6 knife, $0E whip.
item_kinds_tbl
        FDB    item_kinds_none          ; 526C  type 2: nothing
        FDB    item_kinds_none          ; 526E  type 3: nothing
        FDB    item_kinds_a             ; 5270  types 4-7: heavy items
        FDB    item_kinds_b             ; 5272
        FDB    item_kinds_c             ; 5274
        FDB    item_kinds_d             ; 5276
        FDB    item_kinds_f             ; 5278  type 8
        FDB    item_kinds_e             ; 527A  type 9
        FDB    item_kinds_g             ; 527C  type $0A: whip only
        FDB    item_kinds_f             ; 527E  type $22 like 8
        FDB    item_kinds_e             ; 5280  type $23 like 9
item_kinds_none
        FCB    $FF                      ; 5282
item_kinds_a
        FCB    $00,$03,$04,$FF          ; 5283
item_kinds_b
        FCB    $00,$03,$04,$FF          ; 5287
item_kinds_c
        FCB    $00,$03,$04,$FF          ; 528B
item_kinds_d
        FCB    $00,$03,$04,$FF          ; 528F
item_kinds_e
        FCB    $00,$03,$04,$06,$07,$FF  ; 5293
item_kinds_f
        FCB    $06,$07,$FF              ; 5299
item_kinds_g
        FCB    $0E,$FF                  ; 529C

* Unreached RTS
        FCB    $39                      ; 529E

* One step of X: add its speed, then run the map collision. In: X object. The object gets the uncorrected position; obj_move_commit
* takes the corrected one, obj_move_undo the old one. Results: col_* and the copy at $0DEB-$0DF4. All registers kept.
obj_move_collide
        PSHS   U,Y,X,DP,B,A             ; 529F 347e
        LDA    stage_flags              ; 52A1 b609f2
        BMI    b1_loc_52A9              ; 52A4 2b03  boss is gone: enemies may leave the picture
        JSR    enemy_offscreen          ; 52A6 bd6033  turns back or removes an enemy outside the picture
b1_loc_52A9
        LDU    #col_old_x               ; 52A9 ce0b31  U = query for the map
        LDY    #move_old                ; 52AC 108e0dfb  move_old = copy for obj_move_undo
        LDD    <<4,X                    ; 52B0 ec04  old position: collision input and copy for undo
        STD    ,U++                     ; 52B2 edc1
        STD    ,Y++                     ; 52B4 eda1
        LDD    <<6,X                    ; 52B6 ec06
        STD    ,U++                     ; 52B8 edc1
        STD    ,Y++                     ; 52BA eda1
        LDD    <<8,X                    ; 52BC ec08
        STD    ,U++                     ; 52BE edc1
        STD    ,Y++                     ; 52C0 eda1
        JSR    far_object_move          ; 52C2 bdfb58  add the speed to the position
        JSR    clamp_y_mission_x0f      ; 52C5 bd6486  limits for single places of missions 2 and 3
        JSR    clamp_y_final            ; 52C8 bd64ab
        LDD    #$0020                   ; 52CB cc0020  x is kept at $20 and above
        CMPD   <<4,X                    ; 52CE 10a304
        BCS    b1_loc_52E1              ; 52D1 250e  above $20: ok
        STD    <<4,X                    ; 52D3 ed04  not seen in play: only the start of mission 0 has x near $20
        LDA    <$15,X                   ; 52D5 a68815
        BITA   #$40                     ; 52D8 8540  in the air: no x speed any more
        BEQ    b1_loc_52E1              ; 52DA 2705
        LDD    #$0000                   ; 52DC cc0000
        STD    <<$0F,X                  ; 52DF ed0f  +$0F = x speed
b1_loc_52E1
        LDD    <<4,X                    ; 52E1 ec04  new position
        STD    ,U++                     ; 52E3 edc1  rest of the query: new x, y, z, facing
        LDD    <<6,X                    ; 52E5 ec06
        STD    ,U++                     ; 52E7 edc1
        LDD    <<8,X                    ; 52E9 ec08
        STD    ,U++                     ; 52EB edc1
        LDA    <<3,X                    ; 52ED a603  only b7 = mirrored
        ANDA   #$80                     ; 52EF 8480
        STA    ,U+                      ; 52F1 a7c0
        JSR    far_load_hitbox          ; 52F3 bdfe20  probe points for the pose
        JSR    far_col_map_check        ; 52F6 bdfb00  collision test of bank 4
        LDU    #col_save_end            ; 52F9 ce0df5  copied downwards: PSHU
        LDX    #col_object              ; 52FC 8e0b54  copies the results $0B4A-$0B53 to $0DEB-$0DF4
b1_loc_52FF
        LDD    ,--X                     ; 52FF ec83
        PSHU   B,A                      ; 5301 3606
        CMPX   #$0B4A                   ; 5303 8c0b4a
        BNE    b1_loc_52FF              ; 5306 26f7  10 bytes
        PULS   A,B,DP,X,Y,U,PC          ; 5308 35fe

* Set X to the position corrected by the collision (move_new). In: X object. All registers kept.
obj_move_commit
        PSHS   U,Y,X,DP,B,A             ; 530A 347e
        LDY    #move_new                ; 530C 108e0def  source for the common copy
b1_loc_5310
        LDD    ,Y++                     ; 5310 eca1  also used by obj_move_undo
        STD    <<4,X                    ; 5312 ed04
        LDD    ,Y++                     ; 5314 eca1  y
        STD    <<6,X                    ; 5316 ed06
        LDD    ,Y++                     ; 5318 eca1  z
        STD    <<8,X                    ; 531A ed08
        PULS   A,B,DP,X,Y,U,PC          ; 531C 35fe

* Put X back to the position before obj_move_collide (move_old). In: X object. All registers kept.
obj_move_undo
        PSHS   U,Y,X,DP,B,A             ; 531E 347e
        LDY    #move_old                ; 5320 108e0dfb
        BRA    b1_loc_5310              ; 5324 20ea
look_ahead_skip
        LEAS   <<4,S                    ; 5326 3264  exit of enemy_look_ahead: nothing done, carry clear
        ANDCC  #$FE                     ; 5328 1cfe
        PULS   A,B,DP,X,Y,U,PC          ; 532A 35fe

* Before a step: look for a wall one step (16 pixels) ahead. Low enough: jump on it (state $11, carry set). Too high: AI mode $0E, turn round.
* In: X enemy, target_*. Not with heavy items, dynamite or whip in the hand (codes 3-7) and not for the types 2, 4-7 and $0A.
enemy_look_ahead
        PSHS   U,Y,X,DP,B,A             ; 532C 347e
        LEAS   <<-4,S                   ; 532E 327c
        LDA    <$21,X                   ; 5330 a68821
        CMPA   #$03                     ; 5333 8103  item codes 3, 5 and 6: no look-ahead
        BEQ    look_ahead_skip          ; 5335 27ef  heavy items are carried over the head: cannot jump
        CMPA   #$05                     ; 5337 8105
        BEQ    look_ahead_skip          ; 5339 27eb
        CMPA   #$06                     ; 533B 8106
        BEQ    look_ahead_skip          ; 533D 27e7
        LDA    <<1,X                    ; 533F a601  type to index 0-$0A
        LDU    #probe_type_skip         ; 5341 ce547b
        CMPA   #$22                     ; 5344 8122
        BCS    b1_loc_534A              ; 5346 2502
        SUBA   #$17                     ; 5348 8017  types $22 and up follow after type $0A
b1_loc_534A
        SUBA   #$02                     ; 534A 8002
        LDA    A,U                      ; 534C a6c6
        BNE    look_ahead_skip          ; 534E 26d6  not 0 = this type does not look ahead
        LDA    <$21,X                   ; 5350 a68821  item code 4, and 7 and up: no look-ahead either
        CMPA   #$03                     ; 5353 8103
        BCS    b1_loc_535B              ; 5355 2504
        CMPA   #$05                     ; 5357 8105
        BNE    look_ahead_skip          ; 5359 26cb
b1_loc_535B
        LDA    <$53,X                   ; 535B a68853  not while a grace time runs
        BEQ    b1_loc_5365              ; 535E 2705
        DEC    <$53,X                   ; 5360 6a8853  one call less
        BRA    look_ahead_skip          ; 5363 20c1
b1_loc_5365
        LDY    target_obj               ; 5365 10be0e4b  Y = target
        LDU    #col_old_x               ; 5369 ce0b31
        CLRA                            ; 536C 4f  A = 0: short step
        JSR    col_probe_ahead          ; 536D bd5409  x and y one step ahead into the query
        LDD    <<8,X                    ; 5370 ec08
        CMPD   <<8,Y                    ; 5372 10a328  same height: only when the target is further than the probed step
        BNE    b1_loc_5389              ; 5375 2612
        LDD    <<6,U                    ; 5377 ec46  step in x
        SUBD   ,U                       ; 5379 a3c4
        BPL    b1_loc_5384              ; 537B 2a07
        STD    <<1,S                    ; 537D ed61  absolute value
        LDD    #$0000                   ; 537F cc0000
        SUBD   <<1,S                    ; 5382 a361
b1_loc_5384
        CMPB   target_dx                ; 5384 f10e48  target is nearer than the wall could be
        BCC    look_ahead_skip          ; 5387 249d
b1_loc_5389
        LDA    <$15,X                   ; 5389 a68815
        ANDA   #$40                     ; 538C 8440  in the air
        BNE    look_ahead_none          ; 538E 2673
        LDD    <<6,X                    ; 5390 ec06  only the x of the probe is used, y stays
        STD    <<2,U                    ; 5392 ed42
        STD    <<8,U                    ; 5394 ed48
        LDD    <<8,X                    ; 5396 ec08  same height
        STD    <<4,U                    ; 5398 ed44
        STD    <<$0A,U                  ; 539A ed4a
        LDA    <<$0D,X                  ; 539C a60d
        ANDA   #$80                     ; 539E 8480  direction to the left mirrors the probe points
        STA    <<$0C,U                  ; 53A0 a74c
        JSR    far_load_hitbox          ; 53A2 bdfe20  probe points of the pose, then the map
        JSR    far_col_map_check        ; 53A5 bdfb00
        LDA    col_blocked              ; 53A8 b60b4b
        ANDA   #$05                     ; 53AB 8405  b0 or b2 = blocked in x
        BEQ    look_ahead_none          ; 53AD 2754  way is free
        CLRA                            ; 53AF 4f  once more, 48 pixels higher
        JSR    col_probe_ahead          ; 53B0 bd5409
        LDD    <<8,X                    ; 53B3 ec08
        STD    <<4,U                    ; 53B5 ed44
        ADDD   #$0030                   ; 53B7 c30030  same probe $30 higher
        STD    <<$0A,U                  ; 53BA ed4a
        LDA    <<3,X                    ; 53BC a603  here the facing mirrors the points
        ANDA   #$80                     ; 53BE 8480
        STA    <<$0C,U                  ; 53C0 a74c
        JSR    far_load_hitbox          ; 53C2 bdfe20
        JSR    far_col_map_check        ; 53C5 bdfb00
        LDA    col_blocked              ; 53C8 b60b4b  blocked there as well: too high
        ANDA   #$05                     ; 53CB 8405
        BNE    b1_loc_53E4              ; 53CD 2615
        LDD    <<6,X                    ; 53CF ec06
        CMPD   <<6,Y                    ; 53D1 10a326  free above and target not further up: jump
        BCS    look_ahead_none          ; 53D4 252d
        LDA    #$11                     ; 53D6 8611  state $11
        STA    <$1B,X                   ; 53D8 a7881b
        LDA    #$00                     ; 53DB 8600  kind 0
        STA    <$4E,X                   ; 53DD a7884e
        ORCC   #$01                     ; 53E0 1a01  carry set = jump started
        BRA    look_ahead_exit          ; 53E2 2021
b1_loc_53E4
        LDA    target_side              ; 53E4 b60e4a  too high: detour only when walking towards the target
        ANDA   #$01                     ; 53E7 8401
        BEQ    b1_loc_53F1              ; 53E9 2706  target on the right
        TST    <<$0D,X                  ; 53EB 6d0d  target on the left: b7 of the direction set = walks left
        BPL    look_ahead_none          ; 53ED 2a14
        BRA    b1_loc_53F5              ; 53EF 2004
b1_loc_53F1
        TST    <<$0D,X                  ; 53F1 6d0d  target on the right: b7 clear = walks right
        BMI    look_ahead_none          ; 53F3 2b0e
b1_loc_53F5
        LDA    <$1B,X                   ; 53F5 a6881b
        ANDA   #$3F                     ; 53F8 843f
        CMPA   #$12                     ; 53FA 8112  state $12 climbs
        BEQ    look_ahead_none          ; 53FC 2705
        LDA    #$0E                     ; 53FE 860e  mode $0E, stored at b1:5400
        STA    <$38,X                   ; 5400 a78838  AI mode $0E: turn round
look_ahead_none
        ANDCC  #$FE                     ; 5403 1cfe  carry clear = nothing was decided
look_ahead_exit
        LEAS   <<4,S                    ; 5405 3264
        PULS   A,B,DP,X,Y,U,PC          ; 5407 35fe

* Build a collision query one step ahead of X. In: X object, U = col_old_x, A = 0 short step, else long step.
* The direction +$0D is reduced to 8 sectors; only x, y are written, the caller fills in z and the facing.
col_probe_ahead
        PSHS   Y,A                      ; 5409 3422
        LDD    <<4,X                    ; 540B ec04  query: old x
        STD    ,U                       ; 540D edc4
        LDY    #probe_step_short        ; 540F 108e543b  normal case: 16 pixels in x, nothing in y
        TST    ,S                       ; 5413 6de4  A at entry: which table
        BEQ    b1_loc_541B              ; 5415 2704
        LDY    #probe_step_long         ; 5417 108e545b  long step; not reached, both callers clear A
b1_loc_541B
        LDA    <<$0D,X                  ; 541B a60d  direction / $20 = sector 0-7
        LSRA                            ; 541D 44
        LSRA                            ; 541E 44
        LSRA                            ; 541F 44
        ANDA   #$1C                     ; 5420 841c  * 4 = offset of a dx,dy pair
        LEAY   A,Y                      ; 5422 31a6
        LDD    ,Y++                     ; 5424 eca1  new x = x + dx
        ADDD   <<4,X                    ; 5426 e304
        CMPA   #$FF                     ; 5428 81ff  negative x becomes 0
        BNE    b1_loc_542F              ; 542A 2603
        LDD    #$0000                   ; 542C cc0000  not reached in play: x would have to be below 16, the maps start at $20
b1_loc_542F
        STD    <<6,U                    ; 542F ed46  query: new x
        LDD    <<6,X                    ; 5431 ec06  old y
        STD    <<2,U                    ; 5433 ed42
        ADDD   ,Y++                     ; 5435 e3a1  new y = y + dy
        STD    <<8,U                    ; 5437 ed48
        PULS   A,Y,PC                   ; 5439 35a2

* dx,dy per direction sector ($00 = +y, $40 = +x, $80 = -y, $C0 = -x)
probe_step_short
        FDB    $0010,$0000              ; 543B
        FDB    $0010,$0000              ; 543F
        FDB    $0010,$0000              ; 5443
        FDB    $0010,$0000              ; 5447
        FDB    $FFF0,$0000              ; 544B
        FDB    $FFF0,$0000              ; 544F
        FDB    $FFF0,$0000              ; 5453
        FDB    $FFF0,$0000              ; 5457

* Same with 64 pixels in x and 8 in y. Both callers pass A = 0, so this table is not used by them.
probe_step_long
        FDB    $0040,$0008              ; 545B
        FDB    $0040,$0008              ; 545F
        FDB    $0040,$0000              ; 5463
        FDB    $0040,$FFF8              ; 5467
        FDB    $FFC0,$FFF8              ; 546B
        FDB    $FFC0,$FFF8              ; 546F
        FDB    $FFC0,$0000              ; 5473
        FDB    $FFC0,$0008              ; 5477

* By enemy type (2-$C, $22 and up folded to $B and up): not 0 = this type does no look-ahead at b1:532C
probe_type_skip
        FCB    $FF,$00,$FF,$FF,$FF,$FF,$00,$00,$FF,$00,$00 ; 547B

* After a step of an enemy: decide whether the corrected position is taken. In: X enemy, U-independent; collision result of obj_move_collide.
* Floor below: take it. No floor (an edge): jump down (state $11) when the target is lower, else step back and walk the other way (AI mode $0E).
enemy_wall_react
        PSHS   U,Y,X,DP,B,A             ; 5486 347e
        LDU    target_obj               ; 5488 fe0e4b
        LDA    col_floor                ; 548B b60b4d  any of the four probes on a normal floor (b7-b4)
        ANDA   #$F0                     ; 548E 84f0
        BNE    wall_accept              ; 5490 265d  yes: position accepted
        LDA    col_floor2               ; 5492 b60b4c  or on a floor of the kinds 8-$0C (stairs, conveyor belt, crate)
        ANDA   #$F0                     ; 5495 84f0
        BNE    wall_accept              ; 5497 2656
        LDA    <$21,X                   ; 5499 a68821  item code in the hand: 3, 5 and 6 are the heavy items carried with both hands (kinds 0, 4, 3), no jump with them
        CMPA   #$03                     ; 549C 8103
        BEQ    wall_turn_round          ; 549E 2736
        CMPA   #$05                     ; 54A0 8105
        BEQ    wall_turn_round          ; 54A2 2732
        CMPA   #$06                     ; 54A4 8106
        BEQ    wall_turn_round          ; 54A6 272e
        LDA    <<1,X                    ; 54A8 a601  type - 2 = index
        CMPA   #$22                     ; 54AA 8122
        BCS    b1_loc_54B0              ; 54AC 2502
        SUBA   #$17                     ; 54AE 8017  types $22 and up share the tables of types $B and up
b1_loc_54B0
        SUBA   #$02                     ; 54B0 8002
        LDY    #wall_react_type_tbl     ; 54B2 108e54f4
        LDA    A,Y                      ; 54B6 a6a6  not 0: this type never jumps down
        BNE    wall_turn_round          ; 54B8 261c
        LDD    <<8,U                    ; 54BA ec48  height of the target
        CMPD   <<8,X                    ; 54BC 10a308  target at the same height or higher: turn round
        BEQ    wall_turn_round          ; 54BF 2715
        BCC    wall_turn_round          ; 54C1 2413
        LDA    <$15,U                   ; 54C3 a6c815  target in the air: its height means nothing yet, turn round
        BITA   #$40                     ; 54C6 8540
        BNE    wall_turn_round          ; 54C8 260c
        LDA    #$11                     ; 54CA 8611  state $11 = leap, kind +$4E = 1: down from a ledge
        STA    <$1B,X                   ; 54CC a7881b
        LDA    #$01                     ; 54CF 8601
        STA    <$4E,X                   ; 54D1 a7884e
        BRA    wall_accept              ; 54D4 2019
wall_turn_round
        LDA    <$38,X                   ; 54D6 a68838  stay on this level
        ANDA   #$0F                     ; 54D9 840f
        CMPA   #$0E                     ; 54DB 810e  mode $0E (detour) runs already: only step back
        BEQ    wall_step_back           ; 54DD 270b
        LDA    #$0E                     ; 54DF 860e  start the detour, walking in the opposite direction
        STA    <$38,X                   ; 54E1 a78838
        LDA    <<$0D,X                  ; 54E4 a60d
        ADDA   #$80                     ; 54E6 8b80  opposite direction
        STA    <<$0D,X                  ; 54E8 a70d
wall_step_back
        JSR    obj_move_undo            ; 54EA bd531e  restore the position from before the move
        BRA    b1_loc_54F2              ; 54ED 2003
wall_accept
        JSR    obj_move_commit          ; 54EF bd530a
b1_loc_54F2
        PULS   A,B,DP,X,Y,U,PC          ; 54F2 35fe

* By enemy type 2-$C: not 0 = never jumps down from an edge (type 2 = the last boss, type 10)
wall_react_type_tbl
        FCB    $FF,$00,$00,$00,$00,$00,$00,$00,$FF,$00,$00 ; 54F4

* State $19: entrance of the last boss (type 2, spawn record b0:6548). He waits at x $1B8C, z $160, $60 above the floor, and is moved in steps to the gate at x $1AD4.
* Seven steps in intro_step (b7 = step initialised), one call in two passes. Ends in state 0. In: X enemy.
state19_boss_entry
        LDA    <$1B,X                   ; 54FF a6881b  b7 clear: state is new
        BMI    b1_loc_550A              ; 5502 2b06
        JSR    far_state_begin          ; 5504 bdfe64
        CLR    intro_step               ; 5507 7f0e55  first call: start with step 0
b1_loc_550A
        LDA    intro_step               ; 550A b60e55  number of the step
        ANDA   #$0F                     ; 550D 840f
        LSLA                            ; 550F 48
        LDY    #intro_step_tbl          ; 5510 108e5517
        JMP    [A,Y]                    ; 5514 6eb6  every step ends with RTS to the enemy loop

* Unreached RTS behind the JMP
        FCB    $39                      ; 5516
intro_step_tbl
        FDB    intro_wait               ; 5517  0 waits, changes pose at random
        FDB    intro_get_up             ; 5519  1 turns away
        FDB    intro_walk_right         ; 551B  2 walks off to the right
        FDB    intro_hidden_1           ; 551D  3 out of sight
        FDB    intro_walk_left          ; 551F  4 seen again on floor level, walking to the left
        FDB    intro_hidden_2           ; 5521  5 out of sight behind the gate, asks for the gate
        FDB    intro_finish             ; 5523  6 gate is open: comes out

* Step 0: alternate two poses with random timing until three enemies have come out of b1:6376.
intro_wait
        LDY    #intro_wait_poses        ; 5525 108e5571
        LDA    intro_step               ; 5529 b60e55  b7 = initialised
        BMI    b1_loc_553D              ; 552C 2b0f
        ORA    #$80                     ; 552E 8a80
        STA    intro_step               ; 5530 b70e55  first call: pose index 0, 16 calls
        CLR    <$18,X                   ; 5533 6f8818
        LDA    #$10                     ; 5536 8610
        STA    <$19,X                   ; 5538 a78819
        LDA    ,Y                       ; 553B a6a4
b1_loc_553D
        DEC    <$19,X                   ; 553D 6a8819  this pose goes on
        BNE    b1_loc_5564              ; 5540 2622
        INC    <$18,X                   ; 5542 6c8818  other pose: index 0 or 1
        LDA    <$18,X                   ; 5545 a68818
        CMPA   #$02                     ; 5548 8102
        BCS    b1_loc_5550              ; 554A 2504
        CLR    <$18,X                   ; 554C 6f8818
        CLRA                            ; 554F 4f
b1_loc_5550
        LDA    A,Y                      ; 5550 a6a6
        ORA    <<3,X                    ; 5552 aa03  b7 of the pose = facing
        STA    <<2,X                    ; 5554 a702
        JSR    far_random               ; 5556 bdfb76
        ANDA   #$07                     ; 5559 8407  random pause from intro_wait_times
        LDY    #intro_wait_times        ; 555B 108e5573
        LDA    A,Y                      ; 555F a6a6
        STA    <$19,X                   ; 5561 a78819  calls until the next change
b1_loc_5564
        LDA    final_spawn_n            ; 5564 b60b22  three guards sent down by final_spawn
        CMPA   #$03                     ; 5567 8103
        BCS    b1_loc_5570              ; 5569 2505  not yet: go on waiting
        LDA    #$01                     ; 556B 8601  next step
        STA    intro_step               ; 556D b70e55
b1_loc_5570
        RTS                             ; 5570 39
intro_wait_poses
        FCB    $1D,$1E                  ; 5571

* Calls per pose, 8 random choices
intro_wait_times
        FCB    $20,$18,$10,$08,$10,$18,$20,$08 ; 5573

* Step 1: poses $19 and $1A, 8 calls each. The item that showed the boss until now (boss_stand_in_spawn b5:5C69) is freed.
intro_get_up
        LDA    intro_step               ; 557B b60e55
        BMI    b1_loc_5597              ; 557E 2b17
        ORA    #$80                     ; 5580 8a80  first call
        STA    intro_step               ; 5582 b70e55
        CLR    <$18,X                   ; 5585 6f8818
        LDA    #$19                     ; 5588 8619  pose $19 for 8 calls
        STA    <<2,X                    ; 558A a702
        LDA    #$08                     ; 558C 8608
        STA    <$19,X                   ; 558E a78819
        LDY    intro_prop               ; 5591 10be0e53  item record of the stand-in: not active any more
        CLR    ,Y                       ; 5595 6fa4
b1_loc_5597
        DEC    <$19,X                   ; 5597 6a8819  count the calls of this pose
        BNE    b1_loc_55AF              ; 559A 2613
        INC    <$18,X                   ; 559C 6c8818  second pose, after that the step is over
        LDA    <$18,X                   ; 559F a68818
        CMPA   #$02                     ; 55A2 8102
        BCC    b1_loc_55B0              ; 55A4 240a
        LDA    #$1A                     ; 55A6 861a  pose $1A for 8 calls
        STA    <<2,X                    ; 55A8 a702
        LDA    #$08                     ; 55AA 8608
        STA    <$19,X                   ; 55AC a78819
b1_loc_55AF
        RTS                             ; 55AF 39
b1_loc_55B0
        LDA    #$02                     ; 55B0 8602  step 2
        STA    intro_step               ; 55B2 b70e55
        RTS                             ; 55B5 39

* Step 2: walk to the right until x reaches $1BC0, 2 pixels per call.
intro_walk_right
        LDA    intro_step               ; 55B6 b60e55
        BMI    b1_loc_55E3              ; 55B9 2b28
        ORA    #$80                     ; 55BB 8a80  first call
        STA    intro_step               ; 55BD b70e55
        CLR    <$18,X                   ; 55C0 6f8818
        LDA    #$00                     ; 55C3 8600  +$37 = 0: normal walking pictures
        STA    <$37,X                   ; 55C5 a78837
        STA    <<3,X                    ; 55C8 a703  facing right
        LDA    #$00                     ; 55CA 8600
        ORA    <<3,X                    ; 55CC aa03
        STA    <<2,X                    ; 55CE a702  pose 0 = first walking picture
        LDA    #$01                     ; 55D0 8601
        STA    <$19,X                   ; 55D2 a78819
        LDA    #$40                     ; 55D5 8640  direction $40 = +x
        STA    <<$0D,X                  ; 55D7 a70d
        LDA    #$10                     ; 55D9 8610  speed $10 = 2 pixels per call
        STA    <<$0E,X                  ; 55DB a70e
        LDY    intro_prop               ; 55DD 10be0e53  freed a second time, no effect
        CLR    ,Y                       ; 55E1 6fa4
b1_loc_55E3
        JSR    far_object_move          ; 55E3 bdfb58  no collision test in this scene
        LDD    <<4,X                    ; 55E6 ec04  $1BC0 = end of this walk
        CMPD   #$1BC0                   ; 55E8 10831bc0
        BCS    b1_loc_55F3              ; 55EC 2505
        LDA    #$03                     ; 55EE 8603  step 3
        STA    intro_step               ; 55F0 b70e55
b1_loc_55F3
        JSR    far_walk_animate         ; 55F3 bdfc1e
        RTS                             ; 55F6 39

* Step 3: out of sight at x $1B4E, y $B0, z $100 for $30 calls = 96 passes.
intro_hidden_1
        LDA    intro_step               ; 55F7 b60e55
        BMI    b1_loc_562A              ; 55FA 2b2e
        ORA    #$80                     ; 55FC 8a80  first call: put at floor level, where step 4 starts
        STA    intro_step               ; 55FE b70e55
        LDD    #$1B4E                   ; 5601 cc1b4e
        STD    <<4,X                    ; 5604 ed04
        LDD    #$00B0                   ; 5606 cc00b0  y = $B0
        STD    <<6,X                    ; 5609 ed06
        LDD    #$0100                   ; 560B cc0100  z = $100, ground level
        STD    <<8,X                    ; 560E ed08
        LDA    #$C0                     ; 5610 86c0  direction $C0 = -x, used by step 4
        STA    <<$0D,X                  ; 5612 a70d
        LDA    #$7F                     ; 5614 867f  pose $7F is not drawn
        STA    <<2,X                    ; 5616 a702
        LDA    #$30                     ; 5618 8630
        STA    <$19,X                   ; 561A a78819  wait 48 calls
        LDA    #$00                     ; 561D 8600
        STA    <$37,X                   ; 561F a78837
        CLR    <<$0E,X                  ; 5622 6f0e  speed 0
        LDY    intro_prop               ; 5624 10be0e53  item freed again, no effect
        CLR    ,Y                       ; 5628 6fa4
b1_loc_562A
        DEC    <$19,X                   ; 562A 6a8819  count down
        BNE    b1_loc_5634              ; 562D 2605
        LDA    #$04                     ; 562F 8604  step 4
        STA    intro_step               ; 5631 b70e55
b1_loc_5634
        RTS                             ; 5634 39

* Step 4: poses $5A/$5B in turn, 16 calls each, to the left until x is below $1AFE.
intro_walk_left
        LDY    #intro_walk_poses        ; 5635 108e5679
        LDA    intro_step               ; 5639 b60e55
        BMI    b1_loc_564C              ; 563C 2b0e
        ORA    #$80                     ; 563E 8a80  first call
        STA    intro_step               ; 5640 b70e55
        LDA    #$10                     ; 5643 8610  speed $10 = 2 pixels per call
        STA    <<$0E,X                  ; 5645 a70e
        LDA    #$10                     ; 5647 8610  16 calls per picture; direction $C0 was set in the step before
        STA    <$19,X                   ; 5649 a78819
b1_loc_564C
        DEC    <$19,X                   ; 564C 6a8819  this picture goes on
        BNE    b1_loc_5668              ; 564F 2617
        INC    <$18,X                   ; 5651 6c8818  the other picture
        LDA    <$18,X                   ; 5654 a68818
        CMPA   #$02                     ; 5657 8102
        BCS    b1_loc_565F              ; 5659 2504
        CLR    <$18,X                   ; 565B 6f8818
        CLRA                            ; 565E 4f
b1_loc_565F
        LDA    A,Y                      ; 565F a6a6
        STA    <<2,X                    ; 5661 a702  pose without the facing bit
        LDA    #$10                     ; 5663 8610
        STA    <$19,X                   ; 5665 a78819
b1_loc_5668
        JSR    far_object_move          ; 5668 bdfb58  move without collision
        LDD    <<4,X                    ; 566B ec04  $1AFE = end of this walk
        CMPD   #$1AFE                   ; 566D 10831afe
        BCC    b1_loc_5678              ; 5671 2405
        LDA    #$05                     ; 5673 8605  step 5
        STA    intro_step               ; 5675 b70e55
b1_loc_5678
        RTS                             ; 5678 39
intro_walk_poses
        FCB    $5A,$5B                  ; 5679

* Step 5: out of sight behind the gate at x $1AD4, y $A5, z $100 for $30 calls, then ask for the gate to open (b7 of gate_flags).
intro_hidden_2
        LDA    intro_step               ; 567B b60e55
        BMI    b1_loc_56A8              ; 567E 2b28
        ORA    #$80                     ; 5680 8a80  first call
        STA    intro_step               ; 5682 b70e55
        LDD    #$1AD4                   ; 5685 cc1ad4
        STD    <<4,X                    ; 5688 ed04
        LDD    #$00A5                   ; 568A cc00a5  y = $A5, in the gate
        STD    <<6,X                    ; 568D ed06
        LDD    #$0100                   ; 568F cc0100  z = $100, ground level
        STD    <<8,X                    ; 5692 ed08
        LDA    #$C0                     ; 5694 86c0  direction $C0
        STA    <<$0D,X                  ; 5696 a70d
        LDA    #$7F                     ; 5698 867f  not drawn
        STA    <<2,X                    ; 569A a702
        LDA    #$30                     ; 569C 8630
        STA    <$19,X                   ; 569E a78819  wait 48 calls
        LDA    #$00                     ; 56A1 8600
        STA    <$37,X                   ; 56A3 a78837
        CLR    <<$0E,X                  ; 56A6 6f0e
b1_loc_56A8
        DEC    <$19,X                   ; 56A8 6a8819  count down
        BNE    b1_loc_56B7              ; 56AB 260a
        LDA    #$06                     ; 56AD 8606  step 6
        STA    intro_step               ; 56AF b70e55
        LDA    #$80                     ; 56B2 8680  b7 = request to gate_run in bank 0, which sets b0 when the gate is open
        STA    gate_flags               ; 56B4 b70aec  bank 0 answers in b0 of the same byte
b1_loc_56B7
        RTS                             ; 56B7 39

* Step 6: wait until the gate is open (b0 of gate_flags), then stand there (pose 7), ask for the gate to close and go to state 0. All in one call.
intro_finish
        LDA    gate_flags               ; 56B8 b60aec  b0 = gate is open
        BITA   #$01                     ; 56BB 8501
        BEQ    b1_loc_56F4              ; 56BD 2735  still moving: wait
        LDA    intro_step               ; 56BF b60e55
        BMI    b1_loc_56DA              ; 56C2 2b16
        ORA    #$80                     ; 56C4 8a80
        STA    intro_step               ; 56C6 b70e55
        LDA    #$08                     ; 56C9 8608  speed 8 for the one step below
        STA    <<$0E,X                  ; 56CB a70e
        LDA    #$01                     ; 56CD 8601
        STA    <$19,X                   ; 56CF a78819
        CLR    <$18,X                   ; 56D2 6f8818
        CLR    <<3,X                    ; 56D5 6f03  facing right, normal walking pictures
        CLR    <$37,X                   ; 56D7 6f8837
b1_loc_56DA
        JSR    far_walk_animate         ; 56DA bdfc1e  one step to the left (direction $C0), 1 pixel
        JSR    far_object_move          ; 56DD bdfb58
        LDA    #$07                     ; 56E0 8607  pose 7 = standing
        STA    <<2,X                    ; 56E2 a702
        LDA    gate_flags               ; 56E4 b60aec  b7 again: the gate closes behind him
        ORA    #$80                     ; 56E7 8a80
        STA    gate_flags               ; 56E9 b70aec
        LDA    #$00                     ; 56EC 8600
        STA    <$1B,X                   ; 56EE a7881b  state 0: normal behaviour from now on
        CLR    intro_step               ; 56F1 7f0e55  free for a new game
b1_loc_56F4
        RTS                             ; 56F4 39

* For all 9 enemies in play: distance to each player, and entry into the near / far lists of that player.
enemies_measure
        LDX    #enemies                 ; 56F5 8e045e
        CLR    enemy_index              ; 56F8 7f09f0  number of the enemy, goes into the lists
        CLR    <near_p1_n               ; 56FB 0f80  empty lists; each holds pairs (distance, enemy number)
        CLR    <far_p1_n                ; 56FD 0f93
        CLR    <near_p2_n               ; 56FF 0fa6
        CLR    <far_p2_n                ; 5701 0fb9
b1_loc_5703
        LDA    ,X                       ; 5703 a684  b7 active and b6 in play are both needed
        ANDA   #$C0                     ; 5705 84c0
        CMPA   #$C0                     ; 5707 81c0
        BNE    b1_loc_5716              ; 5709 260b
        LDY    #measure_mask_tbl        ; 570B 108e5724
        LDA    <player_mask             ; 570F 9629
        ANDA   #$03                     ; 5711 8403
        LSLA                            ; 5713 48
        JSR    [A,Y]                    ; 5714 adb6  measure and enter it into a list
b1_loc_5716
        LDB    #$55                     ; 5716 c655  size of an enemy record is $55, not $5E
        ABX                             ; 5718 3a
        INC    enemy_index              ; 5719 7c09f0
        LDA    enemy_index              ; 571C b609f0
        CMPA   #$09                     ; 571F 8109  nine records
        BCS    b1_loc_5703              ; 5721 25e0
        RTS                             ; 5723 39

* Index = player_mask b1-b0
measure_mask_tbl
        FDB    measure_none             ; 5724
        FDB    measure_p1               ; 5726
        FDB    measure_p2               ; 5728
        FDB    measure_both             ; 572A

* No player in the game.
measure_none
        RTS                             ; 572C 39  not reached: the game loop ends when nobody plays

* Only player 1.
measure_p1
        LDY    #player1                 ; 572D 108e03a2
        JSR    enemy_measure_player     ; 5731 bd5755
        JSR    far_rank_add_p1          ; 5734 bdf900  list of player 1
        RTS                             ; 5737 39

* Only player 2.
measure_p2
        LDY    #player2                 ; 5738 108e0400  rare: only after player 1 has run out of lives and player 2 goes on
        JSR    enemy_measure_player     ; 573C bd5755
        JSR    far_rank_add_p2          ; 573F bdf90a  list of player 2
        RTS                             ; 5742 39

* Both players: measure both, the bank 5 routine enters the enemy in the list of the closer one.
measure_both
        LDY    #player1                 ; 5743 108e03a2
        JSR    enemy_measure_player     ; 5747 bd5755
        LDY    #player2                 ; 574A 108e0400
        JSR    enemy_measure_player     ; 574E bd5755
        JSR    far_rank_add_nearer      ; 5751 bdf914
        RTS                             ; 5754 39

* Distances are taken 16 pixels further on in x for somebody who lies on the ground (state 5): the feet are at x, the body lies in front.
enemy_measure_player
        LEAS   <<-$0F,S                 ; 5755 3271
        LDD    <<4,Y                    ; 5757 ec24  S+0 = x of the player, S+2 = x of the enemy, both are changed for a moment
        STD    ,S                       ; 5759 ede4
        LDD    <<4,X                    ; 575B ec04
        STD    <<2,S                    ; 575D ed62
        LDA    <$1B,Y                   ; 575F a6a81b  an object in state 5 is measured 16 pixels further along its facing
        ANDA   #$7F                     ; 5762 847f
        CMPA   #$05                     ; 5764 8105
        BNE    b1_loc_5776              ; 5766 260e
        LDD    #$0010                   ; 5768 cc0010  +16 when looking right, -16 when looking left
        TST    <<3,Y                    ; 576B 6d23
        BPL    b1_loc_5772              ; 576D 2a03
        LDD    #$FFF0                   ; 576F ccfff0
b1_loc_5772
        ADDD   <<4,Y                    ; 5772 e324
        STD    <<4,Y                    ; 5774 ed24  player x moved for the measurement
b1_loc_5776
        LDA    <$1B,X                   ; 5776 a6881b  the same for the enemy; the mask $0F also takes state $15 for state 5 (bug, no enemy uses $15)
        ANDA   #$0F                     ; 5779 840f
        CMPA   #$05                     ; 577B 8105
        BNE    b1_loc_578D              ; 577D 260e
        LDD    #$0010                   ; 577F cc0010
        TST    <<3,X                    ; 5782 6d03
        BPL    b1_loc_5789              ; 5784 2a03
        LDD    #$FFF0                   ; 5786 ccfff0
b1_loc_5789
        ADDD   <<4,X                    ; 5789 e304
        STD    <<4,X                    ; 578B ed04  enemy x moved
b1_loc_578D
        STY    <tmp0                    ; 578D 109f00  the player is the second object for the distance
        JSR    far_object_delta_xy      ; 5790 bdfb4e  object_delta_xy: tmp0 side bits, tmp1 |dx|, tmp3 |dy|
        CMPY   #$03A2                   ; 5793 108c03a2  Y tells which player was measured
        BNE    b1_loc_57C3              ; 5797 262a
        LDA    <$13,X                   ; 5799 a68813  player 1: side bits into b1-b0 of +$13
        ANDA   #$FC                     ; 579C 84fc
        ORA    <tmp0                    ; 579E 9a00
        STA    <$13,X                   ; 57A0 a78813
        LDD    <tmp1                    ; 57A3 dc01  |dx| as a word
        TST    <tmp1                    ; 57A5 0d01
        BEQ    b1_loc_57AD              ; 57A7 2704  high byte 0: fits into a byte
        LDA    #$FF                     ; 57A9 86ff  limited to $FF
        STA    <tmp2                    ; 57AB 9702
b1_loc_57AD
        LDA    <tmp2                    ; 57AD 9602
        STA    <$3A,X                   ; 57AF a7883a  +$3A = |dx| to player 1
        LDD    <tmp3                    ; 57B2 dc03  the same for |dy|
        TST    <tmp3                    ; 57B4 0d03
        BEQ    b1_loc_57BC              ; 57B6 2704
        LDA    #$FF                     ; 57B8 86ff  not reached: the walkable depth is less than 256
        STA    <tmp4                    ; 57BA 9704
b1_loc_57BC
        LDA    <tmp4                    ; 57BC 9604
        STA    <$3B,X                   ; 57BE a7883b  +$3B = |dy| to player 1
        BRA    b1_loc_57EB              ; 57C1 2028
b1_loc_57C3
        LDA    <$14,X                   ; 57C3 a68814  player 2: side bits into b1-b0 of +$14
        ANDA   #$FC                     ; 57C6 84fc
        ORA    <tmp0                    ; 57C8 9a00
        STA    <$14,X                   ; 57CA a78814
        LDD    <tmp1                    ; 57CD dc01  |dx|
        TST    <tmp1                    ; 57CF 0d01
        BEQ    b1_loc_57D7              ; 57D1 2704
        LDA    #$FF                     ; 57D3 86ff  limited to $FF
        STA    <tmp2                    ; 57D5 9702
b1_loc_57D7
        LDA    <tmp2                    ; 57D7 9602
        STA    <$3C,X                   ; 57D9 a7883c  +$3C = |dx| to player 2
        LDD    <tmp3                    ; 57DC dc03  |dy|
        TST    <tmp3                    ; 57DE 0d03
        BEQ    b1_loc_57E6              ; 57E0 2704
        LDA    #$FF                     ; 57E2 86ff
        STA    <tmp4                    ; 57E4 9704
b1_loc_57E6
        LDA    <tmp4                    ; 57E6 9604
        STA    <$3D,X                   ; 57E8 a7883d  +$3D = |dy| to player 2
b1_loc_57EB
        LDD    ,S                       ; 57EB ece4  undo the 16 pixel shifts
        STD    <<4,Y                    ; 57ED ed24
        LDD    <<2,S                    ; 57EF ec62
        STD    <<4,X                    ; 57F1 ed04  x of the enemy
        LEAS   <<$0F,S                  ; 57F3 326f
        RTS                             ; 57F5 39

* Runs every 32 frames after the sort (b5:6F7F).
enemies_rank
        PSHS   U,Y,X,DP,B,A             ; 57F6 347e
        LDD    #$0000                   ; 57F8 cc0000
        STA    p1_near_count            ; 57FB b703e1  +$3F of a player = number of near enemies; written only here, never read
        STA    p2_near_count            ; 57FE b7043f
        STA    player1+$3E              ; 5801 b703e0  +$3E of a player, never read either
        STA    player2+$3E              ; 5804 b7043e
        STD    p1_nearest_enemy         ; 5807 fd03de  no nearest enemy yet
        STD    p2_nearest_enemy         ; 580A fd043c
        LDA    <player_mask             ; 580D 9629
        ANDA   #$03                     ; 580F 8403  which players are in the game
        LSLA                            ; 5811 48
        LDY    #rank_mask_tbl           ; 5812 108e581a
        JSR    [A,Y]                    ; 5816 adb6
        PULS   A,B,DP,X,Y,U,PC          ; 5818 35fe
rank_mask_tbl
        FDB    rank_none                ; 581A
        FDB    rank_p1                  ; 581C
        FDB    rank_p2                  ; 581E
        FDB    rank_both                ; 5820

* No player in the game.
rank_none
        RTS                             ; 5822 39  not reached: the game loop ends when nobody plays

* All enemies go for player 1: near list first, then the far list; the rank counts on in tmp0.
rank_p1 CLR    <tmp0                    ; 5823 0f00  rank 0 for the nearest one
        LDA    <near_p1_n               ; 5825 9680  enemies closer than $40
        BEQ    b1_loc_583B              ; 5827 2712
        STA    p1_near_count            ; 5829 b703e1
        LDY    #$0082                   ; 582C 108e0082  points at the enemy index of the first pair
        CLR    <tmp1                    ; 5830 0f01  entries done
b1_loc_5832
        JSR    far_rank_assign_p1       ; 5832 bdf91e  enemy at Y gets rank tmp0; Y goes on by 2
        LDA    <tmp1                    ; 5835 9601
        CMPA   <near_p1_n               ; 5837 9180
        BCS    b1_loc_5832              ; 5839 25f7
b1_loc_583B
        LDA    <far_p1_n                ; 583B 9693  then those further away; tmp0 goes on counting
        BEQ    b1_loc_584E              ; 583D 270f
        LDY    #$0095                   ; 583F 108e0095  enemy number of the first far pair
        CLR    <tmp1                    ; 5843 0f01
b1_loc_5845
        JSR    far_rank_assign_p1       ; 5845 bdf91e  as above
        LDA    <tmp1                    ; 5848 9601
        CMPA   <far_p1_n                ; 584A 9193
        BCS    b1_loc_5845              ; 584C 25f7
b1_loc_584E
        RTS                             ; 584E 39

* Same for player 2.
rank_p2 CLR    <tmp0                    ; 584F 0f00  rare, see b1:5738; also when player 1 is out for a moment (b1:587E)
        LDA    <near_p2_n               ; 5851 96a6  near list of player 2
        BEQ    b1_loc_5867              ; 5853 2712
        STA    p2_near_count            ; 5855 b7043f
        LDY    #$00A8                   ; 5858 108e00a8  enemy number of its first pair
        CLR    <tmp1                    ; 585C 0f01
b1_loc_585E
        JSR    far_rank_assign_p2       ; 585E bdf928  give the next rank
        LDA    <tmp1                    ; 5861 9601
        CMPA   <near_p2_n               ; 5863 91a6
        BCS    b1_loc_585E              ; 5865 25f7
b1_loc_5867
        LDA    <far_p2_n                ; 5867 96b9  far list of player 2
        BEQ    b1_loc_587A              ; 5869 270f
        LDY    #$00BB                   ; 586B 108e00bb  enemy number of its first pair
        CLR    <tmp1                    ; 586F 0f01
b1_loc_5871
        JSR    far_rank_assign_p2       ; 5871 bdf928  give the next rank
        LDA    <tmp1                    ; 5874 9601
        CMPA   <far_p2_n                ; 5876 91b9
        BCS    b1_loc_5871              ; 5878 25f7
b1_loc_587A
        RTS                             ; 587A 39

* Two players: merge the lists alternately, then rank entry by entry for player 1 and player 2 in turn.
rank_both
        LDA    player1                  ; 587B b603a2
        LBPL   rank_p2                  ; 587E 102affcd  player 1 not active: only player 2
        LDA    player2                  ; 5882 b60400
        LBPL   rank_p1                  ; 5885 102aff9a  player 2 not active: only player 1
        PSHS   U,Y,X,DP,B,A             ; 5889 347e
        CLR    <tmp2                    ; 588B 0f02  tmp2 / tmp3 = length of the merged near / far list
        CLR    <tmp3                    ; 588D 0f03
        CLR    <tmp4                    ; 588F 0f04  tmp4 = player who takes the first entry
        LDA    <near_p1_n               ; 5891 9680  near list of player 1
        BNE    b1_loc_589B              ; 5893 2606
        LDA    <near_p2_n               ; 5895 96a6  both near lists empty: far lists only
        BEQ    b1_loc_58DB              ; 5897 2742
        INC    <tmp4                    ; 5899 0c04  near list of player 1 empty: start with player 2
b1_loc_589B
        LDA    <near_p1_n               ; 589B 9680  entries left to copy: tmp0 from X, tmp1 from Y
        STA    <tmp0                    ; 589D 9700
        LDA    <near_p2_n               ; 589F 96a6
        STA    <tmp1                    ; 58A1 9701
        LDU    #near_merged             ; 58A3 ce09f9  U = write position
        LDX    #$0081                   ; 58A6 8e0081  X = near list of player 1
        LDY    #$00A7                   ; 58A9 108e00a7  Y = near list of player 2
        TST    <tmp4                    ; 58AD 0d04
        BEQ    b1_loc_58BD              ; 58AF 270c
        TFR    X,D                      ; 58B1 1f10  player 2 first: exchange list pointers and counts
        TFR    Y,X                      ; 58B3 1f21
        TFR    D,Y                      ; 58B5 1f02
        LDD    <tmp0                    ; 58B7 dc00  and the two counts
        STA    <tmp1                    ; 58B9 9701
        STB    <tmp0                    ; 58BB d700
b1_loc_58BD
        TST    <tmp0                    ; 58BD 0d00  take one from the first list
        BEQ    b1_loc_58C9              ; 58BF 2708
        LDD    ,X++                     ; 58C1 ec81  distance and number together
        STD    ,U++                     ; 58C3 edc1
        INC    <tmp2                    ; 58C5 0c02
        DEC    <tmp0                    ; 58C7 0a00
b1_loc_58C9
        TST    <tmp1                    ; 58C9 0d01  take one from the second list
        BEQ    b1_loc_58D5              ; 58CB 2708
        LDD    ,Y++                     ; 58CD eca1
        STD    ,U++                     ; 58CF edc1
        INC    <tmp2                    ; 58D1 0c02
        DEC    <tmp1                    ; 58D3 0a01
b1_loc_58D5
        LDA    <tmp0                    ; 58D5 9600  until both are empty
        ORA    <tmp1                    ; 58D7 9a01
        BNE    b1_loc_58BD              ; 58D9 26e2
b1_loc_58DB
        LDU    #far_merged              ; 58DB ce0a1d  far lists the same way, but always starting with player 1, whoever is next in tmp4 (see b1:5930)
        LDX    #$0094                   ; 58DE 8e0094
        LDY    #$00BA                   ; 58E1 108e00ba  Y = far list of player 2
        LDA    <far_p1_n                ; 58E5 9693  both counts
        LDB    <far_p2_n                ; 58E7 d6b9
        STD    <tmp0                    ; 58E9 dd00
b1_loc_58EB
        TST    <tmp0                    ; 58EB 0d00
        BEQ    b1_loc_58F7              ; 58ED 2708
        LDD    ,X++                     ; 58EF ec81  one of player 1
        STD    ,U++                     ; 58F1 edc1
        INC    <tmp3                    ; 58F3 0c03
        DEC    <tmp0                    ; 58F5 0a00
b1_loc_58F7
        TST    <tmp1                    ; 58F7 0d01
        BEQ    b1_loc_5903              ; 58F9 2708
        LDD    ,Y++                     ; 58FB eca1  one of player 2
        STD    ,U++                     ; 58FD edc1
        INC    <tmp3                    ; 58FF 0c03
        DEC    <tmp1                    ; 5901 0a01
b1_loc_5903
        LDA    <tmp0                    ; 5903 9600  until both are empty
        ORA    <tmp1                    ; 5905 9a01
        BNE    b1_loc_58EB              ; 5907 26e2
        CLR    <tmp0                    ; 5909 0f00  next rank for player 1
        CLR    <tmp1                    ; 590B 0f01  next rank for player 2
        LDA    <tmp2                    ; 590D 9602  no near enemies
        BEQ    b1_loc_5926              ; 590F 2715
        LDY    #near_merged_no          ; 5911 108e09fa  enemy number in the first pair
        CLR    <tmp5                    ; 5915 0f05
b1_loc_5917
        JSR    far_rank_assign_both     ; 5917 bdf932  this enemy goes for player tmp4 and gets his next rank
        LDA    <tmp4                    ; 591A 9604
        EORA   #$01                     ; 591C 8801  alternate, also when one list was longer than the other
        STA    <tmp4                    ; 591E 9704
        LDA    <tmp5                    ; 5920 9605  until all near ones are done
        CMPA   <tmp2                    ; 5922 9102
        BCS    b1_loc_5917              ; 5924 25f1
b1_loc_5926
        LDY    #far_merged_no           ; 5926 108e0a1e  now the far ones; tmp4 goes on from the near list
        CLR    <tmp5                    ; 592A 0f05  entries done
        LDA    <tmp3                    ; 592C 9603
        BEQ    b1_loc_593F              ; 592E 270f
b1_loc_5930
        JSR    far_rank_assign_both     ; 5930 bdf932  the turn goes on from the near list: after an odd number of near entries the first far enemy, nearest to player 1, goes for player 2
        LDA    <tmp4                    ; 5933 9604  the other player is next
        EORA   #$01                     ; 5935 8801
        STA    <tmp4                    ; 5937 9704
        LDA    <tmp5                    ; 5939 9605  until all far ones are done
        CMPA   <tmp3                    ; 593B 9103
        BCS    b1_loc_5930              ; 593D 25f1
b1_loc_593F
        PULS   A,B,DP,X,Y,U,PC          ; 593F 35fe

* ptr_0e = enemies + $55 * index at $0F.
enemy_record_ptr
        PSHS   Y,X,B,A                  ; 5941 3436
        LDX    #enemies                 ; 5943 8e045e
        LDA    <tmp15                   ; 5946 960f
        LDB    #$55                     ; 5948 c655
        MUL                             ; 594A 3d
        LEAX   D,X                      ; 594B 308b  record = base + $55 * number
        STX    <ptr_0e                  ; 594D 9f0e
        PULS   A,B,X,Y,PC               ; 594F 35b6

* AI mode 0: react to a target who holds somebody, is held or lies on the ground. In: X enemy. Carry set = AI mode +$38 changed.
ai_check_player_hold
        PSHS   Y,X,DP,B,A               ; 5951 343e
        LDY    target_obj               ; 5953 10be0e4b
        LDA    <$1B,Y                   ; 5957 a6a81b  state of the target
        ANDA   #$7F                     ; 595A 847f
        CMPA   #$0A                     ; 595C 810a  state $0A: held from behind, his front is open. Mode 6 (walk round him) only when he does not face this enemy
        BNE    b1_loc_5969              ; 595E 2609
        JSR    target_faces_enemy       ; 5960 bd5b90
        BEQ    b1_loc_5996              ; 5963 2731  he looks here: go on and hit him
        LDA    #$06                     ; 5965 8606
        BNE    b1_loc_598F              ; 5967 2626
b1_loc_5969
        CMPA   #$09                     ; 5969 8109  states 6, 8, 9: he holds somebody and looks at him
        BEQ    b1_loc_5975              ; 596B 2708
        CMPA   #$06                     ; 596D 8106
        BEQ    b1_loc_5975              ; 596F 2704
        CMPA   #$08                     ; 5971 8108
        BNE    b1_loc_597E              ; 5973 2609
b1_loc_5975
        JSR    target_faces_enemy       ; 5975 bd5b90  mode 6 only when he faces this enemy: get behind him
        BNE    b1_loc_5996              ; 5978 261c
b1_loc_597A
        LDA    #$06                     ; 597A 8606  mode 6 = circle round
        BRA    b1_loc_598F              ; 597C 2011
b1_loc_597E
        CMPA   #$0C                     ; 597E 810c  state $0C: held from the front, not visible himself
        BEQ    b1_loc_597A              ; 5980 27f8
        CMPA   #$05                     ; 5982 8105  state 5: he lies on the ground
        BNE    b1_loc_5996              ; 5984 2610
        LDA    target_dx                ; 5986 b60e48
        CMPA   #$2C                     ; 5989 812c
        BCC    b1_loc_5996              ; 598B 2409  $2C pixels or more: far enough
        LDA    #$0B                     ; 598D 860b  mode $0B: back off, so that he can get up
b1_loc_598F
        STA    <$38,X                   ; 598F a78838  new AI mode, b7 clear = starts from the beginning
        ORCC   #$01                     ; 5992 1a01
        PULS   A,B,DP,X,Y,PC            ; 5994 35be
b1_loc_5996
        ANDCC  #$FE                     ; 5996 1cfe  nothing changed
        PULS   A,B,DP,X,Y,PC            ; 5998 35be

* AI mode 6, only while the target is held or holds somebody: end the walk round him when the enemy stands on the useful side.
* Carry set = +$38 changed to 0 (attack), 1 (get behind him) or 2 (get in front of him).
ai_hold_followup
        PSHS   Y,X,DP,B,A               ; 599A 343e
        LDY    target_obj               ; 599C 10be0e4b
        LDA    <$1B,Y                   ; 59A0 a6a81b  state of the target
        ANDA   #$3F                     ; 59A3 843f
        CMPA   #$0A                     ; 59A5 810a  held from behind: his front is the place to hit
        BNE    b1_loc_59B7              ; 59A7 260e
        JSR    target_faces_enemy       ; 59A9 bd5b90
        BEQ    b1_loc_59DF              ; 59AC 2731  he looks here already: attack
        JSR    rank2_same_side          ; 59AE bd5bf7  circling makes sense only while the enemy of rank 2 is on another side
        BNE    b1_loc_59E7              ; 59B1 2634  not on the side of the third enemy: keep circling
        LDA    #$02                     ; 59B3 8602  mode 2: get in front
        BNE    b1_loc_59E0              ; 59B5 2629  always taken
b1_loc_59B7
        CMPA   #$09                     ; 59B7 8109  states 6, 8, 9 = he holds somebody: his back is the place to hit
        BEQ    b1_loc_59C3              ; 59B9 2708
        CMPA   #$06                     ; 59BB 8106
        BEQ    b1_loc_59C3              ; 59BD 2704
        CMPA   #$08                     ; 59BF 8108
        BNE    b1_loc_59D1              ; 59C1 260e
b1_loc_59C3
        JSR    target_faces_enemy       ; 59C3 bd5b90  looks away: attack
        BNE    b1_loc_59DF              ; 59C6 2617
        JSR    rank2_same_side          ; 59C8 bd5bf7  he holds somebody and looks here
        BNE    b1_loc_59E7              ; 59CB 261a
        LDA    #$01                     ; 59CD 8601  mode 1: get behind him
        BNE    b1_loc_59E0              ; 59CF 260f  always taken
b1_loc_59D1
        LDA    target_dy                ; 59D1 b60e49  target neither of these states: mode 0 once it is closer than 4 in y and $24 in x
        CMPA   #$04                     ; 59D4 8104  rows more than 3 apart: keep circling
        BCC    b1_loc_59E7              ; 59D6 240f
        LDA    target_dx                ; 59D8 b60e48
        CMPA   #$24                     ; 59DB 8124  $24 pixels or more in x: keep circling
        BCC    b1_loc_59E7              ; 59DD 2408
b1_loc_59DF
        CLRA                            ; 59DF 4f  mode 0: attack
b1_loc_59E0
        STA    <$38,X                   ; 59E0 a78838  new AI mode
        ORCC   #$01                     ; 59E3 1a01
        PULS   A,B,DP,X,Y,PC            ; 59E5 35be
b1_loc_59E7
        ANDCC  #$FE                     ; 59E7 1cfe  mode 6 goes on
        PULS   A,B,DP,X,Y,PC            ; 59E9 35be

* AI mode 7 (keep a distance), meant for the enemy of rank 2: join in (mode 0, carry set) while the target holds the rank 0 enemy from the front
* and rank 1 stands on the other side. Never works: +$39 has b7 set whenever a state routine runs ($BAC8), so the compare with 2 fails (bug).
ai_rank2_attack
        PSHS   Y,X,B,A                  ; 59EB 3436
        LDA    <$39,X                   ; 59ED a68839
        CMPA   #$02                     ; 59F0 8102  A is $82 for rank 2 here ($BAC8 sets b7), so this never holds; b1:43D9 masks b7 first
        BNE    b1_loc_5A32              ; 59F2 263e
        LDY    target_obj               ; 59F4 10be0e4b  not reached, see above
        LDA    <$54,Y                   ; 59F8 a6a854  index of the rank 0 enemy
        STA    <tmp15                   ; 59FB 970f
        JSR    enemy_record_ptr         ; 59FD bd5941  ptr_0e = record of the rank 0 enemy
        LDY    <ptr_0e                  ; 5A00 109e0e
        LDA    <$1B,Y                   ; 5A03 a6a81b  only if he is held (state $0C)
        ANDA   #$3F                     ; 5A06 843f
        CMPA   #$0C                     ; 5A08 810c
        BNE    b1_loc_5A32              ; 5A0A 2626
        JSR    rank1_same_side          ; 5A0C bd5bf1  rank 1 on this side already: stay back
        BEQ    b1_loc_5A32              ; 5A0F 2721
        LDY    target_obj               ; 5A11 10be0e4b
        LDA    <$1B,Y                   ; 5A15 a6a81b  state of the target
        ANDA   #$3F                     ; 5A18 843f
        CMPA   #$0A                     ; 5A1A 810a  held from behind: he must look at this enemy
        BNE    b1_loc_5A25              ; 5A1C 2607
        JSR    target_faces_enemy       ; 5A1E bd5b90
        BEQ    b1_loc_5A2A              ; 5A21 2707
        BNE    b1_loc_5A32              ; 5A23 260d
b1_loc_5A25
        JSR    target_faces_enemy       ; 5A25 bd5b90  any other state: he must look away
        BEQ    b1_loc_5A32              ; 5A28 2708
b1_loc_5A2A
        CLRA                            ; 5A2A 4f  mode 0: approach and attack
        STA    <$38,X                   ; 5A2B a78838
        ORCC   #$01                     ; 5A2E 1a01
        PULS   A,B,X,Y,PC               ; 5A30 35b6
b1_loc_5A32
        ANDCC  #$FE                     ; 5A32 1cfe  no change
        PULS   A,B,X,Y,PC               ; 5A34 35b6

* Step back from a target that attacks. In: X enemy. Carry set = move away now. b5 of +$38 = retreat in progress.
* Not a matter of chance as intended: see b1:5A84.
ai_evade_attack
        PSHS   U,Y,X,DP,B,A             ; 5A36 347e
        LDA    <$38,X                   ; 5A38 a68838
        ANDA   #$20                     ; 5A3B 8420
        BNE    evade_reach_check        ; 5A3D 2647  retreating already: only check the distance
        LDY    target_obj               ; 5A3F 10be0e4b
        LDA    <$1B,Y                   ; 5A43 a6a81b  state of the target
        ANDA   #$3F                     ; 5A46 843f
        CMPA   #$07                     ; 5A48 8107  7 = attack
        LBNE   evade_no                 ; 5A4A 1026007a
        LDA    <frame_count             ; 5A4E 9651  passes; an enemy moves in every second one
        ANDA   #$0E                     ; 5A50 840e  decide only in 2 of 16 frames
        LBNE   evade_no                 ; 5A52 10260072
        LDA    <$1E,Y                   ; 5A56 a6a81e  attack number of the target
        ANDA   #$7F                     ; 5A59 847f
        CMPA   #$09                     ; 5A5B 8109  attack 9 is tested apart, but both ways need a target that faces this enemy
        BNE    b1_loc_5A66              ; 5A5D 2607
        JSR    target_faces_enemy       ; 5A5F bd5b90  attack 9 = kicks an item
        BNE    evade_no                 ; 5A62 2664  looks away: no danger
        BEQ    b1_loc_5A6B              ; 5A64 2705  attack 9 and he looks here: same as the other attacks
b1_loc_5A66
        JSR    target_faces_enemy       ; 5A66 bd5b90
        BNE    evade_no                 ; 5A69 265d  looks away: no danger
b1_loc_5A6B
        LDB    <<1,X                    ; 5A6B e601  type - 2 = index, types $22 and up follow after $0C
        CMPB   #$22                     ; 5A6D c122
        BCS    b1_loc_5A73              ; 5A6F 2502
        SUBB   #$17                     ; 5A71 c017
b1_loc_5A73
        SUBB   #$02                     ; 5A73 c002
        LDA    #$07                     ; 5A75 8607  highest level
        STA    <tmp0                    ; 5A77 9700

* FIX step_back: the result of the random test decides. The way back through the bank switch had lost its flags.
        LDU    #evade_chance_tbl        ; 5A79 ce5acc
        LDA    B,U                      ; 5A7C a6c5  level by type, 2 or 3
        STA    <tmp1                    ; 5A7E 9701
        JSR    far_chance_roll          ; 5A80 bdfc0a  A = $FF with a chance of (3 or 4 + difficulty) / 8, else 0
        TSTA                            ; 5A83 4d  set the flags again
        BEQ    evade_no                 ; 5A84 2742  0 = no reaction
evade_reach_check
        LDY    target_obj               ; 5A86 10be0e4b
        LDA    <$1E,Y                   ; 5A8A a6a81e  attack of the target selects the two distances
        ANDA   #$7F                     ; 5A8D 847f
        LSLA                            ; 5A8F 48  2 bytes per attack
        LDY    #attack_reach_tbl        ; 5A90 108e5ad7
        LEAY   A,Y                      ; 5A94 31a6
        LDA    ,Y+                      ; 5A96 a6a0
        BMI    evade_end                ; 5A98 2b26  $FF: attacks $14-$17, only from inside a hold: ignored
        CMPA   target_dx                ; 5A9A b10e48  |dx| within the first distance: retreat
        BCC    b1_loc_5AAD              ; 5A9D 240e
        LDA    ,Y+                      ; 5A9F a6a0  |dx| within the second distance: retreat
        CMPA   target_dx                ; 5AA1 b10e48
        BCC    b1_loc_5AAD              ; 5AA4 2407
        LDA    #$04                     ; 5AA6 8604  out of reach: AI mode 4, wait for the target
        STA    <$38,X                   ; 5AA8 a78838
        BRA    evade_end                ; 5AAB 2013
b1_loc_5AAD
        LDA    <$38,X                   ; 5AAD a68838  b5 = retreat in progress
        ORA    #$20                     ; 5AB0 8a20
        STA    <$38,X                   ; 5AB2 a78838
        LDA    target_dy                ; 5AB5 b60e49  more than 11 rows apart: no need to move
        CMPA   #$0C                     ; 5AB8 810c  retreat only while |dy| is below $0C
        BCC    evade_no                 ; 5ABA 240c
        ORCC   #$01                     ; 5ABC 1a01  the caller walks away from the target
        BRA    b1_loc_5ACA              ; 5ABE 200a
evade_end
        LDA    <$38,X                   ; 5AC0 a68838  b5 off: retreat over
        ANDA   #$DF                     ; 5AC3 84df
        STA    <$38,X                   ; 5AC5 a78838
evade_no
        ANDCC  #$FE                     ; 5AC8 1cfe  no retreat now
b1_loc_5ACA
        PULS   A,B,DP,X,Y,U,PC          ; 5ACA 35fe

* Level for the chance by enemy type 2-$C; without effect, see b1:5A84
evade_chance_tbl
        FCB    $02,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03 ; 5ACC

* By attack number +$1E of the target, 0-$17: two distances in pixels. The retreat goes on while |dx| is not above either of them, so only the larger one counts.
* Number $FF (no attack yet) gives index -2: the two bytes $03 $03 in front of the table are read (see bugs/b1b.md).
attack_reach_tbl
        FCB    $24,$2C                  ; 5AD7  attack 0: punches
        FCB    $24,$2C                  ; 5AD9  1: strike with poses $1E
        FCB    $24,$2E                  ; 5ADB  2: jump kick
        FCB    $24,$2C                  ; 5ADD
        FCB    $24,$2C                  ; 5ADF
        FCB    $24,$2C                  ; 5AE1
        FCB    $24,$2E                  ; 5AE3  6: jump kick with a turn
        FCB    $24,$2C                  ; 5AE5
        FCB    $24,$2E                  ; 5AE7
        FCB    $24,$2C                  ; 5AE9  9: kicks an item
        FCB    $24,$2C                  ; 5AEB
        FCB    $24,$2C                  ; 5AED
        FCB    $24,$2C                  ; 5AEF
        FCB    $24,$2C                  ; 5AF1
        FCB    $24,$2E                  ; 5AF3
        FCB    $24,$2E                  ; 5AF5
        FCB    $24,$2C                  ; 5AF7
        FCB    $24,$2C                  ; 5AF9
        FCB    $24,$2C                  ; 5AFB
        FCB    $24,$2C                  ; 5AFD
        FCB    $FF,$FF                  ; 5AFF  $14 and $15: from inside a hold
        FCB    $FF,$FF                  ; 5B01
        FCB    $FF,$FF                  ; 5B03  $16 and $17: do not exist
        FCB    $FF,$FF                  ; 5B05

* Duck (state 4, pose $10) under attack 1 or the jump kick of a target close by. In: X enemy. Carry set = state 4 entered.
ai_try_state4
        LEAS   <<-4,S                   ; 5B07 327c  4 bytes of stack, not used
        LDA    <$21,X                   ; 5B09 a68821  item code in the hand
        CMPA   #$03                     ; 5B0C 8103  weapon codes 0, 1, 2, 4 and 6 only
        BCS    b1_loc_5B1A              ; 5B0E 250a
        CMPA   #$04                     ; 5B10 8104
        BEQ    b1_loc_5B1A              ; 5B12 2706  4 = dynamite: allowed; 0 = nothing, 1 = knife, 2 = kind 7 are allowed too
        CMPA   #$06                     ; 5B14 8106
        LBNE   duck_no                  ; 5B16 10260066  6 = kind 3, a heavy one, passes as well; 3, 5, 7: never ducks
b1_loc_5B1A
        LDA    <frame_count             ; 5B1A 9651
        ANDA   #$06                     ; 5B1C 8406  decide only in 2 of 8 frames
        BNE    duck_no                  ; 5B1E 2660  not a pass for decisions
        LDY    target_obj               ; 5B20 10be0e4b
        LDD    <<8,Y                    ; 5B24 ec28  height of the target above the enemy
        SUBD   <<8,X                    ; 5B26 a308
        BMI    duck_no                  ; 5B28 2b56  lower: no danger
        CMPD   #$0050                   ; 5B2A 10830050  $50 pixels or more above
        BCC    duck_no                  ; 5B2E 2450
        LDA    target_dy                ; 5B30 b60e49
        CMPA   #$04                     ; 5B33 8104  not in the same row
        BCC    duck_no                  ; 5B35 2449
        LDA    target_dx                ; 5B37 b60e48
        CMPA   #$24                     ; 5B3A 8124  $24 pixels or more away
        BCC    duck_no                  ; 5B3C 2442
        LDA    <$1B,Y                   ; 5B3E a6a81b  state of the target
        ANDA   #$3F                     ; 5B41 843f
        CMPA   #$07                     ; 5B43 8107  7 = attack
        BNE    duck_no                  ; 5B45 2639
        LDA    <$1E,Y                   ; 5B47 a6a81e  attack number
        ANDA   #$7F                     ; 5B4A 847f
        CMPA   #$01                     ; 5B4C 8101  1 = strike with pose $1E
        BEQ    b1_loc_5B54              ; 5B4E 2704
        CMPA   #$02                     ; 5B50 8102  2 = jump kick; all others: do not duck
        BNE    duck_no                  ; 5B52 262c
b1_loc_5B54
        LDB    <<1,X                    ; 5B54 e601
        TST    <$17,X                   ; 5B56 6d8817  b7 = last boss, he should get a level of his own
        BPL    b1_loc_5B5C              ; 5B59 2a01
        CLRB                            ; 5B5B 5f  B = 0 becomes -2 below: level read from b1:5B83, the $FE of an ANDCC (bug). Difficulty 0 and 1: never ducks, 2 and 3: nearly always
b1_loc_5B5C
        CMPB   #$22                     ; 5B5C c122  type - 2 = index
        BCS    b1_loc_5B62              ; 5B5E 2502
        SUBB   #$17                     ; 5B60 c017
b1_loc_5B62
        SUBB   #$02                     ; 5B62 c002
        LDA    #$07                     ; 5B64 8607  highest level
        STA    <tmp0                    ; 5B66 9700
        LDY    #state4_level_tbl        ; 5B68 108e5b85
        LDA    B,Y                      ; 5B6C a6a5  level by enemy type
        STA    <tmp1                    ; 5B6E 9701  level for chance_roll
        JSR    far_chance_roll          ; 5B70 bdfc0a  A = $FF with a chance of (level + 1 + difficulty) / 8
        TSTA                            ; 5B73 4d  0 = duck: a higher level or difficulty makes it rarer, the other way round than at the other places
        BNE    duck_no                  ; 5B74 260a
        LDB    #$04                     ; 5B76 c604  state 4 = get up, crouched in pose $10
        STB    <$1B,X                   ; 5B78 e7881b
        LEAS   <<4,S                    ; 5B7B 3264
        ORCC   #$01                     ; 5B7D 1a01  state changed
        RTS                             ; 5B7F 39
duck_no LEAS   <<4,S                    ; 5B80 3264  no change
        ANDCC  #$FE                     ; 5B82 1cfe
        RTS                             ; 5B84 39

* Level by enemy type 2-$C. Chance to duck = (7 - level - difficulty) / 8
state4_level_tbl
        FCB    $02,$02,$02,$02,$02,$02,$05,$02,$04,$05,$02 ; 5B85

* In: X enemy. Out: Z set = the target looks towards this enemy (his facing compared with target_side). All registers kept.
target_faces_enemy
        PSHS   U,Y,X,B,A                ; 5B90 3476
        LDU    target_obj               ; 5B92 fe0e4b
        LDA    target_side              ; 5B95 b60e4a  b0 = target is on the left of the enemy
        ANDA   #$01                     ; 5B98 8401
        LDY    #facing_to_enemy_tbl     ; 5B9A 108e5ba4
        LDB    <<3,U                    ; 5B9E e643  facing of the target
        CMPB   A,Y                      ; 5BA0 e1a6  on the left he must look right (0), on the right left ($80)
        PULS   A,B,X,Y,U,PC             ; 5BA2 35f6

* Facing that looks at the enemy, by side: target on the right, on the left
facing_to_enemy_tbl
        FCB    $80,$00                  ; 5BA4  $80 = looks left

* Unreached code, decodes as LDA target_side / ANDA #1 / LDY #$5BB4 / LDB A,Y / CMPB $0D,X / RTS and its table 40 C0
        FCB    $B6,$0E,$4A,$84,$01,$10,$8E,$5B,$B4,$E6,$A6,$E1,$0D,$39 ; 5BA6
        FCB    $40,$C0                  ; 5BB4

* In: X enemy. Out: Z set = the enemy of rank 0 with the same target is on the same side of it as X. All registers kept.
rank0_same_side
        PSHS   Y,X,B,A                  ; 5BB6 3436
        CLRA                            ; 5BB8 4f  rank 0
rank_n_same_side
        LDY    #p1_near_enemies         ; 5BB9 108e03f6  common part, A = rank
        LDB    <$14,X                   ; 5BBD e68814  list of nearest enemies of player 1
        BITB   #$40                     ; 5BC0 c540  b6 of +$14 = target is player 2
        BEQ    b1_loc_5BC8              ; 5BC2 2704
        LDY    #p2_near_enemies         ; 5BC4 108e0454
b1_loc_5BC8
        LDB    A,Y                      ; 5BC8 e6a6  number of the enemy with that rank
        STB    <tmp15                   ; 5BCA d70f
        JSR    enemy_record_ptr         ; 5BCC bd5941  ptr_0e = its record
        LDY    <ptr_0e                  ; 5BCF 109e0e
        LDA    <$14,X                   ; 5BD2 a68814  side bits: +$13 for player 1, +$14 for player 2
        BITA   #$40                     ; 5BD5 8540
        BNE    b1_loc_5BE1              ; 5BD7 2608
        LDA    <$13,X                   ; 5BD9 a68813  player 1: b0 of both +$13
        EORA   <$13,Y                   ; 5BDC a8a813
        BRA    b1_loc_5BE7              ; 5BDF 2006
b1_loc_5BE1
        LDA    <$14,X                   ; 5BE1 a68814  player 2: b0 of both +$14
        EORA   <$14,Y                   ; 5BE4 a8a814
b1_loc_5BE7
        ANDA   #$01                     ; 5BE7 8401  0 = same side
        PULS   A,B,X,Y,PC               ; 5BE9 35b6

* Unreached code: RTS / ANDCC #$FE / PULS A,B,X,Y,PC / RTS
        FCB    $39,$1C,$FE,$35,$B6,$39  ; 5BEB

* Same test for the enemy of rank 1. Not reached: its only caller b1:5A0C is cut off by the bug at b1:59F0.
rank1_same_side
        PSHS   Y,X,B,A                  ; 5BF1 3436
        LDA    #$01                     ; 5BF3 8601
        BRA    rank_n_same_side         ; 5BF5 20c2

* Same test for the enemy of rank 2.
rank2_same_side
        PSHS   Y,X,B,A                  ; 5BF7 3436
        LDA    #$02                     ; 5BF9 8602
        BRA    rank_n_same_side         ; 5BFB 20bc

* In: X enemy. Copy its distances and side bits for the player it is after to target_*, and his address to target_obj.
enemy_load_target
        LDD    #$03A2                   ; 5BFD cc03a2  first assume player 1
        STD    target_obj               ; 5C00 fd0e4b
        LDA    <$3A,X                   ; 5C03 a6883a  |dx| to player 1
        STA    target_dx                ; 5C06 b70e48
        LDA    <$3B,X                   ; 5C09 a6883b  |dy|
        STA    target_dy                ; 5C0C b70e49
        LDA    <$13,X                   ; 5C0F a68813  side bits b1-b0; the other bits of +$13 come along
        STA    target_side              ; 5C12 b70e4a
        LDA    <$14,X                   ; 5C15 a68814
        BITA   #$40                     ; 5C18 8540  b6 = after player 2
        BEQ    b1_loc_5C31              ; 5C1A 2715
        STA    target_side              ; 5C1C b70e4a  player 2: side bits from +$14
        LDD    #$0400                   ; 5C1F cc0400
        STD    target_obj               ; 5C22 fd0e4b
        LDA    <$3C,X                   ; 5C25 a6883c  |dx| to player 2
        STA    target_dx                ; 5C28 b70e48
        LDA    <$3D,X                   ; 5C2B a6883d  |dy|
        STA    target_dy                ; 5C2E b70e49
b1_loc_5C31
        RTS                             ; 5C31 39

* X lets go of the item in its hand. Out: Y = item, free, in state 2 (falling); the caller often changes the state. Item +$1E = type of the thrower.
drop_held_item
        PSHS   X,B,A                    ; 5C32 3416
        LDY    <$41,X                   ; 5C34 10ae8841  item record
        LDD    #$0000                   ; 5C38 cc0000
        STD    <$41,X                   ; 5C3B ed8841  clears the item pointer, below also the item code +$21
        STD    <$1F,Y                   ; 5C3E eda81f  item: no holder
        STA    <$16,Y                   ; 5C41 a7a816  item: not carried
        STA    <$21,X                   ; 5C44 a78821  empty hand
        LDA    #$02                     ; 5C47 8602  item state 2
        STA    <$1B,Y                   ; 5C49 a7a81b
        LDA    <<3,X                    ; 5C4C a603  item looks where the holder looks
        STA    <<3,Y                    ; 5C4E a723
        LDA    <<1,X                    ; 5C50 a601  who has dropped it: score and hits depend on it
        STA    <$1E,Y                   ; 5C52 a7a81e
        CMPA   #$02                     ; 5C55 8102  types 0 and 1 = players
        BCS    b1_loc_5C86              ; 5C57 252d  dropped by a player: no limit
        LDA    <$17,Y                   ; 5C59 a6a817  item kind without flags
        ANDA   #$1F                     ; 5C5C 841f
        CMPA   #$05                     ; 5C5E 8105
        BEQ    b1_loc_5C77              ; 5C60 2715
        CMPA   #$06                     ; 5C62 8106  kinds 5 (dynamite) and 6 (knife) are thrown by enemies who get a new one each time
        BNE    b1_loc_5C86              ; 5C64 2620
        INC    item6_free_n             ; 5C66 7c0e37  only one free knife (kind 6) and one free dynamite (kind 5) at a time
        LDA    item6_free_n             ; 5C69 b60e37
        CMPA   #$02                     ; 5C6C 8102  first free one: may stay
        BCS    b1_loc_5C86              ; 5C6E 2516
        DEC    item6_free_n             ; 5C70 7a0e37  second one: counter back
        CLR    ,Y                       ; 5C73 6fa4  and the record is freed
        BRA    b1_loc_5C86              ; 5C75 200f
b1_loc_5C77
        INC    item5_free_n             ; 5C77 7c0e38  the same for dynamite
        LDA    item5_free_n             ; 5C7A b60e38
        CMPA   #$02                     ; 5C7D 8102
        BCS    b1_loc_5C86              ; 5C7F 2505
        DEC    item5_free_n             ; 5C81 7a0e38  second one: gone
        CLR    ,Y                       ; 5C84 6fa4
b1_loc_5C86
        PULS   A,B,X,PC                 ; 5C86 3596

* Conveyor belts of mission 1 (from view_x $750 on, scroll_mode 3): floor kind 9 carries X by 1 pixel per call, players and enemies.
* Called for each object in each of its updates, after floor_probe. Also starts and stops the noise of the belt.
floor_conveyor
        LDA    <mission                 ; 5C88 9636
        CMPA   #$01                     ; 5C8A 8101  only mission 1
        BNE    b1_loc_5CED              ; 5C8C 265f
        LDA    scroll_mode              ; 5C8E b60a56
        CMPA   #$03                     ; 5C91 8103  area with free scrolling
        BNE    b1_loc_5CED              ; 5C93 2658
        LDA    col_floor2               ; 5C95 b60b4c  not on a floor of the kinds 8-$0C: noise off
        ANDA   #$F0                     ; 5C98 84f0
        BEQ    belt_noise_off           ; 5C9A 2734  no
        LDA    col_surface              ; 5C9C b60b4a
        CMPA   #$09                     ; 5C9F 8109  9 = belt (map box b4:587B, x $830-$887)
        BNE    belt_noise_off           ; 5CA1 262d
        LDD    <<6,X                    ; 5CA3 ec06
        CMPD   #$0125                   ; 5CA5 10830125  y not above $125
        BCS    b1_loc_5CB0              ; 5CA9 2505
        LDD    #$0125                   ; 5CAB cc0125
        STD    <<6,X                    ; 5CAE ed06
b1_loc_5CB0
        LDD    <<4,X                    ; 5CB0 ec04  carried to the right
        ADDD   #$0001                   ; 5CB2 c30001
        STD    <<4,X                    ; 5CB5 ed04
        LDA    lift_door_ctl            ; 5CB7 b60e16  no noise while the lift door moves
        BITA   #$20                     ; 5CBA 8520
        BNE    b1_loc_5CED              ; 5CBC 262f
        LDA    gate_flags               ; 5CBE b60aec
        ANDA   #$04                     ; 5CC1 8404  lift event over
        BNE    b1_loc_5CED              ; 5CC3 2628
        LDA    stage_flags              ; 5CC5 b609f2  last enemy gone
        BMI    b1_loc_5CED              ; 5CC8 2b23
        LDA    #$0F                     ; 5CCA 860f  sound $0F: on the moving floor
        JSR    b1_sound_play            ; 5CCC bd6477
        RTS                             ; 5CCF 39
belt_noise_off
        LDA    lift_door_ctl            ; 5CD0 b60e16  not on the belt: noise off, under the same conditions
        BITA   #$20                     ; 5CD3 8520
        BNE    b1_loc_5CED              ; 5CD5 2616
        LDA    gate_flags               ; 5CD7 b60aec
        ANDA   #$04                     ; 5CDA 8404
        BNE    b1_loc_5CED              ; 5CDC 260f
        LDA    stage_flags              ; 5CDE b609f2  last enemy gone
        BMI    b1_loc_5CED              ; 5CE1 2b0a
        LDA    sign_active              ; 5CE3 b60e3f  the go sign sounds now: leave it alone
        BNE    b1_loc_5CED              ; 5CE6 2605
        LDA    #$FE                     ; 5CE8 86fe  $FE = stop the effect channel. Sent on every update of every object off the belt: other effects and the belt noise of another object are cut off (bug)
        STA    IO_SOUNDLATCH            ; 5CEA b7380e
b1_loc_5CED
        RTS                             ; 5CED 39

* Floor kind 4 (holes: end of the belts in mission 1, broken bridge at $BCC and $E1C in mission 2). In: X, collision result of floor_probe.
* Out: carry set = X falls, state $0B.
floor_pit_4
        LDA    col_surface              ; 5CEE b60b4a
        CMPA   #$04                     ; 5CF1 8104  not a hole
        LBNE   floor_effect_no          ; 5CF3 1026007a
        LDA    <$4B,X                   ; 5CF7 a6884b  enemy: number of the entrance, 4 and 6 leap in over the hole. A player has the last score digits here, never 4 or 6
        CMPA   #$04                     ; 5CFA 8104  +$4B = 4 or 6: ignored
        BEQ    floor_effect_no          ; 5CFC 2773
        CMPA   #$06                     ; 5CFE 8106  entrance 6
        BEQ    floor_effect_no          ; 5D00 276f
floor_pit_common
        CLR    col_surface              ; 5D02 7f0b4a  used up; common part, also for floor kind 6
        JSR    floor_effect_blocked     ; 5D05 bd5d74
        BCS    floor_effect_no          ; 5D08 2567  lies with solid floor below the first point: no fall
        LDA    <mission                 ; 5D0A 9636
        CMPA   #$02                     ; 5D0C 8102  mission 2: an enemy who walks (state 0) steps back from the hole instead
        BNE    b1_loc_5D2D              ; 5D0E 261d
        LDA    <<1,X                    ; 5D10 a601
        CMPA   #$02                     ; 5D12 8102  players do fall
        BCS    b1_loc_5D2D              ; 5D14 2517
        LDA    <$1B,X                   ; 5D16 a6881b
        ANDA   #$3F                     ; 5D19 843f
        CMPA   #$00                     ; 5D1B 8100  state 0
        BNE    b1_loc_5D2D              ; 5D1D 260e
        LDA    #$00                     ; 5D1F 8600  AI mode 0, turned to direction $00 = away from the viewer, position before the step
        STA    <$38,X                   ; 5D21 a78838
        LDA    #$00                     ; 5D24 8600
        STA    <<$0D,X                  ; 5D26 a70d
        JSR    obj_move_undo            ; 5D28 bd531e  position before the move
        BRA    floor_effect_no          ; 5D2B 2044
b1_loc_5D2D
        LDA    <$1B,X                   ; 5D2D a6881b  state of X
        ANDA   #$3F                     ; 5D30 843f
        CMPA   #$0B                     ; 5D32 810b  already falling
        BEQ    b1_loc_5D6E              ; 5D34 2738  already falling
        CMPA   #$09                     ; 5D36 8109  states of a hold: 9, $0A, 6, 8, $0C
        BEQ    pit_fall_pair            ; 5D38 2710  stands behind the target and holds him
        CMPA   #$0A                     ; 5D3A 810a
        BEQ    pit_fall_pair            ; 5D3C 270c  held from behind
        CMPA   #$06                     ; 5D3E 8106
        BEQ    pit_fall_pair            ; 5D40 2708  holds from the front
        CMPA   #$08                     ; 5D42 8108
        BEQ    pit_fall_pair            ; 5D44 2704  attacks out of a hold
        CMPA   #$0C                     ; 5D46 810c
        BNE    pit_fall                 ; 5D48 261c  not in a hold: only X falls
pit_fall_pair
        LDY    <$2D,X                   ; 5D4A 10ae882d  not reached: nobody came to a hole during a hold. The partner +$2D falls too
        LDA    <$16,X                   ; 5D4E a68816  b2-b1 of +$16 = drawn as a pair: off in both
        ANDA   #$F9                     ; 5D51 84f9
        STA    <$16,X                   ; 5D53 a78816
        LDA    <$16,Y                   ; 5D56 a6a816  the same for the partner
        ANDA   #$F9                     ; 5D59 84f9
        STA    <$16,Y                   ; 5D5B a7a816
        LDA    #$0B                     ; 5D5E 860b  partner: state $0B
        STA    <$1B,Y                   ; 5D60 a7a81b
        JSR    fall_adjust_x            ; 5D63 bd5d8a  meant for the partner, but X is still the first object, which is shifted twice (bug)
pit_fall
        LDA    #$0B                     ; 5D66 860b  state $0B = falls out of the picture
        STA    <$1B,X                   ; 5D68 a7881b
        JSR    fall_adjust_x            ; 5D6B bd5d8a  put it over the hole
b1_loc_5D6E
        ORCC   #$01                     ; 5D6E 1a01  carry set = falls
        RTS                             ; 5D70 39
floor_effect_no
        ANDCC  #$FE                     ; 5D71 1cfe  carry clear = nothing happened
        RTS                             ; 5D73 39

* Carry set = no fall: X lies or flies after a knock-down (state 1) and the first probe point has solid floor (b7 of $0B4D).
floor_effect_blocked
        LDA    <$1B,X                   ; 5D74 a6881b
        ANDA   #$3F                     ; 5D77 843f
        CMPA   #$01                     ; 5D79 8101  1 = knocked down
        BNE    b1_loc_5D84              ; 5D7B 2607
        LDA    col_floor                ; 5D7D b60b4d
        BITA   #$80                     ; 5D80 8580  first probe point on solid floor
        BNE    b1_loc_5D87              ; 5D82 2603
b1_loc_5D84
        ANDCC  #$FE                     ; 5D84 1cfe
        RTS                             ; 5D86 39
b1_loc_5D87
        ORCC   #$01                     ; 5D87 1a01  the body reaches over the edge: no fall
        RTS                             ; 5D89 39

* A body lying across has its probe points beside its x. Before the fall x is moved to the first probe point (probe_records $914A-$9162), which is over the hole.
* Only right for facing left (pose b7 set). Facing right the STD is skipped and x grows by the word tmp0:tmp1 = pose * 256 + tmp1: the body jumps
* $0A00 pixels or more to the right, out of the picture (bug).
fall_adjust_x
        LDY    #fall_poses              ; 5D8A 108e5dbd
        CLRB                            ; 5D8E 5f
        LDA    <<2,X                    ; 5D8F a602  pose without the facing
        ANDA   #$7F                     ; 5D91 847f
        STA    <tmp0                    ; 5D93 9700
b1_loc_5D95
        LDA    B,Y                      ; 5D95 a6a5  search the pose in the list
        CMPA   #$FF                     ; 5D97 81ff
        BEQ    b1_loc_5DBC              ; 5D99 2721  not a lying pose: x is right already
        CMPA   <tmp0                    ; 5D9B 9100
        BEQ    b1_loc_5DA2              ; 5D9D 2703
        INCB                            ; 5D9F 5c
        BRA    b1_loc_5D95              ; 5DA0 20f3
b1_loc_5DA2
        LDY    #fall_shift_tbl          ; 5DA2 108e5dc4  offset of the first probe point for facing right
        LSLB                            ; 5DA6 58
        LDD    B,Y                      ; 5DA7 eca5

* FIX hole_jump: D is stored in both cases, for a body that faces right as well.
        STD    <tmp0                    ; 5DA9 dd00
        TST    <<2,X                    ; 5DAB 6d02  pose b7 = faces left
        BPL    b1_loc_5DB6              ; 5DAD 2a07
        LDD    #$0000                   ; 5DAF cc0000  facing left: mirrored
        SUBD   <tmp0                    ; 5DB2 9300
        STD    <tmp0                    ; 5DB4 dd00
b1_loc_5DB6
        LDD    <tmp0                    ; 5DB6 dc00  tmp0 = offset for the side he faces
        ADDD   <<4,X                    ; 5DB8 e304
        STD    <<4,X                    ; 5DBA ed04
b1_loc_5DBC
        RTS                             ; 5DBC 39

* Poses of a knocked down body, end with $FF
fall_poses
        FCB    $0A,$0B,$0C,$0D,$35,$0E,$FF ; 5DBD

* Sideways offset of the first probe point in these poses: -28 for $0A and $0B, 16 for the others
fall_shift_tbl
        FDB    $FFE4,$FFE4,$0010,$0010,$0010,$0010 ; 5DC4

* Floor kind 6: the drop along the front edge in mission 3 ($1700-$1BC0). Same as floor_pit_4, without the entrance test. Carry set = falls.
floor_pit_6
        LDA    col_surface              ; 5DD0 b60b4a
        CMPA   #$06                     ; 5DD3 8106  no drop here
        BNE    floor_effect_no          ; 5DD5 269a
        JMP    floor_pit_common         ; 5DD7 7e5d02

* Floor kind 5: the water of mission 2 (x $C00-$D80 below the bridge). State $18: sinks. Carry set = done.
floor_hazard_5
        LDA    col_surface              ; 5DDA b60b4a
        CMPA   #$05                     ; 5DDD 8105  no water here
        BNE    floor_effect_no          ; 5DDF 2690
        CLR    col_surface              ; 5DE1 7f0b4a  in the water; used up
        JSR    floor_effect_blocked     ; 5DE4 bd5d74
        BCS    floor_effect_no          ; 5DE7 2588  body with solid floor below the first point
        LDA    <$1B,X                   ; 5DE9 a6881b  state of X
        ANDA   #$3F                     ; 5DEC 843f
        CMPA   #$18                     ; 5DEE 8118  sinks already
        LBEQ   floor_effect_no          ; 5DF0 1027ff7d
        LDA    #$18                     ; 5DF4 8618  state $18 = removed by the terrain
        STA    <$1B,X                   ; 5DF6 a7881b
        ORCC   #$01                     ; 5DF9 1a01  carry set = sinks
        RTS                             ; 5DFB 39

* In: X enemy on its way to the item at +$41. Forget it if somebody has taken it or it lies on another level.
target_item_check
        LDY    <$41,X                   ; 5DFC 10ae8841  item record
        LDA    <$16,Y                   ; 5E00 a6a816
        BMI    b1_loc_5E0C              ; 5E03 2b07  b7 = carried by somebody
        LDD    <<8,Y                    ; 5E05 ec28  height of the item
        CMPD   <<8,X                    ; 5E07 10a308
        BEQ    b1_loc_5E18              ; 5E0A 270c  still there
b1_loc_5E0C
        LDD    #$0000                   ; 5E0C cc0000  no item
        STD    <$41,X                   ; 5E0F ed8841
        STA    <$21,X                   ; 5E12 a78821  empty hand
        STA    <$38,X                   ; 5E15 a78838  AI mode 0
b1_loc_5E18
        RTS                             ; 5E18 39

* Find out what X stands on. Collision query from the position of X to 2 pixels below it; result in col_surface, $0B4C and $0B4D for the floor effects.
floor_probe
        LDY    #col_old_x               ; 5E19 108e0b31
        LDD    <<4,X                    ; 5E1D ec04  old position = position
        STD    ,Y                       ; 5E1F eda4
        STD    <<6,Y                    ; 5E21 ed26  new x
        LDD    <<6,X                    ; 5E23 ec06  y, not changed
        STD    <<2,Y                    ; 5E25 ed22
        STD    <<8,Y                    ; 5E27 ed28
        LDD    <<8,X                    ; 5E29 ec08  old z
        STD    <<4,Y                    ; 5E2B ed24
        SUBD   #$0002                   ; 5E2D 830002  new z = z - 2
        STD    <<$0A,Y                  ; 5E30 ed2a
        LDA    <<3,X                    ; 5E32 a603  facing: mirrors the probe points
        STA    <<$0C,Y                  ; 5E34 a72c
        JSR    far_load_hitbox          ; 5E36 bdfe20  probe points of the pose
        JSR    far_col_map_check        ; 5E39 bdfb00  map collision
        LDA    col_surface              ; 5E3C b60b4a  on the moving floor y is limited to $125
        CMPA   #$09                     ; 5E3F 8109
        BNE    b1_loc_5E54              ; 5E41 2611  not on a belt
        LDD    col_out_y                ; 5E43 fc0b50  corrected y; not used after this query
        CMPD   #$0125                   ; 5E46 10830125
        LBCS   b1_loc_5E54              ; 5E4A 10250006
        LDD    #$0125                   ; 5E4E cc0125  front edge of the belt
        STD    col_out_y                ; 5E51 fd0b50
b1_loc_5E54
        RTS                             ; 5E54 39

* Steer a player in the exit walk of a mission. In: X player, Y points into exit_target_tbl: axis (0 = x, else y), then the target coordinate (word). Sets +$0D and +3.
autowalk_direction
        LDA    ,Y                       ; 5E55 a6a4
        BNE    b1_loc_5E70              ; 5E57 2617  along y
        CLR    <<3,X                    ; 5E59 6f03  target to the right: facing 0, direction $40
        LDA    #$40                     ; 5E5B 8640
        STA    <<$0D,X                  ; 5E5D a70d
        LDD    <<1,Y                    ; 5E5F ec21  target x
        CMPD   <<4,X                    ; 5E61 10a304
        BCC    b1_loc_5E81              ; 5E64 241b
        LDA    #$C0                     ; 5E66 86c0  target to the left
        STA    <<$0D,X                  ; 5E68 a70d
        LDA    #$80                     ; 5E6A 8680  and facing left
        STA    <<3,X                    ; 5E6C a703
        BRA    b1_loc_5E90              ; 5E6E 2020
b1_loc_5E70
        CLR    <<3,X                    ; 5E70 6f03  facing right for walks in depth
        LDA    #$80                     ; 5E72 8680  direction $80 = -y, towards the viewer
        STA    <<$0D,X                  ; 5E74 a70d
        LDD    <<1,Y                    ; 5E76 ec21  target y
        CMPD   <<6,X                    ; 5E78 10a306
        BCS    b1_loc_5E81              ; 5E7B 2504  target nearer to the viewer: done
        LDA    #$00                     ; 5E7D 8600  direction 0 = +y, away from the viewer
        STA    <<$0D,X                  ; 5E7F a70d
b1_loc_5E81
        LDA    <mission                 ; 5E81 9636  last mission only
        CMPA   #$03                     ; 5E83 8103
        BNE    b1_loc_5E90              ; 5E85 2609
        TST    <area_no                 ; 5E87 0d38  before the last area
        BNE    b1_loc_5E90              ; 5E89 2605
        LDA    #$90                     ; 5E8B 8690  not reached: mission 3 ends in its last area, area_no is 1 then. Direction $90, and always for player 1, also when X is player 2
        STA    player1+$0D              ; 5E8D b703af
b1_loc_5E90
        RTS                             ; 5E90 39

* In: X enemy, enemy_index. Carry set = update this enemy in this pass. Each enemy runs in every second pass: even numbers in odd passes and the reverse.
enemy_frame_check
        LDA    <frame_count             ; 5E91 9651
        EORA   enemy_index              ; 5E93 b809f0  b0 differs: its turn
        ANDA   #$01                     ; 5E96 8401
        BEQ    frame_check_no           ; 5E98 2741
        LDA    ,X                       ; 5E9A a684  only enemies active and in play
        ANDA   #$C0                     ; 5E9C 84c0
        CMPA   #$C0                     ; 5E9E 81c0
        BNE    b1_loc_5EC5              ; 5EA0 2623  waiting for its entrance, or removed
        LDA    player1                  ; 5EA2 b603a2  a player in play: go on
        ORA    player2                  ; 5EA5 ba0400
        ANDA   #$C0                     ; 5EA8 84c0  b7 and b6 of either player
        BNE    frame_check_yes          ; 5EAA 2616
        TST    clock_flags              ; 5EAC 7d0e63  nobody in play after time over: idle enemies (state 0) and the boss entrance ($19, $1A) stand still, the rest is played to its end
        BPL    frame_check_yes          ; 5EAF 2a11
        LDA    <$1B,X                   ; 5EB1 a6881b  state
        ANDA   #$3F                     ; 5EB4 843f
        CMPA   #$00                     ; 5EB6 8100
        BEQ    b1_loc_5EC5              ; 5EB8 270b
        CMPA   #$19                     ; 5EBA 8119  not reached: time over with nobody in play while an enemy is in another state
        BCS    frame_check_yes          ; 5EBC 2504
        CMPA   #$1B                     ; 5EBE 811b  $1B and up go on
        BCS    b1_loc_5EC5              ; 5EC0 2503
frame_check_yes
        ORCC   #$01                     ; 5EC2 1a01  carry set = run
        RTS                             ; 5EC4 39
b1_loc_5EC5
        TST    ,X                       ; 5EC5 6d84  not active at all
        BPL    frame_check_no           ; 5EC7 2a12
        LDA    <mission                 ; 5EC9 9636  exception: mission 3 with area_no, b6 is set again and the enemy runs
        CMPA   #$03                     ; 5ECB 8103  last mission
        BNE    frame_check_no           ; 5ECD 260c
        TST    <area_no                 ; 5ECF 0d38  last area
        BEQ    frame_check_no           ; 5ED1 2708
        LDA    ,X                       ; 5ED3 a684  not in play yet: here it counts as in play at once
        ORA    #$C0                     ; 5ED5 8ac0
        STA    ,X                       ; 5ED7 a784
        BRA    frame_check_yes          ; 5ED9 20e7
frame_check_no
        ANDCC  #$FE                     ; 5EDB 1cfe  carry clear = not in this pass
        RTS                             ; 5EDD 39

* State 1, in the air: what the flying body does after a step. In: X object, collision result of obj_move_collide.
* Wall: x speed reversed. Floor: state 5 (lies), but on stairs and tops of crates (kinds $0A-$0C) or with only the later probe points on solid floor it bounces.
knockback_bounce
        PSHS   U,Y,X,DP,B,A             ; 5EDE 347e
        JSR    obj_move_commit          ; 5EE0 bd530a  take the corrected position
        LDA    col_blocked              ; 5EE3 b60b4b  sides blocked in this step
        ANDA   #$0F                     ; 5EE6 840f
        BEQ    bounce_floor_test        ; 5EE8 272b  none
        TST    <<$0F,X                  ; 5EEA 6d0f  moving to the left
        BPL    b1_loc_5EFD              ; 5EEC 2a0f
        BITA   #$01                     ; 5EEE 8501
        BNE    bounce_floor_test        ; 5EF0 2623  b0 = something on the right, it flies to the left: no matter
        BITA   #$04                     ; 5EF2 8504
        BNE    b1_loc_5F0C              ; 5EF4 2616  b2 = wall on the left
        LDD    #$FFFF                   ; 5EF6 ccffff  blocked in depth only: x speed almost 0, but still negative
        STD    <<$0F,X                  ; 5EF9 ed0f
        BRA    bounce_floor_test        ; 5EFB 2018
b1_loc_5EFD
        BITA   #$04                     ; 5EFD 8504  flies to the right; b2 = something on the left: no matter
        BNE    bounce_floor_test        ; 5EFF 2614
        BITA   #$01                     ; 5F01 8501
        BNE    b1_loc_5F0C              ; 5F03 2607  b0 = wall on the right
        LDD    #$0000                   ; 5F05 cc0000  blocked in depth only: stop in x
        STD    <<$0F,X                  ; 5F08 ed0f
        BRA    bounce_floor_test        ; 5F0A 2009
b1_loc_5F0C
        LDD    #$0000                   ; 5F0C cc0000  blocked in the direction of flight: reverse
        SUBD   <<$0F,X                  ; 5F0F a30f
        STD    <<$0F,X                  ; 5F11 ed0f
        BRA    bounce_floor_test        ; 5F13 2000
bounce_floor_test
        LDA    col_floor                ; 5F15 b60b4d  solid floor below the probe points
        ANDA   #$F0                     ; 5F18 84f0
        BEQ    b1_loc_5F22              ; 5F1A 2706
        BITA   #$80                     ; 5F1C 8580  b7 = first point: body lies down
        BNE    bounce_lie_down          ; 5F1E 2655
        BRA    bounce_up                ; 5F20 2012  only another point: edge, bounce off it
b1_loc_5F22
        LDA    col_floor2               ; 5F22 b60b4c  or a special floor
        ANDA   #$F0                     ; 5F25 84f0
        BEQ    b1_loc_5F7A              ; 5F27 2751  nothing below: flies on
        LDA    col_surface              ; 5F29 b60b4a
        CMPA   #$0A                     ; 5F2C 810a  cell types $0A-$0C (stacked boxes, top of a crate) bounce
        BCS    bounce_lie_down          ; 5F2E 2545  kinds 8 and 9 (conveyor belt): lies down
        CMPA   #$0D                     ; 5F30 810d  $0D and up do not come with these bits
        BCC    bounce_lie_down          ; 5F32 2441
bounce_up
        LDD    <cam_x                   ; 5F34 dc3c  bounce only for x between cam_x+$32 and cam_x+$BF
        ADDD   #$0031                   ; 5F36 c30031
        CMPD   <<4,X                    ; 5F39 10a304
        BCC    bounce_lie_down          ; 5F3C 2437  at the left border: no bounce
        ADDD   #$008E                   ; 5F3E c3008e
        CMPD   <<4,X                    ; 5F41 10a304
        BCS    bounce_lie_down          ; 5F44 252f  at the right border: no bounce
        LDA    <$15,X                   ; 5F46 a68815  +$15 b6 = in the air, movement mode 2 = ballistic
        ORA    #$40                     ; 5F49 8a40
        STA    <$15,X                   ; 5F4B a78815
        LDA    ,X                       ; 5F4E a684
        ANDA   #$F0                     ; 5F50 84f0
        ORA    #$02                     ; 5F52 8a02  ballistic, stays in state 1
        STA    ,X                       ; 5F54 a784
        LDY    #bounce_z_speed          ; 5F56 108e5f7c
        LDA    <$22,X                   ; 5F5A a68822  z speed by hit code +$22
        LSLA                            ; 5F5D 48  2 bytes per kind of fall
        LDD    A,Y                      ; 5F5E eca6
        STD    <$11,X                   ; 5F60 ed8811  start speed upwards
        LDD    <<$0F,X                  ; 5F63 ec0f  old x speed, for its sign
        STD    <tmp0                    ; 5F65 dd00
        LDD    #$0200                   ; 5F67 cc0200  x speed 2, sign as before
        STD    <<$0F,X                  ; 5F6A ed0f
        TST    <tmp0                    ; 5F6C 0d00
        BPL    b1_loc_5F7A              ; 5F6E 2a0a  flew to the right
        JSR    far_speed_x_negate       ; 5F70 bdfb6c  flew to the left: -2
        BRA    b1_loc_5F7A              ; 5F73 2005
bounce_lie_down
        LDA    #$05                     ; 5F75 8605  state 5 = lying on the floor
        STA    <$1B,X                   ; 5F77 a7881b
b1_loc_5F7A
        PULS   A,B,DP,X,Y,U,PC          ; 5F7A 35fe

* Speed upwards for the bounce by kind of fall +$22 (0-9), 1/256 pixel per step: 4, but 2 for kind 1 (falls backward)
bounce_z_speed
        FDB    $0400,$0200,$0400,$0400,$0400 ; 5F7C
        FDB    $0400,$0400,$0400,$0400,$0400 ; 5F86

* At the end of getting up: types 4-7 with empty hands hit or grab a target close by. In: X enemy. Carry set = state 7 entered.
enemy_unarmed_attack
        PSHS   U,Y,X,B,A                ; 5F90 3476
        LEAS   <<-4,S                   ; 5F92 327c  S+2 = height of the target above the enemy
        LDA    <$21,X                   ; 5F94 a68821
        BNE    b1_loc_600D              ; 5F97 2674  something in the hand
        LDU    target_obj               ; 5F99 fe0e4b
        LDD    <<8,U                    ; 5F9C ec48
        SUBD   <<8,X                    ; 5F9E a308  target 0 to $F higher, |dy| below 5, |dx| below $24
        BMI    b1_loc_600D              ; 5FA0 2b6b  target lower: no
        TSTA                            ; 5FA2 4d
        BNE    b1_loc_600D              ; 5FA3 2668  far above: no
        STB    <<2,S                    ; 5FA5 e762
        LDA    <<1,X                    ; 5FA7 a601
        CMPA   #$04                     ; 5FA9 8104
        BCS    b1_loc_600D              ; 5FAB 2560  types 2 and 3
        CMPA   #$08                     ; 5FAD 8108
        BCC    b1_loc_600D              ; 5FAF 245c  types 8 and up
        LDA    target_dy                ; 5FB1 b60e49
        CMPA   #$05                     ; 5FB4 8105
        BCC    b1_loc_600D              ; 5FB6 2455  more than 4 rows apart
        LDA    target_dx                ; 5FB8 b60e48
        CMPA   #$24                     ; 5FBB 8124
        BCC    b1_loc_600D              ; 5FBD 244e  $24 pixels or more away
        LDA    <<2,S                    ; 5FBF a662
        CMPA   #$10                     ; 5FC1 8110
        BCC    b1_loc_600D              ; 5FC3 2448  16 pixels or more above
        LDY    #unarmed_attack_tbl      ; 5FC5 108e6013
        LDA    <<1,X                    ; 5FC9 a601
        SUBA   #$04                     ; 5FCB 8004  row = type - 4
        LSLA                            ; 5FCD 48
        LSLA                            ; 5FCE 48
        LSLA                            ; 5FCF 48  8 bytes per row
        PSHS   A                        ; 5FD0 3402
        JSR    far_random               ; 5FD2 bdfb76  random choice from the row of the type
        ANDA   #$07                     ; 5FD5 8407
        ORA    ,S                       ; 5FD7 aae4  row + random column
        LDB    A,Y                      ; 5FD9 e6a6
        PULS   A                        ; 5FDB 3502
        STB    <$1E,X                   ; 5FDD e7881e  attack number
        LDA    #$07                     ; 5FE0 8607  state 7 = attack
        STA    <$1B,X                   ; 5FE2 a7881b
        LDA    #$00                     ; 5FE5 8600
        STA    <$1D,X                   ; 5FE7 a7881d  +$1D = 0: no attack state counted yet
        CMPB   #$01                     ; 5FEA c101  attack 1 = hold: target goes to state $0C, both linked through +$2D
        BNE    b1_loc_6009              ; 5FEC 261b
        LDA    <$1B,U                   ; 5FEE a6c81b
        ANDA   #$3F                     ; 5FF1 843f  state $0C = held by somebody already
        CMPA   #$0C                     ; 5FF3 810c
        BNE    b1_loc_5FFE              ; 5FF5 2607
        LDA    #$00                     ; 5FF7 8600  rare: a second enemy grabs in the same moment
        STA    <$1E,X                   ; 5FF9 a7881e
        BRA    b1_loc_6009              ; 5FFC 200b
b1_loc_5FFE
        LDA    #$0C                     ; 5FFE 860c  target: held from the front, hidden, drawn with the enemy
        STA    <$1B,U                   ; 6000 a7c81b
        STU    <$2D,X                   ; 6003 ef882d  each one points to the other
        STX    <$2D,U                   ; 6006 afc82d
b1_loc_6009
        ORCC   #$01                     ; 6009 1a01  carry set = attack started
        BRA    b1_loc_600F              ; 600B 2002
b1_loc_600D
        ANDCC  #$FE                     ; 600D 1cfe  no attack
b1_loc_600F
        LEAS   <<4,S                    ; 600F 3264
        PULS   A,B,X,Y,U,PC             ; 6011 35f6

* Rows: types 4-7, 8 random choices each: 0 = punch, 1 = grab. Grab with 4, 5, 6 and 6 of 8
unarmed_attack_tbl
        FCB    $00,$00,$00,$00,$01,$01,$01,$01 ; 6013
        FCB    $00,$00,$00,$01,$01,$01,$01,$01 ; 601B
        FCB    $00,$00,$01,$01,$01,$01,$01,$01 ; 6023
        FCB    $00,$00,$01,$01,$01,$01,$01,$01 ; 602B

* Enemy X outside the picture (x below cam_x or above cam_x+$100): remove it when $40 pixels or more away, below that turn it back.
* Called before each step while the boss lives. In: X enemy or player in a fall (they are always inside).
enemy_offscreen
        PSHS   U                        ; 6033 3440
        LEAS   <<-$0F,S                 ; 6035 3271
        CLR    ,S                       ; 6037 6fe4  0 = left of the screen, 1 = right
        LDA    <<4,X                    ; 6039 a604  x just left of the map (negative): send back
        CMPA   #$FF                     ; 603B 81ff
        LBEQ   enemy_send_back          ; 603D 1027008e
        LDD    <cam_x                   ; 6041 dc3c  left edge of the picture
        CMPD   <<4,X                    ; 6043 10a304
        BCC    offscreen_distance       ; 6046 240c
        INC    ,S                       ; 6048 6ce4  not left of the picture: test the right side
        ADDD   #$0100                   ; 604A c30100
        CMPD   <<4,X                    ; 604D 10a304
        LBCC   offscreen_exit           ; 6050 102400a1  inside: nothing to do
offscreen_distance
        LDD    <cam_x                   ; 6054 dc3c
        TST    ,S                       ; 6056 6de4  S+0: 0 = left, 1 = right
        BEQ    b1_loc_605D              ; 6058 2703
        ADDD   #$0100                   ; 605A c30100  right edge
b1_loc_605D
        SUBD   <<4,X                    ; 605D a304
        BPL    offscreen_far_test       ; 605F 2a07  distance from the edge as a positive number
        STD    <<1,S                    ; 6061 ed61
        LDD    #$0000                   ; 6063 cc0000
        SUBD   <<1,S                    ; 6066 a361
offscreen_far_test
        CMPD   #$0040                   ; 6068 10830040
        BCS    enemy_send_back          ; 606C 2561  near: send back
enemy_remove_offscreen
        LDA    <mission                 ; 606E 9636  also entered from b1:61CE
        CMPA   #$03                     ; 6070 8103  mission 3 with area_no: nobody is removed
        BNE    b1_loc_6078              ; 6072 2604
        TST    <area_no                 ; 6074 0d38
        BNE    enemy_send_back          ; 6076 2657  last area of mission 3
b1_loc_6078
        CLR    ,X                       ; 6078 6f84  not active any more
        CLR    <$13,X                   ; 607A 6f8813
        CLR    <$15,X                   ; 607D 6f8815
        DEC    enemy_count              ; 6080 7a09ef  one enemy less
        LDA    <$45,X                   ; 6083 a68845  +$45 not 0 = came from outside the picture, counted apart
        BEQ    b1_loc_608B              ; 6086 2703
        DEC    enemy_flag45_n           ; 6088 7a0ab5
b1_loc_608B
        LDA    <$17,X                   ; 608B a68817  b7 of +$17: its removal sets b7 of $09F2
        BPL    b1_loc_6098              ; 608E 2a08
        LDA    stage_flags              ; 6090 b609f2  not reached: the boss does not get $40 pixels outside
        ORA    #$80                     ; 6093 8a80
        STA    stage_flags              ; 6095 b709f2
b1_loc_6098
        LDA    <$21,X                   ; 6098 a68821
        BEQ    offscreen_exit           ; 609B 2758  empty hands
        LDY    <$41,X                   ; 609D 10ae8841  the held item goes too, the counter of its kind is reduced
        LDD    #$0000                   ; 60A1 cc0000
        STA    ,Y                       ; 60A4 a7a4  item: record free, not carried, no holder
        STA    <$21,X                   ; 60A6 a78821
        STA    <$16,Y                   ; 60A9 a7a816
        STD    <$1F,Y                   ; 60AC eda81f
        STD    <$41,X                   ; 60AF ed8841  enemy: no item
        LDA    <$17,Y                   ; 60B2 a6a817  kind of the item; kinds 0-6 are counted
        CMPA   #$07                     ; 60B5 8107
        BCC    offscreen_exit           ; 60B7 243c
        LDU    #item_count_offsets      ; 60B9 ce49fd
        LDA    A,U                      ; 60BC a6c6  $FF = kind 1 or 2, not counted
        CMPA   #$FF                     ; 60BE 81ff
        BEQ    offscreen_exit           ; 60C0 2733
        LDU    #item_count_ptrs         ; 60C2 ce4a04  list of the counters
        LDU    A,U                      ; 60C5 eec6
        TST    ,U                       ; 60C7 6dc4
        BEQ    offscreen_exit           ; 60C9 272a  already 0
        DEC    ,U                       ; 60CB 6ac4  not reached: no enemy with a counted item got far enough outside. One item of this kind less
        BRA    offscreen_exit           ; 60CD 2026
enemy_send_back
        LDA    <$15,X                   ; 60CF a68815  in the air: cannot turn
        BITA   #$40                     ; 60D2 8540
        BNE    offscreen_exit           ; 60D4 261f
        LDA    ,X                       ; 60D6 a684
        ANDA   #$0F                     ; 60D8 840f  only in movement mode 1 (direction and speed)
        CMPA   #$01                     ; 60DA 8101
        BNE    offscreen_exit           ; 60DC 2617
        LDY    #return_direction_tbl    ; 60DE 108e60f9  direction by side: $40 from the left, $C0 from the right
        LDA    ,S                       ; 60E2 a6e4
        LDA    A,Y                      ; 60E4 a6a6
        STA    <<$0D,X                  ; 60E6 a70d
        LDA    #$00                     ; 60E8 8600
        STA    <$38,X                   ; 60EA a78838  AI mode 0
        LDA    <<$0E,X                  ; 60ED a60e
        BNE    offscreen_exit           ; 60EF 2604  standing: give it speed $0E
        LDA    #$0E                     ; 60F1 860e  not reached in play: an enemy that has just left the picture is walking
        STA    <<$0E,X                  ; 60F3 a70e
offscreen_exit
        LEAS   <<$0F,S                  ; 60F5 326f
        PULS   U,PC                     ; 60F7 35c0

* Direction back into the screen from the left, from the right
return_direction_tbl
        FCB    $40,$C0                  ; 60F9

* Random, by energy: X, held from behind by a player, breaks free. In: X = held enemy. Out: carry set = yes. For $A2EA (type 3 only).
energy_random_check
        PSHS   Y,X,B,A                  ; 60FB 3436
        LEAS   <<-1,S                   ; 60FD 327f
        JSR    far_random               ; 60FF bdfb76
        ANDA   #$0F                     ; 6102 840f  not reached: needs an enemy of type 3 who is held from behind (state $0A). Random column 0-15
        STA    ,S                       ; 6104 a7e4
        LDA    <$1F,X                   ; 6106 a6881f  row = energy / 16; energy never exceeds $4F
        ANDA   #$F0                     ; 6109 84f0
        ORA    ,S                       ; 610B aae4  index in the table
        LDY    #energy_chance_tbl       ; 610D 108e6119
        LDB    #$10                     ; 6111 c610
        CMPB   A,Y                      ; 6113 e1a6  carry when the entry is $20
        LEAS   <<1,S                    ; 6115 3261
        PULS   A,B,X,Y,PC               ; 6117 35b6

* Rows: energy $0x-$4x, 16 random columns, $20 = yes: 2, 6, 12, 15 and 0 of 16
energy_chance_tbl
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$20,$20 ; 6119
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$20,$20,$20,$20,$20,$20 ; 6129
        FCB    $00,$00,$00,$00,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20 ; 6139
        FCB    $00,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20 ; 6149
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 6159

* Attack (state 7, attack number as it was) when |dy| < 4 and |dx| is 4-$33 and the state of the target allows it. Carry set = started. In: X enemy.
* No caller: only the vector b1:4060 leads here and nothing uses it.
enemy_range_attack
        LEAS   <<-3,S                   ; 6169 327d  stack bytes not used
        LDA    target_dy                ; 616B b60e49
        CMPA   #$04                     ; 616E 8104
        BCC    b1_loc_619C              ; 6170 242a  not in the same row
        LDA    target_dx                ; 6172 b60e48
        CMPA   #$04                     ; 6175 8104
        BCS    b1_loc_619C              ; 6177 2523  too close
        CMPA   #$34                     ; 6179 8134
        BCC    b1_loc_619C              ; 617B 241f  too far
        LDY    target_obj               ; 617D 10be0e4b
        LDA    <$1B,Y                   ; 6181 a6a81b
        ANDA   #$3F                     ; 6184 843f  state of the target
        LDY    #range_attack_state_tbl  ; 6186 108e61a1
        LDA    A,Y                      ; 618A a6a6
        BNE    b1_loc_619C              ; 618C 260e  cannot be attacked now
        LDA    <$19,X                   ; 618E a68819  timer +$19 at 0: no attack
        BEQ    b1_loc_619C              ; 6191 2709
        LDA    #$07                     ; 6193 8607  state 7 = attack
        STA    <$1B,X                   ; 6195 a7881b
        ORCC   #$01                     ; 6198 1a01
        BRA    b1_loc_619E              ; 619A 2002
b1_loc_619C
        ANDCC  #$FE                     ; 619C 1cfe  no attack
b1_loc_619E
        LEAS   <<3,S                    ; 619E 3263
        RTS                             ; 61A0 39

* By state of the target 0-$18: not 0 = no attack: 5 lying, $0F fall, $13-$15 walk-in, $18 sinks
range_attack_state_tbl
        FCB    $00,$00,$00,$00,$00,$FF,$00,$00,$00,$00,$00,$00,$00,$00,$00,$FF ; 61A1
        FCB    $00,$00,$00,$FF,$FF,$FF,$00,$00,$FF ; 61B1

* Mission 3: once cam_x has reached $1906, remove an enemy that is still left of x $1906. In: X enemy.
* Does not work: cam_x gets there only in the last area, where the common part removes nobody but sends back, with a side byte S+0 that was never written (bug).
enemy_drop_behind
        PSHS   U                        ; 61BA 3440
        LEAS   <<-$0F,S                 ; 61BC 3271  same stack frame as enemy_offscreen, whose code is used
        LDD    <cam_x                   ; 61BE dc3c
        CMPD   #$1906                   ; 61C0 10831906
        BCS    b1_loc_61D1              ; 61C4 250b  view not that far yet
        LDD    <<4,X                    ; 61C6 ec04
        CMPD   #$1906                   ; 61C8 10831906
        BCC    b1_loc_61D1              ; 61CC 2403  in front of the line: keep
        JMP    enemy_remove_offscreen   ; 61CE 7e606e  not reached in play: nobody is behind the line then
b1_loc_61D1
        JMP    offscreen_exit           ; 61D1 7e60f5  common exit

* Empty routine; the stub $BB5A that leads here has no caller
b1_stub_61d4
        RTS                             ; 61D4 39

* Set up a player for the start scene of the mission. After mission 0 only a player still active.
player_place_start
        LEAS   <<-4,S                   ; 61D5 327c  S+0 = x, first used as scratch byte
        TST    <mission                 ; 61D7 0d36  mission 0: both players start new
        BEQ    b1_loc_61DF              ; 61D9 2704
        TST    ,X                       ; 61DB 6d84  not in the game any more
        BPL    b1_loc_6237              ; 61DD 2a58
b1_loc_61DF
        LDA    #$C1                     ; 61DF 86c1  active, in play, movement mode 1
        STA    ,X                       ; 61E1 a784
        LDA    <cur_player              ; 61E3 962a  type 0 or 1 = player number
        STA    <<1,X                    ; 61E5 a701
        LDA    #$40                     ; 61E7 8640  full energy
        STA    <$1F,X                   ; 61E9 a7881f
        CLR    <$1B,X                   ; 61EC 6f881b  state 0
        CLR    <$37,X                   ; 61EF 6f8837  normal walking pictures
        CLR    <<$0E,X                  ; 61F2 6f0e  speed 0
        CLR    <<3,X                    ; 61F4 6f03  facing right
        CLR    <$13,X                   ; 61F6 6f8813  all condition flags off
        CLR    <$14,X                   ; 61F9 6f8814
        CLR    <$15,X                   ; 61FC 6f8815
        CLR    <$16,X                   ; 61FF 6f8816
        LDA    #$07                     ; 6202 8607  pose 7 = standing
        STA    <<2,X                    ; 6204 a702
        LDY    #start_pos_tbl           ; 6206 108e623a  where to start
        LDA    <mission                 ; 620A 9636
        ANDA   #$02                     ; 620C 8402  row 0 for missions 0 and 1, row 1 for 2 and 3
        STA    ,S                       ; 620E a7e4
        LSLA                            ; 6210 48  6 bytes per row
        ADDA   ,S                       ; 6211 abe4
        LEAY   A,Y                      ; 6213 31a6
        LDD    ,Y++                     ; 6215 eca1  x
        STD    ,S                       ; 6217 ede4
        LDA    <mission                 ; 6219 9636
        BNE    b1_loc_6228              ; 621B 260b  only the start of mission 0 is spread; in mission 3 both start at the same place
        TST    <cur_player              ; 621D 0d2a
        BEQ    b1_loc_6228              ; 621F 2707
        LDD    ,S                       ; 6221 ece4
        ADDD   #$0030                   ; 6223 c30030  mission 0: player 2 stands $30 further right
        STD    ,S                       ; 6226 ede4
b1_loc_6228
        LDD    ,S                       ; 6228 ece4  x
        STD    <<4,X                    ; 622A ed04
        LDD    ,Y++                     ; 622C eca1  y
        STD    <<6,X                    ; 622E ed06
        LDD    ,Y++                     ; 6230 eca1  z
        STD    <<8,X                    ; 6232 ed08
        CLR    intro_ready              ; 6234 7f0e30  cleared when a player is placed; b0/b1 = player has reached the end of the walk (set at $B3E7)
b1_loc_6237
        LEAS   <<4,S                    ; 6237 3264
        RTS                             ; 6239 39

* Start x, y, z
start_pos_tbl
        FDB    $0028,$0141,$0100        ; 623A  missions 0 (and 1, not used): in front of the garage
        FDB    $155E,$0050,$0100        ; 6240  mission 3: entrance of the base

* Mission 0 intro: five objects of type $14 above each other at x $3E, y $140 (garage door).
intro_door_make_panels
        LEAS   <<-1,S                   ; 6246 327f  S+0 = panel number, 5 to 1
        LDX    #items                   ; 6248 8e075b
        LDA    #$05                     ; 624B 8605  top one first
        STA    ,S                       ; 624D a7e4
b1_loc_624F
        LDA    #$80                     ; 624F 8680  active, not to be hit
        STA    ,X                       ; 6251 a784
        LDA    #$14                     ; 6253 8614  type $14 = door panel
        STA    <<1,X                    ; 6255 a701
        LDA    #$01                     ; 6257 8601  pose 1 = closed
        STA    <<2,X                    ; 6259 a702
        CLR    <$1B,X                   ; 625B 6f881b  state 0
        LDD    #$003E                   ; 625E cc003e  x of the door
        STD    <<4,X                    ; 6261 ed04
        LDD    #$0140                   ; 6263 cc0140  y = back wall
        STD    <<6,X                    ; 6266 ed06
        LDA    ,S                       ; 6268 a6e4  16 pixels per panel
        LDB    #$10                     ; 626A c610
        MUL                             ; 626C 3d
        ADDD   #$00F0                   ; 626D c300f0  z = $F0 + $10 * number, 5 to 1
        STD    <<8,X                    ; 6270 ed08
        LDB    #$21                     ; 6272 c621  next item record
        ABX                             ; 6274 3a
        DEC    ,S                       ; 6275 6ae4
        BNE    b1_loc_624F              ; 6277 26d6
        LEAS   <<1,S                    ; 6279 3261
        LDA    #$10                     ; 627B 8610  hold until $B6F9 clears it
        STA    intro_door_hold          ; 627D b70e31
        RTS                             ; 6280 39

* Open the pieces one after the other, starting with the last record (lowest z), and update all five.
intro_door_open_step
        LDA    intro_door_n             ; 6281 b60e2f
        CMPA   #$05                     ; 6284 8105  all gone
        BCC    b1_loc_62B7              ; 6286 242f
        LDA    intro_door_hold          ; 6288 b60e31
        LEAS   <<-1,S                   ; 628B 327f  S+0 = 4 to 0, number of the panel from the end
        LDA    #$04                     ; 628D 8604
        STA    ,S                       ; 628F a7e4
        LDY    #intro_door_poses        ; 6291 108e62b8  Y is used by the animation routine
        LDX    #items                   ; 6295 8e075b
b1_loc_6298
        LDA    ,X                       ; 6298 a684  free record: nothing to draw
        BPL    b1_loc_62AE              ; 629A 2a12
        LDA    intro_door_hold          ; 629C b60e31  still shut: only draw
        BNE    b1_loc_62AB              ; 629F 260a
        LDA    intro_door_n             ; 62A1 b60e2f
        CMPA   ,S                       ; 62A4 a1e4  only the panel whose turn it is; record 4 opens first
        BNE    b1_loc_62AB              ; 62A6 2603
        JSR    intro_door_piece_anim    ; 62A8 bd62c8
b1_loc_62AB
        JSR    draw_list_add            ; 62AB bd4100  item update
b1_loc_62AE
        LDB    #$21                     ; 62AE c621  next record
        ABX                             ; 62B0 3a
        DEC    ,S                       ; 62B1 6ae4
        BPL    b1_loc_6298              ; 62B3 2ae3
        LEAS   <<1,S                    ; 62B5 3261
b1_loc_62B7
        RTS                             ; 62B7 39

* Poses 2-5 of an opening panel; the first one is read by LDA ,Y
intro_door_poses
        FCB    $02,$03,$04,$05          ; 62B8

* Same words as the table at $B406; no reference to this copy
        FDB    $0120,$0060,$0080,$001F,$1560,$1580 ; 62BC

* Animate one piece: four poses, 4 calls each, then remove it.
intro_door_piece_anim
        LDA    <$1B,X                   ; 62C8 a6881b  b7 = running
        BMI    b1_loc_62EE              ; 62CB 2b21
        JSR    far_state_begin          ; 62CD bdfe64
        LDA    ,Y                       ; 62D0 a6a4  first pose
        STA    <<2,X                    ; 62D2 a702
        LDA    #$04                     ; 62D4 8604  4 calls per pose
        STA    <$19,X                   ; 62D6 a78819
        LDA    intro_door_n             ; 62D9 b60e2f
        BNE    b1_loc_62E5              ; 62DC 2607
        LDA    #$95                     ; 62DE 8695  sound $95 with the first piece, $94 with the fourth
        JSR    b1_sound_play            ; 62E0 bd6477
        BRA    b1_loc_62EE              ; 62E3 2009
b1_loc_62E5
        CMPA   #$03                     ; 62E5 8103  fourth panel
        BNE    b1_loc_62EE              ; 62E7 2605
        LDA    #$94                     ; 62E9 8694
        JSR    b1_sound_play            ; 62EB bd6477
b1_loc_62EE
        DEC    <$19,X                   ; 62EE 6a8819  this pose goes on
        BNE    b1_loc_6306              ; 62F1 2613
        INC    <$18,X                   ; 62F3 6c8818
        LDA    <$18,X                   ; 62F6 a68818
        CMPA   #$04                     ; 62F9 8104  all four shown
        BCC    b1_loc_6307              ; 62FB 240a
        LDB    A,Y                      ; 62FD e6a6  next pose
        STB    <<2,X                    ; 62FF e702
        LDB    #$04                     ; 6301 c604
        STB    <$19,X                   ; 6303 e78819
b1_loc_6306
        RTS                             ; 6306 39
b1_loc_6307
        CLR    ,X                       ; 6307 6f84  panel gone
        INC    intro_door_n             ; 6309 7c0e2f  next one starts
        RTS                             ; 630C 39

* Two taps in the same horizontal direction, the second within 8 passes after letting go: attack $0B (state 7). In: X player. Carry set = started.
* Players only: +$17 = passes since the stick went back to the middle (stops at $80), +$47 = last direction that was held (1-8).
player_double_tap
        LDY    #double_tap_item_tbl     ; 630D 108e636e
        LDA    <$21,X                   ; 6311 a68821  item code in the hand, 7 and up = allowed
        CMPA   #$07                     ; 6314 8107
        BCC    b1_loc_631C              ; 6316 2404
        LDA    A,Y                      ; 6318 a6a6  heavy items in the hand (3, 5, 6): no
        BEQ    double_tap_no            ; 631A 270d
b1_loc_631C
        LDA    <$45,X                   ; 631C a68845  direction 0-8, 0 = middle
        BNE    b1_loc_632C              ; 631F 260b  stick in the middle: count, stops at $80
        LDA    <$17,X                   ; 6321 a68817
        BMI    double_tap_no            ; 6324 2b03  long ago
        INC    <$17,X                   ; 6326 6c8817
double_tap_no
        ANDCC  #$FE                     ; 6329 1cfe  carry clear = no attack
        RTS                             ; 632B 39
b1_loc_632C
        CMPA   <$47,X                   ; 632C a18847  other direction than the last one: first tap
        BNE    double_tap_first         ; 632F 2635
        STA    <$47,X                   ; 6331 a78847  no change
        CMPA   #$03                     ; 6334 8103  only directions 3 and 7
        BEQ    b1_loc_633C              ; 6336 2704
        CMPA   #$07                     ; 6338 8107
        BNE    b1_loc_6369              ; 633A 262d
b1_loc_633C
        LDA    <$17,X                   ; 633C a68817  still held since the first tap: no second one yet
        BEQ    double_tap_no            ; 633F 27e8
        CMPA   #$08                     ; 6341 8108
        BCC    b1_loc_6369              ; 6343 2424  too slow: this is a new first tap
        CLRB                            ; 6345 5f  facing right for direction 3
        LDA    <$45,X                   ; 6346 a68845
        CMPA   #$03                     ; 6349 8103
        BEQ    b1_loc_634F              ; 634B 2702
        LDB    #$80                     ; 634D c680  direction 7: facing $80
b1_loc_634F
        STB    <<3,X                    ; 634F e703  look to that side
        LDA    #$07                     ; 6351 8607  state 7 = attack
        STA    <$1B,X                   ; 6353 a7881b
        LDA    #$0B                     ; 6356 860b  attack code
        STA    <$1E,X                   ; 6358 a7881e
        LDA    #$00                     ; 635B 8600
        STA    <$1D,X                   ; 635D a7881d
        CLR    <$17,X                   ; 6360 6f8817  timer off
        ORCC   #$01                     ; 6363 1a01  carry set = started
        RTS                             ; 6365 39
double_tap_first
        STA    <$47,X                   ; 6366 a78847  other direction: remember it
b1_loc_6369
        CLR    <$17,X                   ; 6369 6f8817  a first tap: the timer starts when the stick is let go
        BRA    double_tap_no            ; 636C 20bb

* By item code +$21: 0 = no double tap attack with this item
double_tap_item_tbl
        FCB    $FF,$FF,$FF,$00,$FF,$00,$00,$FF ; 636E  by code: nothing, knife, kind 7 yes; 3, 5, 6 = heavy items no; 4 = dynamite yes; 7 yes

* Last area of mission 3 (area_no 1): create three guards of type 3 at z $160, one per call, while fewer than 4 enemies live.
* Called with every update of an enemy, so only while at least one is there (the waiting boss counts).
final_spawn
        PSHS   Y,X,B,A                  ; 6376 3436
        LDA    final_spawn_n            ; 6378 b60b22
        CMPA   #$03                     ; 637B 8103
        BCC    b1_loc_63DB              ; 637D 245c  all three sent
        LDA    <mission                 ; 637F 9636
        CMPA   #$03                     ; 6381 8103
        BNE    b1_loc_63DB              ; 6383 2656  last mission
        LDA    <area_no                 ; 6385 9638
        CMPA   #$01                     ; 6387 8101
        BNE    b1_loc_63DB              ; 6389 2650  last area
        LDA    enemy_count              ; 638B b609ef
        CMPA   #$04                     ; 638E 8104
        BCC    b1_loc_63DB              ; 6390 2449  enough enemies
        LDX    #enemies                 ; 6392 8e045e  look for a free record; B = number
        CLRB                            ; 6395 5f
b1_loc_6396
        LDA    ,X                       ; 6396 a684
        BMI    b1_loc_63D3              ; 6398 2b39  used
        LDA    #$C1                     ; 639A 86c1  active, in play, motion mode 1
        STA    ,X                       ; 639C a784
        LDA    #$1A                     ; 639E 861a  state $1A: walk to the edge, then jump
        STA    <$1B,X                   ; 63A0 a7881b
        LDD    #$1BB0                   ; 63A3 cc1bb0  start position (1BB0,88,160)
        STD    <<4,X                    ; 63A6 ed04
        LDD    #$0088                   ; 63A8 cc0088  y = $88
        STD    <<6,X                    ; 63AB ed06
        LDD    #$0160                   ; 63AD cc0160  z = $160: $60 above the floor
        STD    <<8,X                    ; 63B0 ed08
        LDA    #$03                     ; 63B2 8603  type 3
        STA    <<1,X                    ; 63B4 a701
        LDA    #$80                     ; 63B6 8680  facing left
        STA    <<3,X                    ; 63B8 a703
        LDA    #$40                     ; 63BA 8640  full energy
        STA    <$1F,X                   ; 63BC a7881f
        LDD    #$0000                   ; 63BF cc0000
        STD    <$41,X                   ; 63C2 ed8841  no item
        STD    <$13,X                   ; 63C5 ed8813  +$13 to +$16: all flags off
        STD    <$15,X                   ; 63C8 ed8815
        INC    final_spawn_n            ; 63CB 7c0b22  intro_wait (b1:5525) waits for the count 3
        INC    enemy_count              ; 63CE 7c09ef
        BRA    b1_loc_63DB              ; 63D1 2008
b1_loc_63D3
        LEAX   <$55,X                   ; 63D3 308855  next record
        INCB                            ; 63D6 5c
        CMPB   #$09                     ; 63D7 c109  nine records
        BCS    b1_loc_6396              ; 63D9 25bb
b1_loc_63DB
        PULS   A,B,X,Y,PC               ; 63DB 35b6

* State $1A, guard at z $160: walk to the left until x is below $1B80, then jump (state $1B). In: X enemy.
state1a_walk_to_edge
        LDA    <$1B,X                   ; 63DD a6881b
        BMI    b1_loc_63FD              ; 63E0 2b1b
        ORA    #$80                     ; 63E2 8a80  first call
        STA    <$1B,X                   ; 63E4 a7881b
        LDA    ,X                       ; 63E7 a684
        ANDA   #$F0                     ; 63E9 84f0  motion mode 1
        ORA    #$01                     ; 63EB 8a01
        STA    ,X                       ; 63ED a784
        LDA    #$10                     ; 63EF 8610  speed $10 = 2 pixels per call
        STA    <<$0E,X                  ; 63F1 a70e
        LDA    #$C0                     ; 63F3 86c0  direction $C0 = to the left
        STA    <<$0D,X                  ; 63F5 a70d
        CLR    <$19,X                   ; 63F7 6f8819
        CLR    <$18,X                   ; 63FA 6f8818
b1_loc_63FD
        JSR    far_object_move          ; 63FD bdfb58  no collision test up there
        JSR    far_walk_animate         ; 6400 bdfc1e
        LDD    <<4,X                    ; 6403 ec04
        CMPD   #$1B80                   ; 6405 10831b80
        BCC    b1_loc_6410              ; 6409 2405  not at the edge yet
        LDA    #$1B                     ; 640B 861b  state $1B
        STA    <$1B,X                   ; 640D a7881b
b1_loc_6410
        RTS                             ; 6410 39

* State $1B: jump from the edge, land at z = $100, then state 4.
state1b_jump_down
        LDA    <$1B,X                   ; 6411 a6881b
        BMI    b1_loc_6439              ; 6414 2b23
        ORA    #$80                     ; 6416 8a80  first call
        STA    <$1B,X                   ; 6418 a7881b
        LDA    ,X                       ; 641B a684
        ANDA   #$F0                     ; 641D 84f0  motion mode 2
        ORA    #$02                     ; 641F 8a02
        STA    ,X                       ; 6421 a784
        LDD    #$FE00                   ; 6423 ccfe00  x speed -2
        STD    <<$0F,X                  ; 6426 ed0f
        LDD    #$0400                   ; 6428 cc0400  z speed +4
        STD    <$11,X                   ; 642B ed8811
        LDD    #$0080                   ; 642E cc0080  gravity $80/256 per step; +$0D is no direction in movement mode 2
        STD    <<$0D,X                  ; 6431 ed0d
        CLR    <$19,X                   ; 6433 6f8819  picture 0
        CLR    <$18,X                   ; 6436 6f8818
b1_loc_6439
        JSR    far_object_move          ; 6439 bdfb58
        LDA    #$97                     ; 643C 8697  pose $97, then $98 after 16 calls (looking left)
        ADDA   <$18,X                   ; 643E ab8818
        STA    <<2,X                    ; 6441 a702
        INC    <$19,X                   ; 6443 6c8819
        LDA    <$19,X                   ; 6446 a68819
        CMPA   #$10                     ; 6449 8110  16 calls over
        BCS    b1_loc_6458              ; 644B 250b
        CLR    <$19,X                   ; 644D 6f8819
        LDA    <$18,X                   ; 6450 a68818  stays on the second picture
        BNE    b1_loc_6458              ; 6453 2603
        INC    <$18,X                   ; 6455 6c8818
b1_loc_6458
        LDD    <<8,X                    ; 6458 ec08
        CMPD   #$0100                   ; 645A 10830100
        BCC    b1_loc_6476              ; 645E 2416  still above the floor
        LDD    #$0100                   ; 6460 cc0100  on the floor
        STD    <<8,X                    ; 6463 ed08
        LDA    #$04                     ; 6465 8604  state 4 = crouched, then gets up
        STA    <$1B,X                   ; 6467 a7881b
        LDD    <cam_x                   ; 646A dc3c
        ADDD   #$0110                   ; 646C c30110  landed further right than cam_x+$110: x is set to that
        CMPD   <<4,X                    ; 646F 10a304
        BCC    b1_loc_6476              ; 6472 2402  inside the picture
        STD    <<4,X                    ; 6474 ed04
b1_loc_6476
        RTS                             ; 6476 39

* In: A = sound code. Send it to the sound CPU; in attract mode only when DIP switch 1 allows sound there (b2).
b1_sound_play
        LDB    <in_game                 ; 6477 d626
        BNE    b1_loc_6482              ; 6479 2607  a game is running
        LDB    IO_DSW1                  ; 647B f63804
        ANDB   #$04                     ; 647E c404
        BEQ    b1_loc_6485              ; 6480 2703  sound off in attract mode
b1_loc_6482
        STA    IO_SOUNDLATCH            ; 6482 b7380e
b1_loc_6485
        RTS                             ; 6485 39

* Mission 2, upper way (cam_x $0F00-$0FFF with cam_y $16C and more): keep y at $88 or above. In: X object. The place is known by the view only; mission is not tested.
clamp_y_mission_x0f
        LDD    <cam_x                   ; 6486 dc3c
        CMPD   #$0F00                   ; 6488 10830f00  left of the place
        BCS    b1_loc_64A9              ; 648C 251b
        CMPD   #$1000                   ; 648E 10831000
        BCC    b1_loc_64A9              ; 6492 2415  right of it
        LDD    <cam_y                   ; 6494 dc3f  upper part of the way only
        CMPD   #$016C                   ; 6496 1083016c
        BCS    b1_loc_64A9              ; 649A 250d
        LDD    <<6,X                    ; 649C ec06  depth
        CMPD   #$0088                   ; 649E 10830088
        BCC    b1_loc_64A9              ; 64A2 2405  far enough back
        LDD    #$0088                   ; 64A4 cc0088
        STD    <<6,X                    ; 64A7 ed06  pushed back to y = $88
b1_loc_64A9
        RTS                             ; 64A9 39

* Empty routine, target of three vectors without a caller (b1:4093, b1:4096, b1:40A5)
b1_stub_64aa
        RTS                             ; 64AA 39

* Mission 3, last area: y at most $55 while x is below $1A10: in front of the outer wall. In: X object.
clamp_y_final
        LDA    <mission                 ; 64AB 9636
        CMPA   #$03                     ; 64AD 8103
        BNE    b1_loc_64CC              ; 64AF 261b  last mission
        LDA    <area_no                 ; 64B1 9638
        CMPA   #$01                     ; 64B3 8101
        BNE    b1_loc_64CC              ; 64B5 2615  last area
        LDD    <<4,X                    ; 64B7 ec04
        CMPD   #$1A10                   ; 64B9 10831a10
        BCC    b1_loc_64CC              ; 64BD 240d  past the corner
        LDD    <<6,X                    ; 64BF ec06
        CMPD   #$0055                   ; 64C1 10830055
        BCS    b1_loc_64CC              ; 64C5 2505  low enough
        LDD    #$0055                   ; 64C7 cc0055
        STD    <<6,X                    ; 64CA ed06  held at the wall
b1_loc_64CC
        RTS                             ; 64CC 39

* Mission 1, end of the way down (cam_x $6E0 and cam_y $2B5 on): keep the feet at least 4 pixels above the lower edge of the picture. In: X player.
clamp_bottom_mission1
        LEAS   <<-2,S                   ; 64CD 327e
        LDA    <mission                 ; 64CF 9636
        CMPA   #$01                     ; 64D1 8101
        BNE    b1_loc_64FE              ; 64D3 2629  mission 1 only
        LDD    <cam_x                   ; 64D5 dc3c
        CMPD   #$06E0                   ; 64D7 108306e0
        BCS    b1_loc_64FE              ; 64DB 2521  left of the place
        LDD    <cam_y                   ; 64DD dc3f
        CMPD   #$02B5                   ; 64DF 108302b5
        BCS    b1_loc_64FE              ; 64E3 2519  view too low
        LDD    <<6,X                    ; 64E5 ec06  not reached: the view was never that high at this x. y+z = height in the map
        ADDD   <<8,X                    ; 64E7 e308
        STD    ,S                       ; 64E9 ede4
        LDD    <cam_y                   ; 64EB dc3f  lowest height allowed
        ADDD   #$0004                   ; 64ED c30004
        CMPD   ,S                       ; 64F0 10a3e4
        BCS    b1_loc_64FE              ; 64F3 2509  high enough
        LDD    <cam_y                   ; 64F5 dc3f
        ADDD   #$0004                   ; 64F7 c30004
        SUBD   <<8,X                    ; 64FA a308  y = cam_y + 4 - z
        STD    <<6,X                    ; 64FC ed06
b1_loc_64FE
        LEAS   <<2,S                    ; 64FE 3262
        RTS                             ; 6500 39

* In: X player. Next pair of the recorded attract mode input: buttons to +$5A, number of extra passes to +$5C.
* Used by b0:4449 while in_game = 0.
demo_input_read
        LDY    #demo_input_p1           ; 6501 108e7000  recording of player 1
        CMPX   #$03A2                   ; 6505 8c03a2
        BEQ    b1_loc_650E              ; 6508 2704  X = player 1
        LDY    #demo_input_p2           ; 650A 108e7800  recording of player 2
b1_loc_650E
        LDB    <$5D,X                   ; 650E e6885d  index = +$33:+$5D, doubled
        LDA    <$33,X                   ; 6511 a68833
        LSLB                            ; 6514 58  word * 2
        ROLA                            ; 6515 49
        LEAY   D,Y                      ; 6516 31ab
        LDA    ,Y                       ; 6518 a6a4  buttons as from b0:445E
        STA    <$5A,X                   ; 651A a7885a
        LDA    <<1,Y                    ; 651D a621  extra passes with the same buttons
        STA    <$5C,X                   ; 651F a7885c
        INC    <$5D,X                   ; 6522 6c885d  only 8 bits go on: after 256 pairs the recording would start again, but the demo ends after $458 passes, long before
        RTS                             ; 6525 39

* In: X player. Counterpart of demo_input_read: writes the pair +$5B,+$5C to the table; in ROM without effect.
* Left over from the recording of the demo. Not reached: its caller b0:4492 has no caller.
demo_input_write
        LDY    #demo_input_p1           ; 6526 108e7000  table of player 1
        CMPX   #$03A2                   ; 652A 8c03a2
        BEQ    b1_loc_6533              ; 652D 2704
        LDY    #demo_input_p2           ; 652F 108e7800  table of player 2
b1_loc_6533
        LDB    <$5D,X                   ; 6533 e6885d  index as in demo_input_read
        LDA    <$33,X                   ; 6536 a68833
        LSLB                            ; 6539 58
        ROLA                            ; 653A 49
        LEAY   D,Y                      ; 653B 31ab
        LDA    <$5B,X                   ; 653D a6885b  buttons before the change
        STA    ,Y+                      ; 6540 a7a0
        LDA    <$5C,X                   ; 6542 a6885c  how long they were held
        STA    ,Y                       ; 6545 a7a4
        RTS                             ; 6547 39
