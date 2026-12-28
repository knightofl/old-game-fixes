* bank1_bank1_climb - starts at $4D90

* Enemy state $12: on a ladder, fence or rock face. In: X enemy. Phase +$37: 2/4 up, 3/5 down, 6 right, 7 left, 8 steps off at the top, 9 at the bottom.
* Started by b5:6CFC. Players have the same phases in state 0 ($8BFC) and share climb_move and the two step routines.
enemy_state12_climb
        PSHS   U,Y,X,DP,B,A             ; 4D90 347e
        CLR    <<3,X                    ; 4D92 6f03  seen from behind: no facing
        LDA    <mission                 ; 4D94 9636
        CMPA   #$01                     ; 4D96 8101
        BNE    b1_loc_4DA0              ; 4D98 2606  mission 1 shows the climbing poses mirrored
        LDA    <<3,X                    ; 4D9A a603
        EORA   #$80                     ; 4D9C 8880
        STA    <<3,X                    ; 4D9E a703
b1_loc_4DA0
        LDA    <$37,X                   ; 4DA0 a68837  phase 2-9 to index 0-7
        SUBA   #$02                     ; 4DA3 8002
        LSLA                            ; 4DA5 48
        LDY    #climb_phase_tbl         ; 4DA6 108e4dae
        JSR    [A,Y]                    ; 4DAA adb6
        PULS   A,B,DP,X,Y,U,PC          ; 4DAC 35fe

* Routine by phase, from 2 on
climb_phase_tbl
        FDB    climb_enemy_follow       ; 4DAE
        FDB    climb_enemy_follow       ; 4DB0
        FDB    climb_enemy_follow       ; 4DB2
        FDB    climb_enemy_follow       ; 4DB4
        FDB    climb_enemy_follow       ; 4DB6
        FDB    climb_enemy_follow       ; 4DB8
        FDB    climb_step_top           ; 4DBA
        FDB    climb_step_bottom        ; 4DBC

* Phases 2-7: climb after the player at +$2D. Stops near a player who is on the same ladder.
climb_enemy_follow
        LEAS   <<-4,S                   ; 4DBE 327c
        CLR    <<$0E,X                  ; 4DC0 6f0e  no walking speed: movement comes from climb_move
        LDY    <$2D,X                   ; 4DC2 10ae882d
        LDA    <$37,Y                   ; 4DC6 a6a837  phase of the target
        CMPA   #$04                     ; 4DC9 8104  target not on the ladder itself (phase 4-7): only up or down, by the height of the target
        BCS    b1_loc_4DD1              ; 4DCB 2504
        CMPA   #$08                     ; 4DCD 8108
        BCS    b1_loc_4DEA              ; 4DCF 2519  target climbs a fence (4-7): follow in all directions
b1_loc_4DD1
        LDD    <<8,X                    ; 4DD1 ec08  heights
        CMPD   <<8,Y                    ; 4DD3 10a328
        BCS    b1_loc_4DE1              ; 4DD6 2509  target higher
        LDA    #$03                     ; 4DD8 8603  lower: phase 3 = down
        STA    <$37,X                   ; 4DDA a78837
        LDA    #$05                     ; 4DDD 8605  direction 5 = down
        BRA    b1_loc_4DFA              ; 4DDF 2019
b1_loc_4DE1
        LDA    #$02                     ; 4DE1 8602  phase 2 = up
        STA    <$37,X                   ; 4DE3 a78837
        LDA    #$01                     ; 4DE6 8601  direction 1 = up
        BRA    b1_loc_4DFA              ; 4DE8 2010
b1_loc_4DEA
        STY    <tmp0                    ; 4DEA 109f00  tmp0 = the target
        JSR    far_object_direction8    ; 4DED bdfb44  direction towards the target, turned into 1-8
        STA    <<$0D,X                  ; 4DF0 a70d
        LSRA                            ; 4DF2 44  $00, $20 .. $E0 becomes 1-8: 1 = up, clockwise
        LSRA                            ; 4DF3 44
        LSRA                            ; 4DF4 44
        LSRA                            ; 4DF5 44
        LSRA                            ; 4DF6 44
        ANDA   #$07                     ; 4DF7 8407
        INCA                            ; 4DF9 4c
