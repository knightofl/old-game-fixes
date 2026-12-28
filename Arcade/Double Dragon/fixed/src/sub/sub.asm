* sub - starts at $C000

* Sprite CPU: turns the object records of the main CPU into a list of hardware sprites.
* One round: the main CPU halts this CPU, fills the shared RAM and pulses the NMI; the NMI handler builds com_sprites and
* raises the IRQ of the main CPU through port 6 b1. All work is done in the NMI.
* Input record at com_objects (written by the main CPU at b1:4154-41E3):
* +0 set (type of the object, b7 = other palette)  +1 pose (b7 = mirrored)  +2 x word  +4 y word  +6 z word
* Below: the unused interrupts, one RTI each (IRQ2, CMI, TRAP, SIO, TOI, OCI, ICI, IRQ1, SWI).
spr_irq2_unused
        RTI                             ; C000 3b
spr_cmi_unused
        RTI                             ; C001 3b
spr_trap_unused
        RTI                             ; C002 3b
spr_sio_unused
        RTI                             ; C003 3b
spr_toi_unused
        RTI                             ; C004 3b
spr_oci_unused
        RTI                             ; C005 3b
spr_ici_unused
        RTI                             ; C006 3b
spr_irq1_unused
        RTI                             ; C007 3b
spr_swi_unused
        RTI                             ; C008 3b

* Reset: ports 4 and 6 to output, the wait loop runs with interrupts masked, only the NMI gets through.
spr_reset
        LDS    #$013F                   ; C009 8e013f  stack at the end of the internal RAM
        LDAA   #$FF                     ; C00C 86ff  all pins of ports 4 and 6 are outputs
        STAA   <P4DDR                   ; C00E 9705
        STAA   <P6DDR                   ; C010 9716
        LDAA   #$10                     ; C012 8610  I mask
        TAP                             ; C014 06
        CLR    >boot_done               ; C015 7f0066  the first NMI does the ROM checksum
        CLR    >port6_shadow            ; C018 7f0065  port 6 can not be read back, so a copy is kept
        LDAA   <port6_shadow            ; C01B 9665  port 6 b0 low: clear the pending NMI request
        ANDA   #$FE                     ; C01D 84fe
        STAA   <port6_shadow            ; C01F 9765
        STAA   <PORT6                   ; C021 9717  request latch held cleared
        LDAA   #$01                     ; C023 8601  port 6 b0 high: accept requests again
        ORAA   <port6_shadow            ; C025 9a65
        STAA   <port6_shadow            ; C027 9765
        STAA   <PORT6                   ; C029 9717  from now on a write of the main CPU to IO_SUB_NMI gives an NMI
spr_idle
        JMP    spr_idle                 ; C02B 7ec02b  for ever: all work is in the NMI

* NMI, requested by the main CPU through IO_SUB_NMI once per frame, when com_ram is filled and this CPU runs again.
spr_nmi TST    >boot_done               ; C02E 7d0066
        BNE    spr_nmi_draw             ; C031 2603  normal frame
        JMP    spr_rom_checksum         ; C033 7ec058  first one after reset: self test
spr_nmi_draw
        JSR    spr_draw_objects         ; C036 bdc06c
spr_nmi_done
        LDAA   <port6_shadow            ; C039 9665  port 6 b1 low, then high: IRQ of the main CPU
        ANDA   #$FD                     ; C03B 84fd
        STAA   <port6_shadow            ; C03D 9765
        STAA   <PORT6                   ; C03F 9717  raised below, together with the acknowledge
        LDAA   #$02                     ; C041 8602  only reaches the port with the next write
        ORAA   <port6_shadow            ; C043 9a65
        STAA   <port6_shadow            ; C045 9765
        LDAA   <port6_shadow            ; C047 9665  port 6 b0 low, then high: acknowledge the NMI
        ANDA   #$FE                     ; C049 84fe
        STAA   <port6_shadow            ; C04B 9765
        STAA   <PORT6                   ; C04D 9717  b1 rises here: the main CPU gets its IRQ, sprite list complete
        LDAA   #$01                     ; C04F 8601
        ORAA   <port6_shadow            ; C051 9a65
        STAA   <port6_shadow            ; C053 9765
        STAA   <PORT6                   ; C055 9717  the next NMI can come
        RTI                             ; C057 3b

* First NMI after reset: sum of all ROM bytes to com_ram. The main CPU expects $84 (at $B8E2), which is the sum of this ROM.
* X runs until it wraps to 0.
spr_rom_checksum
        LDX    #spr_irq2_unused         ; C058 cec000  first byte of the ROM
        LDAA   0,X                      ; C05B a600
        INX                             ; C05D 08
spr_sum_loop
        ADDA   0,X                      ; C05E ab00
        INX                             ; C060 08
        BNE    spr_sum_loop             ; C061 26fb  up to $FFFF
        STAA   com_ram                  ; C063 b78000  result for the main CPU
        INC    >boot_done               ; C066 7c0066  only once
        JMP    spr_nmi_done             ; C069 7ec039  report completion as after a frame

* Sort the object records, then convert them one after the other. The first ones are drawn first and lie behind the others.
spr_draw_objects
        JSR    spr_sort_objects         ; C06C bdc0a8  far objects first
        LDX    #com_objects             ; C06F ce8001  X = record
        LDAA   #$01                     ; C072 8601  same units as byte 0 of com_ram: 1 + 8 x number
        STAA   <obj_index               ; C074 974f
spr_draw_loop
        LDAA   <obj_index               ; C076 964f  records done
        CMPA   com_ram                  ; C078 b18000  end of the records
        BCC    spr_draw_end             ; C07B 2427
        LDD    0,X                      ; C07D ec00  copy the record to 40-47
        STD    <obj_set                 ; C07F dd40
        LDD    2,X                      ; C081 ec02
        STD    <obj_x                   ; C083 dd42
        LDD    4,X                      ; C085 ec04
        STD    <obj_y                   ; C087 dd44
        LDD    6,X                      ; C089 ec06
        STD    <obj_z                   ; C08B dd46
        PSHX                            ; C08D 3c  X = record, the converter needs the register
        LDAB   <obj_pose                ; C08E d641  pose
        ANDB   #$7F                     ; C090 c47f
        CMPB   #$7F                     ; C092 c17f  pose 7F: not visible
        BEQ    spr_draw_next            ; C094 2703
        JSR    spr_draw_object          ; C096 bdc10b  appends to com_sprites
spr_draw_next
        LDAB   #$08                     ; C099 c608
        PULX                            ; C09B 38
        ABX                             ; C09C 3a  next record
        LDAA   <obj_index               ; C09D 964f
        ABA                             ; C09F 1b  counts in the same step
        STAA   <obj_index               ; C0A0 974f
        BRA    spr_draw_loop            ; C0A2 20d2
spr_draw_end
        CLR    com_ram                  ; C0A4 7f8000  tell the main CPU that the list is worked off
        RTS                             ; C0A7 39

* Bubble sort of the records by y (+4), largest value = farthest from the viewer first. Equal records keep their order.
* In: com_ram, com_objects. Here obj_index = number of swaps in this pass, pose_head = offset of the upper record of the pair.
spr_sort_objects
        TST    com_ram                  ; C0A8 7d8000  0: the main CPU sent no objects
        BEQ    loc_C10A                 ; C0AB 275d
loc_C0AD
        CLR    >obj_index               ; C0AD 7f004f  no swap so far
        LDAA   #$01                     ; C0B0 8601  first pair: records 0 and 1
        STAA   <pose_head               ; C0B2 974e
spr_sort_loop
        LDAA   <pose_head               ; C0B4 964e
        ADDA   #$08                     ; C0B6 8b08  the lower record of the pair
        CMPA   com_ram                  ; C0B8 b18000
        BCC    loc_C105                 ; C0BB 2448  beyond the last record: pass over
        LDX    #com_ram                 ; C0BD ce8000  offset 1 is included: pose_head starts at 1
        LDAB   <pose_head               ; C0C0 d64e
        ABX                             ; C0C2 3a
        LDD    4,X                      ; C0C3 ec04  y of this record - y of the next one
        SUBD   $0C,X                    ; C0C5 a30c
        BCC    loc_C0FC                 ; C0C7 2433  unsigned: farther or equal, stays in front
        LDD    0,X                      ; C0C9 ec00  swap the 8 bytes: set and pose
        STD    <obj_set                 ; C0CB dd40
        LDD    8,X                      ; C0CD ec08
        STD    0,X                      ; C0CF ed00
        LDD    <obj_set                 ; C0D1 dc40
        STD    8,X                      ; C0D3 ed08
        LDD    2,X                      ; C0D5 ec02  x
        STD    <obj_set                 ; C0D7 dd40
        LDD    $0A,X                    ; C0D9 ec0a
        STD    2,X                      ; C0DB ed02
        LDD    <obj_set                 ; C0DD dc40
        STD    $0A,X                    ; C0DF ed0a
        LDD    4,X                      ; C0E1 ec04  y
        STD    <obj_set                 ; C0E3 dd40
        LDD    $0C,X                    ; C0E5 ec0c
        STD    4,X                      ; C0E7 ed04
        LDD    <obj_set                 ; C0E9 dc40
        STD    $0C,X                    ; C0EB ed0c
        LDD    6,X                      ; C0ED ec06  z
        STD    <obj_set                 ; C0EF dd40
        LDD    $0E,X                    ; C0F1 ec0e
        STD    6,X                      ; C0F3 ed06
        LDD    <obj_set                 ; C0F5 dc40
        STD    $0E,X                    ; C0F7 ed0e
        INC    >obj_index               ; C0F9 7c004f  one more pass is needed
loc_C0FC
        LDAA   <pose_head               ; C0FC 964e
        ADDA   #$08                     ; C0FE 8b08  next pair overlaps this one by a record
        STAA   <pose_head               ; C100 974e
        JMP    spr_sort_loop            ; C102 7ec0b4
loc_C105
        TST    >obj_index               ; C105 7d004f  repeat until nothing was swapped
        BNE    loc_C0AD                 ; C108 26a3
loc_C10A
        RTS                             ; C10A 39

* Convert the object at 40-47 to sprites at the end of com_sprites. Out: com_sprites, com_sprite_n.
* Pose record: head byte, b4-b0 number of parts, b7 one attribute for all parts, b6 one tile number that counts up,
* b5 dx/dy list elsewhere (shared shape). Then the common attribute (if b7), first tile (if b6), pointer to the shape (if b5),
* and per part: attribute (if not b7), tile (if not b6), dx, dy (if not b5).
* Attribute: b7 16x32 instead of 16x16, b6 flip x, b5-b4 entry of the 3 colours of the set, b3-b0 tile bits 11-8.
* dx, dy: signed pixels from the position of the object to the centre of the part, dy counts upwards; dx is mirrored with the object.
spr_draw_object
        LDAA   com_sprite_n             ; C10B b681fd
        CMPA   #$4B                     ; C10E 814b  list full (75 sprites)
        BCS    loc_C115                 ; C110 2503
        JMP    spr_draw_ret             ; C112 7ec27e  objects that do not fit are left out, the nearest ones as they come last. Not reached in play
loc_C115
        LDD    <obj_y                   ; C115 dc44  height on the screen: depth + height above the ground,
        ADDD   <obj_z                   ; C117 d346
        SUBD   com_cam_y                ; C119 b381fb  both count upwards
        STD    <org_y                   ; C11C dd56
        LDD    <obj_x                   ; C11E dc42  position across the screen
        SUBD   com_cam_x                ; C120 b381f9
        STD    <org_x                   ; C123 dd58  may be negative or above 255: part of the object is outside
        LDAA   <obj_pose                ; C125 9641  b7 of the pose = mirrored; moved to b3, the flip x bit of the hardware
        LSRA                            ; C127 44
        LSRA                            ; C128 44
        LSRA                            ; C129 44
        LSRA                            ; C12A 44
        ANDA   #$08                     ; C12B 8408
        STAA   <mirror                  ; C12D 9754
        LDAB   <obj_set                 ; C12F d640  set
        STAB   <set_raw                 ; C131 d75e  with the palette bit
        ANDB   #$7F                     ; C133 c47f
        STAB   <set_no                  ; C135 d75f
        ASLB                            ; C137 58  word index
        LDX    #spr_sets                ; C138 cec2ef  table of the pose tables
        ABX                             ; C13B 3a
        LDX    0,X                      ; C13C ee00  pose table of the set
        LDAB   <obj_pose                ; C13E d641  pose
        ANDB   #$7F                     ; C140 c47f
        ABX                             ; C142 3a  word index; the pose is not range checked
        ABX                             ; C143 3a
        LDX    0,X                      ; C144 ee00  X = pose record
        STX    <pose_ptr                ; C146 df48
        LDAB   com_sprite_n             ; C148 f681fd  5 x number of sprites
        LDAA   #$05                     ; C14B 8605
        MUL                             ; C14D 3d
        ADDD   #$8081                   ; C14E c38081  end of the list so far
        STD    <out_ptr                 ; C151 dd4a
        LDX    <pose_ptr                ; C153 de48
        LDAB   0,X                      ; C155 e600  head byte
        INX                             ; C157 08
        CLR    >part_attr               ; C158 7f0050  clear what the head may switch on
        CLR    >tile_run                ; C15B 7f0052
        CLR    >shape_shared            ; C15E 7f005a
        STAB   <pose_head               ; C161 d74e
        TBA                             ; C163 17  b4-b0
        ANDA   #$1F                     ; C164 841f
        STAA   <parts_left              ; C166 9753
        TSTB                            ; C168 5d  b7
        BPL    loc_C170                 ; C169 2a05
        LDAA   0,X                      ; C16B a600  one attribute for all parts
        INX                             ; C16D 08
        STAA   <part_attr               ; C16E 9750  for all parts
loc_C170
        BITB   #$40                     ; C170 c540  b6
        BEQ    loc_C17C                 ; C172 2708
        LDAA   0,X                      ; C174 a600  first tile number
        INX                             ; C176 08
        STAA   <next_tile               ; C177 9751
        COM    >tile_run                ; C179 730052  FF
loc_C17C
        BITB   #$20                     ; C17C c520  b5
        BEQ    spr_part_loop            ; C17E 2709
        COM    >shape_shared            ; C180 73005a  shared shape
        LDD    0,X                      ; C183 ec00
        INX                             ; C185 08
        INX                             ; C186 08
        STD    <shape_ptr               ; C187 dd4c  list of dx, dy

* One part per pass. X = pose record, behind the head. Between the reads X is kept in pose_ptr.
spr_part_loop
        LDAA   <pose_head               ; C189 964e  still the head byte: b7 = common attribute
        BPL    loc_C191                 ; C18B 2a04
        LDAA   <part_attr               ; C18D 9650
        BRA    loc_C194                 ; C18F 2003
loc_C191
        LDAA   0,X                      ; C191 a600  attribute of this part
        INX                             ; C193 08
loc_C194
        PSHA                            ; C194 36  wanted again for colour and size
        ANDA   #$0F                     ; C195 840f  tile bits 11-8
        STX    <pose_ptr                ; C197 df48  X is needed for the tables
        LDX    #spr_colors              ; C199 cec27f
        LDAB   <set_no                  ; C19C d65f  3 colour bytes per set
        ASLB                            ; C19E 58
        ADDB   <set_no                  ; C19F db5f  x 3
        ABX                             ; C1A1 3a
        PULB                            ; C1A2 33  attribute
        PSHB                            ; C1A3 37
        ANDB   #$30                     ; C1A4 c430  b5-b4: which of the 3 colours
        LSRB                            ; C1A6 54
        LSRB                            ; C1A7 54
        LSRB                            ; C1A8 54
        LSRB                            ; C1A9 54
        ABX                             ; C1AA 3a  X = colour byte
        ORAA   0,X                      ; C1AB aa00  colour and tile bits 11-8 in one byte
        STAA   <out_color               ; C1AD 9762
        ANDA   #$F0                     ; C1AF 84f0  colour only
        CMPA   #$20                     ; C1B1 8120  only colours 0 and 1 (the two players) can be exchanged
        BCC    loc_C1BF                 ; C1B3 240a
        LDAA   <set_raw                 ; C1B5 965e
        BPL    loc_C1BF                 ; C1B7 2a06  b7 clear: own colours
        LDAA   <out_color               ; C1B9 9662
        EORA   #$10                     ; C1BB 8810  b7 of the set: colour 0 <-> 1
        STAA   <out_color               ; C1BD 9762
loc_C1BF
        PULB                            ; C1BF 33  attribute: b7-b6 to an index 0-3
        LSRB                            ; C1C0 54
        LSRB                            ; C1C1 54
        LSRB                            ; C1C2 54
        LSRB                            ; C1C3 54
        LSRB                            ; C1C4 54
        LSRB                            ; C1C5 54
        LDX    #spr_size_flip           ; C1C6 cec2eb  size and flip bits
        ABX                             ; C1C9 3a
        CLR    >out_attr                ; C1CA 7f0061
        LDAA   <out_attr                ; C1CD 9661  cleared above, so this only loads the table value
        ORAA   0,X                      ; C1CF aa00
        STAA   <out_attr                ; C1D1 9761
        LDX    <pose_ptr                ; C1D3 de48  back in the pose record
        LDAA   <out_attr                ; C1D5 9661
        EORA   <mirror                  ; C1D7 9854  turns the flip bit of the part over
        ORAA   #$80                     ; C1D9 8a80  visible
        STAA   <out_attr                ; C1DB 9761
        LDAA   <next_tile               ; C1DD 9651  used when the tiles count up
        INC    >next_tile               ; C1DF 7c0051
        LDAB   <out_attr                ; C1E2 d661  b4 = 16x32
        BITB   #$10                     ; C1E4 c510
        BEQ    loc_C1EB                 ; C1E6 2703
        INC    >next_tile               ; C1E8 7c0051  its lower half is the next tile
loc_C1EB
        TST    >tile_run                ; C1EB 7d0052  FF: keep the counted number
        BNE    loc_C1F3                 ; C1EE 2603
        LDAA   0,X                      ; C1F0 a600  tile number from the record
        INX                             ; C1F2 08
loc_C1F3
        STAA   <out_tile                ; C1F3 9763  tile bits 7-0; the count does not carry into bits 11-8
        TST    >shape_shared            ; C1F5 7d005a  b7 set = shape elsewhere
        BPL    loc_C1FE                 ; C1F8 2a04
        STX    <pose_ptr                ; C1FA df48  dx, dy from the shared shape
        LDX    <shape_ptr               ; C1FC de4c
loc_C1FE
        LDAB   0,X                      ; C1FE e600  dx
        INX                             ; C200 08
        LDAA   <mirror                  ; C201 9654  b3 = mirrored
        ANDA   #$08                     ; C203 8408
        BEQ    loc_C208                 ; C205 2701
        NEGB                            ; C207 50  mirrored
loc_C208
        CLRA                            ; C208 4f  sign extension
        TSTB                            ; C209 5d  b7 set: negative, high byte FF
        BPL    loc_C20D                 ; C20A 2a01
        DECA                            ; C20C 4a
loc_C20D
        ADDD   <org_x                   ; C20D d358  on the screen
        ADDD   #$0007                   ; C20F c30007  from the centre of the part to the hardware x: screen x = 240 - (255 - (x + 7)) = x - 8
        TSTA                            ; C212 4d  high byte not 0: left of the screen or beyond 255
        BEQ    loc_C21B                 ; C213 2706
        LDAA   <out_attr                ; C215 9661  x overflow
        ORAA   #$02                     ; C217 8a02
        STAA   <out_attr                ; C219 9761
loc_C21B
        EORB   #$FF                     ; C21B c8ff  the hardware counts x from the right
        STAB   <out_x                   ; C21D d764
        LDAB   0,X                      ; C21F e600  dy
        INX                             ; C221 08
        CLRA                            ; C222 4f
        TSTB                            ; C223 5d  b7 set: negative, high byte FF
        BPL    loc_C227                 ; C224 2a01
        DECA                            ; C226 4a
loc_C227
        ADDD   <org_y                   ; C227 d356  on the screen, upwards
        SUBD   #$0007                   ; C229 830007  from the centre to the hardware y: screen y = 232 - (y - 7), 8 lines above the centre
        STAB   <out_y                   ; C22C d760
        LDAB   <out_attr                ; C22E d661  16x32 is anchored at its lower half
        BITB   #$10                     ; C230 c510
        BEQ    loc_C23B                 ; C232 2707
        LDAB   <out_y                   ; C234 d660
        SUBD   #$0008                   ; C236 830008  8 lines lower, so dy is the centre here too. A still has the high byte
        STAB   <out_y                   ; C239 d760
loc_C23B
        TSTA                            ; C23B 4d  below 0 or above 255
        BEQ    loc_C244                 ; C23C 2706
        LDAA   <out_attr                ; C23E 9661  y overflow
        ORAA   #$01                     ; C240 8a01
        STAA   <out_attr                ; C242 9761
loc_C244
        TST    >shape_shared            ; C244 7d005a
        BPL    loc_C24D                 ; C247 2a04
        STX    <shape_ptr               ; C249 df4c  keep both read pointers
        LDX    <pose_ptr                ; C24B de48
loc_C24D
        STX    <pose_ptr                ; C24D df48  next part starts here
        LDX    <out_ptr                 ; C24F de4a  entry in com_sprites
        LDAA   <out_y                   ; C251 9660
        STAA   0,X                      ; C253 a700
        LDAA   <out_attr                ; C255 9661
        STAA   1,X                      ; C257 a701
        LDAA   <out_color               ; C259 9662
        STAA   2,X                      ; C25B a702
        LDAA   <out_tile                ; C25D 9663
        STAA   3,X                      ; C25F a703
        LDAA   <out_x                   ; C261 9664  x
        STAA   4,X                      ; C263 a704
        LDAB   #$05                     ; C265 c605  5 bytes per sprite
        ABX                             ; C267 3a
        STX    <out_ptr                 ; C268 df4a
        LDX    <pose_ptr                ; C26A de48
        INC    com_sprite_n             ; C26C 7c81fd  count it, stop when the list is full
        LDAA   com_sprite_n             ; C26F b681fd  every sprite is counted here
        CMPA   #$4B                     ; C272 814b  75 = full: the rest of the object is dropped too
        BCC    spr_draw_ret             ; C274 2408
        DEC    >parts_left              ; C276 7a0053  no record has 0 parts, it would run 256 times
        BEQ    spr_draw_ret             ; C279 2703
        JMP    spr_part_loop            ; C27B 7ec189  too far for a branch
spr_draw_ret
        RTS                             ; C27E 39

* Colours (high digit of sprite byte 2) per set, selected by b5-b4 of the part attribute.
spr_colors
        FCB    $00,$00,$10              ; C27F  set 00
        FCB    $10,$00,$00              ; C282  set 01
        FCB    $40,$00,$10              ; C285  set 02
        FCB    $50,$00,$10              ; C288  set 03
        FCB    $20,$00,$10              ; C28B  set 04
        FCB    $30,$00,$10              ; C28E  set 05
        FCB    $20,$00,$10              ; C291  set 06
        FCB    $30,$00,$10              ; C294  set 07
        FCB    $20,$00,$10              ; C297  set 08
        FCB    $20,$00,$10              ; C29A  set 09
        FCB    $40,$00,$10              ; C29D  set 0A
        FCB    $20,$00,$10              ; C2A0  set 0B
        FCB    $60,$00,$00              ; C2A3  set 0C
        FCB    $70,$00,$00              ; C2A6  set 0D
        FCB    $70,$00,$00              ; C2A9  set 0E
        FCB    $00,$00,$00              ; C2AC  set 0F
        FCB    $00,$00,$00              ; C2AF  set 10
        FCB    $60,$00,$00              ; C2B2  set 11
        FCB    $10,$00,$00              ; C2B5  set 12
        FCB    $70,$00,$00              ; C2B8  set 13
        FCB    $60,$00,$00              ; C2BB  set 14
        FCB    $70,$00,$00              ; C2BE  set 15
        FCB    $70,$00,$00              ; C2C1  set 16
        FCB    $70,$00,$00              ; C2C4  set 17
        FCB    $60,$00,$00              ; C2C7  set 18
        FCB    $60,$00,$00              ; C2CA  set 19
        FCB    $70,$00,$00              ; C2CD  set 1A
        FCB    $70,$00,$00              ; C2D0  set 1B
        FCB    $50,$00,$00              ; C2D3  set 1C
        FCB    $70,$00,$00              ; C2D6  set 1D
        FCB    $70,$00,$00              ; C2D9  set 1E
        FCB    $10,$00,$20              ; C2DC  set 1F
        FCB    $10,$00,$00              ; C2DF  set 20
        FCB    $70,$00,$00              ; C2E2  set 21
        FCB    $30,$00,$00              ; C2E5  set 22
        FCB    $30,$00,$00              ; C2E8  set 23

* Attribute b7-b6 to hardware bits: $10 = 16x32, $08 = flip x.
spr_size_flip
        FCB    $00,$08,$10,$18          ; C2EB

* Pose table of each set. The set number is the type of the object: the main CPU copies object+1 (b1:4156).
* Sets 0, 1 and B share a table, also 4/5, 6/7, 8/22 and 9/23; they differ in the colours only.
spr_sets
        FDB    spr_set_00               ; C2EF  set 00
        FDB    spr_set_00               ; C2F1  set 01
        FDB    spr_set_02               ; C2F3  set 02
        FDB    spr_set_03               ; C2F5  set 03
        FDB    spr_set_04               ; C2F7  set 04
        FDB    spr_set_04               ; C2F9  set 05
        FDB    spr_set_06               ; C2FB  set 06
        FDB    spr_set_06               ; C2FD  set 07
        FDB    spr_set_08               ; C2FF  set 08
        FDB    spr_set_09               ; C301  set 09
        FDB    spr_set_0A               ; C303  set 0A
        FDB    spr_set_00               ; C305  set 0B
        FDB    spr_set_0C               ; C307  set 0C
        FDB    spr_set_0D               ; C309  set 0D
        FDB    spr_set_0E               ; C30B  set 0E
        FDB    spr_set_0F               ; C30D  set 0F
        FDB    spr_set_10               ; C30F  set 10
        FDB    spr_set_11               ; C311  set 11
        FDB    spr_set_12               ; C313  set 12
        FDB    spr_set_13               ; C315  set 13
        FDB    spr_set_14               ; C317  set 14
        FDB    spr_set_15               ; C319  set 15
        FDB    spr_set_16               ; C31B  set 16
        FDB    spr_set_17               ; C31D  set 17
        FDB    spr_set_18               ; C31F  set 18
        FDB    spr_set_19               ; C321  set 19
        FDB    spr_set_1A               ; C323  set 1A
        FDB    spr_set_1B               ; C325  set 1B
        FDB    spr_set_1C               ; C327  set 1C
        FDB    spr_set_1D               ; C329  set 1D
        FDB    spr_set_1E               ; C32B  set 1E
        FDB    spr_set_1F               ; C32D  set 1F
        FDB    spr_set_20               ; C32F  set 20
        FDB    spr_set_21               ; C331  set 21
        FDB    spr_set_08               ; C333  set 22
        FDB    spr_set_09               ; C335  set 23

* Pose table of set 00, 01, 0B: 104 poses, 00-67.
spr_set_00
        FDB    spr_set_00_pose_00       ; C337  pose 00
        FDB    spr_set_00_pose_01       ; C339
        FDB    spr_set_00_pose_02       ; C33B
        FDB    spr_set_00_pose_03       ; C33D
        FDB    spr_set_00_pose_04       ; C33F
        FDB    spr_set_00_pose_05       ; C341
        FDB    spr_set_00_pose_06       ; C343
        FDB    spr_set_00_pose_07       ; C345
        FDB    spr_set_00_pose_08       ; C347  pose 08
        FDB    spr_set_00_pose_09       ; C349
        FDB    spr_set_00_pose_0A       ; C34B
        FDB    spr_set_00_pose_0B       ; C34D
        FDB    spr_set_00_pose_0C       ; C34F
        FDB    spr_set_00_pose_0D       ; C351
        FDB    spr_set_00_pose_0E       ; C353
        FDB    spr_set_00_pose_0F       ; C355
        FDB    spr_set_00_pose_10       ; C357  pose 10
        FDB    spr_set_00_pose_11       ; C359
        FDB    spr_set_00_pose_12       ; C35B
        FDB    spr_set_00_pose_13       ; C35D
        FDB    spr_set_00_pose_14       ; C35F
        FDB    spr_set_00_pose_15       ; C361
        FDB    spr_set_00_pose_16       ; C363
        FDB    spr_set_00_pose_17       ; C365
        FDB    spr_set_00_pose_18       ; C367  pose 18
        FDB    spr_set_00_pose_19       ; C369
        FDB    spr_set_00_pose_1A       ; C36B
        FDB    spr_set_00_pose_1B       ; C36D
        FDB    spr_set_00_pose_1C       ; C36F
        FDB    spr_set_00_pose_1D       ; C371
        FDB    spr_set_00_pose_1E       ; C373
        FDB    spr_set_00_pose_1F       ; C375
        FDB    spr_set_00_pose_20       ; C377  pose 20
        FDB    spr_set_00_pose_21       ; C379
        FDB    spr_set_00_pose_22       ; C37B
        FDB    spr_set_00_pose_23       ; C37D
        FDB    spr_set_00_pose_24       ; C37F
        FDB    spr_set_00_pose_25       ; C381
        FDB    spr_set_00_pose_26       ; C383
        FDB    spr_set_00_pose_27       ; C385
        FDB    spr_set_00_pose_28       ; C387  pose 28
        FDB    spr_set_00_pose_29       ; C389
        FDB    spr_set_00_pose_2A       ; C38B
        FDB    spr_set_00_pose_2B       ; C38D
        FDB    spr_set_00_pose_2C       ; C38F
        FDB    spr_set_00_pose_2D       ; C391
        FDB    spr_set_00_pose_2E       ; C393
        FDB    spr_set_00_pose_2F       ; C395
        FDB    spr_set_00_pose_30       ; C397  pose 30
        FDB    spr_set_00_pose_31       ; C399
        FDB    spr_set_00_pose_32       ; C39B
        FDB    spr_set_00_pose_33       ; C39D
        FDB    spr_set_00_pose_34       ; C39F
        FDB    spr_set_00_pose_35       ; C3A1
        FDB    spr_set_00_pose_36       ; C3A3
        FDB    spr_set_00_pose_37       ; C3A5
        FDB    spr_set_00_pose_38       ; C3A7  pose 38
        FDB    spr_set_00_pose_39       ; C3A9
        FDB    spr_set_00_pose_3A       ; C3AB
        FDB    spr_set_00_pose_3B       ; C3AD
        FDB    spr_set_00_pose_3C       ; C3AF
        FDB    spr_set_00_pose_3D       ; C3B1
        FDB    spr_set_00_pose_3D       ; C3B3
        FDB    spr_set_00_pose_3D       ; C3B5
        FDB    spr_set_00_pose_3D       ; C3B7  pose 40
        FDB    spr_set_00_pose_3D       ; C3B9
        FDB    spr_set_00_pose_3D       ; C3BB
        FDB    spr_set_00_pose_3D       ; C3BD
        FDB    spr_set_00_pose_44       ; C3BF
        FDB    spr_set_00_pose_45       ; C3C1
        FDB    spr_set_00_pose_46       ; C3C3
        FDB    spr_set_00_pose_47       ; C3C5
        FDB    spr_set_00_pose_48       ; C3C7  pose 48
        FDB    spr_set_00_pose_49       ; C3C9
        FDB    spr_set_00_pose_4A       ; C3CB
        FDB    spr_set_00_pose_4B       ; C3CD
        FDB    spr_set_00_pose_4C       ; C3CF
        FDB    spr_set_00_pose_4D       ; C3D1
        FDB    spr_set_00_pose_4E       ; C3D3
        FDB    spr_set_00_pose_4F       ; C3D5
        FDB    spr_set_00_pose_50       ; C3D7  pose 50
        FDB    spr_set_00_pose_51       ; C3D9
        FDB    spr_set_00_pose_52       ; C3DB
        FDB    spr_set_00_pose_53       ; C3DD
        FDB    spr_set_00_pose_54       ; C3DF
        FDB    spr_set_00_pose_55       ; C3E1
        FDB    spr_set_00_pose_56       ; C3E3
        FDB    spr_set_00_pose_57       ; C3E5
        FDB    spr_set_00_pose_58       ; C3E7  pose 58
        FDB    spr_set_00_pose_59       ; C3E9
        FDB    spr_set_00_pose_5A       ; C3EB
        FDB    spr_set_00_pose_5B       ; C3ED
        FDB    spr_set_00_pose_5C       ; C3EF
        FDB    spr_set_00_pose_5D       ; C3F1
        FDB    spr_set_00_pose_5E       ; C3F3
        FDB    spr_set_00_pose_5F       ; C3F5
        FDB    spr_set_00_pose_60       ; C3F7  pose 60
        FDB    spr_set_00_pose_61       ; C3F9
        FDB    spr_set_00_pose_62       ; C3FB
        FDB    spr_set_00_pose_63       ; C3FD
        FDB    spr_set_00_pose_64       ; C3FF
        FDB    spr_set_00_pose_65       ; C401
        FDB    spr_set_00_pose_66       ; C403
        FDB    spr_set_00_pose_67       ; C405
spr_set_00_pose_00
        FCB    $C4,$80,$1A              ; C407  4 parts, common attribute, tiles count up

* Shape of 4 parts (dx, dy), used by 18 poses; these are the coordinates of the record before.
spr_shape_C40A
        FCB    $F8,$30,$F8,$10,$08,$30,$08,$10 ; C40A
spr_set_00_pose_01
        FCB    $E4,$80,$22              ; C412  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_C40A           ; C415
spr_set_00_pose_02
        FCB    $A4,$80                  ; C417  4 parts, common attribute, shared shape
        FDB    spr_shape_C40A           ; C419
        FCB    $22,$2E,$26,$30          ; C41B
spr_set_00_pose_03
        FCB    $A4,$80                  ; C41F  4 parts, common attribute, shared shape
        FDB    spr_shape_C40A           ; C421
        FCB    $1A,$2A,$1E,$2C          ; C423
spr_set_00_pose_04
        FCB    $E4,$80,$02              ; C427  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_C40A           ; C42A
spr_set_00_pose_05
        FCB    $A4,$80                  ; C42C  4 parts, common attribute, shared shape
        FDB    spr_shape_C40A           ; C42E
        FCB    $02,$12,$06,$14          ; C430
spr_set_00_pose_06
        FCB    $E4,$80,$0A              ; C434  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_C40A           ; C437
spr_set_00_pose_07
        FCB    $A4,$80                  ; C439  4 parts, common attribute, shared shape
        FDB    spr_shape_C40A           ; C43B
        FCB    $0A,$16,$0E,$18          ; C43D
spr_set_00_pose_08
        FCB    $E4,$80,$32              ; C441  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_C40A           ; C444
spr_set_00_pose_09
        FCB    $84,$80                  ; C446  4 parts, common attribute
        FCB    $3A,$F8,$30              ; C448
        FCB    $3C,$08,$30              ; C44B
        FCB    $34,$F8,$10              ; C44E
        FCB    $38,$08,$10              ; C451
spr_set_00_pose_0A
        FCB    $05                      ; C454  5 parts
        FCB    $80,$3E,$E8,$20          ; C455
        FCB    $80,$40,$F8,$20          ; C459
        FCB    $80,$42,$08,$20          ; C45D
        FCB    $00,$44,$F8,$08          ; C461
        FCB    $00,$45,$08,$08          ; C465
spr_set_00_pose_0B
        FCB    $C3,$80,$46              ; C469  3 parts, common attribute, tiles count up
        FCB    $D8,$10,$E8,$10,$F8,$10  ; C46C
spr_set_00_pose_0C
        FCB    $24                      ; C472  4 parts, shared shape
        FDB    spr_shape_C47D           ; C473
        FCB    $80,$58,$80,$5A,$80,$5C,$00,$5F ; C475

* Shape of 4 parts (dx, dy), used by 2 poses.
spr_shape_C47D
        FCB    $F8,$20,$08,$30,$08,$10,$F8,$08 ; C47D
spr_set_00_pose_0D
        FCB    $C3,$80,$60              ; C485  3 parts, common attribute, tiles count up
        FCB    $08,$10,$18,$10,$28,$10  ; C488
spr_set_00_pose_0E
        FCB    $C3,$C0,$4C              ; C48E  3 parts, common attribute, tiles count up
        FCB    $18,$08,$08,$08,$F8,$08  ; C491
spr_set_00_pose_0F
        FCB    $24                      ; C497  4 parts, shared shape
        FDB    spr_shape_C47D           ; C498
        FCB    $80,$52,$80,$54,$80,$56,$00,$5E ; C49A
spr_set_00_pose_10
        FCB    $03                      ; C4A2  3 parts
        FCB    $80,$66,$F8,$10          ; C4A3
        FCB    $80,$68,$08,$20          ; C4A7
        FCB    $00,$6A,$08,$08          ; C4AB
spr_set_00_pose_11
        FCB    $E4,$80,$8C              ; C4AF  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_C40A           ; C4B2
spr_set_00_pose_12
        FCB    $E4,$80,$94              ; C4B4  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_C40A           ; C4B7
spr_set_00_pose_13
        FCB    $25                      ; C4B9  5 parts, shared shape
        FDB    spr_shape_C4C6           ; C4BA
        FCB    $80,$6C,$00,$6B,$80,$6E,$80,$70,$80,$72 ; C4BC

* Shape of 5 parts (dx, dy), used by 2 poses.
spr_shape_C4C6
        FCB    $F8,$20,$F8,$08,$08,$30,$08,$10,$18,$30 ; C4C6
spr_set_00_pose_14
        FCB    $E4,$80,$74              ; C4D0  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_C40A           ; C4D3
spr_set_00_pose_15
        FCB    $E4,$80,$7C              ; C4D5  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_C40A           ; C4D8
spr_set_00_pose_16
        FCB    $25                      ; C4DA  5 parts, shared shape
        FDB    spr_shape_C4C6           ; C4DB
        FCB    $80,$84,$00,$9C,$80,$86,$80,$88,$80,$8A ; C4DD
spr_set_00_pose_17
        FCB    $E4,$80,$9E              ; C4E7  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_C40A           ; C4EA
spr_set_00_pose_18
        FCB    $05                      ; C4EC  5 parts
        FCB    $80,$A6,$F8,$20          ; C4ED
        FCB    $80,$A8,$08,$20          ; C4F1
        FCB    $00,$AA,$F8,$08          ; C4F5
        FCB    $00,$AB,$08,$08          ; C4F9
        FCB    $03,$1B,$18,$28          ; C4FD
spr_set_00_pose_19
        FCB    $05                      ; C501  5 parts
        FCB    $80,$B4,$F0,$20          ; C502
        FCB    $00,$9D,$10,$18          ; C506
        FCB    $80,$B6,$00,$20          ; C50A
        FCB    $00,$B8,$F0,$08          ; C50E
        FCB    $00,$B9,$00,$08          ; C512
spr_set_00_pose_1A
        FCB    $06                      ; C516  6 parts
        FCB    $00,$C2,$F8,$38          ; C517
        FCB    $80,$D4,$F8,$20          ; C51B
        FCB    $00,$D9,$F8,$08          ; C51F
        FCB    $00,$D7,$08,$28          ; C523
        FCB    $00,$D8,$08,$18          ; C527
        FCB    $00,$D6,$08,$08          ; C52B
spr_set_00_pose_1B
        FCB    $84,$80                  ; C52F  4 parts, common attribute
        FCB    $BE,$00,$30              ; C531
        FCB    $BA,$00,$10              ; C534
        FCB    $C0,$10,$30              ; C537
        FCB    $BC,$10,$10              ; C53A
spr_set_00_pose_1C
        FCB    $C4,$80,$AC              ; C53D  4 parts, common attribute, tiles count up
        FCB    $E8,$30,$E8,$10,$F8,$30,$F8,$10 ; C540
spr_set_00_pose_1D
        FCB    $05                      ; C548  5 parts
        FCB    $0B,$F6,$D8,$38          ; C549
        FCB    $8B,$EE,$E8,$30          ; C54D
        FCB    $8B,$F0,$E8,$10          ; C551
        FCB    $8B,$F2,$F8,$30          ; C555
        FCB    $8B,$F4,$F8,$10          ; C559
spr_set_00_pose_1E
        FCB    $E4,$80,$C4              ; C55D  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_C40A           ; C560
spr_set_00_pose_1F
        FCB    $05                      ; C562  5 parts
        FCB    $80,$CC,$F8,$30          ; C563
        FCB    $80,$CE,$F8,$10          ; C567
        FCB    $80,$D0,$08,$30          ; C56B
        FCB    $80,$D2,$08,$10          ; C56F
        FCB    $00,$C3,$18,$38          ; C573
spr_set_00_pose_20
        FCB    $C3,$81,$00              ; C577  3 parts, common attribute, tiles count up
        FCB    $00,$30,$00,$10,$10,$30  ; C57A
spr_set_00_pose_21
        FCB    $C4,$81,$06              ; C580  4 parts, common attribute, tiles count up
        FCB    $00,$30,$00,$10,$10,$30,$10,$10 ; C583
spr_set_00_pose_22
        FCB    $24                      ; C58B  4 parts, shared shape
        FDB    spr_shape_C596           ; C58C
        FCB    $81,$12,$81,$14,$81,$16,$01,$18 ; C58E

* Shape of 4 parts (dx, dy), used by 3 poses.
spr_shape_C596
        FCB    $F8,$30,$F8,$10,$08,$30,$08,$18 ; C596
spr_set_00_pose_23
        FCB    $E4,$81,$1A              ; C59E  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_C40A           ; C5A1
spr_set_00_pose_24
        FCB    $E4,$81,$28              ; C5A3  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_C40A           ; C5A6
spr_set_00_pose_25
        FCB    $24                      ; C5A8  4 parts, shared shape
        FDB    spr_shape_C596           ; C5A9
        FCB    $81,$30,$81,$32,$81,$34,$01,$3D ; C5AB
spr_set_00_pose_26
        FCB    $24                      ; C5B3  4 parts, shared shape
        FDB    spr_shape_C596           ; C5B4
        FCB    $81,$36,$81,$38,$81,$3A,$01,$3C ; C5B6
spr_set_00_pose_27
        FCB    $C5,$83,$08              ; C5BE  5 parts, common attribute, tiles count up
        FCB    $F8,$30,$F8,$10,$08,$30,$08,$10,$18,$30 ; C5C1
spr_set_00_pose_28
        FCB    $06                      ; C5CB  6 parts
        FCB    $83,$12,$F0,$20          ; C5CC
        FCB    $03,$1A,$F0,$08          ; C5D0
        FCB    $83,$14,$00,$30          ; C5D4
        FCB    $83,$16,$00,$10          ; C5D8
        FCB    $03,$18,$10,$28          ; C5DC
        FCB    $03,$19,$10,$08          ; C5E0
spr_set_00_pose_29
        FCB    $E4,$83,$00              ; C5E4  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_C40A           ; C5E7
spr_set_00_pose_2A
        FCB    $03                      ; C5E9  3 parts
        FCB    $81,$0E,$F0,$20          ; C5EA
        FCB    $81,$10,$00,$20          ; C5EE
        FCB    $01,$19,$00,$08          ; C5F2
spr_set_00_pose_2B
        FCB    $04                      ; C5F6  4 parts
        FCB    $81,$22,$00,$20          ; C5F7
        FCB    $01,$27,$00,$08          ; C5FB
        FCB    $81,$24,$10,$30          ; C5FF
        FCB    $01,$26,$10,$18          ; C603
spr_set_00_pose_2C
        FCB    $C4,$C1,$3E              ; C607  4 parts, common attribute, tiles count up
        FCB    $08,$30,$08,$10,$F8,$30,$F8,$10 ; C60A
spr_set_00_pose_2D
        FCB    $04                      ; C612  4 parts
        FCB    $C1,$46,$10,$30          ; C613
        FCB    $C1,$48,$00,$30          ; C617
        FCB    $C1,$4A,$00,$10          ; C61B
        FCB    $41,$5D,$F0,$08          ; C61F
spr_set_00_pose_2E
        FCB    $05                      ; C623  5 parts
        FCB    $41,$65,$08,$48          ; C624
        FCB    $C1,$4C,$08,$30          ; C628
        FCB    $C1,$4E,$08,$10          ; C62C
        FCB    $C1,$50,$F8,$30          ; C630
        FCB    $C1,$52,$F8,$10          ; C634
spr_set_00_pose_2F
        FCB    $E4,$8B,$E6              ; C638  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_C40A           ; C63B
spr_set_00_pose_30
        FCB    $05                      ; C63D  5 parts
        FCB    $C1,$54,$08,$20          ; C63E
        FCB    $41,$5C,$08,$08          ; C642
        FCB    $C1,$56,$F8,$30          ; C646
        FCB    $C1,$58,$F8,$10          ; C64A
        FCB    $C1,$5A,$E8,$30          ; C64E
spr_set_00_pose_31
        FCB    $04                      ; C652  4 parts
        FCB    $C1,$5E,$FF,$30          ; C653
        FCB    $C1,$60,$FF,$10          ; C657
        FCB    $C1,$62,$EF,$20          ; C65B
        FCB    $41,$64,$EF,$08          ; C65F
spr_set_00_pose_32
        FCB    $C4,$C1,$66              ; C663  4 parts, common attribute, tiles count up
        FCB    $06,$30,$06,$10,$F6,$30,$F6,$10 ; C666
spr_set_00_pose_33
        FCB    $C4,$C1,$6E              ; C66E  4 parts, common attribute, tiles count up
        FCB    $02,$30,$02,$10,$F2,$30,$F2,$10 ; C671
spr_set_00_pose_34
        FCB    $C4,$C1,$BA              ; C679  4 parts, common attribute, tiles count up
        FCB    $08,$30,$F8,$30,$08,$10,$F8,$10 ; C67C
spr_set_00_pose_35
        FCB    $04                      ; C684  4 parts
        FCB    $82,$BE,$F8,$30          ; C685
        FCB    $82,$C0,$F8,$10          ; C689
        FCB    $82,$C2,$08,$20          ; C68D
        FCB    $02,$C4,$08,$08          ; C691
spr_set_00_pose_36
        FCB    $04                      ; C695  4 parts
        FCB    $82,$00,$F8,$20          ; C696
        FCB    $02,$39,$F8,$08          ; C69A
        FCB    $82,$02,$08,$30          ; C69E
        FCB    $82,$04,$08,$10          ; C6A2
spr_set_00_pose_37
        FCB    $04                      ; C6A6  4 parts
        FCB    $82,$06,$00,$30          ; C6A7
        FCB    $82,$08,$00,$10          ; C6AB
        FCB    $82,$0A,$10,$30          ; C6AF
        FCB    $02,$13,$F0,$28          ; C6B3
spr_set_00_pose_38
        FCB    $C4,$8B,$00              ; C6B7  4 parts, common attribute, tiles count up
        FCB    $F0,$30,$F0,$10,$00,$30,$00,$10 ; C6BA
spr_set_00_pose_39
        FCB    $C4,$8B,$08              ; C6C2  4 parts, common attribute, tiles count up
        FCB    $F8,$30,$F8,$10,$08,$30,$08,$10 ; C6C5
spr_set_00_pose_3A
        FCB    $05                      ; C6CD  5 parts
        FCB    $8B,$10,$F0,$30          ; C6CE
        FCB    $0B,$1E,$F0,$18          ; C6D2
        FCB    $8B,$12,$00,$30          ; C6D6
        FCB    $8B,$14,$00,$10          ; C6DA
        FCB    $8B,$16,$10,$30          ; C6DE
spr_set_00_pose_3B
        FCB    $04                      ; C6E2  4 parts
        FCB    $8B,$18,$F4,$30          ; C6E3
        FCB    $0B,$1F,$F4,$18          ; C6E7
        FCB    $8B,$1A,$04,$30          ; C6EB
        FCB    $8B,$1C,$04,$10          ; C6EF
spr_set_00_pose_3C
        FCB    $C4,$8B,$20              ; C6F3  4 parts, common attribute, tiles count up
        FCB    $EC,$30,$EC,$10,$FC,$30,$FC,$10 ; C6F6
spr_set_00_pose_3D
        FCB    $07                      ; C6FE  7 parts; also pose 3E 3F 40 41 42 43
        FCB    $02,$7E,$E8,$18          ; C6FF
        FCB    $82,$78,$F8,$20          ; C703
        FCB    $02,$7F,$F8,$08          ; C707
        FCB    $82,$7A,$08,$30          ; C70B
        FCB    $82,$7C,$08,$10          ; C70F
        FCB    $0F,$F8,$F8,$18          ; C713
        FCB    $0F,$F9,$08,$18          ; C717
spr_set_00_pose_44
        FCB    $07                      ; C71B  7 parts
        FCB    $82,$80,$F8,$20          ; C71C
        FCB    $02,$9F,$F8,$08          ; C720
        FCB    $82,$82,$08,$30          ; C724
        FCB    $82,$84,$08,$10          ; C728
        FCB    $0F,$FB,$0A,$18          ; C72C
        FCB    $0F,$FA,$08,$28          ; C730
        FCB    $0F,$FC,$FA,$18          ; C734
spr_set_00_pose_45
        FCB    $07                      ; C738  7 parts
        FCB    $82,$86,$F8,$30          ; C739
        FCB    $82,$88,$F8,$10          ; C73D
        FCB    $82,$8A,$08,$30          ; C741
        FCB    $82,$8C,$08,$10          ; C745
        FCB    $02,$9E,$18,$28          ; C749
        FCB    $02,$BD,$28,$28          ; C74D
        FCB    $0F,$FD,$18,$28          ; C751
spr_set_00_pose_46
        FCB    $06                      ; C755  6 parts
        FCB    $82,$8E,$F8,$30          ; C756
        FCB    $82,$90,$08,$30          ; C75A
        FCB    $02,$98,$E8,$28          ; C75E
        FCB    $82,$88,$F8,$10          ; C762
        FCB    $82,$8C,$08,$10          ; C766
        FCB    $0F,$FE,$F8,$28          ; C76A
spr_set_00_pose_47
        FCB    $03                      ; C76E  3 parts
        FCB    $82,$A0,$F8,$10          ; C76F
        FCB    $82,$A2,$08,$20          ; C773
        FCB    $02,$A5,$08,$08          ; C777
spr_set_00_pose_48
        FCB    $04                      ; C77B  4 parts
        FCB    $82,$92,$F8,$20          ; C77C
        FCB    $02,$99,$F8,$08          ; C780
        FCB    $82,$94,$08,$30          ; C784
        FCB    $82,$96,$08,$10          ; C788
spr_set_00_pose_49
        FCB    $C2,$82,$9A              ; C78C  2 parts, common attribute, tiles count up
        FCB    $00,$30,$00,$10          ; C78F
spr_set_00_pose_4A
        FCB    $25                      ; C793  5 parts, shared shape
        FDB    spr_shape_C7A0           ; C794
        FCB    $82,$B4,$82,$B6,$02,$77,$80,$1C,$80,$20 ; C796

* Shape of 5 parts (dx, dy), used by 2 poses.
spr_shape_C7A0
        FCB    $F8,$30,$08,$40,$08,$28,$F8,$10,$08,$10 ; C7A0
spr_set_00_pose_4B
        FCB    $24                      ; C7AA  4 parts, shared shape
        FDB    spr_shape_C7B5           ; C7AB
        FCB    $82,$B8,$82,$BA,$80,$24,$80,$28 ; C7AD

* Shape of 4 parts (dx, dy), used by 1 pose.
spr_shape_C7B5
        FCB    $F8,$30,$08,$30,$F8,$10,$08,$10 ; C7B5
spr_set_00_pose_4C
        FCB    $25                      ; C7BD  5 parts, shared shape
        FDB    spr_shape_C7A0           ; C7BE
        FCB    $82,$B4,$82,$B6,$02,$77,$80,$2E,$80,$30 ; C7C0
spr_set_00_pose_4D
        FCB    $24                      ; C7CA  4 parts, shared shape
        FDB    spr_shape_C7F7           ; C7CB
        FCB    $82,$B8,$82,$BA,$80,$2A,$80,$2C ; C7CD
spr_set_00_pose_4E
        FCB    $25                      ; C7D5  5 parts, shared shape
        FDB    spr_shape_C7E2           ; C7D6
        FCB    $82,$AC,$02,$BC,$82,$AE,$80,$04,$80,$08 ; C7D8

* Shape of 5 parts (dx, dy), used by 2 poses.
spr_shape_C7E2
        FCB    $F8,$40,$F8,$28,$08,$30,$F8,$10,$08,$10 ; C7E2
spr_set_00_pose_4F
        FCB    $24                      ; C7EC  4 parts, shared shape
        FDB    spr_shape_C7F7           ; C7ED
        FCB    $82,$B0,$82,$B2,$80,$12,$80,$14 ; C7EF

* Shape of 4 parts (dx, dy), used by 3 poses.
spr_shape_C7F7
        FCB    $F8,$30,$08,$30,$F8,$10,$08,$10 ; C7F7
spr_set_00_pose_50
        FCB    $25                      ; C7FF  5 parts, shared shape
        FDB    spr_shape_C7E2           ; C800
        FCB    $82,$AC,$02,$BC,$82,$AE,$80,$0C,$80,$10 ; C802
spr_set_00_pose_51
        FCB    $24                      ; C80C  4 parts, shared shape
        FDB    spr_shape_C7F7           ; C80D
        FCB    $82,$B0,$82,$B2,$80,$16,$80,$18 ; C80F
spr_set_00_pose_52
        FCB    $04                      ; C817  4 parts
        FCB    $82,$A6,$00,$20          ; C818
        FCB    $02,$AB,$00,$08          ; C81C
        FCB    $82,$A8,$10,$30          ; C820
        FCB    $02,$AA,$10,$18          ; C824
spr_set_00_pose_53
        FCB    $09                      ; C828  9 parts
        FCB    $E0,$52,$2E,$20          ; C829
        FCB    $E0,$54,$1E,$30          ; C82D
        FCB    $E0,$56,$1E,$10          ; C831
        FCB    $60,$5E,$2E,$08          ; C835
        FCB    $03,$43,$19,$28          ; C839
        FCB    $03,$42,$F9,$28          ; C83D
        FCB    $83,$40,$09,$30          ; C841
        FCB    $83,$44,$F9,$10          ; C845
        FCB    $83,$46,$09,$10          ; C849
spr_set_00_pose_54
        FCB    $08                      ; C84D  8 parts
        FCB    $A1,$8E,$18,$20          ; C84E
        FCB    $A1,$90,$28,$20          ; C852
        FCB    $21,$92,$28,$08          ; C856
        FCB    $81,$7A,$F8,$20          ; C85A
        FCB    $01,$87,$F8,$08          ; C85E
        FCB    $81,$7C,$08,$30          ; C862
        FCB    $81,$7E,$08,$10          ; C866
        FCB    $21,$A3,$08,$28          ; C86A
spr_set_00_pose_55
        FCB    $07                      ; C86E  7 parts
        FCB    $A1,$94,$18,$20          ; C86F
        FCB    $A1,$96,$28,$20          ; C873
        FCB    $21,$AD,$28,$08          ; C877
        FCB    $81,$80,$F8,$21          ; C87B
        FCB    $01,$86,$F8,$09          ; C87F
        FCB    $81,$82,$08,$31          ; C883
        FCB    $81,$84,$08,$11          ; C887
spr_set_00_pose_56
        FCB    $07                      ; C88B  7 parts
        FCB    $21,$9B,$18,$28          ; C88C
        FCB    $A1,$98,$28,$20          ; C890
        FCB    $21,$9A,$28,$08          ; C894
        FCB    $81,$88,$09,$30          ; C898
        FCB    $81,$8A,$09,$10          ; C89C
        FCB    $81,$8C,$19,$30          ; C8A0
        FCB    $01,$93,$19,$18          ; C8A4
spr_set_00_pose_57
        FCB    $08                      ; C8A8  8 parts
        FCB    $81,$9C,$F8,$30          ; C8A9
        FCB    $81,$9E,$F8,$10          ; C8AD
        FCB    $81,$A0,$08,$20          ; C8B1
        FCB    $01,$A2,$08,$08          ; C8B5
        FCB    $A1,$AE,$FB,$30          ; C8B9
        FCB    $A1,$B0,$FB,$10          ; C8BD
        FCB    $A1,$B2,$0B,$20          ; C8C1
        FCB    $21,$C2,$0B,$08          ; C8C5
spr_set_00_pose_58
        FCB    $08                      ; C8C9  8 parts
        FCB    $A1,$B4,$E4,$2F          ; C8CA
        FCB    $A1,$B6,$F4,$2F          ; C8CE
        FCB    $A1,$B8,$04,$2F          ; C8D2
        FCB    $81,$A4,$E3,$20          ; C8D6
        FCB    $81,$A6,$F3,$20          ; C8DA
        FCB    $81,$A8,$03,$20          ; C8DE
        FCB    $81,$AA,$13,$20          ; C8E2
        FCB    $01,$AC,$F3,$08          ; C8E6
spr_set_00_pose_59
        FCB    $06                      ; C8EA  6 parts
        FCB    $E1,$C4,$08,$30          ; C8EB
        FCB    $E1,$C6,$08,$10          ; C8EF
        FCB    $E1,$C8,$F8,$20          ; C8F3
        FCB    $41,$E3,$08,$28          ; C8F7
        FCB    $C1,$CA,$F8,$30          ; C8FB
        FCB    $C1,$CC,$F8,$10          ; C8FF
spr_set_00_pose_5A
        FCB    $27                      ; C903  7 parts, shared shape
        FDB    spr_shape_C914           ; C904
        FCB    $41,$E2,$C1,$DE,$C1,$E0,$E1,$D6,$E1,$DA,$E1,$D8,$E1,$DC ; C906

* Shape of 7 parts (dx, dy), used by 4 poses.
spr_shape_C914
        FCB    $08,$28,$F8,$30,$F8,$10,$08,$30,$F8,$30,$08,$10,$F8,$10 ; C914
spr_set_00_pose_5B
        FCB    $27                      ; C922  7 parts, shared shape
        FDB    spr_shape_C914           ; C923
        FCB    $41,$E2,$C1,$DE,$C1,$E0,$E1,$E4,$E1,$E8,$E1,$E6,$E1,$EA ; C925
spr_set_00_pose_5C
        FCB    $07                      ; C933  7 parts
        FCB    $41,$E2,$08,$28          ; C934
        FCB    $C1,$DE,$F8,$30          ; C938
        FCB    $C1,$E0,$F8,$10          ; C93C
        FCB    $E1,$E4,$08,$30          ; C940
        FCB    $E1,$E8,$F8,$30          ; C944
        FCB    $E1,$EC,$12,$20          ; C948
        FCB    $E1,$EE,$02,$10          ; C94C
spr_set_00_pose_5D
        FCB    $27                      ; C950  7 parts, shared shape
        FDB    spr_shape_C914           ; C951
        FCB    $41,$E2,$C1,$DE,$C1,$E0,$E1,$CE,$E1,$D0,$E1,$D8,$E1,$DC ; C953
spr_set_00_pose_5E
        FCB    $27                      ; C961  7 parts, shared shape
        FDB    spr_shape_C914           ; C962
        FCB    $41,$E2,$C1,$DE,$C1,$E0,$E1,$D2,$E1,$D4,$E1,$D8,$E1,$DC ; C964
spr_set_00_pose_5F
        FCB    $08                      ; C972  8 parts
        FCB    $41,$E2,$08,$28          ; C973
        FCB    $C1,$DE,$F8,$30          ; C977
        FCB    $C1,$E0,$F8,$10          ; C97B
        FCB    $61,$C3,$18,$18          ; C97F
        FCB    $E1,$F0,$08,$30          ; C983
        FCB    $E1,$F4,$F8,$30          ; C987
        FCB    $E1,$F2,$08,$10          ; C98B
        FCB    $E1,$F6,$F8,$10          ; C98F
spr_set_00_pose_60
        FCB    $09                      ; C993  9 parts
        FCB    $41,$E2,$08,$28          ; C994
        FCB    $C1,$DE,$F8,$30          ; C998
        FCB    $C1,$E0,$F8,$10          ; C99C
        FCB    $E2,$5C,$08,$40          ; C9A0
        FCB    $E2,$5E,$F8,$40          ; C9A4
        FCB    $62,$61,$08,$28          ; C9A8
        FCB    $62,$60,$F8,$28          ; C9AC
        FCB    $E1,$D8,$08,$10          ; C9B0
        FCB    $E1,$DC,$F8,$10          ; C9B4
spr_set_00_pose_61
        FCB    $06                      ; C9B8  6 parts
        FCB    $C2,$6E,$FA,$30          ; C9B9
        FCB    $C2,$70,$FA,$10          ; C9BD
        FCB    $42,$76,$0A,$18          ; C9C1
        FCB    $E2,$62,$0A,$30          ; C9C5
        FCB    $E2,$66,$FA,$30          ; C9C9
        FCB    $E2,$64,$03,$10          ; C9CD
spr_set_00_pose_62
        FCB    $06                      ; C9D1  6 parts
        FCB    $C2,$72,$FA,$30          ; C9D2
        FCB    $C2,$74,$FA,$10          ; C9D6
        FCB    $E2,$68,$0A,$20          ; C9DA
        FCB    $E2,$6A,$FA,$20          ; C9DE
        FCB    $62,$6D,$0A,$08          ; C9E2
        FCB    $62,$6C,$FA,$08          ; C9E6
spr_set_00_pose_63
        FCB    $04                      ; C9EA  4 parts
        FCB    $8E,$34,$08,$10          ; C9EB
        FCB    $8E,$36,$18,$20          ; C9EF
        FCB    $0E,$38,$18,$08          ; C9F3
        FCB    $0E,$39,$28,$18          ; C9F7
spr_set_00_pose_64
        FCB    $03                      ; C9FB  3 parts
        FCB    $0E,$44,$08,$08          ; C9FC
        FCB    $8E,$40,$18,$10          ; CA00
        FCB    $8E,$42,$28,$10          ; CA04
spr_set_00_pose_65
        FCB    $C3,$8E,$3A              ; CA08  3 parts, common attribute, tiles count up
        FCB    $08,$08,$18,$08,$28,$08  ; CA0B
spr_set_00_pose_66
        FCB    $07                      ; CA11  7 parts
        FCB    $E0,$54,$18,$30          ; CA12
        FCB    $E0,$56,$18,$10          ; CA16
        FCB    $E0,$52,$28,$20          ; CA1A
        FCB    $60,$5E,$28,$08          ; CA1E
        FCB    $8B,$28,$08,$30          ; CA22
        FCB    $8B,$2A,$08,$10          ; CA26
        FCB    $8B,$2C,$18,$30          ; CA2A
spr_set_00_pose_67
        FCB    $09                      ; CA2E  9 parts
        FCB    $E0,$54,$18,$30          ; CA2F
        FCB    $E0,$56,$18,$10          ; CA33
        FCB    $E0,$52,$28,$20          ; CA37
        FCB    $60,$5E,$28,$08          ; CA3B
        FCB    $8B,$2E,$F8,$20          ; CA3F
        FCB    $0B,$36,$F8,$08          ; CA43
        FCB    $8B,$30,$08,$30          ; CA47
        FCB    $8B,$32,$08,$10          ; CA4B
        FCB    $8B,$34,$18,$30          ; CA4F

* Pose table of set 02: 95 poses, 00-5E.
spr_set_02
        FDB    spr_set_02_pose_00       ; CA53  pose 00
        FDB    spr_set_02_pose_01       ; CA55
        FDB    spr_set_02_pose_02       ; CA57
        FDB    spr_set_02_pose_03       ; CA59
        FDB    spr_set_02_pose_04       ; CA5B
        FDB    spr_set_02_pose_05       ; CA5D
        FDB    spr_set_02_pose_06       ; CA5F
        FDB    spr_set_02_pose_07       ; CA61
        FDB    spr_set_02_pose_08       ; CA63  pose 08
        FDB    spr_set_02_pose_09       ; CA65
        FDB    spr_set_02_pose_0A       ; CA67
        FDB    spr_set_02_pose_0B       ; CA69
        FDB    spr_set_02_pose_0C       ; CA6B
        FDB    spr_set_02_pose_0D       ; CA6D
        FDB    spr_set_02_pose_0E       ; CA6F
        FDB    spr_set_02_pose_0F       ; CA71
        FDB    spr_set_02_pose_10       ; CA73  pose 10
        FDB    spr_set_02_pose_11       ; CA75
        FDB    spr_set_02_pose_11       ; CA77
        FDB    spr_set_02_pose_11       ; CA79
        FDB    spr_set_02_pose_11       ; CA7B
        FDB    spr_set_02_pose_11       ; CA7D
        FDB    spr_set_02_pose_11       ; CA7F
        FDB    spr_set_02_pose_11       ; CA81
        FDB    spr_set_02_pose_18       ; CA83  pose 18
        FDB    spr_set_02_pose_19       ; CA85
        FDB    spr_set_02_pose_1A       ; CA87
        FDB    spr_set_02_pose_1B       ; CA89
        FDB    spr_set_02_pose_1B       ; CA8B
        FDB    spr_set_02_pose_1B       ; CA8D
        FDB    spr_set_02_pose_1E       ; CA8F
        FDB    spr_set_02_pose_1F       ; CA91
        FDB    spr_set_02_pose_20       ; CA93  pose 20
        FDB    spr_set_02_pose_21       ; CA95
        FDB    spr_set_02_pose_22       ; CA97
        FDB    spr_set_02_pose_23       ; CA99
        FDB    spr_set_02_pose_24       ; CA9B
        FDB    spr_set_02_pose_25       ; CA9D
        FDB    spr_set_02_pose_26       ; CA9F
        FDB    spr_set_02_pose_27       ; CAA1
        FDB    spr_set_02_pose_28       ; CAA3  pose 28
        FDB    spr_set_02_pose_29       ; CAA5
        FDB    spr_set_02_pose_29       ; CAA7
        FDB    spr_set_02_pose_29       ; CAA9
        FDB    spr_set_02_pose_29       ; CAAB
        FDB    spr_set_02_pose_29       ; CAAD
        FDB    spr_set_02_pose_29       ; CAAF
        FDB    spr_set_02_pose_29       ; CAB1
        FDB    spr_set_02_pose_29       ; CAB3  pose 30
        FDB    spr_set_02_pose_29       ; CAB5
        FDB    spr_set_02_pose_29       ; CAB7
        FDB    spr_set_02_pose_29       ; CAB9
        FDB    spr_set_02_pose_29       ; CABB
        FDB    spr_set_02_pose_29       ; CABD
        FDB    spr_set_02_pose_36       ; CABF
        FDB    spr_set_02_pose_36       ; CAC1
        FDB    spr_set_02_pose_36       ; CAC3  pose 38
        FDB    spr_set_02_pose_36       ; CAC5
        FDB    spr_set_02_pose_36       ; CAC7
        FDB    spr_set_02_pose_36       ; CAC9
        FDB    spr_set_02_pose_36       ; CACB
        FDB    spr_set_02_pose_36       ; CACD
        FDB    spr_set_02_pose_36       ; CACF
        FDB    spr_set_02_pose_36       ; CAD1
        FDB    spr_set_02_pose_36       ; CAD3  pose 40
        FDB    spr_set_02_pose_36       ; CAD5
        FDB    spr_set_02_pose_36       ; CAD7
        FDB    spr_set_02_pose_36       ; CAD9
        FDB    spr_set_02_pose_36       ; CADB
        FDB    spr_set_02_pose_36       ; CADD
        FDB    spr_set_02_pose_36       ; CADF
        FDB    spr_set_02_pose_36       ; CAE1
        FDB    spr_set_02_pose_36       ; CAE3  pose 48
        FDB    spr_set_02_pose_36       ; CAE5
        FDB    spr_set_02_pose_36       ; CAE7
        FDB    spr_set_02_pose_36       ; CAE9
        FDB    spr_set_02_pose_36       ; CAEB
        FDB    spr_set_02_pose_36       ; CAED
        FDB    spr_set_02_pose_36       ; CAEF
        FDB    spr_set_02_pose_36       ; CAF1
        FDB    spr_set_02_pose_36       ; CAF3  pose 50
        FDB    spr_set_02_pose_36       ; CAF5
        FDB    spr_set_02_pose_36       ; CAF7
        FDB    spr_set_02_pose_36       ; CAF9
        FDB    spr_set_02_pose_54       ; CAFB
        FDB    spr_set_02_pose_55       ; CAFD
        FDB    spr_set_02_pose_56       ; CAFF
        FDB    spr_set_02_pose_57       ; CB01
        FDB    spr_set_02_pose_58       ; CB03  pose 58
        FDB    spr_set_02_pose_59       ; CB05
        FDB    spr_set_02_pose_5A       ; CB07
        FDB    spr_set_02_pose_5B       ; CB09
        FDB    spr_set_02_pose_5C       ; CB0B
        FDB    spr_set_02_pose_5D       ; CB0D
        FDB    spr_set_02_pose_5E       ; CB0F
spr_set_02_pose_00
        FCB    $05                      ; CB11  5 parts
        FCB    $83,$60,$F8,$30          ; CB12
        FCB    $83,$62,$F8,$10          ; CB16
        FCB    $83,$64,$08,$30          ; CB1A
        FCB    $83,$66,$08,$10          ; CB1E
        FCB    $03,$72,$18,$18          ; CB22
spr_set_02_pose_01
        FCB    $25                      ; CB26  5 parts, shared shape
        FDB    spr_shape_CB33           ; CB27
        FCB    $83,$74,$83,$76,$83,$78,$83,$7A,$03,$73 ; CB29

* Shape of 5 parts (dx, dy), used by 2 poses.
spr_shape_CB33
        FCB    $F8,$30,$F8,$10,$08,$30,$08,$10,$18,$28 ; CB33
spr_set_02_pose_02
        FCB    $25                      ; CB3D  5 parts, shared shape
        FDB    spr_shape_CB33           ; CB3E
        FCB    $83,$7C,$83,$7E,$83,$80,$83,$82,$03,$84 ; CB40
spr_set_02_pose_03
        FCB    $C5,$83,$8E              ; CB4A  5 parts, common attribute, tiles count up
        FCB    $F8,$30,$F8,$10,$08,$30,$08,$10,$18,$20 ; CB4D
spr_set_02_pose_04
        FCB    $C4,$CA,$6A              ; CB57  4 parts, common attribute, tiles count up

* Shape of 4 parts (dx, dy), used by 1 pose; these are the coordinates of the record before.
spr_shape_CB5A
        FCB    $08,$30,$08,$10,$F8,$30,$F8,$10 ; CB5A
spr_set_02_pose_05
        FCB    $25                      ; CB62  5 parts, shared shape
        FDB    spr_shape_CB6F           ; CB63
        FCB    $CA,$62,$CA,$64,$CA,$66,$CA,$68,$4A,$72 ; CB65

* Shape of 5 parts (dx, dy), used by 2 poses.
spr_shape_CB6F
        FCB    $08,$30,$08,$10,$F8,$30,$F8,$10,$18,$28 ; CB6F
spr_set_02_pose_06
        FCB    $25                      ; CB79  5 parts, shared shape
        FDB    spr_shape_CB6F           ; CB7A
        FCB    $CA,$5A,$CA,$5C,$CA,$5E,$CA,$60,$4A,$73 ; CB7C
spr_set_02_pose_07
        FCB    $E4,$CA,$52              ; CB86  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_CB5A           ; CB89
spr_set_02_pose_08
        FCB    $05                      ; CB8B  5 parts
        FCB    $8C,$94,$F8,$30          ; CB8C
        FCB    $8C,$96,$F8,$10          ; CB90
        FCB    $8C,$98,$08,$30          ; CB94
        FCB    $8C,$9A,$08,$10          ; CB98
        FCB    $0C,$9C,$18,$38          ; CB9C
spr_set_02_pose_09
        FCB    $05                      ; CBA0  5 parts
        FCB    $8C,$9E,$F8,$2E          ; CBA1
        FCB    $8C,$A0,$08,$30          ; CBA5
        FCB    $8C,$96,$F8,$10          ; CBA9
        FCB    $8C,$9A,$08,$10          ; CBAD
        FCB    $0C,$AC,$18,$28          ; CBB1
spr_set_02_pose_0A
        FCB    $06                      ; CBB5  6 parts
        FCB    $8A,$82,$E0,$20          ; CBB6
        FCB    $8A,$84,$F0,$20          ; CBBA
        FCB    $0A,$8A,$F0,$08          ; CBBE
        FCB    $8A,$86,$00,$30          ; CBC2
        FCB    $8A,$88,$00,$10          ; CBC6
        FCB    $0A,$8B,$10,$18          ; CBCA
spr_set_02_pose_0B
        FCB    $07                      ; CBCE  7 parts
        FCB    $8A,$8C,$D8,$20          ; CBCF
        FCB    $0A,$91,$D8,$08          ; CBD3
        FCB    $8A,$8E,$E8,$20          ; CBD7
        FCB    $0A,$90,$E8,$08          ; CBDB
        FCB    $8A,$92,$F8,$20          ; CBDF
        FCB    $0A,$94,$F8,$08          ; CBE3
        FCB    $0A,$95,$08,$18          ; CBE7
spr_set_02_pose_0C
        FCB    $04                      ; CBEB  4 parts
        FCB    $8B,$D4,$00,$30          ; CBEC
        FCB    $8B,$D6,$00,$10          ; CBF0
        FCB    $8B,$D8,$10,$30          ; CBF4
        FCB    $0B,$DA,$10,$18          ; CBF8
spr_set_02_pose_0D
        FCB    $05                      ; CBFC  5 parts
        FCB    $8B,$DC,$F8,$10          ; CBFD
        FCB    $8B,$DE,$08,$20          ; CC01
        FCB    $0B,$E4,$08,$08          ; CC05
        FCB    $8B,$E0,$18,$10          ; CC09
        FCB    $8B,$E2,$28,$10          ; CC0D
spr_set_02_pose_0E
        FCB    $05                      ; CC11  5 parts
        FCB    $4A,$9E,$30,$00          ; CC12
        FCB    $CA,$96,$20,$08          ; CC16
        FCB    $CA,$98,$10,$08          ; CC1A
        FCB    $CA,$9A,$00,$08          ; CC1E
        FCB    $CA,$9C,$F0,$08          ; CC22
spr_set_02_pose_0F
        FCB    $05                      ; CC26  5 parts
        FCB    $8A,$74,$F0,$20          ; CC27
        FCB    $8A,$76,$00,$30          ; CC2B
        FCB    $8A,$78,$00,$10          ; CC2F
        FCB    $0A,$7B,$F0,$08          ; CC33
        FCB    $0A,$7A,$10,$08          ; CC37
spr_set_02_pose_10
        FCB    $04                      ; CC3B  4 parts
        FCB    $8A,$7C,$F8,$10          ; CC3C
        FCB    $8A,$7E,$08,$20          ; CC40
        FCB    $0A,$9F,$08,$08          ; CC44
        FCB    $8A,$80,$18,$00          ; CC48
spr_set_02_pose_11
        FCB    $C5,$8B,$C4              ; CC4C  5 parts, common attribute, tiles count up; also pose 12 13 14 15 16 17
        FCB    $F8,$30,$F8,$10,$08,$50,$08,$30,$08,$10 ; CC4F
spr_set_02_pose_18
        FCB    $05                      ; CC59  5 parts
        FCB    $8B,$CE,$F8,$28          ; CC5A
        FCB    $8B,$D0,$08,$28          ; CC5E
        FCB    $0B,$D3,$F8,$10          ; CC62
        FCB    $0B,$D2,$08,$10          ; CC66
        FCB    $0B,$DB,$18,$30          ; CC6A
spr_set_02_pose_19
        FCB    $08                      ; CC6E  8 parts
        FCB    $4A,$39,$08,$50          ; CC6F
        FCB    $CA,$3A,$F8,$48          ; CC73
        FCB    $CA,$3C,$E8,$48          ; CC77
        FCB    $8C,$D0,$F8,$40          ; CC7B
        FCB    $8C,$D2,$F8,$20          ; CC7F
        FCB    $0C,$AD,$F8,$08          ; CC83
        FCB    $8C,$D4,$08,$30          ; CC87
        FCB    $8C,$D6,$08,$10          ; CC8B
spr_set_02_pose_1A
        FCB    $C5,$8C,$B2              ; CC8F  5 parts, common attribute, tiles count up
        FCB    $F8,$30,$F8,$10,$08,$30,$08,$10,$18,$30 ; CC92
spr_set_02_pose_1B
        FCB    $C4,$CC,$BC              ; CC9C  4 parts, common attribute, tiles count up; also pose 1C 1D

* Shape of 4 parts (dx, dy), used by 1 pose; these are the coordinates of the record before.
spr_shape_CC9F
        FCB    $08,$30,$08,$10,$F8,$30,$F8,$10 ; CC9F
spr_set_02_pose_1E
        FCB    $A4,$CC                  ; CCA7  4 parts, common attribute, shared shape
        FDB    spr_shape_CC9F           ; CCA9
        FCB    $CC,$BE,$CE,$C2          ; CCAB
spr_set_02_pose_1F
        FCB    $26                      ; CCAF  6 parts, shared shape
        FDB    spr_shape_CCBE           ; CCB0
        FCB    $4A,$46,$4A,$47,$CA,$3E,$CA,$40,$CA,$42,$CA,$44 ; CCB2

* Shape of 6 parts (dx, dy), used by 1 pose.
spr_shape_CCBE
        FCB    $18,$28,$18,$08,$08,$30,$08,$10,$F8,$30,$F8,$10 ; CCBE
spr_set_02_pose_20
        FCB    $06                      ; CCCA  6 parts
        FCB    $4A,$50,$18,$28          ; CCCB
        FCB    $4A,$51,$18,$08          ; CCCF
        FCB    $CA,$48,$08,$30          ; CCD3
        FCB    $CA,$4A,$08,$10          ; CCD7
        FCB    $CA,$4C,$F8,$30          ; CCDB
        FCB    $CA,$4E,$F8,$10          ; CCDF
spr_set_02_pose_21
        FCB    $07                      ; CCE3  7 parts
        FCB    $CB,$46,$10,$30          ; CCE4
        FCB    $CB,$48,$10,$10          ; CCE8
        FCB    $CB,$4A,$00,$30          ; CCEC
        FCB    $CB,$4C,$00,$10          ; CCF0
        FCB    $CB,$4E,$F0,$40          ; CCF4
        FCB    $4B,$50,$F0,$28          ; CCF8
        FCB    $4B,$51,$F0,$08          ; CCFC
spr_set_02_pose_22
        FCB    $C5,$CB,$3C              ; CD00  5 parts, common attribute, tiles count up
        FCB    $0B,$47,$0B,$27,$0B,$07,$FB,$37,$FB,$17 ; CD03
spr_set_02_pose_23
        FCB    $06                      ; CD0D  6 parts
        FCB    $CB,$52,$20,$34          ; CD0E
        FCB    $CB,$54,$10,$34          ; CD12
        FCB    $CB,$56,$10,$14          ; CD16
        FCB    $CB,$58,$00,$34          ; CD1A
        FCB    $CB,$5A,$00,$14          ; CD1E
        FCB    $4B,$3B,$F0,$0C          ; CD22
spr_set_02_pose_24
        FCB    $C4,$CB,$66              ; CD26  4 parts, common attribute, tiles count up
        FCB    $0A,$34,$0A,$14,$FA,$34,$FA,$14 ; CD29
spr_set_02_pose_25
        FCB    $C5,$CB,$6E              ; CD31  5 parts, common attribute, tiles count up
        FCB    $18,$30,$08,$30,$08,$10,$F8,$30,$F8,$10 ; CD34
spr_set_02_pose_26
        FCB    $06                      ; CD3E  6 parts
        FCB    $CB,$5C,$08,$40          ; CD3F
        FCB    $CB,$5E,$08,$20          ; CD43
        FCB    $4B,$65,$08,$08          ; CD47
        FCB    $CB,$60,$F8,$40          ; CD4B
        FCB    $CB,$62,$F8,$20          ; CD4F
        FCB    $4B,$64,$F8,$08          ; CD53
spr_set_02_pose_27
        FCB    $06                      ; CD57  6 parts
        FCB    $CB,$B0,$20,$20          ; CD58
        FCB    $CB,$B2,$10,$30          ; CD5C
        FCB    $4B,$B9,$10,$18          ; CD60
        FCB    $CB,$B4,$00,$30          ; CD64
        FCB    $CB,$B6,$00,$10          ; CD68
        FCB    $4B,$B8,$F0,$18          ; CD6C
spr_set_02_pose_28
        FCB    $07                      ; CD70  7 parts
        FCB    $CB,$BA,$10,$30          ; CD71
        FCB    $4B,$E5,$10,$18          ; CD75
        FCB    $CB,$BC,$00,$30          ; CD79
        FCB    $CB,$BE,$00,$10          ; CD7D
        FCB    $CB,$C0,$F0,$30          ; CD81
        FCB    $4B,$C2,$F0,$18          ; CD85
        FCB    $4B,$C3,$E0,$28          ; CD89
spr_set_02_pose_29
        FCB    $05                      ; CD8D  5 parts; also pose 2A 2B 2C 2D 2E 2F 30 31 32 33 34 35
        FCB    $8C,$88,$F8,$30          ; CD8E
        FCB    $8C,$8A,$F8,$10          ; CD92
        FCB    $8C,$8C,$08,$20          ; CD96
        FCB    $0C,$8E,$08,$08          ; CD9A
        FCB    $0C,$8F,$18,$28          ; CD9E
spr_set_02_pose_36
        FCB    $09                      ; CDA2  9 parts; also pose 37 38 39 3A 3B 3C 3D 3E 3F 40 41 42 43 44 45 46 47 48 49 4A 4B 4C 4D 4E 4F 50 51 52 53
        FCB    $91,$7A,$F8,$20          ; CDA3
        FCB    $11,$87,$F8,$08          ; CDA7
        FCB    $91,$7C,$08,$30          ; CDAB
        FCB    $91,$7E,$08,$10          ; CDAF
        FCB    $8C,$90,$18,$20          ; CDB3
        FCB    $8C,$92,$28,$20          ; CDB7
        FCB    $0C,$9D,$28,$08          ; CDBB
        FCB    $0F,$FF,$18,$08          ; CDBF
        FCB    $0C,$A7,$08,$24          ; CDC3
spr_set_02_pose_54
        FCB    $07                      ; CDC7  7 parts
        FCB    $91,$80,$F8,$20          ; CDC8
        FCB    $11,$86,$F8,$08          ; CDCC
        FCB    $91,$82,$08,$30          ; CDD0
        FCB    $91,$84,$08,$10          ; CDD4
        FCB    $8C,$A2,$18,$20          ; CDD8
        FCB    $8C,$A4,$28,$20          ; CDDC
        FCB    $0C,$A6,$28,$08          ; CDE0
spr_set_02_pose_55
        FCB    $07                      ; CDE4  7 parts
        FCB    $91,$88,$08,$30          ; CDE5
        FCB    $91,$8A,$08,$10          ; CDE9
        FCB    $91,$8C,$18,$30          ; CDED
        FCB    $11,$93,$18,$18          ; CDF1
        FCB    $0C,$AB,$18,$28          ; CDF5
        FCB    $8C,$A8,$28,$20          ; CDF9
        FCB    $0C,$AA,$28,$08          ; CDFD
spr_set_02_pose_56
        FCB    $08                      ; CE01  8 parts
        FCB    $91,$9C,$00,$30          ; CE02
        FCB    $91,$9E,$00,$10          ; CE06
        FCB    $91,$A0,$10,$20          ; CE0A
        FCB    $11,$A2,$10,$08          ; CE0E
        FCB    $8C,$80,$04,$30          ; CE12
        FCB    $0C,$86,$04,$18          ; CE16
        FCB    $8C,$82,$14,$30          ; CE1A
        FCB    $8C,$84,$14,$10          ; CE1E
spr_set_02_pose_57
        FCB    $09                      ; CE22  9 parts
        FCB    $91,$A4,$EB,$20          ; CE23
        FCB    $91,$A6,$FB,$20          ; CE27
        FCB    $11,$AC,$FB,$08          ; CE2B
        FCB    $91,$A8,$0B,$20          ; CE2F
        FCB    $91,$AA,$1B,$20          ; CE33
        FCB    $0C,$87,$E4,$27          ; CE37
        FCB    $8C,$7A,$F4,$2F          ; CE3B
        FCB    $8C,$7C,$04,$2F          ; CE3F
        FCB    $8C,$7E,$14,$2F          ; CE43
spr_set_02_pose_58
        FCB    $09                      ; CE47  9 parts
        FCB    $93,$2A,$F8,$30          ; CE48
        FCB    $93,$2C,$F8,$10          ; CE4C
        FCB    $93,$2E,$08,$30          ; CE50
        FCB    $93,$30,$08,$10          ; CE54
        FCB    $83,$68,$08,$20          ; CE58
        FCB    $83,$6A,$18,$30          ; CE5C
        FCB    $83,$6C,$18,$10          ; CE60
        FCB    $83,$6E,$28,$30          ; CE64
        FCB    $83,$70,$28,$10          ; CE68
spr_set_02_pose_59
        FCB    $09                      ; CE6C  9 parts
        FCB    $93,$32,$F8,$30          ; CE6D
        FCB    $93,$34,$F8,$10          ; CE71
        FCB    $93,$36,$08,$30          ; CE75
        FCB    $93,$38,$08,$10          ; CE79
        FCB    $83,$86,$08,$20          ; CE7D
        FCB    $83,$88,$18,$30          ; CE81
        FCB    $03,$85,$18,$18          ; CE85
        FCB    $83,$8A,$28,$30          ; CE89
        FCB    $83,$8C,$28,$10          ; CE8D
spr_set_02_pose_5A
        FCB    $02                      ; CE91  2 parts
        FCB    $8A,$52,$F8,$30          ; CE92
        FCB    $8A,$56,$08,$30          ; CE96
spr_set_02_pose_5B
        FCB    $03                      ; CE9A  3 parts
        FCB    $8A,$5A,$F8,$30          ; CE9B
        FCB    $8A,$5E,$08,$30          ; CE9F
        FCB    $0A,$73,$E8,$28          ; CEA3
spr_set_02_pose_5C
        FCB    $03                      ; CEA7  3 parts
        FCB    $4A,$39,$08,$08          ; CEA8
        FCB    $CA,$3A,$F8,$00          ; CEAC
        FCB    $CA,$3C,$E8,$00          ; CEB0
spr_set_02_pose_5D
        FCB    $08                      ; CEB4  8 parts
        FCB    $CA,$74,$28,$20          ; CEB5
        FCB    $CA,$76,$18,$30          ; CEB9
        FCB    $CA,$78,$18,$10          ; CEBD
        FCB    $4A,$7B,$28,$08          ; CEC1
        FCB    $4A,$7A,$08,$08          ; CEC5
        FCB    $9B,$28,$08,$30          ; CEC9
        FCB    $9B,$2A,$08,$10          ; CECD
        FCB    $9B,$2C,$18,$30          ; CED1
spr_set_02_pose_5E
        FCB    $0A                      ; CED5  10 parts
        FCB    $CA,$74,$28,$20          ; CED6
        FCB    $CA,$76,$18,$30          ; CEDA
        FCB    $CA,$78,$18,$10          ; CEDE
        FCB    $4A,$7B,$28,$08          ; CEE2
        FCB    $4A,$7A,$08,$08          ; CEE6
        FCB    $9B,$2E,$F8,$20          ; CEEA
        FCB    $1B,$36,$F8,$08          ; CEEE
        FCB    $9B,$30,$08,$30          ; CEF2
        FCB    $9B,$32,$08,$10          ; CEF6
        FCB    $9B,$34,$18,$30          ; CEFA

* Pose table of set 03: 123 poses, 00-7A.
spr_set_03
        FDB    spr_set_03_pose_00       ; CEFE  pose 00
        FDB    spr_set_03_pose_01       ; CF00
        FDB    spr_set_03_pose_02       ; CF02
        FDB    spr_set_03_pose_03       ; CF04
        FDB    spr_set_03_pose_04       ; CF06
        FDB    spr_set_03_pose_05       ; CF08
        FDB    spr_set_03_pose_06       ; CF0A
        FDB    spr_set_03_pose_07       ; CF0C
        FDB    spr_set_03_pose_08       ; CF0E  pose 08
        FDB    spr_set_03_pose_09       ; CF10
        FDB    spr_set_03_pose_0A       ; CF12
        FDB    spr_set_03_pose_0B       ; CF14
        FDB    spr_set_03_pose_0C       ; CF16
        FDB    spr_set_03_pose_0D       ; CF18
        FDB    spr_set_03_pose_0E       ; CF1A
        FDB    spr_set_03_pose_0F       ; CF1C
        FDB    spr_set_03_pose_10       ; CF1E  pose 10
        FDB    spr_set_03_pose_11       ; CF20
        FDB    spr_set_03_pose_12       ; CF22
        FDB    spr_set_03_pose_13       ; CF24
        FDB    spr_set_03_pose_14       ; CF26
        FDB    spr_set_03_pose_15       ; CF28
        FDB    spr_set_03_pose_16       ; CF2A
        FDB    spr_set_03_pose_17       ; CF2C
        FDB    spr_set_03_pose_18       ; CF2E  pose 18
        FDB    spr_set_03_pose_19       ; CF30
        FDB    spr_set_03_pose_1A       ; CF32
        FDB    spr_set_03_pose_1B       ; CF34
        FDB    spr_set_03_pose_1C       ; CF36
        FDB    spr_set_03_pose_1D       ; CF38
        FDB    spr_set_03_pose_1E       ; CF3A
        FDB    spr_set_03_pose_1F       ; CF3C
        FDB    spr_set_03_pose_20       ; CF3E  pose 20
        FDB    spr_set_03_pose_21       ; CF40
        FDB    spr_set_03_pose_22       ; CF42
        FDB    spr_set_03_pose_23       ; CF44
        FDB    spr_set_03_pose_24       ; CF46
        FDB    spr_set_03_pose_25       ; CF48
        FDB    spr_set_03_pose_26       ; CF4A
        FDB    spr_set_03_pose_27       ; CF4C
        FDB    spr_set_03_pose_27       ; CF4E  pose 28
        FDB    spr_set_03_pose_27       ; CF50
        FDB    spr_set_03_pose_27       ; CF52
        FDB    spr_set_03_pose_2B       ; CF54
        FDB    spr_set_03_pose_2C       ; CF56
        FDB    spr_set_03_pose_2D       ; CF58
        FDB    spr_set_03_pose_2E       ; CF5A
        FDB    spr_set_03_pose_2F       ; CF5C
        FDB    spr_set_03_pose_30       ; CF5E  pose 30
        FDB    spr_set_03_pose_31       ; CF60
        FDB    spr_set_03_pose_32       ; CF62
        FDB    spr_set_03_pose_33       ; CF64
        FDB    spr_set_03_pose_34       ; CF66
        FDB    spr_set_03_pose_35       ; CF68
        FDB    spr_set_03_pose_36       ; CF6A
        FDB    spr_set_03_pose_37       ; CF6C
        FDB    spr_set_03_pose_38       ; CF6E  pose 38
        FDB    spr_set_03_pose_39       ; CF70
        FDB    spr_set_03_pose_3A       ; CF72
        FDB    spr_set_03_pose_3B       ; CF74
        FDB    spr_set_03_pose_3C       ; CF76
        FDB    spr_shape_D4BA           ; CF78
        FDB    spr_shape_D4BA           ; CF7A
        FDB    spr_shape_D4BA           ; CF7C
        FDB    spr_shape_D4BA           ; CF7E  pose 40
        FDB    spr_set_03_pose_41       ; CF80
        FDB    spr_set_03_pose_41       ; CF82
        FDB    spr_set_03_pose_41       ; CF84
        FDB    spr_set_03_pose_44       ; CF86
        FDB    spr_set_03_pose_45       ; CF88
        FDB    spr_set_03_pose_46       ; CF8A
        FDB    spr_set_03_pose_47       ; CF8C
        FDB    spr_set_03_pose_48       ; CF8E  pose 48
        FDB    spr_set_03_pose_49       ; CF90
        FDB    spr_set_03_pose_4A       ; CF92
        FDB    spr_set_03_pose_4B       ; CF94
        FDB    spr_set_03_pose_4C       ; CF96
        FDB    spr_set_03_pose_4D       ; CF98
        FDB    spr_set_03_pose_4E       ; CF9A
        FDB    spr_set_03_pose_4F       ; CF9C
        FDB    spr_set_03_pose_50       ; CF9E  pose 50
        FDB    spr_set_03_pose_51       ; CFA0
        FDB    spr_set_03_pose_52       ; CFA2
        FDB    spr_set_03_pose_53       ; CFA4
        FDB    spr_set_03_pose_54       ; CFA6
        FDB    spr_set_03_pose_55       ; CFA8
        FDB    spr_set_03_pose_56       ; CFAA
        FDB    spr_set_03_pose_57       ; CFAC
        FDB    spr_set_03_pose_58       ; CFAE  pose 58
        FDB    spr_set_03_pose_59       ; CFB0
        FDB    spr_set_03_pose_5A       ; CFB2
        FDB    spr_set_03_pose_5B       ; CFB4
        FDB    spr_set_03_pose_5C       ; CFB6
        FDB    spr_set_03_pose_5D       ; CFB8
        FDB    spr_set_03_pose_5E       ; CFBA
        FDB    spr_set_03_pose_5F       ; CFBC
        FDB    spr_set_03_pose_60       ; CFBE  pose 60
        FDB    spr_set_03_pose_61       ; CFC0
        FDB    spr_set_03_pose_62       ; CFC2
        FDB    spr_set_03_pose_63       ; CFC4
        FDB    spr_set_03_pose_64       ; CFC6
        FDB    spr_set_03_pose_65       ; CFC8
        FDB    spr_set_03_pose_65       ; CFCA
        FDB    spr_set_03_pose_65       ; CFCC
        FDB    spr_set_03_pose_68       ; CFCE  pose 68
        FDB    spr_set_03_pose_69       ; CFD0
        FDB    spr_set_03_pose_6A       ; CFD2
        FDB    spr_set_03_pose_6B       ; CFD4
        FDB    spr_set_03_pose_6C       ; CFD6
        FDB    spr_set_03_pose_6D       ; CFD8
        FDB    spr_set_03_pose_6E       ; CFDA
        FDB    spr_set_03_pose_6F       ; CFDC
        FDB    spr_set_03_pose_70       ; CFDE  pose 70
        FDB    spr_set_03_pose_71       ; CFE0
        FDB    spr_set_03_pose_72       ; CFE2
        FDB    spr_set_03_pose_73       ; CFE4
        FDB    spr_set_03_pose_74       ; CFE6
        FDB    spr_set_03_pose_75       ; CFE8
        FDB    spr_set_03_pose_76       ; CFEA
        FDB    spr_set_03_pose_77       ; CFEC
        FDB    spr_set_03_pose_78       ; CFEE  pose 78
        FDB    spr_set_03_pose_79       ; CFF0
        FDB    spr_set_03_pose_7A       ; CFF2
spr_set_03_pose_00
        FCB    $06                      ; CFF4  6 parts
        FCB    $05,$10,$F7,$38          ; CFF5
        FCB    $00,$1B,$F8,$28          ; CFF9
        FCB    $80,$1C,$F8,$10          ; CFFD
        FCB    $05,$11,$07,$38          ; D001
        FCB    $00,$1F,$08,$28          ; D005
        FCB    $80,$20,$08,$10          ; D009
spr_set_03_pose_01
        FCB    $26                      ; D00D  6 parts, shared shape
        FDB    spr_shape_D01C           ; D00E
        FCB    $05,$10,$00,$23,$80,$24,$05,$11,$00,$27,$80,$28 ; D010

* Shape of 6 parts (dx, dy), used by 6 poses.
spr_shape_D01C
        FCB    $F8,$38,$F8,$28,$F8,$10,$08,$38,$08,$28,$08,$10 ; D01C
spr_set_03_pose_02
        FCB    $06                      ; D028  6 parts
        FCB    $05,$12,$F9,$38          ; D029
        FCB    $00,$23,$F8,$28          ; D02D
        FCB    $80,$2E,$F8,$10          ; D031
        FCB    $05,$13,$09,$38          ; D035
        FCB    $00,$27,$08,$28          ; D039
        FCB    $80,$30,$08,$10          ; D03D
spr_set_03_pose_03
        FCB    $26                      ; D041  6 parts, shared shape
        FDB    spr_shape_D01C           ; D042
        FCB    $05,$12,$00,$1B,$80,$2A,$05,$13,$00,$1F,$80,$2C ; D044
spr_set_03_pose_04
        FCB    $26                      ; D050  6 parts, shared shape
        FDB    spr_shape_D01C           ; D051
        FCB    $05,$04,$00,$03,$80,$04,$05,$05,$00,$07,$80,$08 ; D053
spr_set_03_pose_05
        FCB    $26                      ; D05F  6 parts, shared shape
        FDB    spr_shape_D01C           ; D060
        FCB    $05,$04,$00,$03,$80,$12,$05,$05,$00,$07,$80,$14 ; D062
spr_set_03_pose_06
        FCB    $26                      ; D06E  6 parts, shared shape
        FDB    spr_shape_D01C           ; D06F
        FCB    $05,$06,$00,$0B,$80,$0C,$05,$07,$00,$0F,$80,$10 ; D071
spr_set_03_pose_07
        FCB    $26                      ; D07D  6 parts, shared shape
        FDB    spr_shape_D01C           ; D07E
        FCB    $05,$06,$00,$0B,$80,$16,$05,$07,$00,$0F,$80,$18 ; D080
spr_set_03_pose_08
        FCB    $24                      ; D08C  4 parts, shared shape
        FDB    spr_shape_D097           ; D08D
        FCB    $85,$00,$80,$34,$80,$36,$80,$38 ; D08F

* Shape of 4 parts (dx, dy), used by 3 poses.
spr_shape_D097
        FCB    $F8,$30,$F8,$10,$08,$30,$08,$10 ; D097
spr_set_03_pose_09
        FCB    $06                      ; D09F  6 parts
        FCB    $05,$02,$F8,$38          ; D0A0
        FCB    $05,$03,$08,$38          ; D0A4
        FCB    $00,$3B,$F8,$28          ; D0A8
        FCB    $00,$3D,$08,$28          ; D0AC
        FCB    $80,$34,$F8,$10          ; D0B0
        FCB    $80,$38,$08,$10          ; D0B4
spr_set_03_pose_0A
        FCB    $05                      ; D0B8  5 parts
        FCB    $85,$0A,$E8,$20          ; D0B9
        FCB    $80,$40,$F8,$20          ; D0BD
        FCB    $00,$44,$F8,$08          ; D0C1
        FCB    $80,$42,$08,$20          ; D0C5
        FCB    $00,$45,$08,$08          ; D0C9
spr_set_03_pose_0B
        FCB    $03                      ; D0CD  3 parts
        FCB    $85,$08,$D8,$10          ; D0CE
        FCB    $80,$48,$E8,$10          ; D0D2
        FCB    $80,$4A,$F8,$10          ; D0D6
spr_set_03_pose_0C
        FCB    $24                      ; D0DA  4 parts, shared shape
        FDB    spr_shape_D0E5           ; D0DB
        FCB    $80,$58,$00,$5F,$85,$14,$80,$5C ; D0DD

* Shape of 4 parts (dx, dy), used by 2 poses.
spr_shape_D0E5
        FCB    $F8,$20,$F8,$08,$08,$30,$08,$10 ; D0E5
spr_set_03_pose_0D
        FCB    $03                      ; D0ED  3 parts
        FCB    $80,$60,$08,$10          ; D0EE
        FCB    $80,$62,$18,$10          ; D0F2
        FCB    $85,$16,$28,$10          ; D0F6
spr_set_03_pose_0E
        FCB    $03                      ; D0FA  3 parts
        FCB    $C5,$0C,$18,$08          ; D0FB
        FCB    $C0,$4E,$08,$08          ; D0FF
        FCB    $C0,$50,$F8,$08          ; D103
spr_set_03_pose_0F
        FCB    $24                      ; D107  4 parts, shared shape
        FDB    spr_shape_D0E5           ; D108
        FCB    $80,$52,$00,$5E,$85,$0E,$80,$56 ; D10A
spr_set_03_pose_10
        FCB    $04                      ; D112  4 parts
        FCB    $80,$66,$F8,$10          ; D113
        FCB    $05,$18,$08,$28          ; D117
        FCB    $00,$69,$08,$18          ; D11B
        FCB    $00,$6A,$08,$08          ; D11F
spr_set_03_pose_11
        FCB    $04                      ; D123  4 parts
        FCB    $80,$8C,$F8,$30          ; D124
        FCB    $80,$8E,$F8,$10          ; D128
        FCB    $85,$22,$04,$30          ; D12C
        FCB    $80,$92,$08,$10          ; D130
spr_set_03_pose_12
        FCB    $05                      ; D134  5 parts
        FCB    $80,$94,$F8,$30          ; D135
        FCB    $80,$96,$F8,$10          ; D139
        FCB    $05,$1B,$08,$38          ; D13D
        FCB    $00,$99,$08,$28          ; D141
        FCB    $80,$9A,$08,$10          ; D145
spr_set_03_pose_13
        FCB    $07                      ; D149  7 parts
        FCB    $05,$19,$08,$38          ; D14A
        FCB    $05,$1A,$18,$38          ; D14E
        FCB    $80,$6C,$F8,$20          ; D152
        FCB    $00,$6B,$F8,$08          ; D156
        FCB    $00,$6F,$08,$28          ; D15A
        FCB    $80,$70,$08,$10          ; D15E
        FCB    $00,$73,$18,$28          ; D162
spr_set_03_pose_14
        FCB    $24                      ; D166  4 parts, shared shape
        FDB    spr_shape_D097           ; D167
        FCB    $80,$74,$80,$76,$85,$1C,$80,$7A ; D169
spr_set_03_pose_15
        FCB    $24                      ; D171  4 parts, shared shape
        FDB    spr_shape_D097           ; D172
        FCB    $80,$7C,$80,$7E,$85,$1E,$80,$82 ; D174
spr_set_03_pose_16
        FCB    $05                      ; D17C  5 parts
        FCB    $80,$84,$F8,$20          ; D17D
        FCB    $00,$9C,$F8,$08          ; D181
        FCB    $85,$20,$08,$30          ; D185
        FCB    $80,$88,$08,$10          ; D189
        FCB    $80,$8A,$18,$30          ; D18D
spr_set_03_pose_17
        FCB    $06                      ; D191  6 parts
        FCB    $05,$2A,$F8,$30          ; D192
        FCB    $00,$9F,$F8,$28          ; D196
        FCB    $80,$A0,$F8,$10          ; D19A
        FCB    $05,$2B,$08,$38          ; D19E
        FCB    $00,$A3,$08,$28          ; D1A2
        FCB    $80,$A4,$08,$10          ; D1A6
spr_set_03_pose_18
        FCB    $07                      ; D1AA  7 parts
        FCB    $05,$28,$F8,$28          ; D1AB
        FCB    $05,$29,$08,$28          ; D1AF
        FCB    $00,$A7,$F8,$18          ; D1B3
        FCB    $00,$A9,$08,$18          ; D1B7
        FCB    $00,$AA,$F8,$08          ; D1BB
        FCB    $00,$AB,$08,$08          ; D1BF
        FCB    $03,$1B,$18,$28          ; D1C3
spr_set_03_pose_19
        FCB    $06                      ; D1C7  6 parts
        FCB    $05,$24,$F0,$28          ; D1C8
        FCB    $00,$B5,$F0,$18          ; D1CC
        FCB    $00,$9D,$10,$18          ; D1D0
        FCB    $80,$B6,$00,$20          ; D1D4
        FCB    $00,$B8,$F0,$08          ; D1D8
        FCB    $00,$B9,$00,$08          ; D1DC
spr_set_03_pose_1A
        FCB    $07                      ; D1E0  7 parts
        FCB    $00,$D5,$F8,$18          ; D1E1
        FCB    $00,$D9,$F8,$08          ; D1E5
        FCB    $00,$D7,$08,$28          ; D1E9
        FCB    $00,$D8,$08,$18          ; D1ED
        FCB    $00,$D6,$08,$08          ; D1F1
        FCB    $05,$37,$F8,$38          ; D1F5
        FCB    $05,$3C,$F8,$28          ; D1F9
spr_set_03_pose_1B
        FCB    $05                      ; D1FD  5 parts
        FCB    $80,$BE,$00,$30          ; D1FE
        FCB    $80,$BA,$00,$10          ; D202
        FCB    $80,$BC,$10,$10          ; D206
        FCB    $05,$31,$10,$38          ; D20A
        FCB    $05,$32,$10,$28          ; D20E
spr_set_03_pose_1C
        FCB    $06                      ; D212  6 parts
        FCB    $05,$2C,$E8,$38          ; D213
        FCB    $00,$AD,$E8,$28          ; D217
        FCB    $80,$AE,$E8,$10          ; D21B
        FCB    $05,$2D,$F8,$38          ; D21F
        FCB    $00,$B1,$F8,$28          ; D223
        FCB    $80,$B2,$F8,$10          ; D227
spr_set_03_pose_1D
        FCB    $07                      ; D22B  7 parts
        FCB    $0B,$F6,$D8,$38          ; D22C
        FCB    $05,$26,$E8,$38          ; D230
        FCB    $0B,$EF,$E8,$28          ; D234
        FCB    $8B,$F0,$E8,$10          ; D238
        FCB    $05,$27,$F8,$38          ; D23C
        FCB    $0B,$F3,$F8,$28          ; D240
        FCB    $8B,$F4,$F8,$10          ; D244
spr_set_03_pose_1E
        FCB    $05                      ; D248  5 parts
        FCB    $05,$30,$F8,$38          ; D249
        FCB    $00,$C5,$F8,$28          ; D24D
        FCB    $80,$C6,$F8,$10          ; D251
        FCB    $80,$C8,$08,$30          ; D255
        FCB    $80,$CA,$08,$10          ; D259
spr_set_03_pose_1F
        FCB    $06                      ; D25D  6 parts
        FCB    $05,$33,$F8,$38          ; D25E
        FCB    $00,$CD,$F8,$28          ; D262
        FCB    $80,$CE,$F8,$10          ; D266
        FCB    $80,$D0,$08,$30          ; D26A
        FCB    $80,$D2,$08,$10          ; D26E
        FCB    $00,$C3,$18,$38          ; D272
spr_set_03_pose_20
        FCB    $05                      ; D276  5 parts
        FCB    $05,$4C,$00,$38          ; D277
        FCB    $01,$01,$00,$28          ; D27B
        FCB    $81,$02,$00,$10          ; D27F
        FCB    $05,$4D,$10,$38          ; D283
        FCB    $01,$05,$10,$28          ; D287
spr_set_03_pose_21
        FCB    $05                      ; D28B  5 parts
        FCB    $81,$06,$00,$30          ; D28C
        FCB    $81,$08,$00,$10          ; D290
        FCB    $05,$51,$10,$38          ; D294
        FCB    $05,$52,$10,$28          ; D298
        FCB    $81,$0C,$10,$10          ; D29C
spr_set_03_pose_22
        FCB    $26                      ; D2A0  6 parts, shared shape
        FDB    spr_shape_D2AF           ; D2A1
        FCB    $05,$40,$01,$13,$81,$14,$05,$41,$01,$17,$01,$18 ; D2A3

* Shape of 6 parts (dx, dy), used by 3 poses.
spr_shape_D2AF
        FCB    $F8,$38,$F8,$28,$F8,$10,$08,$38,$08,$28,$08,$18 ; D2AF
spr_set_03_pose_23
        FCB    $26                      ; D2BB  6 parts, shared shape
        FDB    spr_shape_D2CA           ; D2BC
        FCB    $05,$46,$01,$1B,$81,$1C,$05,$47,$01,$1F,$81,$20 ; D2BE

* Shape of 6 parts (dx, dy), used by 2 poses.
spr_shape_D2CA
        FCB    $F8,$38,$F8,$28,$F8,$10,$08,$38,$08,$28,$08,$10 ; D2CA
spr_set_03_pose_24
        FCB    $26                      ; D2D6  6 parts, shared shape
        FDB    spr_shape_D2CA           ; D2D7
        FCB    $05,$42,$01,$29,$81,$2A,$05,$43,$01,$2D,$81,$2E ; D2D9
spr_set_03_pose_25
        FCB    $26                      ; D2E5  6 parts, shared shape
        FDB    spr_shape_D2AF           ; D2E6
        FCB    $05,$48,$01,$31,$81,$32,$05,$49,$01,$35,$01,$3D ; D2E8
spr_set_03_pose_26
        FCB    $26                      ; D2F4  6 parts, shared shape
        FDB    spr_shape_D2AF           ; D2F5
        FCB    $05,$44,$01,$37,$81,$38,$05,$45,$01,$3B,$01,$3C ; D2F7
spr_set_03_pose_27
        FCB    $05                      ; D303  5 parts; also pose 28 29 2A
        FCB    $05,$4E,$F0,$28          ; D304
        FCB    $05,$4F,$00,$28          ; D308
        FCB    $01,$0F,$F0,$18          ; D30C
        FCB    $01,$11,$00,$18          ; D310
        FCB    $01,$19,$00,$08          ; D314
spr_set_03_pose_2B
        FCB    $05                      ; D318  5 parts
        FCB    $81,$22,$00,$20          ; D319
        FCB    $01,$27,$00,$08          ; D31D
        FCB    $05,$53,$10,$30          ; D321
        FCB    $05,$54,$10,$20          ; D325
        FCB    $01,$26,$10,$18          ; D329
spr_set_03_pose_2C
        FCB    $06                      ; D32D  6 parts
        FCB    $48,$E6,$08,$38          ; D32E
        FCB    $41,$3F,$08,$28          ; D332
        FCB    $C1,$40,$08,$10          ; D336
        FCB    $48,$E7,$F8,$38          ; D33A
        FCB    $41,$43,$F8,$28          ; D33E
        FCB    $C1,$44,$F8,$10          ; D342
spr_set_03_pose_2D
        FCB    $06                      ; D346  6 parts
        FCB    $48,$EB,$10,$38          ; D347
        FCB    $41,$47,$10,$28          ; D34B
        FCB    $48,$EC,$00,$38          ; D34F
        FCB    $41,$49,$00,$28          ; D353
        FCB    $C1,$4A,$00,$10          ; D357
        FCB    $41,$5D,$F0,$08          ; D35B
spr_set_03_pose_2E
        FCB    $07                      ; D35F  7 parts
        FCB    $41,$65,$08,$48          ; D360
        FCB    $48,$E8,$08,$38          ; D364
        FCB    $41,$4D,$08,$28          ; D368
        FCB    $C1,$4E,$08,$10          ; D36C
        FCB    $48,$E9,$F8,$38          ; D370
        FCB    $41,$51,$F8,$28          ; D374
        FCB    $C1,$52,$F8,$10          ; D378
spr_set_03_pose_2F
        FCB    $06                      ; D37C  6 parts
        FCB    $0C,$FC,$F8,$38          ; D37D
        FCB    $0B,$E7,$F8,$28          ; D381
        FCB    $8B,$E8,$F8,$10          ; D385
        FCB    $0C,$FD,$08,$38          ; D389
        FCB    $0B,$EB,$08,$28          ; D38D
        FCB    $8B,$EC,$08,$10          ; D391
spr_set_03_pose_30
        FCB    $06                      ; D395  6 parts
        FCB    $C1,$54,$08,$20          ; D396
        FCB    $41,$5C,$08,$08          ; D39A
        FCB    $48,$ED,$F8,$38          ; D39E
        FCB    $41,$57,$F8,$28          ; D3A2
        FCB    $C1,$58,$F8,$10          ; D3A6
        FCB    $C1,$5A,$E8,$30          ; D3AA
spr_set_03_pose_31
        FCB    $05                      ; D3AE  5 parts
        FCB    $48,$EA,$FF,$38          ; D3AF
        FCB    $41,$5F,$FF,$28          ; D3B3
        FCB    $C1,$60,$FF,$10          ; D3B7
        FCB    $C1,$62,$EF,$20          ; D3BB
        FCB    $41,$64,$EF,$08          ; D3BF
spr_set_03_pose_32
        FCB    $06                      ; D3C3  6 parts
        FCB    $48,$EE,$06,$38          ; D3C4
        FCB    $41,$67,$06,$28          ; D3C8
        FCB    $C1,$68,$06,$10          ; D3CC
        FCB    $48,$EF,$F6,$38          ; D3D0
        FCB    $41,$6B,$F6,$28          ; D3D4
        FCB    $C1,$6C,$F6,$10          ; D3D8
spr_set_03_pose_33
        FCB    $05                      ; D3DC  5 parts
        FCB    $48,$F0,$02,$38          ; D3DD
        FCB    $41,$6F,$02,$28          ; D3E1
        FCB    $C1,$70,$02,$10          ; D3E5
        FCB    $C1,$72,$F2,$30          ; D3E9
        FCB    $C1,$74,$F2,$10          ; D3ED
spr_set_03_pose_34
        FCB    $04                      ; D3F1  4 parts
        FCB    $C5,$60,$08,$30          ; D3F2
        FCB    $C1,$BC,$F8,$30          ; D3F6
        FCB    $C1,$BE,$08,$10          ; D3FA
        FCB    $C1,$C0,$F8,$10          ; D3FE
spr_set_03_pose_35
        FCB    $04                      ; D402  4 parts
        FCB    $82,$BE,$F8,$30          ; D403
        FCB    $89,$FC,$F8,$12          ; D407
        FCB    $02,$C2,$08,$28          ; D40B
        FCB    $89,$FE,$08,$12          ; D40F
spr_set_03_pose_36
        FCB    $05                      ; D413  5 parts
        FCB    $82,$00,$F8,$20          ; D414
        FCB    $02,$39,$F8,$08          ; D418
        FCB    $05,$34,$08,$38          ; D41C
        FCB    $02,$03,$08,$28          ; D420
        FCB    $82,$04,$08,$10          ; D424
spr_set_03_pose_37
        FCB    $06                      ; D428  6 parts
        FCB    $05,$35,$00,$38          ; D429
        FCB    $02,$07,$00,$28          ; D42D
        FCB    $82,$08,$00,$10          ; D431
        FCB    $05,$36,$10,$38          ; D435
        FCB    $02,$0B,$10,$28          ; D439
        FCB    $02,$13,$F0,$28          ; D43D
spr_set_03_pose_38
        FCB    $06                      ; D441  6 parts
        FCB    $0A,$A4,$F0,$38          ; D442
        FCB    $0B,$01,$F0,$28          ; D446
        FCB    $8B,$02,$F0,$10          ; D44A
        FCB    $0A,$A5,$00,$38          ; D44E
        FCB    $0B,$05,$00,$28          ; D452
        FCB    $8B,$06,$00,$10          ; D456
spr_set_03_pose_39
        FCB    $06                      ; D45A  6 parts
        FCB    $0A,$A6,$F8,$38          ; D45B
        FCB    $0B,$09,$F8,$28          ; D45F
        FCB    $8B,$0A,$F8,$10          ; D463
        FCB    $0A,$A7,$08,$38          ; D467
        FCB    $0B,$0D,$08,$28          ; D46B
        FCB    $8B,$0E,$08,$10          ; D46F
spr_set_03_pose_3A
        FCB    $05                      ; D473  5 parts
        FCB    $8A,$A8,$F0,$30          ; D474
        FCB    $0B,$1E,$F0,$18          ; D478
        FCB    $8B,$12,$00,$30          ; D47C
        FCB    $8B,$14,$00,$10          ; D480
        FCB    $8B,$16,$10,$30          ; D484
spr_set_03_pose_3B
        FCB    $06                      ; D488  6 parts
        FCB    $0A,$AA,$F4,$38          ; D489
        FCB    $0B,$19,$F4,$28          ; D48D
        FCB    $0B,$1F,$F4,$18          ; D491
        FCB    $0A,$AB,$04,$38          ; D495
        FCB    $0B,$1B,$04,$28          ; D499
        FCB    $8B,$1C,$04,$10          ; D49D
spr_set_03_pose_3C
        FCB    $06                      ; D4A1  6 parts
        FCB    $0A,$AC,$EC,$38          ; D4A2
        FCB    $0B,$21,$EC,$28          ; D4A6
        FCB    $8B,$22,$EC,$10          ; D4AA
        FCB    $0A,$AD,$FC,$38          ; D4AE
        FCB    $0B,$25,$FC,$28          ; D4B2
        FCB    $8B,$26,$FC,$10          ; D4B6

* Pose table entries 3D 3E 3F 40 of set 03 point here. By the bytes this is a shape of 4 parts (dx, dy),
* not a pose record; drawn as a pose it would give 24 parts of garbage. Never drawn in 16 recordings of play.
spr_shape_D4BA
        FCB    $F8,$10,$F8,$F8,$08,$10,$08,$F8 ; D4BA
spr_set_03_pose_41
        FCB    $08                      ; D4C2  8 parts; also pose 42 43
        FCB    $02,$7E,$E8,$18          ; D4C3
        FCB    $82,$78,$F8,$20          ; D4C7
        FCB    $02,$7F,$F8,$08          ; D4CB
        FCB    $05,$6F,$08,$38          ; D4CF
        FCB    $05,$6E,$08,$28          ; D4D3
        FCB    $82,$7C,$08,$10          ; D4D7
        FCB    $1F,$F8,$F8,$18          ; D4DB
        FCB    $1F,$F9,$08,$18          ; D4DF
spr_set_03_pose_44
        FCB    $08                      ; D4E3  8 parts
        FCB    $82,$80,$F8,$20          ; D4E4
        FCB    $02,$9F,$F8,$08          ; D4E8
        FCB    $05,$74,$08,$38          ; D4EC
        FCB    $02,$83,$08,$28          ; D4F0
        FCB    $82,$84,$08,$10          ; D4F4
        FCB    $1F,$FB,$0A,$18          ; D4F8
        FCB    $1F,$FA,$08,$28          ; D4FC
        FCB    $1F,$FC,$FA,$18          ; D500
spr_set_03_pose_45
        FCB    $09                      ; D504  9 parts
        FCB    $05,$70,$F8,$38          ; D505
        FCB    $02,$87,$F8,$28          ; D509
        FCB    $82,$88,$F8,$10          ; D50D
        FCB    $05,$71,$08,$38          ; D511
        FCB    $02,$8B,$08,$28          ; D515
        FCB    $82,$8C,$08,$10          ; D519
        FCB    $02,$9E,$18,$28          ; D51D
        FCB    $02,$BD,$28,$28          ; D521
        FCB    $0F,$FD,$18,$28          ; D525
spr_set_03_pose_46
        FCB    $08                      ; D529  8 parts
        FCB    $05,$75,$F8,$38          ; D52A
        FCB    $02,$8F,$F8,$28          ; D52E
        FCB    $05,$76,$08,$38          ; D532
        FCB    $02,$91,$08,$28          ; D536
        FCB    $02,$98,$E8,$28          ; D53A
        FCB    $82,$88,$F8,$10          ; D53E
        FCB    $82,$8C,$08,$10          ; D542
        FCB    $0F,$FE,$F8,$28          ; D546
spr_set_03_pose_47
        FCB    $04                      ; D54A  4 parts
        FCB    $82,$A0,$F8,$10          ; D54B
        FCB    $05,$7A,$08,$28          ; D54F
        FCB    $05,$79,$08,$18          ; D553
        FCB    $02,$A5,$08,$08          ; D557
spr_set_03_pose_48
        FCB    $05                      ; D55B  5 parts
        FCB    $82,$92,$F8,$20          ; D55C
        FCB    $02,$99,$F8,$08          ; D560
        FCB    $05,$77,$08,$38          ; D564
        FCB    $05,$78,$08,$28          ; D568
        FCB    $82,$96,$08,$10          ; D56C
spr_set_03_pose_49
        FCB    $03                      ; D570  3 parts
        FCB    $05,$7D,$00,$38          ; D571
        FCB    $02,$9B,$00,$28          ; D575
        FCB    $82,$9C,$00,$10          ; D579
spr_set_03_pose_4A
        FCB    $07                      ; D57D  7 parts
        FCB    $05,$82,$F8,$38          ; D57E
        FCB    $02,$B5,$F8,$28          ; D582
        FCB    $02,$B6,$08,$48          ; D586
        FCB    $05,$83,$08,$38          ; D58A
        FCB    $02,$77,$08,$28          ; D58E
        FCB    $80,$1C,$F8,$10          ; D592
        FCB    $80,$20,$08,$10          ; D596
spr_set_03_pose_4B
        FCB    $26                      ; D59A  6 parts, shared shape
        FDB    spr_shape_D5A9           ; D59B
        FCB    $05,$88,$02,$B9,$05,$89,$02,$BB,$80,$24,$80,$28 ; D59D

* Shape of 6 parts (dx, dy), used by 4 poses.
spr_shape_D5A9
        FCB    $F8,$38,$F8,$28,$08,$38,$08,$28,$F8,$10,$08,$10 ; D5A9
spr_set_03_pose_4C
        FCB    $07                      ; D5B5  7 parts
        FCB    $05,$82,$F8,$38          ; D5B6
        FCB    $02,$B5,$F8,$28          ; D5BA
        FCB    $02,$B6,$08,$48          ; D5BE
        FCB    $05,$83,$08,$38          ; D5C2
        FCB    $02,$77,$08,$28          ; D5C6
        FCB    $80,$2E,$F8,$10          ; D5CA
        FCB    $80,$30,$08,$10          ; D5CE
spr_set_03_pose_4D
        FCB    $26                      ; D5D2  6 parts, shared shape
        FDB    spr_shape_D5A9           ; D5D3
        FCB    $05,$88,$02,$B9,$05,$89,$02,$BB,$80,$2A,$80,$2C ; D5D5
spr_set_03_pose_4E
        FCB    $07                      ; D5E1  7 parts
        FCB    $02,$AC,$F8,$48          ; D5E2
        FCB    $05,$7B,$F8,$38          ; D5E6
        FCB    $02,$BC,$F8,$28          ; D5EA
        FCB    $05,$7C,$08,$38          ; D5EE
        FCB    $02,$AF,$08,$28          ; D5F2
        FCB    $80,$04,$F8,$10          ; D5F6
        FCB    $80,$08,$08,$10          ; D5FA
spr_set_03_pose_4F
        FCB    $26                      ; D5FE  6 parts, shared shape
        FDB    spr_shape_D5A9           ; D5FF
        FCB    $05,$80,$02,$B1,$05,$81,$02,$B3,$80,$12,$80,$14 ; D601
spr_set_03_pose_50
        FCB    $07                      ; D60D  7 parts
        FCB    $02,$AC,$F8,$48          ; D60E
        FCB    $05,$7B,$F8,$38          ; D612
        FCB    $02,$BC,$F8,$28          ; D616
        FCB    $05,$7C,$08,$38          ; D61A
        FCB    $02,$AF,$08,$28          ; D61E
        FCB    $80,$0C,$F8,$10          ; D622
        FCB    $80,$10,$08,$10          ; D626
spr_set_03_pose_51
        FCB    $26                      ; D62A  6 parts, shared shape
        FDB    spr_shape_D5A9           ; D62B
        FCB    $05,$80,$02,$B1,$05,$81,$02,$B3,$80,$16,$80,$18 ; D62D
spr_set_03_pose_52
        FCB    $05                      ; D639  5 parts
        FCB    $82,$A6,$00,$20          ; D63A
        FCB    $02,$AB,$00,$08          ; D63E
        FCB    $05,$7F,$10,$38          ; D642
        FCB    $05,$7E,$10,$28          ; D646
        FCB    $02,$AA,$10,$18          ; D64A
spr_set_03_pose_53
        FCB    $09                      ; D64E  9 parts
        FCB    $C0,$52,$2E,$20          ; D64F
        FCB    $C0,$54,$1E,$30          ; D653
        FCB    $C0,$56,$1E,$10          ; D657
        FCB    $40,$5E,$2E,$08          ; D65B
        FCB    $13,$43,$19,$28          ; D65F
        FCB    $13,$42,$F9,$28          ; D663
        FCB    $93,$40,$09,$30          ; D667
        FCB    $93,$44,$F9,$10          ; D66B
        FCB    $93,$46,$09,$10          ; D66F
spr_set_03_pose_54
        FCB    $09                      ; D673  9 parts
        FCB    $05,$59,$18,$28          ; D674
        FCB    $01,$8F,$18,$18          ; D678
        FCB    $81,$90,$28,$20          ; D67C
        FCB    $01,$92,$28,$08          ; D680
        FCB    $91,$7A,$F8,$20          ; D684
        FCB    $11,$87,$F8,$08          ; D688
        FCB    $91,$7C,$08,$30          ; D68C
        FCB    $91,$7E,$08,$10          ; D690
        FCB    $01,$A3,$08,$28          ; D694
spr_set_03_pose_55
        FCB    $08                      ; D698  8 parts
        FCB    $05,$5A,$18,$28          ; D699
        FCB    $01,$95,$18,$18          ; D69D
        FCB    $81,$96,$28,$20          ; D6A1
        FCB    $01,$AD,$28,$08          ; D6A5
        FCB    $91,$80,$F8,$21          ; D6A9
        FCB    $11,$86,$F8,$09          ; D6AD
        FCB    $91,$82,$08,$31          ; D6B1
        FCB    $91,$84,$08,$11          ; D6B5
spr_set_03_pose_56
        FCB    $07                      ; D6B9  7 parts
        FCB    $05,$5B,$18,$28          ; D6BA
        FCB    $81,$98,$28,$20          ; D6BE
        FCB    $01,$9A,$28,$08          ; D6C2
        FCB    $91,$88,$09,$30          ; D6C6
        FCB    $91,$8A,$09,$10          ; D6CA
        FCB    $91,$8C,$19,$30          ; D6CE
        FCB    $11,$93,$19,$18          ; D6D2
spr_set_03_pose_57
        FCB    $08                      ; D6D6  8 parts
        FCB    $91,$9C,$F8,$30          ; D6D7
        FCB    $91,$9E,$F8,$10          ; D6DB
        FCB    $91,$A0,$08,$20          ; D6DF
        FCB    $11,$A2,$08,$08          ; D6E3
        FCB    $81,$AE,$FB,$30          ; D6E7
        FCB    $81,$B0,$FB,$10          ; D6EB
        FCB    $81,$B2,$0B,$20          ; D6EF
        FCB    $01,$C2,$0B,$08          ; D6F3
spr_set_03_pose_58
        FCB    $08                      ; D6F7  8 parts
        FCB    $81,$B4,$E4,$2F          ; D6F8
        FCB    $81,$B6,$F4,$2F          ; D6FC
        FCB    $81,$B8,$04,$2F          ; D700
        FCB    $91,$A4,$E3,$20          ; D704
        FCB    $91,$A6,$F3,$20          ; D708
        FCB    $91,$A8,$03,$20          ; D70C
        FCB    $91,$AA,$13,$20          ; D710
        FCB    $11,$AC,$F3,$08          ; D714
spr_set_03_pose_59
        FCB    $07                      ; D718  7 parts
        FCB    $D1,$C4,$08,$30          ; D719
        FCB    $D1,$C6,$08,$10          ; D71D
        FCB    $D1,$C8,$F8,$20          ; D721
        FCB    $41,$E3,$08,$28          ; D725
        FCB    $45,$68,$F8,$38          ; D729
        FCB    $41,$CB,$F8,$28          ; D72D
        FCB    $C1,$CC,$F8,$10          ; D731
spr_set_03_pose_5A
        FCB    $28                      ; D735  8 parts, shared shape
        FDB    spr_shape_D748           ; D736
        FCB    $41,$E2,$45,$6B,$41,$DF,$C1,$E0,$D1,$D6,$D1,$DA,$D1,$D8,$D1,$DC ; D738

* Shape of 8 parts (dx, dy), used by 4 poses.
spr_shape_D748
        FCB    $08,$28,$F8,$38,$F8,$28,$F8,$10,$08,$30,$F8,$30,$08,$10,$F8,$10 ; D748
spr_set_03_pose_5B
        FCB    $28                      ; D758  8 parts, shared shape
        FDB    spr_shape_D748           ; D759
        FCB    $41,$E2,$45,$6B,$41,$DF,$C1,$E0,$D1,$E4,$D1,$E8,$D1,$E6,$D1,$EA ; D75B
spr_set_03_pose_5C
        FCB    $08                      ; D76B  8 parts
        FCB    $41,$E2,$08,$28          ; D76C
        FCB    $45,$6B,$F8,$38          ; D770
        FCB    $41,$DF,$F8,$28          ; D774
        FCB    $C1,$E0,$F8,$10          ; D778
        FCB    $D1,$E4,$08,$30          ; D77C
        FCB    $D1,$E8,$F8,$30          ; D780
        FCB    $D1,$EC,$12,$20          ; D784
        FCB    $D1,$EE,$02,$10          ; D788
spr_set_03_pose_5D
        FCB    $28                      ; D78C  8 parts, shared shape
        FDB    spr_shape_D748           ; D78D
        FCB    $41,$E2,$45,$6B,$41,$DF,$C1,$E0,$D1,$CE,$D1,$D0,$D1,$D8,$D1,$DC ; D78F
spr_set_03_pose_5E
        FCB    $28                      ; D79F  8 parts, shared shape
        FDB    spr_shape_D748           ; D7A0
        FCB    $41,$E2,$45,$6B,$41,$DF,$C1,$E0,$D1,$D2,$D1,$D4,$D1,$D8,$D1,$DC ; D7A2
spr_set_03_pose_5F
        FCB    $09                      ; D7B2  9 parts
        FCB    $41,$E2,$08,$28          ; D7B3
        FCB    $45,$6B,$F8,$38          ; D7B7
        FCB    $41,$DF,$F8,$28          ; D7BB
        FCB    $C1,$E0,$F8,$10          ; D7BF
        FCB    $51,$C3,$18,$18          ; D7C3
        FCB    $D1,$F0,$08,$30          ; D7C7
        FCB    $D1,$F4,$F8,$30          ; D7CB
        FCB    $D1,$F2,$08,$10          ; D7CF
        FCB    $D1,$F6,$F8,$10          ; D7D3
spr_set_03_pose_60
        FCB    $0A                      ; D7D7  10 parts
        FCB    $41,$E2,$08,$28          ; D7D8
        FCB    $45,$6B,$F8,$38          ; D7DC
        FCB    $41,$DF,$F8,$28          ; D7E0
        FCB    $C1,$E0,$F8,$10          ; D7E4
        FCB    $D2,$5C,$08,$40          ; D7E8
        FCB    $D2,$5E,$F8,$40          ; D7EC
        FCB    $52,$61,$08,$28          ; D7F0
        FCB    $52,$60,$F8,$28          ; D7F4
        FCB    $D1,$D8,$08,$10          ; D7F8
        FCB    $D1,$DC,$F8,$10          ; D7FC
spr_set_03_pose_61
        FCB    $08                      ; D800  8 parts
        FCB    $42,$6E,$FA,$38          ; D801
        FCB    $45,$8D,$FA,$28          ; D805
        FCB    $C2,$70,$FA,$10          ; D809
        FCB    $42,$76,$0A,$18          ; D80D
        FCB    $45,$8C,$0A,$28          ; D811
        FCB    $D2,$62,$0A,$30          ; D815
        FCB    $D2,$66,$FA,$30          ; D819
        FCB    $D2,$64,$03,$10          ; D81D
spr_set_03_pose_62
        FCB    $08                      ; D821  8 parts
        FCB    $42,$72,$FA,$38          ; D822
        FCB    $45,$4B,$FA,$28          ; D826
        FCB    $C2,$74,$FA,$10          ; D82A
        FCB    $45,$4A,$0A,$28          ; D82E
        FCB    $D2,$68,$0A,$20          ; D832
        FCB    $D2,$6A,$FA,$20          ; D836
        FCB    $52,$6D,$0A,$08          ; D83A
        FCB    $52,$6C,$FA,$08          ; D83E
spr_set_03_pose_63
        FCB    $0B                      ; D842  11 parts
        FCB    $93,$2A,$F8,$30          ; D843
        FCB    $93,$2C,$F8,$10          ; D847
        FCB    $93,$2E,$08,$30          ; D84B
        FCB    $93,$30,$08,$10          ; D84F
        FCB    $83,$22,$08,$20          ; D853
        FCB    $83,$24,$18,$20          ; D857
        FCB    $03,$29,$18,$08          ; D85B
        FCB    $83,$26,$28,$20          ; D85F
        FCB    $03,$28,$28,$08          ; D863
        FCB    $00,$E3,$10,$28          ; D867
        FCB    $00,$E4,$20,$28          ; D86B
spr_set_03_pose_64
        FCB    $08                      ; D86F  8 parts
        FCB    $93,$32,$F8,$30          ; D870
        FCB    $93,$34,$F8,$10          ; D874
        FCB    $93,$36,$08,$30          ; D878
        FCB    $93,$38,$08,$10          ; D87C
        FCB    $00,$E5,$10,$38          ; D880
        FCB    $00,$E6,$10,$28          ; D884
        FCB    $83,$3C,$20,$30          ; D888
        FCB    $83,$3E,$20,$10          ; D88C
spr_set_03_pose_65
        FCB    $09                      ; D890  9 parts; also pose 66 67
        FCB    $D0,$52,$2E,$20          ; D891
        FCB    $D0,$54,$1E,$30          ; D895
        FCB    $D0,$56,$1E,$10          ; D899
        FCB    $50,$5E,$2E,$08          ; D89D
        FCB    $83,$E4,$F9,$30          ; D8A1
        FCB    $83,$E6,$09,$30          ; D8A5
        FCB    $03,$43,$19,$28          ; D8A9
        FCB    $83,$44,$F9,$10          ; D8AD
        FCB    $83,$46,$09,$10          ; D8B1
spr_set_03_pose_68
        FCB    $09                      ; D8B5  9 parts
        FCB    $91,$8E,$18,$20          ; D8B6
        FCB    $91,$90,$28,$20          ; D8BA
        FCB    $11,$92,$28,$08          ; D8BE
        FCB    $81,$7A,$F8,$20          ; D8C2
        FCB    $01,$87,$F8,$08          ; D8C6
        FCB    $05,$50,$08,$38          ; D8CA
        FCB    $01,$7D,$08,$28          ; D8CE
        FCB    $81,$7E,$08,$10          ; D8D2
        FCB    $11,$A3,$08,$28          ; D8D6
spr_set_03_pose_69
        FCB    $08                      ; D8DA  8 parts
        FCB    $91,$94,$18,$20          ; D8DB
        FCB    $91,$96,$28,$20          ; D8DF
        FCB    $11,$AD,$28,$08          ; D8E3
        FCB    $81,$80,$F8,$21          ; D8E7
        FCB    $01,$86,$F8,$09          ; D8EB
        FCB    $05,$55,$08,$39          ; D8EF
        FCB    $05,$56,$08,$29          ; D8F3
        FCB    $81,$84,$08,$11          ; D8F7
spr_set_03_pose_6A
        FCB    $09                      ; D8FB  9 parts
        FCB    $11,$9B,$18,$28          ; D8FC
        FCB    $91,$98,$28,$20          ; D900
        FCB    $11,$9A,$28,$08          ; D904
        FCB    $05,$57,$09,$38          ; D908
        FCB    $01,$89,$09,$28          ; D90C
        FCB    $81,$8A,$09,$10          ; D910
        FCB    $05,$58,$19,$38          ; D914
        FCB    $01,$8D,$19,$28          ; D918
        FCB    $01,$93,$19,$18          ; D91C
spr_set_03_pose_6B
        FCB    $08                      ; D920  8 parts
        FCB    $85,$5C,$F8,$30          ; D921
        FCB    $81,$9E,$F8,$10          ; D925
        FCB    $81,$A0,$08,$20          ; D929
        FCB    $01,$A2,$08,$08          ; D92D
        FCB    $91,$AE,$00,$30          ; D931
        FCB    $91,$B0,$00,$10          ; D935
        FCB    $91,$B2,$10,$20          ; D939
        FCB    $11,$C2,$10,$08          ; D93D
spr_set_03_pose_6C
        FCB    $08                      ; D941  8 parts
        FCB    $91,$B4,$E4,$2F          ; D942
        FCB    $91,$B6,$F4,$2F          ; D946
        FCB    $91,$B8,$04,$2F          ; D94A
        FCB    $85,$5E,$E3,$28          ; D94E
        FCB    $81,$A6,$F3,$20          ; D952
        FCB    $81,$A8,$03,$20          ; D956
        FCB    $81,$AA,$13,$20          ; D95A
        FCB    $01,$AC,$F3,$08          ; D95E
spr_set_03_pose_6D
        FCB    $08                      ; D962  8 parts
        FCB    $45,$62,$08,$38          ; D963
        FCB    $41,$C5,$08,$28          ; D967
        FCB    $C1,$C6,$08,$10          ; D96B
        FCB    $45,$63,$F8,$38          ; D96F
        FCB    $C1,$C8,$F8,$20          ; D973
        FCB    $51,$E3,$08,$28          ; D977
        FCB    $D1,$CA,$F8,$30          ; D97B
        FCB    $D1,$CC,$F8,$10          ; D97F
spr_set_03_pose_6E
        FCB    $27                      ; D983  7 parts, shared shape
        FDB    spr_shape_D994           ; D984
        FCB    $51,$E2,$D1,$DE,$D1,$E0,$C5,$66,$C1,$D8,$C1,$DA,$C1,$DC ; D986

* Shape of 7 parts (dx, dy), used by 2 poses.
spr_shape_D994
        FCB    $08,$28,$F8,$30,$F8,$10,$08,$30,$08,$10,$F8,$30,$F8,$10 ; D994
spr_set_03_pose_6F
        FCB    $27                      ; D9A2  7 parts, shared shape
        FDB    spr_shape_D994           ; D9A3
        FCB    $51,$E2,$D1,$DE,$D1,$E0,$C5,$6C,$C1,$E6,$C1,$E8,$C1,$EA ; D9A5
spr_set_03_pose_70
        FCB    $07                      ; D9B3  7 parts
        FCB    $51,$E2,$08,$28          ; D9B4
        FCB    $D1,$DE,$F8,$30          ; D9B8
        FCB    $D1,$E0,$F8,$10          ; D9BC
        FCB    $C1,$EC,$12,$20          ; D9C0
        FCB    $C5,$6C,$0A,$30          ; D9C4
        FCB    $C1,$EE,$02,$10          ; D9C8
        FCB    $C1,$E8,$FA,$30          ; D9CC
spr_set_03_pose_71
        FCB    $07                      ; D9D0  7 parts
        FCB    $51,$E2,$08,$28          ; D9D1
        FCB    $D1,$DE,$F8,$30          ; D9D5
        FCB    $D1,$E0,$F8,$10          ; D9D9
        FCB    $C5,$64,$08,$30          ; D9DD
        FCB    $C1,$D0,$F8,$30          ; D9E1
        FCB    $C1,$D8,$08,$10          ; D9E5
        FCB    $C1,$DC,$F8,$10          ; D9E9
spr_set_03_pose_72
        FCB    $09                      ; D9ED  9 parts
        FCB    $51,$E2,$08,$28          ; D9EE
        FCB    $D1,$DE,$F8,$30          ; D9F2
        FCB    $D1,$E0,$F8,$10          ; D9F6
        FCB    $45,$69,$08,$38          ; D9FA
        FCB    $41,$D3,$08,$28          ; D9FE
        FCB    $C1,$D8,$08,$10          ; DA02
        FCB    $45,$6A,$F8,$38          ; DA06
        FCB    $41,$D5,$F8,$28          ; DA0A
        FCB    $C1,$DC,$F8,$10          ; DA0E
spr_set_03_pose_73
        FCB    $08                      ; DA12  8 parts
        FCB    $51,$E2,$08,$28          ; DA13
        FCB    $D1,$DE,$F8,$30          ; DA17
        FCB    $D1,$E0,$F8,$10          ; DA1B
        FCB    $41,$C3,$18,$18          ; DA1F
        FCB    $C5,$72,$08,$30          ; DA23
        FCB    $C1,$F4,$F8,$30          ; DA27
        FCB    $C1,$F2,$08,$10          ; DA2B
        FCB    $C1,$F6,$F8,$10          ; DA2F
spr_set_03_pose_74
        FCB    $0B                      ; DA33  11 parts
        FCB    $51,$E2,$08,$28          ; DA34
        FCB    $D1,$DE,$F8,$30          ; DA38
        FCB    $D1,$E0,$F8,$10          ; DA3C
        FCB    $42,$5C,$08,$48          ; DA40
        FCB    $42,$5E,$F8,$48          ; DA44
        FCB    $45,$84,$08,$38          ; DA48
        FCB    $45,$85,$F8,$38          ; DA4C
        FCB    $42,$61,$08,$28          ; DA50
        FCB    $42,$60,$F8,$28          ; DA54
        FCB    $C1,$D8,$08,$10          ; DA58
        FCB    $C1,$DC,$F8,$10          ; DA5C
spr_set_03_pose_75
        FCB    $08                      ; DA60  8 parts
        FCB    $D2,$6E,$FA,$30          ; DA61
        FCB    $D2,$70,$FA,$10          ; DA65
        FCB    $52,$76,$0A,$18          ; DA69
        FCB    $42,$62,$0A,$38          ; DA6D
        FCB    $45,$8A,$0A,$28          ; DA71
        FCB    $C2,$64,$03,$10          ; DA75
        FCB    $42,$66,$FA,$38          ; DA79
        FCB    $45,$8B,$FA,$28          ; DA7D
spr_set_03_pose_76
        FCB    $08                      ; DA81  8 parts
        FCB    $D2,$72,$FA,$30          ; DA82
        FCB    $D2,$74,$FA,$10          ; DA86
        FCB    $45,$86,$0A,$28          ; DA8A
        FCB    $42,$69,$0A,$18          ; DA8E
        FCB    $42,$6D,$0A,$08          ; DA92
        FCB    $45,$87,$FA,$28          ; DA96
        FCB    $42,$6B,$FA,$18          ; DA9A
        FCB    $42,$6C,$FA,$08          ; DA9E
spr_set_03_pose_77
        FCB    $07                      ; DAA2  7 parts
        FCB    $C5,$0E,$18,$30          ; DAA3
        FCB    $C0,$56,$18,$10          ; DAA7
        FCB    $C0,$52,$28,$20          ; DAAB
        FCB    $40,$5E,$28,$08          ; DAAF
        FCB    $9B,$28,$08,$30          ; DAB3
        FCB    $9B,$2A,$08,$10          ; DAB7
        FCB    $9B,$2C,$18,$30          ; DABB
spr_set_03_pose_78
        FCB    $09                      ; DABF  9 parts
        FCB    $C5,$0E,$18,$30          ; DAC0
        FCB    $C0,$56,$18,$10          ; DAC4
        FCB    $C0,$52,$28,$20          ; DAC8
        FCB    $40,$5E,$28,$08          ; DACC
        FCB    $9B,$2E,$F8,$20          ; DAD0
        FCB    $1B,$36,$F8,$08          ; DAD4
        FCB    $9B,$30,$08,$30          ; DAD8
        FCB    $9B,$32,$08,$10          ; DADC
        FCB    $9B,$34,$18,$30          ; DAE0
spr_set_03_pose_79
        FCB    $09                      ; DAE4  9 parts
        FCB    $D0,$54,$18,$30          ; DAE5
        FCB    $D0,$56,$18,$10          ; DAE9
        FCB    $D0,$52,$28,$20          ; DAED
        FCB    $50,$5E,$28,$08          ; DAF1
        FCB    $0B,$37,$08,$38          ; DAF5
        FCB    $0B,$29,$08,$28          ; DAF9
        FCB    $8B,$2A,$08,$10          ; DAFD
        FCB    $0B,$38,$18,$38          ; DB01
        FCB    $0B,$2D,$18,$28          ; DB05
spr_set_03_pose_7A
        FCB    $0B                      ; DB09  11 parts
        FCB    $D0,$54,$18,$30          ; DB0A
        FCB    $D0,$56,$18,$10          ; DB0E
        FCB    $D0,$52,$28,$20          ; DB12
        FCB    $50,$5E,$28,$08          ; DB16
        FCB    $8B,$2E,$F8,$20          ; DB1A
        FCB    $0B,$36,$F8,$08          ; DB1E
        FCB    $0B,$39,$08,$38          ; DB22
        FCB    $0B,$31,$08,$28          ; DB26
        FCB    $8B,$32,$08,$10          ; DB2A
        FCB    $0B,$3A,$18,$38          ; DB2E
        FCB    $0B,$35,$18,$28          ; DB32

* Pose table of set 04, 05: 83 poses, 00-52.
spr_set_04
        FDB    spr_set_04_pose_00       ; DB36  pose 00
        FDB    spr_set_04_pose_01       ; DB38
        FDB    spr_set_04_pose_02       ; DB3A
        FDB    spr_set_04_pose_03       ; DB3C
        FDB    spr_set_04_pose_04       ; DB3E
        FDB    spr_set_04_pose_05       ; DB40
        FDB    spr_set_04_pose_06       ; DB42
        FDB    spr_set_04_pose_07       ; DB44
        FDB    spr_set_04_pose_08       ; DB46  pose 08
        FDB    spr_set_04_pose_09       ; DB48
        FDB    spr_set_04_pose_0A       ; DB4A
        FDB    spr_set_04_pose_0B       ; DB4C
        FDB    spr_set_04_pose_0C       ; DB4E
        FDB    spr_set_04_pose_0D       ; DB50
        FDB    spr_set_04_pose_0E       ; DB52
        FDB    spr_set_04_pose_0F       ; DB54
        FDB    spr_set_04_pose_10       ; DB56  pose 10
        FDB    spr_set_04_pose_11       ; DB58
        FDB    spr_set_04_pose_12       ; DB5A
        FDB    spr_set_04_pose_13       ; DB5C
        FDB    spr_set_04_pose_14       ; DB5E
        FDB    spr_set_04_pose_15       ; DB60
        FDB    spr_set_04_pose_16       ; DB62
        FDB    spr_set_04_pose_17       ; DB64
        FDB    spr_set_04_pose_18       ; DB66  pose 18
        FDB    spr_set_04_pose_19       ; DB68
        FDB    spr_set_04_pose_19       ; DB6A
        FDB    spr_set_04_pose_19       ; DB6C
        FDB    spr_set_04_pose_19       ; DB6E
        FDB    spr_set_04_pose_19       ; DB70
        FDB    spr_set_04_pose_19       ; DB72
        FDB    spr_set_04_pose_19       ; DB74
        FDB    spr_set_04_pose_19       ; DB76  pose 20
        FDB    spr_set_04_pose_21       ; DB78
        FDB    spr_set_04_pose_22       ; DB7A
        FDB    spr_set_04_pose_22       ; DB7C
        FDB    spr_set_04_pose_22       ; DB7E
        FDB    spr_set_04_pose_22       ; DB80
        FDB    spr_set_04_pose_22       ; DB82
        FDB    spr_set_04_pose_22       ; DB84
        FDB    spr_set_04_pose_22       ; DB86  pose 28
        FDB    spr_set_04_pose_22       ; DB88
        FDB    spr_set_04_pose_22       ; DB8A
        FDB    spr_set_04_pose_22       ; DB8C
        FDB    spr_set_04_pose_22       ; DB8E
        FDB    spr_set_04_pose_2D       ; DB90
        FDB    spr_set_04_pose_2E       ; DB92
        FDB    spr_set_04_pose_2F       ; DB94
        FDB    spr_set_04_pose_2F       ; DB96  pose 30
        FDB    spr_set_04_pose_2F       ; DB98
        FDB    spr_set_04_pose_2F       ; DB9A
        FDB    spr_set_04_pose_2F       ; DB9C
        FDB    spr_set_04_pose_2F       ; DB9E
        FDB    spr_set_04_pose_35       ; DBA0
        FDB    spr_set_04_pose_36       ; DBA2
        FDB    spr_set_04_pose_37       ; DBA4
        FDB    spr_set_04_pose_38       ; DBA6  pose 38
        FDB    spr_set_04_pose_38       ; DBA8
        FDB    spr_set_04_pose_38       ; DBAA
        FDB    spr_set_04_pose_38       ; DBAC
        FDB    spr_set_04_pose_38       ; DBAE
        FDB    spr_set_04_pose_38       ; DBB0
        FDB    spr_set_04_pose_38       ; DBB2
        FDB    spr_set_04_pose_38       ; DBB4
        FDB    spr_set_04_pose_38       ; DBB6  pose 40
        FDB    spr_set_04_pose_38       ; DBB8
        FDB    spr_set_04_pose_38       ; DBBA
        FDB    spr_set_04_pose_38       ; DBBC
        FDB    spr_set_04_pose_44       ; DBBE
        FDB    spr_set_04_pose_45       ; DBC0
        FDB    spr_set_04_pose_46       ; DBC2
        FDB    spr_set_04_pose_47       ; DBC4
        FDB    spr_set_04_pose_48       ; DBC6  pose 48
        FDB    spr_set_04_pose_49       ; DBC8
        FDB    spr_set_04_pose_4A       ; DBCA
        FDB    spr_set_04_pose_4B       ; DBCC
        FDB    spr_set_04_pose_4C       ; DBCE
        FDB    spr_set_04_pose_4D       ; DBD0
        FDB    spr_set_04_pose_4E       ; DBD2
        FDB    spr_set_04_pose_4F       ; DBD4
        FDB    spr_set_04_pose_50       ; DBD6  pose 50
        FDB    spr_set_04_pose_51       ; DBD8
        FDB    spr_set_04_pose_52       ; DBDA
spr_set_04_pose_00
        FCB    $26                      ; DBDC  6 parts, shared shape
        FDB    spr_shape_DBEB           ; DBDD
        FCB    $89,$5E,$89,$60,$09,$67,$89,$62,$89,$64,$09,$66 ; DBDF

* Shape of 6 parts (dx, dy), used by 11 poses.
spr_shape_DBEB
        FCB    $F8,$40,$F8,$20,$F8,$08,$08,$40,$08,$20,$08,$08 ; DBEB
spr_set_04_pose_01
        FCB    $26                      ; DBF7  6 parts, shared shape
        FDB    spr_shape_DBEB           ; DBF8
        FCB    $89,$68,$89,$6A,$09,$71,$89,$6C,$89,$6E,$09,$70 ; DBFA
spr_set_04_pose_02
        FCB    $26                      ; DC06  6 parts, shared shape
        FDB    spr_shape_DBEB           ; DC07
        FCB    $89,$68,$89,$72,$09,$77,$89,$6C,$89,$74,$09,$76 ; DC09
spr_set_04_pose_03
        FCB    $26                      ; DC15  6 parts, shared shape
        FDB    spr_shape_DBEB           ; DC16
        FCB    $89,$5E,$89,$78,$09,$7D,$89,$62,$89,$7A,$09,$7C ; DC18
spr_set_04_pose_04
        FCB    $26                      ; DC24  6 parts, shared shape
        FDB    spr_shape_DBEB           ; DC25
        FCB    $89,$3E,$89,$40,$09,$47,$89,$42,$89,$44,$09,$46 ; DC27
spr_set_04_pose_05
        FCB    $26                      ; DC33  6 parts, shared shape
        FDB    spr_shape_DBEB           ; DC34
        FCB    $89,$3E,$89,$52,$09,$57,$89,$42,$89,$54,$09,$56 ; DC36
spr_set_04_pose_06
        FCB    $26                      ; DC42  6 parts, shared shape
        FDB    spr_shape_DBEB           ; DC43
        FCB    $89,$48,$89,$4A,$09,$51,$89,$4C,$89,$4E,$09,$50 ; DC45
spr_set_04_pose_07
        FCB    $26                      ; DC51  6 parts, shared shape
        FDB    spr_shape_DBEB           ; DC52
        FCB    $89,$48,$89,$58,$09,$5D,$89,$4C,$89,$5A,$09,$5C ; DC54
spr_set_04_pose_08
        FCB    $05                      ; DC60  5 parts
        FCB    $89,$00,$F8,$40          ; DC61
        FCB    $89,$02,$F8,$20          ; DC65
        FCB    $09,$0F,$F8,$08          ; DC69
        FCB    $89,$04,$08,$30          ; DC6D
        FCB    $89,$06,$08,$10          ; DC71
spr_set_04_pose_09
        FCB    $06                      ; DC75  6 parts
        FCB    $89,$08,$F8,$40          ; DC76
        FCB    $89,$0A,$F8,$20          ; DC7A
        FCB    $09,$0F,$F8,$08          ; DC7E
        FCB    $89,$0C,$08,$40          ; DC82
        FCB    $09,$0E,$08,$28          ; DC86
        FCB    $89,$06,$08,$10          ; DC8A
spr_set_04_pose_0A
        FCB    $C5,$89,$18              ; DC8E  5 parts, common attribute, tiles count up
        FCB    $E0,$30,$F0,$30,$00,$30,$00,$10,$10,$20 ; DC91
spr_set_04_pose_0B
        FCB    $06                      ; DC9B  6 parts
        FCB    $89,$22,$D0,$08          ; DC9C
        FCB    $89,$24,$E0,$18          ; DCA0
        FCB    $09,$29,$E0,$00          ; DCA4
        FCB    $89,$26,$F0,$18          ; DCA8
        FCB    $09,$28,$F0,$00          ; DCAC
        FCB    $89,$2A,$00,$18          ; DCB0
spr_set_04_pose_0C
        FCB    $C4,$88,$D6              ; DCB4  4 parts, common attribute, tiles count up
        FCB    $00,$30,$00,$10,$10,$40,$10,$20 ; DCB7
spr_set_04_pose_0D
        FCB    $05                      ; DCBF  5 parts
        FCB    $88,$DE,$08,$10          ; DCC0
        FCB    $88,$E0,$18,$10          ; DCC4
        FCB    $88,$E2,$28,$20          ; DCC8
        FCB    $08,$D5,$28,$08          ; DCCC
        FCB    $88,$E4,$38,$10          ; DCD0
spr_set_04_pose_0E
        FCB    $06                      ; DCD4  6 parts
        FCB    $C9,$2C,$28,$18          ; DCD5
        FCB    $49,$31,$28,$00          ; DCD9
        FCB    $C9,$2E,$18,$18          ; DCDD
        FCB    $49,$30,$18,$00          ; DCE1
        FCB    $C9,$32,$08,$08          ; DCE5
        FCB    $C9,$34,$F8,$08          ; DCE9
spr_set_04_pose_0F
        FCB    $C4,$89,$10              ; DCED  4 parts, common attribute, tiles count up
        FCB    $00,$30,$00,$10,$10,$30,$10,$10 ; DCF0
spr_set_04_pose_10
        FCB    $05                      ; DCF8  5 parts
        FCB    $09,$39,$F0,$08          ; DCF9
        FCB    $89,$36,$00,$20          ; DCFD
        FCB    $09,$38,$00,$08          ; DD01
        FCB    $89,$3A,$10,$30          ; DD05
        FCB    $89,$3C,$10,$10          ; DD09
spr_set_04_pose_11
        FCB    $26                      ; DD0D  6 parts, shared shape
        FDB    spr_shape_DBEB           ; DD0E
        FCB    $88,$CA,$88,$CC,$08,$D3,$88,$CE,$88,$D0,$08,$D2 ; DD10
spr_set_04_pose_12
        FCB    $26                      ; DD1C  6 parts, shared shape
        FDB    spr_shape_DBEB           ; DD1D
        FCB    $88,$A2,$88,$A4,$08,$A1,$88,$A6,$88,$A8,$08,$D4 ; DD1F
spr_set_04_pose_13
        FCB    $29                      ; DD2B  9 parts, shared shape
        FDB    spr_shape_DD40           ; DD2C
        FCB    $88,$AA,$08,$A5,$08,$A1,$88,$AC,$08,$B1,$08,$A9,$08,$D4,$88,$AE ; DD2E
        FCB    $08,$B0                  ; DD3E

* Shape of 9 parts (dx, dy), used by 2 poses.
spr_shape_DD40
        FCB    $F8,$30,$F8,$18,$F8,$08,$08,$40,$08,$28,$08,$18,$08,$08,$18,$40 ; DD40
        FCB    $28,$38                  ; DD50
spr_set_04_pose_14
        FCB    $26                      ; DD52  6 parts, shared shape
        FDB    spr_shape_DBEB           ; DD53
        FCB    $88,$B2,$88,$B4,$08,$BB,$88,$B6,$88,$B8,$08,$BA ; DD55
spr_set_04_pose_15
        FCB    $28                      ; DD61  8 parts, shared shape
        FDB    spr_shape_DD74           ; DD62
        FCB    $88,$BC,$08,$C1,$08,$B5,$08,$BB,$88,$BE,$08,$C0,$08,$B9,$08,$BA ; DD64

* Shape of 8 parts (dx, dy), used by 2 poses.
spr_shape_DD74
        FCB    $F8,$40,$F8,$28,$F8,$18,$F8,$08,$08,$40,$08,$28,$08,$18,$08,$08 ; DD74
spr_set_04_pose_16
        FCB    $29                      ; DD84  9 parts, shared shape
        FDB    spr_shape_DD40           ; DD85
        FCB    $88,$C2,$08,$A5,$08,$A1,$88,$C4,$08,$C9,$08,$A9,$08,$D4,$88,$C6 ; DD87
        FCB    $08,$C8                  ; DD97
spr_set_04_pose_17
        FCB    $06                      ; DD99  6 parts
        FCB    $84,$C6,$F8,$40          ; DD9A
        FCB    $84,$C8,$F8,$20          ; DD9E
        FCB    $04,$CA,$F8,$08          ; DDA2
        FCB    $04,$CB,$08,$48          ; DDA6
        FCB    $84,$CC,$08,$30          ; DDAA
        FCB    $84,$CE,$08,$10          ; DDAE
spr_set_04_pose_18
        FCB    $05                      ; DDB2  5 parts
        FCB    $84,$D0,$F8,$30          ; DDB3
        FCB    $84,$D2,$F8,$10          ; DDB7
        FCB    $84,$D4,$08,$30          ; DDBB
        FCB    $84,$D6,$08,$10          ; DDBF
        FCB    $84,$D8,$18,$20          ; DDC3
spr_set_04_pose_19
        FCB    $06                      ; DDC7  6 parts; also pose 1A 1B 1C 1D 1E 1F 20
        FCB    $89,$EA,$F8,$40          ; DDC8
        FCB    $89,$EC,$F8,$20          ; DDCC
        FCB    $09,$F3,$F8,$08          ; DDD0
        FCB    $89,$EE,$08,$40          ; DDD4
        FCB    $89,$F0,$08,$20          ; DDD8
        FCB    $09,$F2,$08,$08          ; DDDC
spr_set_04_pose_21
        FCB    $28                      ; DDE0  8 parts, shared shape
        FDB    spr_shape_DD74           ; DDE1
        FCB    $89,$F4,$09,$E9,$09,$ED,$09,$F3,$89,$F6,$09,$F8,$09,$F1,$09,$F2 ; DDE3
spr_set_04_pose_22
        FCB    $0A                      ; DDF3  10 parts; also pose 23 24 25 26 27 28 29 2A 2B 2C
        FCB    $4C,$57,$10,$38          ; DDF4
        FCB    $CC,$58,$00,$40          ; DDF8
        FCB    $CC,$5A,$00,$20          ; DDFC
        FCB    $4C,$63,$00,$08          ; DE00
        FCB    $CC,$5C,$F0,$40          ; DE04
        FCB    $CC,$5E,$F0,$20          ; DE08
        FCB    $4C,$62,$F0,$08          ; DE0C
        FCB    $CC,$60,$E0,$40          ; DE10
        FCB    $4C,$56,$F0,$58          ; DE14
        FCB    $4C,$55,$E0,$58          ; DE18
spr_set_04_pose_2D
        FCB    $07                      ; DE1C  7 parts
        FCB    $CC,$70,$00,$40          ; DE1D
        FCB    $CC,$72,$00,$20          ; DE21
        FCB    $4C,$78,$00,$08          ; DE25
        FCB    $CC,$74,$F0,$30          ; DE29
        FCB    $CC,$76,$F0,$10          ; DE2D
        FCB    $4C,$79,$F0,$48          ; DE31
        FCB    $CC,$6E,$E0,$40          ; DE35
spr_set_04_pose_2E
        FCB    $06                      ; DE39  6 parts
        FCB    $4C,$6D,$10,$38          ; DE3A
        FCB    $CC,$64,$00,$40          ; DE3E
        FCB    $CC,$66,$00,$20          ; DE42
        FCB    $4C,$6C,$00,$08          ; DE46
        FCB    $CC,$68,$F0,$30          ; DE4A
        FCB    $CC,$6A,$F0,$10          ; DE4E
spr_set_04_pose_2F
        FCB    $09                      ; DE52  9 parts; also pose 30 31 32 33 34
        FCB    $C8,$62,$10,$40          ; DE53
        FCB    $C8,$64,$10,$20          ; DE57
        FCB    $48,$61,$10,$08          ; DE5B
        FCB    $C8,$66,$00,$30          ; DE5F
        FCB    $C8,$68,$00,$10          ; DE63
        FCB    $D8,$4A,$18,$20          ; DE67
        FCB    $58,$4F,$18,$08          ; DE6B
        FCB    $D8,$4C,$08,$20          ; DE6F
        FCB    $58,$4E,$08,$08          ; DE73
spr_set_04_pose_35
        FCB    $08                      ; DE77  8 parts
        FCB    $C8,$6A,$10,$30          ; DE78
        FCB    $48,$71,$10,$08          ; DE7C
        FCB    $C8,$6C,$00,$40          ; DE80
        FCB    $C8,$6E,$00,$20          ; DE84
        FCB    $48,$70,$00,$08          ; DE88
        FCB    $D8,$56,$14,$2C          ; DE8C
        FCB    $58,$60,$14,$14          ; DE90
        FCB    $D8,$58,$04,$2C          ; DE94
spr_set_04_pose_36
        FCB    $0B                      ; DE98  11 parts
        FCB    $48,$71,$10,$08          ; DE99
        FCB    $48,$6F,$00,$18          ; DE9D
        FCB    $48,$70,$00,$08          ; DEA1
        FCB    $C8,$72,$08,$40          ; DEA5
        FCB    $48,$77,$08,$28          ; DEA9
        FCB    $C8,$74,$F8,$40          ; DEAD
        FCB    $48,$76,$F8,$28          ; DEB1
        FCB    $D8,$50,$14,$48          ; DEB5
        FCB    $58,$55,$14,$30          ; DEB9
        FCB    $D8,$52,$04,$48          ; DEBD
        FCB    $58,$54,$04,$30          ; DEC1
spr_set_04_pose_37
        FCB    $07                      ; DEC5  7 parts
        FCB    $48,$71,$10,$08          ; DEC6
        FCB    $48,$6F,$00,$18          ; DECA
        FCB    $48,$70,$00,$08          ; DECE
        FCB    $C8,$82,$FE,$40          ; DED2
        FCB    $48,$87,$FE,$28          ; DED6
        FCB    $C8,$84,$EE,$50          ; DEDA
        FCB    $48,$86,$EE,$38          ; DEDE
spr_set_04_pose_38
        FCB    $08                      ; DEE2  8 parts; also pose 39 3A 3B 3C 3D 3E 3F 40 41 42 43
        FCB    $CC,$24,$10,$40          ; DEE3
        FCB    $CC,$26,$10,$20          ; DEE7
        FCB    $4C,$2F,$10,$08          ; DEEB
        FCB    $CC,$28,$00,$40          ; DEEF
        FCB    $CC,$2A,$00,$20          ; DEF3
        FCB    $4C,$2E,$00,$08          ; DEF7
        FCB    $CC,$2C,$F0,$30          ; DEFB
        FCB    $4C,$49,$F0,$08          ; DEFF
spr_set_04_pose_44
        FCB    $07                      ; DF03  7 parts
        FCB    $CC,$30,$18,$40          ; DF04
        FCB    $CC,$32,$18,$20          ; DF08
        FCB    $4C,$3B,$18,$08          ; DF0C
        FCB    $CC,$34,$08,$40          ; DF10
        FCB    $CC,$36,$08,$20          ; DF14
        FCB    $4C,$3A,$08,$08          ; DF18
        FCB    $CC,$38,$F8,$30          ; DF1C
spr_set_04_pose_45
        FCB    $07                      ; DF20  7 parts
        FCB    $CC,$3C,$28,$30          ; DF21
        FCB    $CC,$3E,$18,$30          ; DF25
        FCB    $CC,$40,$18,$10          ; DF29
        FCB    $CC,$42,$08,$40          ; DF2D
        FCB    $CC,$44,$08,$20          ; DF31
        FCB    $4C,$48,$08,$08          ; DF35
        FCB    $CC,$46,$F8,$30          ; DF39
spr_set_04_pose_46
        FCB    $07                      ; DF3D  7 parts
        FCB    $4C,$54,$28,$28          ; DF3E
        FCB    $CC,$4A,$18,$40          ; DF42
        FCB    $CC,$4C,$18,$20          ; DF46
        FCB    $4C,$53,$18,$08          ; DF4A
        FCB    $CC,$4E,$08,$40          ; DF4E
        FCB    $CC,$50,$08,$20          ; DF52
        FCB    $4C,$52,$08,$08          ; DF56
spr_set_04_pose_47
        FCB    $07                      ; DF5A  7 parts
        FCB    $48,$78,$18,$28          ; DF5B
        FCB    $48,$79,$18,$08          ; DF5F
        FCB    $C8,$7A,$08,$30          ; DF63
        FCB    $C8,$7C,$08,$10          ; DF67
        FCB    $C8,$7E,$F8,$20          ; DF6B
        FCB    $48,$80,$F8,$08          ; DF6F
        FCB    $48,$81,$E8,$08          ; DF73
spr_set_04_pose_48
        FCB    $C4,$C8,$88              ; DF77  4 parts, common attribute, tiles count up
        FCB    $08,$30,$08,$10,$F8,$30,$F8,$10 ; DF7A
spr_set_04_pose_49
        FCB    $05                      ; DF82  5 parts
        FCB    $48,$97,$08,$38          ; DF83
        FCB    $C8,$90,$08,$10          ; DF87
        FCB    $C8,$92,$F8,$40          ; DF8B
        FCB    $C8,$94,$F8,$20          ; DF8F
        FCB    $48,$96,$F8,$08          ; DF93
spr_set_04_pose_4A
        FCB    $27                      ; DF97  7 parts, shared shape
        FDB    spr_shape_DFA8           ; DF98
        FCB    $09,$67,$09,$66,$8E,$1A,$8E,$1C,$8E,$1E,$8E,$20,$0E,$2B ; DF9A

* Shape of 7 parts (dx, dy), used by 2 poses.
spr_shape_DFA8
        FCB    $F8,$08,$08,$08,$F8,$40,$F8,$20,$08,$50,$08,$30,$08,$18 ; DFA8
spr_set_04_pose_4B
        FCB    $27                      ; DFB6  7 parts, shared shape
        FDB    spr_shape_DFA8           ; DFB7
        FCB    $09,$71,$09,$70,$8E,$22,$8E,$24,$8E,$26,$8E,$28,$0E,$2A ; DFB9
spr_set_04_pose_4C
        FCB    $27                      ; DFC7  7 parts, shared shape
        FDB    spr_shape_DFD8           ; DFC8
        FCB    $09,$77,$09,$76,$8E,$22,$8E,$2C,$8E,$26,$0E,$28,$8E,$2E ; DFCA

* Shape of 7 parts (dx, dy), used by 2 poses.
spr_shape_DFD8
        FCB    $F8,$08,$08,$08,$F8,$40,$F8,$20,$08,$50,$08,$38,$08,$20 ; DFD8
spr_set_04_pose_4D
        FCB    $27                      ; DFE6  7 parts, shared shape
        FDB    spr_shape_DFD8           ; DFE7
        FCB    $09,$7D,$09,$7C,$8E,$1A,$8E,$30,$8E,$1E,$0E,$20,$8E,$32 ; DFE9
spr_set_04_pose_4E
        FCB    $27                      ; DFF7  7 parts, shared shape
        FDB    spr_shape_E008           ; DFF8
        FCB    $8E,$00,$8E,$02,$0E,$11,$8E,$04,$8E,$06,$09,$47,$09,$46 ; DFFA

* Shape of 7 parts (dx, dy), used by 2 poses.
spr_shape_E008
        FCB    $F8,$50,$F8,$30,$F8,$18,$08,$40,$08,$20,$F8,$08,$08,$08 ; E008
spr_set_04_pose_4F
        FCB    $27                      ; E016  7 parts, shared shape
        FDB    spr_shape_E027           ; E017
        FCB    $8E,$00,$0E,$02,$8E,$12,$8E,$04,$8E,$14,$09,$57,$09,$56 ; E019

* Shape of 7 parts (dx, dy), used by 2 poses.
spr_shape_E027
        FCB    $F8,$50,$F8,$38,$F8,$20,$08,$40,$08,$20,$F8,$08,$08,$08 ; E027
spr_set_04_pose_50
        FCB    $27                      ; E035  7 parts, shared shape
        FDB    spr_shape_E008           ; E036
        FCB    $8E,$08,$8E,$0A,$0E,$10,$8E,$0C,$8E,$0E,$09,$51,$09,$50 ; E038
spr_set_04_pose_51
        FCB    $27                      ; E046  7 parts, shared shape
        FDB    spr_shape_E027           ; E047
        FCB    $8E,$08,$0E,$0A,$8E,$16,$8E,$0C,$8E,$18,$09,$5D,$09,$5C ; E049
spr_set_04_pose_52
        FCB    $05                      ; E057  5 parts
        FCB    $C8,$98,$10,$40          ; E058
        FCB    $C8,$9A,$10,$20          ; E05C
        FCB    $48,$A0,$10,$08          ; E060
        FCB    $C8,$9C,$00,$30          ; E064
        FCB    $C8,$9E,$00,$10          ; E068

* Pose table of set 06, 07: 83 poses, 00-52.
spr_set_06
        FDB    spr_set_06_pose_00       ; E06C  pose 00
        FDB    spr_set_06_pose_01       ; E06E
        FDB    spr_set_06_pose_02       ; E070
        FDB    spr_set_06_pose_03       ; E072
        FDB    spr_set_06_pose_04       ; E074
        FDB    spr_set_06_pose_05       ; E076
        FDB    spr_set_06_pose_06       ; E078
        FDB    spr_set_06_pose_07       ; E07A
        FDB    spr_set_06_pose_08       ; E07C  pose 08
        FDB    spr_set_06_pose_09       ; E07E
        FDB    spr_set_06_pose_0A       ; E080
        FDB    spr_set_06_pose_0B       ; E082
        FDB    spr_set_06_pose_0C       ; E084
        FDB    spr_set_06_pose_0D       ; E086
        FDB    spr_set_06_pose_0E       ; E088
        FDB    spr_set_06_pose_0F       ; E08A
        FDB    spr_set_06_pose_10       ; E08C  pose 10
        FDB    spr_set_06_pose_11       ; E08E
        FDB    spr_set_06_pose_12       ; E090
        FDB    spr_set_06_pose_13       ; E092
        FDB    spr_set_06_pose_14       ; E094
        FDB    spr_set_06_pose_15       ; E096
        FDB    spr_set_06_pose_16       ; E098
        FDB    spr_set_06_pose_17       ; E09A
        FDB    spr_set_06_pose_18       ; E09C  pose 18
        FDB    spr_set_06_pose_19       ; E09E
        FDB    spr_set_06_pose_19       ; E0A0
        FDB    spr_set_06_pose_19       ; E0A2
        FDB    spr_set_06_pose_19       ; E0A4
        FDB    spr_set_06_pose_19       ; E0A6
        FDB    spr_set_06_pose_19       ; E0A8
        FDB    spr_set_06_pose_19       ; E0AA
        FDB    spr_set_06_pose_19       ; E0AC  pose 20
        FDB    spr_set_06_pose_21       ; E0AE
        FDB    spr_set_06_pose_22       ; E0B0
        FDB    spr_set_06_pose_22       ; E0B2
        FDB    spr_set_06_pose_22       ; E0B4
        FDB    spr_set_06_pose_22       ; E0B6
        FDB    spr_set_06_pose_22       ; E0B8
        FDB    spr_set_06_pose_22       ; E0BA
        FDB    spr_set_06_pose_22       ; E0BC  pose 28
        FDB    spr_set_06_pose_22       ; E0BE
        FDB    spr_set_06_pose_22       ; E0C0
        FDB    spr_set_06_pose_22       ; E0C2
        FDB    spr_set_06_pose_22       ; E0C4
        FDB    spr_set_06_pose_2D       ; E0C6
        FDB    spr_set_06_pose_2E       ; E0C8
        FDB    spr_set_06_pose_2F       ; E0CA
        FDB    spr_set_06_pose_2F       ; E0CC  pose 30
        FDB    spr_set_06_pose_2F       ; E0CE
        FDB    spr_set_06_pose_2F       ; E0D0
        FDB    spr_set_06_pose_2F       ; E0D2
        FDB    spr_set_06_pose_2F       ; E0D4
        FDB    spr_set_06_pose_35       ; E0D6
        FDB    spr_set_06_pose_36       ; E0D8
        FDB    spr_set_06_pose_37       ; E0DA
        FDB    spr_set_06_pose_38       ; E0DC  pose 38
        FDB    spr_set_06_pose_38       ; E0DE
        FDB    spr_set_06_pose_38       ; E0E0
        FDB    spr_set_06_pose_38       ; E0E2
        FDB    spr_set_06_pose_38       ; E0E4
        FDB    spr_set_06_pose_38       ; E0E6
        FDB    spr_set_06_pose_38       ; E0E8
        FDB    spr_set_06_pose_38       ; E0EA
        FDB    spr_set_06_pose_38       ; E0EC  pose 40
        FDB    spr_set_06_pose_38       ; E0EE
        FDB    spr_set_06_pose_38       ; E0F0
        FDB    spr_set_06_pose_38       ; E0F2
        FDB    spr_set_06_pose_44       ; E0F4
        FDB    spr_set_06_pose_45       ; E0F6
        FDB    spr_set_06_pose_46       ; E0F8
        FDB    spr_set_06_pose_47       ; E0FA
        FDB    spr_set_06_pose_48       ; E0FC  pose 48
        FDB    spr_set_06_pose_49       ; E0FE
        FDB    spr_set_06_pose_4A       ; E100
        FDB    spr_set_06_pose_4B       ; E102
        FDB    spr_set_06_pose_4C       ; E104
        FDB    spr_set_06_pose_4D       ; E106
        FDB    spr_set_06_pose_4E       ; E108
        FDB    spr_set_06_pose_4F       ; E10A
        FDB    spr_set_06_pose_50       ; E10C  pose 50
        FDB    spr_set_06_pose_51       ; E10E
        FDB    spr_set_06_pose_52       ; E110
spr_set_06_pose_00
        FCB    $28                      ; E112  8 parts, shared shape
        FDB    spr_shape_E125           ; E113
        FCB    $0A,$19,$09,$5F,$89,$60,$09,$67,$0A,$1A,$09,$63,$89,$64,$09,$66 ; E115

* Shape of 8 parts (dx, dy), used by 4 poses.
spr_shape_E125
        FCB    $F8,$48,$F8,$38,$F8,$20,$F8,$08,$08,$48,$08,$38,$08,$20,$08,$08 ; E125
spr_set_06_pose_01
        FCB    $28                      ; E135  8 parts, shared shape
        FDB    spr_shape_E125           ; E136
        FCB    $0A,$1B,$09,$69,$89,$6A,$09,$71,$0A,$1C,$09,$6D,$89,$6E,$09,$70 ; E138
spr_set_06_pose_02
        FCB    $28                      ; E148  8 parts, shared shape
        FDB    spr_shape_E125           ; E149
        FCB    $0A,$1B,$09,$69,$89,$72,$09,$77,$0A,$1C,$09,$6D,$89,$74,$09,$76 ; E14B
spr_set_06_pose_03
        FCB    $28                      ; E15B  8 parts, shared shape
        FDB    spr_shape_E125           ; E15C
        FCB    $0A,$19,$09,$5F,$89,$78,$09,$7D,$0A,$1A,$09,$63,$89,$7A,$09,$7C ; E15E
spr_set_06_pose_04
        FCB    $28                      ; E16E  8 parts, shared shape
        FDB    spr_shape_E181           ; E16F
        FCB    $0A,$11,$0A,$12,$89,$40,$09,$47,$0A,$13,$0A,$14,$89,$44,$09,$46 ; E171

* Shape of 8 parts (dx, dy), used by 4 poses.
spr_shape_E181
        FCB    $F8,$48,$F8,$38,$F8,$20,$F8,$08,$08,$48,$08,$38,$08,$20,$08,$08 ; E181
spr_set_06_pose_05
        FCB    $28                      ; E191  8 parts, shared shape
        FDB    spr_shape_E181           ; E192
        FCB    $0A,$11,$0A,$12,$89,$52,$09,$57,$0A,$13,$0A,$14,$89,$54,$09,$56 ; E194
spr_set_06_pose_06
        FCB    $28                      ; E1A4  8 parts, shared shape
        FDB    spr_shape_E181           ; E1A5
        FCB    $0A,$15,$0A,$16,$89,$4A,$09,$51,$0A,$17,$0A,$18,$89,$4E,$09,$50 ; E1A7
spr_set_06_pose_07
        FCB    $28                      ; E1B7  8 parts, shared shape
        FDB    spr_shape_E181           ; E1B8
        FCB    $0A,$15,$0A,$16,$89,$58,$09,$5D,$0A,$17,$0A,$18,$89,$5A,$09,$5C ; E1BA
spr_set_06_pose_08
        FCB    $05                      ; E1CA  5 parts
        FCB    $8A,$1E,$F8,$40          ; E1CB
        FCB    $89,$02,$F8,$20          ; E1CF
        FCB    $09,$0F,$F8,$08          ; E1D3
        FCB    $89,$04,$08,$30          ; E1D7
        FCB    $89,$06,$08,$10          ; E1DB
spr_set_06_pose_09
        FCB    $08                      ; E1DF  8 parts
        FCB    $0A,$1D,$F8,$48          ; E1E0
        FCB    $09,$09,$F8,$38          ; E1E4
        FCB    $89,$0A,$F8,$20          ; E1E8
        FCB    $09,$0F,$F8,$08          ; E1EC
        FCB    $0A,$2A,$08,$48          ; E1F0
        FCB    $09,$0D,$08,$38          ; E1F4
        FCB    $09,$0E,$08,$28          ; E1F8
        FCB    $89,$06,$08,$10          ; E1FC
spr_set_06_pose_0A
        FCB    $05                      ; E200  5 parts
        FCB    $8A,$22,$E0,$30          ; E201
        FCB    $89,$1A,$F0,$30          ; E205
        FCB    $89,$1C,$00,$30          ; E209
        FCB    $89,$1E,$00,$10          ; E20D
        FCB    $89,$20,$10,$20          ; E211
spr_set_06_pose_0B
        FCB    $06                      ; E215  6 parts
        FCB    $8A,$24,$D0,$08          ; E216
        FCB    $89,$24,$E0,$18          ; E21A
        FCB    $09,$29,$E0,$00          ; E21E
        FCB    $89,$26,$F0,$18          ; E222
        FCB    $09,$28,$F0,$00          ; E226
        FCB    $89,$2A,$00,$18          ; E22A
spr_set_06_pose_0C
        FCB    $04                      ; E22E  4 parts
        FCB    $88,$D6,$00,$30          ; E22F
        FCB    $88,$D8,$00,$10          ; E233
        FCB    $89,$FA,$10,$40          ; E237
        FCB    $88,$DC,$10,$20          ; E23B
spr_set_06_pose_0D
        FCB    $06                      ; E23F  6 parts
        FCB    $88,$DE,$08,$10          ; E240
        FCB    $88,$E0,$18,$10          ; E244
        FCB    $88,$E2,$28,$20          ; E248
        FCB    $08,$D5,$28,$08          ; E24C
        FCB    $09,$F9,$38,$18          ; E250
        FCB    $08,$E5,$38,$08          ; E254
spr_set_06_pose_0E
        FCB    $06                      ; E258  6 parts
        FCB    $49,$2C,$28,$20          ; E259
        FCB    $CA,$26,$28,$08          ; E25D
        FCB    $C9,$2E,$18,$18          ; E261
        FCB    $49,$30,$18,$00          ; E265
        FCB    $C9,$32,$08,$08          ; E269
        FCB    $C9,$34,$F8,$08          ; E26D
spr_set_06_pose_0F
        FCB    $04                      ; E271  4 parts
        FCB    $89,$10,$00,$30          ; E272
        FCB    $89,$12,$00,$10          ; E276
        FCB    $8A,$20,$10,$30          ; E27A
        FCB    $89,$16,$10,$10          ; E27E
spr_set_06_pose_10
        FCB    $05                      ; E282  5 parts
        FCB    $09,$39,$F0,$08          ; E283
        FCB    $89,$36,$00,$20          ; E287
        FCB    $09,$38,$00,$08          ; E28B
        FCB    $8A,$28,$10,$30          ; E28F
        FCB    $89,$3C,$10,$10          ; E293
spr_set_06_pose_11
        FCB    $26                      ; E297  6 parts, shared shape
        FDB    spr_shape_E2A6           ; E298
        FCB    $88,$CA,$88,$CC,$08,$D3,$8A,$36,$88,$D0,$08,$D2 ; E29A

* Shape of 6 parts (dx, dy), used by 3 poses.
spr_shape_E2A6
        FCB    $F8,$40,$F8,$20,$F8,$08,$08,$40,$08,$20,$08,$08 ; E2A6
spr_set_06_pose_12
        FCB    $26                      ; E2B2  6 parts, shared shape
        FDB    spr_shape_E2A6           ; E2B3
        FCB    $88,$A2,$88,$A4,$08,$A1,$8A,$2C,$88,$A8,$08,$D4 ; E2B5
spr_set_06_pose_13
        FCB    $0B                      ; E2C1  11 parts
        FCB    $88,$AA,$F8,$30          ; E2C2
        FCB    $08,$A5,$F8,$18          ; E2C6
        FCB    $08,$A1,$F8,$08          ; E2CA
        FCB    $0A,$2B,$08,$48          ; E2CE
        FCB    $08,$AD,$08,$38          ; E2D2
        FCB    $08,$B1,$08,$28          ; E2D6
        FCB    $08,$A9,$08,$18          ; E2DA
        FCB    $08,$D4,$08,$08          ; E2DE
        FCB    $0A,$38,$18,$48          ; E2E2
        FCB    $08,$AF,$18,$38          ; E2E6
        FCB    $08,$B0,$28,$38          ; E2EA
spr_set_06_pose_14
        FCB    $26                      ; E2EE  6 parts, shared shape
        FDB    spr_shape_E2A6           ; E2EF
        FCB    $88,$B2,$88,$B4,$08,$BB,$8A,$2E,$88,$B8,$08,$BA ; E2F1
spr_set_06_pose_15
        FCB    $08                      ; E2FD  8 parts
        FCB    $88,$BC,$F8,$40          ; E2FE
        FCB    $08,$C1,$F8,$28          ; E302
        FCB    $08,$B5,$F8,$18          ; E306
        FCB    $08,$BB,$F8,$08          ; E30A
        FCB    $8A,$30,$08,$40          ; E30E
        FCB    $08,$C0,$08,$28          ; E312
        FCB    $08,$B9,$08,$18          ; E316
        FCB    $08,$BA,$08,$08          ; E31A
spr_set_06_pose_16
        FCB    $09                      ; E31E  9 parts
        FCB    $88,$C2,$F8,$30          ; E31F
        FCB    $08,$A5,$F8,$18          ; E323
        FCB    $08,$A1,$F8,$08          ; E327
        FCB    $8A,$32,$08,$40          ; E32B
        FCB    $08,$C9,$08,$28          ; E32F
        FCB    $08,$A9,$08,$18          ; E333
        FCB    $08,$D4,$08,$08          ; E337
        FCB    $8A,$34,$18,$40          ; E33B
        FCB    $08,$C8,$28,$38          ; E33F
spr_set_06_pose_17
        FCB    $06                      ; E343  6 parts
        FCB    $83,$D8,$F8,$40          ; E344
        FCB    $84,$C8,$F8,$20          ; E348
        FCB    $04,$CA,$F8,$08          ; E34C
        FCB    $83,$DA,$08,$40          ; E350
        FCB    $04,$CD,$08,$28          ; E354
        FCB    $84,$CE,$08,$10          ; E358
spr_set_06_pose_18
        FCB    $05                      ; E35C  5 parts
        FCB    $84,$D0,$F8,$30          ; E35D
        FCB    $84,$D2,$F8,$10          ; E361
        FCB    $83,$DC,$08,$30          ; E365
        FCB    $84,$D6,$08,$10          ; E369
        FCB    $84,$D8,$18,$20          ; E36D
spr_set_06_pose_19
        FCB    $06                      ; E371  6 parts; also pose 1A 1B 1C 1D 1E 1F 20
        FCB    $8F,$BA,$F8,$40          ; E372
        FCB    $89,$EC,$F8,$20          ; E376
        FCB    $09,$F3,$F8,$08          ; E37A
        FCB    $8F,$BC,$08,$40          ; E37E
        FCB    $89,$F0,$08,$20          ; E382
        FCB    $09,$F2,$08,$08          ; E386
spr_set_06_pose_21
        FCB    $08                      ; E38A  8 parts
        FCB    $8F,$BE,$F8,$40          ; E38B
        FCB    $09,$E9,$F8,$28          ; E38F
        FCB    $09,$ED,$F8,$18          ; E393
        FCB    $09,$F3,$F8,$08          ; E397
        FCB    $8F,$C0,$08,$40          ; E39B
        FCB    $09,$F8,$08,$28          ; E39F
        FCB    $09,$F1,$08,$18          ; E3A3
        FCB    $09,$F2,$08,$08          ; E3A7
spr_set_06_pose_22
        FCB    $0A                      ; E3AB  10 parts; also pose 23 24 25 26 27 28 29 2A 2B 2C
        FCB    $4C,$57,$10,$38          ; E3AC
        FCB    $CD,$D6,$00,$40          ; E3B0
        FCB    $CC,$5A,$00,$20          ; E3B4
        FCB    $4C,$63,$00,$08          ; E3B8
        FCB    $CD,$DA,$F0,$40          ; E3BC
        FCB    $CC,$5E,$F0,$20          ; E3C0
        FCB    $4C,$62,$F0,$08          ; E3C4
        FCB    $CC,$60,$E0,$40          ; E3C8
        FCB    $4C,$56,$F0,$58          ; E3CC
        FCB    $4C,$55,$E0,$58          ; E3D0
spr_set_06_pose_2D
        FCB    $07                      ; E3D4  7 parts
        FCB    $CD,$F0,$00,$40          ; E3D5
        FCB    $CC,$72,$00,$20          ; E3D9
        FCB    $4C,$78,$00,$08          ; E3DD
        FCB    $CC,$74,$F0,$30          ; E3E1
        FCB    $CC,$76,$F0,$10          ; E3E5
        FCB    $4C,$79,$F0,$48          ; E3E9
        FCB    $CC,$6E,$E0,$40          ; E3ED
spr_set_06_pose_2E
        FCB    $06                      ; E3F1  6 parts
        FCB    $4C,$6D,$10,$38          ; E3F2
        FCB    $CD,$E4,$00,$40          ; E3F6
        FCB    $CC,$66,$00,$20          ; E3FA
        FCB    $4C,$6C,$00,$08          ; E3FE
        FCB    $CC,$68,$F0,$30          ; E402
        FCB    $CC,$6A,$F0,$10          ; E406
spr_set_06_pose_2F
        FCB    $09                      ; E40A  9 parts; also pose 30 31 32 33 34
        FCB    $CA,$00,$10,$40          ; E40B
        FCB    $C8,$64,$10,$20          ; E40F
        FCB    $48,$61,$10,$08          ; E413
        FCB    $C8,$66,$00,$30          ; E417
        FCB    $C8,$68,$00,$10          ; E41B
        FCB    $D8,$4A,$18,$20          ; E41F
        FCB    $58,$4F,$18,$08          ; E423
        FCB    $D8,$4C,$08,$20          ; E427
        FCB    $58,$4E,$08,$08          ; E42B
spr_set_06_pose_35
        FCB    $08                      ; E42F  8 parts
        FCB    $C8,$6A,$10,$30          ; E430
        FCB    $48,$71,$10,$08          ; E434
        FCB    $CA,$02,$00,$40          ; E438
        FCB    $C8,$6E,$00,$20          ; E43C
        FCB    $48,$70,$00,$08          ; E440
        FCB    $D8,$56,$14,$2C          ; E444
        FCB    $58,$60,$14,$14          ; E448
        FCB    $D8,$58,$04,$2C          ; E44C
spr_set_06_pose_36
        FCB    $0B                      ; E450  11 parts
        FCB    $48,$71,$10,$08          ; E451
        FCB    $48,$6F,$00,$18          ; E455
        FCB    $48,$70,$00,$08          ; E459
        FCB    $C8,$72,$08,$40          ; E45D
        FCB    $48,$77,$08,$28          ; E461
        FCB    $CA,$04,$F8,$40          ; E465
        FCB    $48,$76,$F8,$28          ; E469
        FCB    $D8,$50,$14,$48          ; E46D
        FCB    $58,$55,$14,$30          ; E471
        FCB    $D8,$52,$04,$48          ; E475
        FCB    $58,$54,$04,$30          ; E479
spr_set_06_pose_37
        FCB    $09                      ; E47D  9 parts
        FCB    $48,$71,$10,$08          ; E47E
        FCB    $48,$6F,$00,$18          ; E482
        FCB    $48,$70,$00,$08          ; E486
        FCB    $4A,$06,$FE,$48          ; E48A
        FCB    $48,$83,$FE,$38          ; E48E
        FCB    $48,$87,$FE,$28          ; E492
        FCB    $48,$84,$EE,$58          ; E496
        FCB    $4A,$07,$EE,$48          ; E49A
        FCB    $48,$86,$EE,$38          ; E49E
spr_set_06_pose_38
        FCB    $08                      ; E4A2  8 parts; also pose 39 3A 3B 3C 3D 3E 3F 40 41 42 43
        FCB    $CD,$A2,$10,$40          ; E4A3
        FCB    $CD,$A4,$10,$20          ; E4A7
        FCB    $4D,$B6,$10,$08          ; E4AB
        FCB    $CD,$A6,$00,$40          ; E4AF
        FCB    $CD,$A8,$00,$20          ; E4B3
        FCB    $4D,$B7,$00,$08          ; E4B7
        FCB    $CD,$AA,$F0,$30          ; E4BB
        FCB    $4D,$B8,$F0,$08          ; E4BF
spr_set_06_pose_44
        FCB    $07                      ; E4C3  7 parts
        FCB    $CD,$AC,$18,$40          ; E4C4
        FCB    $CD,$AE,$18,$20          ; E4C8
        FCB    $4D,$B9,$18,$08          ; E4CC
        FCB    $CD,$B0,$08,$40          ; E4D0
        FCB    $CD,$B2,$08,$20          ; E4D4
        FCB    $4D,$BA,$08,$08          ; E4D8
        FCB    $CD,$B4,$F8,$30          ; E4DC
spr_set_06_pose_45
        FCB    $07                      ; E4E0  7 parts
        FCB    $CD,$BC,$28,$30          ; E4E1
        FCB    $CD,$BE,$18,$30          ; E4E5
        FCB    $CD,$C0,$18,$10          ; E4E9
        FCB    $CD,$C2,$08,$40          ; E4ED
        FCB    $CD,$C4,$08,$20          ; E4F1
        FCB    $4D,$BB,$08,$08          ; E4F5
        FCB    $CD,$C6,$00,$30          ; E4F9
spr_set_06_pose_46
        FCB    $07                      ; E4FD  7 parts
        FCB    $4D,$D2,$28,$28          ; E4FE
        FCB    $CD,$C8,$18,$40          ; E502
        FCB    $CD,$CA,$18,$20          ; E506
        FCB    $4D,$D1,$18,$08          ; E50A
        FCB    $CD,$CC,$08,$40          ; E50E
        FCB    $CD,$CE,$08,$20          ; E512
        FCB    $4D,$D0,$08,$08          ; E516
spr_set_06_pose_47
        FCB    $07                      ; E51A  7 parts
        FCB    $48,$78,$18,$28          ; E51B
        FCB    $48,$79,$18,$08          ; E51F
        FCB    $CA,$08,$08,$30          ; E523
        FCB    $C8,$7C,$08,$10          ; E527
        FCB    $C8,$7E,$F8,$20          ; E52B
        FCB    $48,$80,$F8,$08          ; E52F
        FCB    $48,$81,$E8,$08          ; E533
spr_set_06_pose_48
        FCB    $04                      ; E537  4 parts
        FCB    $CA,$0A,$08,$30          ; E538
        FCB    $C8,$8A,$08,$10          ; E53C
        FCB    $CA,$0C,$F8,$30          ; E540
        FCB    $C8,$8E,$F8,$10          ; E544
spr_set_06_pose_49
        FCB    $06                      ; E548  6 parts
        FCB    $48,$97,$08,$38          ; E549
        FCB    $C8,$90,$08,$10          ; E54D
        FCB    $4A,$10,$F8,$48          ; E551
        FCB    $48,$93,$F8,$38          ; E555
        FCB    $C8,$94,$F8,$20          ; E559
        FCB    $48,$96,$F8,$08          ; E55D
spr_set_06_pose_4A
        FCB    $27                      ; E561  7 parts, shared shape
        FDB    spr_shape_E572           ; E562
        FCB    $8F,$A0,$8F,$A2,$8F,$A4,$8F,$A6,$0F,$A8,$09,$67,$09,$66 ; E564

* Shape of 7 parts (dx, dy), used by 2 poses.
spr_shape_E572
        FCB    $F8,$40,$F8,$20,$08,$50,$08,$30,$08,$18,$F8,$08,$08,$08 ; E572
spr_set_06_pose_4B
        FCB    $27                      ; E580  7 parts, shared shape
        FDB    spr_shape_E572           ; E581
        FCB    $8F,$AA,$8F,$AC,$8F,$AE,$8F,$B0,$0F,$A9,$09,$71,$09,$70 ; E583
spr_set_06_pose_4C
        FCB    $27                      ; E591  7 parts, shared shape
        FDB    spr_shape_E5A2           ; E592
        FCB    $8F,$AA,$8F,$B2,$8F,$AE,$0F,$B0,$8F,$B4,$09,$77,$09,$76 ; E594

* Shape of 7 parts (dx, dy), used by 2 poses.
spr_shape_E5A2
        FCB    $F8,$40,$F8,$20,$08,$50,$08,$38,$08,$20,$F8,$08,$08,$08 ; E5A2
spr_set_06_pose_4D
        FCB    $27                      ; E5B0  7 parts, shared shape
        FDB    spr_shape_E5A2           ; E5B1
        FCB    $8F,$A0,$8F,$B6,$8F,$A4,$0F,$A6,$8F,$B8,$09,$7D,$09,$7C ; E5B3
spr_set_06_pose_4E
        FCB    $27                      ; E5C1  7 parts, shared shape
        FDB    spr_shape_E5D2           ; E5C2
        FCB    $8F,$86,$8F,$88,$0F,$8E,$8F,$8A,$8F,$8C,$09,$47,$09,$46 ; E5C4

* Shape of 7 parts (dx, dy), used by 2 poses.
spr_shape_E5D2
        FCB    $F8,$50,$F8,$30,$F8,$18,$08,$40,$08,$20,$F8,$08,$08,$08 ; E5D2
spr_set_06_pose_4F
        FCB    $27                      ; E5E0  7 parts, shared shape
        FDB    spr_shape_E5F1           ; E5E1
        FCB    $8F,$86,$0F,$88,$8F,$98,$8F,$8A,$8F,$9A,$09,$57,$09,$56 ; E5E3

* Shape of 7 parts (dx, dy), used by 2 poses.
spr_shape_E5F1
        FCB    $F8,$50,$F8,$38,$F8,$20,$08,$40,$08,$20,$F8,$08,$08,$08 ; E5F1
spr_set_06_pose_50
        FCB    $27                      ; E5FF  7 parts, shared shape
        FDB    spr_shape_E5D2           ; E600
        FCB    $8F,$90,$8F,$92,$0F,$8F,$8F,$94,$8F,$96,$09,$51,$09,$50 ; E602
spr_set_06_pose_51
        FCB    $27                      ; E610  7 parts, shared shape
        FDB    spr_shape_E5F1           ; E611
        FCB    $8F,$90,$0F,$92,$8F,$9C,$8F,$94,$8F,$9E,$09,$5D,$09,$5C ; E613
spr_set_06_pose_52
        FCB    $05                      ; E621  5 parts
        FCB    $CA,$0E,$10,$40          ; E622
        FCB    $C8,$9A,$10,$20          ; E626
        FCB    $48,$A0,$10,$08          ; E62A
        FCB    $C8,$9C,$00,$30          ; E62E
        FCB    $C8,$9E,$00,$10          ; E632

* Pose table of set 08, 22: 106 poses, 00-69.
spr_set_08
        FDB    spr_set_08_pose_00       ; E636  pose 00
        FDB    spr_set_08_pose_01       ; E638
        FDB    spr_set_08_pose_02       ; E63A
        FDB    spr_set_08_pose_03       ; E63C
        FDB    spr_set_08_pose_04       ; E63E
        FDB    spr_set_08_pose_05       ; E640
        FDB    spr_set_08_pose_06       ; E642
        FDB    spr_set_08_pose_07       ; E644
        FDB    spr_set_08_pose_08       ; E646  pose 08
        FDB    spr_set_08_pose_09       ; E648
        FDB    spr_set_08_pose_0A       ; E64A
        FDB    spr_set_08_pose_0B       ; E64C
        FDB    spr_set_08_pose_0C       ; E64E
        FDB    spr_set_08_pose_0D       ; E650
        FDB    spr_set_08_pose_0E       ; E652
        FDB    spr_set_08_pose_0F       ; E654
        FDB    spr_set_08_pose_10       ; E656  pose 10
        FDB    spr_set_08_pose_11       ; E658
        FDB    spr_set_08_pose_12       ; E65A
        FDB    spr_set_08_pose_13       ; E65C
        FDB    spr_set_08_pose_14       ; E65E
        FDB    spr_set_08_pose_15       ; E660
        FDB    spr_set_08_pose_16       ; E662
        FDB    spr_set_08_pose_17       ; E664
        FDB    spr_set_08_pose_18       ; E666  pose 18
        FDB    spr_set_08_pose_19       ; E668
        FDB    spr_set_08_pose_1A       ; E66A
        FDB    spr_set_08_pose_1A       ; E66C
        FDB    spr_set_08_pose_1A       ; E66E
        FDB    spr_set_08_pose_1A       ; E670
        FDB    spr_set_08_pose_1A       ; E672
        FDB    spr_set_08_pose_1A       ; E674
        FDB    spr_set_08_pose_1A       ; E676  pose 20
        FDB    spr_set_08_pose_1A       ; E678
        FDB    spr_set_08_pose_1A       ; E67A
        FDB    spr_set_08_pose_23       ; E67C
        FDB    spr_set_08_pose_24       ; E67E
        FDB    spr_set_08_pose_25       ; E680
        FDB    spr_set_08_pose_26       ; E682
        FDB    spr_set_08_pose_27       ; E684
        FDB    spr_set_08_pose_27       ; E686  pose 28
        FDB    spr_set_08_pose_27       ; E688
        FDB    spr_set_08_pose_27       ; E68A
        FDB    spr_set_08_pose_27       ; E68C
        FDB    spr_set_08_pose_27       ; E68E
        FDB    spr_set_08_pose_2D       ; E690
        FDB    spr_set_08_pose_2E       ; E692
        FDB    spr_set_08_pose_2F       ; E694
        FDB    spr_set_08_pose_30       ; E696  pose 30
        FDB    spr_set_08_pose_31       ; E698
        FDB    spr_set_08_pose_32       ; E69A
        FDB    spr_set_08_pose_33       ; E69C
        FDB    spr_set_08_pose_34       ; E69E
        FDB    spr_set_08_pose_34       ; E6A0
        FDB    spr_shape_E8DF           ; E6A2
        FDB    spr_shape_E8DF           ; E6A4
        FDB    spr_shape_E8DF           ; E6A6  pose 38
        FDB    spr_shape_E8DF           ; E6A8
        FDB    spr_shape_E8DF           ; E6AA
        FDB    spr_shape_E8DF           ; E6AC
        FDB    spr_shape_E8DF           ; E6AE
        FDB    spr_shape_E8DF           ; E6B0
        FDB    spr_shape_E8DF           ; E6B2
        FDB    spr_set_08_pose_3F       ; E6B4
        FDB    spr_set_08_pose_3F       ; E6B6  pose 40
        FDB    spr_set_08_pose_3F       ; E6B8
        FDB    spr_set_08_pose_3F       ; E6BA
        FDB    spr_set_08_pose_3F       ; E6BC
        FDB    spr_set_08_pose_44       ; E6BE
        FDB    spr_set_08_pose_45       ; E6C0
        FDB    spr_set_08_pose_46       ; E6C2
        FDB    spr_set_08_pose_47       ; E6C4
        FDB    spr_set_08_pose_47       ; E6C6  pose 48
        FDB    spr_set_08_pose_47       ; E6C8
        FDB    spr_set_08_pose_47       ; E6CA
        FDB    spr_set_08_pose_47       ; E6CC
        FDB    spr_set_08_pose_47       ; E6CE
        FDB    spr_set_08_pose_47       ; E6D0
        FDB    spr_set_08_pose_47       ; E6D2
        FDB    spr_set_08_pose_47       ; E6D4
        FDB    spr_set_08_pose_47       ; E6D6  pose 50
        FDB    spr_set_08_pose_47       ; E6D8
        FDB    spr_set_08_pose_47       ; E6DA
        FDB    spr_set_08_pose_47       ; E6DC
        FDB    spr_set_08_pose_54       ; E6DE
        FDB    spr_set_08_pose_55       ; E6E0
        FDB    spr_set_08_pose_56       ; E6E2
        FDB    spr_set_08_pose_57       ; E6E4
        FDB    spr_set_08_pose_58       ; E6E6  pose 58
        FDB    spr_set_08_pose_59       ; E6E8
        FDB    spr_set_08_pose_5A       ; E6EA
        FDB    spr_set_08_pose_5B       ; E6EC
        FDB    spr_set_08_pose_5C       ; E6EE
        FDB    spr_set_08_pose_5D       ; E6F0
        FDB    spr_set_08_pose_5E       ; E6F2
        FDB    spr_set_08_pose_5F       ; E6F4
        FDB    spr_set_08_pose_60       ; E6F6  pose 60
        FDB    spr_set_08_pose_61       ; E6F8
        FDB    spr_set_08_pose_62       ; E6FA
        FDB    spr_set_08_pose_63       ; E6FC
        FDB    spr_set_08_pose_64       ; E6FE
        FDB    spr_set_08_pose_65       ; E700
        FDB    spr_set_08_pose_66       ; E702
        FDB    spr_set_08_pose_67       ; E704
        FDB    spr_set_08_pose_68       ; E706  pose 68
        FDB    spr_set_08_pose_69       ; E708
spr_set_08_pose_04
        FCB    $C4,$87,$00              ; E70A  4 parts, common attribute, tiles count up

* Shape of 4 parts (dx, dy), used by 14 poses; these are the coordinates of the record before.
spr_shape_E70D
        FCB    $F8,$30,$F8,$10,$08,$30,$08,$10 ; E70D
spr_set_08_pose_05
        FCB    $A4,$87                  ; E715  4 parts, common attribute, shared shape
        FDB    spr_shape_E70D           ; E717
        FCB    $00,$10,$04,$12          ; E719
spr_set_08_pose_06
        FCB    $E4,$87,$08              ; E71D  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_E70D           ; E720
spr_set_08_pose_07
        FCB    $24                      ; E722  4 parts, shared shape
        FDB    spr_shape_E70D           ; E723
        FCB    $87,$08,$87,$14,$87,$0C,$87,$16 ; E725
spr_set_08_pose_00
        FCB    $E4,$87,$18              ; E72D  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_E70D           ; E730
spr_set_08_pose_01
        FCB    $24                      ; E732  4 parts, shared shape
        FDB    spr_shape_E70D           ; E733
        FCB    $87,$18,$87,$28,$87,$1C,$87,$2A ; E735
spr_set_08_pose_02
        FCB    $E4,$87,$20              ; E73D  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_E70D           ; E740
spr_set_08_pose_03
        FCB    $24                      ; E742  4 parts, shared shape
        FDB    spr_shape_E70D           ; E743
        FCB    $87,$20,$87,$2C,$87,$24,$87,$2E ; E745
spr_set_08_pose_08
        FCB    $04                      ; E74D  4 parts
        FCB    $86,$A4,$F8,$30          ; E74E
        FCB    $86,$A6,$F8,$10          ; E752
        FCB    $06,$A3,$08,$28          ; E756
        FCB    $86,$A8,$08,$10          ; E75A
spr_set_08_pose_09
        FCB    $C4,$86,$A6              ; E75E  4 parts, common attribute, tiles count up
        FCB    $F8,$10,$08,$10,$F8,$30,$08,$30 ; E761
spr_set_08_pose_0A
        FCB    $05                      ; E769  5 parts
        FCB    $86,$AE,$E8,$20          ; E76A
        FCB    $86,$B0,$F8,$20          ; E76E
        FCB    $06,$B4,$F8,$08          ; E772
        FCB    $86,$B2,$08,$20          ; E776
        FCB    $06,$B5,$08,$08          ; E77A
spr_set_08_pose_0B
        FCB    $C3,$86,$B6              ; E77E  3 parts, common attribute, tiles count up
        FCB    $D8,$10,$E8,$10,$F8,$10  ; E781
spr_set_08_pose_0C
        FCB    $24                      ; E787  4 parts, shared shape
        FDB    spr_shape_E792           ; E788
        FCB    $06,$C9,$86,$CA,$86,$CC,$86,$CE ; E78A

* Shape of 4 parts (dx, dy), used by 2 poses.
spr_shape_E792
        FCB    $F8,$28,$F8,$10,$08,$30,$08,$10 ; E792
spr_set_08_pose_0D
        FCB    $C3,$86,$D0              ; E79A  3 parts, common attribute, tiles count up
        FCB    $08,$10,$18,$10,$28,$10  ; E79D
spr_set_08_pose_0E
        FCB    $C3,$C6,$BC              ; E7A3  3 parts, common attribute, tiles count up
        FCB    $18,$08,$08,$08,$F8,$08  ; E7A6
spr_set_08_pose_0F
        FCB    $24                      ; E7AC  4 parts, shared shape
        FDB    spr_shape_E792           ; E7AD
        FCB    $06,$C8,$86,$C2,$86,$C4,$86,$C6 ; E7AF
spr_set_08_pose_10
        FCB    $03                      ; E7B7  3 parts
        FCB    $86,$D6,$F8,$10          ; E7B8
        FCB    $86,$D8,$08,$20          ; E7BC
        FCB    $06,$DA,$08,$08          ; E7C0
spr_set_08_pose_11
        FCB    $E4,$86,$92              ; E7C4  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_E70D           ; E7C7
spr_set_08_pose_12
        FCB    $E4,$86,$9A              ; E7C9  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_E70D           ; E7CC
spr_set_08_pose_13
        FCB    $05                      ; E7CE  5 parts
        FCB    $06,$71,$F8,$28          ; E7CF
        FCB    $86,$72,$F8,$10          ; E7D3
        FCB    $86,$74,$08,$30          ; E7D7
        FCB    $86,$76,$08,$10          ; E7DB
        FCB    $86,$78,$18,$30          ; E7DF
spr_set_08_pose_14
        FCB    $E4,$86,$7A              ; E7E3  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_E70D           ; E7E6
spr_set_08_pose_15
        FCB    $E4,$86,$82              ; E7E8  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_E70D           ; E7EB
spr_set_08_pose_16
        FCB    $05                      ; E7ED  5 parts
        FCB    $06,$A2,$F8,$28          ; E7EE
        FCB    $86,$8A,$F8,$10          ; E7F2
        FCB    $86,$8C,$08,$30          ; E7F6
        FCB    $86,$8E,$08,$10          ; E7FA
        FCB    $86,$90,$18,$30          ; E7FE
spr_set_08_pose_17
        FCB    $E4,$86,$E4              ; E802  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_E70D           ; E805
spr_set_08_pose_18
        FCB    $05                      ; E807  5 parts
        FCB    $86,$EC,$F8,$20          ; E808
        FCB    $06,$F0,$F8,$08          ; E80C
        FCB    $86,$EE,$08,$20          ; E810
        FCB    $06,$F1,$08,$08          ; E814
        FCB    $06,$F9,$18,$28          ; E818
spr_set_08_pose_19
        FCB    $05                      ; E81C  5 parts
        FCB    $86,$F2,$F8,$20          ; E81D
        FCB    $06,$F6,$F8,$08          ; E821
        FCB    $86,$F4,$08,$20          ; E825
        FCB    $06,$F7,$08,$08          ; E829
        FCB    $06,$F8,$18,$18          ; E82D
spr_set_08_pose_1A
        FCB    $24                      ; E831  4 parts, shared shape; also pose 1B 1C 1D 1E 1F 20 21 22
        FDB    spr_shape_E83C           ; E832
        FCB    $87,$76,$87,$78,$87,$7A,$07,$75 ; E834

* Shape of 4 parts (dx, dy), used by 3 poses.
spr_shape_E83C
        FCB    $F8,$30,$F8,$10,$08,$30,$08,$18 ; E83C
spr_set_08_pose_23
        FCB    $E4,$87,$7C              ; E844  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_E70D           ; E847
spr_set_08_pose_24
        FCB    $E4,$87,$84              ; E849  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_E70D           ; E84C
spr_set_08_pose_25
        FCB    $24                      ; E84E  4 parts, shared shape
        FDB    spr_shape_E83C           ; E84F
        FCB    $87,$8C,$87,$8E,$87,$90,$07,$92 ; E851
spr_set_08_pose_26
        FCB    $24                      ; E859  4 parts, shared shape
        FDB    spr_shape_E83C           ; E85A
        FCB    $87,$94,$87,$96,$87,$98,$07,$93 ; E85C
spr_set_08_pose_27
        FCB    $C4,$C7,$D8              ; E864  4 parts, common attribute, tiles count up; also pose 28 29 2A 2B 2C

* Shape of 4 parts (dx, dy), used by 1 pose; these are the coordinates of the record before.
spr_shape_E867
        FCB    $08,$30,$08,$10,$F8,$30,$F8,$10 ; E867
spr_set_08_pose_2D
        FCB    $E4,$C7,$E0              ; E86F  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_E867           ; E872
spr_set_08_pose_2E
        FCB    $C5,$C7,$E8              ; E874  5 parts, common attribute, tiles count up
        FCB    $18,$20,$08,$30,$08,$10,$F8,$30,$F8,$10 ; E877
spr_set_08_pose_2F
        FCB    $04                      ; E881  4 parts
        FCB    $C7,$BA,$08,$30          ; E882
        FCB    $C7,$9A,$10,$10          ; E886
        FCB    $C7,$BC,$F8,$30          ; E88A
        FCB    $C7,$9E,$00,$10          ; E88E
spr_set_08_pose_30
        FCB    $05                      ; E892  5 parts
        FCB    $47,$A9,$10,$28          ; E893
        FCB    $C7,$9A,$10,$10          ; E897
        FCB    $C7,$9C,$00,$30          ; E89B
        FCB    $C7,$9E,$00,$10          ; E89F
        FCB    $C7,$A0,$F0,$30          ; E8A3
spr_set_08_pose_31
        FCB    $04                      ; E8A7  4 parts
        FCB    $C7,$A2,$08,$30          ; E8A8
        FCB    $C7,$A4,$08,$10          ; E8AC
        FCB    $47,$A8,$F8,$28          ; E8B0
        FCB    $C7,$A6,$F8,$10          ; E8B4
spr_set_08_pose_32
        FCB    $C4,$C7,$AA              ; E8B8  4 parts, common attribute, tiles count up
        FCB    $10,$30,$10,$10,$00,$30,$00,$10 ; E8BB
spr_set_08_pose_33
        FCB    $C4,$C7,$B2              ; E8C3  4 parts, common attribute, tiles count up
        FCB    $10,$30,$10,$10,$00,$30,$00,$10 ; E8C6
spr_set_08_pose_34
        FCB    $04                      ; E8CE  4 parts; also pose 35
        FCB    $88,$22,$00,$30          ; E8CF
        FCB    $88,$24,$00,$10          ; E8D3
        FCB    $88,$26,$10,$20          ; E8D7
        FCB    $08,$28,$10,$08          ; E8DB

* Pose table entries 36 37 38 39 3A 3B 3C 3D 3E of set 08 and 22 point here. By the bytes this is a shape of 4 parts (dx, dy),
* not a pose record; drawn as a pose it would give 24 parts of garbage. Never drawn in 16 recordings of play.
spr_shape_E8DF
        FCB    $F8,$10,$F8,$F8,$08,$10,$08,$F8 ; E8DF
spr_set_08_pose_3F
        FCB    $07                      ; E8E7  7 parts; also pose 40 41 42 43
        FCB    $12,$7E,$E8,$18          ; E8E8
        FCB    $07,$C4,$F8,$28          ; E8EC
        FCB    $87,$BE,$F8,$10          ; E8F0
        FCB    $87,$C0,$08,$30          ; E8F4
        FCB    $87,$C2,$08,$10          ; E8F8
        FCB    $1F,$F8,$F8,$18          ; E8FC
        FCB    $1F,$F9,$08,$18          ; E900
spr_set_08_pose_44
        FCB    $07                      ; E904  7 parts
        FCB    $07,$C5,$F8,$28          ; E905
        FCB    $87,$C6,$F8,$10          ; E909
        FCB    $87,$C8,$08,$30          ; E90D
        FCB    $87,$CA,$08,$10          ; E911
        FCB    $1F,$FB,$0A,$18          ; E915
        FCB    $1F,$FA,$08,$28          ; E919
        FCB    $1F,$FC,$FA,$18          ; E91D
spr_set_08_pose_45
        FCB    $07                      ; E921  7 parts
        FCB    $87,$CC,$F8,$30          ; E922
        FCB    $87,$CE,$F8,$10          ; E926
        FCB    $87,$D0,$08,$30          ; E92A
        FCB    $87,$D2,$08,$10          ; E92E
        FCB    $12,$9E,$18,$28          ; E932
        FCB    $12,$BD,$28,$28          ; E936
        FCB    $1F,$FD,$18,$28          ; E93A
spr_set_08_pose_46
        FCB    $06                      ; E93E  6 parts
        FCB    $12,$98,$E8,$28          ; E93F
        FCB    $87,$D4,$F8,$30          ; E943
        FCB    $87,$CE,$F8,$10          ; E947
        FCB    $87,$D6,$08,$30          ; E94B
        FCB    $87,$D2,$08,$10          ; E94F
        FCB    $1F,$FE,$F8,$28          ; E953
spr_set_08_pose_47
        FCB    $08                      ; E957  8 parts; also pose 48 49 4A 4B 4C 4D 4E 4F 50 51 52 53
        FCB    $91,$7A,$F8,$20          ; E958
        FCB    $11,$87,$F8,$08          ; E95C
        FCB    $91,$7C,$08,$30          ; E960
        FCB    $91,$7E,$08,$10          ; E964
        FCB    $07,$35,$08,$28          ; E968
        FCB    $87,$30,$18,$20          ; E96C
        FCB    $87,$32,$28,$20          ; E970
        FCB    $07,$34,$28,$08          ; E974
spr_set_08_pose_54
        FCB    $07                      ; E978  7 parts
        FCB    $91,$80,$F8,$20          ; E979
        FCB    $11,$86,$F8,$08          ; E97D
        FCB    $91,$82,$08,$30          ; E981
        FCB    $91,$84,$08,$10          ; E985
        FCB    $87,$36,$18,$20          ; E989
        FCB    $87,$38,$28,$20          ; E98D
        FCB    $07,$3A,$28,$08          ; E991
spr_set_08_pose_55
        FCB    $07                      ; E995  7 parts
        FCB    $91,$88,$08,$30          ; E996
        FCB    $91,$8A,$08,$10          ; E99A
        FCB    $91,$8C,$18,$30          ; E99E
        FCB    $11,$93,$18,$18          ; E9A2
        FCB    $07,$3B,$18,$28          ; E9A6
        FCB    $87,$3C,$28,$20          ; E9AA
        FCB    $07,$3E,$28,$08          ; E9AE
spr_set_08_pose_56
        FCB    $08                      ; E9B2  8 parts
        FCB    $91,$9C,$00,$30          ; E9B3
        FCB    $91,$9E,$00,$10          ; E9B7
        FCB    $91,$A0,$10,$20          ; E9BB
        FCB    $11,$A2,$10,$08          ; E9BF
        FCB    $87,$40,$08,$30          ; E9C3
        FCB    $87,$42,$08,$10          ; E9C7
        FCB    $07,$3F,$18,$28          ; E9CB
        FCB    $87,$44,$18,$10          ; E9CF
spr_set_08_pose_57
        FCB    $08                      ; E9D3  8 parts
        FCB    $91,$A4,$EB,$20          ; E9D4
        FCB    $91,$A6,$FB,$20          ; E9D8
        FCB    $11,$AC,$FB,$08          ; E9DC
        FCB    $91,$A8,$0B,$20          ; E9E0
        FCB    $91,$AA,$1B,$20          ; E9E4
        FCB    $87,$46,$EC,$2F          ; E9E8
        FCB    $87,$48,$FC,$2F          ; E9EC
        FCB    $87,$4A,$0C,$2F          ; E9F0
spr_set_08_pose_58
        FCB    $06                      ; E9F4  6 parts
        FCB    $C7,$4C,$10,$30          ; E9F5
        FCB    $C7,$4E,$10,$10          ; E9F9
        FCB    $C7,$50,$00,$20          ; E9FD
        FCB    $51,$E3,$10,$28          ; EA01
        FCB    $D1,$CA,$00,$30          ; EA05
        FCB    $D1,$CC,$00,$10          ; EA09
spr_set_08_pose_59
        FCB    $27                      ; EA0D  7 parts, shared shape
        FDB    spr_shape_EA1E           ; EA0E
        FCB    $51,$E2,$D1,$DE,$D1,$E0,$C7,$5E,$C7,$60,$C7,$62,$C7,$64 ; EA10

* Shape of 7 parts (dx, dy), used by 4 poses.
spr_shape_EA1E
        FCB    $10,$28,$00,$30,$00,$10,$10,$30,$10,$10,$00,$30,$00,$10 ; EA1E
spr_set_08_pose_5A
        FCB    $06                      ; EA2C  6 parts
        FCB    $47,$6A,$10,$28          ; EA2D
        FCB    $C7,$52,$00,$30          ; EA31
        FCB    $C7,$54,$00,$10          ; EA35
        FCB    $D1,$C4,$10,$30          ; EA39
        FCB    $D1,$C6,$10,$10          ; EA3D
        FCB    $D1,$C8,$00,$20          ; EA41
spr_set_08_pose_5B
        FCB    $27                      ; EA45  7 parts, shared shape
        FDB    spr_shape_EA1E           ; EA46
        FCB    $47,$6B,$C7,$66,$C7,$68,$D1,$D6,$D1,$D8,$D1,$DA,$D1,$DC ; EA48
spr_set_08_pose_5C
        FCB    $27                      ; EA56  7 parts, shared shape
        FDB    spr_shape_EA1E           ; EA57
        FCB    $51,$E2,$D1,$DE,$D1,$E0,$C7,$56,$C7,$60,$C7,$58,$C7,$64 ; EA59
spr_set_08_pose_5D
        FCB    $27                      ; EA67  7 parts, shared shape
        FDB    spr_shape_EA1E           ; EA68
        FCB    $51,$E2,$D1,$DE,$D1,$E0,$C7,$5A,$C7,$60,$C7,$5C,$C7,$64 ; EA6A
spr_set_08_pose_5E
        FCB    $08                      ; EA78  8 parts
        FCB    $51,$E2,$10,$28          ; EA79
        FCB    $D1,$DE,$00,$30          ; EA7D
        FCB    $D1,$E0,$00,$10          ; EA81
        FCB    $47,$74,$20,$18          ; EA85
        FCB    $C7,$6C,$10,$30          ; EA89
        FCB    $C7,$6E,$10,$10          ; EA8D
        FCB    $C7,$70,$00,$30          ; EA91
        FCB    $C7,$72,$00,$10          ; EA95
spr_set_08_pose_5F
        FCB    $09                      ; EA99  9 parts
        FCB    $47,$6B,$10,$28          ; EA9A
        FCB    $C7,$66,$00,$30          ; EA9E
        FCB    $C7,$68,$00,$10          ; EAA2
        FCB    $D2,$5C,$10,$40          ; EAA6
        FCB    $52,$61,$10,$28          ; EAAA
        FCB    $D1,$D8,$10,$10          ; EAAE
        FCB    $D2,$5E,$00,$40          ; EAB2
        FCB    $52,$60,$00,$28          ; EAB6
        FCB    $D1,$DC,$00,$10          ; EABA
spr_set_08_pose_60
        FCB    $06                      ; EABE  6 parts
        FCB    $46,$DB,$10,$18          ; EABF
        FCB    $C6,$DC,$00,$30          ; EAC3
        FCB    $C6,$DE,$00,$10          ; EAC7
        FCB    $D2,$62,$10,$30          ; EACB
        FCB    $D2,$66,$00,$30          ; EACF
        FCB    $D2,$64,$08,$10          ; EAD3
spr_set_08_pose_61
        FCB    $06                      ; EAD7  6 parts
        FCB    $C6,$E0,$00,$30          ; EAD8
        FCB    $C6,$E2,$00,$10          ; EADC
        FCB    $D2,$68,$10,$20          ; EAE0
        FCB    $52,$6D,$10,$08          ; EAE4
        FCB    $D2,$6A,$00,$20          ; EAE8
        FCB    $52,$6C,$00,$08          ; EAEC
spr_set_08_pose_62
        FCB    $27                      ; EAF0  7 parts, shared shape
        FDB    spr_shape_EB01           ; EAF1
        FCB    $47,$6B,$C7,$66,$C7,$68,$D1,$E4,$D1,$E8,$D1,$E6,$D1,$EA ; EAF3

* Shape of 7 parts (dx, dy), used by 3 poses.
spr_shape_EB01
        FCB    $10,$28,$00,$30,$00,$10,$10,$30,$00,$30,$10,$10,$00,$10 ; EB01
spr_set_08_pose_63
        FCB    $07                      ; EB0F  7 parts
        FCB    $47,$6B,$10,$28          ; EB10
        FCB    $C7,$66,$00,$30          ; EB14
        FCB    $C7,$68,$00,$10          ; EB18
        FCB    $D1,$D6,$10,$30          ; EB1C
        FCB    $D1,$DA,$00,$30          ; EB20
        FCB    $D1,$EC,$1A,$20          ; EB24
        FCB    $D1,$EE,$0A,$10          ; EB28
spr_set_08_pose_64
        FCB    $27                      ; EB2C  7 parts, shared shape
        FDB    spr_shape_EB01           ; EB2D
        FCB    $47,$6B,$C7,$66,$C7,$68,$D1,$CE,$D1,$D0,$D1,$D8,$D1,$DC ; EB2F
spr_set_08_pose_65
        FCB    $27                      ; EB3D  7 parts, shared shape
        FDB    spr_shape_EB01           ; EB3E
        FCB    $47,$6B,$C7,$66,$C7,$68,$D1,$D2,$D1,$D4,$D1,$D8,$D1,$DC ; EB40
spr_set_08_pose_66
        FCB    $08                      ; EB4E  8 parts
        FCB    $47,$6B,$10,$28          ; EB4F
        FCB    $C7,$66,$00,$30          ; EB53
        FCB    $C7,$68,$00,$10          ; EB57
        FCB    $51,$C3,$20,$18          ; EB5B
        FCB    $D1,$F0,$10,$30          ; EB5F
        FCB    $D1,$F2,$10,$10          ; EB63
        FCB    $D1,$F4,$00,$30          ; EB67
        FCB    $D1,$F6,$00,$10          ; EB6B
spr_set_08_pose_67
        FCB    $05                      ; EB6F  5 parts
        FCB    $03,$ED,$F8,$20          ; EB70
        FCB    $83,$EE,$F8,$08          ; EB74
        FCB    $83,$F0,$08,$18          ; EB78
        FCB    $83,$F2,$08,$F8          ; EB7C
        FCB    $03,$F4,$08,$E0          ; EB80
spr_set_08_pose_68
        FCB    $07                      ; EB84  7 parts
        FCB    $C6,$C4,$18,$30          ; EB85
        FCB    $C6,$C6,$18,$10          ; EB89
        FCB    $46,$C8,$28,$28          ; EB8D
        FCB    $C6,$C2,$28,$10          ; EB91
        FCB    $9B,$28,$08,$30          ; EB95
        FCB    $9B,$2A,$08,$10          ; EB99
        FCB    $9B,$2C,$18,$30          ; EB9D
spr_set_08_pose_69
        FCB    $09                      ; EBA1  9 parts
        FCB    $C6,$C4,$18,$30          ; EBA2
        FCB    $C6,$C6,$18,$10          ; EBA6
        FCB    $46,$C8,$28,$28          ; EBAA
        FCB    $C6,$C2,$28,$10          ; EBAE
        FCB    $9B,$2E,$F8,$20          ; EBB2
        FCB    $1B,$36,$F8,$08          ; EBB6
        FCB    $9B,$30,$08,$30          ; EBBA
        FCB    $9B,$32,$08,$10          ; EBBE
        FCB    $9B,$34,$18,$30          ; EBC2

* Pose table of set 09, 23: 106 poses, 00-69.
spr_set_09
        FDB    spr_set_09_pose_00       ; EBC6  pose 00
        FDB    spr_set_09_pose_01       ; EBC8
        FDB    spr_set_09_pose_02       ; EBCA
        FDB    spr_set_09_pose_03       ; EBCC
        FDB    spr_set_09_pose_04       ; EBCE
        FDB    spr_set_09_pose_05       ; EBD0
        FDB    spr_set_09_pose_06       ; EBD2
        FDB    spr_set_09_pose_07       ; EBD4
        FDB    spr_set_09_pose_08       ; EBD6  pose 08
        FDB    spr_set_09_pose_09       ; EBD8
        FDB    spr_set_09_pose_0A       ; EBDA
        FDB    spr_set_09_pose_0B       ; EBDC
        FDB    spr_set_09_pose_0C       ; EBDE
        FDB    spr_set_09_pose_0D       ; EBE0
        FDB    spr_set_09_pose_0E       ; EBE2
        FDB    spr_set_09_pose_0F       ; EBE4
        FDB    spr_set_09_pose_10       ; EBE6  pose 10
        FDB    spr_set_09_pose_11       ; EBE8
        FDB    spr_set_09_pose_12       ; EBEA
        FDB    spr_set_09_pose_13       ; EBEC
        FDB    spr_set_09_pose_14       ; EBEE
        FDB    spr_set_09_pose_15       ; EBF0
        FDB    spr_set_09_pose_16       ; EBF2
        FDB    spr_set_09_pose_17       ; EBF4
        FDB    spr_set_09_pose_18       ; EBF6  pose 18
        FDB    spr_set_09_pose_19       ; EBF8
        FDB    spr_set_09_pose_1A       ; EBFA
        FDB    spr_set_09_pose_1A       ; EBFC
        FDB    spr_set_09_pose_1A       ; EBFE
        FDB    spr_set_09_pose_1A       ; EC00
        FDB    spr_set_09_pose_1A       ; EC02
        FDB    spr_set_09_pose_1A       ; EC04
        FDB    spr_set_09_pose_1A       ; EC06  pose 20
        FDB    spr_set_09_pose_1A       ; EC08
        FDB    spr_set_09_pose_1A       ; EC0A
        FDB    spr_set_09_pose_23       ; EC0C
        FDB    spr_set_09_pose_24       ; EC0E
        FDB    spr_set_09_pose_25       ; EC10
        FDB    spr_set_09_pose_26       ; EC12
        FDB    spr_set_09_pose_27       ; EC14
        FDB    spr_set_09_pose_27       ; EC16  pose 28
        FDB    spr_set_09_pose_27       ; EC18
        FDB    spr_set_09_pose_27       ; EC1A
        FDB    spr_set_09_pose_27       ; EC1C
        FDB    spr_set_09_pose_27       ; EC1E
        FDB    spr_set_09_pose_27       ; EC20
        FDB    spr_set_09_pose_27       ; EC22
        FDB    spr_set_09_pose_27       ; EC24
        FDB    spr_set_09_pose_30       ; EC26  pose 30
        FDB    spr_set_09_pose_31       ; EC28
        FDB    spr_set_09_pose_32       ; EC2A
        FDB    spr_set_09_pose_33       ; EC2C
        FDB    spr_set_09_pose_34       ; EC2E
        FDB    spr_set_09_pose_34       ; EC30
        FDB    spr_shape_EE26           ; EC32
        FDB    spr_shape_EE26           ; EC34
        FDB    spr_shape_EE26           ; EC36  pose 38
        FDB    spr_shape_EE26           ; EC38
        FDB    spr_shape_EE26           ; EC3A
        FDB    spr_shape_EE26           ; EC3C
        FDB    spr_shape_EE26           ; EC3E
        FDB    spr_shape_EE26           ; EC40
        FDB    spr_shape_EE26           ; EC42
        FDB    spr_shape_EE2E           ; EC44
        FDB    spr_shape_EE2E           ; EC46  pose 40
        FDB    spr_set_09_pose_41       ; EC48
        FDB    spr_set_09_pose_41       ; EC4A
        FDB    spr_set_09_pose_41       ; EC4C
        FDB    spr_set_09_pose_44       ; EC4E
        FDB    spr_set_09_pose_45       ; EC50
        FDB    spr_set_09_pose_46       ; EC52
        FDB    spr_set_09_pose_47       ; EC54
        FDB    spr_set_09_pose_48       ; EC56  pose 48
        FDB    spr_set_09_pose_49       ; EC58
        FDB    spr_set_09_pose_4A       ; EC5A
        FDB    spr_set_09_pose_4B       ; EC5C
        FDB    spr_set_09_pose_4C       ; EC5E
        FDB    spr_set_09_pose_4D       ; EC60
        FDB    spr_set_09_pose_4E       ; EC62
        FDB    spr_set_09_pose_4F       ; EC64
        FDB    spr_set_09_pose_50       ; EC66  pose 50
        FDB    spr_set_09_pose_51       ; EC68
        FDB    spr_set_09_pose_52       ; EC6A
        FDB    spr_set_09_pose_53       ; EC6C
        FDB    spr_set_09_pose_54       ; EC6E
        FDB    spr_set_09_pose_55       ; EC70
        FDB    spr_set_09_pose_56       ; EC72
        FDB    spr_set_09_pose_57       ; EC74
        FDB    spr_set_09_pose_58       ; EC76  pose 58
        FDB    spr_set_09_pose_59       ; EC78
        FDB    spr_set_09_pose_5A       ; EC7A
        FDB    spr_set_09_pose_5B       ; EC7C
        FDB    spr_set_09_pose_5C       ; EC7E
        FDB    spr_set_09_pose_5D       ; EC80
        FDB    spr_set_09_pose_5E       ; EC82
        FDB    spr_set_09_pose_5F       ; EC84
        FDB    spr_set_09_pose_60       ; EC86  pose 60
        FDB    spr_set_09_pose_61       ; EC88
        FDB    spr_set_09_pose_62       ; EC8A
        FDB    spr_set_09_pose_63       ; EC8C
        FDB    spr_set_09_pose_64       ; EC8E
        FDB    spr_set_09_pose_65       ; EC90
        FDB    spr_set_09_pose_66       ; EC92
        FDB    spr_set_09_pose_67       ; EC94
        FDB    spr_set_09_pose_67       ; EC96  pose 68
        FDB    spr_set_09_pose_69       ; EC98
spr_set_09_pose_04
        FCB    $C4,$85,$BA              ; EC9A  4 parts, common attribute, tiles count up

* Shape of 4 parts (dx, dy), used by 9 poses; these are the coordinates of the record before.
spr_shape_EC9D
        FCB    $F8,$30,$F8,$10,$08,$30,$08,$10 ; EC9D
spr_set_09_pose_05
        FCB    $24                      ; ECA5  4 parts, shared shape
        FDB    spr_shape_EC9D           ; ECA6
        FCB    $85,$BA,$85,$C2,$85,$BE,$85,$C4 ; ECA8
spr_set_09_pose_06
        FCB    $E4,$85,$D2              ; ECB0  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_EC9D           ; ECB3
spr_set_09_pose_07
        FCB    $24                      ; ECB5  4 parts, shared shape
        FDB    spr_shape_EC9D           ; ECB6
        FCB    $85,$D2,$85,$DA,$85,$D6,$85,$DC ; ECB8
spr_set_09_pose_00
        FCB    $E4,$85,$C6              ; ECC0  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_EC9D           ; ECC3
spr_set_09_pose_01
        FCB    $E4,$85,$DE              ; ECC5  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_EC9D           ; ECC8
spr_set_09_pose_02
        FCB    $24                      ; ECCA  4 parts, shared shape
        FDB    spr_shape_EC9D           ; ECCB
        FCB    $85,$DE,$85,$E6,$85,$E2,$85,$E8 ; ECCD
spr_set_09_pose_03
        FCB    $24                      ; ECD5  4 parts, shared shape
        FDB    spr_shape_EC9D           ; ECD6
        FCB    $85,$C6,$85,$CE,$85,$CA,$85,$D0 ; ECD8
spr_set_09_pose_08
        FCB    $E4,$84,$78              ; ECE0  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_EC9D           ; ECE3
spr_set_09_pose_09
        FCB    $04                      ; ECE5  4 parts
        FCB    $84,$80,$F8,$30          ; ECE6
        FCB    $84,$82,$08,$30          ; ECEA
        FCB    $84,$7A,$F8,$10          ; ECEE
        FCB    $84,$7E,$08,$10          ; ECF2
spr_set_09_pose_0A
        FCB    $05                      ; ECF6  5 parts
        FCB    $84,$84,$E8,$20          ; ECF7
        FCB    $84,$86,$F8,$20          ; ECFB
        FCB    $04,$8A,$F8,$08          ; ECFF
        FCB    $84,$88,$08,$20          ; ED03
        FCB    $04,$8B,$08,$08          ; ED07
spr_set_09_pose_0B
        FCB    $C3,$84,$92              ; ED0B  3 parts, common attribute, tiles count up
        FCB    $D8,$10,$E8,$10,$F8,$10  ; ED0E
spr_set_09_pose_0C
        FCB    $24                      ; ED14  4 parts, shared shape
        FDB    spr_shape_ED1F           ; ED15
        FCB    $04,$A4,$84,$9E,$84,$A0,$84,$A2 ; ED17

* Shape of 4 parts (dx, dy), used by 2 poses.
spr_shape_ED1F
        FCB    $F8,$28,$F8,$10,$08,$30,$08,$10 ; ED1F
spr_set_09_pose_0D
        FCB    $C3,$84,$A6              ; ED27  3 parts, common attribute, tiles count up
        FCB    $08,$10,$18,$10,$28,$10  ; ED2A
spr_set_09_pose_0E
        FCB    $C3,$C4,$98              ; ED30  3 parts, common attribute, tiles count up
        FCB    $18,$08,$08,$08,$F8,$08  ; ED33
spr_set_09_pose_0F
        FCB    $24                      ; ED39  4 parts, shared shape
        FDB    spr_shape_ED1F           ; ED3A
        FCB    $04,$B0,$84,$8C,$84,$8E,$84,$90 ; ED3C
spr_set_09_pose_10
        FCB    $03                      ; ED44  3 parts
        FCB    $84,$AC,$F8,$10          ; ED45
        FCB    $04,$A5,$08,$28          ; ED49
        FCB    $84,$AE,$08,$10          ; ED4D
spr_set_09_pose_11
        FCB    $C4,$84,$3E              ; ED51  4 parts, common attribute, tiles count up

* Shape of 4 parts (dx, dy), used by 3 poses; these are the coordinates of the record before.
spr_shape_ED54
        FCB    $F8,$30,$08,$30,$F8,$10,$08,$10 ; ED54
spr_set_09_pose_12
        FCB    $E4,$84,$46              ; ED5C  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_ED54           ; ED5F
spr_set_09_pose_13
        FCB    $25                      ; ED61  5 parts, shared shape
        FDB    spr_shape_ED6E           ; ED62
        FCB    $04,$34,$84,$1C,$84,$1E,$84,$20,$84,$22 ; ED64

* Shape of 5 parts (dx, dy), used by 2 poses.
spr_shape_ED6E
        FCB    $F8,$28,$F8,$10,$08,$30,$08,$10,$18,$30 ; ED6E
spr_set_09_pose_14
        FCB    $E4,$84,$24              ; ED78  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_ED54           ; ED7B
spr_set_09_pose_15
        FCB    $E4,$84,$2C              ; ED7D  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_ED54           ; ED80
spr_set_09_pose_16
        FCB    $25                      ; ED82  5 parts, shared shape
        FDB    spr_shape_ED6E           ; ED83
        FCB    $04,$35,$84,$36,$84,$38,$84,$3A,$84,$3C ; ED85
spr_set_09_pose_17
        FCB    $E4,$84,$B2              ; ED8F  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_EC9D           ; ED92
spr_set_09_pose_18
        FCB    $05                      ; ED94  5 parts
        FCB    $84,$BA,$F8,$20          ; ED95
        FCB    $04,$BE,$F8,$08          ; ED99
        FCB    $84,$BC,$08,$20          ; ED9D
        FCB    $04,$BF,$08,$08          ; EDA1
        FCB    $09,$96,$18,$28          ; EDA5
spr_set_09_pose_19
        FCB    $05                      ; EDA9  5 parts
        FCB    $84,$C0,$F8,$20          ; EDAA
        FCB    $04,$C4,$F8,$08          ; EDAE
        FCB    $84,$C2,$08,$20          ; EDB2
        FCB    $04,$C5,$08,$08          ; EDB6
        FCB    $04,$B1,$18,$18          ; EDBA
spr_set_09_pose_1A
        FCB    $C4,$86,$00              ; EDBE  4 parts, common attribute, tiles count up; also pose 1B 1C 1D 1E 1F 20 21 22

* Shape of 4 parts (dx, dy), used by 4 poses; these are the coordinates of the record before.
spr_shape_EDC1
        FCB    $F8,$30,$F8,$10,$08,$30,$08,$10 ; EDC1
spr_set_09_pose_23
        FCB    $E4,$86,$08              ; EDC9  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_EDC1           ; EDCC
spr_set_09_pose_24
        FCB    $E4,$86,$18              ; EDCE  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_EDC1           ; EDD1
spr_set_09_pose_25
        FCB    $E4,$86,$20              ; EDD3  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_EDC1           ; EDD6
spr_set_09_pose_26
        FCB    $E4,$86,$10              ; EDD8  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_EDC1           ; EDDB
spr_set_09_pose_27
        FCB    $84,$C5                  ; EDDD  4 parts, common attribute; also pose 28 29 2A 2B 2C 2D 2E 2F
        FCB    $B6,$00,$30              ; EDDF
        FCB    $96,$08,$10              ; EDE2
        FCB    $B8,$F0,$30              ; EDE5
        FCB    $9A,$F8,$10              ; EDE8
spr_set_09_pose_30
        FCB    $05                      ; EDEB  5 parts
        FCB    $45,$95,$08,$28          ; EDEC
        FCB    $C5,$96,$08,$10          ; EDF0
        FCB    $C5,$98,$F8,$30          ; EDF4
        FCB    $C5,$9A,$F8,$10          ; EDF8
        FCB    $C5,$9C,$E8,$30          ; EDFC
spr_set_09_pose_31
        FCB    $C4,$C5,$9E              ; EE00  4 parts, common attribute, tiles count up
        FCB    $00,$30,$00,$10,$F0,$30,$F0,$10 ; EE03
spr_set_09_pose_32
        FCB    $C4,$C5,$A6              ; EE0B  4 parts, common attribute, tiles count up

* Shape of 4 parts (dx, dy), used by 1 pose; these are the coordinates of the record before.
spr_shape_EE0E
        FCB    $08,$30,$08,$10,$F8,$30,$F8,$10 ; EE0E
spr_set_09_pose_33
        FCB    $E4,$C5,$AE              ; EE16  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_EE0E           ; EE19
spr_set_09_pose_34
        FCB    $C4,$81,$F8              ; EE1B  4 parts, common attribute, tiles count up; also pose 35
        FCB    $F8,$30,$F8,$10,$08,$30,$08,$10 ; EE1E

* Pose table entries 36 37 38 39 3A 3B 3C 3D 3E of set 09 and 23 point here. By the bytes this is a shape of 4 parts (dx, dy),
* not a pose record; drawn as a pose it would give 24 parts of garbage. Never drawn in 16 recordings of play.
spr_shape_EE26
        FCB    $F8,$10,$F8,$F8,$08,$18,$08,$00 ; EE26

* Pose table entries 3F 40 of set 09 and 23 point here. By the bytes this is a shape of 4 parts (dx, dy),
* not a pose record; drawn as a pose it would give 24 parts of garbage. Never drawn in 16 recordings of play.
spr_shape_EE2E
        FCB    $F8,$18,$F8,$00,$08,$18,$08,$00 ; EE2E
spr_set_09_pose_41
        FCB    $07                      ; EE36  7 parts; also pose 42 43
        FCB    $06,$2E,$F8,$1C          ; EE37
        FCB    $12,$7E,$E8,$18          ; EE3B
        FCB    $86,$28,$F8,$10          ; EE3F
        FCB    $86,$2A,$08,$30          ; EE43
        FCB    $86,$2C,$08,$10          ; EE47
        FCB    $1F,$F8,$F8,$18          ; EE4B
        FCB    $1F,$F9,$08,$18          ; EE4F
spr_set_09_pose_44
        FCB    $07                      ; EE53  7 parts
        FCB    $06,$42,$F8,$28          ; EE54
        FCB    $86,$30,$F8,$10          ; EE58
        FCB    $86,$32,$08,$30          ; EE5C
        FCB    $86,$34,$08,$10          ; EE60
        FCB    $1F,$FB,$0A,$18          ; EE64
        FCB    $1F,$FA,$08,$28          ; EE68
        FCB    $1F,$FC,$FA,$18          ; EE6C
spr_set_09_pose_45
        FCB    $07                      ; EE70  7 parts
        FCB    $86,$36,$F8,$30          ; EE71
        FCB    $86,$38,$F8,$10          ; EE75
        FCB    $86,$3A,$08,$30          ; EE79
        FCB    $86,$3C,$08,$10          ; EE7D
        FCB    $06,$4A,$18,$28          ; EE81
        FCB    $12,$BD,$28,$28          ; EE85
        FCB    $1F,$FD,$18,$28          ; EE89
spr_set_09_pose_46
        FCB    $06                      ; EE8D  6 parts
        FCB    $86,$3E,$F8,$30          ; EE8E
        FCB    $86,$40,$08,$30          ; EE92
        FCB    $86,$38,$F8,$10          ; EE96
        FCB    $86,$3C,$08,$10          ; EE9A
        FCB    $12,$98,$E8,$28          ; EE9E
        FCB    $1F,$FE,$F8,$28          ; EEA2
spr_set_09_pose_47
        FCB    $04                      ; EEA6  4 parts
        FCB    $86,$4E,$F8,$10          ; EEA7
        FCB    $06,$4D,$08,$28          ; EEAB
        FCB    $86,$50,$08,$10          ; EEAF
        FCB    $06,$70,$18,$18          ; EEB3
spr_set_09_pose_48
        FCB    $04                      ; EEB7  4 parts
        FCB    $06,$4C,$F8,$28          ; EEB8
        FCB    $86,$44,$F8,$10          ; EEBC
        FCB    $86,$46,$08,$30          ; EEC0
        FCB    $86,$48,$08,$10          ; EEC4
spr_set_09_pose_49
        FCB    $02                      ; EEC8  2 parts
        FCB    $86,$52,$00,$30          ; EEC9
        FCB    $86,$54,$00,$10          ; EECD
spr_set_09_pose_4A
        FCB    $25                      ; EED1  5 parts, shared shape
        FDB    spr_shape_EEDE           ; EED2
        FCB    $86,$66,$06,$6A,$86,$68,$85,$C8,$85,$CC ; EED4

* Shape of 5 parts (dx, dy), used by 4 poses.
spr_shape_EEDE
        FCB    $F8,$30,$08,$48,$08,$30,$F8,$10,$08,$10 ; EEDE
spr_set_09_pose_4B
        FCB    $25                      ; EEE8  5 parts, shared shape
        FDB    spr_shape_EEDE           ; EEE9
        FCB    $86,$6C,$06,$6B,$86,$6E,$85,$E0,$85,$E4 ; EEEB
spr_set_09_pose_4C
        FCB    $25                      ; EEF5  5 parts, shared shape
        FDB    spr_shape_EEDE           ; EEF6
        FCB    $86,$66,$06,$6A,$86,$68,$85,$E6,$85,$E8 ; EEF8
spr_set_09_pose_4D
        FCB    $25                      ; EF02  5 parts, shared shape
        FDB    spr_shape_EEDE           ; EF03
        FCB    $86,$6C,$06,$6B,$86,$6E,$85,$CE,$85,$D0 ; EF05
spr_set_09_pose_4E
        FCB    $25                      ; EF0F  5 parts, shared shape
        FDB    spr_shape_EF1C           ; EF10
        FCB    $06,$5A,$86,$56,$86,$58,$85,$BC,$85,$C0 ; EF12

* Shape of 5 parts (dx, dy), used by 4 poses.
spr_shape_EF1C
        FCB    $F8,$48,$F8,$30,$08,$30,$F8,$10,$08,$10 ; EF1C
spr_set_09_pose_4F
        FCB    $25                      ; EF26  5 parts, shared shape
        FDB    spr_shape_EF1C           ; EF27
        FCB    $06,$5B,$86,$5C,$86,$5E,$85,$C2,$85,$C4 ; EF29
spr_set_09_pose_50
        FCB    $25                      ; EF33  5 parts, shared shape
        FDB    spr_shape_EF1C           ; EF34
        FCB    $06,$5A,$86,$56,$86,$58,$85,$D4,$85,$D8 ; EF36
spr_set_09_pose_51
        FCB    $25                      ; EF40  5 parts, shared shape
        FDB    spr_shape_EF1C           ; EF41
        FCB    $06,$5B,$86,$5C,$86,$5E,$85,$DA,$85,$DC ; EF43
spr_set_09_pose_52
        FCB    $04                      ; EF4D  4 parts
        FCB    $06,$62,$00,$28          ; EF4E
        FCB    $86,$60,$00,$10          ; EF52
        FCB    $86,$64,$10,$30          ; EF56
        FCB    $06,$63,$10,$18          ; EF5A
spr_set_09_pose_53
        FCB    $08                      ; EF5E  8 parts
        FCB    $91,$7A,$F8,$20          ; EF5F
        FCB    $11,$87,$F8,$08          ; EF63
        FCB    $91,$7C,$08,$30          ; EF67
        FCB    $91,$7E,$08,$10          ; EF6B
        FCB    $04,$FF,$08,$28          ; EF6F
        FCB    $84,$00,$18,$20          ; EF73
        FCB    $84,$02,$28,$20          ; EF77
        FCB    $04,$08,$28,$08          ; EF7B
spr_set_09_pose_54
        FCB    $07                      ; EF7F  7 parts
        FCB    $91,$80,$F8,$20          ; EF80
        FCB    $11,$86,$F8,$08          ; EF84
        FCB    $91,$82,$08,$30          ; EF88
        FCB    $91,$84,$08,$10          ; EF8C
        FCB    $84,$04,$18,$20          ; EF90
        FCB    $84,$06,$28,$20          ; EF94
        FCB    $04,$09,$28,$08          ; EF98
spr_set_09_pose_55
        FCB    $07                      ; EF9C  7 parts
        FCB    $91,$88,$08,$30          ; EF9D
        FCB    $91,$8A,$08,$10          ; EFA1
        FCB    $91,$8C,$18,$30          ; EFA5
        FCB    $11,$93,$18,$18          ; EFA9
        FCB    $04,$0A,$18,$28          ; EFAD
        FCB    $04,$0B,$28,$28          ; EFB1
        FCB    $84,$0C,$28,$10          ; EFB5
spr_set_09_pose_56
        FCB    $08                      ; EFB9  8 parts
        FCB    $91,$9C,$00,$30          ; EFBA
        FCB    $91,$9E,$00,$10          ; EFBE
        FCB    $91,$A0,$10,$20          ; EFC2
        FCB    $11,$A2,$10,$08          ; EFC6
        FCB    $84,$0E,$08,$30          ; EFCA
        FCB    $84,$12,$08,$10          ; EFCE
        FCB    $84,$10,$18,$30          ; EFD2
        FCB    $84,$14,$18,$10          ; EFD6
spr_set_09_pose_57
        FCB    $08                      ; EFDA  8 parts
        FCB    $91,$A4,$EB,$20          ; EFDB
        FCB    $91,$A6,$FB,$20          ; EFDF
        FCB    $11,$AC,$FB,$08          ; EFE3
        FCB    $91,$A8,$0B,$20          ; EFE7
        FCB    $91,$AA,$1B,$20          ; EFEB
        FCB    $84,$16,$EC,$2F          ; EFEF
        FCB    $84,$18,$FC,$2F          ; EFF3
        FCB    $84,$1A,$0C,$2F          ; EFF7
spr_set_09_pose_58
        FCB    $07                      ; EFFB  7 parts
        FCB    $C4,$4E,$10,$30          ; EFFC
        FCB    $C4,$50,$10,$10          ; F000
        FCB    $44,$54,$00,$28          ; F004
        FCB    $C4,$52,$00,$10          ; F008
        FCB    $51,$E3,$10,$28          ; F00C
        FCB    $D1,$CA,$00,$30          ; F010
        FCB    $D1,$CC,$00,$10          ; F014
spr_set_09_pose_59
        FCB    $07                      ; F018  7 parts
        FCB    $51,$E2,$10,$28          ; F019
        FCB    $D1,$DE,$00,$30          ; F01D
        FCB    $D1,$E0,$00,$10          ; F021
        FCB    $C4,$62,$10,$30          ; F025
        FCB    $C4,$66,$10,$10          ; F029
        FCB    $C4,$64,$00,$30          ; F02D
        FCB    $C4,$68,$00,$10          ; F031
spr_set_09_pose_5A
        FCB    $06                      ; F035  6 parts
        FCB    $44,$55,$10,$28          ; F036
        FCB    $C4,$56,$00,$30          ; F03A
        FCB    $C4,$58,$00,$10          ; F03E
        FCB    $D1,$C4,$10,$30          ; F042
        FCB    $D1,$C6,$10,$10          ; F046
        FCB    $D1,$C8,$00,$20          ; F04A
spr_set_09_pose_5B
        FCB    $27                      ; F04E  7 parts, shared shape
        FDB    spr_shape_F05F           ; F04F
        FCB    $44,$6E,$C4,$6A,$C4,$6C,$D1,$D6,$D1,$D8,$D1,$DA,$D1,$DC ; F051

* Shape of 7 parts (dx, dy), used by 3 poses.
spr_shape_F05F
        FCB    $10,$28,$00,$30,$00,$10,$10,$30,$10,$10,$00,$30,$00,$10 ; F05F
spr_set_09_pose_5C
        FCB    $27                      ; F06D  7 parts, shared shape
        FDB    spr_shape_F05F           ; F06E
        FCB    $51,$E2,$D1,$DE,$D1,$E0,$C4,$5A,$C4,$66,$C4,$5C,$C4,$68 ; F070
spr_set_09_pose_5D
        FCB    $27                      ; F07E  7 parts, shared shape
        FDB    spr_shape_F05F           ; F07F
        FCB    $51,$E2,$D1,$DE,$D1,$E0,$C4,$5E,$C4,$66,$C4,$60,$C4,$68 ; F081
spr_set_09_pose_5E
        FCB    $08                      ; F08F  8 parts
        FCB    $51,$E2,$10,$28          ; F090
        FCB    $D1,$DE,$00,$30          ; F094
        FCB    $D1,$E0,$00,$10          ; F098
        FCB    $44,$6F,$20,$18          ; F09C
        FCB    $C4,$70,$10,$30          ; F0A0
        FCB    $C4,$72,$10,$10          ; F0A4
        FCB    $C4,$74,$00,$30          ; F0A8
        FCB    $C4,$76,$00,$10          ; F0AC
spr_set_09_pose_5F
        FCB    $09                      ; F0B0  9 parts
        FCB    $44,$6E,$10,$28          ; F0B1
        FCB    $C4,$6A,$00,$30          ; F0B5
        FCB    $C4,$6C,$00,$10          ; F0B9
        FCB    $D2,$5C,$10,$40          ; F0BD
        FCB    $52,$61,$10,$28          ; F0C1
        FCB    $D1,$D8,$10,$10          ; F0C5
        FCB    $D2,$5E,$00,$40          ; F0C9
        FCB    $52,$60,$00,$28          ; F0CD
        FCB    $D1,$DC,$00,$10          ; F0D1
spr_set_09_pose_60
        FCB    $06                      ; F0D5  6 parts
        FCB    $44,$F6,$10,$18          ; F0D6
        FCB    $C4,$EE,$00,$30          ; F0DA
        FCB    $C4,$F0,$00,$10          ; F0DE
        FCB    $D2,$62,$10,$30          ; F0E2
        FCB    $D2,$66,$00,$30          ; F0E6
        FCB    $D2,$64,$08,$10          ; F0EA
spr_set_09_pose_61
        FCB    $06                      ; F0EE  6 parts
        FCB    $C4,$F2,$00,$30          ; F0EF
        FCB    $C4,$F4,$00,$10          ; F0F3
        FCB    $D2,$68,$10,$20          ; F0F7
        FCB    $52,$6D,$10,$08          ; F0FB
        FCB    $D2,$6A,$00,$20          ; F0FF
        FCB    $52,$6C,$00,$08          ; F103
spr_set_09_pose_62
        FCB    $27                      ; F107  7 parts, shared shape
        FDB    spr_shape_F118           ; F108
        FCB    $44,$6E,$C4,$6A,$C4,$6C,$D1,$E4,$D1,$E8,$D1,$E6,$D1,$EA ; F10A

* Shape of 7 parts (dx, dy), used by 3 poses.
spr_shape_F118
        FCB    $10,$28,$00,$30,$00,$10,$10,$30,$00,$30,$10,$10,$00,$10 ; F118
spr_set_09_pose_63
        FCB    $07                      ; F126  7 parts
        FCB    $44,$6E,$10,$28          ; F127
        FCB    $C4,$6A,$00,$30          ; F12B
        FCB    $C4,$6C,$00,$10          ; F12F
        FCB    $D1,$D6,$10,$30          ; F133
        FCB    $D1,$DA,$00,$30          ; F137
        FCB    $D1,$EC,$1A,$20          ; F13B
        FCB    $D1,$EE,$0A,$10          ; F13F
spr_set_09_pose_64
        FCB    $27                      ; F143  7 parts, shared shape
        FDB    spr_shape_F118           ; F144
        FCB    $44,$6E,$C4,$6A,$C4,$6C,$D1,$CE,$D1,$D0,$D1,$D8,$D1,$DC ; F146
spr_set_09_pose_65
        FCB    $27                      ; F154  7 parts, shared shape
        FDB    spr_shape_F118           ; F155
        FCB    $44,$6E,$C4,$6A,$C4,$6C,$D1,$D2,$D1,$D4,$D1,$D8,$D1,$DC ; F157
spr_set_09_pose_66
        FCB    $08                      ; F165  8 parts
        FCB    $44,$6E,$10,$28          ; F166
        FCB    $C4,$6A,$00,$30          ; F16A
        FCB    $C4,$6C,$00,$10          ; F16E
        FCB    $51,$C3,$20,$18          ; F172
        FCB    $D1,$F0,$10,$30          ; F176
        FCB    $D1,$F2,$10,$10          ; F17A
        FCB    $D1,$F4,$00,$30          ; F17E
        FCB    $D1,$F6,$00,$10          ; F182
spr_set_09_pose_67
        FCB    $07                      ; F186  7 parts; also pose 68
        FCB    $C4,$8E,$18,$30          ; F187
        FCB    $C4,$90,$18,$10          ; F18B
        FCB    $44,$B0,$28,$28          ; F18F
        FCB    $C4,$8C,$28,$10          ; F193
        FCB    $9B,$28,$08,$30          ; F197
        FCB    $9B,$2A,$08,$10          ; F19B
        FCB    $9B,$2C,$18,$30          ; F19F
spr_set_09_pose_69
        FCB    $09                      ; F1A3  9 parts
        FCB    $C4,$8E,$18,$30          ; F1A4
        FCB    $C4,$90,$18,$10          ; F1A8
        FCB    $44,$B0,$28,$28          ; F1AC
        FCB    $C4,$8C,$28,$10          ; F1B0
        FCB    $9B,$2E,$F8,$20          ; F1B4
        FCB    $1B,$36,$F8,$08          ; F1B8
        FCB    $9B,$30,$08,$30          ; F1BC
        FCB    $9B,$32,$08,$10          ; F1C0
        FCB    $9B,$34,$18,$30          ; F1C4

* Pose table of set 0A: 52 poses, 00-33.
spr_set_0A
        FDB    spr_set_0A_pose_00       ; F1C8  pose 00
        FDB    spr_set_0A_pose_01       ; F1CA
        FDB    spr_set_0A_pose_02       ; F1CC
        FDB    spr_set_0A_pose_03       ; F1CE
        FDB    spr_set_0A_pose_04       ; F1D0
        FDB    spr_set_0A_pose_05       ; F1D2
        FDB    spr_set_0A_pose_06       ; F1D4
        FDB    spr_set_0A_pose_07       ; F1D6
        FDB    spr_set_0A_pose_08       ; F1D8  pose 08
        FDB    spr_set_0A_pose_09       ; F1DA
        FDB    spr_set_0A_pose_0A       ; F1DC
        FDB    spr_set_0A_pose_0B       ; F1DE
        FDB    spr_set_0A_pose_0C       ; F1E0
        FDB    spr_set_0A_pose_0C       ; F1E2
        FDB    spr_set_0A_pose_0C       ; F1E4
        FDB    spr_set_0A_pose_0F       ; F1E6
        FDB    spr_set_0A_pose_0F       ; F1E8  pose 10
        FDB    spr_set_0A_pose_11       ; F1EA
        FDB    spr_set_0A_pose_12       ; F1EC
        FDB    spr_set_0A_pose_13       ; F1EE
        FDB    spr_set_0A_pose_14       ; F1F0
        FDB    spr_set_0A_pose_15       ; F1F2
        FDB    spr_set_0A_pose_16       ; F1F4
        FDB    spr_set_0A_pose_17       ; F1F6
        FDB    spr_set_0A_pose_17       ; F1F8  pose 18
        FDB    spr_set_0A_pose_17       ; F1FA
        FDB    spr_set_0A_pose_17       ; F1FC
        FDB    spr_set_0A_pose_17       ; F1FE
        FDB    spr_set_0A_pose_17       ; F200
        FDB    spr_set_0A_pose_1D       ; F202
        FDB    spr_set_0A_pose_1E       ; F204
        FDB    spr_set_0A_pose_1E       ; F206
        FDB    spr_set_0A_pose_1E       ; F208  pose 20
        FDB    spr_set_0A_pose_1E       ; F20A
        FDB    spr_set_0A_pose_1E       ; F20C
        FDB    spr_set_0A_pose_1E       ; F20E
        FDB    spr_set_0A_pose_1E       ; F210
        FDB    spr_set_0A_pose_1E       ; F212
        FDB    spr_set_0A_pose_1E       ; F214
        FDB    spr_set_0A_pose_1E       ; F216
        FDB    spr_set_0A_pose_1E       ; F218  pose 28
        FDB    spr_set_0A_pose_1E       ; F21A
        FDB    spr_set_0A_pose_1E       ; F21C
        FDB    spr_set_0A_pose_1E       ; F21E
        FDB    spr_set_0A_pose_1E       ; F220
        FDB    spr_set_0A_pose_1E       ; F222
        FDB    spr_set_0A_pose_1E       ; F224
        FDB    spr_set_0A_pose_1E       ; F226
        FDB    spr_set_0A_pose_30       ; F228  pose 30
        FDB    spr_set_0A_pose_31       ; F22A
        FDB    spr_set_0A_pose_32       ; F22C
        FDB    spr_set_0A_pose_33       ; F22E
spr_set_0A_pose_00
        FCB    $C4,$8D,$4A              ; F230  4 parts, common attribute, tiles count up

* Shape of 4 parts (dx, dy), used by 11 poses; these are the coordinates of the record before.
spr_shape_F233
        FCB    $F8,$30,$F8,$10,$08,$30,$08,$10 ; F233
spr_set_0A_pose_01
        FCB    $24                      ; F23B  4 parts, shared shape
        FDB    spr_shape_F233           ; F23C
        FCB    $8D,$4A,$8D,$5A,$8D,$4E,$8D,$5C ; F23E
spr_set_0A_pose_02
        FCB    $E4,$8D,$52              ; F246  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_F233           ; F249
spr_set_0A_pose_03
        FCB    $24                      ; F24B  4 parts, shared shape
        FDB    spr_shape_F233           ; F24C
        FCB    $8D,$52,$8D,$5E,$8D,$56,$8D,$60 ; F24E
spr_set_0A_pose_04
        FCB    $E4,$8D,$32              ; F256  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_F233           ; F259
spr_set_0A_pose_05
        FCB    $24                      ; F25B  4 parts, shared shape
        FDB    spr_shape_F233           ; F25C
        FCB    $8D,$32,$8D,$42,$8D,$36,$8D,$44 ; F25E
spr_set_0A_pose_06
        FCB    $E4,$8D,$3A              ; F266  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_F233           ; F269
spr_set_0A_pose_07
        FCB    $24                      ; F26B  4 parts, shared shape
        FDB    spr_shape_F233           ; F26C
        FCB    $8D,$3A,$8D,$46,$8D,$3E,$8D,$48 ; F26E
spr_set_0A_pose_08
        FCB    $04                      ; F276  4 parts
        FCB    $8C,$00,$F8,$30          ; F277
        FCB    $8C,$02,$F8,$10          ; F27B
        FCB    $8C,$04,$08,$20          ; F27F
        FCB    $0C,$23,$08,$08          ; F283
spr_set_0A_pose_09
        FCB    $05                      ; F287  5 parts
        FCB    $8C,$06,$F8,$30          ; F288
        FCB    $8C,$02,$F8,$10          ; F28C
        FCB    $8C,$08,$08,$30          ; F290
        FCB    $0C,$05,$08,$18          ; F294
        FCB    $0C,$23,$08,$08          ; F298
spr_set_0A_pose_0A
        FCB    $05                      ; F29C  5 parts
        FCB    $8C,$0A,$E8,$20          ; F29D
        FCB    $8C,$0C,$F8,$20          ; F2A1
        FCB    $0C,$11,$F8,$08          ; F2A5
        FCB    $8C,$0E,$08,$20          ; F2A9
        FCB    $0C,$10,$08,$08          ; F2AD
spr_set_0A_pose_0B
        FCB    $C3,$8C,$12              ; F2B1  3 parts, common attribute, tiles count up
        FCB    $D8,$10,$E8,$10,$F8,$10  ; F2B4
spr_set_0A_pose_0C
        FCB    $C3,$CC,$18              ; F2BA  3 parts, common attribute, tiles count up; also pose 0D 0E
        FCB    $18,$08,$08,$08,$F8,$08  ; F2BD
spr_set_0A_pose_0F
        FCB    $03                      ; F2C3  3 parts; also pose 10
        FCB    $8C,$1E,$F8,$10          ; F2C4
        FCB    $8C,$20,$08,$20          ; F2C8
        FCB    $0C,$22,$08,$08          ; F2CC
spr_set_0A_pose_11
        FCB    $E4,$8D,$22              ; F2D0  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_F233           ; F2D3
spr_set_0A_pose_12
        FCB    $E4,$8D,$2A              ; F2D5  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_F233           ; F2D8
spr_set_0A_pose_13
        FCB    $05                      ; F2DA  5 parts
        FCB    $8D,$00,$F8,$20          ; F2DB
        FCB    $0D,$21,$F8,$08          ; F2DF
        FCB    $8D,$02,$08,$30          ; F2E3
        FCB    $8D,$04,$08,$10          ; F2E7
        FCB    $8D,$06,$18,$30          ; F2EB
spr_set_0A_pose_14
        FCB    $E4,$8D,$08              ; F2EF  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_F233           ; F2F2
spr_set_0A_pose_15
        FCB    $E4,$8D,$10              ; F2F4  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_F233           ; F2F7
spr_set_0A_pose_16
        FCB    $05                      ; F2F9  5 parts
        FCB    $8D,$18,$F8,$20          ; F2FA
        FCB    $0D,$20,$F8,$08          ; F2FE
        FCB    $8D,$1A,$08,$30          ; F302
        FCB    $8D,$1C,$08,$10          ; F306
        FCB    $8D,$1E,$18,$30          ; F30A
spr_set_0A_pose_17
        FCB    $84,$8D                  ; F30E  4 parts, common attribute; also pose 18 19 1A 1B 1C
        FCB    $98,$F8,$10              ; F310
        FCB    $9E,$F8,$30              ; F313
        FCB    $A0,$08,$30              ; F316
        FCB    $9C,$08,$10              ; F319
spr_set_0A_pose_1D
        FCB    $C4,$8D,$96              ; F31C  4 parts, common attribute, tiles count up
        FCB    $F4,$30,$F4,$10,$04,$30,$04,$10 ; F31F
spr_set_0A_pose_1E
        FCB    $04                      ; F327  4 parts; also pose 1F 20 21 22 23 24 25 26 27 28 29 2A 2B 2C 2D 2E 2F
        FCB    $4C,$E7,$10,$08          ; F328
        FCB    $CC,$DC,$00,$10          ; F32C
        FCB    $CC,$F8,$08,$30          ; F330
        FCB    $CC,$FA,$F8,$30          ; F334
spr_set_0A_pose_30
        FCB    $05                      ; F338  5 parts
        FCB    $CC,$D8,$10,$20          ; F339
        FCB    $4C,$E7,$10,$08          ; F33D
        FCB    $CC,$DA,$00,$30          ; F341
        FCB    $CC,$DC,$00,$10          ; F345
        FCB    $CC,$DE,$F0,$30          ; F349
spr_set_0A_pose_31
        FCB    $04                      ; F34D  4 parts
        FCB    $CC,$E0,$08,$30          ; F34E
        FCB    $CC,$E2,$08,$10          ; F352
        FCB    $CC,$E4,$F8,$20          ; F356
        FCB    $4C,$E6,$F8,$08          ; F35A
spr_set_0A_pose_32
        FCB    $C4,$CC,$E8              ; F35E  4 parts, common attribute, tiles count up
        FCB    $10,$30,$10,$10,$00,$30,$00,$10 ; F361
spr_set_0A_pose_33
        FCB    $C4,$CC,$F0              ; F369  4 parts, common attribute, tiles count up
        FCB    $0C,$30,$0C,$10,$FC,$30,$FC,$10 ; F36C
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; F374  not used, no reference found
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; F384

* Pose table of set 0C: 17 poses, 00-10.
spr_set_0C
        FDB    spr_set_0C_pose_00       ; F390  pose 00
        FDB    spr_set_0C_pose_01       ; F392
        FDB    spr_set_0C_pose_02       ; F394
        FDB    spr_set_0C_pose_03       ; F396
        FDB    spr_set_0C_pose_04       ; F398
        FDB    spr_set_0C_pose_05       ; F39A
        FDB    spr_set_0C_pose_06       ; F39C
        FDB    spr_set_0C_pose_07       ; F39E
        FDB    spr_set_0C_pose_08       ; F3A0  pose 08
        FDB    spr_set_0C_pose_09       ; F3A2
        FDB    spr_set_0C_pose_0A       ; F3A4
        FDB    spr_set_0C_pose_0B       ; F3A6
        FDB    spr_set_0C_pose_0C       ; F3A8
        FDB    spr_set_0C_pose_0D       ; F3AA
        FDB    spr_set_0C_pose_0E       ; F3AC
        FDB    spr_set_0C_pose_0F       ; F3AE
        FDB    spr_set_0C_pose_10       ; F3B0  pose 10
spr_set_0C_pose_00
        FCB    $05                      ; F3B2  5 parts
        FCB    $8E,$BE,$EC,$1E          ; F3B3
        FCB    $8E,$C0,$FC,$1E          ; F3B7
        FCB    $0E,$C5,$FC,$06          ; F3BB
        FCB    $8E,$C2,$0C,$1E          ; F3BF
        FCB    $0E,$C4,$0C,$06          ; F3C3
spr_set_0C_pose_01
        FCB    $03                      ; F3C7  3 parts
        FCB    $8E,$C6,$00,$0E          ; F3C8
        FCB    $8E,$C8,$10,$0E          ; F3CC
        FCB    $8E,$CA,$20,$0E          ; F3D0
spr_set_0C_pose_02
        FCB    $03                      ; F3D4  3 parts
        FCB    $8E,$CC,$FD,$0F          ; F3D5
        FCB    $8E,$CE,$0D,$0F          ; F3D9
        FCB    $8E,$D0,$1D,$0F          ; F3DD
spr_set_0C_pose_03
        FCB    $05                      ; F3E1  5 parts
        FCB    $8E,$D2,$FB,$18          ; F3E2
        FCB    $8E,$D4,$0B,$18          ; F3E6
        FCB    $8E,$D6,$1B,$18          ; F3EA
        FCB    $0E,$D8,$FB,$00          ; F3EE
        FCB    $0E,$D9,$0B,$00          ; F3F2
spr_set_0C_pose_04
        FCB    $04                      ; F3F6  4 parts
        FCB    $8F,$00,$02,$18          ; F3F7
        FCB    $0F,$0E,$02,$00          ; F3FB
        FCB    $8F,$02,$12,$18          ; F3FF
        FCB    $0F,$12,$12,$00          ; F403
spr_set_0C_pose_05
        FCB    $24                      ; F407  4 parts, shared shape
        FDB    spr_shape_F412           ; F408
        FCB    $8F,$04,$0F,$09,$8F,$06,$0F,$08 ; F40A

* Shape of 4 parts (dx, dy), used by 2 poses.
spr_shape_F412
        FCB    $04,$18,$04,$00,$14,$18,$14,$00 ; F412
spr_set_0C_pose_06
        FCB    $24                      ; F41A  4 parts, shared shape
        FDB    spr_shape_F412           ; F41B
        FCB    $8F,$0A,$0F,$16,$8F,$0C,$0F,$1A ; F41D
spr_set_0C_pose_07
        FCB    $04                      ; F425  4 parts
        FCB    $0F,$0F,$00,$1E          ; F426
        FCB    $8F,$10,$00,$06          ; F42A
        FCB    $0F,$13,$10,$1E          ; F42E
        FCB    $8F,$14,$10,$06          ; F432
spr_set_0C_pose_08
        FCB    $04                      ; F436  4 parts
        FCB    $0F,$17,$04,$28          ; F437
        FCB    $8F,$18,$04,$10          ; F43B
        FCB    $0F,$1B,$14,$28          ; F43F
        FCB    $8F,$1C,$14,$10          ; F443
spr_set_0C_pose_09
        FCB    $04                      ; F447  4 parts
        FCB    $8F,$1E,$01,$1C          ; F448
        FCB    $0F,$23,$01,$04          ; F44C
        FCB    $8F,$20,$11,$1C          ; F450
        FCB    $0F,$22,$11,$04          ; F454
spr_set_0C_pose_0A
        FCB    $04                      ; F458  4 parts
        FCB    $8F,$24,$01,$1F          ; F459
        FCB    $0F,$29,$01,$07          ; F45D
        FCB    $8F,$26,$11,$1F          ; F461
        FCB    $0F,$28,$11,$07          ; F465
spr_set_0C_pose_0B
        FCB    $04                      ; F469  4 parts
        FCB    $8F,$2A,$03,$1F          ; F46A
        FCB    $0F,$2F,$03,$07          ; F46E
        FCB    $8F,$2C,$13,$1F          ; F472
        FCB    $0F,$2E,$13,$07          ; F476
spr_set_0C_pose_0C
        FCB    $04                      ; F47A  4 parts
        FCB    $8F,$30,$FC,$1F          ; F47B
        FCB    $0F,$35,$FC,$07          ; F47F
        FCB    $8F,$32,$0C,$1F          ; F483
        FCB    $0F,$34,$0C,$07          ; F487
spr_set_0C_pose_0D
        FCB    $04                      ; F48B  4 parts
        FCB    $8F,$36,$06,$1C          ; F48C
        FCB    $0F,$3B,$06,$04          ; F490
        FCB    $8F,$38,$16,$1C          ; F494
        FCB    $0F,$3A,$16,$04          ; F498
spr_set_0C_pose_0E
        FCB    $03                      ; F49C  3 parts
        FCB    $8F,$3C,$DC,$10          ; F49D
        FCB    $8F,$3E,$EC,$10          ; F4A1
        FCB    $8F,$40,$FC,$10          ; F4A5
spr_set_0C_pose_0F
        FCB    $05                      ; F4A9  5 parts
        FCB    $8F,$42,$F0,$20          ; F4AA
        FCB    $0F,$49,$F0,$08          ; F4AE
        FCB    $8F,$44,$00,$20          ; F4B2
        FCB    $0F,$48,$00,$08          ; F4B6
        FCB    $8F,$46,$10,$10          ; F4BA
spr_set_0C_pose_10
        FCB    $89,$00                  ; F4BE  9 parts, common attribute
        FCB    $00,$F0,$10              ; F4C0
        FCB    $00,$F0,$00              ; F4C3
        FCB    $00,$F0,$F0              ; F4C6
        FCB    $00,$00,$10              ; F4C9
        FCB    $00,$00,$00              ; F4CC
        FCB    $00,$00,$F0              ; F4CF
        FCB    $00,$10,$10              ; F4D2
        FCB    $00,$10,$00              ; F4D5
        FCB    $00,$10,$F0              ; F4D8

* Pose table of set 0D: 6 poses, 00-05.
spr_set_0D
        FDB    spr_set_0D_pose_00       ; F4DB  pose 00
        FDB    spr_set_0D_pose_01       ; F4DD
        FDB    spr_set_0D_pose_02       ; F4DF
        FDB    spr_set_0D_pose_03       ; F4E1
        FDB    spr_set_0D_pose_04       ; F4E3
        FDB    spr_set_0D_pose_05       ; F4E5
spr_set_0D_pose_00
        FCB    $22                      ; F4E7  2 parts, shared shape
        FDB    spr_shape_F4EE           ; F4E8
        FCB    $8D,$62,$8D,$64          ; F4EA

* Shape of 2 parts (dx, dy), used by 2 poses.
spr_shape_F4EE
        FCB    $F8,$10,$08,$10          ; F4EE
spr_set_0D_pose_01
        FCB    $22                      ; F4F2  2 parts, shared shape
        FDB    spr_shape_F4EE           ; F4F3
        FCB    $8D,$66,$8D,$68          ; F4F5
spr_set_0D_pose_02
        FCB    $24                      ; F4F9  4 parts, shared shape
        FDB    spr_shape_F504           ; F4FA
        FCB    $8D,$6A,$0D,$6F,$8D,$6C,$0D,$6E ; F4FC

* Shape of 4 parts (dx, dy), used by 4 poses.
spr_shape_F504
        FCB    $F8,$20,$F8,$08,$08,$20,$08,$08 ; F504
spr_set_0D_pose_03
        FCB    $24                      ; F50C  4 parts, shared shape
        FDB    spr_shape_F504           ; F50D
        FCB    $8D,$70,$0D,$75,$8D,$72,$0D,$74 ; F50F
spr_set_0D_pose_04
        FCB    $24                      ; F517  4 parts, shared shape
        FDB    spr_shape_F504           ; F518
        FCB    $8D,$76,$0D,$7B,$8D,$78,$0D,$7A ; F51A
spr_set_0D_pose_05
        FCB    $24                      ; F522  4 parts, shared shape
        FDB    spr_shape_F504           ; F523
        FCB    $8D,$7C,$0D,$81,$8D,$7E,$0D,$80 ; F525

* Pose table of set 0E: 6 poses, 00-05.
spr_set_0E
        FDB    spr_set_0E_pose_00       ; F52D  pose 00
        FDB    spr_set_0E_pose_01       ; F52F
        FDB    spr_set_0E_pose_02       ; F531
        FDB    spr_set_0E_pose_03       ; F533
        FDB    spr_set_0E_pose_04       ; F535
        FDB    spr_set_0E_pose_05       ; F537
spr_set_0E_pose_00
        FCB    $22                      ; F539  2 parts, shared shape
        FDB    spr_shape_F540           ; F53A
        FCB    $8D,$82,$8D,$84          ; F53C

* Shape of 2 parts (dx, dy), used by 5 poses.
spr_shape_F540
        FCB    $F8,$10,$08,$10          ; F540
spr_set_0E_pose_01
        FCB    $22                      ; F544  2 parts, shared shape
        FDB    spr_shape_F540           ; F545
        FCB    $8D,$86,$8D,$88          ; F547
spr_set_0E_pose_02
        FCB    $22                      ; F54B  2 parts, shared shape
        FDB    spr_shape_F540           ; F54C
        FCB    $8D,$8A,$8D,$8C          ; F54E
spr_set_0E_pose_03
        FCB    $22                      ; F552  2 parts, shared shape
        FDB    spr_shape_F540           ; F553
        FCB    $8D,$8E,$8D,$90          ; F555
spr_set_0E_pose_04
        FCB    $22                      ; F559  2 parts, shared shape
        FDB    spr_shape_F540           ; F55A
        FCB    $8D,$92,$8D,$94          ; F55C
spr_set_0E_pose_05
        FCB    $84,$00                  ; F560  4 parts, common attribute
        FCB    $00,$F8,$08              ; F562
        FCB    $00,$F8,$F8              ; F565
        FCB    $00,$08,$08              ; F568
        FCB    $00,$08,$F8              ; F56B

* Pose table of set 0F: 26 poses, 00-19.
spr_set_0F
        FDB    spr_set_0F_pose_00       ; F56E  pose 00
        FDB    spr_set_0F_pose_01       ; F570
        FDB    spr_set_0F_pose_02       ; F572
        FDB    spr_set_0F_pose_03       ; F574
        FDB    spr_set_0F_pose_04       ; F576
        FDB    spr_set_0F_pose_05       ; F578
        FDB    spr_set_0F_pose_06       ; F57A
        FDB    spr_set_0F_pose_07       ; F57C
        FDB    spr_set_0F_pose_08       ; F57E  pose 08
        FDB    spr_set_0F_pose_09       ; F580
        FDB    spr_set_0F_pose_0A       ; F582
        FDB    spr_set_0F_pose_0B       ; F584
        FDB    spr_set_0F_pose_0C       ; F586
        FDB    spr_set_0F_pose_0D       ; F588
        FDB    spr_set_0F_pose_0E       ; F58A
        FDB    spr_set_0F_pose_0F       ; F58C
        FDB    spr_set_0F_pose_10       ; F58E  pose 10
        FDB    spr_set_0F_pose_11       ; F590
        FDB    spr_set_0F_pose_12       ; F592
        FDB    spr_set_0F_pose_13       ; F594
        FDB    spr_set_0F_pose_14       ; F596
        FDB    spr_set_0F_pose_15       ; F598
        FDB    spr_set_0F_pose_16       ; F59A
        FDB    spr_set_0F_pose_17       ; F59C
        FDB    spr_set_0F_pose_18       ; F59E  pose 18
        FDB    spr_set_0F_pose_19       ; F5A0
spr_set_0F_pose_00
        FCB    $01                      ; F5A2  1 part
        FCB    $09,$A8,$00,$00          ; F5A3
spr_set_0F_pose_01
        FCB    $01                      ; F5A7  1 part
        FCB    $09,$A9,$00,$00          ; F5A8
spr_set_0F_pose_02
        FCB    $01                      ; F5AC  1 part
        FCB    $09,$AA,$00,$00          ; F5AD
spr_set_0F_pose_03
        FCB    $01                      ; F5B1  1 part
        FCB    $09,$AB,$00,$00          ; F5B2
spr_set_0F_pose_04
        FCB    $01                      ; F5B6  1 part
        FCB    $09,$AC,$00,$00          ; F5B7
spr_set_0F_pose_05
        FCB    $01                      ; F5BB  1 part
        FCB    $09,$AD,$00,$00          ; F5BC
spr_set_0F_pose_06
        FCB    $01                      ; F5C0  1 part
        FCB    $09,$AE,$00,$00          ; F5C1
spr_set_0F_pose_07
        FCB    $01                      ; F5C5  1 part
        FCB    $09,$AF,$00,$00          ; F5C6
spr_set_0F_pose_08
        FCB    $01                      ; F5CA  1 part
        FCB    $09,$B0,$00,$00          ; F5CB
spr_set_0F_pose_09
        FCB    $01                      ; F5CF  1 part
        FCB    $09,$B1,$00,$00          ; F5D0
spr_set_0F_pose_0A
        FCB    $01                      ; F5D4  1 part
        FCB    $09,$B2,$00,$00          ; F5D5
spr_set_0F_pose_0B
        FCB    $01                      ; F5D9  1 part
        FCB    $09,$B3,$00,$00          ; F5DA
spr_set_0F_pose_0C
        FCB    $01                      ; F5DE  1 part
        FCB    $09,$B4,$00,$00          ; F5DF
spr_set_0F_pose_0D
        FCB    $01                      ; F5E3  1 part
        FCB    $09,$B5,$00,$00          ; F5E4
spr_set_0F_pose_0E
        FCB    $01                      ; F5E8  1 part
        FCB    $09,$B6,$00,$00          ; F5E9
spr_set_0F_pose_0F
        FCB    $01                      ; F5ED  1 part
        FCB    $09,$B7,$00,$00          ; F5EE
spr_set_0F_pose_10
        FCB    $01                      ; F5F2  1 part
        FCB    $09,$B8,$00,$00          ; F5F3
spr_set_0F_pose_11
        FCB    $01                      ; F5F7  1 part
        FCB    $09,$B9,$00,$00          ; F5F8
spr_set_0F_pose_12
        FCB    $01                      ; F5FC  1 part
        FCB    $09,$BA,$00,$00          ; F5FD
spr_set_0F_pose_13
        FCB    $01                      ; F601  1 part
        FCB    $09,$BB,$00,$00          ; F602
spr_set_0F_pose_14
        FCB    $01                      ; F606  1 part
        FCB    $09,$BC,$00,$00          ; F607
spr_set_0F_pose_15
        FCB    $01                      ; F60B  1 part
        FCB    $09,$BD,$00,$00          ; F60C
spr_set_0F_pose_16
        FCB    $01                      ; F610  1 part
        FCB    $09,$BE,$00,$00          ; F611
spr_set_0F_pose_17
        FCB    $01                      ; F615  1 part
        FCB    $09,$BF,$00,$00          ; F616
spr_set_0F_pose_18
        FCB    $01                      ; F61A  1 part
        FCB    $09,$C0,$00,$00          ; F61B
spr_set_0F_pose_19
        FCB    $01                      ; F61F  1 part
        FCB    $00,$00,$00,$00          ; F620

* Pose table of set 10: 21 poses, 00-14.
spr_set_10
        FDB    spr_set_10_pose_00       ; F624  pose 00
        FDB    spr_set_10_pose_01       ; F626
        FDB    spr_set_10_pose_02       ; F628
        FDB    spr_set_10_pose_03       ; F62A
        FDB    spr_set_10_pose_04       ; F62C
        FDB    spr_set_10_pose_05       ; F62E
        FDB    spr_set_10_pose_06       ; F630
        FDB    spr_set_10_pose_07       ; F632
        FDB    spr_set_10_pose_07       ; F634  pose 08
        FDB    spr_set_10_pose_09       ; F636
        FDB    spr_set_10_pose_0A       ; F638
        FDB    spr_set_10_pose_0B       ; F63A
        FDB    spr_set_10_pose_0C       ; F63C
        FDB    spr_set_10_pose_0D       ; F63E
        FDB    spr_set_10_pose_0E       ; F640
        FDB    spr_set_10_pose_0F       ; F642
        FDB    spr_set_10_pose_10       ; F644  pose 10
        FDB    spr_set_10_pose_11       ; F646
        FDB    spr_set_10_pose_12       ; F648
        FDB    spr_set_10_pose_13       ; F64A
        FDB    spr_set_10_pose_14       ; F64C
spr_set_10_pose_00
        FCB    $22                      ; F64E  2 parts, shared shape
        FDB    spr_shape_F655           ; F64F
        FCB    $09,$C1,$09,$C5          ; F651

* Shape of 2 parts (dx, dy), used by 8 poses.
spr_shape_F655
        FCB    $F8,$00,$08,$00          ; F655
spr_set_10_pose_01
        FCB    $22                      ; F659  2 parts, shared shape
        FDB    spr_shape_F660           ; F65A
        FCB    $89,$C2,$09,$C4          ; F65C

* Shape of 2 parts (dx, dy), used by 3 poses.
spr_shape_F660
        FCB    $00,$08,$00,$F0          ; F660
spr_set_10_pose_02
        FCB    $22                      ; F664  2 parts, shared shape
        FDB    spr_shape_F660           ; F665
        FCB    $89,$C6,$09,$CB          ; F667
spr_set_10_pose_03
        FCB    $22                      ; F66B  2 parts, shared shape
        FDB    spr_shape_F660           ; F66C
        FCB    $89,$C8,$09,$CA          ; F66E
spr_set_10_pose_04
        FCB    $22                      ; F672  2 parts, shared shape
        FDB    spr_shape_F655           ; F673
        FCB    $09,$CC,$09,$CD          ; F675
spr_set_10_pose_05
        FCB    $22                      ; F679  2 parts, shared shape
        FDB    spr_shape_F655           ; F67A
        FCB    $09,$CE,$09,$CF          ; F67C
spr_set_10_pose_06
        FCB    $22                      ; F680  2 parts, shared shape
        FDB    spr_shape_F655           ; F681
        FCB    $09,$D0,$09,$D1          ; F683
spr_set_10_pose_07
        FCB    $22                      ; F687  2 parts, shared shape; also pose 08
        FDB    spr_shape_F655           ; F688
        FCB    $09,$D8,$09,$D9          ; F68A
spr_set_10_pose_09
        FCB    $22                      ; F68E  2 parts, shared shape
        FDB    spr_shape_F655           ; F68F
        FCB    $09,$DC,$09,$DD          ; F691
spr_set_10_pose_0A
        FCB    $22                      ; F695  2 parts, shared shape
        FDB    spr_shape_F655           ; F696
        FCB    $09,$E4,$09,$E5          ; F698
spr_set_10_pose_0B
        FCB    $22                      ; F69C  2 parts, shared shape
        FDB    spr_shape_F655           ; F69D
        FCB    $09,$DA,$09,$DB          ; F69F
spr_set_10_pose_0C
        FCB    $02                      ; F6A3  2 parts
        FCB    $09,$D3,$F8,$F8          ; F6A4
        FCB    $89,$D6,$08,$00          ; F6A8
spr_set_10_pose_0D
        FCB    $02                      ; F6AC  2 parts
        FCB    $09,$E8,$F8,$F8          ; F6AD
        FCB    $89,$E6,$08,$00          ; F6B1
spr_set_10_pose_0E
        FCB    $22                      ; F6B5  2 parts, shared shape
        FDB    spr_shape_F6BC           ; F6B6
        FCB    $89,$DE,$09,$E3          ; F6B8

* Shape of 2 parts (dx, dy), used by 2 poses.
spr_shape_F6BC
        FCB    $00,$08,$00,$F0          ; F6BC
spr_set_10_pose_0F
        FCB    $22                      ; F6C0  2 parts, shared shape
        FDB    spr_shape_F6BC           ; F6C1
        FCB    $89,$E0,$09,$E2          ; F6C3
spr_set_10_pose_10
        FCB    $84,$00                  ; F6C7  4 parts, common attribute
        FCB    $00,$F8,$08              ; F6C9
        FCB    $00,$F8,$F8              ; F6CC
        FCB    $00,$08,$08              ; F6CF
        FCB    $00,$08,$F8              ; F6D2
spr_set_10_pose_11
        FCB    $02                      ; F6D5  2 parts
        FCB    $09,$DC,$F8,$00          ; F6D6
        FCB    $09,$DB,$08,$00          ; F6DA
spr_set_10_pose_12
        FCB    $01                      ; F6DE  1 part
        FCB    $09,$DC,$00,$00          ; F6DF
spr_set_10_pose_13
        FCB    $02                      ; F6E3  2 parts
        FCB    $09,$DA,$F8,$00          ; F6E4
        FCB    $09,$DB,$09,$00          ; F6E8
spr_set_10_pose_14
        FCB    $01                      ; F6EC  1 part
        FCB    $09,$DB,$00,$00          ; F6ED

* Pose table of set 11: 31 poses, 00-1E.
spr_set_11
        FDB    spr_set_11_pose_00       ; F6F1  pose 00
        FDB    spr_set_11_pose_01       ; F6F3
        FDB    spr_set_11_pose_02       ; F6F5
        FDB    spr_set_11_pose_03       ; F6F7
        FDB    spr_set_11_pose_04       ; F6F9
        FDB    spr_set_11_pose_05       ; F6FB
        FDB    spr_set_11_pose_06       ; F6FD
        FDB    spr_set_11_pose_07       ; F6FF
        FDB    spr_set_11_pose_08       ; F701  pose 08
        FDB    spr_set_11_pose_09       ; F703
        FDB    spr_set_11_pose_0A       ; F705
        FDB    spr_set_11_pose_0B       ; F707
        FDB    spr_set_11_pose_0C       ; F709
        FDB    spr_set_11_pose_0D       ; F70B
        FDB    spr_set_11_pose_0E       ; F70D
        FDB    spr_set_11_pose_0F       ; F70F
        FDB    spr_set_11_pose_10       ; F711  pose 10
        FDB    spr_set_11_pose_11       ; F713
        FDB    spr_set_11_pose_12       ; F715
        FDB    spr_set_11_pose_13       ; F717
        FDB    spr_set_11_pose_14       ; F719
        FDB    spr_set_11_pose_15       ; F71B
        FDB    spr_set_11_pose_16       ; F71D
        FDB    spr_set_11_pose_17       ; F71F
        FDB    spr_set_11_pose_18       ; F721  pose 18
        FDB    spr_set_11_pose_19       ; F723
        FDB    spr_set_11_pose_1A       ; F725
        FDB    spr_set_11_pose_1B       ; F727
        FDB    spr_set_11_pose_1C       ; F729
        FDB    spr_set_11_pose_1D       ; F72B
        FDB    spr_set_11_pose_1E       ; F72D
spr_set_11_pose_00
        FCB    $01                      ; F72F  1 part
        FCB    $0E,$7E,$00,$00          ; F730
spr_set_11_pose_01
        FCB    $01                      ; F734  1 part
        FCB    $0E,$82,$00,$00          ; F735
spr_set_11_pose_02
        FCB    $01                      ; F739  1 part
        FCB    $0E,$86,$00,$00          ; F73A
spr_set_11_pose_03
        FCB    $01                      ; F73E  1 part
        FCB    $0E,$8A,$00,$00          ; F73F
spr_set_11_pose_04
        FCB    $01                      ; F743  1 part
        FCB    $0E,$8E,$00,$00          ; F744
spr_set_11_pose_05
        FCB    $01                      ; F748  1 part
        FCB    $0E,$7F,$00,$00          ; F749
spr_set_11_pose_06
        FCB    $01                      ; F74D  1 part
        FCB    $0E,$83,$00,$00          ; F74E
spr_set_11_pose_07
        FCB    $01                      ; F752  1 part
        FCB    $0E,$87,$00,$00          ; F753
spr_set_11_pose_08
        FCB    $01                      ; F757  1 part
        FCB    $0E,$8B,$00,$00          ; F758
spr_set_11_pose_09
        FCB    $01                      ; F75C  1 part
        FCB    $0E,$8F,$00,$00          ; F75D
spr_set_11_pose_0A
        FCB    $01                      ; F761  1 part
        FCB    $0E,$92,$00,$00          ; F762
spr_set_11_pose_0B
        FCB    $01                      ; F766  1 part
        FCB    $0E,$80,$00,$00          ; F767
spr_set_11_pose_0C
        FCB    $01                      ; F76B  1 part
        FCB    $0E,$84,$00,$00          ; F76C
spr_set_11_pose_0D
        FCB    $01                      ; F770  1 part
        FCB    $0E,$88,$00,$00          ; F771
spr_set_11_pose_0E
        FCB    $01                      ; F775  1 part
        FCB    $0E,$8C,$00,$00          ; F776
spr_set_11_pose_0F
        FCB    $01                      ; F77A  1 part
        FCB    $0E,$90,$00,$00          ; F77B
spr_set_11_pose_10
        FCB    $01                      ; F77F  1 part
        FCB    $0E,$93,$00,$00          ; F780
spr_set_11_pose_11
        FCB    $01                      ; F784  1 part
        FCB    $0E,$81,$00,$00          ; F785
spr_set_11_pose_12
        FCB    $01                      ; F789  1 part
        FCB    $0E,$85,$00,$00          ; F78A
spr_set_11_pose_13
        FCB    $01                      ; F78E  1 part
        FCB    $0E,$89,$00,$00          ; F78F
spr_set_11_pose_14
        FCB    $01                      ; F793  1 part
        FCB    $0E,$8D,$00,$00          ; F794
spr_set_11_pose_15
        FCB    $01                      ; F798  1 part
        FCB    $0E,$91,$00,$00          ; F799
spr_set_11_pose_16
        FCB    $01                      ; F79D  1 part
        FCB    $0E,$7D,$00,$00          ; F79E
spr_set_11_pose_17
        FCB    $01                      ; F7A2  1 part
        FCB    $0E,$AA,$00,$00          ; F7A3
spr_set_11_pose_18
        FCB    $01                      ; F7A7  1 part
        FCB    $0E,$94,$00,$00          ; F7A8
spr_set_11_pose_19
        FCB    $01                      ; F7AC  1 part
        FCB    $0E,$95,$00,$00          ; F7AD
spr_set_11_pose_1A
        FCB    $22                      ; F7B1  2 parts, shared shape
        FDB    spr_shape_F7B8           ; F7B2
        FCB    $8E,$96,$8E,$9A          ; F7B4

* Shape of 2 parts (dx, dy), used by 5 poses.
spr_shape_F7B8
        FCB    $F8,$00,$08,$00          ; F7B8
spr_set_11_pose_1B
        FCB    $22                      ; F7BC  2 parts, shared shape
        FDB    spr_shape_F7B8           ; F7BD
        FCB    $8E,$9E,$8E,$A2          ; F7BF
spr_set_11_pose_1C
        FCB    $22                      ; F7C3  2 parts, shared shape
        FDB    spr_shape_F7B8           ; F7C4
        FCB    $8E,$98,$8E,$9C          ; F7C6
spr_set_11_pose_1D
        FCB    $22                      ; F7CA  2 parts, shared shape
        FDB    spr_shape_F7B8           ; F7CB
        FCB    $8E,$A0,$8E,$A4          ; F7CD
spr_set_11_pose_1E
        FCB    $22                      ; F7D1  2 parts, shared shape
        FDB    spr_shape_F7B8           ; F7D2
        FCB    $8E,$A6,$8E,$A8          ; F7D4

* Pose table of set 12: 23 poses, 00-16.
spr_set_12
        FDB    spr_set_12_pose_00       ; F7D8  pose 00
        FDB    spr_set_12_pose_01       ; F7DA
        FDB    spr_set_12_pose_02       ; F7DC
        FDB    spr_set_12_pose_03       ; F7DE
        FDB    spr_set_12_pose_04       ; F7E0
        FDB    spr_set_12_pose_05       ; F7E2
        FDB    spr_set_12_pose_06       ; F7E4
        FDB    spr_set_12_pose_07       ; F7E6
        FDB    spr_set_12_pose_08       ; F7E8  pose 08
        FDB    spr_set_12_pose_09       ; F7EA
        FDB    spr_set_12_pose_0A       ; F7EC
        FDB    spr_set_12_pose_0B       ; F7EE
        FDB    spr_set_12_pose_0C       ; F7F0
        FDB    spr_set_12_pose_0D       ; F7F2
        FDB    spr_set_12_pose_0E       ; F7F4
        FDB    spr_set_12_pose_0F       ; F7F6
        FDB    spr_set_12_pose_10       ; F7F8  pose 10
        FDB    spr_set_12_pose_11       ; F7FA
        FDB    spr_set_12_pose_12       ; F7FC
        FDB    spr_set_12_pose_13       ; F7FE
        FDB    spr_set_12_pose_14       ; F800
        FDB    spr_set_12_pose_15       ; F802
        FDB    spr_set_12_pose_16       ; F804
spr_set_12_pose_00
        FCB    $01                      ; F806  1 part
        FCB    $00,$E7,$00,$00          ; F807
spr_set_12_pose_01
        FCB    $01                      ; F80B  1 part
        FCB    $00,$E8,$00,$00          ; F80C
spr_set_12_pose_02
        FCB    $01                      ; F810  1 part
        FCB    $00,$E9,$00,$00          ; F811
spr_set_12_pose_03
        FCB    $01                      ; F815  1 part
        FCB    $00,$EA,$00,$00          ; F816
spr_set_12_pose_04
        FCB    $01                      ; F81A  1 part
        FCB    $00,$EB,$00,$00          ; F81B
spr_set_12_pose_05
        FCB    $01                      ; F81F  1 part
        FCB    $00,$EC,$00,$00          ; F820
spr_set_12_pose_06
        FCB    $01                      ; F824  1 part
        FCB    $00,$ED,$00,$00          ; F825
spr_set_12_pose_07
        FCB    $01                      ; F829  1 part
        FCB    $00,$EE,$00,$00          ; F82A
spr_set_12_pose_08
        FCB    $01                      ; F82E  1 part
        FCB    $00,$EF,$00,$00          ; F82F
spr_set_12_pose_09
        FCB    $01                      ; F833  1 part
        FCB    $00,$F0,$00,$00          ; F834
spr_set_12_pose_0A
        FCB    $01                      ; F838  1 part
        FCB    $00,$F1,$00,$00          ; F839
spr_set_12_pose_0B
        FCB    $01                      ; F83D  1 part
        FCB    $00,$F2,$00,$00          ; F83E
spr_set_12_pose_0C
        FCB    $01                      ; F842  1 part
        FCB    $00,$F3,$00,$00          ; F843
spr_set_12_pose_0D
        FCB    $01                      ; F847  1 part
        FCB    $00,$F4,$00,$00          ; F848
spr_set_12_pose_0E
        FCB    $01                      ; F84C  1 part
        FCB    $00,$F5,$00,$00          ; F84D
spr_set_12_pose_0F
        FCB    $01                      ; F851  1 part
        FCB    $00,$F6,$00,$00          ; F852
spr_set_12_pose_10
        FCB    $01                      ; F856  1 part
        FCB    $00,$F7,$00,$00          ; F857
spr_set_12_pose_11
        FCB    $01                      ; F85B  1 part
        FCB    $80,$F8,$00,$10          ; F85C
spr_set_12_pose_12
        FCB    $02                      ; F860  2 parts
        FCB    $00,$FA,$F8,$08          ; F861
        FCB    $00,$FB,$08,$08          ; F865
spr_set_12_pose_13
        FCB    $02                      ; F869  2 parts
        FCB    $00,$FE,$08,$18          ; F86A
        FCB    $00,$FF,$00,$08          ; F86E
spr_set_12_pose_14
        FCB    $01                      ; F872  1 part
        FCB    $80,$FC,$00,$10          ; F873
spr_set_12_pose_15
        FCB    $01                      ; F877  1 part
        FCB    $03,$F7,$00,$10          ; F878
spr_set_12_pose_16
        FCB    $02                      ; F87C  2 parts
        FCB    $0A,$AE,$F8,$08          ; F87D
        FCB    $0A,$AF,$08,$08          ; F881

* Pose table of set 13: 1 poses, 00-00.
spr_set_13
        FDB    spr_set_13_pose_00       ; F885  pose 00
spr_set_13_pose_00
        FCB    $03                      ; F887  3 parts
        FCB    $86,$FA,$F0,$00          ; F888
        FCB    $86,$FC,$00,$00          ; F88C
        FCB    $86,$FE,$10,$00          ; F890

* Pose table of set 14: 6 poses, 00-05.
spr_set_14
        FDB    spr_set_14_pose_00       ; F894  pose 00
        FDB    spr_set_14_pose_01       ; F896
        FDB    spr_set_14_pose_02       ; F898
        FDB    spr_set_14_pose_03       ; F89A
        FDB    spr_set_14_pose_04       ; F89C
        FDB    spr_set_14_pose_05       ; F89E
spr_set_14_pose_00
        FCB    $05                      ; F8A0  5 parts
        FCB    $8E,$46,$E0,$F0          ; F8A1
        FCB    $8E,$48,$F0,$F0          ; F8A5
        FCB    $8E,$4A,$00,$F0          ; F8A9
        FCB    $8E,$4C,$10,$F0          ; F8AD
        FCB    $8E,$4E,$20,$F0          ; F8B1
spr_set_14_pose_01
        FCB    $26                      ; F8B5  6 parts, shared shape
        FDB    spr_shape_F8C4           ; F8B6
        FCB    $0E,$5C,$0E,$5D,$0E,$5D,$0E,$5D,$0E,$5D,$0E,$45 ; F8B8

* Shape of 6 parts (dx, dy), used by 5 poses.
spr_shape_F8C4
        FCB    $DA,$08,$EA,$08,$FA,$08,$0A,$08,$1A,$08,$2A,$08 ; F8C4
spr_set_14_pose_02
        FCB    $26                      ; F8D0  6 parts, shared shape
        FDB    spr_shape_F8C4           ; F8D1
        FCB    $0E,$50,$0E,$54,$0E,$54,$0E,$54,$0E,$54,$0E,$58 ; F8D3
spr_set_14_pose_03
        FCB    $26                      ; F8DF  6 parts, shared shape
        FDB    spr_shape_F8C4           ; F8E0
        FCB    $0E,$51,$0E,$55,$0E,$55,$0E,$55,$0E,$55,$0E,$59 ; F8E2
spr_set_14_pose_04
        FCB    $26                      ; F8EE  6 parts, shared shape
        FDB    spr_shape_F8C4           ; F8EF
        FCB    $0E,$52,$0E,$56,$0E,$56,$0E,$56,$0E,$56,$0E,$5A ; F8F1
spr_set_14_pose_05
        FCB    $26                      ; F8FD  6 parts, shared shape
        FDB    spr_shape_F8C4           ; F8FE
        FCB    $0E,$53,$0E,$57,$0E,$57,$0E,$57,$0E,$57,$0E,$5B ; F900

* Pose table of set 15: 4 poses, 00-03.
spr_set_15
        FDB    spr_set_15_pose_00       ; F90C  pose 00
        FDB    spr_set_15_pose_01       ; F90E
        FDB    spr_set_15_pose_02       ; F910
        FDB    spr_set_15_pose_03       ; F912
spr_set_15_pose_00
        FCB    $22                      ; F914  2 parts, shared shape
        FDB    spr_shape_F91B           ; F915
        FCB    $0A,$F4,$0A,$F6          ; F917

* Shape of 2 parts (dx, dy), used by 3 poses.
spr_shape_F91B
        FCB    $F8,$00,$08,$00          ; F91B
spr_set_15_pose_01
        FCB    $22                      ; F91F  2 parts, shared shape
        FDB    spr_shape_F91B           ; F920
        FCB    $0A,$F5,$0A,$F7          ; F922
spr_set_15_pose_02
        FCB    $22                      ; F926  2 parts, shared shape
        FDB    spr_shape_F91B           ; F927
        FCB    $0A,$F9,$0A,$F8          ; F929
spr_set_15_pose_03
        FCB    $09                      ; F92D  9 parts
        FCB    $0A,$FA,$F8,$48          ; F92E
        FCB    $0A,$FA,$F8,$38          ; F932
        FCB    $0A,$FA,$F8,$28          ; F936
        FCB    $8A,$FC,$F8,$10          ; F93A
        FCB    $0A,$FB,$08,$48          ; F93E
        FCB    $0A,$FB,$08,$38          ; F942
        FCB    $0A,$FB,$08,$28          ; F946
        FCB    $0A,$FB,$08,$18          ; F94A
        FCB    $0A,$FE,$08,$08          ; F94E

* Pose table of set 16: 4 poses, 00-03.
spr_set_16
        FDB    spr_set_16_pose_00       ; F952  pose 00
        FDB    spr_set_16_pose_01       ; F954
        FDB    spr_set_16_pose_02       ; F956
        FDB    spr_set_16_pose_03       ; F958
spr_set_16_pose_00
        FCB    $03                      ; F95A  3 parts
        FCB    $82,$C6,$F0,$00          ; F95B
        FCB    $82,$C8,$00,$00          ; F95F
        FCB    $82,$CA,$10,$00          ; F963
spr_set_16_pose_01
        FCB    $06                      ; F967  6 parts
        FCB    $82,$CC,$F0,$08          ; F968
        FCB    $02,$D5,$F0,$F0          ; F96C
        FCB    $82,$CE,$00,$18          ; F970
        FCB    $82,$D0,$00,$F8          ; F974
        FCB    $82,$D2,$10,$08          ; F978
        FCB    $02,$D4,$10,$F0          ; F97C
spr_set_16_pose_02
        FCB    $07                      ; F980  7 parts
        FCB    $82,$D6,$F0,$10          ; F981
        FCB    $82,$D8,$F0,$F0          ; F985
        FCB    $82,$DA,$00,$10          ; F989
        FCB    $82,$DC,$00,$F0          ; F98D
        FCB    $82,$DE,$10,$10          ; F991
        FCB    $82,$E0,$10,$F0          ; F995
        FCB    $02,$C5,$20,$E8          ; F999
spr_set_16_pose_03
        FCB    $04                      ; F99D  4 parts
        FCB    $02,$E6,$E8,$08          ; F99E
        FCB    $82,$E2,$F8,$00          ; F9A2
        FCB    $82,$E4,$08,$00          ; F9A6
        FCB    $02,$E7,$18,$08          ; F9AA

* Pose table of set 17: 3 poses, 00-02.
spr_set_17
        FDB    spr_set_17_pose_00       ; F9AE  pose 00
        FDB    spr_set_17_pose_01       ; F9B0
        FDB    spr_set_17_pose_02       ; F9B2
spr_set_17_pose_00
        FCB    $08                      ; F9B4  8 parts
        FCB    $8E,$5E,$08,$00          ; F9B5
        FCB    $8E,$64,$18,$00          ; F9B9
        FCB    $0E,$71,$28,$F8          ; F9BD
        FCB    $8E,$60,$F0,$F0          ; F9C1
        FCB    $0E,$62,$F0,$D8          ; F9C5
        FCB    $0E,$63,$E0,$D8          ; F9C9
        FCB    $0E,$77,$D8,$D8          ; F9CD
        FCB    $0E,$7C,$C8,$D0          ; F9D1
spr_set_17_pose_01
        FCB    $0A                      ; F9D5  10 parts
        FCB    $8E,$66,$10,$F8          ; F9D6
        FCB    $8E,$68,$20,$F8          ; F9DA
        FCB    $8E,$6A,$D8,$E0          ; F9DE
        FCB    $8E,$6C,$E8,$F0          ; F9E2
        FCB    $0E,$70,$E8,$D8          ; F9E6
        FCB    $8E,$6E,$F8,$F0          ; F9EA
        FCB    $0E,$77,$C8,$D0          ; F9EE
        FCB    $0E,$77,$B8,$C8          ; F9F2
        FCB    $0E,$77,$A8,$C0          ; F9F6
        FCB    $0E,$7C,$98,$B8          ; F9FA
spr_set_17_pose_02
        FCB    $08                      ; F9FE  8 parts
        FCB    $8E,$78,$10,$00          ; F9FF
        FCB    $8E,$7A,$20,$00          ; FA03
        FCB    $8E,$72,$E8,$F0          ; FA07
        FCB    $0E,$76,$E8,$D8          ; FA0B
        FCB    $8E,$74,$F8,$F0          ; FA0F
        FCB    $0E,$77,$D8,$D8          ; FA13
        FCB    $0E,$77,$C8,$D0          ; FA17
        FCB    $0E,$7C,$B8,$C8          ; FA1B

* Pose table of set 18: 3 poses, 00-02.
spr_set_18
        FDB    spr_set_18_pose_00       ; FA1F  pose 00
        FDB    spr_set_18_pose_01       ; FA21
        FDB    spr_set_18_pose_02       ; FA23
spr_set_18_pose_00
        FCB    $0C                      ; FA25  12 parts
        FCB    $82,$46,$E8,$50          ; FA26
        FCB    $82,$48,$E8,$30          ; FA2A
        FCB    $82,$4A,$E8,$10          ; FA2E
        FCB    $82,$4C,$F8,$50          ; FA32
        FCB    $82,$4E,$F8,$30          ; FA36
        FCB    $82,$50,$F8,$10          ; FA3A
        FCB    $C2,$4C,$08,$50          ; FA3E
        FCB    $C2,$4E,$08,$30          ; FA42
        FCB    $C2,$50,$08,$10          ; FA46
        FCB    $C2,$46,$18,$50          ; FA4A
        FCB    $C2,$48,$18,$30          ; FA4E
        FCB    $C2,$4A,$18,$10          ; FA52
spr_set_18_pose_01
        FCB    $06                      ; FA56  6 parts
        FCB    $82,$3A,$E8,$50          ; FA57
        FCB    $82,$3C,$E8,$30          ; FA5B
        FCB    $82,$3E,$E8,$10          ; FA5F
        FCB    $C2,$3A,$18,$50          ; FA63
        FCB    $C2,$3C,$18,$30          ; FA67
        FCB    $C2,$3E,$18,$10          ; FA6B
spr_set_18_pose_02
        FCB    $06                      ; FA6F  6 parts
        FCB    $82,$40,$E8,$50          ; FA70
        FCB    $82,$42,$E8,$30          ; FA74
        FCB    $82,$44,$E8,$10          ; FA78
        FCB    $C2,$40,$18,$50          ; FA7C
        FCB    $C2,$42,$18,$30          ; FA80
        FCB    $C2,$44,$18,$10          ; FA84

* Pose table of set 19: 2 poses, 00-01.
spr_set_19
        FDB    spr_set_19_pose_00       ; FA88  pose 00
        FDB    spr_set_19_pose_01       ; FA8A
spr_set_19_pose_00
        FCB    $0A                      ; FA8C  10 parts
        FCB    $02,$EC,$F0,$48          ; FA8D
        FCB    $02,$EC,$F0,$38          ; FA91
        FCB    $82,$EC,$F0,$20          ; FA95
        FCB    $02,$F2,$F0,$08          ; FA99
        FCB    $82,$E8,$00,$40          ; FA9D
        FCB    $82,$EE,$00,$20          ; FAA1
        FCB    $02,$F3,$00,$08          ; FAA5
        FCB    $82,$EA,$10,$40          ; FAA9
        FCB    $82,$F0,$10,$20          ; FAAD
        FCB    $02,$F4,$10,$08          ; FAB1
spr_set_19_pose_01
        FCB    $06                      ; FAB5  6 parts
        FCB    $82,$F6,$F0,$40          ; FAB6
        FCB    $82,$F8,$F0,$20          ; FABA
        FCB    $02,$F5,$F0,$08          ; FABE
        FCB    $82,$FA,$10,$40          ; FAC2
        FCB    $82,$FC,$10,$20          ; FAC6
        FCB    $02,$FE,$10,$08          ; FACA

* Pose table of set 1A: 4 poses, 00-03.
spr_set_1A
        FDB    spr_set_1A_pose_00       ; FACE  pose 00
        FDB    spr_set_1A_pose_01       ; FAD0
        FDB    spr_set_1A_pose_02       ; FAD2
        FDB    spr_set_1A_pose_03       ; FAD4
spr_set_1A_pose_00
        FCB    $C2,$8A,$A0              ; FAD6  2 parts, common attribute, tiles count up
        FCB    $F8,$10,$08,$10          ; FAD9
spr_set_1A_pose_01
        FCB    $04                      ; FADD  4 parts
        FCB    $0E,$DC,$F8,$18          ; FADE
        FCB    $0E,$DA,$F8,$08          ; FAE2
        FCB    $0E,$DE,$08,$18          ; FAE6
        FCB    $0E,$DB,$08,$08          ; FAEA
spr_set_1A_pose_02
        FCB    $03                      ; FAEE  3 parts
        FCB    $0D,$FB,$00,$38          ; FAEF
        FCB    $0D,$FC,$00,$28          ; FAF3
        FCB    $8E,$DE,$00,$10          ; FAF7
spr_set_1A_pose_03
        FCB    $03                      ; FAFB  3 parts
        FCB    $0D,$FD,$00,$38          ; FAFC
        FCB    $0D,$FE,$00,$28          ; FB00
        FCB    $8E,$DC,$00,$10          ; FB04

* Pose table of set 1B: 7 poses, 00-06.
spr_set_1B
        FDB    spr_set_1B_pose_00       ; FB08  pose 00
        FDB    spr_set_1B_pose_01       ; FB0A
        FDB    spr_set_1B_pose_02       ; FB0C
        FDB    spr_set_1B_pose_03       ; FB0E
        FDB    spr_set_1B_pose_04       ; FB10
        FDB    spr_set_1B_pose_05       ; FB12
        FDB    spr_set_1B_pose_06       ; FB14
spr_set_1B_pose_00
        FCB    $02                      ; FB16  2 parts
        FCB    $0E,$DA,$F8,$08          ; FB17
        FCB    $0E,$DB,$08,$08          ; FB1B
spr_set_1B_pose_01
        FCB    $02                      ; FB1F  2 parts
        FCB    $8E,$DC,$F8,$10          ; FB20
        FCB    $8E,$DE,$08,$10          ; FB24
spr_set_1B_pose_02
        FCB    $03                      ; FB28  3 parts
        FCB    $8E,$E8,$08,$F0          ; FB29
        FCB    $0E,$EB,$18,$F8          ; FB2D
        FCB    $0E,$EC,$18,$E8          ; FB31
spr_set_1B_pose_03
        FCB    $26                      ; FB35  6 parts, shared shape
        FDB    spr_shape_FB44           ; FB36
        FCB    $0E,$F1,$8E,$F2,$0E,$F5,$8E,$F6,$8E,$F8,$0E,$FA ; FB38

* Shape of 6 parts (dx, dy), used by 2 poses.
spr_shape_FB44
        FCB    $08,$F8,$08,$E0,$18,$F8,$18,$E0,$28,$F0,$28,$D8 ; FB44
spr_set_1B_pose_04
        FCB    $26                      ; FB50  6 parts, shared shape
        FDB    spr_shape_FB44           ; FB51
        FCB    $0E,$E3,$8E,$E4,$0E,$E7,$8E,$E8,$8E,$EA,$0E,$EC ; FB53
spr_set_1B_pose_05
        FCB    $28                      ; FB5F  8 parts, shared shape
        FDB    spr_shape_FB72           ; FB60
        FCB    $8E,$EE,$0E,$FB,$8E,$F0,$8E,$F2,$8E,$F4,$8E,$F6,$8E,$F8,$0E,$FA ; FB62

* Shape of 8 parts (dx, dy), used by 2 poses.
spr_shape_FB72
        FCB    $08,$F0,$08,$D8,$18,$F0,$18,$D0,$28,$F0,$28,$D0,$38,$E0,$38,$C8 ; FB72
spr_set_1B_pose_06
        FCB    $28                      ; FB82  8 parts, shared shape
        FDB    spr_shape_FB72           ; FB83
        FCB    $8E,$E0,$0E,$ED,$8E,$E2,$8E,$E4,$8E,$E6,$8E,$E8,$8E,$EA,$0E,$EC ; FB85

* Pose table of set 1C: 4 poses, 00-03.
spr_set_1C
        FDB    spr_set_1C_pose_00       ; FB95  pose 00
        FDB    spr_set_1C_pose_01       ; FB97
        FDB    spr_set_1C_pose_02       ; FB99
        FDB    spr_set_1C_pose_03       ; FB9B
spr_set_1C_pose_00
        FCB    $0C                      ; FB9D  12 parts
        FCB    $85,$EC,$F0,$40          ; FB9E
        FCB    $05,$F2,$F0,$28          ; FBA2
        FCB    $05,$F2,$F0,$18          ; FBA6
        FCB    $05,$F4,$F0,$08          ; FBAA
        FCB    $85,$EE,$00,$40          ; FBAE
        FCB    $05,$EF,$00,$28          ; FBB2
        FCB    $05,$EF,$00,$18          ; FBB6
        FCB    $05,$F5,$00,$08          ; FBBA
        FCB    $85,$F0,$10,$40          ; FBBE
        FCB    $05,$F1,$10,$28          ; FBC2
        FCB    $05,$F1,$10,$18          ; FBC6
        FCB    $05,$F6,$10,$08          ; FBCA
spr_set_1C_pose_01
        FCB    $0C                      ; FBCE  12 parts
        FCB    $85,$EC,$F0,$40          ; FBCF
        FCB    $05,$F2,$F0,$28          ; FBD3
        FCB    $05,$F2,$F0,$18          ; FBD7
        FCB    $05,$F4,$F0,$08          ; FBDB
        FCB    $85,$EE,$00,$40          ; FBDF
        FCB    $05,$EF,$00,$28          ; FBE3
        FCB    $05,$EF,$00,$18          ; FBE7
        FCB    $05,$F5,$00,$08          ; FBEB
        FCB    $85,$EA,$10,$40          ; FBEF
        FCB    $05,$EB,$10,$28          ; FBF3
        FCB    $05,$EB,$10,$18          ; FBF7
        FCB    $05,$F3,$10,$08          ; FBFB
spr_set_1C_pose_02
        FCB    $0D                      ; FBFF  13 parts
        FCB    $85,$EC,$F0,$40          ; FC00
        FCB    $05,$F2,$F0,$28          ; FC04
        FCB    $05,$F2,$F0,$18          ; FC08
        FCB    $05,$F4,$F0,$08          ; FC0C
        FCB    $85,$F8,$00,$40          ; FC10
        FCB    $05,$F9,$00,$28          ; FC14
        FCB    $05,$F9,$00,$18          ; FC18
        FCB    $05,$F7,$00,$08          ; FC1C
        FCB    $05,$FA,$10,$48          ; FC20
        FCB    $05,$FB,$10,$38          ; FC24
        FCB    $05,$FB,$10,$28          ; FC28
        FCB    $05,$FB,$10,$18          ; FC2C
        FCB    $05,$FE,$10,$08          ; FC30
spr_set_1C_pose_03
        FCB    $08                      ; FC34  8 parts
        FCB    $85,$FC,$F0,$40          ; FC35
        FCB    $05,$FD,$F0,$28          ; FC39
        FCB    $05,$FD,$F0,$18          ; FC3D
        FCB    $05,$FF,$F0,$08          ; FC41
        FCB    $85,$FA,$00,$40          ; FC45
        FCB    $05,$FB,$00,$28          ; FC49
        FCB    $05,$FB,$00,$18          ; FC4D
        FCB    $05,$FE,$00,$08          ; FC51

* Pose table of set 1D: 1 poses, 00-00.
spr_set_1D
        FDB    spr_set_1D_pose_00       ; FC55  pose 00
spr_set_1D_pose_00
        FCB    $06                      ; FC57  6 parts
        FCB    $0B,$F7,$D8,$F0          ; FC58
        FCB    $0B,$F8,$E8,$F0          ; FC5C
        FCB    $8B,$FA,$F8,$08          ; FC60
        FCB    $0B,$F9,$F8,$F0          ; FC64
        FCB    $8B,$FC,$08,$08          ; FC68
        FCB    $0B,$FE,$18,$10          ; FC6C

* Pose table of set 1E: 5 poses, 00-04.
spr_set_1E
        FDB    spr_set_1E_pose_00       ; FC70  pose 00
        FDB    spr_set_1E_pose_01       ; FC72
        FDB    spr_set_1E_pose_02       ; FC74
        FDB    spr_set_1E_pose_03       ; FC76
        FDB    spr_set_1E_pose_04       ; FC78
spr_set_1E_pose_00
        FCB    $11                      ; FC7A  17 parts
        FCB    $0F,$4A,$F0,$48          ; FC7B
        FCB    $0F,$4A,$F0,$38          ; FC7F
        FCB    $0F,$4A,$F0,$28          ; FC83
        FCB    $0F,$4A,$F0,$18          ; FC87
        FCB    $0F,$4A,$F0,$08          ; FC8B
        FCB    $0F,$68,$F0,$F8          ; FC8F
        FCB    $0F,$4A,$00,$48          ; FC93
        FCB    $0F,$4B,$00,$38          ; FC97
        FCB    $0F,$4C,$00,$28          ; FC9B
        FCB    $0F,$4D,$00,$18          ; FC9F
        FCB    $0F,$4A,$00,$08          ; FCA3
        FCB    $0F,$69,$00,$F8          ; FCA7
        FCB    $0F,$4A,$10,$48          ; FCAB
        FCB    $0F,$4A,$10,$38          ; FCAF
        FCB    $0F,$4A,$10,$28          ; FCB3
        FCB    $0F,$4A,$10,$18          ; FCB7
        FCB    $0F,$4A,$10,$08          ; FCBB
spr_set_1E_pose_01
        FCB    $0D                      ; FCBF  13 parts
        FCB    $8F,$4E,$F0,$40          ; FCC0
        FCB    $8F,$50,$F0,$20          ; FCC4
        FCB    $0F,$59,$F0,$08          ; FCC8
        FCB    $0F,$6A,$F0,$F8          ; FCCC
        FCB    $8F,$52,$00,$40          ; FCD0
        FCB    $8F,$54,$00,$20          ; FCD4
        FCB    $0F,$5A,$00,$08          ; FCD8
        FCB    $0F,$6B,$00,$F8          ; FCDC
        FCB    $0F,$4A,$10,$48          ; FCE0
        FCB    $0F,$56,$10,$38          ; FCE4
        FCB    $8F,$57,$10,$20          ; FCE8
        FCB    $0F,$4A,$10,$08          ; FCEC
        FCB    $0F,$6C,$10,$F8          ; FCF0
spr_set_1E_pose_02
        FCB    $10                      ; FCF4  16 parts
        FCB    $0F,$4E,$F0,$48          ; FCF5
        FCB    $0F,$5B,$F0,$38          ; FCF9
        FCB    $8F,$5C,$F0,$20          ; FCFD
        FCB    $0F,$5E,$F0,$08          ; FD01
        FCB    $8F,$6E,$F0,$F0          ; FD05
        FCB    $0F,$5F,$00,$48          ; FD09
        FCB    $0F,$60,$00,$58          ; FD0D
        FCB    $0F,$63,$00,$18          ; FD11
        FCB    $0F,$64,$00,$08          ; FD15
        FCB    $0F,$6D,$00,$F8          ; FD19
        FCB    $0F,$61,$10,$48          ; FD1D
        FCB    $0F,$62,$10,$38          ; FD21
        FCB    $0F,$65,$10,$28          ; FD25
        FCB    $0F,$66,$10,$18          ; FD29
        FCB    $0F,$67,$10,$08          ; FD2D
        FCB    $8F,$70,$10,$F0          ; FD31
spr_set_1E_pose_03
        FCB    $0C                      ; FD35  12 parts
        FCB    $0F,$4E,$F0,$48          ; FD36
        FCB    $8F,$72,$F0,$30          ; FD3A
        FCB    $8F,$74,$F0,$10          ; FD3E
        FCB    $8F,$80,$F0,$F0          ; FD42
        FCB    $8F,$76,$00,$40          ; FD46
        FCB    $8F,$78,$00,$20          ; FD4A
        FCB    $0F,$7F,$00,$08          ; FD4E
        FCB    $8F,$82,$00,$F0          ; FD52
        FCB    $8F,$7A,$10,$40          ; FD56
        FCB    $8F,$7C,$10,$20          ; FD5A
        FCB    $0F,$7E,$10,$08          ; FD5E
        FCB    $8F,$84,$10,$F0          ; FD62
spr_set_1E_pose_04
        FCB    $C3,$8F,$80              ; FD66  3 parts, common attribute, tiles count up
        FCB    $F0,$F0,$00,$F0,$10,$F0  ; FD69

* Pose table of set 20: 9 poses, 00-08.
spr_set_20
        FDB    spr_set_20_pose_00       ; FD6F  pose 00
        FDB    spr_set_20_pose_01       ; FD71
        FDB    spr_set_20_pose_02       ; FD73
        FDB    spr_set_20_pose_03       ; FD75
        FDB    spr_set_20_pose_04       ; FD77
        FDB    spr_set_20_pose_05       ; FD79
        FDB    spr_set_20_pose_06       ; FD7B
        FDB    spr_set_20_pose_07       ; FD7D
        FDB    spr_set_20_pose_08       ; FD7F  pose 08
spr_set_20_pose_00
        FCB    $02                      ; FD81  2 parts
        FCB    $04,$F9,$00,$00          ; FD82
        FCB    $02,$FF,$00,$D8          ; FD86
spr_set_20_pose_01
        FCB    $01                      ; FD8A  1 part
        FCB    $03,$FD,$00,$00          ; FD8B
spr_set_20_pose_02
        FCB    $02                      ; FD8F  2 parts
        FCB    $84,$FA,$F8,$00          ; FD90
        FCB    $84,$FC,$08,$00          ; FD94
spr_set_20_pose_03
        FCB    $01                      ; FD98  1 part
        FCB    $03,$F9,$00,$00          ; FD99
spr_set_20_pose_04
        FCB    $01                      ; FD9D  1 part
        FCB    $03,$FA,$00,$00          ; FD9E
spr_set_20_pose_05
        FCB    $01                      ; FDA2  1 part
        FCB    $03,$FB,$00,$00          ; FDA3
spr_set_20_pose_06
        FCB    $01                      ; FDA7  1 part
        FCB    $03,$FC,$00,$00          ; FDA8
spr_set_20_pose_07
        FCB    $01                      ; FDAC  1 part
        FCB    $03,$FD,$00,$00          ; FDAD
spr_set_20_pose_08
        FCB    $01                      ; FDB1  1 part
        FCB    $03,$FE,$00,$00          ; FDB2

* Pose table of set 21: 1 poses, 00-00.
spr_set_21
        FDB    spr_set_21_pose_00       ; FDB6  pose 00
spr_set_21_pose_00
        FCB    $09                      ; FDB8  9 parts
        FCB    $03,$E8,$F0,$08          ; FDB9
        FCB    $03,$E9,$00,$08          ; FDBD
        FCB    $03,$EA,$10,$08          ; FDC1
        FCB    $03,$E8,$00,$18          ; FDC5
        FCB    $03,$E9,$10,$18          ; FDC9
        FCB    $03,$EA,$20,$18          ; FDCD
        FCB    $03,$E8,$10,$28          ; FDD1
        FCB    $03,$E9,$20,$28          ; FDD5
        FCB    $03,$EA,$30,$28          ; FDD9

* Pose table of set 1F: 26 poses, 00-19.
spr_set_1F
        FDB    spr_set_1F_pose_00       ; FDDD  pose 00
        FDB    spr_set_1F_pose_01       ; FDDF
        FDB    spr_set_1F_pose_02       ; FDE1
        FDB    spr_set_1F_pose_03       ; FDE3
        FDB    spr_set_1F_pose_04       ; FDE5
        FDB    spr_set_1F_pose_05       ; FDE7
        FDB    spr_set_1F_pose_06       ; FDE9
        FDB    spr_set_1F_pose_07       ; FDEB
        FDB    spr_set_1F_pose_08       ; FDED  pose 08
        FDB    spr_set_1F_pose_09       ; FDEF
        FDB    spr_set_1F_pose_0A       ; FDF1
        FDB    spr_set_1F_pose_0B       ; FDF3
        FDB    spr_set_1F_pose_0C       ; FDF5
        FDB    spr_set_1F_pose_0D       ; FDF7
        FDB    spr_set_1F_pose_0E       ; FDF9
        FDB    spr_set_1F_pose_0F       ; FDFB
        FDB    spr_set_1F_pose_10       ; FDFD  pose 10
        FDB    spr_set_1F_pose_11       ; FDFF
        FDB    spr_set_1F_pose_12       ; FE01
        FDB    spr_set_1F_pose_13       ; FE03
        FDB    spr_set_1F_pose_14       ; FE05
        FDB    spr_set_1F_pose_15       ; FE07
        FDB    spr_set_1F_pose_16       ; FE09
        FDB    spr_set_1F_pose_17       ; FE0B
        FDB    spr_set_1F_pose_18       ; FE0D  pose 18
        FDB    spr_set_1F_pose_19       ; FE0F
spr_set_1F_pose_00
        FCB    $23                      ; FE11  3 parts, shared shape
        FDB    spr_shape_FE1A           ; FE12
        FCB    $8F,$CA,$8F,$CC,$0F,$D9  ; FE14

* Shape of 3 parts (dx, dy), used by 2 poses.
spr_shape_FE1A
        FCB    $00,$30,$00,$10,$10,$30  ; FE1A
spr_set_1F_pose_01
        FCB    $E3,$8F,$CE              ; FE20  3 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_FE1A           ; FE23
spr_set_1F_pose_02
        FCB    $03                      ; FE25  3 parts
        FCB    $8F,$D4,$00,$10          ; FE26
        FCB    $8F,$D6,$10,$20          ; FE2A
        FCB    $0F,$D8,$10,$08          ; FE2E
spr_set_1F_pose_03
        FCB    $07                      ; FE32  7 parts
        FCB    $AF,$E2,$08,$20          ; FE33
        FCB    $2F,$E7,$08,$08          ; FE37
        FCB    $AF,$E4,$18,$20          ; FE3B
        FCB    $2F,$E6,$18,$08          ; FE3F
        FCB    $8F,$DE,$00,$20          ; FE43
        FCB    $0F,$E0,$00,$08          ; FE47
        FCB    $0F,$DD,$10,$28          ; FE4B
spr_set_1F_pose_04
        FCB    $26                      ; FE4F  6 parts, shared shape
        FDB    spr_shape_FE5E           ; FE50
        FCB    $AF,$E8,$A7,$02,$A7,$04,$A7,$06,$8F,$DA,$0F,$DC ; FE52

* Shape of 6 parts (dx, dy), used by 2 poses.
spr_shape_FE5E
        FCB    $F8,$30,$F8,$10,$08,$30,$08,$10,$FC,$2E,$FC,$16 ; FE5E
spr_set_1F_pose_05
        FCB    $26                      ; FE6A  6 parts, shared shape
        FDB    spr_shape_FE5E           ; FE6B
        FCB    $AF,$E8,$A7,$10,$A7,$04,$A7,$12,$8F,$DA,$0F,$DC ; FE6D
spr_set_1F_pose_06
        FCB    $27                      ; FE79  7 parts, shared shape
        FDB    spr_shape_FE8A           ; FE7A
        FCB    $AF,$EA,$A7,$0A,$27,$0C,$2F,$E1,$A7,$0E,$8F,$DA,$0F,$DC ; FE7C

* Shape of 7 parts (dx, dy), used by 2 poses.
spr_shape_FE8A
        FCB    $F8,$30,$F8,$10,$08,$38,$08,$28,$08,$10,$FD,$2E,$FD,$16 ; FE8A
spr_set_1F_pose_07
        FCB    $27                      ; FE98  7 parts, shared shape
        FDB    spr_shape_FE8A           ; FE99
        FCB    $AF,$EA,$A7,$14,$27,$0C,$2F,$E1,$A7,$16,$8F,$DA,$0F,$DC ; FE9B
spr_set_1F_pose_08
        FCB    $C4,$83,$48              ; FEA9  4 parts, common attribute, tiles count up

* Shape of 4 parts (dx, dy), used by 3 poses; these are the coordinates of the record before.
spr_shape_FEAC
        FCB    $F8,$30,$F8,$10,$08,$30,$08,$10 ; FEAC
spr_set_1F_pose_09
        FCB    $A4,$83                  ; FEB4  4 parts, common attribute, shared shape
        FDB    spr_shape_FEAC           ; FEB6
        FCB    $48,$50,$4C,$52          ; FEB8
spr_set_1F_pose_0A
        FCB    $E4,$83,$54              ; FEBC  4 parts, common attribute, tiles count up, shared shape
        FDB    spr_shape_FEAC           ; FEBF
spr_set_1F_pose_0B
        FCB    $A4,$83                  ; FEC1  4 parts, common attribute, shared shape
        FDB    spr_shape_FEAC           ; FEC3
        FCB    $54,$5C,$58,$5E          ; FEC5
spr_set_1F_pose_0C
        FCB    $2A                      ; FEC9  10 parts, shared shape
        FDB    spr_shape_FEE0           ; FECA
        FCB    $1F,$EC,$9F,$F4,$1F,$EF,$1F,$F0,$9F,$F6,$1F,$F3,$83,$48,$83,$50 ; FECC
        FCB    $83,$4C,$83,$52          ; FEDC

* Shape of 10 parts (dx, dy), used by 2 poses.
spr_shape_FEE0
        FCB    $0A,$38,$0A,$20,$0A,$08,$1A,$38,$1A,$20,$1A,$08,$F8,$30,$F8,$10 ; FEE0
        FCB    $08,$30,$08,$10          ; FEF0
spr_set_1F_pose_0D
        FCB    $29                      ; FEF4  9 parts, shared shape
        FDB    spr_shape_FF09           ; FEF5
        FCB    $1F,$EC,$9F,$F4,$1F,$EF,$1F,$F0,$9F,$F6,$1F,$F3,$87,$F2,$87,$F4 ; FEF7
        FCB    $87,$F6                  ; FF07

* Shape of 9 parts (dx, dy), used by 2 poses.
spr_shape_FF09
        FCB    $0A,$38,$0A,$20,$0A,$08,$1A,$38,$1A,$20,$1A,$08,$08,$30,$08,$10 ; FF09
        FCB    $18,$30                  ; FF19
spr_set_1F_pose_0E
        FCB    $27                      ; FF1B  7 parts, shared shape
        FDB    spr_shape_FF2C           ; FF1C
        FCB    $9F,$EC,$9F,$EE,$9F,$F0,$9F,$F2,$87,$F8,$87,$FA,$87,$FC ; FF1E

* Shape of 7 parts (dx, dy), used by 4 poses.
spr_shape_FF2C
        FCB    $0A,$30,$0A,$10,$1A,$30,$1A,$10,$08,$30,$08,$10,$18,$30 ; FF2C
spr_set_1F_pose_0F
        FCB    $27                      ; FF3A  7 parts, shared shape
        FDB    spr_shape_FF2C           ; FF3B
        FCB    $9F,$EC,$9F,$EE,$9F,$F0,$9F,$F2,$87,$F2,$87,$F4,$87,$F6 ; FF3D
spr_set_1F_pose_10
        FCB    $2A                      ; FF4B  10 parts, shared shape
        FDB    spr_shape_FEE0           ; FF4C
        FCB    $0F,$EC,$8F,$F4,$0F,$EF,$0F,$F0,$8F,$F6,$0F,$F3,$83,$48,$83,$50 ; FF4E
        FCB    $83,$4C,$83,$52          ; FF5E
spr_set_1F_pose_11
        FCB    $29                      ; FF62  9 parts, shared shape
        FDB    spr_shape_FF09           ; FF63
        FCB    $0F,$EC,$8F,$F4,$0F,$EF,$0F,$F0,$8F,$F6,$0F,$F3,$87,$F2,$87,$F4 ; FF65
        FCB    $87,$F6                  ; FF75
spr_set_1F_pose_12
        FCB    $27                      ; FF77  7 parts, shared shape
        FDB    spr_shape_FF2C           ; FF78
        FCB    $8F,$EC,$8F,$EE,$8F,$F0,$8F,$F2,$87,$F8,$87,$FA,$87,$FC ; FF7A
spr_set_1F_pose_13
        FCB    $27                      ; FF88  7 parts, shared shape
        FDB    spr_shape_FF2C           ; FF89
        FCB    $8F,$EC,$8F,$EE,$8F,$F0,$8F,$F2,$87,$F2,$87,$F4,$87,$F6 ; FF8B
spr_set_1F_pose_14
        FCB    $26                      ; FF99  6 parts, shared shape
        FDB    spr_shape_FFA8           ; FF9A
        FCB    $1F,$EC,$9F,$F4,$1F,$EF,$1F,$F0,$9F,$F6,$1F,$F3 ; FF9C

* Shape of 6 parts (dx, dy), used by 2 poses.
spr_shape_FFA8
        FCB    $F8,$38,$F8,$20,$F8,$08,$08,$38,$08,$20,$08,$08 ; FFA8
spr_set_1F_pose_15
        FCB    $26                      ; FFB4  6 parts, shared shape
        FDB    spr_shape_FFA8           ; FFB5
        FCB    $0F,$EC,$8F,$F4,$0F,$EF,$0F,$F0,$8F,$F6,$0F,$F3 ; FFB7
spr_set_1F_pose_16
        FCB    $01                      ; FFC3  1 part
        FCB    $07,$FE,$00,$00          ; FFC4
spr_set_1F_pose_17
        FCB    $01                      ; FFC8  1 part
        FCB    $07,$FF,$00,$00          ; FFC9
spr_set_1F_pose_18
        FCB    $02                      ; FFCD  2 parts
        FCB    $18,$00,$F8,$00          ; FFCE
        FCB    $18,$01,$08,$00          ; FFD2
spr_set_1F_pose_19
        FCB    $02                      ; FFD6  2 parts
        FCB    $08,$02,$F8,$00          ; FFD7
        FCB    $08,$03,$08,$00          ; FFDB
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; FFDF  not used, no reference found

* HD63701Y0 vectors: IRQ2, CMI, TRAP, SIO, TOI, OCI, ICI, IRQ1, SWI, NMI, RESET.
        FDB    spr_irq2_unused          ; FFEA  IRQ2
        FDB    spr_cmi_unused           ; FFEC  CMI
        FDB    spr_trap_unused          ; FFEE  TRAP
        FDB    spr_sio_unused           ; FFF0  SIO
        FDB    spr_toi_unused           ; FFF2  TOI
        FDB    spr_oci_unused           ; FFF4  OCI
        FDB    spr_ici_unused           ; FFF6  ICI
        FDB    spr_irq1_unused          ; FFF8  IRQ1
        FDB    spr_swi_unused           ; FFFA  SWI
        FDB    spr_nmi                  ; FFFC  NMI
        FDB    spr_reset                ; FFFE  RESET
