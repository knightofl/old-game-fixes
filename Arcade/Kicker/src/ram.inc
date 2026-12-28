* Hardware registers and RAM variables
* Direct page register = $2A

IO_CTRL                 EQU    $0000
IO_WATCHDOG             EQU    $0100
IO_SCANLINE             EQU    $0200
IO_SN1_STROBE           EQU    $0300
IO_SN2_STROBE           EQU    $0400
IO_DSW2                 EQU    $0500
IO_DSW3                 EQU    $0600
IO_SYSTEM               EQU    $0700
IO_P1                   EQU    $0701
IO_P2                   EQU    $0702
IO_DSW1                 EQU    $0703
IO_SN1_DATA             EQU    $0800
IO_SN2_DATA             EQU    $1000
IO_PALBANK              EQU    $1800
IO_SCROLL               EQU    $2000
SPRITERAM0              EQU    $2800
snd_cmd                 EQU    $2830   ; command byte handed from IRQ to NMI
snd_cmd_pending         EQU    $2831   ; non-zero = snd_cmd not yet consumed by the NMI
snd_period              EQU    $2832   ; 16 bit tone period of the current note (shifted while being written)
snd_period_b            EQU    $2833   ; low byte of snd_period
snd_period_lo           EQU    $2834   ; scratch: low nibble of the period
snd_period2             EQU    $2835   ; 16 bit period for the second oscillator of the effect voice
snd_period2_b           EQU    $2836   ; low byte of snd_period2
snd_period2_lo          EQU    $2837   ; scratch
snd_sfx_active          EQU    $2838   ; effect slot: request/playing flag (written as a 16 bit pair with sfx_ready)
sfx_ready               EQU    $2839   ; effect slot: 0 = track must be initialised (or voice silenced)
snd_music_active        EQU    $283A   ; music slot: request/playing flag
music_ready             EQU    $283B   ; music slot: 0 = tracks must be initialised (or voices silenced)
snd_voice               EQU    $2844   ; 1 = effect voice, 2..5 = music voices (selects chip and channel)
snd_cmd_copy            EQU    $2846   ; command being decoded
snd_att_nibble          EQU    $2847   ; scratch: attenuation nibble
trk_sfx                 EQU    $284C   ; effect track record, $15 bytes
trk_sfx_ptr             EQU    $284E   ; stream pointer of the effect track
trk_sfx_noise           EQU    $2859   ; offset $D of trk_sfx: non-zero = effect uses the noise channel
trk_music0              EQU    $2877   ; music track record, $15 bytes (voice 2)
trk_music0_ptr          EQU    $2879   ; stream pointer
trk_music1              EQU    $288C   ; voice 3
trk_music1_ptr          EQU    $288E   ; stream pointer
trk_music2              EQU    $28A1   ; voice 4
trk_music2_ptr          EQU    $28A3   ; stream pointer
trk_music3              EQU    $28B6   ; voice 5, its end also ends the whole music
trk_music3_ptr          EQU    $28B8   ; stream pointer
snd_sfx_id              EQU    $28F6   ; index into sfx_stream_table
snd_music_id            EQU    $28F7   ; index into music_stream_table
snd_byte                EQU    $28F8   ; current stream byte
snd_music_mode          EQU    $28FA   ; 0 while the effect track is processed, 2 for music tracks
test_ctrl_copy          EQU    $2A00   ; test mode writes the control value here instead of the $0000 latch (DP is $2A)
main_state              EQU    $2A02   ; IRQ dispatch index (table $BAFD), 3 = test mode
attract_state           EQU    $2A05
state_timer             EQU    $2A06   ; countdown shared by the state handlers
blink_count             EQU    $2A07   ; phase counter for blinking attract text (also used by test mode)
sub_state               EQU    $2A08
intro_timer             EQU    $2A09   ; entrance countdown at round start (also used by test mode)
sub_phase               EQU    $2A0B   ; step inside the current sub_state handler
test_page               EQU    $2A0D   ; index of the test mode page
sub_step                EQU    $2A0E   ; step inside the current screen, attract scene or test page
sound_test_ptr          EQU    $2A10   ; sound request stub played next by the sound check page
task_wr                 EQU    $2A12   ; write pointer into task_queue
test_page_timer         EQU    $2A13
task_rd                 EQU    $2A14   ; read pointer into task_queue
sndq_wr                 EQU    $2A16
sndq_rd                 EQU    $2A18
ctrl_shadow             EQU    $2A1A   ; copy of IO_CTRL
cur_player              EQU    $2A1C
two_player_game         EQU    $2A1D   ; non-zero after a 2-player start
game_active             EQU    $2A1E   ; non-zero while a credited game is running
frame_count             EQU    $2A1F   ; 16 bit, incremented by IRQ
frame_count_lo          EQU    $2A20   ; low byte of frame_count
credits                 EQU    $2A21
credits_prev            EQU    $2A22   ; credits at end of previous attract frame
coin1_state             EQU    $2A23   ; 5 bytes: pulses pending, coins counted, pulse timer, coins needed, credits given
coin1_rate              EQU    $2A26   ; coins needed, credits given (from DSW1 low nibble)
coin2_state             EQU    $2A28   ; same layout as coin1_state
coin2_rate              EQU    $2A2B   ; coins needed, credits given (from DSW1 high nibble)
dsw1                    EQU    $2A2D   ; inverted copy of IO_DSW1
dsw2                    EQU    $2A2E   ; inverted copy of IO_DSW2
dsw3                    EQU    $2A2F   ; inverted copy of IO_DSW3
in_system               EQU    $2A30   ; inverted IO_SYSTEM
in_p1                   EQU    $2A31
in_p2                   EQU    $2A32
in_system_old           EQU    $2A33
in_p1_old               EQU    $2A34
in_p2_old               EQU    $2A35
in_system_old2          EQU    $2A36   ; in_system two frames back
in_system_old3          EQU    $2A37   ; in_system three frames back
ctrl_play               EQU    $2A38   ; current player's control bits (bit0 L, 1 R, 2 U, 3 D, 4 kick, 5 jump)
ctrl_play_old           EQU    $2A39   ; previous frame's control bits
demo_input_timer        EQU    $2A3A
demo_input_ptr          EQU    $2A3B
coin1_counter_out       EQU    $2A3D   ; non-zero drives coin counter 1
coin2_counter_out       EQU    $2A3F   ; non-zero drives coin counter 2
start_lives             EQU    $2A40   ; from DSW2 bits 0-1
free_play               EQU    $2A41   ; 1 when DSW1 low nibble is all on
demo_sound_flag         EQU    $2A42   ; $FF or 0 from DSW2 bit 7
cocktail_flag           EQU    $2A43   ; from DSW2 bit 2
start_difficulty        EQU    $2A44   ; from DSW2 bits 5-6
extend_repeat_flag      EQU    $2A45   ; non-zero: extra life repeats
extend_step             EQU    $2A46   ; 3 BCD bytes, upper part of the score step between extra lives
extend_step_1           EQU    $2A47   ; 2nd byte of extend_step
extend_step_2           EQU    $2A48   ; 3rd byte of extend_step
extend_first            EQU    $2A49   ; 3 BCD bytes, upper part of the first extra-life score
extend_first_2          EQU    $2A4B   ; 3rd byte of extend_first
tmp_50                  EQU    $2A50   ; shared scratch, $2A50-$2A55
tmp_51                  EQU    $2A51
tmp_52                  EQU    $2A52
tmp_53                  EQU    $2A53
tmp_54                  EQU    $2A54
tmp_55                  EQU    $2A55
door_open_delay         EQU    $2A58   ; elapsed round time needed before the door releases an enemy
popup_xy                EQU    $2A5C   ; X,Y saved while the score popup is placed
popup_points_index      EQU    $2A5E
slot_loop_count         EQU    $2A5F   ; remaining passes of the enemy / hazard slot loops
text_attr               EQU    $2A60   ; colour attribute for task_print_string
digit_attr              EQU    $2A61   ; colour attribute for score / number drawing
pending_text_ptr        EQU    $2A64
pending_text_vram       EQU    $2A66
pending_text_flag       EQU    $2A69
screen_busy             EQU    $2A6A   ; set while a queued screen clear / stage draw is outstanding
show_2p_score           EQU    $2A6B   ; copy of two_player_game kept for the score header
task_tmp_6C             EQU    $2A6C   ; scratch of the screen tasks, $2A6C-$2A70
task_tmp_6D             EQU    $2A6D
task_tmp_6E             EQU    $2A6E
task_tmp_6F             EQU    $2A6F
task_tmp_70             EQU    $2A70
lives                   EQU    $2A78   ; first byte of the 64-byte per-player block
stage_in_loop           EQU    $2A79   ; 0..4
loop_count              EQU    $2A7A   ; completed sets of 5 stages
difficulty_level        EQU    $2A7B   ; starts at start_difficulty, +1 per stage cleared, max $1F
difficulty              EQU    $2A7C   ; copy of difficulty_level used in play
first_extend_done       EQU    $2A7D
next_extend_score       EQU    $2A7E   ; 3 BCD bytes compared with the top of score
next_extend_score_1     EQU    $2A7F   ; 2nd byte of next_extend_score
score                   EQU    $2A81   ; 4 BCD bytes, player in turn
score_2                 EQU    $2A83   ; lower 2 bytes of score
stage_timer             EQU    $2A85   ; 16 bit countdown, 0 = time over
enemies_left            EQU    $2A87
hit_dir_unused          EQU    $2A88   ; only ever 0; bit 7 would choose $40 / $60 instead of $50 / $70 for an item hit ($7A5F)
boss_round              EQU    $2A98   ; 0 = normal, 1 = boss present, 2 = boss defeated
intro_done              EQU    $2A99   ; set once the entrance has played for this player
stage_phase             EQU    $2A9A   ; 0 first wave, 1 = boss phase
flyby_state             EQU    $2A9B   ; 0 = not yet, 1 = crossing, 2 = used up this round
stage_x2                EQU    $2AB9   ; stage layout number times 2 (index for word tables)
round_end_flag          EQU    $2AC2   ; non-zero stops hit tests; 1 = player down, 2 = time over
stage_time_initial      EQU    $2AC6
midstage_timer          EQU    $2AC8   ; non-zero runs run_boss_intro (first wave cleared, boss entrance)
boss_intro_step         EQU    $2AC9   ; index into the table at $A628
camera_x                EQU    $2AD0   ; horizontal scroll position of the stage
camera_x_lo             EQU    $2AD1   ; low byte of camera_x
camera_target_x         EQU    $2AD2   ; player X used by the scroll code
scroll_delta            EQU    $2AD3   ; signed pixel shift applied to all objects this frame
scroll_y                EQU    $2AD4
scroll_dir              EQU    $2AD5   ; non-zero: view_pos decreasing
hi_score                EQU    $2AF0   ; 4 BCD bytes
hi_score_2              EQU    $2AF2   ; lower 2 bytes of hi_score
variable_points         EQU    $2AF4   ; 4 BCD bytes added by score index 0
variable_points_end     EQU    $2AF8
sprite_flip             EQU    $2AFA   ; non-zero when the sprite list is mirrored (flip screen)
ranking_table           EQU    $2B00   ; 8 entries x 8: 3 initials, stage byte, 4 BCD score
ranking_first_score     EQU    $2B04   ; score field of the first ranking entry
ranking_table_last      EQU    $2B38   ; start of the last ranking entry
task_queue              EQU    $2B40   ; $40 bytes, 2-byte entries, $FFFF = empty
snd_queue               EQU    $2B80   ; $40 bytes
other_player_data       EQU    $2BC0   ; 64-byte swap area for the waiting player
other_difficulty        EQU    $2BC3   ; difficulty_level of the waiting player
other_next_extend       EQU    $2BC6   ; next_extend_score of the waiting player
other_player_score      EQU    $2BC9
other_score_end         EQU    $2BCC   ; last byte of other_player_score; tasks 5 and 6 wrongly use it as its start
other_stage_timer       EQU    $2BCD   ; stage_timer of the waiting player
other_enemies_left      EQU    $2BCF   ; enemies_left of the waiting player
other_player_end        EQU    $2C00   ; first byte after the waiting player's block
SPRITERAM1              EQU    $3000
work_vars               EQU    $3030   ; start of the area zeroed by clear_work_ram; bit 0 is cleared at $680A, never set
clear_timer             EQU    $3031   ; countdown of the round-clear sequence
contact_lock            EQU    $3032   ; non-zero = enemies cannot hit the player
secret_combo_count      EQU    $3033
cleared_3034            EQU    $3034   ; only written with 0, no reader
spawn_dir_cycle         EQU    $303B
assign_all_slots        EQU    $303F   ; non-zero = assign enemy type/attribute to inactive slots too
layout_pairs_m1         EQU    $3047   ; one byte before the pairs written by round_init_layout1
spawner_records         EQU    $3050   ; two 11-byte records, enemy entrance doors
door1                   EQU    $305B
spawn_pending           EQU    $3066   ; enemies waiting to come out of a door
hurry_active            EQU    $3068   ; time warning banner running; hit popups are suppressed
time_warning_step       EQU    $3069
sprite_buffer           EQU    $30A0   ; 24 x 4 bytes, copied to sprite RAM by IRQ
pl_body_on              EQU    $3100   ; player lower body sprite record ($3100); non-zero = active
pl_damage               EQU    $3101   ; damage units taken 0..3; the next hit (or 4th unit) is fatal
pl_item_timer           EQU    $3102   ; non-zero while a power-up item is held; counts down every 2nd frame
pl_low_energy_done      EQU    $3103   ; set once when the low-energy sound has been requested
pl_x                    EQU    $3104   ; screen-horizontal position, 16 bit (pixel.fraction)
pl_y                    EQU    $3106   ; height (grows upward), 16 bit (pixel.fraction)
pl_body_code            EQU    $3108
pl_body_attr            EQU    $3109
pl_anim_ptr             EQU    $310A
pl_anim_delay           EQU    $310C
pl_facing               EQU    $310D   ; 0 = right, 2 = left
pl_item_lag             EQU    $310E   ; non-zero after a swing: the item stays behind until the player is 16 pixels away
item_phase              EQU    $310F   ; flying item object: 0 none, 1 release, 2 flying, 3 expired, 4 leaving, 5 thrown
pl_dead                 EQU    $3110   ; set to 1 when the last damage unit is reached during a fall
pl_knock_left           EQU    $3111   ; 1 = attacker is to the right, knock the player leftwards
pl_act_phase            EQU    $3112   ; kick already used in this jump / fall-and-recover phase
pl_airborne             EQU    $3113
pl_jump_req             EQU    $3114   ; jump button latched
pl_kick_req             EQU    $3115   ; kick button latched
pl_walk_start           EQU    $3116   ; non-zero = (re)start the walk animation
pl_act_timer            EQU    $3119   ; frame countdown of the current action
pl_action               EQU    $311A   ; action state, index into player_state_tbl / player_state_alt_tbl (word table)
pl_floor_y              EQU    $311B   ; height of the floor the action started from ($20 lowest .. $A0 highest)
pl_vel_y                EQU    $311C   ; vertical velocity for jump / drop / fall, 16 bit
pl_vel_y_up             EQU    $311E   ; vertical velocity for the jump to the floor above, 16 bit
pl_upper_on             EQU    $3120   ; player upper body sprite record
pl_upper_x              EQU    $3124
pl_upper_y              EQU    $3126
pl_upper_code           EQU    $3128
pl_upper_attr           EQU    $3129
combo_timer             EQU    $3130   ; $10 frames after a hit; a further hit in this window scores more
combo_hit               EQU    $3131
pl_hit_event            EQU    $3132   ; 1 while a boss flame hit is being handled; only written, no reader found
special_hit_count       EQU    $3133   ; hits on the first enemy; 2 releases the fly-by bonus
flyby_active            EQU    $3134
upper_hit_3136          EQU    $3136   ; written with $80 at the victory pose, no reader
pl_limb_on              EQU    $3140   ; third player sprite record (kicking foot / extra part)
pl_limb_x               EQU    $3144
pl_limb_y               EQU    $3146
pl_limb_code            EQU    $3148
pl_limb_attr            EQU    $3149
spr3140_ix              EQU    $3150
shot_loop_count         EQU    $3152
shot_fire_req           EQU    $3154
attack_source           EQU    $3155   ; what is hit-testing: 1 kick, 2 item, 3 fired shots
attack_source_count     EQU    $3156   ; objects still to test against the boss
pl_hit_grace            EQU    $3158   ; frames before enemy contact is enabled again
item_throw_timer        EQU    $3159   ; lifetime of item type 1, counts down every 2nd frame
clear_damage_saved      EQU    $315C   ; damage count when the round was cleared
pl_hit_by_shot          EQU    $315D   ; set by the boss flame ($B262) and by $B067: forces a knock-down fall instead of a stagger
item_on                 EQU    $3160   ; item / weapon / shot 1 sprite record
hit_test_mode           EQU    $3161   ; 2 = test with the item sprite, else with the foot
item_mode               EQU    $3163   ; effect of the held item: 1 thrown, 2 shoots, 3 orbits
item_x                  EQU    $3164
item_y                  EQU    $3166
item_code               EQU    $3168
item_attr               EQU    $3169
orbit_started           EQU    $316F
item_vel_y              EQU    $3170   ; vertical velocity of the flying item, 16 bit
last_hit_xy             EQU    $3172   ; X,Y of the last enemy hit
item_type               EQU    $3175   ; 1..3 (4 wraps to 1)
item_target_3176        EQU    $3176   ; only written with 0, no reader
pl_item_walk_speed      EQU    $3178   ; X step per frame while holding item type 1 ($0180)
orbit_angle             EQU    $317C
orbit_quadrant          EQU    $317D
orbit_radius            EQU    $317E
shot1_dir               EQU    $317F
shot2_on                EQU    $3180   ; second shot sprite record
spr3180_x               EQU    $3184
spr3180_ix              EQU    $3190
idle_spawn_timer        EQU    $3198   ; frames without an active enemy; at $F0 a new group is requested
shot2_dir               EQU    $319F
spr31A0_on              EQU    $31A0
enemy_ix                EQU    $31B0   ; first enemy slot $31A0 + $10, slots are $40 apart
enemy1_upper            EQU    $3200   ; second record of enemy slot 1; name entry stores $08 here without reading it
enemy1_upper_state      EQU    $3201   ; name entry stores $07A0 here without reading it
initials_ptr            EQU    $3203
rank_slots_left         EQU    $3205   ; 8 = compare with first entry
initial_index           EQU    $3207   ; 0..2
initial_repeat_count    EQU    $3208
entry_frames            EQU    $3209
entry_seconds           EQU    $320A
spr3260_on              EQU    $3260
boss_body_state         EQU    $3261
boss_x                  EQU    $3264
boss_y                  EQU    $3266
boss_body_dir           EQU    $326D
boss_body_ix            EQU    $3270   ; boss body record $3260 + $10
boss_floor_y            EQU    $3275
spr3280_on              EQU    $3280
boss_state              EQU    $32A1
boss_in_range           EQU    $32A2   ; non-zero while the player is near: boss stops walking
boss_substate           EQU    $32A3
boss_timer              EQU    $32AA
boss_cooldown           EQU    $32AB   ; counts up while idle
boss_dir                EQU    $32AD
boss_vx                 EQU    $32AE
boss_ctl_ix             EQU    $32B0   ; boss control record $32A0 + $10 (also its y velocity)
boss_hit_count          EQU    $32B4
spr32C0_on              EQU    $32C0
flyby_sprite            EQU    $32E0   ; bonus object, left half
boss_limb_x             EQU    $32E4
boss_limb_y             EQU    $32E6
spr32E0_code            EQU    $32E8
spr32E0_attr            EQU    $32E9
spr32E0_ix              EQU    $32F0
flyby_sprite2           EQU    $3300   ; bonus object, right half
spr3300_x               EQU    $3304
rom2_bad                EQU    $3305   ; self-test: $8000-$BFFF checksum wrong
spr3300_y               EQU    $3306
spr3300_code            EQU    $3308
spr3300_attr            EQU    $3309
bad_rom_count           EQU    $330A   ; self-test: number of wrong ROMs, non-zero restarts the test
hazard_ix               EQU    $3330   ; hazard record $3320 + $10, second one at $3340
spr3340_on              EQU    $3340
spr3340_attr            EQU    $3349
spr3340_ix              EQU    $3350
shot0_pending           EQU    $3356   ; projectile 0: prepared, waiting for the end of the throw pose
shot0_borrowed          EQU    $3359   ; non-zero while the record is a part of the boss flame or chain, so the shot code skips it
spr3360_on              EQU    $3360
spr3360_x               EQU    $3364
spr3360_y               EQU    $3366
spr3360_code            EQU    $3368
spr3380_on              EQU    $3380
spr3380_x               EQU    $3384
spr3380_y               EQU    $3386
spr3380_code            EQU    $3388
spr3380_ix              EQU    $3390
spr33A0_on              EQU    $33A0
ram_test_end            EQU    $33A1   ; end address used by ram_test_region
spr33A0_x               EQU    $33A4
spr33A0_y               EQU    $33A6
ram_2800_bad            EQU    $33A7   ; self-test: RAM $2800-$2BFF bad
spr33A0_code            EQU    $33A8
spr33A0_attr            EQU    $33A9
spr33A0_ix              EQU    $33B0
popup_score_sprite      EQU    $33C0
spr33C0_x               EQU    $33C4
spr33C0_y               EQU    $33C6
spr33C0_code            EQU    $33C8
spr33C0_attr            EQU    $33C9
spr33C0_ix              EQU    $33D0
death_anim_on           EQU    $33DA   ; $B0 while the death animation runs
popup_fx_sprite         EQU    $33E0
spr33E0_x               EQU    $33E4
spr33E0_y               EQU    $33E6
spr33E0_code            EQU    $33E8
spr33E0_attr            EQU    $33E9
spr33E0_ix              EQU    $33F0
popup_fx_timer          EQU    $33F2   ; lifetime of popup_fx_sprite; $905C and $909C both count it down, so it runs at double speed
boot_main_state         EQU    $33FF   ; initial main_state taken over by game_start: 3 = test mode
COLORRAM                EQU    $3800
cram_39C3               EQU    $39C3
VIDEORAM                EQU    $3C00
vram_3C25               EQU    $3C25
vram_3C40               EQU    $3C40
vram_3C41               EQU    $3C41
vram_3C85               EQU    $3C85
vram_3CA1               EQU    $3CA1
vram_3CBF               EQU    $3CBF
vram_3CE0               EQU    $3CE0
vram_3CE6               EQU    $3CE6
vram_3CEC               EQU    $3CEC
vram_3CF2               EQU    $3CF2
vram_3D20               EQU    $3D20
vram_3D21               EQU    $3D21
vram_3D46               EQU    $3D46
vram_3D48               EQU    $3D48
vram_3D4E               EQU    $3D4E
vram_3D52               EQU    $3D52
vram_3D6D               EQU    $3D6D
vram_3D70               EQU    $3D70
vram_3D74               EQU    $3D74
vram_3D78               EQU    $3D78
vram_3D7F               EQU    $3D7F
vram_3D83               EQU    $3D83
vram_3D90               EQU    $3D90
vram_3D9F               EQU    $3D9F
vram_3DAE               EQU    $3DAE
vram_3DB2               EQU    $3DB2
vram_3DB4               EQU    $3DB4
vram_3DB6               EQU    $3DB6
vram_3DC5               EQU    $3DC5
vram_3DC6               EQU    $3DC6
vram_3DC7               EQU    $3DC7
vram_3DC9               EQU    $3DC9
vram_3DCB               EQU    $3DCB
vram_3DCC               EQU    $3DCC
vram_3DCD               EQU    $3DCD
vram_3DCF               EQU    $3DCF
vram_3E20               EQU    $3E20
vram_3E23               EQU    $3E23
vram_3E25               EQU    $3E25
vram_3E4D               EQU    $3E4D
vram_3E5C               EQU    $3E5C
vram_3E60               EQU    $3E60
vram_3E62               EQU    $3E62
vram_3E66               EQU    $3E66
vram_3E68               EQU    $3E68
vram_3E6B               EQU    $3E6B
vram_3E6D               EQU    $3E6D
vram_3E6F               EQU    $3E6F
vram_3E79               EQU    $3E79
vram_3E7A               EQU    $3E7A
vram_3E7B               EQU    $3E7B
vram_3E86               EQU    $3E86
vram_3E88               EQU    $3E88
vram_3E89               EQU    $3E89
vram_3E8A               EQU    $3E8A
vram_3E8C               EQU    $3E8C
vram_3E8D               EQU    $3E8D
vram_3E8E               EQU    $3E8E
vram_3E8F               EQU    $3E8F
vram_3EA1               EQU    $3EA1
vram_3EA4               EQU    $3EA4
vram_3EA6               EQU    $3EA6
vram_3EAC               EQU    $3EAC
vram_3EAF               EQU    $3EAF
vram_3EB1               EQU    $3EB1
vram_3EB4               EQU    $3EB4
vram_3EB6               EQU    $3EB6
vram_3EB8               EQU    $3EB8
vram_3EBA               EQU    $3EBA
vram_3EBC               EQU    $3EBC
vram_3EC3               EQU    $3EC3
vram_3ECC               EQU    $3ECC
vram_3ECE               EQU    $3ECE
vram_3ED0               EQU    $3ED0
vram_3ED2               EQU    $3ED2
vram_3ED8               EQU    $3ED8
vram_3EDD               EQU    $3EDD
vram_3EDE               EQU    $3EDE
vram_3EE0               EQU    $3EE0
vram_3EEB               EQU    $3EEB
vram_3EED               EQU    $3EED
vram_3EEF               EQU    $3EEF
vram_3EF0               EQU    $3EF0
vram_3EF1               EQU    $3EF1
vram_3F0B               EQU    $3F0B
vram_3F0D               EQU    $3F0D
vram_3F0F               EQU    $3F0F
vram_3F11               EQU    $3F11
vram_3F13               EQU    $3F13
vram_3F15               EQU    $3F15
vram_3F17               EQU    $3F17
vram_3F19               EQU    $3F19
vram_3F29               EQU    $3F29
vram_3F38               EQU    $3F38
vram_3F3C               EQU    $3F3C
vram_3F60               EQU    $3F60
vram_3F62               EQU    $3F62
vram_3F65               EQU    $3F65
vram_3F66               EQU    $3F66
vram_3F67               EQU    $3F67
vram_3F68               EQU    $3F68
vram_3F69               EQU    $3F69
vram_3F6B               EQU    $3F6B
vram_3F6D               EQU    $3F6D
vram_3F6F               EQU    $3F6F
vram_3F74               EQU    $3F74
vram_3F76               EQU    $3F76
vram_3F80               EQU    $3F80
vram_3F94               EQU    $3F94
vram_3F97               EQU    $3F97
vram_3FA0               EQU    $3FA0
vram_3FA2               EQU    $3FA2
vram_3FA4               EQU    $3FA4