b1_loc_4DFA
        STA    <tmp15                   ; 4DFA 970f  direction for climb_move
        LDA    <$31,X                   ; 4DFC a68831  what is climbed
        BITA   #$08                     ; 4DFF 8508  b3 of +$31 = ladder: sideways is not possible, phase stays
        BNE    b1_loc_4E0D              ; 4E01 260a  only up and down
        LDU    #climb_phase_by_dir      ; 4E03 ce5034  not reached: b5:6D09 always sets b3 for an enemy, so it climbs even a fence like a ladder
        LDA    <tmp15                   ; 4E06 960f
        LDA    A,U                      ; 4E08 a6c6
        STA    <$37,X                   ; 4E0A a78837
b1_loc_4E0D
        LDU    <$2D,X                   ; 4E0D ee882d
        LDA    <$1B,U                   ; 4E10 a6c81b  keep a gap to a target who climbs, too
        ANDA   #$7F                     ; 4E13 847f
        CMPA   #$00                     ; 4E15 8100
        BNE    b1_loc_4E45              ; 4E17 262c  target not in state 0: go on
        LDA    <$37,U                   ; 4E19 a6c837  phase 0 or 1 = walks
        CMPA   #$02                     ; 4E1C 8102
        BCS    b1_loc_4E45              ; 4E1E 2525  or not climbing
        LDA    <$38,X                   ; 4E20 a68838  mode 0 in practice (b5:6CF4 stores 0 or $80)
        ANDA   #$0F                     ; 4E23 840f  AI mode 0 climbs always, others stop nearer than $30 to the target
        BEQ    b1_loc_4E30              ; 4E25 2709
        LDA    target_dx                ; 4E27 b60e48  not reached
        CMPA   #$30                     ; 4E2A 8130
        LBCS   b1_loc_4E48              ; 4E2C 10250018  near in x: stop
b1_loc_4E30
        LDD    <<8,X                    ; 4E30 ec08  height difference
        SUBD   <<8,Y                    ; 4E32 a328
        BPL    b1_loc_4E3D              ; 4E34 2a07  |dz| below $30: stop. Y = target
        STD    <tmp0                    ; 4E36 dd00
        LDD    #$0000                   ; 4E38 cc0000  absolute value
        SUBD   <tmp0                    ; 4E3B 9300
b1_loc_4E3D
        CMPD   #$0030                   ; 4E3D 10830030
        LBCS   b1_loc_4E48              ; 4E41 10250003  less than 48 pixels: hang on, let the target go first
b1_loc_4E45
        JSR    climb_move               ; 4E45 bd4e4b
b1_loc_4E48
        LEAS   <<4,S                    ; 4E48 3264
        RTS                             ; 4E4A 39

* One climbing step for players and enemies. In: X object, +$37 phase 2-7, tmp15 direction 1-8. Moves only when the animation shows its next picture.
* Changes x and z, y stays; the map decides about the ends of the ladder. May end in phase 8, 9 or state $11.
climb_move
        LEAS   <<-$0F,S                 ; 4E4B 3271
        LDA    <$18,X                   ; 4E4D a68818  keep pose, step and position: S+0 step, +1 pose, +2 x, +4 y, +6 z
        LDB    <<2,X                    ; 4E50 e602  pose
        STD    ,S                       ; 4E52 ede4
        LDD    <<4,X                    ; 4E54 ec04  x
        STD    <<2,S                    ; 4E56 ed62
        LDD    <<6,X                    ; 4E58 ec06  y
        STD    <<4,S                    ; 4E5A ed64
        LDD    <<8,X                    ; 4E5C ec08  z
        STD    <<6,S                    ; 4E5E ed66
        JSR    far_walk_animate         ; 4E60 bdfc1e  +$18 changes every 4 calls (up) or 10 calls (down)
        LDA    ,S                       ; 4E63 a6e4
        CMPA   <$18,X                   ; 4E65 a18818  animation did not advance
        LBEQ   b1_loc_4EA8              ; 4E68 1027003c  same picture: no step
        LDY    #climb_steps             ; 4E6C 108e503d
        LDA    <tmp15                   ; 4E70 960f
        LDB    #$04                     ; 4E72 c604
        MUL                             ; 4E74 3d  4 bytes per direction: dx, dz
        LEAY   D,Y                      ; 4E75 31ab
        LDU    #col_old_x               ; 4E77 ce0b31  build the collision query
        LDD    <<2,S                    ; 4E7A ec62  old x
        STD    ,U                       ; 4E7C edc4
        ADDD   ,Y                       ; 4E7E e3a4  + dx = new x
        STD    <<6,U                    ; 4E80 ed46
        STD    <<4,X                    ; 4E82 ed04
        LDD    <<4,S                    ; 4E84 ec64  old and new y are the same
        STD    <<2,U                    ; 4E86 ed42
        STD    <<8,U                    ; 4E88 ed48
        LDD    <<6,S                    ; 4E8A ec66  old z
        STD    <<4,U                    ; 4E8C ed44
        ADDD   <<2,Y                    ; 4E8E e322  + dz = new z
        STD    <<$0A,U                  ; 4E90 ed4a  6 bytes of old, 6 bytes of new position
        LDA    <<3,X                    ; 4E92 a603  facing
        STA    <<$0C,U                  ; 4E94 a74c
        JSR    far_load_hitbox          ; 4E96 bdfe20  probe points of the pose
        JSR    far_col_map_check        ; 4E99 bdfb00  results in col_surface, col_blocked, col_floor
        LDA    <$37,X                   ; 4E9C a68837
        SUBA   #$02                     ; 4E9F 8002  index phase - 2
        LSLA                            ; 4EA1 48
        LDY    #climb_move_tbl          ; 4EA2 108e4eab
        JMP    [A,Y]                    ; 4EA6 6eb6
