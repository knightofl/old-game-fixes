* bank1_bank1_draw_list - starts at $4100

* Enter object X in the list of things to draw in this frame. In: X object. All registers kept.
* Ignored when 16 are listed already or when the pose is $7F (invisible).
draw_list_add
        PSHS   Y,B,A                    ; 4100 3426  keeps A, B and Y
        LDY    #draw_list               ; 4102 108e0381
        LDA    draw_list_n              ; 4106 b603a1  length in bytes = offset of the free place
        CMPA   #$20                     ; 4109 8120  $20 bytes = 16 pointers
        BCC    b1_loc_411C              ; 410B 240f  list full: this object is not drawn in this frame
        LDB    <<2,X                    ; 410D e602
        ANDB   #$7F                     ; 410F c47f  b7 of the pose is the facing
        CMPB   #$7F                     ; 4111 c17f
        BEQ    b1_loc_411C              ; 4113 2707  invisible
        STX    A,Y                      ; 4115 afa6
        ADDA   #$02                     ; 4117 8b02  one pointer = 2 bytes
        STA    draw_list_n              ; 4119 b703a1
b1_loc_411C
        PULS   A,B,Y,PC                 ; 411C 35a6

* Give the draw list to the sprite CPU: halt it, copy the camera position and 8 bytes per object into the shared RAM, let it run, NMI.
* Record: type, pose, x, y, z (words). b7 of the type = the pair is drawn in the colours of player 2 (see b1:41C2).
* Called once per frame of the main loop. Out: draw_list_n = 0.
draw_list_send
        PSHS   U                        ; 411E 3440
        LDA    <bank_shadow             ; 4120 963a  bits of the bank register that must stay as they are
        ORA    #$10                     ; 4122 8a10  b4 = halt the sprite CPU
        STA    <bank_shadow             ; 4124 973a
        STA    IO_BANKSWITCH            ; 4126 b73808
b1_loc_4129
        LDA    IO_EXTRA                 ; 4129 b63802  wait until it has stopped, only then the shared RAM may be used
        ANDA   #$10                     ; 412C 8410  b4 of IO_EXTRA = sprite CPU still running
        BNE    b1_loc_4129              ; 412E 26f9
        CLR    com_ram                  ; 4130 7f2000  0 = nothing to draw
        LDD    <cam_x                   ; 4133 dc3c  camera position goes along in every frame
        STD    com_cam_x                ; 4135 fd21f9
        LDD    <cam_y                   ; 4138 dc3f
        STD    com_cam_y                ; 413A fd21fb
        LDA    <cam_spare               ; 413D 962b  copied to $21FE; cam_spare is never written, so always 0
        STA    com_ram+$1FE             ; 413F b721fe
        CLR    com_sprite_n             ; 4142 7f21fd  no hardware sprites yet
        TST    draw_list_n              ; 4145 7d03a1
        LBEQ   b1_loc_41F3              ; 4148 102700a7  empty list: only the camera is sent
        LDY    #draw_list               ; 414C 108e0381
        LDU    #com_ram+$01             ; 4150 ce2001  first record behind the length byte
        CLRB                            ; 4153 5f  B = offset in draw_list
b1_loc_4154
        LDX    B,Y                      ; 4154 aea5  X = object, U = record in com_ram
        LDA    <<1,X                    ; 4156 a601  the 8 bytes of an ordinary object: type,
        STA    ,U                       ; 4158 a7c4
        LDA    <<2,X                    ; 415A a602  pose with facing in b7,
        STA    <<1,U                    ; 415C a741
        LDA    <<4,X                    ; 415E a604  x,
        STA    <<2,U                    ; 4160 a742
        LDA    <<5,X                    ; 4162 a605
        STA    <<3,U                    ; 4164 a743
        LDA    <<6,X                    ; 4166 a606  y (depth),
        STA    <<4,U                    ; 4168 a744
        LDA    <<7,X                    ; 416A a607
        STA    <<5,U                    ; 416C a745
        LDA    <<8,X                    ; 416E a608  z (height)
        STA    <<6,U                    ; 4170 a746
        LDA    <<9,X                    ; 4172 a609
        STA    <<7,U                    ; 4174 a747
        LDA    <$16,X                   ; 4176 a68816  b1 or b2 of +$16: drawn together with the partner at +$2D
        ANDA   #$06                     ; 4179 8406
        BEQ    b1_loc_418F              ; 417B 2712  b2, b1 clear: the object is drawn as itself
        LDX    <$2D,X                   ; 417D ae882d  type of the partner is sent instead of the own type
        LDA    <<1,X                    ; 4180 a601
        STA    ,U                       ; 4182 a7c4  the pose pictures of the partner's type show both persons
        LDA    <$16,X                   ; 4184 a68816  b1 set: pose of the partner as well
        ANDA   #$02                     ; 4187 8402
        BEQ    b1_loc_418F              ; 4189 2704
        LDA    <<2,X                    ; 418B a602  never in play: no code sets b1 of +$16, only b2 (92A3, 9ED2)
        STA    <<1,U                    ; 418D a741
