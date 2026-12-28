* bank0_spawn - starts at $5F85

* Called once per pass by the main loop: work off the enemy scripts and item lists of the section, then start the waiting enemies whose
* trigger is reached. During the stage end sequence the lists of the next mission are loaded already. U kept.
enemies_spawn
        PSHS   U                        ; 5F85 3440
        LDA    stage_end_phase          ; 5F87 b60e2d  0 = no stage end sequence, $FF = sequence over
        BEQ    b0_loc_5FAC              ; 5F8A 2720
        CMPA   #$FF                     ; 5F8C 81ff
        BEQ    b0_loc_5FC0              ; 5F8E 2730
        LDA    <mission                 ; 5F90 9636  A:B = mission and area
        LDB    <area_no                 ; 5F92 d638
        CMPD   #$0204                   ; 5F94 10830204  mission 2 area 4 has no walk to the next mission
        BEQ    b0_loc_5FAC              ; 5F98 2712
        LDA    <mission                 ; 5F9A 9636  during the stage end sequence use the lists of the next mission; after mission 3 that is 4, which has no lists
        INCA                            ; 5F9C 4c
        CLRB                            ; 5F9D 5f
        CMPD   spawn_mission            ; 5F9E 10b30b04  loaded already
        BEQ    b0_loc_5FC0              ; 5FA2 271c  lists are loaded: go on
        STD    spawn_mission            ; 5FA4 fd0b04
        CLR    spawn_flags              ; 5FA7 7f0aae  run the script again
        BRA    b0_loc_5FC0              ; 5FAA 2014
b0_loc_5FAC
        LDA    <mission                 ; 5FAC 9636  normal play: compare with the area whose lists are loaded
        LDB    <area_no                 ; 5FAE d638
        CMPD   spawn_mission            ; 5FB0 10b30b04
        BLS    b0_loc_5FC0              ; 5FB4 230a  only forward, an area is filled once
        LDA    <mission                 ; 5FB6 9636
        LDB    <area_no                 ; 5FB8 d638
        STD    spawn_mission            ; 5FBA fd0b04
        CLR    spawn_flags              ; 5FBD 7f0aae  all flags off: script and items run again
b0_loc_5FC0
        LDA    stage_ending             ; 5FC0 b60e52  not 0 during the stage end sequence: go on in spite of a dead boss
        BNE    b0_loc_5FCA              ; 5FC3 2605
        LDA    stage_flags              ; 5FC5 b609f2  b7 = the boss is gone
        BMI    b0_loc_5FF1              ; 5FC8 2b27  no more enemies
b0_loc_5FCA
        JSR    section_spawn            ; 5FCA bd60ee  enemies at fixed places
        JSR    zone_spawn               ; 5FCD bd5ff7  enemies that come in at the edges of the picture
        JSR    items_place              ; 5FD0 bd78a2  items that lie around
        JSR    boss_spawn               ; 5FD3 bd64e0  boss of missions 1 and 3
        JSR    boss_spawn_m0            ; 5FD6 bd6487  boss of mission 0
        LDX    #enemies                 ; 5FD9 8e045e
b0_loc_5FDC
        LDA    ,X                       ; 5FDC a684  b7 = in use, b4 = waiting for its trigger
        BITA   #$80                     ; 5FDE 8580  record in use
        BEQ    b0_loc_5FE9              ; 5FE0 2707
        BITA   #$10                     ; 5FE2 8510  waits for its trigger
        BEQ    b0_loc_5FE9              ; 5FE4 2703  it moves on its own already
        JSR    spawn_trigger            ; 5FE6 bd61ec
b0_loc_5FE9
        LEAX   <$55,X                   ; 5FE9 308855
        CMPX   #$075B                   ; 5FEC 8c075b  all 9 records, the boss included
        BNE    b0_loc_5FDC              ; 5FEF 26eb
b0_loc_5FF1
        PULS   U,PC                     ; 5FF1 35c0

* Not referenced by any code or table; meaning unknown.
        FCB    $04,$08,$14,$1A          ; 5FF3

* Enemies that appear just outside the picture, by zone of cam_x. Each list is worked off once: at most zone_limit of them live at the
* same time, the rest waits in zone_resume. Going back does not start an old zone again. U kept.
zone_spawn
        PSHS   U                        ; 5FF7 3440
        LDA    zone_flags               ; 5FF9 b60ab6
        BMI    b0_loc_6006              ; 5FFC 2b08  b7 = table pointer is set
        LDY    #zone_spawn_tbl          ; 5FFE 108e66d2  first zone
        STY    zone_entry               ; 6002 10bf0aba
b0_loc_6006
        LDY    zone_entry               ; 6006 10be0aba
b0_loc_600A
        LDD    <cam_x                   ; 600A dc3c
        CMPD   ,Y                       ; 600C 10a3a4  find the zone that holds cam_x
        BCC    b0_loc_6015              ; 600F 2404
        LEAY   <<-4,Y                   ; 6011 313c  one zone back. Never executed: in no mission the camera returns into an earlier zone
        BRA    b0_loc_600A              ; 6013 20f5
b0_loc_6015
        CMPD   <<4,Y                    ; 6015 10a324  start of the next zone
        BCS    b0_loc_601E              ; 6018 2504  cam_x is inside this zone
        LEAY   <<4,Y                    ; 601A 3124  one zone on
        BRA    b0_loc_600A              ; 601C 20ec
b0_loc_601E
        CMPY   zone_entry               ; 601E 10bc0aba  Y = zone of the camera
        BLS    b0_loc_6035              ; 6022 2311  no new zone
        STY    zone_entry               ; 6024 10bf0aba  a new zone begins
        LDY    <<2,Y                    ; 6028 10ae22  its list
        LDA    zone_flags               ; 602B b60ab6
        ANDA   #$80                     ; 602E 8480  forget the rest of the old list
        STA    zone_flags               ; 6030 b70ab6
        BRA    b0_loc_604A              ; 6033 2015
b0_loc_6035
        LDY    <<2,Y                    ; 6035 10ae22  list from the start
        LDA    zone_flags               ; 6038 b60ab6
        BPL    b0_loc_604A              ; 603B 2a0d  very first pass
        LDA    zone_flags               ; 603D b60ab6
        ANDA   #$40                     ; 6040 8440
        LBEQ   b0_loc_60E4              ; 6042 1027009e  the list is finished
        LDY    zone_resume              ; 6046 10be0ab7  go on where the limit stopped it. Never executed: no list of the ROM is longer than its limit
b0_loc_604A
        LDX    #enemies                 ; 604A 8e045e  X = enemy record to try
b0_loc_604D
        LDA    ,Y                       ; 604D a6a4
        CMPA   #$FF                     ; 604F 81ff  $FF: end of the list
        LBEQ   b0_loc_60DC              ; 6051 10270087  finished
        CMPA   #$FC                     ; 6055 81fc  $FC n: camera relative enemies, at most n alive
        BNE    b0_loc_606C              ; 6057 2613
        LDA    zone_flags               ; 6059 b60ab6
        ORA    #$40                     ; 605C 8a40  b6 = list not finished
        STA    zone_flags               ; 605E b70ab6
        LEAY   <<1,Y                    ; 6061 3121
        LDA    ,Y                       ; 6063 a6a4
        STA    zone_limit               ; 6065 b70ab9  n
        LEAY   <<1,Y                    ; 6068 3121
        BRA    b0_loc_604D              ; 606A 20e1