b1_loc_4EA8
        LEAS   <<$0F,S                  ; 4EA8 326f
        RTS                             ; 4EAA 39

* What to do with the result, by phase 2-7
climb_move_tbl
        FDB    climb_move_up            ; 4EAB
        FDB    climb_move_down          ; 4EAD
        FDB    climb_move_up            ; 4EAF
        FDB    climb_move_down          ; 4EB1
        FDB    climb_move_side          ; 4EB3
        FDB    climb_move_side          ; 4EB5

* Phases 2 and 4: 10 pixels up, or onto the top when the ladder ends. Stack as in climb_move.
climb_move_up
        LDA    col_blocked              ; 4EB7 b60b4b
        BITA   #$0F                     ; 4EBA 850f
        LBNE   climb_fall_off           ; 4EBC 1026009c  blocked: fall off
        LDA    col_floor                ; 4EC0 b60b4d
        ANDA   #$0F                     ; 4EC3 840f  low nibble = still on the ladder
        BEQ    b1_loc_4ED0              ; 4EC5 2709  front not climbable any more: top reached
        LDD    <<6,S                    ; 4EC7 ec66  old z + 10; the step table is only the look-ahead (32 pixels)
        ADDD   #$000A                   ; 4EC9 c3000a
        STD    <<8,X                    ; 4ECC ed08
        BRA    b1_loc_4EE5              ; 4ECE 2015
b1_loc_4ED0
        LDD    <<6,S                    ; 4ED0 ec66
        ADDD   #$0019                   ; 4ED2 c30019  top: z + $19, phase 8, pose $26 for 8 calls
        STD    <<8,X                    ; 4ED5 ed08
        LDA    #$08                     ; 4ED7 8608
        STA    <$37,X                   ; 4ED9 a78837
        LDA    #$26                     ; 4EDC 8626  $26 = pulls himself up
        STA    <<2,X                    ; 4EDE a702
        LDA    #$08                     ; 4EE0 8608
        STA    <$19,X                   ; 4EE2 a78819
b1_loc_4EE5
        JMP    b1_loc_4EA8              ; 4EE5 7e4ea8

* Phases 3 and 5: 10 pixels down, or off the ladder when there is floor below.
climb_move_down
        LDA    col_blocked              ; 4EE8 b60b4b
        BITA   #$0F                     ; 4EEB 850f
        BNE    climb_fall_off           ; 4EED 266d  side blocked: fall off
        LDA    col_floor                ; 4EEF b60b4d
        ANDA   #$F0                     ; 4EF2 84f0  floor
        BNE    b1_loc_4F1F              ; 4EF4 2629
        LDA    col_floor2               ; 4EF6 b60b4c  special floors 8-$0C count too
        ANDA   #$F0                     ; 4EF9 84f0
        BEQ    b1_loc_4F12              ; 4EFB 2715  no floor: go on
        LDA    col_surface              ; 4EFD b60b4a  not seen in play: down to a floor of kind 8-$0C
        CMPA   #$0A                     ; 4F00 810a
        BCS    b1_loc_4F1F              ; 4F02 251b
        CMPA   #$0D                     ; 4F04 810d
        BCC    b1_loc_4F1F              ; 4F06 2417
        LDA    <$13,X                   ; 4F08 a68813
        ORA    #$40                     ; 4F0B 8a40  stands on surface $0A-$0C
        STA    <$13,X                   ; 4F0D a78813
        BRA    b1_loc_4F1F              ; 4F10 200d
