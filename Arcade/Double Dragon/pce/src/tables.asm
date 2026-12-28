; Tables of the fixed arcade ROM ($8000-$FFFF), HuCard bank 1 at $8000. The number behind a line is the arcade address. Words are high byte first.

; difficulty by DSW1 b1-b0 after inversion: 0 = medium (value 1), 1 = hard (2), 2 = easy (0), 3 = hardest (3).
difficulty_tbl:
        .byte $01,$02,$00,$03                  ; 8257  values: 0 easy, 1 medium, 2 hard, 3 hardest

; Spare lives; the switch settings are called one more (2, 3, 4) because the life in play is not counted. $99 = endless.
lives_tbl:
        .byte $01,$02,$03,$99                  ; 827B

; Sound command of the music by mission. The demo uses sound 1.
mission_music_tbl:
        .byte $09,$07,$0A,$0D                  ; 835E

; Palette set by mission. First line: sprites ($4B). Second line: background ($4F), only its first entry is used.
mission_palette_tbl:
        .byte $00,$01,$02,$03                  ; 8362
        .byte $00,$01,$02,$03                  ; 8366

; Erase the text of the scene: message $10 MISSION 1 or $13 MISSION 4, + $80 = erase. Index mission & 1.
intro_erase_msg_tbl:
        .byte $90,$93                          ; 854E

; Message with the bonus by mission: $15 = 3000, $16 = 5000, $17 = 8000 points, $FF = none.
bonus_msg_tbl:
        .byte $15,$16,$17,$FF                  ; 86CC

; Second sound of the stage end by mission (after the bonus), $FF = none.
stage_end_sound_tbl:
        .byte $0E,$0E,$0E,$FF                  ; 86D0

; Index into the score table b0:43BF by mission: 3000, 5000, 8000, none.
bonus_score_tbl:
        .byte $15,$17,$1A,$00                  ; 86D4

; Erase message $0B or $0C, the texts at the score of player 1 / 2 ($80 + message).
prompt_erase_tbl:
        .byte $8B,$8C                          ; 87BB

; player_mask: AND masks to remove player 1 / 2, OR masks to add player 1 / 2 (the second also sets two player game).
player_mask_tbl:
        .byte $FE,$FD                          ; 87BD
        .byte $01,$82                          ; 87BF

; Passes per blink phase: text on 64, off 8. Used by all blinking texts.
blink_time_tbl:
        .byte $40,$08                          ; 882D

; Messages of prompt_blink. 3 per player: GAME OVER, INSERT COIN, PUSH nP. Last line: one player game, PUSH 2P / INSERT COIN.
prompt_msg_tbl:
        .byte $09,$0B,$18                      ; 882F
        .byte $0A,$0C,$19                      ; 8832
        .byte $19,$0C                          ; 8835

; Joystick bits (right, left, up, down) to direction: 0 none, 1 up, 2 up right, 3 right, ... clockwise to 8 up left.
stick_direction_tbl:
        .byte $00,$05,$01,$00,$07,$06,$08,$00,$03,$04,$02,$00,$00,$00,$00,$00 ; 8B94

; By carried weapon code +$21: 0 = heavy, carried over the head: use the pose + $4A; $FF = normal pose.
; Codes: 0 nothing, 1 knife, 2 bat, 3 oil drum, 4 dynamite, 5 box, 6 rock, 7 whip.
weapon_plain_pose_tbl:
        .byte $FF,$FF,$FF,$00,$FF,$00,$00,$FF  ; 8BF0

; By direction 0-8: angle (0 = away from the viewer, $40 = right, $80 = towards the viewer), speed in 1/16 pixel per pass ($0C on the diagonals).
walk_speed_tbl:
        .byte $00,$00                          ; 8C86  centre
        .byte $00,$10                          ; 8C88  up
        .byte $20,$0C                          ; 8C8A  up right
        .byte $40,$10                          ; 8C8C  right
        .byte $60,$0C                          ; 8C8E  down right
        .byte $80,$10                          ; 8C90  down
        .byte $A0,$0C                          ; 8C92  down left
        .byte $C0,$10                          ; 8C94  left
        .byte $E0,$0C                          ; 8C96  up left

; Facing by direction: 0 right, $80 left, $FF unchanged.
walk_facing_tbl:
        .byte $FF,$FF,$00,$00,$00,$FF,$80,$80,$80 ; 8C98

; Walking substate by direction: 1 = away from the viewer (up, up right, up left), 0 = all others.
walk_substate_dir_tbl:
        .byte $00,$01,$01,$00,$00,$00,$00,$00,$01 ; 8E32

; Climbing substate by direction: 2 up, 3 down, 6 right, 7 left.
climb_substate_dir_tbl:
        .byte $02,$02,$02,$06,$03,$03,$03,$07,$02 ; 8E3B

; First walking pose by direction: 0 = away from the viewer, 4 = side or toward the viewer.
walk_pose_tbl:
        .byte $00,$00,$00,$04,$04,$04,$04,$04,$00 ; 8E4A

; Offset by the state of the target 0-3
attack_offset_tbl:
        .byte $00,$00,$00,$18                  ; 8EF7

; Attack table by weapon code +$21. Format of a line: attack number without / with a sideways direction, then the variant for both.
; Lines = buttons 1, 2, 1+2, 3, 1+3, 2+3; first six lines normal, next six for a dazed target. $FF = none.
; Both columns are equal in all lines, so the direction makes no difference.
attack_tbls:
        .dbyt attack_tbl_unarmed         ; 8EFB
        .dbyt attack_tbl_weapon_1_4      ; 8EFD
        .dbyt attack_tbl_weapon_2_7      ; 8EFF
        .dbyt attack_tbl_weapon_3_5_6    ; 8F01
        .dbyt attack_tbl_weapon_1_4      ; 8F03
        .dbyt attack_tbl_weapon_3_5_6    ; 8F05
        .dbyt attack_tbl_weapon_3_5_6    ; 8F07
        .dbyt attack_tbl_weapon_2_7      ; 8F09

; Weapon code 0: nothing in the hands.
attack_tbl_unarmed:
        .byte $01,$01,$06,$06                  ; 8F0B  button 1: strike, poses $1E/$1F
        .byte $02,$02,$00,$00                  ; 8F0F  button 2: jump, becomes a jump kick with 1 or 3
        .byte $06,$06,$05,$05                  ; 8F13  1+2: jump that turns around
        .byte $00,$00,$00,$00                  ; 8F17  button 3: strike with alternating arms
        .byte $FF,$FF,$00,$00                  ; 8F1B  1+3: nothing
        .byte $05,$05,$00,$00                  ; 8F1F  2+3: strike, poses $1C/$1D
        .byte $08,$08,$00,$00                  ; 8F23  dazed target, button 1: strike that ends facing the other way
        .byte $02,$02,$00,$00                  ; 8F27
        .byte $06,$06,$00,$00                  ; 8F2B
        .byte $07,$07,$00,$00                  ; 8F2F  dazed target, button 3: strike, poses $2C-$2E
        .byte $FF,$FF,$00,$00                  ; 8F33
        .byte $05,$05,$00,$00                  ; 8F37

; Weapon codes 1 (knife) and 4 (dynamite): button 3 throws.
attack_tbl_weapon_1_4:
        .byte $01,$01,$00,$00                  ; 8F3B
        .byte $02,$02,$00,$00                  ; 8F3F
        .byte $06,$06,$00,$00                  ; 8F43
        .byte $0C,$0C,$00,$00                  ; 8F47  button 3: throw forwards
        .byte $FF,$FF,$00,$00                  ; 8F4B
        .byte $0D,$0D,$00,$00                  ; 8F4F  2+3: turn around and throw
        .byte $08,$08,$00,$00                  ; 8F53
        .byte $02,$02,$00,$00                  ; 8F57
        .byte $06,$06,$00,$00                  ; 8F5B
        .byte $0C,$0C,$00,$00                  ; 8F5F  dazed target: throw as well
        .byte $FF,$FF,$00,$00                  ; 8F63
        .byte $0D,$0D,$00,$00                  ; 8F67

; Weapon codes 2 (bat) and 7 (whip): button 3 swings.
attack_tbl_weapon_2_7:
        .byte $01,$01,$00,$00                  ; 8F6B
        .byte $02,$02,$00,$00                  ; 8F6F
        .byte $06,$06,$00,$00                  ; 8F73
        .byte $0E,$0E,$00,$00                  ; 8F77  button 3: swing
        .byte $FF,$FF,$00,$00                  ; 8F7B
        .byte $0F,$0F,$00,$00                  ; 8F7F  2+3: turn around and swing
        .byte $08,$08,$00,$00                  ; 8F83
        .byte $02,$02,$00,$00                  ; 8F87
        .byte $06,$06,$00,$00                  ; 8F8B
        .byte $0E,$0E,$00,$00                  ; 8F8F
        .byte $FF,$FF,$00,$00                  ; 8F93
        .byte $0F,$0F,$00,$00                  ; 8F97

; Weapon codes 3 (drum), 5 (box) and 6 (rock), carried over the head: only hurl.
attack_tbl_weapon_3_5_6:
        .byte $10,$10,$00,$00                  ; 8F9B  button 1: hurl
        .byte $FF,$FF,$00,$00                  ; 8F9F
        .byte $FF,$FF,$00,$00                  ; 8FA3
        .byte $10,$10,$00,$00                  ; 8FA7  button 3: hurl
        .byte $FF,$FF,$00,$00                  ; 8FAB
        .byte $11,$11,$00,$00                  ; 8FAF  2+3: turn around and hurl
        .byte $10,$10,$00,$00                  ; 8FB3
        .byte $FF,$FF,$00,$00                  ; 8FB7
        .byte $FF,$FF,$00,$00                  ; 8FBB
        .byte $10,$10,$00,$00                  ; 8FBF
        .byte $FF,$FF,$00,$00                  ; 8FC3
        .byte $11,$11,$00,$00                  ; 8FC7