b0_loc_606C
        CMPA   #$FB                     ; 606C 81fb  $FB pointer: go on there
        BNE    b0_loc_6075              ; 606E 2605
        LDY    <<1,Y                    ; 6070 10ae21  never executed, the command is not used
        BRA    b0_loc_604D              ; 6073 20d8
b0_loc_6075
        LDA    zone_flags               ; 6075 b60ab6
        ANDA   #$40                     ; 6078 8440
        BEQ    b0_loc_60E4              ; 607A 2768  list without $FC: ignored
        LDA    enemy_flag45_n           ; 607C b60ab5  limit reached: go on here later
        CMPA   zone_limit               ; 607F b10ab9  as many as allowed are alive: go on later
        BCC    b0_loc_60CE              ; 6082 244a  wait until one of them is gone
        LDA    ,X                       ; 6084 a684
        ANDA   #$80                     ; 6086 8480  b7 = record in use
        BNE    b0_loc_60C6              ; 6088 263c  try the next record
        STY    <$43,X                   ; 608A 10af8843  +$43 = pointer to the spawn record
        LDA    ,X                       ; 608E a684
        ORA    #$91                     ; 6090 8a91  active, waiting for its trigger; not in play
        STA    ,X                       ; 6092 a784
        INC    enemy_count              ; 6094 7c09ef  counts as alive from now on
        CLR    <$47,X                   ; 6097 6f8847  no group delay
        CLR    <$46,X                   ; 609A 6f8846  no delay
        CLR    <$4A,X                   ; 609D 6f884a  spawn record not unpacked
        CLR    <$45,X                   ; 60A0 6f8845
        LDA    zone_flags               ; 60A3 b60ab6
        ANDA   #$40                     ; 60A6 8440
        BEQ    b0_loc_60B0              ; 60A8 2706  always set here
        DEC    <$45,X                   ; 60AA 6a8845  +$45 not 0 = x is relative to the camera
        INC    enemy_flag45_n           ; 60AD 7c0ab5  counted separately, see zone_limit
b0_loc_60B0
        LDA    <<4,Y                    ; 60B0 a624
        ANDA   #$40                     ; 60B2 8440  b6 of byte 4: $100 further right
        ANDCC  #$FE                     ; 60B4 1cfe
        LSLA                            ; 60B6 48  b6 to bit 0 of A
        LSLA                            ; 60B7 48
        ROLA                            ; 60B8 49
        CLRB                            ; 60B9 5f
        ADDD   <cam_x                   ; 60BA d33c  together with the +$30 a little inside the left edge
        ADDD   #$0030                   ; 60BC c30030
        STA    <$48,X                   ; 60BF a78848  +$48/+$49 = cam_x + $30 (+$100); nobody reads them of an enemy
        LEAY   <<$0A,Y                  ; 60C2 312a  next record of the list
        BRA    b0_loc_604D              ; 60C4 2087
b0_loc_60C6
        LEAX   <$55,X                   ; 60C6 308855
        CMPX   #$0706                   ; 60C9 8c0706
        BCS    b0_loc_6075              ; 60CC 25a7  records 0-7
b0_loc_60CE
        STY    zone_resume              ; 60CE 10bf0ab7  no room: remember the place. Never executed, see b0:6046
        LDA    zone_flags               ; 60D2 b60ab6
        ORA    #$20                     ; 60D5 8a20  b5 is never read
        STA    zone_flags               ; 60D7 b70ab6
        BRA    b0_loc_60E4              ; 60DA 2008
b0_loc_60DC
        LDA    zone_flags               ; 60DC b60ab6
        ANDA   #$9F                     ; 60DF 849f  end of the list: b6 and b5 off
        STA    zone_flags               ; 60E1 b70ab6
b0_loc_60E4
        LDA    zone_flags               ; 60E4 b60ab6
        ORA    #$80                     ; 60E7 8a80  b7 = zone has been looked at
        STA    zone_flags               ; 60E9 b70ab6
        PULS   U,PC                     ; 60EC 35c0

* Once per section: create an enemy, waiting for its trigger, for every record of the script of spawn_mission and spawn_section. U kept.
* Spawn record, 10 bytes: 0 x low, 1 y low, 2 delay (b7-4, in 16 passes) and y high (b3-0), 3 trigger distance / 8,
* 4 type index (b4-0), b5 trigger side, b6 for +$48, 5 first state, 6 b7-6 for +$3E, b5-3 entrance number +$4B, b1-0 z high,
* 7 z low, 8 b7-6 for +$17 (b7 boss), b5 pose $67, b3-0 item code, 9 x high.
* Commands: $FF end, $FE n group of n, $FD and $FC skipped here, $FB pointer = go on there. The ROM uses only $FF.
section_spawn
        PSHS   U                        ; 60EE 3440
        LDA    spawn_flags              ; 60F0 b60aae
        LBMI   b0_loc_61EA              ; 60F3 102b00f3  b7 = done for this section
        LDA    spawn_mission            ; 60F7 b60b04  by mission. For 4 (stage end after the last boss) the table is too short: Y becomes $2030, see the bugs file
        LSLA                            ; 60FA 48
        LDY    #spawn_script_tbl        ; 60FB 108e6552
        LDY    A,Y                      ; 60FF 10aea6  list of the sections
        LDA    spawn_section            ; 6102 b60b05  by section
        LSLA                            ; 6105 48
        LDY    A,Y                      ; 6106 10aea6  Y = script
        LDX    #enemies                 ; 6109 8e045e
b0_loc_610C
        LDA    ,Y                       ; 610C a6a4  next entry; Y may be $2030, the RAM of the sprite CPU, which reads as $FF while that CPU runs
        CMPA   #$FF                     ; 610E 81ff  $FF: end
        LBEQ   b0_loc_61DA              ; 6110 102700c6
        CMPA   #$FE                     ; 6114 81fe  $FE n: the next n enemies follow each other
        BNE    b0_loc_6129              ; 6116 2611
        LDA    spawn_flags              ; 6118 b60aae  not used by any script: never executed
        ANDA   #$F0                     ; 611B 84f0
        ORA    <<1,Y                    ; 611D aa21  b3-0 = members
        ORA    #$10                     ; 611F 8a10  b4 = group running
        STA    spawn_flags              ; 6121 b70aae
        LEAY   <<2,Y                    ; 6124 3122
        LBRA   b0_loc_610C              ; 6126 16ffe3
b0_loc_6129
        CMPA   #$FD                     ; 6129 81fd  $FD: ignored
        BNE    b0_loc_6131              ; 612B 2604
        LEAY   <<1,Y                    ; 612D 3121  never executed
        BRA    b0_loc_610C              ; 612F 20db
b0_loc_6131
        CMPA   #$FC                     ; 6131 81fc  $FC: skipped, here without its argument
        BNE    b0_loc_6139              ; 6133 2604
        LEAY   <<1,Y                    ; 6135 3121  never executed
        BRA    b0_loc_610C              ; 6137 20d3