b1_loc_4F12
        LDD    <<6,S                    ; 4F12 ec66  old z - 10
        ADDD   #$FFF6                   ; 4F14 c3fff6  z - 10, y unchanged
        STD    <<8,X                    ; 4F17 ed08
        LDD    <<4,S                    ; 4F19 ec64
        STD    <<6,X                    ; 4F1B ed06
        BRA    b1_loc_4F30              ; 4F1D 2011
b1_loc_4F1F
        LDD    <<6,S                    ; 4F1F ec66  floor: z - 8
        ADDD   #$FFF8                   ; 4F21 c3fff8
        STD    <<8,X                    ; 4F24 ed08
        LDA    #$09                     ; 4F26 8609  phase 9 for 8 calls
        STA    <$37,X                   ; 4F28 a78837  9 = steps off at the bottom
        LDA    #$08                     ; 4F2B 8608
        STA    <$19,X                   ; 4F2D a78819
b1_loc_4F30
        JMP    b1_loc_4EA8              ; 4F30 7e4ea8

* Phases 6 and 7: along a fence. Take the corrected position; no fence (surface 2 or 3) any more: fall off.
climb_move_side
        LDY    #col_surface             ; 4F33 108e0b4a
        LDD    <<4,Y                    ; 4F37 ec24  corrected x
        STD    <<4,X                    ; 4F39 ed04
        LDD    <<6,Y                    ; 4F3B ec26  corrected y
        STD    <<6,X                    ; 4F3D ed06
        LDD    <<8,Y                    ; 4F3F ec28  corrected z
        STD    <<8,X                    ; 4F41 ed08
        LDA    ,Y                       ; 4F43 a6a4  surface touched
        CMPA   #$02                     ; 4F45 8102
        BEQ    b1_loc_4F4D              ; 4F47 2704
        CMPA   #$03                     ; 4F49 8103
        BNE    climb_fall_off           ; 4F4B 260f
b1_loc_4F4D
        LDA    <<1,Y                    ; 4F4D a621  b0 and b2 = blocked in x
        ANDA   #$05                     ; 4F4F 8405  blocked in x: restore step and pose
        BEQ    b1_loc_4F77              ; 4F51 2724
        LDD    ,S                       ; 4F53 ece4  same picture as before
        STA    <$18,X                   ; 4F55 a78818
        STB    <<2,X                    ; 4F58 e702
        BRA    b1_loc_4F77              ; 4F5A 201b

* Let go: state $11, to the right or left by the phase. For an enemy +$4E should become 2 here but keeps its old value (bug).
climb_fall_off
        LDA    #$11                     ; 4F5C 8611  state $11
        STA    <$1B,X                   ; 4F5E a7881b
        LDA    <$37,X                   ; 4F61 a68837  only b0 of the phase counts
        SUBA   #$06                     ; 4F64 8006  even phases fall to the right, odd ones to the left. +$4E is not set here
        ANDA   #$01                     ; 4F66 8401
        LSLA                            ; 4F68 48
        LDY    #climb_fall_dirs         ; 4F69 108e4f7a
        LEAY   A,Y                      ; 4F6D 31a6
        LDA    ,Y+                      ; 4F6F a6a0  direction
        STA    <<$0D,X                  ; 4F71 a70d
        LDA    ,Y                       ; 4F73 a6a4  facing
        STA    <<3,X                    ; 4F75 a703
b1_loc_4F77
        JMP    b1_loc_4EA8              ; 4F77 7e4ea8

* Pairs direction +$0D, facing +3
climb_fall_dirs
        FCB    $40,$00                  ; 4F7A
        FCB    $C0,$80                  ; 4F7C

