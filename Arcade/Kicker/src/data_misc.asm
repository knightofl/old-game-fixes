* data_misc - starts at $F823

* ---- floor_seg_ptr_tbl: per stage (stage_x2 = stage*2), read by the floor test at $AFDC.
* List: 5-byte records {floor height, left (16 bit), right (16 bit)}, height 0 ends the list.
* left/right are compared with the object position (field -$0C) plus scroll camera_x; a record
* matches when the height is 0..$0C above field -$0A minus 1.
floor_seg_ptr_tbl
        FDB    floor_segs_stage0        ; F823
        FDB    floor_segs_stage1        ; F825
        FDB    floor_segs_stage2        ; F827
        FDB    floor_segs_stage3        ; F829
        FDB    floor_segs_stage4        ; F82B
floor_segs_stage4
        FCB    $A0,$00,$00,$00,$8B      ; F82D
        FCB    $A0,$00,$AD,$01,$5F      ; F832
        FCB    $60,$00,$00,$00,$23      ; F837
        FCB    $60,$00,$3D,$01,$5F      ; F83C
        FCB    $20,$00,$01,$01,$5F      ; F841
        FCB    $00                      ; F846
floor_segs_stage3
        FCB    $A0,$00,$01,$00,$7A      ; F847
        FCB    $A0,$00,$A2,$01,$5F      ; F84C
        FCB    $60,$00,$01,$01,$5F      ; F851
        FCB    $20,$00,$01,$01,$5F      ; F856
        FCB    $00                      ; F85B
floor_segs_stage2
        FCB    $A0,$00,$42,$01,$06      ; F85C
        FCB    $60,$00,$01,$00,$8B      ; F861
        FCB    $60,$00,$BD,$01,$5F      ; F866
        FCB    $20,$00,$01,$01,$5F      ; F86B
        FCB    $00                      ; F870
floor_segs_stage1
        FCB    $A0,$00,$1A,$00,$E4      ; F871
        FCB    $60,$00,$0A,$00,$F7      ; F876
        FCB    $60,$01,$0C,$01,$5F      ; F87B
        FCB    $20,$00,$01,$01,$5F      ; F880
        FCB    $00                      ; F885
floor_segs_stage0
        FCB    $A0,$00,$01,$00,$3A      ; F886
        FCB    $A0,$00,$56,$01,$5F      ; F88B
        FCB    $60,$00,$01,$01,$5F      ; F890
        FCB    $20,$00,$01,$01,$5F      ; F895
        FCB    $00                      ; F89A

* boss_throw_anim_ptr_tbl: index = 4,X - $0A, data passed to $664E when the boss launches the
* object at $33A0 (animation list, one entry per side) ($B43B)
boss_throw_anim_ptr_tbl
        FDB    boss_throw_anim_type10_tbl ; F89B
        FDB    boss_throw_anim_type11_tbl ; F89D
        FDB    boss_throw_anim_type12_tbl ; F89F
        FDB    boss_throw_anim_type13_tbl ; F8A1
        FDB    boss_throw_anim_type14_tbl ; F8A3

* sine_tbl: quarter wave, 64 entries 0..$FF. Code uses tbl[a] and tbl[$3F-a] as the two axes.
sine_tbl
        FCB    $00,$01,$06,$0D,$13,$19,$1F,$26,$2C,$32,$38,$3E,$44,$4A,$50,$56 ; F8A5
        FCB    $5C,$62,$68,$6D,$73,$79,$7E,$84,$89,$8E,$93,$99,$9E,$A2,$A7,$AC ; F8B5
        FCB    $B1,$B5,$B9,$BE,$C2,$C6,$CA,$CE,$D1,$D5,$D8,$DC,$DF,$E2,$E5,$E7 ; F8C5
        FCB    $EA,$ED,$EF,$F1,$F3,$F5,$F7,$F8,$FA,$FB,$FC,$FD,$FE,$FF,$FF,$FF ; F8D5

* test_page_tbl: test mode page handlers, index test_page ($B45D)
test_page_tbl
        FDB    test_page_color          ; F8E5
        FDB    test_page_inputs         ; F8E7
        FDB    test_page_coin_counter1  ; F8E9
        FDB    test_page_coin_counter2  ; F8EB
        FDB    test_page_dipsw          ; F8ED
        FDB    test_page_sound          ; F8EF