b0_loc_6139
        CMPA   #$FB                     ; 6139 81fb  $FB: jump
        BNE    b0_loc_6142              ; 613B 2605  jump
        LDY    <<1,Y                    ; 613D 10ae21  never executed
        BRA    b0_loc_610C              ; 6140 20ca
b0_loc_6142
        LDA    spawn_flags              ; 6142 b60aae
        ANDA   #$40                     ; 6145 8440  b6 as limit switch; always 0 here, items_place sets it after this routine
        BEQ    b0_loc_6151              ; 6147 2708
        LDA    enemy_flag45_n           ; 6149 b60ab5  never executed for that reason
        CMPA   spawn_limit              ; 614C b10ab4  always 0
        BCC    b0_loc_61CC              ; 614F 247b
b0_loc_6151
        LDA    ,X                       ; 6151 a684  b7 = record in use
        ANDA   #$80                     ; 6153 8480
        BNE    b0_loc_61C2              ; 6155 266b
        STY    <$43,X                   ; 6157 10af8843  +$43 = pointer to the spawn record
        LDA    ,X                       ; 615B a684
        ORA    #$91                     ; 615D 8a91  active, waiting for its trigger; not in play
        STA    ,X                       ; 615F a784
        LDA    #$07                     ; 6161 8607  pose 7 = standing
        STA    <<2,X                    ; 6163 a702
        INC    enemy_count              ; 6165 7c09ef  counts as alive from now on
        LDA    #$00                     ; 6168 8600
        STA    <$47,X                   ; 616A a78847  no group delay
        STA    <$46,X                   ; 616D a78846  no delay
        STA    <$4A,X                   ; 6170 a7884a  spawn record not unpacked
        STA    <$45,X                   ; 6173 a78845  fixed position
        LDA    spawn_flags              ; 6176 b60aae
        ANDA   #$40                     ; 6179 8440
        BEQ    b0_loc_6183              ; 617B 2706  always 0, see b0:6145
        DEC    <$45,X                   ; 617D 6a8845  never executed
        INC    enemy_flag45_n           ; 6180 7c0ab5
b0_loc_6183
        LDA    <<4,Y                    ; 6183 a624
        ANDA   #$40                     ; 6185 8440  b6 of byte 4 to bit 0 of A
        ANDCC  #$FE                     ; 6187 1cfe
        LSLA                            ; 6189 48
        LSLA                            ; 618A 48
        ROLA                            ; 618B 49
        ADDA   spawn_x_base             ; 618C bb0aaf  always 0
        STA    <$48,X                   ; 618F a78848  +$48/+$49: nobody reads them of an enemy
        CLR    <$49,X                   ; 6192 6f8849
        LDA    spawn_flags              ; 6195 b60aae
        ANDA   #$10                     ; 6198 8410
        BEQ    b0_loc_61BD              ; 619A 2721  not in a group
        DEC    <$49,X                   ; 619C 6a8849  never executed, no groups
        LDA    spawn_group_pos          ; 619F b60ab3  +$47 = position in the group, 8 passes each
        STA    <$47,X                   ; 61A2 a78847
        INC    spawn_group_pos          ; 61A5 7c0ab3
        DEC    spawn_flags              ; 61A8 7a0aae  one member less to come
        LDA    spawn_flags              ; 61AB b60aae
        ANDA   #$0F                     ; 61AE 840f
        BNE    b0_loc_6142              ; 61B0 2690  more members
        LDA    spawn_flags              ; 61B2 b60aae
        ANDA   #$EF                     ; 61B5 84ef  group complete
        STA    spawn_flags              ; 61B7 b70aae
        CLR    spawn_group_pos          ; 61BA 7f0ab3
b0_loc_61BD
        LEAY   <<$0A,Y                  ; 61BD 312a  next record of the script
        LBRA   b0_loc_610C              ; 61BF 16ff4a
b0_loc_61C2
        LEAX   <$55,X                   ; 61C2 308855
        CMPX   #$0706                   ; 61C5 8c0706  record 9 = boss
        LBCS   b0_loc_6142              ; 61C8 1025ff76  try the next of the 8 records
b0_loc_61CC
        STY    spawn_resume             ; 61CC 10bf0ab0  no free record: the rest of the script is lost, spawn_resume is never read. Never executed, enough records are free at each new section
        LDA    spawn_flags              ; 61D0 b60aae
        ORA    #$20                     ; 61D3 8a20  b5 = stopped; never read
        STA    spawn_flags              ; 61D5 b70aae
        BRA    b0_loc_61E2              ; 61D8 2008
b0_loc_61DA
        LDA    spawn_flags              ; 61DA b60aae
        ANDA   #$9F                     ; 61DD 849f  end: b6 and b5 off
        STA    spawn_flags              ; 61DF b70aae
b0_loc_61E2
        LDA    spawn_flags              ; 61E2 b60aae
        ORA    #$80                     ; 61E5 8a80  b7 = done for this section
        STA    spawn_flags              ; 61E7 b70aae
b0_loc_61EA
        PULS   U,PC                     ; 61EA 35c0

* Enemy X waits (b4 of +0). Unpack its spawn record once, then watch trigger and delay; at the end put it into play (b6).
* +$4A: b4 = record unpacked, b7 = started. +$46 = delay in passes, +$47 = position in the group. X, U kept.
spawn_trigger
        PSHS   U,X                      ; 61EC 3450
        LEAS   <<-4,S                   ; 61EE 327c  locals: 0-1 distance, 2 side
        LDY    <$43,X                   ; 61F0 10ae8843  Y = spawn record
        LDA    <$4A,X                   ; 61F4 a6884a
        BITA   #$90                     ; 61F7 8590  b7 and b4 at once: N = started, not zero = unpacked
        LBMI   b0_loc_633A              ; 61F9 102b013d  b7: started already
        BNE    b0_loc_627E              ; 61FD 267f  b4: unpacked already
        LDA    <$45,X                   ; 61FF a68845
        BNE    b0_loc_6219              ; 6202 2615  camera relative ones get x and y when they start; object_reset is skipped as well, so old fields of the record stay
        JSR    object_reset             ; 6204 bd6350
        LDA    <<9,Y                    ; 6207 a629  x = byte 9 : byte 0
        LDB    ,Y                       ; 6209 e6a4
        STD    <<4,X                    ; 620B ed04
        CLR    <<$0A,X                  ; 620D 6f0a
        LDD    <<1,Y                    ; 620F ec21  y = b3-0 of byte 2 : byte 1
        EXG    A,B                      ; 6211 1e89
        ANDA   #$0F                     ; 6213 840f
        STD    <<6,X                    ; 6215 ed06
        CLR    <<$0B,X                  ; 6217 6f0b