; Probe record for each pose 0-$7F. Only the falling, lying and pose $22-$26 records differ from the default.
probe_ptr_tbl:
        .dbyt probe_records              ; 903E  pose 0
        .dbyt probe_records              ; 9040
        .dbyt probe_records              ; 9042
        .dbyt probe_records              ; 9044
        .dbyt probe_records              ; 9046
        .dbyt probe_records              ; 9048
        .dbyt probe_records              ; 904A
        .dbyt probe_records              ; 904C
        .dbyt probe_records              ; 904E
        .dbyt probe_records              ; 9050
        .dbyt probe_rec_1                ; 9052  poses $0A and $0B: falling forward
        .dbyt probe_rec_1                ; 9054
        .dbyt probe_rec_2                ; 9056  poses $0C and $0D: falling backward
        .dbyt probe_rec_2                ; 9058
        .dbyt probe_rec_3                ; 905A  pose $0E: lying
        .dbyt probe_records              ; 905C
        .dbyt probe_records              ; 905E
        .dbyt probe_records              ; 9060
        .dbyt probe_records              ; 9062
        .dbyt probe_records              ; 9064
        .dbyt probe_records              ; 9066
        .dbyt probe_records              ; 9068
        .dbyt probe_records              ; 906A
        .dbyt probe_records              ; 906C
        .dbyt probe_records              ; 906E
        .dbyt probe_records              ; 9070
        .dbyt probe_records              ; 9072
        .dbyt probe_records              ; 9074
        .dbyt probe_records              ; 9076
        .dbyt probe_records              ; 9078
        .dbyt probe_records              ; 907A
        .dbyt probe_records              ; 907C
        .dbyt probe_records              ; 907E
        .dbyt probe_records              ; 9080
        .dbyt probe_rec_4                ; 9082  poses $22-$25
        .dbyt probe_rec_4                ; 9084
        .dbyt probe_rec_4                ; 9086
        .dbyt probe_rec_4                ; 9088
        .dbyt probe_rec_5                ; 908A  pose $26
        .dbyt probe_records              ; 908C
        .dbyt probe_records              ; 908E
        .dbyt probe_records              ; 9090
        .dbyt probe_records              ; 9092
        .dbyt probe_records              ; 9094
        .dbyt probe_records              ; 9096
        .dbyt probe_records              ; 9098
        .dbyt probe_records              ; 909A
        .dbyt probe_records              ; 909C
        .dbyt probe_records              ; 909E
        .dbyt probe_records              ; 90A0
        .dbyt probe_records              ; 90A2
        .dbyt probe_records              ; 90A4
        .dbyt probe_records              ; 90A6
        .dbyt probe_rec_2                ; 90A8  pose $35: thrown out of a hold
        .dbyt probe_records              ; 90AA
        .dbyt probe_records              ; 90AC
        .dbyt probe_records              ; 90AE
        .dbyt probe_records              ; 90B0
        .dbyt probe_records              ; 90B2
        .dbyt probe_records              ; 90B4
        .dbyt probe_records              ; 90B6
        .dbyt probe_records              ; 90B8
        .dbyt probe_records              ; 90BA
        .dbyt probe_records              ; 90BC
        .dbyt probe_records              ; 90BE
        .dbyt probe_records              ; 90C0
        .dbyt probe_records              ; 90C2
        .dbyt probe_records              ; 90C4
        .dbyt probe_records              ; 90C6
        .dbyt probe_records              ; 90C8
        .dbyt probe_records              ; 90CA
        .dbyt probe_records              ; 90CC
        .dbyt probe_records              ; 90CE
        .dbyt probe_records              ; 90D0
        .dbyt probe_records              ; 90D2
        .dbyt probe_records              ; 90D4
        .dbyt probe_records              ; 90D6
        .dbyt probe_records              ; 90D8
        .dbyt probe_records              ; 90DA
        .dbyt probe_records              ; 90DC
        .dbyt probe_records              ; 90DE
        .dbyt probe_records              ; 90E0
        .dbyt probe_records              ; 90E2
        .dbyt probe_records              ; 90E4
        .dbyt probe_records              ; 90E6
        .dbyt probe_records              ; 90E8
        .dbyt probe_records              ; 90EA
        .dbyt probe_records              ; 90EC
        .dbyt probe_records              ; 90EE
        .dbyt probe_records              ; 90F0
        .dbyt probe_records              ; 90F2
        .dbyt probe_records              ; 90F4
        .dbyt probe_records              ; 90F6
        .dbyt probe_records              ; 90F8
        .dbyt probe_records              ; 90FA
        .dbyt probe_records              ; 90FC
        .dbyt probe_records              ; 90FE
        .dbyt probe_records              ; 9100
        .dbyt probe_records              ; 9102
        .dbyt probe_records              ; 9104
        .dbyt probe_records              ; 9106
        .dbyt probe_records              ; 9108
        .dbyt probe_records              ; 910A
        .dbyt probe_records              ; 910C
        .dbyt probe_records              ; 910E
        .dbyt probe_records              ; 9110
        .dbyt probe_records              ; 9112
        .dbyt probe_records              ; 9114
        .dbyt probe_records              ; 9116
        .dbyt probe_records              ; 9118
        .dbyt probe_records              ; 911A
        .dbyt probe_records              ; 911C
        .dbyt probe_records              ; 911E
        .dbyt probe_records              ; 9120
        .dbyt probe_records              ; 9122
        .dbyt probe_records              ; 9124
        .dbyt probe_records              ; 9126
        .dbyt probe_records              ; 9128
        .dbyt probe_records              ; 912A
        .dbyt probe_records              ; 912C
        .dbyt probe_records              ; 912E
        .dbyt probe_records              ; 9130
        .dbyt probe_records              ; 9132
        .dbyt probe_records              ; 9134
        .dbyt probe_records              ; 9136
        .dbyt probe_records              ; 9138
        .dbyt probe_records              ; 913A
        .dbyt probe_records              ; 913C

; 6 records of 4 points x 3 signed bytes; the first is a sideways offset, mirrored by facing at b4:4030
probe_records:
        .byte $01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 913E  default: point 1 one pixel ahead, the others at the feet
probe_rec_1:
        .byte $E4,$00,$00,$F0,$00,$00,$E8,$00,$00,$00,$00,$00 ; 914A  poses $0A and $0B
probe_rec_2:
        .byte $10,$00,$00,$04,$00,$00,$14,$00,$00,$00,$00,$00 ; 9156  poses $0C, $0D and $35
probe_rec_3:
        .byte $10,$00,$00,$14,$00,$00,$0C,$00,$00,$00,$00,$00 ; 9162  pose $0E
probe_rec_4:
        .byte $00,$00,$28,$00,$00,$01,$00,$00,$00,$00,$00,$00 ; 916E  poses $22-$25
probe_rec_5:
        .byte $00,$00,$01,$00,$00,$01,$00,$00,$00,$00,$00,$00 ; 917A  pose $26

; Turn while lying: value EORed into the facing, index = reaction +$22 (0 and 1 = hit from the front, from behind, 6 and 7 = thrown)
lying_facing_flip:
        .byte $80,$00,$80,$80,$00,$80,$00,$00  ; 925A  0, 2, 3 and 5 turn round, 1, 4, 6 and 7 do not

; Calls on the ground on top of the base, index = energy / 16: the weaker, the longer
lying_time_tbl:
        .byte $18,$10,$08,$03,$03,$03,$03,$03  ; 9262  less than $10 energy: $18 calls

; Poses while the victim breaks free, rows for victim type 2 and 3; only the first two of each row are shown
break_free_poses:
        .byte $58,$59,$59,$59                  ; 93CC  type 2
        .byte $63,$64,$64,$64                  ; 93D0  type 3

; Poses of a hold (holder and victim in one picture), 3 for each pairing number of hold_pairing; 8 calls each, the last one stays
hold_poses:
        .byte $66,$67,$54                      ; 93D4  pairing 0: two players
        .byte $77,$78,$54                      ; 93D7  pairing 1: player holds type 3
        .byte $68,$69,$53                      ; 93DA  pairing 2: player holds any other enemy
        .byte $79,$7A,$68                      ; 93DD  pairing 3: type 3 holds somebody
        .byte $7F,$7F,$7F                      ; 93E0  pairing 4: other holders use no picture of their own here
        .byte $5D,$5E,$53                      ; 93E3  pairing 5: player holds type 2

; facing asked for by stick direction 0-8, $FF = none
stick_facing_tbl:
        .byte $FF,$FF,$FF,$00,$FF,$FF,$FF,$80,$FF ; 93E6  0 = right, $80 = left

; Two sets of 3 pairs: pose, calls. Poses $13 and $16 are the ones that hit (b0:70A1, b0:713B)
attack_alternating_seq:
        .byte $12,$03,$13,$03,$14,$03          ; 94B5  b2 of +$15 clear
        .byte $15,$03,$16,$03,$11,$03          ; 94BB  b2 of +$15 set

; Pairs: pose, calls
attack_strike_1e_seq:
        .byte $1E,$05                          ; 9506
        .byte $1F,$05                          ; 9508

; Poses of the jump, index = b3-b0 of +$18: 0 crouching, 1 and 2 flying, 3 kick, 4 not used
attack_jump_poses:
        .byte $17,$18,$18,$19,$18              ; 95C6  $17 crouch, $18 flight, $19 kick

; Pairs: pose, calls
attack_strike_36_seq:
        .byte $36,$04                          ; 9606
        .byte $37,$08                          ; 9608

; Pairs: pose, calls
attack_strike_1c_seq:
        .byte $1C,$05                          ; 9651
        .byte $1D,$09                          ; 9653

; Pairs: pose, calls. Poses $36, $37 and $2A hit; the last one looks the other way
attack_jump_turn_seq:
        .byte $17,$02                          ; 96BC  crouch
        .byte $18,$02                          ; 96BE
        .byte $36,$06                          ; 96C0  kick
        .byte $37,$06                          ; 96C2
        .byte $2A,$06                          ; 96C4

; Pairs: pose, calls
attack_strike_2c_seq:
        .byte $2C,$02                          ; 9701
        .byte $2D,$02                          ; 9703
        .byte $2E,$04                          ; 9705

; Pairs: pose (EORed with the facing), calls
attack_strike_turn_seq:
        .byte $38,$03                          ; 9748
        .byte $39,$03                          ; 974A
        .byte $3A,$03                          ; 974C
        .byte $3B,$03                          ; 974E
        .byte $3C,$03                          ; 9750
        .byte $80,$03                          ; 9752  pose 0 = walking, already turned

; Poses of the kick
attack_kick_item_poses:
        .byte $20,$21                          ; 97BC

; 0 = can be kicked, index = item kind 0-$0E: kinds 0, 3 and 4, the heavy items that lie on the floor
item_kickable_tbl:
        .byte $00,$FF,$FF,$00,$00,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 97BE  kind 0: heavy item

; Pairs: pose, calls
attack_strike_1a_seq:
        .byte $1A,$05                          ; 9808
        .byte $1B,$08                          ; 980A

; Poses, index = step; the sixth is not used
attack_throw_item_poses:
        .byte $2F,$30,$31,$32,$33,$33          ; 9904  $32 = the arm is stretched

; Pairs: pose, calls (one more for a player)
attack_swing_seq:
        .byte $43,$02                          ; 99B6
        .byte $44,$02                          ; 99B8
        .byte $45,$02                          ; 99BA
        .byte $46,$04                          ; 99BC

; Sound of the thrower by object type 0-7, $FF = none
hurl_sound_tbl:
        .byte $86,$86,$FF,$FF,$98,$98,$98,$98  ; 9A54  players $86, types 2 and 3 none, types 4-7 $98

; 3 poses for each pairing number of hold_pairing; $34 = after the throw
hold_throw_poses:
        .byte $57,$58,$34                      ; 9B06  0: two players
        .byte $57,$58,$34                      ; 9B09  1: player throws type 3
        .byte $56,$57,$34                      ; 9B0C  2: player throws any other enemy
        .byte $6B,$6C,$34                      ; 9B0F  3: type 3 throws somebody
        .byte $7F,$7F,$7F                      ; 9B12  4: not used
        .byte $56,$57,$34                      ; 9B15  5: player throws type 2

; 2 poses for each pairing number of hold_pairing
hold_hit_poses:
        .byte $55,$56                          ; 9BDD  0: two players
        .byte $55,$56                          ; 9BDF  1: player and type 3
        .byte $54,$55                          ; 9BE1  2: player and any other enemy
        .byte $69,$6A                          ; 9BE3  3: type 3 as holder
        .byte $7F,$7F                          ; 9BE5  4: not used
        .byte $54,$55                          ; 9BE7  5: player and type 2