* test_page0_step_tbl: steps (sub_step) of page 0
test_page0_step_tbl
        FDB    color_page_draw          ; F8F1
        FDB    color_page_wait          ; F8F3
        FDB    color_page_leave         ; F8F5

* test_colour_block_tbl: 6 records {video RAM address, colour}; each draws a 4x4 block of tile $FF ($B4C5)
test_colour_block_tbl
        FDB    vram_3CE6                ; F8F7
        FCB    $00                      ; F8F9
        FDB    vram_3DC6                ; F8FA
        FCB    $02                      ; F8FC
        FDB    vram_3EA6                ; F8FD
        FCB    $05                      ; F8FF
        FDB    vram_3CEC                ; F900
        FCB    $06                      ; F902
        FDB    vram_3DCC                ; F903
        FCB    $07                      ; F905
        FDB    vram_3EAC                ; F906
        FCB    $0B                      ; F908

* test_colour_sprite_tbl: 24 records {-$10 and -$0C value, -$0A value, attribute -7}; sprite code $33 ($B493)
test_colour_sprite_tbl
        FCB    $40,$18,$8D              ; F909
        FCB    $50,$18,$8D              ; F90C
        FCB    $40,$28,$8D              ; F90F
        FCB    $50,$28,$8D              ; F912
        FCB    $40,$48,$8A              ; F915
        FCB    $50,$48,$8A              ; F918
        FCB    $41,$58,$8A              ; F91B
        FCB    $50,$58,$8A              ; F91E
        FCB    $78,$18,$8E              ; F921
        FCB    $88,$18,$8E              ; F924
        FCB    $78,$28,$8E              ; F927
        FCB    $88,$28,$8E              ; F92A
        FCB    $78,$48,$8B              ; F92D
        FCB    $88,$48,$8B              ; F930
        FCB    $78,$58,$8B              ; F933
        FCB    $88,$58,$8B              ; F936
        FCB    $B0,$18,$8F              ; F939
        FCB    $C0,$18,$8F              ; F93C
        FCB    $B0,$28,$8F              ; F93F
        FCB    $C0,$28,$8F              ; F942
        FCB    $B0,$48,$8C              ; F945
        FCB    $C0,$48,$8C              ; F948
        FCB    $B0,$58,$8C              ; F94B
        FCB    $C0,$58,$8C              ; F94E

* test_page1_step_tbl: steps of page 1
test_page1_step_tbl
        FDB    inputs_page_draw         ; F951
        FDB    inputs_page_show         ; F953
        FDB    test_next_page           ; F955

* test_page2_step_tbl: steps of page 2
test_page2_step_tbl
        FDB    counter1_page_draw       ; F957
        FDB    counter1_pulse           ; F959
        FDB    counter_page_pause       ; F95B
        FDB    counter_page_leave       ; F95D

* test_page3_step_tbl: steps of page 3
test_page3_step_tbl
        FDB    counter2_page_draw       ; F95F
        FDB    counter2_pulse           ; F961
        FDB    counter_page_pause       ; F963
        FDB    counter_page_leave       ; F965

* test_page4_step_tbl: steps of page 4
test_page4_step_tbl
        FDB    dipsw_page_draw          ; F967
        FDB    dipsw_page_show          ; F969
        FDB    dipsw_page_leave         ; F96B

* bonus_setting_tbl: 4 records x 7 bytes, index = (DSW2 & $18) >> 3 ($B6E7).
* +0 non-zero = show the second value; +1..+3 first value digits; +4..+6 second value digits.
bonus_setting_tbl
        FCB    $01,$03,$00,$00,$07,$00,$00 ; F96D
        FCB    $01,$04,$00,$00,$08,$00,$00 ; F974
        FCB    $00,$04,$00,$00,$00,$00,$00 ; F97B
        FCB    $00,$05,$00,$00,$00,$00,$00 ; F982

* test_page5_step_tbl: steps of page 5 (sound check)
test_page5_step_tbl
        FDB    sound_page_draw          ; F989
        FDB    sound_page_play_next     ; F98B
        FDB    test_restart_pages       ; F98D