b0_loc_6219
        LDD    <<6,Y                    ; 6219 ec26  z = b1-0 of byte 6 : byte 7
        ANDA   #$03                     ; 621B 8403
        STD    <<8,X                    ; 621D ed08
        CLR    <<$0C,X                  ; 621F 6f0c
        LDA    <<2,Y                    ; 6221 a622
        ANDA   #$F0                     ; 6223 84f0
        STA    <$46,X                   ; 6225 a78846  delay in passes, multiple of 16; 0 in all records of the ROM
        LDA    <<4,Y                    ; 6228 a624
        ANDA   #$1F                     ; 622A 841f  type index
        STA    <$17,X                   ; 622C a78817  +$17 = type index, 0 = type 2
        LDU    #enemy_type_tbl          ; 622F ce6345
        LDB    A,U                      ; 6232 e6c6
        STB    <<1,X                    ; 6234 e701  +1 = type
        LDA    #$80                     ; 6236 8680  looks to the left
        STA    <<3,X                    ; 6238 a703
        LDA    <<8,Y                    ; 623A a628
        ANDA   #$C0                     ; 623C 84c0  b7 = boss, b6 without a reader
        ORA    <$17,X                   ; 623E aa8817  on top of the type index
        STA    <$17,X                   ; 6241 a78817
        LDA    <<6,Y                    ; 6244 a626
        TFR    A,B                      ; 6246 1f89  b7-6 of byte 6 to bits 1-0
        ROLB                            ; 6248 59
        ROLB                            ; 6249 59
        ROLB                            ; 624A 59
        ANDB   #$03                     ; 624B c403
        STB    <$3E,X                   ; 624D e7883e  0 in all records of the ROM
        LSRA                            ; 6250 44
        LSRA                            ; 6251 44
        LSRA                            ; 6252 44
        ANDA   #$07                     ; 6253 8407  b5-3 = number of the entrance
        STA    <$4B,X                   ; 6255 a7884b  +$4B: used by the states $10 and $13-$15
        LDA    <<8,Y                    ; 6258 a628  carried item
        ANDA   #$0F                     ; 625A 840f  item in the hand
        JSR    give_item                ; 625C bd6394  code 0 = nothing
        LDA    <<5,Y                    ; 625F a625  first state
        STA    <$1B,X                   ; 6261 a7881b
        BPL    b0_loc_6276              ; 6264 2a10  b7: random state from a list. No record of the ROM uses it, and the table read is that of the zones: never executed
        LSLA                            ; 6266 48
        LDU    #zone_spawn_tbl          ; 6267 ce66d2
        LDU    A,U                      ; 626A eec6
        JSR    random                   ; 626C bd45b1
        ANDA   ,U+                      ; 626F a4c0  first byte of the list = mask
        LDA    A,U                      ; 6271 a6c6
        STA    <$1B,X                   ; 6273 a7881b
b0_loc_6276
        LDA    <$4A,X                   ; 6276 a6884a
        ORA    #$10                     ; 6279 8a10  b4 = unpacked
        STA    <$4A,X                   ; 627B a7884a
b0_loc_627E
        LDA    <$45,X                   ; 627E a68845
        BNE    b0_loc_62D8              ; 6281 2655  camera relative: no trigger, it starts at once
        CLR    <<2,S                    ; 6283 6f62  side 0 = enemy is right of cam_x
        LDD    <<4,X                    ; 6285 ec04
        SUBD   <cam_x                   ; 6287 933c  distance from the left edge of the picture
        BPL    b0_loc_6296              ; 6289 2a0b
        STD    ,S                       ; 628B ede4  enemy is left of the picture. Never executed: the enemies start before the camera reaches them
        LDA    #$20                     ; 628D 8620  side $20 = enemy is left of cam_x
        STA    <<2,S                    ; 628F a762
        LDD    #$0000                   ; 6291 cc0000  absolute value
        SUBD   ,S                       ; 6294 a3e4
b0_loc_6296
        STD    ,S                       ; 6296 ede4
        LDA    <<4,Y                    ; 6298 a624
        EORA   <<2,S                    ; 629A a862
        ANDA   #$20                     ; 629C 8420  b5 of byte 4 = the enemy waits on the left side
        LBNE   b0_loc_633A              ; 629E 10260098  wrong side: keep waiting
        CLRA                            ; 62A2 4f
        LDB    <<3,Y                    ; 62A3 e623
        LSLB                            ; 62A5 58  distance / 8; $24 = 288 pixels in all records, that is 32 pixels outside of the right edge
        ROLA                            ; 62A6 49
        LSLB                            ; 62A7 58
        ROLA                            ; 62A8 49
        LSLB                            ; 62A9 58
        ROLA                            ; 62AA 49
        CMPD   ,S                       ; 62AB 10a3e4  carry is kept by the next two instructions
        LDA    <<4,Y                    ; 62AE a624
        ANDA   #$20                     ; 62B0 8420
        BNE    b0_loc_62BA              ; 62B2 2606  b5 selects the side of the test
        LBCS   b0_loc_633A              ; 62B4 10250082  too far away: keep waiting
        BRA    b0_loc_62BE              ; 62B8 2004
b0_loc_62BA
        LBCC   b0_loc_633A              ; 62BA 1024007c  enemy on the left side: starts when it is further away than the distance. Not used in the ROM
b0_loc_62BE
        BRA    b0_loc_62D8              ; 62BE 2018  skips the test in depth

* Not reached: a second trigger, start only when |y - (cam_y + $60)| is below $A0.
        LDD    <cam_y                   ; 62C0 dc3f  middle of the playing field
        ADDD   #$0060                   ; 62C2 c30060
        SUBD   <<6,X                    ; 62C5 a306
        BPL    b0_loc_62D0              ; 62C7 2a07  absolute value
        STD    ,S                       ; 62C9 ede4
        LDD    #$0000                   ; 62CB cc0000
        SUBD   ,S                       ; 62CE a3e4
b0_loc_62D0
        CMPD   #$00A0                   ; 62D0 108300a0  160 pixels
        LBCC   b0_loc_633A              ; 62D4 10240062
b0_loc_62D8
        LDA    <$46,X                   ; 62D8 a68846
        BEQ    b0_loc_62E2              ; 62DB 2705  delay over
        DEC    <$46,X                   ; 62DD 6a8846  never executed: no record has a delay
        BRA    b0_loc_633A              ; 62E0 2058
b0_loc_62E2
        LDA    stage_end_phase          ; 62E2 b60e2d  not during the stage end sequence
        BNE    b0_loc_633A              ; 62E5 2653  not during the stage end sequence
        LDA    <$47,X                   ; 62E7 a68847
        BEQ    b0_loc_62F6              ; 62EA 270a  not in a group
        DEC    <$47,X                   ; 62EC 6a8847  never executed: no groups
        LDA    #$08                     ; 62EF 8608  8 passes per position in the group
        STA    <$46,X                   ; 62F1 a78846
        BRA    b0_loc_633A              ; 62F4 2044
b0_loc_62F6
        LDA    <$45,X                   ; 62F6 a68845
        BEQ    b0_loc_6317              ; 62F9 271c  fixed position: x and y are set already
        LDD    <cam_x                   ; 62FB dc3c  camera relative: x = cam_x + $100 + byte 0 (signed)
        INCA                            ; 62FD 4c  camera relative: x = cam_x + $100 + byte 0, or cam_x + byte 0 from the left side
        STD    ,S                       ; 62FE ede4
        LDB    ,Y                       ; 6300 e6a4
        LDA    <<4,Y                    ; 6302 a624
        ANDA   #$20                     ; 6304 8420  b5 of byte 4: from the left side
        BEQ    b0_loc_630A              ; 6306 2702
        DEC    ,S                       ; 6308 6ae4  x = cam_x + byte 0
