# Tables read by BE50-C9AB (static reading; lengths marked = are confirmed by the next table or by the ROM contents)
All words are big endian. "Block" = 32x32 pixels = 4x4 tiles. x, y = video chip coordinates.
Format: ADDR | read at | index | entry | columns | target, record format, end

## 1. How a scrolling stage map is stored (types 1-4: stages 0, 3, 6, 7)
map (word per 32 pixels of distance) -> strip number s -> strip (8 words, block numbers across the screen) -> block n -> tiles, colour, types.
- distance -> map word: word index = distance / 32 (C346-C350). Play starts at distance $100; the first 8 words fill the first screen (BF83).
- strip s: bank 1 if s < $200, else bank 2 (s & $1FF); address 6000 + (s & $1FF)*16. Highest s in all maps is $FF, so bank 2 is never reached.
- 8 pixel line inside the strip: (distance & $1F)/8, inverted (3 - n) when the scroll value goes down (types 1, 3).
- No end marker in a map: the scroll stops at stage_length (F240). Words behind that are padding.

## 2. Still stages (type 0: stages 2, 5)
64 words = block numbers directly (no strips), bank 5, 8 columns of 8 blocks: the first 8 words are the left column from top to bottom. Read by C63F and C6C4.

## 3. Maze stages (type 5: stages 1, 4)
Cell array in bank 9, $2C0 bytes: 11 columns (x = 0-10) of 16 rows (y = 0-15) of 4 bytes; cell = base + (x*16 + y)*4.
Byte d of a cell = the room picture seen when looking in direction d (0: x-1, 1: x+1, 2: y+1, 3: y-1). Address step per direction: -64, +64, +4, -4.
Value: b0-5 = room number (table b9:6280); b7 = last room (starts the boss, C31D); 0-2 = no way in that direction (C1F7: value < 3 sets carry).
Values present: stage 1: 0 1 2 5 0B-0D 0F-14 20 85 86 8B; stage 4: 0 1 2 6 0B-0D 0F-14 20 85 86 8B. Value 4 is tested at C22B but is in neither array.

## Data banks
b1:6000 | C3A4, C472 (address made at C344-C389) | strip number 0-$FF = | 16 bytes, 8 fdb | block numbers across the screen, in order of rising tile address | blocks. $1000 bytes, 6000-6FFF; 7000-7FFF is FF
b3:6000 | C3F0, C4C0, C68E, C7D4 | block number 000-1FF | 16 bytes | tile codes, 4 lines of 4 | -. $2000 bytes, whole bank
b4:6000 | same | block 200-3FF (n-$200) | 16 bytes | same | -. $2000 bytes; data non-FF up to 7FAF
b5:6000 | same | block 400-44E (n-$400) | 16 bytes | same | -. 6000-64EF = $4F blocks
b5:64F0 | C3B4, C482, C658, C794 | block number 000-44F | 1 byte | colour RAM byte for all 16 tiles of the block | -. $450 bytes, 64F0-693F (last entry has no block)
b8:6000 | C44C, C509, C6FE, C85C | block number 000-3FF | 8 bytes | 4 lines of 2 bytes; each nibble = type of one tile, high nibble = left tile | -. $2000 bytes, whole bank. Types present: 0 1 2 3 5 6 7
b9:6000 | same | block 400-44F (n-$400) | 8 bytes | same | -. $280 bytes, 6000-627F =
b9:6280 | C2C9 | room number 0-$22 (cell byte & $3F) | 24 bytes | one line number for each of the 24 tile lines, top to bottom | b7:6000 / b7:72D4. $348 bytes = 35 rooms, 6280-65C7 =
b9:65C8 | C648 (Y from C5FD) | - | 64 fdb | block numbers, 8 columns of 8 (first word: top left, then down): walls around the maze rooms, chip 1 | blocks. $80 bytes, 65C8-6647 =
b9:6648 | C648 (Y from C980) | picture 0-6, 5 fdb each | 10 bytes | block numbers, top to bottom: animated wall of the last room | blocks. $46 bytes, 6648-668D =
b7:6000 | C2F5 (address C2E0-C2E4) | line number 0-$F0 (highest used $DB) | 20 bytes | tile codes, left to right | -. 6000-72D3 (line $F0 = 72C0-72D3 is all 0)
b7:72D4 | C2D8 | line number | 1 byte | colour RAM byte for the 20 tiles of the line | -. $F0 bytes, 72D4-73C3 =
b7:73C4 | CB57 | stage_variant 0-1 | $D0 bytes | 26 lines of 8 tile codes: plan of the maze, chip 2 at line 3, column 1, colour $A8 | -. $1A0 bytes, 73C4-7563 =

