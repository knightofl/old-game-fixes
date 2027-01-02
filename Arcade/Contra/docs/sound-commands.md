# 사운드 명령표

메인 CPU가 사운드 CPU로 보내는 명령과 요청하는 곳. 근거: 목록의 `sound_request` 호출과 MAME 실행 기록(`analysis/evidence/logs.tar.xz (w_sound/req_*.txt)`).
- **관찰**: 요청 주소와 횟수. `demo` = 게임 밖, `sN` = 스테이지 번호(0부터), `(code)` = 코드에는 있으나 실행 기록에서는 나오지 않음.
- **추론**: meaning 열. 요청하는 루틴의 역할에서 정한 것이며 소리를 직접 들어 확인하지는 않았다.
- 사운드 테스트(b2:68E0, 목록 b2:6901)는 실행하지 않았다.

| command | meaning | sites | seen |
|---|---|---|---|
| $00 | silence: title, continue screen, back to the attract mode | 8289 title_draw, 85D9 continue_setup, 8750 game_to_attract (code) | demo:56 s0:1 |
| $01 | **never requested** anywhere |  | - |
| $02 | **never requested** anywhere |  | - |
| $03 | extra life | 89FB play_check_bonus | s0:1 s1:1 s3:2 s4:1 s5:3 s6:31 |
| $04 | shot hits armour (enemy that takes no damage there, last boss) | D0EB enemy_damage_y, EA7B boss_3a_full (code), EACB boss_3a_weak (code) | s6:15 |
| $05 | player lands after a jump | 8F82 player_landed, 9859 corridor_move_height | demo:68 s0:107 s1:246 s2:134 s3:441 s4:138 s5:261 s6:169 |
| $06 | enemy of stage type 3 comes in / opens (foe types 4, 7) | A8C7 foe4_move_in (code), A9A2 foe7_open | s3:116 s6:5 |
| $07 | foe type C, weak point hit test (right side version of $09) | AD52 foeC_hit_test | s6:96 |
| $08 | **not used in the game**, only in the sound test of the service mode | b2:68E0 svc_send_sound (code) | - |
| $09 | enemy shot, kind 1 | F0FB eshoot_sound_09 | demo:6 s0:46 s1:20 s3:16 s4:201 |
| $0A | **not used in the game**, only in the sound test of the service mode | b2:68E0 svc_send_sound (code) | - |
| $0B | **not used in the game**, only in the sound test of the service mode | b2:68E0 svc_send_sound (code) | - |
| $0C | enemy shot, kinds 2 and 3; foe type C | F100 eshoot_sound_0c, ACDF foeC_fire | s0:18 s2:16 s5:10 s6:65 |
| $0D | emitters 30-33 | E959 emitter_run | s6:38 |
| $0E | player rifle, base stages | 9941 corridor_shot_ptrs | s1:4193 s4:1064 |
| $0F | player rifle | 9E24 player_shot_ptrs | demo:80 s0:1260 s2:1508 s3:1911 s5:1502 s6:2055 s7:604 |
| $10 | laser; electric shock of the closed base wall | 96EA corridor_st_shock, 97C6 corridor_up, 99D2 corridor_shoot_laser, 9EDB shoot_laser | demo:100 s0:919 s1:3522 s4:2282 s6:914 |
| $11 | machine gun; foe type 7 fires | A9E4 foe7_fire, 994F corridor_shot_ptrs, 9E3C player_shot_ptrs | s0:482 s1:2792 s2:1096 s3:6220 s4:3113 s5:4448 s6:5 |
| $12 | fire gun | 9981 corridor_shoot_fire, 9E77 shoot_fire | demo:184 s3:749 s4:356 |
| $13 | spread gun | 9A25 corridor_shoot_spread (code), 9F24 shoot_spread | demo:316 |
| $14 | player shot ends at the back wall of a base | 935D shot_corridor_end | s1:7096 s4:4518 |
| $15 | hit on an enemy that survives | D0E4 enemy_damage_y, D9A2 core18_full, D9EB core18_weak, DAAF core0c_full, DAF8 core0c_weak, E125 target_25_fight, E1B7 boss_15_fight, E2F1 thrown_26_fly, E68A boss_2d_fight, B551 cshots_blow_up | demo:184 s0:151 s1:122 s2:499 s3:85 s4:45 s5:110 s6:17 |
| $16 | **not used in the game**, only in the sound test of the service mode | b2:68E0 svc_send_sound (code) | - |
| $17 | foe type 8 launches | AA79 foe8_launch | s6:6 |
| $18 | **not used in the game**, only in the sound test of the service mode | b2:68E0 svc_send_sound (code) | - |
| $19 | steps of the walker (type 20) | E5CA walker_move | s6:28 |
| $1A | boss 34 | EE01 boss_34_idle | s6:3 |
| $1B | hit on the last boss (3A) | EA5E boss_3a_full, EAAE boss_3a_weak | s6:83 |
| $1C | **not used in the game**, only in the sound test of the service mode | b2:68E0 svc_send_sound (code) | - |
| $1D | **not used in the game**, only in the sound test of the service mode | b2:68E0 svc_send_sound (code) | - |
| $1E | explosion, shots against the enemies of the bases (stage type 5) | 8AE5 collide_shots_type5 | s1:120 s4:169 |
| $1F | explosion (death sound) | D1F4 snd_die_1f | s2:2 s4:2 |
| $20 | **not used in the game**, only in the sound test of the service mode | b2:68E0 svc_send_sound (code) | - |
| $21 | object of the finale explodes (object_explode) | b0:7A9F object_explode (code) | not seen |
| $22 | explosion of boss parts, right | D1FE snd_die_22 (code) | not seen |
| $23 | explosion of boss parts, left | D203 snd_die_23 | s1:8 s2:1 s4:2 |
| $24 | end of the running deaths 10/11, everything dies | D1A5 dying_boss (code) | not seen |
| $25 | **not used in the game**, only in the sound test of the service mode | b2:68E0 svc_send_sound (code) | - |
| $26 | **not used in the game**, only in the sound test of the service mode | b2:68E0 svc_send_sound (code) | - |
| $27 | soldier dies | b0:77B3 hit_shots_soldiers, b0:783B hit_shot_boss, b0:794C body_touch | demo:124 s0:139 s3:239 s5:62 s6:176 |
| $28 | enemy dies, right half of the picture | D1E5 snd_die_28 | s0:2 s2:4 s3:6 s5:164 s6:10 |
| $29 | enemy dies, left half | D1EA snd_die_29, D1F9 snd_die_29b | demo:32 s0:11 s1:2 s2:19 s3:13 s4:3 s5:197 s6:13 |
| $2A | **not used in the game**, only in the sound test of the service mode | b2:68E0 svc_send_sound (code) | - |
| $2B | **not used in the game**, only in the sound test of the service mode | b2:68E0 svc_send_sound (code) | - |
| $2C | **not used in the game**, only in the sound test of the service mode | b2:68E0 svc_send_sound (code) | - |
| $2D | large explosion (enemy shot type 3, death sound) | D1EF snd_die_2d, A262 eshot3_rise | s3:114 s6:8 |
| $2E | very large explosion: cores and bosses | D8CD blast_delay, DA20 core18_explode, DB2D core0c_explode, E89C blast_4part_init, EADF boss_3a_weak | demo:12 s0:23 s3:2 s6:34 |
| $2F | weapon box opens | D550 weapon_box_opening | s0:28 s3:29 s6:8 |
| $30 | hit on a core with more than 8 hit points | D9B3 core18_full, DAC0 core0c_full | s0:14 s3:257 |
| $31 | hit on a core, last 8 hit points | DA11 core18_weak, DB1B core0c_weak | s0:5 s3:37 |
| $32 | target 10 of the bases, every 64 frames | DEAC target_10_level3 | s1:119 s4:139 |
| $33 | hum of target 11, every 64 frames | DF0D target_11_fight (code) | not seen |
| $34 | **not used in the game**, only in the sound test of the service mode | b2:68E0 svc_send_sound (code) | - |
| $35 | weapon item picked up | 918A player_items | demo:16 s0:2 s1:1 s3:3 s4:3 s6:1 |
| $36 | dead player falls on the floor | 951B dying_floor | demo:3 s0:4 s1:7 s3:17 s4:3 s5:2 |
| $37 | water: enter, leave, dive, die | 8BCA player_st_under_water, 8C5A player_st_water, 8FB8 player_leave_water, 8FE7 player_enter_water, 9522 dying_water (code) | demo:8 s0:74 |
| $38 | **not used in the game**, only in the sound test of the service mode | b2:68E0 svc_send_sound (code) | - |
| $39 | player dies | 943E dying_start | demo:6 s0:4 s1:7 s3:19 s4:3 s5:2 |
| $3A | name entry, button | b0:7C9E name_flash_button (code) | not seen |
| $3B | coin | 81D3 irq_handler | demo:70 |
| $40 | music: stage index 0 (type 3) | 8529 stage_music | s0:8 |
| $41 | **not used in the game**, only in the sound test of the service mode | b2:68E0 svc_send_sound (code) | - |
| $42 | music: stage 3 | 8529 stage_music | s3:4 |
| $43 | music: stage 6, from the event at CAC4 | CAC4 color_events_stage6, 8529 stage_music (code) | s6:2 |
| $44 | music: bases, stages 1 and 4 | 8529 stage_music | s1:9 s4:3 |
| $45 | music: name entry | b0:7B8C name_entry_init (code) | not seen |
| $46 | music: stage 6, start | 8529 stage_music | s6:2 |
| $47 | music: stages 2, 5 (7 while it exists as a stage) | 8529 stage_music | s2:2 s5:2 s7:1 |
| $48 | music: stage 6, last part (CB1D) | CB1D palette_banks_0_1, 8529 stage_music (code) | s6:2 |
| $49 | music: ending | CCC9 finale_redraw (code) | not seen |
| $4A | music: continue screen | 85DE continue_setup | s0:1 |
| $4B | jingle: stage 2 boss beaten, lift arrives | E366 lift_right_wait | s2:1 |
| $4C | jingle: last boss beaten | EB41 boss_3a_pause | s6:2 |
| $4D | music: full screen picture of the attract mode | 8437 picture_draw | demo:4 |
| $70 | stereo, after power on | 80F6 main_start | demo:28 |
| $71 | mono, after power on (DIP switch) | 80F6 main_start (code) | not seen |
| $80 | fade the music out: core or boss beaten, name entry finished | b0:7CD0 name_flash_button (code), D1AA dying_boss (code), DA25 core18_explode, DB32 core0c_explode, E19A boss_15_fight, E676 boss_2d_fight (code), EAE4 boss_3a_weak | s0:2 s2:1 s3:1 s6:2 |