b0_loc_630A
        SEX                             ; 630A 1d
        ADDD   ,S                       ; 630B e3e4  low byte 8 = 8 pixels outside of the right edge, -8 = outside of the left edge
        STD    <<4,X                    ; 630D ed04
        LDA    <<2,Y                    ; 630F a622  y
        ANDA   #$0F                     ; 6311 840f
        LDB    <<1,Y                    ; 6313 e621
        STD    <<6,X                    ; 6315 ed06
b0_loc_6317
        LDA    <<1,X                    ; 6317 a601
        JSR    enemy_energy             ; 6319 bd6419  B = energy by type, mission and difficulty
        STB    <$1F,X                   ; 631C e7881f
        LDA    <mission                 ; 631F 9636
        CMPA   #$01                     ; 6321 8101  the boss of mission 1 is not put into play here: he comes up with the lift (b5:5CBF)
        BNE    b0_loc_632A              ; 6323 2605
        LDA    <$17,X                   ; 6325 a68817
        BMI    b0_loc_6330              ; 6328 2b06  b7 of +$17 = boss
b0_loc_632A
        LDA    ,X                       ; 632A a684
        ORA    #$40                     ; 632C 8a40  b6 = in play; b4 stays set, but b7 of +$4A ends this routine from now on
        STA    ,X                       ; 632E a784
b0_loc_6330
        LDA    <$4A,X                   ; 6330 a6884a
        ANDA   #$EF                     ; 6333 84ef  b4 off
        ORA    #$80                     ; 6335 8a80  b7 = started
        STA    <$4A,X                   ; 6337 a7884a
b0_loc_633A
        LEAS   <<4,S                    ; 633A 3264
        PULS   X,U,PC                   ; 633C 35d0

* Not reached: remove the enemy.
        DEC    enemy_count              ; 633E 7a09ef
        CLR    ,X                       ; 6341 6f84
        BRA    b0_loc_633A              ; 6343 20f5

* Object type by type index +$17.
enemy_type_tbl
        FCB    $02,$03,$04,$05,$06,$07,$08,$09,$0A,$22,$23 ; 6345  0-8: types 2-$0A, 9-$0A: types $22 and $23 (variants of types $0B and $0C in all tables)

* Clear the working fields of enemy X, then runs into object_clear_bits. In: Y spawn record, used only if b4 of +0 is set. Changes A, B.
object_reset
        CLR    <$4B,X                   ; 6350 6f884b  no entrance
        CLR    <$21,X                   ; 6353 6f8821  no item: code 0
        CLR    <$41,X                   ; 6356 6f8841  no item: pointer 0
        CLR    <$42,X                   ; 6359 6f8842
        LDD    #$00FF                   ; 635C cc00ff  +$29 hit number 0, +$2A/+$2B attacker $FF00 = nobody
        STD    <$29,X                   ; 635F ed8829
        STA    <$2B,X                   ; 6362 a7882b
        CLRA                            ; 6365 4f
        STA    <$24,X                   ; 6366 a78824  no hits in a row
        STA    <$25,X                   ; 6369 a78825
        STA    <$2F,X                   ; 636C a7882f  +$2F step of a hold
        STA    <$31,X                   ; 636F a78831  +$31 not on a ladder
        LDA    ,X                       ; 6372 a684
        BITA   #$10                     ; 6374 8510  only an enemy with a spawn record
        BEQ    b0_loc_637E              ; 6376 2706
        LDA    <<8,Y                    ; 6378 a628
        BITA   #$20                     ; 637A 8520  b5 of byte 8: first pose $67 instead of 7
        BNE    b0_loc_6382              ; 637C 2604
b0_loc_637E
        LDA    #$07                     ; 637E 8607  pose 7 = standing
        BRA    b0_loc_6384              ; 6380 2002
b0_loc_6382
        LDA    #$67                     ; 6382 8667  pose $67: figure in an entrance
b0_loc_6384
        STA    <<2,X                    ; 6384 a702

* Clear +$13 to +$16 of record X: attack plan, hit flags, condition, hold bits. Also used for items.
object_clear_bits
        CLRA                            ; 6386 4f
        STA    <$13,X                   ; 6387 a78813
        STA    <$14,X                   ; 638A a78814
        STA    <$15,X                   ; 638D a78815
        STA    <$16,X                   ; 6390 a78816
        RTS                             ; 6393 39

* Create an item in the hand of X. In: A item code 1-7, 0 = none. Without a free item record nothing happens. All registers kept.
give_item
        PSHS   U,Y,X,B,A                ; 6394 3476
        LEAS   <<-1,S                   ; 6396 327f
        STA    ,S                       ; 6398 a7e4
        TSTA                            ; 639A 4d
        BEQ    b0_loc_6405              ; 639B 2768  nothing to give
        LDY    #items                   ; 639D 108e075b
b0_loc_63A1
        LDA    ,Y                       ; 63A1 a6a4
        BPL    b0_loc_63B0              ; 63A3 2a0b  b7 clear: free record
        LEAY   <$21,Y                   ; 63A5 31a821
        CMPY   #$096B                   ; 63A8 108c096b  16 item records
        BNE    b0_loc_63A1              ; 63AC 26f3  next record
        BRA    b0_loc_6405              ; 63AE 2055  all 16 in use: the enemy comes without the item. Not reached in play
b0_loc_63B0
        STY    <$41,X                   ; 63B0 10af8841  +$41 = item carried
        LDA    ,S                       ; 63B4 a6e4
        STA    <$21,X                   ; 63B6 a78821  +$21 = item code
        PSHS   X                        ; 63B9 3410
        LDA    #$80                     ; 63BB 8680
        STA    <$16,Y                   ; 63BD a7a816  b7 = carried
        LDA    #$80                     ; 63C0 8680
        STA    ,Y                       ; 63C2 a7a4  active
        STX    <$1F,Y                   ; 63C4 afa81f  +$1F of the item = owner
        LDD    #$FFFF                   ; 63C7 ccffff
        STD    <<4,Y                    ; 63CA ed24  far outside until the first update places it in the hand
        LDD    #$0000                   ; 63CC cc0000
        STD    <<6,Y                    ; 63CF ed26
        CLR    <<2,Y                    ; 63D1 6f22
        LDA    <<3,X                    ; 63D3 a603
        ANDA   #$80                     ; 63D5 8480  looks the same way as the owner
        STA    <<3,Y                    ; 63D7 a723
        LDA    <$21,X                   ; 63D9 a68821
        LSLA                            ; 63DC 48  item code to kind and type
        LDX    #item_code_tbl           ; 63DD 8e6409
        LEAX   A,X                      ; 63E0 3086
        LDA    ,X+                      ; 63E2 a680
        STA    <$17,Y                   ; 63E4 a7a817  kind
        LDA    ,X+                      ; 63E7 a680
        STA    <<1,Y                    ; 63E9 a721  type = sprite set
        CLR    <$1B,Y                   ; 63EB 6fa81b  state 0 = held
        PULS   X                        ; 63EE 3510
        LDA    <$17,Y                   ; 63F0 a6a817
        ANDA   #$1F                     ; 63F3 841f
        CMPA   #$05                     ; 63F5 8105  kinds 5 (dynamite) and 6 (knife) are thrown: b5 of +$17 of the owner = he takes out a new one (item_refill)
        BEQ    b0_loc_63FD              ; 63F7 2704
        CMPA   #$06                     ; 63F9 8106  knife
        BNE    b0_loc_6405              ; 63FB 2608