* ---- Test screen text, drawn by $B73B (B = colour). Record: video RAM address, characters
* stored as ASCII - $30 ('@' shows as a space); '/' starts another record, '?' ends the text.
* Each following address advances by -$20 per character.
txt_io_test_coin1
        FDB    vram_3EE0                ; F98F  I/O test header with COIN COUNTER1
        FCC    "IO@TEST/"               ; F991
        FDB    vram_3EDE                ; F999
        FCC    "@@@@@@@@@@@@@/"         ; F99B
        FDB    vram_3EAF                ; F9A9
        FCC    /COIN@COUNTER1?/         ; F9AB
        FCB    $00                      ; F9B9  zero byte after the terminator, not read
txt_io_test_coin2
        FDB    vram_3EE0                ; F9BA  I/O test header with COIN COUNTER2
        FCC    "IO@TEST/"               ; F9BC
        FDB    vram_3EDE                ; F9C4
        FCC    "@@@@@@@@@@@@@/"         ; F9C6
        FDB    vram_3EAF                ; F9D4
        FCC    /COIN@COUNTER2?/         ; F9D6
        FCB    $00                      ; F9E4  zero byte after the terminator, not read
txt_io_test_inputs
        FDB    vram_3EE0                ; F9E5  I/O test input labels
        FCC    "IO@TEST/"               ; F9E7
        FDB    vram_3F65                ; F9EF
        FCC    "1P@LEFT/"               ; F9F1
        FDB    vram_3F67                ; F9F9
        FCC    "1P@RIGHT/"              ; F9FB
        FDB    vram_3F69                ; FA04
        FCC    "1P@UP/"                 ; FA06
        FDB    vram_3F6B                ; FA0C
        FCC    "1P@DOWN/"               ; FA0E
        FDB    vram_3F6D                ; FA16
        FCC    "1P@ATTACK/"             ; FA18
        FDB    vram_3F6F                ; FA22
        FCC    "1P@JUMP/"               ; FA24
        FDB    vram_3DC5                ; FA2C
        FCC    "2P@LEFT/"               ; FA2E
        FDB    vram_3DC7                ; FA36
        FCC    "2P@RIGHT/"              ; FA38
        FDB    vram_3DC9                ; FA41
        FCC    "2P@UP/"                 ; FA43
        FDB    vram_3DCB                ; FA49
        FCC    "2P@DOWN/"               ; FA4B
        FDB    vram_3DCD                ; FA53
        FCC    "2P@ATTACK/"             ; FA55
        FDB    vram_3DCF                ; FA5F
        FCC    "2P@JUMP/"               ; FA61
        FDB    vram_3EB4                ; FA69
        FCC    "COIN1/"                 ; FA6B
        FDB    vram_3EB6                ; FA71
        FCC    "COIN2/"                 ; FA73
        FDB    vram_3EB8                ; FA79
        FCC    "SERVICE/"               ; FA7B
        FDB    vram_3EBA                ; FA83
        FCC    "1P@START/"              ; FA85
        FDB    vram_3EDE                ; FA8E
        FCC    "@@@@@@@@@@@@@/"         ; FA90
        FDB    vram_3EBC                ; FA9E
        FCC    /2P@START?/              ; FAA0
        FCB    $00                      ; FAA9  zero byte after the terminator, not read
txt_dipsw_labels
        FDB    vram_3EC3                ; FAAA  dip switch screen labels
        FCC    "DIPSW@@@SELECT/"        ; FAAC
        FDB    vram_3F6B                ; FABB
        FCC    "BONUS@@POINT/"          ; FABD
        FDB    vram_3ECE                ; FACA
        FCC    "FIRST/"                 ; FACC
        FDB    vram_3D4E                ; FAD2
        FCC    "00@POINTS/"             ; FAD4
        FDB    vram_3F74                ; FADE
        FCC    "DEMO@@SOUND/"           ; FAE0
        FDB    vram_3F3C                ; FAEC
        FCC    "LEVEL/"                 ; FAEE
        FDB    vram_3F76                ; FAF4
        FCC    "PLAYER/"                ; FAF6
        FDB    vram_3EDE                ; FAFD
        FCC    /@@@@@@@@@@@@@?/         ; FAFF
        FCB    $00                      ; FB0D  zero byte after the terminator, not read
txt_cabinet_table
        FDB    vram_3F38                ; FB0E
        FCC    /TABLE@@@?/              ; FB10
txt_cabinet_upright
        FDB    vram_3F38                ; FB19
        FCC    /UP@RIGHT?/              ; FB1B