* Phase 8: when the timer +$19 is out (8 calls), step onto the upper floor: y + 8, z + 7, corrected by the map. In: X player or enemy.
climb_step_top
        DEC    <$19,X                   ; 4F7E 6a8819
        LBNE   b1_loc_4FFC              ; 4F81 10260077  still pulling himself up
        LDU    #col_old_x               ; 4F85 ce0b31  collision query: x stays
        LDD    <<4,X                    ; 4F88 ec04
        STD    ,U                       ; 4F8A edc4
        STD    <<6,U                    ; 4F8C ed46
        LDD    <<6,X                    ; 4F8E ec06  old y
        STD    <<2,U                    ; 4F90 ed42
        ADDD   #$0008                   ; 4F92 c30008  8 further back
        STD    <<8,U                    ; 4F95 ed48
        LDD    <<8,X                    ; 4F97 ec08  old z
        STD    <<4,U                    ; 4F99 ed44
        ADDD   #$0007                   ; 4F9B c30007  7 higher
        STD    <<$0A,U                  ; 4F9E ed4a
        LDA    <<3,X                    ; 4FA0 a603  facing
        STA    <<$0C,U                  ; 4FA2 a74c
        JSR    far_load_hitbox          ; 4FA4 bdfe20  probe points, then the map
        JSR    far_col_map_check        ; 4FA7 bdfb00
        LDD    col_out_y                ; 4FAA fc0b50  corrected y, + 1
        ADDD   #$0001                   ; 4FAD c30001
        STD    <<6,X                    ; 4FB0 ed06
        LDD    col_out_z                ; 4FB2 fc0b52  corrected z
        STD    <<8,X                    ; 4FB5 ed08

* End of climbing. In: X object. Out: state 0, phase 0, AI mode 0, not climbing; an enemy frees the ladder for the next one.
climb_end
        LDA    <<1,X                    ; 4FB7 a601  enemies give their place on the ladder free
        CMPA   #$02                     ; 4FB9 8102
        BCS    b1_loc_4FE9              ; 4FBB 252c  players are not counted
        LDA    <$38,X                   ; 4FBD a68838
        ANDA   #$0F                     ; 4FC0 840f
        BNE    b1_loc_4FD2              ; 4FC2 260e  always so (b5:6CF4)
        LDD    #$0000                   ; 4FC4 cc0000  AI mode 0: clear the user count
        STD    climb_list_0             ; 4FC7 fd0e0d  this word and the list at $0E0F are only cleared and shifted, no code fills them
        STA    climb_users              ; 4FCA b70e0b
        STD    <$2D,X                   ; 4FCD ed882d  nobody to follow
        BRA    b1_loc_4FE9              ; 4FD0 2017
b1_loc_4FD2
        DEC    climb_users_2            ; 4FD2 7a0e0c  not reached: +$38 is always 0 or $80 while climbing. Meant for a second kind of ladder with room for two (list at $0E0F)
        LDY    #climb_list_2            ; 4FD5 108e0e0f  this enemy first in the list: the second one moves up
        CMPX   ,Y                       ; 4FD9 aca4
        BNE    b1_loc_4FE1              ; 4FDB 2604
        LDD    <<2,Y                    ; 4FDD ec22
        STD    ,Y                       ; 4FDF eda4
b1_loc_4FE1
        LDD    #$0000                   ; 4FE1 cc0000
        STD    <<2,Y                    ; 4FE4 ed22  second place free
        STD    <$2D,X                   ; 4FE6 ed882d
b1_loc_4FE9
        LDA    #$00                     ; 4FE9 8600  state 0
        STA    <$1B,X                   ; 4FEB a7881b
        LDA    <$31,X                   ; 4FEE a68831  flags of climbing
        ANDA   #$E7                     ; 4FF1 84e7  b4 and b3: not climbing
        STA    <$31,X                   ; 4FF3 a78831
        CLR    <$38,X                   ; 4FF6 6f8838  thinks anew
        CLR    <$37,X                   ; 4FF9 6f8837  walking pictures again
b1_loc_4FFC
        RTS                             ; 4FFC 39