; Code of an older version (LDA #0 / STA $1B,X / RTS = state 0), no path leads here
        .byte $86,$00,$A7,$88,$1B,$39          ; 9BE9

; Recoil poses, index = b3 of +$15
hit_poses:
        .byte $08,$09                          ; 9C57

; Hits in +$25 that make the object dazed, the same for all; index = type (from $22 on: type - $17)
hits_to_dazed_tbl:
        .byte $03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03 ; 9C59  types 0-$0A, $22, $23

; Attack number after getting up, $FF = none; index = type (from $22 on: type - $17). Numbers of the attack table of that type.
get_up_attack_tbl:
        .byte $FF,$FF,$FF,$03,$FF,$FF,$FF,$FF,$01,$05,$FF,$01,$05 ; 9DBF  only types 3, 8, 9, $22 and $23 have one

; Chance to attack after getting up: 8 random entries for each mission, 0 = attack
get_up_attack_chance:
        .byte $00,$00,$00,$00,$FF,$FF,$FF,$FF  ; 9DCC  mission 1: 4 of 8
        .byte $00,$00,$00,$FF,$FF,$FF,$FF,$FF  ; 9DD4  mission 2: 3 of 8
        .byte $00,$00,$FF,$FF,$FF,$FF,$FF,$FF  ; 9DDC  mission 3: 2 of 8
        .byte $00,$FF,$FF,$FF,$FF,$FF,$FF,$FF  ; 9DE4  mission 4: 1 of 8, so it gets easier

; Weapon code for +$21, index = item kind 0-$0E; 0 = cannot be carried
item_carry_code_tbl:
        .byte $03,$00,$00,$06,$05,$04,$01,$02,$00,$00,$00,$00,$00,$00,$07 ; 9E78  kinds 0, 3 and 4 = heavy items: 3, 6, 5; kind 5 (explodes) = 4; kind 6 (thrown) = 1; kind 7 = 2; kind $0E = 7

; facing that looks at the other player: he is to the left ($80) / to the right ($00)
held_kick_facing_tbl:
        .byte $80,$00                          ; A0FF

; Pictures of the pair "holder + held object", first index = pair from $9F5B:
; 0 = player held by a player, 1 = player held by type 3, 2 = player held by another enemy, 3 = held type 3, 4 = another held enemy.
; Pair 5 (player held by type 2) has no row in these tables; type 2 has no hold attack.
held_struggle_pose_tbl:
        .byte $5A,$5A,$5B,$6E,$59              ; A278

; phase 0, 2 pictures per pair
held_grabbed_pose_tbl:
        .byte $59,$5A                          ; A27D
        .byte $59,$5A                          ; A27F
        .byte $5A,$5B                          ; A281
        .byte $6D,$6E                          ; A283
        .byte $58,$59                          ; A285

; phase 2, 3 pictures per pair; $7F = invisible (enemies other than type 3 never break free)
held_break_free_pose_tbl:
        .byte $60,$61,$62                      ; A287
        .byte $60,$61,$62                      ; A28A
        .byte $5F,$60,$61                      ; A28D
        .byte $74,$75,$76                      ; A290
        .byte $7F,$7F,$7F                      ; A293

; phase 3, 3 pictures per pair; the third one is the struggle picture
held_kick_pose_tbl:
        .byte $5B,$5C,$5A                      ; A296
        .byte $5B,$5C,$5A                      ; A299
        .byte $62,$63,$5B                      ; A29C
        .byte $6F,$70,$6E                      ; A29F
        .byte $7F,$7F,$59                      ; A2A2

; hit while held, 4 pictures per pair: reaction 0 with left / right hand, reaction 1 with left / right hand
held_hit_pose_tbl:
        .byte $5E,$5D,$5F,$5F                  ; A2A5
        .byte $5E,$5D,$5F,$5F                  ; A2A9
        .byte $65,$64,$66,$66                  ; A2AD
        .byte $72,$71,$73,$73                  ; A2B1
        .byte $5D,$5C,$5E,$5E                  ; A2B5

; phase 4, 2 pictures per pair; not used, see $A18D
held_release_pose_tbl:
        .byte $59,$59                          ; A2B9
        .byte $59,$59                          ; A2BB
        .byte $5A,$5A                          ; A2BD
        .byte $6D,$6D                          ; A2BF
        .byte $58,$58                          ; A2C1

; step 0 = pose $0C (face down), then invisible
obj_fall_out_pose_tbl:
        .byte $0C,$7F,$7F                      ; A38D

; number of the start speed in b0:482E by mission: 7 = no X speed, $0E = X speed +1.5; both gravity $0050
obj_fall_out_speed_tbl:
        .byte $07,$0E,$07,$07                  ; A390

; sound number by type 0-$0C (0 and 1 = player), after folding $22 and $23 down to $0B and $0C
obj_fall_out_sound_tbl:
        .byte $97,$97,$88,$88,$88,$88,$88,$88,$88,$88,$91,$88,$88 ; A394

; pose, frames: bend down, grip, lift
obj_lift_item_tbl:
        .byte $47,$04                          ; A478
        .byte $48,$04                          ; A47A
        .byte $49,$04                          ; A47C

; pictures of type $16, $7F = invisible
obj_removed_pose_tbl:
        .byte $00,$01,$02,$00,$7F,$7F,$7F      ; A4FD

; hits needed by type, the same for all
obj_hits_to_fall_tbl:
        .byte $05,$05,$05,$05,$05,$05,$05,$05,$05,$05,$05,$05,$05 ; A562

; X speed, height speed, gravity (1/256 pixel per frame); rows: right, left, straight down
obj_airborne_speed_tbl:
        .byte $01,$80,$00,$00,$00,$80          ; A5F4  right: 1.5 pixels per frame
        .byte $FE,$80,$00,$00,$00,$80          ; A5FA  left
        .byte $00,$00,$00,$80,$00,$80          ; A600  down: starts 0.5 pixel upwards

; direction code by heading / 32, from up clockwise: 0 right, 1 left, 2 straight. Up counts as right
obj_airborne_dir_tbl:
        .byte $00,$00,$00,$02,$02,$02,$01,$01  ; A606

; jump in depth (pixels) by heading / 32: up +16, down -16
obj_airborne_depth_tbl:
        .byte $00,$10,$00,$10,$00,$00,$FF,$F0  ; A60E
        .byte $FF,$F0,$FF,$F0,$00,$00,$00,$10  ; A616

; pose, frames: two pictures of the short fall, then the long fall; the last one stays
obj_airborne_anim_tbl:
        .byte $17,$04                          ; A6C0  short fall, legs down
        .byte $18,$0A                          ; A6C2
        .byte $0C,$04                          ; A6C4  long fall, face down
        .byte $0D,$04                          ; A6C6
        .byte $0D,$04                          ; A6C8

; 0 = item kind (0-4) that knocks the falling player down
obj_airborne_item_tbl:
        .byte $00,$FF,$FF,$00,$00              ; A6CA

; One record of 11 bytes per reaction 0-7:
; +0 picture before lift-off, +1 to +3 height thresholds, +4 to +6 pictures for these, +7 raise in pixels (used twice), +8 facing change,
; +9 frames before lift-off, +10 start speed (b0:482E). Pictures $0A/$0B = on the back, $0C/$0D = on the face, $80 = mirrored
obj_knocked_def_tbl:
        .byte $0A,$0A,$00,$00,$0A,$0B,$0B,$10,$00,$04,$00 ; A84C  0 thrown backwards
        .byte $0C,$0C,$00,$00,$0C,$0D,$0D,$10,$00,$04,$01 ; A857  1 thrown forwards
        .byte $8A,$0A,$00,$00,$8A,$8B,$8B,$10,$00,$04,$02 ; A862  2 straight, mirrored; not used
        .byte $8C,$0C,$00,$00,$8C,$8D,$8D,$10,$00,$04,$03 ; A86D  3 high, mirrored; not used
        .byte $0C,$0C,$00,$00,$0C,$0D,$0D,$10,$00,$04,$01 ; A878  4 as 1
        .byte $0A,$0A,$00,$00,$0A,$0B,$0B,$10,$00,$04,$00 ; A883  5 as 0
        .byte $35,$06,$00,$00,$35,$8B,$8B,$20,$00,$04,$06 ; A88E  6 out of a hold: X speed 3.0 against the facing
        .byte $35,$06,$00,$00,$35,$8B,$8B,$28,$00,$04,$06 ; A899  7 the same, 8 pixels higher

; Attack tables by type 2-$0A, then $22 and $23. The numbers are chosen by b5:4257 (tables b5:4513-$4DB2) and a few direct writers
enemy_attack_types:
        .dbyt enemy_attacks_type2        ; A908  type 2, last boss (machine gun)
        .dbyt enemy_attacks_type3        ; A90A  type 3, boss of mission 2
        .dbyt enemy_attacks_type4        ; A90C  type 4, the big ones up to 7
        .dbyt enemy_attacks_type5        ; A90E
        .dbyt enemy_attacks_type6        ; A910
        .dbyt enemy_attacks_type7        ; A912  type 7, boss of mission 1
        .dbyt enemy_attacks_type8        ; A914
        .dbyt enemy_attacks_type9        ; A916
        .dbyt enemy_attacks_type10       ; A918  type $0A, only made by direct writers
        .dbyt enemy_attacks_type8        ; A91A  type $22
        .dbyt enemy_attacks_type9        ; A91C  type $23

; picture by step, one row per hand; the last one of the second row is $11
enemy_punch_pose_tbl:
        .byte $12,$13,$14                      ; AA6F
        .byte $15,$16,$11                      ; AA72

; pointers to frames per picture, by mission
enemy_punch_time_ptrs:
        .dbyt enemy_punch_time_m1        ; AA75
        .dbyt enemy_punch_time_m2        ; AA77
        .dbyt enemy_punch_time_m3        ; AA79
        .dbyt enemy_punch_time_m4        ; AA7B

; frames per picture by type 2-$0A, $22, $23, mission 1
enemy_punch_time_m1:
        .byte $02,$02,$02,$02,$02,$02,$04,$03,$04,$04,$03 ; AA7D
enemy_punch_time_m2:
        .byte $02,$02,$02,$02,$02,$02,$03,$03,$03,$03,$03 ; AA88  mission 2
enemy_punch_time_m3:
        .byte $02,$02,$02,$02,$02,$02,$03,$03,$03,$03,$03 ; AA93  mission 3
enemy_punch_time_m4:
        .byte $02,$02,$02,$02,$02,$02,$03,$03,$03,$03,$03 ; AA9E  mission 4, all equal but for types 8, $0A and $22 in mission 1

; dead code: LDA #$00 / STA $1B,X / RTS
        .byte $86,$00,$A7,$88,$1B,$39          ; AAA9

; by state of the player: 0 = can be grabbed: 0, 2 reeling, 3 dazed, 9 holding somebody
enemy_grab_behind_ok_tbl:
        .byte $00,$FF,$00,$00,$FF,$FF,$FF,$FF,$FF,$00,$FF ; AB76

; by state of the player 0-3: 0 = can be grabbed; reeling (2) cannot
enemy_grab_front_ok_tbl:
        .byte $00,$00,$FF,$00                  ; AC0E

; picture, frames
enemy_jump_anim_tbl:
        .byte $17,$08                          ; ACB7
        .byte $18,$08                          ; ACB9
        .byte $18,$08                          ; ACBB
        .byte $18,$08                          ; ACBD

; picture, frames: take-off, then the kick
enemy_jump_kick_anim_tbl:
        .byte $17,$02                          ; AD5A
        .byte $18,$02                          ; AD5C
        .byte $19,$08                          ; AD5E
        .byte $19,$08                          ; AD60

; picture, frames
enemy_throw_anim_tbl:
        .byte $34,$04                          ; AE0B
        .byte $35,$04                          ; AE0D
        .byte $36,$04                          ; AE0F
        .byte $37,$04                          ; AE11

; pose by step
obj_attack_item_7_pose_tbl:
        .byte $30,$31,$32,$33                  ; AE73

; frames per picture by mission
obj_attack_item_7_time_tbl:
        .byte $02,$02,$02,$03                  ; AE77

; pose by step
enemy_big_attack3_pose_tbl:
        .byte $2C,$2D,$2E                      ; AECB

; frames per picture, one row per mission
enemy_big_attack3_time_tbl:
        .byte $04,$04,$06                      ; AECE
        .byte $03,$03,$05                      ; AED1
        .byte $02,$02,$04                      ; AED4
        .byte $02,$02,$04                      ; AED7

; text by mission: MISSION 2, MISSION 3, MISSION 4, INVADE THE ENEMYS BASE
stage_end_text_tbl:
        .byte $11                              ; AF48  MISSION 2
        .byte $12                              ; AF49  MISSION 3
        .byte $13                              ; AF4A  MISSION 4
        .byte $1A                              ; AF4B  INVADE THE ENEMYS BASE.

; Unused RTS behind the jump
exit_m2_rts:
        .byte $39                              ; B006  RTS, never reached

; mission 2: step table per section (0, 1), used by the indirect jump at $B004
exit_m2_tbl:
        .dbyt exit_m2_s0_steps           ; B007  section 0: steps $AF16, $AF16, $AF22, $AF4C
        .dbyt exit_m2_s1_steps           ; B009  section 1: steps $B017, $B039

; 6 bytes per mission, index exit step: $FF = move without collision (only mission 2 step 1)
exit_free_move_tbl:
        .byte $00,$00,$00,$00,$00,$00          ; B289
        .byte $00,$00,$00,$00,$00,$00          ; B28F
        .byte $00,$FF,$00,$00,$00,$00          ; B295  mission 2, step 1: through the back of the bridge and through the gate
        .byte $00,$00,$00,$00,$00,$00          ; B29B
        .byte $00,$00,$00,$00,$00,$00          ; B2A1

; Target lists by mission and player; the index is computed at $B1B1
exit_target_tbl:
        .dbyt exit_target_m0_p1          ; B2A7  mission 0, player 1
        .dbyt exit_target_m0_p2          ; B2A9  mission 0, player 2
        .dbyt exit_target_m1_p1          ; B2AB  mission 1
        .dbyt exit_target_m1_p2          ; B2AD
        .dbyt exit_target_m2_s1_p1       ; B2AF  mission 2, section 1
        .dbyt exit_target_m2_s1_p2       ; B2B1
        .dbyt exit_target_m3_2p_p1       ; B2B3  mission 3, both players
        .dbyt exit_target_m3_2p_p2       ; B2B5
        .dbyt exit_target_m3_1p_p1       ; B2B7  mission 3, one player
        .dbyt exit_target_m3_1p_p2       ; B2B9
        .dbyt exit_target_m2_s0_p1       ; B2BB  mission 2, section 0
        .dbyt exit_target_m2_s0_p2       ; B2BD

; Target record: picture sequence, axis (0 = X, 1 = Y), target word; one record per exit step
exit_target_m0_p1:
        .byte $00,$01,$01,$0D                  ; B2BF  step 0: to the depth $10D
        .byte $00,$00,$04,$C0                  ; B2C3  step 1: X $4C0
        .byte $00,$00,$05,$40                  ; B2C7  step 2: X $540
exit_target_m0_p2:
        .byte $00,$01,$01,$0D                  ; B2CB
        .byte $00,$00,$04,$D0                  ; B2CF
        .byte $00,$00,$05,$60                  ; B2D3
exit_target_m1_p1:
        .byte $00,$01,$01,$0B                  ; B2D7  step 0: depth $10B
        .byte $00,$00,$08,$41                  ; B2DB  step 1: X $841, the lift
        .byte $00,$01,$00,$EE                  ; B2DF  step 2: depth $EE, onto the lift
        .byte $00,$00,$00,$00                  ; B2E3  step 3: riding, no walk
        .byte $00,$01,$00,$A0                  ; B2E7  step 4: depth $A0, off the lift
        .byte $00,$00,$08,$98                  ; B2EB  step 5: X $898
exit_target_m1_p2:
        .byte $00,$01,$01,$0B                  ; B2EF
        .byte $00,$00,$08,$53                  ; B2F3
        .byte $00,$01,$00,$EE                  ; B2F7
        .byte $00,$00,$00,$00                  ; B2FB
        .byte $00,$01,$00,$A0                  ; B2FF
        .byte $00,$00,$08,$B0                  ; B303
exit_target_m2_s1_p1:
        .byte $01,$00,$13,$B7                  ; B307  step 0: X $13B7, in front of the gate
        .byte $01,$01,$01,$30                  ; B30B  step 1: depth $130, through the gate
exit_target_m2_s1_p2:
        .byte $01,$00,$13,$D7                  ; B30F
        .byte $01,$01,$01,$30                  ; B313
exit_target_m3_2p_p1:
        .byte $00,$00,$1A,$B8                  ; B317  step 0: X $1AB8
        .byte $00,$01,$00,$65                  ; B31B  step 1: depth $65
exit_target_m3_2p_p2:
        .byte $00,$00,$1A,$FA                  ; B31F
        .byte $00,$01,$00,$65                  ; B323
exit_target_m3_1p_p1:
        .byte $00,$00,$1A,$D4                  ; B327  step 0: X $1AD4, the middle
        .byte $00,$01,$00,$77                  ; B32B  step 1: depth $77
exit_target_m3_1p_p2:
        .byte $00,$00,$1A,$D4                  ; B32F
        .byte $00,$01,$00,$77                  ; B333
exit_target_m2_s0_p1:
        .byte $00,$00,$10,$BA                  ; B337  step 0: past X $10BA
        .byte $00,$01,$00,$D9                  ; B33B  step 1: depth $D9, without collision
        .byte $00,$00,$11,$22                  ; B33F  step 2: X $1122
        .byte $00,$00,$11,$46                  ; B343  step 3: X $1146
exit_target_m2_s0_p2:
        .byte $00,$00,$10,$A6                  ; B347
        .byte $00,$01,$00,$C7                  ; B34B
        .byte $00,$00,$11,$22                  ; B34F
        .byte $00,$00,$11,$3A                  ; B353

; message number for mission 0 / 3 (index mission & 1)
intro_message_tbl:
        .byte $10,$13                          ; B404

; Y limit, X target of player 1, X target of player 2; rows for mission 0 and mission 3
intro_walk_limits:
        .byte $01,$20,$00,$60,$00,$80          ; B406  mission 0
        .byte $00,$1F,$15,$60,$15,$80          ; B40C  mission 3
        .byte $00,$00,$00,$00                  ; B4D5
        .byte $00,$00                          ; B5D2
        .byte $00,$00,$00,$00                  ; B5D8

; Poses of the punch: $AC, $AD, $AE, then standing; b7 = mirrored
intro_attacker_punch_pose:
        .byte $AC,$AD,$AE,$84,$84,$84,$84,$84  ; B65C

; frames per pose
intro_attacker_punch_time:
        .byte $08,$08,$08,$FF,$FF,$FF,$FF,$FF  ; B664

; One row per follower: X word, depth word, type
intro_follower_tbl:
        .byte $00,$B8,$01,$24,$03              ; B6BB
        .byte $00,$C8,$01,$18,$09              ; B6C0
        .byte $00,$E0,$01,$30,$02              ; B6C5
item0_ejected_pose:
        .byte $01,$03,$0B,$0B                  ; BDE1

; updates per pose
item0_ejected_time:
        .byte $04,$04,$FF,$FF                  ; BDE5
item0_thrown_pose:
        .byte $01,$03,$0B,$0B                  ; BE0C
item0_thrown_time:
        .byte $04,$04,$FF,$FF                  ; BE10

; only the first three are used
item0_slide_pose:
        .byte $05,$06,$08,$86                  ; BE56
item0_rebound_pose:
        .byte $0B,$0F,$0C,$0D,$09,$09          ; BE7D
item0_rebound_time:
        .byte $03,$03,$03,$03,$FF,$FF          ; BE83
item0_roll_pose:
        .byte $0A,$07,$0A,$07,$04              ; BEB1
item0_bounce1_pose:
        .byte $0A,$05,$09                      ; BF12
item0_bounce1_time:
        .byte $04,$FF,$FF                      ; BF15
item0_bounce2_pose:
        .byte $07,$05,$05                      ; BF3B
item0_bounce2_time:
        .byte $04,$FF,$FF                      ; BF3E
item0_bounce3_pose:
        .byte $07,$07,$07,$07                  ; BF64
item0_bounce3_time:
        .byte $04,$04,$FF,$FF                  ; BF68
item4_eject_poses:
        .byte $01,$01                          ; C0F9  pose per step, b7 = mirrored
item4_eject_times:
        .byte $FF,$FF                          ; C0FB  updates per step, $FF = stay on the last step
item4_throw_poses:
        .byte $01,$01                          ; C120  pose per step, b7 = mirrored
item4_throw_times:
        .byte $FF,$FF                          ; C122  updates per step, $FF = stay on the last step
item4_rebound_poses:
        .byte $02,$03,$04,$04                  ; C170  pose per step, b7 = mirrored
item4_rebound_times:
        .byte $04,$04,$FF,$FF                  ; C174  updates per step, $FF = stay on the last step
item4_land_poses:
        .byte $82,$83,$84                      ; C1A0  pose per step, b7 = mirrored
item4_bounce1_poses:
        .byte $03,$03                          ; C1D0  pose per step, b7 = mirrored
item4_bounce1_times:
        .byte $FF,$FF                          ; C1D2  updates per step, $FF = stay on the last step
item4_bounce2_poses:
        .byte $02,$02                          ; C1F7  pose per step, b7 = mirrored
item4_bounce2_times:
        .byte $FF,$FF                          ; C1F9  updates per step, $FF = stay on the last step
item4_bounce3_poses:
        .byte $00,$00                          ; C21E  pose per step, b7 = mirrored
item4_bounce3_times:
        .byte $FF,$FF                          ; C220  updates per step, $FF = stay on the last step
        .byte $00,$00,$00,$00,$00,$00          ; C27D  states $10-$12 have no handler for this kind
        .byte $00,$00,$00,$00,$00,$00          ; C371  states $10-$12 have no handler for this kind
item3_eject_poses:
        .byte $04,$04                          ; C3A1  pose per step, b7 = mirrored
item3_eject_times:
        .byte $FF,$FF                          ; C3A3  updates per step, $FF = stay on the last step
item3_throw_poses:
        .byte $04,$04                          ; C3C8  pose per step, b7 = mirrored
item3_throw_times:
        .byte $FF,$FF                          ; C3CA  updates per step, $FF = stay on the last step
item3_roll_poses:
        .byte $00,$01,$02                      ; C409
item3_rebound_poses:
        .byte $04,$04                          ; C42F  pose per step, b7 = mirrored
item3_rebound_times:
        .byte $FF,$FF                          ; C431  updates per step, $FF = stay on the last step
item3_bounce1_poses:
        .byte $04,$01,$01                      ; C472  pose per step, b7 = mirrored
item3_bounce1_times:
        .byte $04,$FF,$FF                      ; C475  updates per step, $FF = stay on the last step
item3_bounce2_poses:
        .byte $01,$01                          ; C49B  pose per step, b7 = mirrored
item3_bounce2_times:
        .byte $FF,$FF                          ; C49D  updates per step, $FF = stay on the last step
item3_bounce3_poses:
        .byte $01,$01                          ; C4C2  pose per step, b7 = mirrored
item3_bounce3_times:
        .byte $FF,$FF                          ; C4C4  updates per step, $FF = stay on the last step
item6_eject_poses:
        .byte $92,$93,$12,$15,$14,$14          ; C5D0  pose per step, b7 = mirrored
item6_eject_times:
        .byte $04,$04,$04,$04,$FF,$FF          ; C5D6  updates per step, $FF = stay on the last step
item6_throw_poses:
        .byte $92,$91,$95,$94,$14,$11,$12,$93  ; C602  one full turn, b7 = mirrored
item6_rebound_poses:
        .byte $92,$93,$12,$15,$14,$14          ; C65C  pose per step, b7 = mirrored
item6_rebound_times:
        .byte $04,$04,$04,$04,$FF,$FF          ; C662  updates per step, $FF = stay on the last step
item7_eject_poses:
        .byte $0D,$0E,$0F,$0F                  ; C792  pose per step, b7 = mirrored
item7_eject_times:
        .byte $02,$02,$FF,$FF                  ; C796  updates per step, $FF = stay on the last step
        .byte $00,$00,$00,$00,$00,$00          ; C806  states $0D-$0F have no handler for this kind
        .byte $00,$00,$00,$00,$00,$00          ; C893  states $0D-$0F have no handler for this kind
item5_eject_poses:
        .byte $11,$92,$13,$12,$91,$15,$14,$95  ; C910  pose per step, b7 = mirrored
        .byte $95                              ; C918
item5_eject_times:
        .byte $02,$02,$02,$02,$02,$02,$02,$FF  ; C919  updates per step, $FF = stay on the last step
        .byte $FF                              ; C921
item5_throw_poses:
        .byte $91,$12,$93,$92,$11,$95,$94,$15  ; C945  pose per step, b7 = mirrored
        .byte $15                              ; C94D
item5_throw_times:
        .byte $02,$02,$02,$02,$02,$02,$02,$FF  ; C94E  updates per step, $FF = stay on the last step
        .byte $FF                              ; C956
item5_rebound_poses:
        .byte $11,$92,$13,$12,$91,$15,$14,$95  ; C9CD  pose per step, b7 = mirrored
        .byte $95                              ; C9D5
item5_rebound_times:
        .byte $02,$02,$02,$02,$02,$02,$02,$FF  ; C9D6  updates per step, $FF = stay on the last step
        .byte $FF                              ; C9DE
item14_eject_poses:
        .byte $16,$16,$16                      ; CAFA  pose per step, b7 = mirrored
item14_eject_times:
        .byte $04,$FF,$FF                      ; CAFD  updates per step, $FF = stay on the last step
item_probes_dflt:
        .byte $01,$00,$00                      ; CBA6  one probe, 1 pixel beside the origin
        .byte $00,$00,$00                      ; CBA9  probes 2-4 unused
        .byte $00,$00,$00                      ; CBAC
        .byte $00,$00,$00                      ; CBAF

; Signed X offset of the only probe in state 9, by item kind 0-14.
; Behind an item that faces right, so it stays on the belt until its rear has left it. The collision mirrors the offset of an item that faces left:
; then the probe is ahead and the item is gone 32 or 24 pixels before the shaft (seen, forced)
item_belt_probe_dx:
        .byte $E0,$00,$00,$E0,$E0,$E8,$E8,$E8  ; CBB2
        .byte $00,$00,$00,$00,$00,$00,$E8      ; CBBA

; 18 entries: X speed, Z speed, gravity, all 8.8 fixed point, pixels per update.
; Entries 2, 5, 8 and $0C are not used
item_launch_tbl:
        .byte $02,$00,$06,$00,$00,$80          ; CDB0  0: drum and dynamite ejected
        .byte $03,$80,$02,$40,$01,$00          ; CDB6  1: drum thrown
        .byte $04,$00,$06,$00,$00,$80          ; CDBC  2
        .byte $02,$00,$06,$00,$00,$80          ; CDC2  3: box ejected
        .byte $03,$80,$02,$00,$01,$00          ; CDC8  4: box thrown
        .byte $08,$00,$02,$00,$01,$00          ; CDCE  5
        .byte $02,$00,$06,$00,$01,$00          ; CDD4  6: rock ejected
        .byte $04,$00,$02,$00,$01,$00          ; CDDA  7: rock thrown
        .byte $02,$00,$06,$00,$00,$80          ; CDE0  8
        .byte $02,$00,$06,$00,$00,$80          ; CDE6  9: knife ejected
        .byte $02,$00,$06,$00,$01,$00          ; CDEC  $0A: knife back from a wall
        .byte $02,$00,$04,$00,$00,$80          ; CDF2  $0B: bat ejected or back from a wall
        .byte $02,$00,$06,$00,$00,$80          ; CDF8  $0C
        .byte $06,$00,$06,$00,$01,$00          ; CDFE  $0D: dynamite thrown
        .byte $02,$00,$04,$00,$00,$80          ; CE04  $0E: dynamite back from a wall
        .byte $02,$00,$06,$00,$00,$80          ; CE0A  $0F: whip ejected or back from a wall
        .byte $00,$00,$00,$00,$01,$00          ; CE10  $10: straight fall
        .byte $04,$00,$00,$00,$01,$00          ; CE16  $11: pushed into a gap

; Hand position tables by holder type 0-$23, 0 = holder cannot carry
hold_pose_tbls:
        .dbyt hold_pos_0                 ; CED5  players
        .dbyt hold_pos_0                 ; CED7
        .byte $00,$00                          ; CED9
        .dbyt hold_pos_0                 ; CEDB  type 3
        .dbyt held_item_pos_type4        ; CEDD  types 4-7
        .dbyt held_item_pos_type4        ; CEDF
        .dbyt held_item_pos_type4        ; CEE1
        .dbyt held_item_pos_type4        ; CEE3
        .dbyt held_item_pos_type8        ; CEE5  type 8
        .dbyt held_item_pos_type9        ; CEE7  type 9
        .dbyt held_item_pos_type10       ; CEE9  type $0A
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; CEEB
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; CEFB
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; CF0B
        .dbyt held_item_pos_type8        ; CF19  type $22
        .dbyt held_item_pos_type9        ; CF1B  type $23

; Bytes per holder pose in the hand position tables, 3 per item column, by holder type 0-$23
hold_pose_stride:
        .byte $15,$15,$00,$15,$09,$09,$09,$09  ; CF1D
        .byte $09,$12,$03,$00,$00,$00,$00,$00  ; CF25
        .byte $00,$00,$00,$00,$00,$00,$00,$00  ; CF2D
        .byte $00,$00,$00,$00,$00,$00,$00,$00  ; CF35
        .byte $00,$00,$09,$12                  ; CF3D

; Column offset tables by holder type 0-$23, 0 = holder cannot carry
hold_column_tbls:
        .dbyt hold_cols_0                ; CF41  players
        .dbyt hold_cols_0                ; CF43
        .byte $00,$00                          ; CF45
        .dbyt hold_cols_0                ; CF47  type 3
        .dbyt hold_cols_4                ; CF49  types 4-7
        .dbyt hold_cols_4                ; CF4B
        .dbyt hold_cols_4                ; CF4D
        .dbyt hold_cols_4                ; CF4F
        .dbyt hold_cols_8                ; CF51  type 8
        .dbyt hold_cols_9                ; CF53  type 9
        .dbyt hold_cols_a                ; CF55  type $0A
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; CF57
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; CF67
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; CF77
        .dbyt hold_cols_8                ; CF85  type $22
        .dbyt hold_cols_9                ; CF87  type $23

; Holder types 0, 1, 3: column offset by item type 0-14, stride 21
hold_cols_0:
        .byte $00,$00,$00,$03,$06,$0F,$09,$0C,$00,$00,$00,$00,$00,$00,$12 ; CF89

; Holder types 4-7: item types 0, 3, 4, stride 9
hold_cols_4:
        .byte $00,$00,$00,$03,$06,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; CF98

; Holder types 8 and $22: item types 6, 7, 5, stride 9
hold_cols_8:
        .byte $00,$00,$00,$00,$00,$06,$00,$03,$00,$00,$00,$00,$00,$00,$00 ; CFA7

; Holder types 9 and $23: item types 0, 3, 4, 6, 7, 5, stride 18
hold_cols_9:
        .byte $00,$00,$00,$03,$06,$0F,$09,$0C,$00,$00,$00,$00,$00,$00,$00 ; CFB6

; Holder type $0A: a single column, stride 3
hold_cols_a:
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; CFC5

; Hand positions of holder types 0, 1, 3: 21 bytes per pose = 7 columns of item pose, dx, dz
; Columns: item types 0, 3, 4, 6, 7, 5, 14; 83 poses, continues to $D6A2
hold_pos_0:
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$05,$08,$29,$02,$08,$38,$05,$08,$29,$05,$08,$29 ; CFD4  pose 0
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$06,$08,$2E,$03,$08,$38,$06,$08,$2E,$05,$08,$2E ; CFE9  pose 1
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$06,$08,$2E,$03,$08,$38,$06 ; CFFE
        .byte $08,$2E,$05,$08,$2E              ; D00E

; Held item placement, continued: poses 3-$52 of the holder types 0, 1 (players) and 3. Reader: item_follow_holder $CE38; start: $CFD4.
; Record = holder pose (+2); entry of 3 bytes = item pose (b7 mirrored, $7F invisible), dx from the holder (negated when the item is
; mirrored), dz added to the holder's Z. Columns, picked through the offsets at $CF89: item types 0 barrel, 3 rock, 4 crate, 6 knife,
; 7 bat, 5 dynamite, 14 whip. The hold poses $30/$31 are the two that show items 5 and 6 in the hand of the types 3, 8-$0A, $22, $23.
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$05,$08,$29,$02,$08,$38,$05,$08,$29,$05,$08,$29 ; D013  pose 03
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$00,$08,$28,$01,$F8,$36,$00,$08,$28,$00,$08,$28 ; D028  pose 04
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$00,$08,$28,$01,$F8,$36,$00,$08,$28,$00,$08,$28 ; D03D  pose 05
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$01,$08,$28,$01,$FE,$36,$01,$08,$28,$01,$08,$28 ; D052  pose 06
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$01,$08,$28,$01,$FE,$36,$01,$08,$28,$01,$08,$28 ; D067  pose 07
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$05,$09,$31,$01,$FD,$36,$05,$09,$31,$05,$09,$31 ; D07C  pose 08
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$05,$09,$2C,$01,$00,$38,$05,$09,$2C,$05,$09,$2C ; D091  pose 09
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D0A6  pose 0A: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D0BB  pose 0B: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D0D0  pose 0C: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D0E5  pose 0D: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D0FA  pose 0E: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$86,$10,$15,$0C,$0E,$1A,$86,$10,$15,$85,$10,$15 ; D10F  pose 0F
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$02,$08,$08,$86,$13,$00,$02,$08,$08,$02,$08,$08 ; D124  pose 10
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D139  pose 11: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D14E  pose 12: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D163  pose 13: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D178  pose 14: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D18D  pose 15: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D1A2  pose 16: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$04,$FE,$38,$7F,$00,$00,$7F,$00,$00 ; D1B7  pose 17
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$07,$18,$28,$05,$1E,$28,$07,$18,$28,$07,$1A,$28 ; D1CC  pose 18
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$08,$F0,$18,$06,$F0,$18,$08,$F0,$18,$08,$F0,$18 ; D1E1  pose 19
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$89,$F4,$30,$8C,$EE,$24,$89,$F4,$30,$89,$F4,$30 ; D1F6  pose 1A
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$09,$1A,$22,$01,$FC,$3C,$09,$1A,$22,$09,$1A,$22 ; D20B  pose 1B
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D220  pose 1C: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D235  pose 1D: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$89,$F8,$32,$8C,$EF,$27,$89,$F8,$32,$89,$F8,$32 ; D24A  pose 1E
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$01,$F4,$40,$7F,$00,$00,$7F,$00,$00 ; D25F  pose 1F
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$0E,$10,$38,$8C,$0A,$3A,$0E,$10,$38,$0E,$10,$38 ; D274  pose 20
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$0D,$08,$27,$0C,$08,$28,$0D,$08,$27,$0D,$08,$27 ; D289  pose 21
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$0B,$FC,$3C,$7F,$00,$00,$7F,$00,$00 ; D29E  pose 22
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$09,$FE,$3E,$11,$FC,$36,$09,$FE,$3E,$09,$FE,$3E ; D2B3  pose 23
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$12,$F6,$31,$7F,$00,$00,$7F,$00,$00 ; D2C8  pose 24
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$13,$FC,$38,$7F,$00,$00,$7F,$00,$00 ; D2DD  pose 25
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$0C,$10,$22,$7F,$00,$00,$7F,$00,$00 ; D2F2  pose 26
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$09,$FE,$32,$8C,$14,$38,$09,$FE,$32,$09,$FE,$32 ; D307  pose 27
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$09,$F4,$30,$14,$0C,$35,$09,$F4,$30,$09,$F4,$30 ; D31C  pose 28
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$09,$FC,$32,$14,$0A,$37,$09,$FC,$32,$09,$FC,$32 ; D331  pose 29
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$0D,$F9,$1A,$0C,$FA,$1B,$0D,$F9,$1A,$0D,$F9,$1A ; D346  pose 2A
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$0D,$0D,$21,$0C,$0E,$22,$0D,$0D,$21,$0D,$0D,$21 ; D35B  pose 2B
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$8F,$08,$1E,$0C,$0A,$21,$8F,$08,$1E,$8F,$08,$1E ; D370  pose 2C
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$0E,$26,$7F,$00,$00,$7F,$00,$00 ; D385  pose 2D: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$90,$F6,$38,$01,$EF,$44,$90,$F6,$38,$8F,$F6,$38 ; D39A  pose 2E
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$00,$05,$30,$01,$02,$3F,$00,$05,$30,$00,$05,$30 ; D3AF  pose 2F
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$87,$E4,$33,$10,$00,$00,$87,$E4,$33,$91,$E8,$14 ; D3C4  pose 30
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$87,$F6,$40,$10,$00,$00,$87,$F6,$40,$92,$EE,$30 ; D3D9  pose 31
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$93,$1E,$FE ; D3EE  pose 32
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$94,$F8,$04 ; D403  pose 33
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D418  pose 34: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D42D  pose 35: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$01,$10,$30,$01,$0A,$3D,$01,$10,$30,$01,$10,$30 ; D442  pose 36
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$0B,$05,$2E,$08,$08,$28,$0B,$05,$2E,$0B,$05,$2E ; D457  pose 37
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$00,$05,$28,$01,$02,$34,$00,$05,$28,$00,$04,$26 ; D46C  pose 38
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$0B,$10,$2C,$05,$16,$32,$0B,$10,$2C,$86,$15,$28 ; D481  pose 39
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$8B,$EA,$27,$85,$E4,$2A,$8B,$EA,$27,$06,$EA,$27 ; D496  pose 3A
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$00,$EE,$30,$01,$EC,$3E,$00,$EE,$30,$00,$EC,$34 ; D4AB  pose 3B
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$01,$E6,$3C,$7F,$00,$00,$7F,$00,$00 ; D4C0  pose 3C
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D4D5  pose 3D: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D4EA  pose 3E: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D4FF  pose 3F: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D514  pose 40: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D529  pose 41: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D53E  pose 42: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D553  pose 43: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D568  pose 44: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D57D  pose 45: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D592  pose 46: no item visible
        .byte $05,$0E,$00,$04,$18,$FD,$00,$1E,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D5A7  pose 47: both hands, lifting or carrying
        .byte $00,$0D,$18,$03,$10,$20,$05,$10,$18,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D5BC  pose 48: both hands, lifting or carrying
        .byte $0E,$10,$38,$04,$00,$38,$01,$00,$38,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D5D1  pose 49: both hands, lifting or carrying
        .byte $01,$F0,$3D,$04,$00,$38,$01,$00,$3C,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D5E6  pose 4A: both hands, lifting or carrying
        .byte $01,$F0,$3C,$04,$00,$37,$01,$00,$3B,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D5FB  pose 4B: both hands, lifting or carrying
        .byte $01,$F0,$3D,$04,$00,$37,$01,$00,$3B,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D610  pose 4C: both hands, lifting or carrying
        .byte $01,$F0,$3C,$04,$00,$37,$01,$00,$3B,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D625  pose 4D: both hands, lifting or carrying
        .byte $02,$F0,$3C,$04,$00,$39,$81,$00,$3C,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D63A  pose 4E: both hands, lifting or carrying
        .byte $02,$F0,$3B,$04,$00,$38,$81,$00,$3B,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D64F  pose 4F: both hands, lifting or carrying
        .byte $02,$F0,$3C,$04,$00,$39,$81,$00,$3C,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D664  pose 50: both hands, lifting or carrying
        .byte $02,$F0,$3B,$04,$00,$38,$81,$00,$3B,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D679  pose 51: both hands, lifting or carrying
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D68E  pose 52: no item visible

; same for holder types 4-7, the big enemies: columns barrel, rock, crate; 12 records, record = pose - $47
held_item_pos_type4:
        .byte $05,$0E,$02,$04,$1C,$00,$00,$1E,$02 ; D6A3  pose 47
        .byte $00,$0D,$1C,$03,$0A,$2A,$05,$0C,$26 ; D6AC  pose 48
        .byte $0E,$04,$44,$04,$F8,$44,$01,$F8,$46 ; D6B5  pose 49
        .byte $01,$F0,$4E,$04,$00,$45,$01,$00,$4C ; D6BE  pose 4A
        .byte $01,$F0,$4C,$04,$00,$43,$01,$00,$4A ; D6C7  pose 4B
        .byte $01,$F0,$4C,$04,$00,$43,$01,$00,$4A ; D6D0  pose 4C
        .byte $01,$F0,$4E,$04,$00,$45,$01,$00,$4C ; D6D9  pose 4D
        .byte $02,$F0,$4D,$04,$00,$47,$81,$00,$4C ; D6E2  pose 4E
        .byte $02,$F0,$4D,$04,$00,$47,$81,$00,$4C ; D6EB  pose 4F
        .byte $02,$F0,$4B,$04,$00,$45,$81,$00,$4A ; D6F4  pose 50
        .byte $02,$F0,$4B,$04,$00,$45,$81,$00,$4A ; D6FD  pose 51
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0 ; D706  pose 52: no item visible

; same for holder types 8 and $22: columns knife, bat, dynamite; 83 poses
held_item_pos_type8:
        .byte $05,$08,$29,$02,$08,$3C,$05,$08,$29 ; D70F  pose 00
        .byte $06,$08,$2E,$02,$08,$3C,$06,$08,$2E ; D718  pose 01
        .byte $06,$08,$2E,$03,$06,$36,$06,$08,$2E ; D721  pose 02
        .byte $05,$08,$29,$03,$06,$36,$05,$08,$29 ; D72A  pose 03
        .byte $00,$08,$28,$01,$F8,$36,$00,$08,$28 ; D733  pose 04
        .byte $00,$08,$28,$01,$F8,$36,$00,$08,$28 ; D73C  pose 05
        .byte $01,$08,$28,$01,$FE,$36,$01,$08,$28 ; D745  pose 06
        .byte $01,$08,$28,$01,$FE,$36,$01,$08,$28 ; D74E  pose 07
        .byte $05,$09,$31,$01,$FD,$36,$05,$09,$31 ; D757  pose 08
        .byte $05,$09,$2C,$01,$00,$38,$05,$09,$2C ; D760  pose 09
        .byte $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D769  pose 0A: no item visible
        .byte $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D772  pose 0B: no item visible
        .byte $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D77B  pose 0C: no item visible
        .byte $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D784  pose 0D: no item visible
        .byte $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D78D  pose 0E: no item visible
        .byte $86,$10,$15,$0C,$0A,$14,$86,$10,$15 ; D796  pose 0F
        .byte $86,$13,$F8,$86,$13,$FE,$02,$08,$08 ; D79F  pose 10
        .byte $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D7A8  pose 11: no item visible
        .byte $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D7B1  pose 12: no item visible
        .byte $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D7BA  pose 13: no item visible
        .byte $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D7C3  pose 14: no item visible
        .byte $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D7CC  pose 15: no item visible
        .byte $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D7D5  pose 16: no item visible
        .byte $04,$FE,$30,$7F,$00,$00,$7F,$00,$F8 ; D7DE  pose 17
        .byte $07,$18,$28,$05,$1E,$28,$07,$18,$28 ; D7E7  pose 18
        .byte $08,$F0,$18,$06,$FE,$18,$08,$F0,$18 ; D7F0  pose 19
        .byte $89,$F4,$30,$8C,$EE,$24,$89,$F4,$30 ; D7F9  pose 1A
        .byte $09,$1A,$22,$01,$FC,$3C,$09,$1A,$22 ; D802  pose 1B
        .byte $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D80B  pose 1C: no item visible
        .byte $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D814  pose 1D: no item visible
        .byte $89,$F8,$32,$8C,$EF,$27,$89,$F8,$32 ; D81D  pose 1E
        .byte $7F,$00,$00,$01,$F4,$40,$7F,$00,$00 ; D826  pose 1F
        .byte $0E,$10,$38,$8C,$0A,$3A,$0E,$10,$38 ; D82F  pose 20
        .byte $0D,$08,$27,$0C,$08,$28,$0D,$08,$27 ; D838  pose 21
        .byte $7F,$00,$00,$0B,$FC,$3C,$7F,$00,$00 ; D841  pose 22
        .byte $09,$FE,$3E,$11,$FC,$36,$09,$FE,$3E ; D84A  pose 23
        .byte $7F,$00,$00,$12,$F6,$31,$7F,$00,$00 ; D853  pose 24
        .byte $7F,$00,$00,$13,$FC,$38,$7F,$00,$00 ; D85C  pose 25
        .byte $7F,$00,$00,$0C,$10,$22,$7F,$00,$00 ; D865  pose 26
        .byte $09,$FE,$32,$8C,$14,$38,$09,$FE,$32 ; D86E  pose 27
        .byte $09,$F4,$30,$14,$0C,$35,$09,$F4,$30 ; D877  pose 28
        .byte $09,$FC,$32,$14,$0A,$37,$09,$FC,$32 ; D880  pose 29
        .byte $0D,$F9,$1A,$0C,$FA,$1B,$0D,$F9,$1A ; D889  pose 2A
        .byte $0D,$0D,$21,$0C,$0E,$22,$0D,$0D,$21 ; D892  pose 2B
        .byte $8F,$08,$1E,$0C,$0A,$21,$8F,$08,$1E ; D89B  pose 2C
        .byte $7F,$00,$00,$7F,$0E,$26,$7F,$00,$00 ; D8A4  pose 2D: no item visible
        .byte $90,$F6,$38,$01,$EF,$44,$90,$F6,$38 ; D8AD  pose 2E
        .byte $00,$05,$30,$01,$02,$3F,$00,$05,$30 ; D8B6  pose 2F
        .byte $87,$E8,$36,$10,$00,$00,$87,$E8,$36 ; D8BF  pose 30
        .byte $87,$FE,$3E,$10,$00,$00,$87,$FE,$3E ; D8C8  pose 31
        .byte $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D8D1  pose 32: no item visible
        .byte $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D8DA  pose 33: no item visible
        .byte $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D8E3  pose 34: no item visible
        .byte $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D8EC  pose 35: no item visible
        .byte $01,$10,$30,$01,$0A,$3D,$01,$10,$30 ; D8F5  pose 36
        .byte $0B,$05,$2E,$08,$08,$28,$0B,$05,$2E ; D8FE  pose 37
        .byte $0B,$F9,$1E,$08,$FC,$18,$0B,$F9,$1E ; D907  pose 38
        .byte $06,$E5,$20,$8C,$E6,$23,$06,$E5,$20 ; D910  pose 39
        .byte $01,$F6,$2F,$01,$F2,$3E,$01,$F6,$2F ; D919  pose 3A
        .byte $06,$EE,$24,$8C,$F0,$26,$06,$F6,$26 ; D922  pose 3B
        .byte $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D92B  pose 3C: no item visible
        .byte $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D934  pose 3D: no item visible
        .byte $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D93D  pose 3E: no item visible
        .byte $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D946  pose 3F: no item visible
        .byte $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D94F  pose 40: no item visible
        .byte $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D958  pose 41: no item visible
        .byte $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D961  pose 42: no item visible
        .byte $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D96A  pose 43: no item visible
        .byte $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D973  pose 44: no item visible
        .byte $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D97C  pose 45: no item visible
        .byte $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D985  pose 46: no item visible
        .byte $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D98E  pose 47: no item visible
        .byte $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D997  pose 48: no item visible
        .byte $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D9A0  pose 49: no item visible
        .byte $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D9A9  pose 4A: no item visible
        .byte $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D9B2  pose 4B: no item visible
        .byte $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D9BB  pose 4C: no item visible
        .byte $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D9C4  pose 4D: no item visible
        .byte $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D9CD  pose 4E: no item visible
        .byte $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D9D6  pose 4F: no item visible
        .byte $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D9DF  pose 50: no item visible
        .byte $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D9E8  pose 51: no item visible
        .byte $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D9F1  pose 52: no item visible

; same for holder types 9 and $23: columns barrel, rock, crate, knife, bat, dynamite; 83 poses
held_item_pos_type9:
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$05,$08,$29,$02,$07,$3A,$05,$08,$29 ; D9FA  pose 00
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$06,$08,$2E,$03,$05,$3B,$06,$08,$2E ; DA0C  pose 01
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$06,$08,$2E,$03,$05,$3B,$06,$08,$2E ; DA1E  pose 02
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$05,$08,$29,$02,$07,$3A,$05,$08,$29 ; DA30  pose 03
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$00,$08,$28,$01,$F8,$36,$00,$08,$28 ; DA42  pose 04
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$00,$08,$28,$01,$F8,$36,$00,$08,$28 ; DA54  pose 05
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$01,$08,$28,$01,$FE,$36,$01,$08,$28 ; DA66  pose 06
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$01,$08,$28,$01,$FE,$36,$01,$08,$28 ; DA78  pose 07
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$05,$09,$31,$01,$FD,$36,$05,$09,$31 ; DA8A  pose 08
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$05,$09,$2C,$01,$00,$38,$05,$09,$2C ; DA9C  pose 09
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DAAE  pose 0A: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DAC0  pose 0B: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DAD2  pose 0C: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DAE4  pose 0D: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DAF6  pose 0E: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$86,$10,$15,$0C,$0E,$1A,$86,$10,$15 ; DB08  pose 0F
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$02,$08,$08,$86,$13,$00,$02,$08,$08 ; DB1A  pose 10
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DB2C  pose 11: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DB3E  pose 12: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DB50  pose 13: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DB62  pose 14: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DB74  pose 15: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DB86  pose 16: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$04,$FE,$38,$7F,$00,$00 ; DB98  pose 17
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$07,$18,$28,$05,$1E,$28,$07,$18,$28 ; DBAA  pose 18
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$08,$F0,$18,$06,$FA,$18,$08,$F0,$18 ; DBBC  pose 19
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$89,$F4,$30,$8C,$EE,$24,$89,$F4,$30 ; DBCE  pose 1A
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$09,$1A,$22,$01,$FC,$3C,$09,$1A,$22 ; DBE0  pose 1B
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DBF2  pose 1C: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DC04  pose 1D: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$89,$F8,$32,$8C,$EF,$27,$89,$F8,$32 ; DC16  pose 1E
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$01,$F4,$40,$7F,$00,$00 ; DC28  pose 1F
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$0E,$10,$38,$8C,$0A,$3A,$0E,$10,$38 ; DC3A  pose 20
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$0D,$08,$27,$0C,$08,$28,$0D,$08,$27 ; DC4C  pose 21
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$0B,$FC,$3C,$7F,$00,$00 ; DC5E  pose 22
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$09,$FE,$3E,$11,$FC,$36,$09,$FE,$3E ; DC70  pose 23
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$12,$F6,$31,$7F,$00,$00 ; DC82  pose 24
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$13,$FC,$38,$7F,$00,$00 ; DC94  pose 25
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$0C,$10,$22,$7F,$00,$00 ; DCA6  pose 26
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$09,$FE,$32,$8C,$14,$38,$09,$FE,$32 ; DCB8  pose 27
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$09,$F4,$30,$14,$0C,$35,$09,$F4,$30 ; DCCA  pose 28
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$09,$FC,$32,$14,$0A,$37,$09,$FC,$32 ; DCDC  pose 29
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$0D,$F9,$1A,$0C,$FA,$1B,$0D,$F9,$1A ; DCEE  pose 2A
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$0D,$0D,$21,$0C,$0E,$22,$0D,$0D,$21 ; DD00  pose 2B
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$8F,$08,$1E,$0C,$0A,$21,$8F,$08,$1E ; DD12  pose 2C
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$0E,$26,$7F,$00,$00 ; DD24  pose 2D: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$90,$F6,$38,$01,$EF,$44,$90,$F6,$38 ; DD36  pose 2E
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$00,$05,$30,$01,$02,$3F,$00,$05,$30 ; DD48  pose 2F
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$87,$E2,$36,$10,$00,$00,$87,$E2,$36 ; DD5A  pose 30
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$87,$F6,$40,$10,$00,$00,$87,$F6,$40 ; DD6C  pose 31
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DD7E  pose 32: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DD90  pose 33: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DDA2  pose 34: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DDB4  pose 35: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$01,$10,$30,$01,$0A,$3D,$01,$10,$30 ; DDC6  pose 36
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$0B,$05,$2E,$08,$08,$28,$0B,$05,$2E ; DDD8  pose 37
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$0B,$F9,$1E,$08,$FC,$18,$0B,$F9,$1E ; DDEA  pose 38
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$06,$E5,$20,$8C,$E6,$23,$06,$E5,$20 ; DDFC  pose 39
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$01,$F6,$2F,$01,$F2,$3E,$01,$F6,$2F ; DE0E  pose 3A
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$06,$EE,$24,$8C,$F0,$26,$06,$F6,$26 ; DE20  pose 3B
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DE32  pose 3C: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DE44  pose 3D: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DE56  pose 3E: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DE68  pose 3F: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DE7A  pose 40: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DE8C  pose 41: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DE9E  pose 42: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DEB0  pose 43: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DEC2  pose 44: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DED4  pose 45: no item visible
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DEE6  pose 46: no item visible
        .byte $05,$0E,$00,$04,$18,$FD,$00,$1E,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DEF8  pose 47: both hands, lifting or carrying
        .byte $00,$0D,$18,$03,$10,$20,$05,$10,$18,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DF0A  pose 48: both hands, lifting or carrying
        .byte $0E,$10,$38,$04,$00,$38,$01,$00,$38,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DF1C  pose 49: both hands, lifting or carrying
        .byte $01,$F0,$3D,$04,$00,$38,$01,$00,$3C,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DF2E  pose 4A: both hands, lifting or carrying
        .byte $01,$F0,$3C,$04,$00,$37,$01,$00,$3B,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DF40  pose 4B: both hands, lifting or carrying
        .byte $01,$F0,$3D,$04,$00,$37,$01,$00,$3B,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DF52  pose 4C: both hands, lifting or carrying
        .byte $01,$F0,$3C,$04,$00,$37,$01,$00,$3B,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DF64  pose 4D: both hands, lifting or carrying
        .byte $02,$F0,$3C,$04,$00,$39,$81,$00,$3C,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DF76  pose 4E: both hands, lifting or carrying
        .byte $02,$F0,$3B,$04,$00,$38,$81,$00,$3B,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DF88  pose 4F: both hands, lifting or carrying
        .byte $02,$F0,$3C,$04,$00,$39,$81,$00,$3C,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DF9A  pose 50: both hands, lifting or carrying
        .byte $02,$F0,$3B,$04,$00,$38,$81,$00,$3B,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DFAC  pose 51: both hands, lifting or carrying
        .byte $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DFBE  pose 52: no item visible

; same for holder type $0A: whip only; 52 poses, continues at $E000
held_item_pos_type10:
        .byte $05,$08,$2E                      ; DFD0  pose 00
        .byte $05,$08,$2E                      ; DFD3  pose 01
        .byte $05,$08,$2A                      ; DFD6  pose 02
        .byte $05,$08,$2A                      ; DFD9  pose 03
        .byte $00,$08,$28                      ; DFDC  pose 04
        .byte $00,$08,$28                      ; DFDF  pose 05
        .byte $01,$08,$28                      ; DFE2  pose 06
        .byte $01,$08,$28                      ; DFE5  pose 07
        .byte $05,$05,$31                      ; DFE8  pose 08
        .byte $05,$07,$2C                      ; DFEB  pose 09
        .byte $7F,$00,$00                      ; DFEE  pose 0A: no item visible
        .byte $7F,$00,$00                      ; DFF1  pose 0B: no item visible
        .byte $7F,$00,$00                      ; DFF4  pose 0C: no item visible
        .byte $7F,$00,$00                      ; DFF7  pose 0D: no item visible
        .byte $7F,$00,$00                      ; DFFA  pose 0E: no item visible
        .byte $85,$10,$15                      ; DFFD  pose 0F

; Rest of the table for holder type $0A, poses $10-$33. The ROM self test at $B893 sums $8000-$DFFF and uses this address as its end
selftest_sum_end:
        .byte $02,$08,$08                      ; E000  pose 10
        .byte $7F,$00,$00                      ; E003  pose 11: no item visible
        .byte $7F,$00,$00                      ; E006  pose 12: no item visible
        .byte $7F,$00,$00                      ; E009  pose 13: no item visible
        .byte $7F,$00,$00                      ; E00C  pose 14: no item visible
        .byte $7F,$00,$00                      ; E00F  pose 15: no item visible
        .byte $7F,$00,$00                      ; E012  pose 16: no item visible
        .byte $7F,$00,$00                      ; E015  pose 17: no item visible
        .byte $07,$1A,$28                      ; E018  pose 18
        .byte $08,$F0,$18                      ; E01B  pose 19
        .byte $89,$F4,$30                      ; E01E  pose 1A
        .byte $09,$1A,$22                      ; E021  pose 1B
        .byte $7F,$00,$00                      ; E024  pose 1C: no item visible
        .byte $7F,$00,$00                      ; E027  pose 1D: no item visible
        .byte $89,$F8,$32                      ; E02A  pose 1E
        .byte $7F,$00,$00                      ; E02D  pose 1F: no item visible
        .byte $0E,$10,$38                      ; E030  pose 20
        .byte $0D,$08,$27                      ; E033  pose 21
        .byte $7F,$00,$00                      ; E036  pose 22: no item visible
        .byte $09,$FE,$3E                      ; E039  pose 23
        .byte $7F,$00,$00                      ; E03C  pose 24: no item visible
        .byte $7F,$00,$00                      ; E03F  pose 25: no item visible
        .byte $7F,$00,$00                      ; E042  pose 26: no item visible
        .byte $09,$FE,$32                      ; E045  pose 27
        .byte $09,$F4,$30                      ; E048  pose 28
        .byte $09,$FC,$32                      ; E04B  pose 29
        .byte $0D,$F9,$1A                      ; E04E  pose 2A
        .byte $0D,$0D,$21                      ; E051  pose 2B
        .byte $8F,$08,$1E                      ; E054  pose 2C
        .byte $7F,$00,$00                      ; E057  pose 2D: no item visible
        .byte $8F,$F6,$38                      ; E05A  pose 2E
        .byte $7F,$05,$38                      ; E05D  pose 2F: no item visible
        .byte $91,$F0,$14                      ; E060  pose 30
        .byte $92,$F8,$30                      ; E063  pose 31
        .byte $93,$22,$00                      ; E066  pose 32
        .byte $94,$04,$04                      ; E069  pose 33

; Maximum depth distance of two players per mission in pixels
player_max_dy:
        .byte $00,$7F,$00,$7F,$00,$7F,$00,$20  ; E1E9  missions 0-2: 127, mission 3: 32 (its picture hardly moves up and down)

; screen Y (8.8) from which the view moves up, per mission
scroll_y_upper:
        .byte $A0,$00,$A0,$00,$A0,$00,$50,$00  ; E3E0  missions 0-2: 160 pixels, mission 3: 80

; screen Y (8.8) up to which the view moves down, per mission
scroll_y_lower:
        .byte $30,$00,$30,$00,$30,$00,$30,$00  ; E3E8  48 pixels in all missions

; Regions of the world: first X (word), number of the region (not read), background palette set. The first X lies 4 pixels or more in
; front of the screen that needs the new rows.
bg_region_tbl:
        .byte $00,$00,$00,$00                  ; EA14  mission 0: shop, garage
        .byte $01,$FC,$01,$01                  ; EA18  brick house begins to leave the picture, yard ahead
        .byte $03,$FC,$02,$02                  ; EA1C  end of mission 0, gate of mission 1 ahead
        .byte $04,$FC,$03,$03                  ; EA20  mission 1
        .byte $07,$9C,$04,$04                  ; EA24  iron stairs are out of the picture
        .byte $07,$FC,$05,$05                  ; EA28  last screen of mission 1, first one of mission 2
        .byte $08,$8C,$06,$06                  ; EA2C  door of the brick house ahead
        .byte $08,$FC,$07,$07                  ; EA30  stone wall and trees ahead
        .byte $09,$F4,$08,$08                  ; EA34  night sky ahead, brick house gone
        .byte $15,$00,$09,$09                  ; EA38  mission 3
        .byte $19,$6C,$0A,$0B                  ; EA3C  last hall: grey gate instead of the fires; set 10 is the title page
        .byte $FF,$FF,$00,$00                  ; EA40  end mark

; World map of all four missions: width, height in screens of 256 x 256 pixels, then one byte per screen, top row first.
; b7-b5 = mission, b4-b0 = screen number in the mission, 0 = none (tile block 0, black)
world_map:
        .byte $1C,$06                          ; EA44  28 x 6 screens
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; EA46  Y 05xx
        .byte $00,$00,$00,$00,$00,$00,$2B,$27,$2A,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; EA62  Y 04xx; mission 1 at X 06-08
        .byte $00,$03,$05,$07,$09,$22,$24,$26,$29,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; EA7E  Y 03xx; mission 0 at X 01-04, mission 1 at X 05-08
        .byte $01,$02,$04,$06,$08,$21,$23,$25,$28,$43,$45,$47,$49,$4B,$4D,$4F,$51,$53,$55,$57,$59,$00,$00,$00,$00,$00,$67,$69 ; EA9A  Y 02xx; mission 0, 1, 2 (X 09-14), 3 (X 1A, 1B)
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$41,$42,$44,$46,$48,$4A,$4C,$4E,$50,$52,$54,$56,$58,$61,$62,$63,$64,$65,$66,$68 ; EAB6  Y 01xx; mission 2 (X 08-14), mission 3 (X 15-1B)
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; EAD2  Y 00xx
        .byte $00,$00,$00,$00                  ; EAEE  behind the last row, not used

; Start position per mission, high bytes of X and Y (the lower left corner of the view). Used for missions 0 and 3
view_start_tbl:
        .byte $00,$02                          ; EAF2  mission 0: $0000, $0200
        .byte $05,$02                          ; EAF4  mission 1: never read, the view comes from mission 0
        .byte $08,$01                          ; EAF6  mission 2: never read, the view comes down with the lift
        .byte $15,$01                          ; EAF8  mission 3: $1500, $0100

; Scroll limits per mission, 5 bytes per screen, index = number of the screen: unused, max Y, min Y, min X, max X of view_y / view_x.
; Only low bytes, the high byte is that of the screen. The scroll areas (b0:4FBA) limit X further.
scroll_limits_tbl:
        .dbyt scroll_limits_m0           ; EAFA  9 screens
        .dbyt scroll_limits_m1           ; EAFC  11 screens
        .dbyt scroll_limits_m2           ; EAFE  25 screens
        .dbyt scroll_limits_m3           ; EB00  9 screens
scroll_limits_m0:
        .byte $00,$7F,$7F,$7F,$7F              ; EB02  empty part of the map: limit $7F refuses every movement into it
        .byte $00,$00,$00,$00,$FF              ; EB07  screen 1 at 00xx,02xx: view_y up to $0200
        .byte $00,$10,$00,$00,$FF              ; EB0C  screen 2 at 01xx,02xx: view_y up to $0210
        .byte $00,$00,$00,$00,$FF              ; EB11  screen 3 at 01xx,03xx: view_y up to $0300
        .byte $00,$10,$00,$00,$FF              ; EB16  screen 4 at 02xx,02xx: view_y up to $0210
        .byte $00,$00,$00,$00,$FF              ; EB1B  screen 5 at 02xx,03xx: view_y up to $0300
        .byte $00,$10,$00,$00,$FF              ; EB20  screen 6 at 03xx,02xx: view_y up to $0210
        .byte $00,$00,$00,$00,$FF              ; EB25  screen 7 at 03xx,03xx: view_y up to $0300
        .byte $00,$10,$00,$00,$FF              ; EB2A  screen 8 at 04xx,02xx: view_y up to $0210
        .byte $00,$00,$00,$00,$FF              ; EB2F  screen 9 at 04xx,03xx: view_y up to $0300
scroll_limits_m1:
        .byte $00,$7F,$7F,$7F,$7F              ; EB34  empty part of the map: limit $7F refuses every movement into it
        .byte $00,$34,$00,$00,$FF              ; EB39  screen 1 at 05xx,02xx: view_y up to $0234
        .byte $00,$FF,$00,$00,$FF              ; EB3E  screen 2 at 05xx,03xx
        .byte $00,$D0,$00,$00,$FF              ; EB43  screen 3 at 06xx,02xx: view_y up to $02D0
        .byte $00,$FF,$00,$00,$FF              ; EB48  screen 4 at 06xx,03xx
        .byte $00,$D0,$00,$00,$FF              ; EB4D  screen 5 at 07xx,02xx: view_y up to $02D0
        .byte $00,$FF,$00,$00,$FF              ; EB52  screen 6 at 07xx,03xx
        .byte $00,$FF,$00,$00,$FF              ; EB57  screen 7 at 07xx,04xx
        .byte $00,$D0,$00,$00,$FF              ; EB5C  screen 8 at 08xx,02xx: view_y up to $02D0
        .byte $00,$FF,$00,$00,$FF              ; EB61  screen 9 at 08xx,03xx
        .byte $00,$FF,$00,$00,$FF              ; EB66  screen 10 at 08xx,04xx
        .byte $00,$FF,$00,$00,$FF              ; EB6B  screen 11 at 06xx,04xx
scroll_limits_m2:
        .byte $00,$7F,$7F,$7F,$7F              ; EB70  empty part of the map: limit $7F refuses every movement into it
        .byte $00,$FF,$80,$00,$FF              ; EB75  screen 1 at 08xx,01xx: from $0180
        .byte $00,$80,$80,$00,$FF              ; EB7A  screen 2 at 09xx,01xx: view_y up to $0180, from $0180
        .byte $00,$FF,$80,$00,$FF              ; EB7F  screen 3 at 09xx,02xx: from $0280
        .byte $00,$80,$80,$00,$FF              ; EB84  screen 4 at 0Axx,01xx: view_y up to $0180, from $0180
        .byte $00,$FF,$80,$00,$FF              ; EB89  screen 5 at 0Axx,02xx: from $0280
        .byte $00,$80,$80,$00,$FF              ; EB8E  screen 6 at 0Bxx,01xx: view_y up to $0180, from $0180
        .byte $00,$FF,$80,$00,$FF              ; EB93  screen 7 at 0Bxx,02xx: from $0280
        .byte $00,$80,$80,$00,$FF              ; EB98  screen 8 at 0Cxx,01xx: view_y up to $0180, from $0180
        .byte $00,$FF,$80,$00,$FF              ; EB9D  screen 9 at 0Cxx,02xx: from $0280
        .byte $00,$80,$80,$00,$FF              ; EBA2  screen 10 at 0Dxx,01xx: view_y up to $0180, from $0180
        .byte $00,$FF,$80,$00,$FF              ; EBA7  screen 11 at 0Dxx,02xx: from $0280
        .byte $00,$80,$80,$00,$FF              ; EBAC  screen 12 at 0Exx,01xx: view_y up to $0180, from $0180
        .byte $00,$FF,$80,$00,$FF              ; EBB1  screen 13 at 0Exx,02xx: from $0280
        .byte $00,$80,$80,$00,$FF              ; EBB6  screen 14 at 0Fxx,01xx: view_y up to $0180, from $0180
        .byte $00,$FF,$80,$00,$FF              ; EBBB  screen 15 at 0Fxx,02xx: from $0280
        .byte $00,$80,$00,$00,$FF              ; EBC0  screen 16 at 10xx,01xx: view_y up to $0180
        .byte $00,$FF,$80,$00,$FF              ; EBC5  screen 17 at 10xx,02xx: from $0280
        .byte $00,$FF,$00,$00,$FF              ; EBCA  screen 18 at 11xx,01xx
        .byte $00,$00,$00,$00,$FF              ; EBCF  screen 19 at 11xx,02xx: view_y up to $0200
        .byte $00,$FF,$00,$00,$FF              ; EBD4  screen 20 at 12xx,01xx
        .byte $00,$00,$00,$00,$88              ; EBD9  screen 21 at 12xx,02xx: view_y up to $0200, view_x up to $1288
        .byte $00,$FF,$00,$00,$88              ; EBDE  screen 22 at 13xx,01xx: view_x up to $1388
        .byte $00,$00,$00,$00,$FF              ; EBE3  screen 23 at 13xx,02xx: view_y up to $0200
        .byte $00,$FF,$00,$00,$00              ; EBE8  screen 24 at 14xx,01xx: view_x up to $1400
        .byte $00,$00,$00,$00,$00              ; EBED  screen 25 at 14xx,02xx: view_y up to $0200, view_x up to $1400
scroll_limits_m3:
        .byte $00,$7F,$7F,$7F,$7F              ; EBF2  empty part of the map: limit $7F refuses every movement into it
        .byte $00,$00,$00,$00,$FF              ; EBF7  screen 1 at 15xx,01xx: view_y up to $0100
        .byte $00,$00,$00,$00,$FF              ; EBFC  screen 2 at 16xx,01xx: view_y up to $0100
        .byte $00,$00,$00,$00,$FF              ; EC01  screen 3 at 17xx,01xx: view_y up to $0100
        .byte $00,$00,$00,$00,$FF              ; EC06  screen 4 at 18xx,01xx: view_y up to $0100
        .byte $00,$00,$00,$00,$FF              ; EC0B  screen 5 at 19xx,01xx: view_y up to $0100
        .byte $00,$57,$00,$00,$B0              ; EC10  screen 6 at 1Axx,01xx: view_y up to $0157, view_x up to $1AB0
        .byte $00,$00,$00,$00,$B0              ; EC15  screen 7 at 1Axx,02xx: view_y up to $0200, view_x up to $1AB0
        .byte $00,$FF,$00,$00,$00              ; EC1A  screen 8 at 1Bxx,01xx: view_x up to $1B00
        .byte $00,$00,$00,$00,$00              ; EC1F  screen 9 at 1Bxx,02xx: view_y up to $0200, view_x up to $1B00

; records: first X, end X, frames per step, steps, palette row, colour number, pointer to the colours; ends with $FFFF
col_cycle_tbl:
        .byte $07,$10,$08,$90                  ; EDAC  camera $710-$88F: the belt is in or near the picture
        .byte $10,$03,$07,$0D                  ; EDB0  16 passes, 3 steps, row 7, colour 13
        .dbyt col_cycle_colors_0         ; EDB4
        .byte $07,$10,$08,$90                  ; EDB6
        .byte $10,$03,$07,$0E                  ; EDBA  colour 14
        .dbyt col_cycle_colors_1         ; EDBE
        .byte $07,$10,$08,$90                  ; EDC0
        .byte $10,$03,$07,$0F                  ; EDC4  colour 15
        .dbyt col_cycle_colors_2         ; EDC8
        .byte $FF,$FF                          ; EDCA  end of the table
col_cycle_colors_0:
        .byte $05,$06,$06,$08,$07,$0A          ; EDCC  colour 13: dark, middle, light
col_cycle_colors_1:
        .byte $07,$0A,$05,$06,$06,$08          ; EDD2  colour 14: one step ahead
col_cycle_colors_2:
        .byte $06,$08,$07,$0A,$05,$06          ; EDD8  colour 15: one step behind

; 16 colours in hardware order: green and red nibble, blue nibble. Skin greens, white, greys, red: a giant with green skin
stage_pal_patch_colors:
        .byte $00,$00,$A1,$04,$81,$02,$61,$04  ; EE10  colours 0-3: transparent, then three greens for the skin
        .byte $86,$08,$DA,$0C,$FF,$0F,$00,$00  ; EE18  colours 4-7: grey-green, two light tones, black
        .byte $23,$03,$34,$04,$68,$07,$0F,$00  ; EE20  colours 8-11: dark grey, grey, blue-grey, red
        .byte $D2,$07,$40,$00,$56,$06,$20,$00  ; EE28  colours 12-15: light green, dark green, grey, darkest green