b0_loc_63FD
        LDA    <$17,X                   ; 63FD a68817
        ORA    #$20                     ; 6400 8a20  b5 = has more of them
        STA    <$17,X                   ; 6402 a78817
b0_loc_6405
        LEAS   <<1,S                    ; 6405 3261
        PULS   A,B,X,Y,U,PC             ; 6407 35f6

* By item code +$21: item kind (+$17) and item type (+1).
item_code_tbl
        FCB    $00,$00                  ; 6409  code 0: none
        FCB    $06,$0F                  ; 640B  1: knife, kind 6
        FCB    $07,$10                  ; 640D  2: baseball bat, kind 7
        FCB    $00,$0C                  ; 640F  3: kind 0, heavy, never given to an enemy
        FCB    $05,$11                  ; 6411  4: dynamite, kind 5
        FCB    $04,$0D                  ; 6413  5: kind 4, heavy
        FCB    $03,$0E                  ; 6415  6: kind 3, heavy
        FCB    $0E,$12                  ; 6417  7: whip, kind $0E

* In: A type. Out: B = energy by type and spawn_mission plus the bonus for the difficulty. A, X, Y kept.
enemy_energy
        PSHS   Y,X,A                    ; 6419 3432
        JSR    type_to_index            ; 641B bd6480
        SUBA   #$02                     ; 641E 8002  0 = type 2
        BMI    b0_loc_6436              ; 6420 2b14  types 0 and 1 = players
        LDX    #enemy_energy_tbl        ; 6422 8e643a
        LSLA                            ; 6425 48  2 bytes per pointer
        LDX    A,X                      ; 6426 ae86
        LDA    spawn_mission            ; 6428 b60b04  mission of the lists in use
        LDB    A,X                      ; 642B e686
        LDX    #energy_bonus            ; 642D 8e647c
        LDA    <difficulty              ; 6430 9655
        ADDB   A,X                      ; 6432 eb86  0, 4, 8 or 12 more
        BRA    b0_loc_6438              ; 6434 2002
b0_loc_6436
        LDB    #$0A                     ; 6436 c60a  player types get 10. Never executed: no caller asks for a player
b0_loc_6438
        PULS   A,X,Y,PC                 ; 6438 35b2

* By type - 2 (types $22 and $23 follow type $0A): pointer to the energy in the missions 0-3.
enemy_energy_tbl
        FDB    energy_type_2            ; 643A
        FDB    energy_type_3            ; 643C
        FDB    energy_type_4            ; 643E
        FDB    energy_type_5            ; 6440
        FDB    energy_type_6            ; 6442
        FDB    energy_type_7            ; 6444
        FDB    energy_type_8            ; 6446
        FDB    energy_type_9            ; 6448
        FDB    energy_type_A            ; 644A
        FDB    energy_type_22           ; 644C
        FDB    energy_type_23           ; 644E
energy_type_2
        FCB    $3C,$3C,$3C,$3C          ; 6450
energy_type_3
        FCB    $34,$34,$38,$3C          ; 6454
energy_type_4
        FCB    $22,$26,$2C,$2E          ; 6458
energy_type_5
        FCB    $28,$2C,$30,$34          ; 645C
energy_type_6
        FCB    $2C,$30,$32,$38          ; 6460
energy_type_7
        FCB    $30,$34,$38,$3C          ; 6464
energy_type_8
        FCB    $0C,$12,$18,$1E          ; 6468
energy_type_9
        FCB    $0C,$14,$18,$1E          ; 646C
energy_type_A
        FCB    $08,$0C,$10,$14          ; 6470
energy_type_22
        FCB    $10,$16,$1E,$26          ; 6474
energy_type_23
        FCB    $10,$16,$1E,$26          ; 6478

* Added energy by difficulty 0-3.
energy_bonus
        FCB    $00,$04,$08,$0C          ; 647C

* Type in A to table index: types $22 and $23 become $0B and $0C, all others stay.
type_to_index
        CMPA   #$22                     ; 6480 8122
        BCS    b0_loc_6486              ; 6482 2502  below $22: nothing to do
        SUBA   #$17                     ; 6484 8017  $22 becomes $0B
b0_loc_6486
        RTS                             ; 6486 39

* Mission 0 section 2: when 2 or fewer enemies are left create the boss, type 7, at the right side of the picture. Every pass until then.
boss_spawn_m0
        LDA    stage_flags              ; 6487 b609f2
        BITA   #$01                     ; 648A 8501  b0 of stage_flags = boss created
        BNE    b0_loc_64DF              ; 648C 2651  he is here already
        LDD    spawn_mission            ; 648E fc0b04  only this section
        CMPD   #$0002                   ; 6491 10830002
        BNE    b0_loc_64DF              ; 6495 2648
        LDA    enemy_count              ; 6497 b609ef
        CMPA   #$02                     ; 649A 8102
        BHI    b0_loc_64DF              ; 649C 2241  too many others left
        LDX    #enemy9                  ; 649E 8e0706  ninth enemy record
        LDA    #$C1                     ; 64A1 86c1
        STA    ,X                       ; 64A3 a784  active and in play at once, no trigger
        JSR    object_reset             ; 64A5 bd6350
        LDA    #$85                     ; 64A8 8685  type index 5, b7 of +$17 = boss
        STA    <$17,X                   ; 64AA a78817
        ADDA   #$02                     ; 64AD 8b02  type 7, the big enemy
        ANDA   #$7F                     ; 64AF 847f
        STA    <<1,X                    ; 64B1 a701
        JSR    enemy_energy             ; 64B3 bd6419
        STB    <$1F,X                   ; 64B6 e7881f
        LDA    #$00                     ; 64B9 8600  state 0
        STA    <$1B,X                   ; 64BB a7881b
        LDD    <cam_x                   ; 64BE dc3c
        ADDD   #$0108                   ; 64C0 c30108  8 pixels outside of the right edge
        STD    <<4,X                    ; 64C3 ed04
        LDD    #$0140                   ; 64C5 cc0140  depth
        STD    <<6,X                    ; 64C8 ed06
        LDD    #$0100                   ; 64CA cc0100  height of the ground
        STD    <<8,X                    ; 64CD ed08
        LDA    stage_flags              ; 64CF b609f2
        ORA    #$01                     ; 64D2 8a01  only once per section
        STA    stage_flags              ; 64D4 b709f2
        INC    enemy_count              ; 64D7 7c09ef
        LDA    #$03                     ; 64DA 8603  sound 3 = music of the boss
        JSR    sound_play               ; 64DC bd44cd