Maps (pointers F260 / F270):
b5:6940 | C350 (Y = map_a_ptr) | distance/32 | fdb | strip number | stage 0 map A, 80 words, 6940-69DF =; length $654 uses words 0-50
b5:69E0 | C648, C6DB | 8x8 | fdb | block number | stage 2 map A, 64 words, 69E0-6A5F =
b5:6A60 | C648 | 8x8 | fdb | block number | stage 2 map B, 64 words, 6A60-6ADF =
b5:6AE0 | C350 | distance/32 | fdb | strip number | stage 3 map A, 40 words, 6AE0-6B2F = (length $4EE)
b5:6B30 | C648, C6DB | 8x8 | fdb | block number | stage 5 map A, 64 words, 6B30-6BAF =
b5:6BB0 | C648 | 8x8 | fdb | block number | stage 5 map B, 64 words, all 0, 6BB0-6C2F =
b5:6C30 | C350 | distance/32 | fdb | strip number | stage 6 map A, 208 words, 6C30-6DCF = (length $17DE)
b5:6DD0 | C350 | distance/32 | fdb | strip number | stage 7 map A, 50 words, 6DD0-6E33 = (length $5FF)
b9:668E | C350 (Y = map_b_ptr) | (distance B)/32 | fdb | strip number | stage 0 map B, 24 words, repeats after $300 pixels (F228); also the unused map B pointer of stages 1 and 4. 668E-66BD =
b9:66BE | C350 | (distance B)/32 | fdb | strip number | stage 3 map B, 24 words, repeats. 66BE-66ED =
b9:66EE | C350 | (distance B)/32 | fdb | strip number | stage 6 map B, 104 words, 66EE-67BD =
b9:67BE | C350 | (distance B)/32 | fdb | strip number | stage 7 map B, 50 words, 67BE-6821 =
b9:6822 | C202, C229, C253 | (x*16+y)*4 + direction | 4 fcb | room byte for directions 0-3 | stage 1 maze, $2C0 bytes, 6822-6AE1 =. Start x 10, y 0, direction 0
b9:6AE2 | same | same | 4 fcb | same | stage 4 maze, $2C0 bytes, 6AE2-6DA1 = (6DA2 = palette table read at 8157). Start x 10, y 0, direction 2

Block lists for map_replace_blocks (words = block numbers, stored column by column, no end marker, size from FC94):
b5:6E34 | C786, C835 | FC94 record 0 | 2x2 blocks, 4 fdb | block numbers | 6E34-6E3B
b5:6E3C | no reader found | - | 5 fdb | 0004-0008 | 6E3C-6E45, not reached through FC94
b5:6E46 | same | record 1 | down 1, across 2, 2 fdb | 6E46-6E49
b5:6E4A | same | record 4 | 1x2, 2 fdb | 6E4A-6E4D
b5:6E4E | same | record 2 | 1x2, 2 fdb | 6E4E-6E51
b5:6E52 | same | record 3 | 1x2, 2 fdb | 6E52-6E55
b5:6E56 | same | record 5 | 3x3, 9 fdb | 6E56-6E67
b5:6E68 | same | record 7 | down 2, across 1, 2 fdb | 6E68-6E6B
b5:6E6C | same | record 8 | 2x2, 4 fdb | 6E6C-6E73
b5:6E74 | same | record 6 | 1x1, 1 fdb | 6E74-6E75; FF from 6E76
bB:6348 | C9BE (called at C8EB, U = 6348, B = 5) | 0-4 | ptr | bB:6352 6369 6380 6397 63AE = palette cycles: fcb colour number (b5 = chip, b0-4 = colour), then steps of fcb frames, fdb colour (xBGR 555, high byte first); end = fcb 0, fcb added to 10A1, ptr next step. All five loop to their second byte. Their first bytes are also read at C92D-C95C. 6348-63C4
bA:7104, bA:70FC | BE31 (called at C915, C91E) | - | sprite animation lists of the two sprite groups in the last maze room; format: see the bank A range