b1_loc_418F
        LDX    B,Y                      ; 418F aea5  X was moved to the partner: back to the object
        LDA    <$1B,X                   ; 4191 a6881b  states 6, 8, $0A and 7 (types 4-7 only) are holds: look at the pair
        ANDA   #$3F                     ; 4194 843f
        CMPA   #$06                     ; 4196 8106  6 = holds somebody from the front
        BEQ    b1_loc_41B0              ; 4198 2716
        CMPA   #$0A                     ; 419A 810a  $0A = held from behind
        BEQ    b1_loc_41B0              ; 419C 2712
        CMPA   #$08                     ; 419E 8108  8 = attack during the hold
        BEQ    b1_loc_41B0              ; 41A0 270e
        CMPA   #$07                     ; 41A2 8107  7 = attack: only the grabbing enemies (types 4-7) appear with a partner
        BNE    b1_loc_41CE              ; 41A4 2628
        LDA    <<1,X                    ; 41A6 a601
        CMPA   #$04                     ; 41A8 8104
        BCS    b1_loc_41CE              ; 41AA 2522
        CMPA   #$08                     ; 41AC 8108
        BCC    b1_loc_41CE              ; 41AE 241e  type 8 and up: no pair
b1_loc_41B0
        LDA    <<1,X                    ; 41B0 a601  take the player of the pair: the object itself or its partner
        CMPA   #$02                     ; 41B2 8102
        BCC    b1_loc_41BF              ; 41B4 2409  the object is an enemy: the player is its partner
        LDA    <$16,X                   ; 41B6 a68816
        ANDA   #$06                     ; 41B9 8406
        BEQ    b1_loc_41CE              ; 41BB 2711  a player whose hold bits are clear stands alone
        BRA    b1_loc_41C2              ; 41BD 2003
b1_loc_41BF
        LDX    <$2D,X                   ; 41BF ae882d  X = player of the pair
b1_loc_41C2
        LDA    <<1,X                    ; 41C2 a601  type 1 = player 2: his colours are wanted
        CMPA   #$00                     ; 41C4 8100  type 0 (player 1) leaves b7 clear, anything else sets it
        BEQ    b1_loc_41CE              ; 41C6 2706
        LDA    ,U                       ; 41C8 a6c4
        ORA    #$80                     ; 41CA 8a80  b7 of the type tells the sprite CPU
        STA    ,U                       ; 41CC a7c4
b1_loc_41CE
        LDA    <<1,X                    ; 41CE a601  neither object of the pair is an enemy: b7 cleared again
        CMPA   #$02                     ; 41D0 8102
        BCC    b1_loc_41E3              ; 41D2 240f  the object is an enemy: b7 stays
        LDX    <$2D,X                   ; 41D4 ae882d  the object is a player: look at his partner
        LDA    <<1,X                    ; 41D7 a601
        CMPA   #$02                     ; 41D9 8102
        BCC    b1_loc_41E3              ; 41DB 2406  partner is an enemy: b7 stays
        LDA    ,U                       ; 41DD a6c4  two players, or no partner: plain type
        ANDA   #$7F                     ; 41DF 847f
        STA    ,U                       ; 41E1 a7c4
b1_loc_41E3
        LEAU   <<8,U                    ; 41E3 3348  next record, 8 bytes
        ADDB   #$02                     ; 41E5 cb02  next pointer
        CMPB   draw_list_n              ; 41E7 f103a1
        LBCS   b1_loc_4154              ; 41EA 1025ff66  more objects
        EXG    D,U                      ; 41EE 1e03  U was the end of the list; its low byte is 8 * records + 1
        STB    com_ram                  ; 41F0 f72000
b1_loc_41F3
        LDA    <bank_shadow             ; 41F3 963a
        ANDA   #$EF                     ; 41F5 84ef  let the sprite CPU run
        STA    <bank_shadow             ; 41F7 973a
        STA    IO_BANKSWITCH            ; 41F9 b73808
b1_loc_41FC
        LDA    IO_EXTRA                 ; 41FC b63802  wait until the sprite CPU runs again, or it would miss the NMI
        ANDA   #$10                     ; 41FF 8410
        BEQ    b1_loc_41FC              ; 4201 27f9
        STA    IO_SUB_NMI               ; 4203 b7380f  NMI starts its work on the list
        CLR    draw_list_n              ; 4206 7f03a1  list is empty for the next frame
        PULS   U,PC                     ; 4209 35c0