b0_loc_64DF
        RTS                             ; 64DF 39

* In the last section of the mission put its boss into the ninth record, waiting for its trigger. In missions 1 and 3 only.
boss_spawn
        LDA    stage_flags              ; 64E0 b609f2
        BITA   #$01                     ; 64E3 8501  b0 = boss exists
        BNE    b0_loc_652F              ; 64E5 2648
        LDX    #boss_section_tbl        ; 64E7 8e6530
        LDA    spawn_mission            ; 64EA b60b04
        LDA    A,X                      ; 64ED a686
        CMPA   spawn_section            ; 64EF b10b05  section of the boss
        BNE    b0_loc_652F              ; 64F2 263b  not his section
        LDX    #enemy9                  ; 64F4 8e0706  record 9 is kept for him
        LDY    #boss_script_tbl         ; 64F7 108e6534
        LDA    <mission                 ; 64FB 9636  script by mission, section by spawn_mission: they differ during the stage end sequence, but section 0 is no boss section
        LSLA                            ; 64FD 48
        LDY    A,Y                      ; 64FE 10aea6
        LDA    ,Y                       ; 6501 a6a4
        CMPA   #$FF                     ; 6503 81ff  missions 0 and 2 create their boss elsewhere (b0:6487, b0:55C1)
        BEQ    b0_loc_652F              ; 6505 2728
        STY    <$43,X                   ; 6507 10af8843  +$43 = spawn record, unpacked by spawn_trigger
        LDA    ,X                       ; 650B a684
        ORA    #$91                     ; 650D 8a91  active, waiting for its trigger
        STA    ,X                       ; 650F a784
        INC    enemy_count              ; 6511 7c09ef
        LDA    <<9,Y                    ; 6514 a629
        STA    <$48,X                   ; 6516 a78848  high byte of x; no reader
        LDA    #$00                     ; 6519 8600
        STA    <$47,X                   ; 651B a78847  no group delay
        STA    <$46,X                   ; 651E a78846  no delay
        STA    <$4A,X                   ; 6521 a7884a  record not unpacked
        STA    <$45,X                   ; 6524 a78845  fixed position
        LDA    stage_flags              ; 6527 b609f2
        ORA    #$01                     ; 652A 8a01  only once
        STA    stage_flags              ; 652C b709f2
b0_loc_652F
        RTS                             ; 652F 39

* Section of the boss by mission.
boss_section_tbl
        FCB    $02,$01,$04,$01          ; 6530

* Spawn record of the boss by mission; first byte $FF = created elsewhere.
boss_script_tbl
        FDB    boss_m0                  ; 6534
        FDB    boss_m1                  ; 6536
        FDB    boss_m2                  ; 6538
        FDB    boss_m3                  ; 653A
boss_m0 FCB    $FF                      ; 653C
boss_m1 FCB    $4C,$F5,$00,$24,$41,$00,$01,$07,$C0,$08 ; 653D  type $03, x $084C, y $00F5, z $0100, boss
boss_m2 FCB    $FF                      ; 6547
boss_m3 FCB    $8C,$95,$00,$24,$40,$19,$01,$60,$C0,$1B ; 6548  type $02, x $1B8C, y $0095, z $0160, state $19, boss

* Spawn scripts by mission and section. Format: see section_spawn.
spawn_script_tbl
        FDB    spawn_scripts_m0         ; 6552
        FDB    spawn_scripts_m1         ; 6554
        FDB    spawn_scripts_m2         ; 6556
        FDB    spawn_scripts_m3         ; 6558
spawn_scripts_m0
        FDB    spawn_m0_0               ; 655A
        FDB    spawn_m0_1               ; 655C
        FDB    spawn_m0_2               ; 655E
spawn_scripts_m1
        FDB    spawn_m1_0               ; 6560
        FDB    spawn_m1_1               ; 6562
spawn_scripts_m2
        FDB    spawn_m2_0               ; 6564
        FDB    spawn_m2_1               ; 6566
        FDB    spawn_m2_2               ; 6568
        FDB    spawn_m2_3               ; 656A
        FDB    spawn_m2_4               ; 656C
spawn_scripts_m3
        FDB    spawn_m3_0               ; 656E
        FDB    spawn_m3_1               ; 6570
spawn_m0_0
        FCB    $20,$30,$01,$24,$46,$00,$01,$00,$00,$01 ; 6572  type $08, x $0120, y $0130, z $0100
        FCB    $40,$20,$01,$24,$4A,$00,$01,$00,$00,$01 ; 657C  type $23, x $0140, y $0120, z $0100
        FCB    $FF                      ; 6586
spawn_m0_1
        FCB    $F0,$40,$01,$24,$46,$10,$09,$70,$20,$01 ; 6587  type $08, x $01F0, y $0140, z $0170, state $10
        FCB    $FF                      ; 6591
spawn_m0_2
        FCB    $46,$80,$01,$24,$46,$10,$11,$70,$20,$04 ; 6592  type $08, x $0446, y $0180, z $0170, state $10
        FCB    $30,$48,$01,$24,$4A,$00,$01,$00,$41,$04 ; 659C  type $23, x $0430, y $0148, z $0100, item code 1, +$17 b6
        FCB    $D0,$18,$01,$24,$4A,$00,$01,$00,$40,$04 ; 65A6  type $23, x $04D0, y $0118, z $0100, +$17 b6
        FCB    $FF                      ; 65B0
spawn_m1_0
        FCB    $90,$4F,$01,$24,$49,$10,$11,$70,$24,$05 ; 65B1  type $22, x $0590, y $014F, z $0170, state $10, item code 4
        FCB    $1A,$4C,$01,$24,$47,$00,$01,$30,$04,$06 ; 65BB  type $09, x $061A, y $014C, z $0130, item code 4
        FCB    $7E,$16,$01,$24,$09,$00,$01,$60,$02,$06 ; 65C5  type $22, x $067E, y $0116, z $0160, item code 2
        FCB    $B2,$41,$01,$24,$07,$00,$01,$74,$00,$06 ; 65CF  type $09, x $06B2, y $0141, z $0174
        FCB    $FF                      ; 65D9
spawn_m1_1
        FCB    $FF                      ; 65DA
spawn_m2_0
        FCB    $01,$C4,$00,$24,$46,$00,$01,$00,$02,$09 ; 65DB  type $08, x $0901, y $00C4, z $0100, item code 2
        FCB    $13,$9F,$00,$24,$4A,$00,$01,$00,$00,$09 ; 65E5  type $23, x $0913, y $009F, z $0100
        FCB    $61,$BF,$00,$24,$4A,$00,$01,$00,$00,$09 ; 65EF  type $23, x $0961, y $00BF, z $0100
        FCB    $FF                      ; 65F9
