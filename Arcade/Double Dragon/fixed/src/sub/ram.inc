* Hardware registers and RAM variables

P2DDR                   EQU    $0001
P4DDR                   EQU    $0005
PORT5                   EQU    $0015
P6DDR                   EQU    $0016
PORT6                   EQU    $0017
P5DDR                   EQU    $0020
obj_set                 EQU    $0040   ; input record +0: sprite set, b7 = other palette; also scratch for the record swap
obj_pose                EQU    $0041   ; input record +1: pose, b7 = mirrored, 7F = draw nothing
obj_x                   EQU    $0042   ; input record +2, word
obj_y                   EQU    $0044   ; input record +4, word: depth, the sort key
obj_z                   EQU    $0046   ; input record +6, word: height above the ground
pose_ptr                EQU    $0048   ; read pointer in the pose record
out_ptr                 EQU    $004A   ; next entry of com_sprites
shape_ptr               EQU    $004C   ; read pointer in a shared shape (dx/dy list)
pose_head               EQU    $004E   ; first byte of the pose record; index of the lower record while sorting
obj_index               EQU    $004F   ; offset of the current record in com_ram; while sorting: records were swapped
part_attr               EQU    $0050   ; attribute byte common to all parts
next_tile               EQU    $0051
tile_run                EQU    $0052   ; FF = tile numbers count up from next_tile
parts_left              EQU    $0053
mirror                  EQU    $0054   ; 08 = mirrored, the flip x bit of the sprite hardware
org_y                   EQU    $0056   ; word, obj_y + obj_z - camera y
org_x                   EQU    $0058   ; word, obj_x - camera x
shape_shared            EQU    $005A   ; FF = dx/dy come from shape_ptr
set_raw                 EQU    $005E   ; set number with b7
set_no                  EQU    $005F   ; set number without b7
out_y                   EQU    $0060   ; sprite byte 0
out_attr                EQU    $0061   ; sprite byte 1: b7 visible, b5-b4 size, b3 flip x, b2 flip y, b1 x overflow, b0 y overflow
out_color               EQU    $0062   ; sprite byte 2: b7-b4 colour, b3-b0 tile bits 11-8
out_tile                EQU    $0063   ; sprite byte 3: tile bits 7-0
out_x                   EQU    $0064   ; sprite byte 4
port6_shadow            EQU    $0065
boot_done               EQU    $0066   ; 0 = the next NMI is the first one and does the ROM checksum
com_ram                 EQU    $8000   ; shared RAM, $2000 on the main CPU. Byte 0 = 1 + 8 x number of objects; cleared when the sprites are done; ROM checksum after the first NMI
com_objects             EQU    $8001   ; $2001 on the main CPU, object records of 8 bytes
com_sprites             EQU    $8081   ; $2081 on the main CPU, sprite list, 5 bytes per sprite, 75 at the most
com_cam_x               EQU    $81F9   ; $21F9 on the main CPU, word
com_cam_y               EQU    $81FB   ; $21FB on the main CPU, word
com_sprite_n            EQU    $81FD   ; $21FD on the main CPU, number of sprites in com_sprites; the main CPU clears it