* Phase 9: when the timer +$19 is out (8 calls), step onto the lower floor: y - 2, z - 8, corrected by the map. In: X player or enemy.
climb_step_bottom
        DEC    <$19,X                   ; 4FFD 6a8819
        BNE    b1_loc_4FFC              ; 5000 26fa  still stepping down (shared RTS)
        LDU    #col_old_x               ; 5002 ce0b31  collision query: x stays
        LDD    <<4,X                    ; 5005 ec04
        STD    ,U                       ; 5007 edc4
        STD    <<6,U                    ; 5009 ed46
        LDD    <<6,X                    ; 500B ec06  old y
        STD    <<2,U                    ; 500D ed42
        ADDD   #$FFFE                   ; 500F c3fffe  2 nearer to the viewer
        STD    <<8,U                    ; 5012 ed48
        LDD    <<8,X                    ; 5014 ec08  old z
        STD    <<4,U                    ; 5016 ed44
        ADDD   #$FFF8                   ; 5018 c3fff8  8 lower
        STD    <<$0A,U                  ; 501B ed4a
        LDA    <<3,X                    ; 501D a603  facing
        STA    <<$0C,U                  ; 501F a74c
        JSR    far_load_hitbox          ; 5021 bdfe20  probe points, then the map
        JSR    far_col_map_check        ; 5024 bdfb00
        LDD    col_out_y                ; 5027 fc0b50  corrected y and z
        STD    <<6,X                    ; 502A ed06
        LDD    col_out_z                ; 502C fc0b52
        STD    <<8,X                    ; 502F ed08
        JMP    climb_end                ; 5031 7e4fb7

* Climbing phase by direction 0-8 (0 none, 1 up, clockwise): 4 up, 6 right, 5 down, 7 left. Only for an enemy on a fence, not reached (b1:4E03).
climb_phase_by_dir
        FCB    $04,$04,$04,$06,$05,$05,$05,$07,$04 ; 5034

* Look-ahead dx, dz in pixels by direction 0-8 (0 none, 1 up, clockwise). dx is the step itself, the vertical step is 10 (b1:4EC9, 4F14).
climb_steps
        FDB    $0000,$0000              ; 503D  none
        FDB    $0000,$0020              ; 5041  up
        FDB    $0004,$0020              ; 5045
        FDB    $0004,$0000              ; 5049  right
        FDB    $0004,$FFF0              ; 504D
        FDB    $0000,$FFF0              ; 5051  down
        FDB    $FFFC,$FFF0              ; 5055
        FDB    $FFFC,$0000              ; 5059  left
        FDB    $FFFC,$0020              ; 505D

* Enemy state $17: steps out of a broken wall, poses $20 and $21 in turn, 4 times 8 calls, then state 0. Enemies out of a door and the
* boss of mission 2 start with state $57 (b6 set): no poses, only the grace time without look-ahead.
enemy_state17_shake
        LDY    #state17_poses           ; 5061 108e50a5
        LDA    <$1B,X                   ; 5065 a6881b
        BITA   #$40                     ; 5068 8540  b6 of +$1B ends the state early
        BNE    b1_loc_509A              ; 506A 262e  b6: through a door, nothing to climb over
        TSTA                            ; 506C 4d
        BMI    b1_loc_507D              ; 506D 2b0e  started
        JSR    far_state_begin          ; 506F bdfe64  first pose
        LDA    ,Y+                      ; 5072 a6a0
        ORA    <<3,X                    ; 5074 aa03
        STA    <<2,X                    ; 5076 a702
        LDA    #$08                     ; 5078 8608
        STA    <$19,X                   ; 507A a78819
b1_loc_507D
        DEC    <$19,X                   ; 507D 6a8819  calls left in this pose
        BNE    b1_loc_5099              ; 5080 2617
        INC    <$18,X                   ; 5082 6c8818
        LDA    <$18,X                   ; 5085 a68818
        CMPA   #$04                     ; 5088 8104  four poses shown
        BCC    b1_loc_509A              ; 508A 240e
        ANDA   #$01                     ; 508C 8401  $20, $21 in turn
        LDA    A,Y                      ; 508E a6a6
        ORA    <<3,X                    ; 5090 aa03
        STA    <<2,X                    ; 5092 a702
        LDA    #$08                     ; 5094 8608
        STA    <$19,X                   ; 5096 a78819
b1_loc_5099
        RTS                             ; 5099 39
b1_loc_509A
        LDA    #$00                     ; 509A 8600  state 0: starts to think
        STA    <$1B,X                   ; 509C a7881b
        LDA    #$10                     ; 509F 8610  +$53: the wall or door frame it came through must not count as an obstacle
        STA    <$53,X                   ; 50A1 a78853
        RTS                             ; 50A4 39