txt_free_play
        FDB    vram_3F66                ; FB24
        FCC    "FREE@@PLAY@@@@@@@@@@@@@/" ; FB26
        FDB    vram_3F68                ; FB3E
        FCC    /@@@@@@@@@@@@@@@@@@@@@@@?/ ; FB40
txt_coin2_invalid
        FDB    vram_3F68                ; FB58
        FCC    /COIN2@@INVALIDITY@@@@@@?/ ; FB5A
txt_coin1_setting
        FDB    vram_3F66                ; FB72
        FCC    "COIN1@@/"               ; FB74
        FDB    vram_3E66                ; FB7C
        FCC    "@@COIN@@/"              ; FB7E
        FDB    vram_3D46                ; FB87
        FCC    /@@PLAY?/                ; FB89
txt_coin2_setting
        FDB    vram_3F68                ; FB90
        FCC    "COIN2@@/"               ; FB92
        FDB    vram_3E68                ; FB9A
        FCC    "@@COIN@@/"              ; FB9C
        FDB    vram_3D48                ; FBA5
        FCC    /@@PLAY?/                ; FBA7
txt_demo_sound_on
        FDB    vram_3DB4                ; FBAE
        FCC    /ON@?/                   ; FBB0
txt_demo_sound_off
        FDB    vram_3DB4                ; FBB4
        FCC    /OFF?/                   ; FBB6
txt_every_points
        FDB    vram_3ED2                ; FBBA
        FCC    "EVERY/"                 ; FBBC
        FDB    vram_3D52                ; FBC2
        FCC    /00@POINTS?/             ; FBC4

* a further text ("ONLY") with no reader found
txt_only_unused
        FDB    vram_3CF2                ; FBCE
        FCC    /ONLY?/                  ; FBD0

* txt_difficulty: 4 texts of 15 bytes, selected by (DSW2 & $60) >> 5 ($B696)
txt_difficulty
        FDB    vram_3E5C                ; FBD5
        FCC    /1@EASY@@@@@@?/          ; FBD7
        FDB    vram_3E5C                ; FBE4
        FCC    /2@@@@@@@@@@@?/          ; FBE6
        FDB    vram_3E5C                ; FBF3
        FCC    /3@@@@@@@@@@@?/          ; FBF5
        FDB    vram_3E5C                ; FC02
        FCC    /4@DIFFICULTY?/          ; FC04
txt_sound_check
        FDB    vram_3EAF                ; FC11
        FCC    /SOUND@CHECK?/           ; FC13
txt_colour_check
        FDB    vram_3EA1                ; FC1F
        FCC    "COLOR@CHECK/"           ; FC21
        FDB    vram_3EA4                ; FC2D
        FCC    "VRAM@COLOR/"            ; FC2F
        FDB    vram_3EB1                ; FC3A
        FCC    /OBJ@@COLOR?/            ; FC3C

* Zero-terminated tile strings (ASCII - $30, $10 = space) for the RAM failure screen ($B811)
txt_ram_check
        FCB    $22,$11,$1D,$10,$13,$18,$15,$13,$1B,$00 ; FC47  "RAM CHECK"
txt_ram1_bad
        FCB    $22,$11,$1D,$01,$10,$12,$11,$14,$00 ; FC51  "RAM1 BAD"

* second "RAM1 BAD" string: no reader found
txt_ram1_bad_unused
        FCB    $22,$11,$1D,$01,$10,$12,$11,$14,$00 ; FC5A

* rom_checksum_tbl: expected 16-bit byte sums of $6000-$7FFF, $8000-$BFFF, $C000-$FFFF ($B98D).
* All three match this image (checked independently by summing the dump).
rom_checksum_tbl
        FDB    $9047                    ; FC63
        FDB    $1D2E                    ; FC65
        FDB    $7BB9                    ; FC67

* 2 bytes with no reader. They balance the third checksum, whose own value lies inside the summed ROM
unknown_fc69
        FCB    $80,$85                  ; FC69
        FILL   $FF,$FFF0-*              ; FC6B

* 6809 vectors: reserved, SWI3, SWI2, FIRQ, IRQ, SWI, NMI, RESET
vectors FDB    reset                    ; FFF0
        FDB    reset                    ; FFF2
        FDB    reset                    ; FFF4
        FDB    reset                    ; FFF6
        FDB    irq_handler              ; FFF8
        FDB    reset                    ; FFFA
        FDB    nmi_handler              ; FFFC
        FDB    reset                    ; FFFE