spawn_m2_1
        FCB    $6D,$BF,$00,$24,$47,$00,$01,$00,$00,$0A ; 65FA  type $09, x $0A6D, y $00BF, z $0100
        FCB    $30,$D5,$00,$24,$46,$10,$09,$63,$00,$0B ; 6604  type $08, x $0B30, y $00D5, z $0163, state $10
        FCB    $8B,$D5,$00,$24,$46,$10,$11,$63,$01,$0B ; 660E  type $08, x $0B8B, y $00D5, z $0163, state $10, item code 1
        FCB    $DB,$93,$00,$24,$46,$10,$20,$F0,$01,$0B ; 6618  type $08, x $0BDB, y $0093, z $00F0, state $10, item code 1
        FCB    $FF                      ; 6622
spawn_m2_2
        FCB    $3D,$C1,$00,$24,$42,$00,$01,$00,$00,$0C ; 6623  type $04, x $0C3D, y $00C1, z $0100
        FCB    $93,$BB,$00,$24,$43,$00,$01,$00,$00,$0D ; 662D  type $05, x $0D93, y $00BB, z $0100
        FCB    $31,$C5,$00,$24,$46,$10,$29,$43,$01,$0E ; 6637  type $08, x $0E31, y $00C5, z $0143, state $10, item code 1
        FCB    $2B,$92,$00,$24,$46,$10,$30,$F0,$00,$0E ; 6641  type $08, x $0E2B, y $0092, z $00F0, state $10
        FCB    $FF                      ; 664B
spawn_m2_3
        FCB    $6F,$AD,$00,$24,$46,$00,$01,$00,$00,$10 ; 664C  type $08, x $106F, y $00AD, z $0100
        FCB    $01,$C4,$00,$24,$42,$00,$01,$00,$00,$11 ; 6656  type $04, x $1101, y $00C4, z $0100
        FCB    $01,$A0,$00,$24,$42,$00,$01,$00,$00,$11 ; 6660  type $04, x $1101, y $00A0, z $0100
        FCB    $FF                      ; 666A
spawn_m2_4
        FCB    $62,$C9,$00,$24,$41,$00,$00,$90,$00,$11 ; 666B  type $03, x $1162, y $00C9, z $0090
        FCB    $92,$C9,$00,$24,$41,$00,$00,$90,$00,$12 ; 6675  type $03, x $1292, y $00C9, z $0090
        FCB    $F8,$E9,$00,$24,$47,$00,$01,$30,$04,$12 ; 667F  type $09, x $12F8, y $00E9, z $0130, item code 4
        FCB    $68,$1D,$01,$24,$41,$10,$39,$50,$00,$13 ; 6689  type $03, x $1368, y $011D, z $0150, state $10
        FCB    $96,$E3,$00,$24,$46,$00,$01,$30,$00,$13 ; 6693  type $08, x $1396, y $00E3, z $0130
        FCB    $FF                      ; 669D
spawn_m3_0
        FCB    $B1,$40,$00,$24,$46,$13,$21,$00,$04,$17 ; 669E  type $08, x $17B1, y $0040, z $0100, state $13, item code 4
        FCB    $C1,$40,$00,$24,$47,$14,$29,$00,$00,$17 ; 66A8  type $09, x $17C1, y $0040, z $0100, state $14
        FCB    $FF                      ; 66B2
spawn_m3_1
        FCB    $8A,$A5,$00,$24,$47,$00,$01,$00,$00,$1A ; 66B3  type $09, x $1A8A, y $00A5, z $0100
        FCB    $00,$80,$00,$24,$49,$00,$01,$00,$02,$1B ; 66BD  type $22, x $1B00, y $0080, z $0100, item code 2
        FCB    $70,$8F,$00,$24,$42,$00,$01,$00,$00,$1B ; 66C7  type $04, x $1B70, y $008F, z $0100
        FCB    $FF                      ; 66D1

* Zones: first cam_x, pointer to a list of camera relative spawn records. The last entry stops the search. Format: see section_spawn.
zone_spawn_tbl
        FDB    $0000                    ; 66D2  missions 0-3 share one x axis: $0000 mission 0
        FDB    zone_spawn_0             ; 66D4
        FDB    $0080                    ; 66D6
        FDB    zone_spawn_1             ; 66D8
        FDB    $0200                    ; 66DA
        FDB    zone_spawn_2             ; 66DC
        FDB    $0520                    ; 66DE  mission 1
        FDB    zone_spawn_3             ; 66E0
        FDB    $0820                    ; 66E2  mission 2
        FDB    zone_spawn_4             ; 66E4
        FDB    $0CE0                    ; 66E6
        FDB    zone_spawn_5             ; 66E8
        FDB    $0FA0                    ; 66EA
        FDB    zone_spawn_6             ; 66EC
        FDB    $17A0                    ; 66EE  mission 3
        FDB    zone_spawn_7             ; 66F0
        FDB    $FFFF                    ; 66F2  end of the table
        FDB    zone_spawn_0             ; 66F4
zone_spawn_0
        FCB    $FF                      ; 66F6
zone_spawn_1
        FCB    $FC,$02                  ; 66F7  at most 2 of them alive; the list is worked off once
        FCB    $F8,$18,$01,$24,$27,$00,$01,$00,$00,$00 ; 66F9  type $09, x cam_x-8, y $0118, z $0100
        FCB    $08,$18,$01,$24,$06,$00,$01,$00,$00,$00 ; 6703  type $08, x cam_x+264, y $0118, z $0100
        FCB    $FF                      ; 670D
zone_spawn_2
        FCB    $FC,$01                  ; 670E  at most 1 of them alive; the list is worked off once
        FCB    $08,$18,$01,$24,$06,$00,$01,$00,$02,$00 ; 6710  type $08, x cam_x+264, y $0118, z $0100, item code 2
        FCB    $FF                      ; 671A
zone_spawn_3
        FCB    $FC,$01                  ; 671B  at most 1 of them alive; the list is worked off once
        FCB    $F8,$30,$01,$24,$26,$00,$01,$00,$00,$00 ; 671D  type $08, x cam_x-8, y $0130, z $0100
        FCB    $FF                      ; 6727
zone_spawn_4
        FCB    $FC,$01                  ; 6728  at most 1 of them alive; the list is worked off once
        FCB    $F8,$B8,$00,$24,$27,$00,$01,$00,$00,$00 ; 672A  type $09, x cam_x-8, y $00B8, z $0100
        FCB    $FF                      ; 6734
zone_spawn_5
        FCB    $FC,$01                  ; 6735  at most 1 of them alive; the list is worked off once
        FCB    $0E,$B8,$00,$24,$07,$00,$01,$00,$01,$00 ; 6737  type $09, x cam_x+270, y $00B8, z $0100, item code 1
        FCB    $FF                      ; 6741
zone_spawn_6
        FCB    $FC,$01                  ; 6742  at most 1 of them alive; the list is worked off once
        FCB    $F8,$B0,$00,$24,$27,$00,$01,$00,$00,$00 ; 6744  type $09, x cam_x-8, y $00B0, z $0100
        FCB    $FF                      ; 674E
        FCB    $FF                      ; 674F  extra end mark, not used
zone_spawn_7
        FCB    $FC,$01                  ; 6750  at most 1 of them alive; the list is worked off once
        FCB    $F8,$35,$00,$24,$29,$00,$01,$00,$01,$00 ; 6752  type $22, x cam_x-8, y $0035, z $0100, item code 1
        FCB    $FF                      ; 675C