state17_poses
        FCB    $20,$21                  ; 50A5  climbs through the hole

* Enemy states $13-$15 (mission 3): stand in a side door until a player passes, come 8 steps towards the viewer, then state 0.
* +$1E = step, +$1D = calls. $13 and $14 are used by spawn records; $15 by none.
enemy_state13_walk_in
        LDA    <$1B,X                   ; 50A7 a6881b
        BMI    b1_loc_50B5              ; 50AA 2b09  started
        JSR    far_state_begin          ; 50AC bdfe64
        CLR    <$1E,X                   ; 50AF 6f881e  step 0
        CLR    <$1D,X                   ; 50B2 6f881d
b1_loc_50B5
        LDA    <$1E,X                   ; 50B5 a6881e  b7 of +$1E is lost in the LSLA
        LDY    #walk_in_step_tbl        ; 50B8 108e50bf
        LSLA                            ; 50BC 48
        JMP    [A,Y]                    ; 50BD 6eb6
walk_in_step_tbl
        FDB    walk_in_wait             ; 50BF
        FDB    walk_in_move             ; 50C1

* Step 0: wait for the trigger x of entrance +$4B (0-3 direct, 4-8 as 0-4, higher as 4). The records of the ROM use 4 and 5.
walk_in_wait
        LDA    <$4B,X                   ; 50C3 a6884b
        CMPA   #$04                     ; 50C6 8104  0-3
        BCS    b1_loc_50D2              ; 50C8 2508
        SUBA   #$04                     ; 50CA 8004  4 and up: subtract 4
        CMPA   #$05                     ; 50CC 8105
        BCS    b1_loc_50D2              ; 50CE 2502
        LDA    #$04                     ; 50D0 8604  not reached: no record has an entrance above 8
b1_loc_50D2
        LDY    #walk_in_x_tbl           ; 50D2 108e50f3
        LSLA                            ; 50D6 48
        LDD    A,Y                      ; 50D7 eca6
        CMPD   p1_x                     ; 50D9 10b303a6  trigger below x of player 1
        BCS    b1_loc_50E5              ; 50DD 2506
        CMPD   p2_x                     ; 50DF 10b30404  player 2
        BCC    b1_loc_50F2              ; 50E3 240d  nobody has passed: wait
b1_loc_50E5
        LDA    #$01                     ; 50E5 8601  step 1
        STA    <$1E,X                   ; 50E7 a7881e  the timer +$1D is still 0
        LDA    ,X                       ; 50EA a684  can be hit from now on
        ANDA   #$F0                     ; 50EC 84f0
        ORA    #$C1                     ; 50EE 8ac1  active, in play, movement mode 1
        STA    ,X                       ; 50F0 a784
b1_loc_50F2
        RTS                             ; 50F2 39

* Trigger x by entrance
walk_in_x_tbl
        FDB    $1784,$17D0,$1784,$18CE,$18CE ; 50F3  $1784 for entrance 4, $17D0 for 5

* Step 1: 8 calls straight towards the viewer (-y) with speed $10 = 2 pixels per call, without collision.
walk_in_move
        LDA    <$1E,X                   ; 50FD a6881e
        BMI    b1_loc_5114              ; 5100 2b12  started
        ORA    #$80                     ; 5102 8a80
        STA    <$1E,X                   ; 5104 a7881e
        LDA    #$80                     ; 5107 8680  direction $80 = down
        STA    <<$0D,X                  ; 5109 a70d
        LDA    #$08                     ; 510B 8608  8 calls
        STA    <$1D,X                   ; 510D a7881d
        LDA    #$10                     ; 5110 8610  speed
        STA    <<$0E,X                  ; 5112 a70e
b1_loc_5114
        DEC    <$1D,X                   ; 5114 6a881d
        BNE    b1_loc_5121              ; 5117 2608
        LDA    #$00                     ; 5119 8600  state 0
        STA    <$1B,X                   ; 511B a7881b
        CLR    <$4B,X                   ; 511E 6f884b  entry finished
b1_loc_5121
        JSR    far_object_move          ; 5121 bdfb58  one step, face the target, walking pictures
        JSR    far_enemy_face_target    ; 5124 bdf93c
        JSR    far_walk_animate         ; 5127 bdfc1e
        RTS                             ; 512A 39