## Fixed ROM, F0F9 and up
F200 | BE7F, BECC | difficulty 0-3 | fdb | frames until diff_level rises: 3000 2700 2400 2100 | N numbers, 8 bytes
F208 | BE8A, BEE9 | difficulty 0-3 | fdb | frames until diff_floor rises: 6000 5400 4800 4200 | 8 bytes
F210 | no reader found in the listing | 0-15 | fcb | BCD 00-09, 11-16 | 16 bytes
F220 | BF15 | stage 0-7 | fcb | stage type 3 5 0 1 5 0 3 2 | 8 bytes
F228 | BF23 | stage | fcb | 1 = map B repeats after $300 pixels (stages 0, 3) | 8 bytes
F230 | BF3F | stage | fcb | bank of map A (5 9 5 5 9 5 5 5) | 8 bytes
F238 | BF1C | stage | fcb | stage_variant (0 0 0 0 1 1 1 0) | 8 bytes
F240 | C091, C12B | stage | 2 fdb | +0 always 0, never read; +2 stage length in pixels (0:$654 3:$4EE 6:$17DE 7:$5FF, others 0) | $20 bytes, numbers
F260 | BF2B | stage | ptr | map A, bank from F230 | $10 bytes: b5 b9 b5 b5 b9 b5 b5 b5
F270 | BF34 | stage | ptr | map B, b9 for stages 0 1 3 4 6 7, b5 for stages 2 5 | $10 bytes, mixed banks
F280 | BF8A | stage type - 1 (types 1-4) | ptr | records F288 F293 F29E F2A9 | 8 bytes
F288 | BF8C-BFC3 | - | 11 bytes, 4 records | +0 fcb scroll_dx sign, +1 fcb scroll_dy sign, +2 fdb RAM address of distance A (10B4 / 10B0), +4 fdb distance B (3B32 / 3B30), +6 fdb scroll A (10BA / 10BC), +8 fdb scroll B (3B3A / 3B3C), +A fcb step F8 or 08 | $2C bytes to F2B3. The words are RAM pointers
F2B4 | C063 | stage type 0-5 | ptr code | stage handlers | $0C bytes
F2C0 | C1A0 | stage_step 0-3 | ptr code | maze steps | 8 bytes
F2C8 | C244 | direction 0-3 | fcb signed | address step in the cell array: -64 +64 +4 -4 | 4 bytes
F2CC | C234 | direction | 2 fcb signed | row step, column step | 8 bytes
F2D4 | C1B3 | stage_variant 0-1 (third entry unused) | 2 fcb | start row 0, start column 10 | 6 bytes
F2DA | C1BE | stage_variant (third entry unused) | fcb | start direction 0, 2, (0) | 3 bytes
F2DD | C5B1 | stage type 0-5 | ptr code | map test handlers | $0C bytes
F2E9 | C8CE | core_state 0-3 | ptr code | animation of the last maze room | 8 bytes
FB36 | C732 | enemy type (-$0F) 0-$42 | fcb | b7 = layer of chip 2, b0-6 = record in FC94 (0 also for types that never call C72D) | $43 bytes to FB78
FC94 | C741-C74B | record 0-11 | 6 bytes | +0 fcb y offset signed, +1 fcb x offset signed, +2 fcb blocks down, +3 fcb blocks across, +4 ptr block numbers | $48 bytes to FCDB. Pointers of records 0-8: bank 5; 9-11: FCDC FCE4 FCEC (fixed)
FCDC, FCE4, FCEC | C786, C835 | - | 4 fdb each | block numbers 2x2, column by column | $18 bytes to FCF3; FCF4 = table of CD01
