; Pictures. All of them were made from the arcade ROMs; sizes and numbers: gfx.inc

        .segment "BGTAB"                ; seen at $4000
; 2048 bytes: first id of each arcade tile, low byte. 2048 bytes: high byte, b7 = this id is the mirrored tile, b6 = the next id is the other form.
; 2304 bytes: VRAM slot of each id
        .incbin "gfx/bg_tab.bin"

        .segment "BGIDX"                ; three banks, seen at $4000
; 8 bytes per id: numbers of its four 8 x 8 patterns (words): top left, top right, bottom left, bottom right. From offset $5000 on: one byte per id,
; its place among the tiles that share the slot + 1; map_tile compares it with slot_k to see whether the tile is in the VRAM
        .incbin "gfx/bg_idx.bin"

        .segment "BGPAT"                ; seen at $4000, 256 patterns per bank
; Patterns of the background, 32 bytes each in the format of the VDC (planes 0 / 1 of the 8 lines, then planes 2 / 3)
        .incbin "gfx/bg_pat.bin"

        .segment "CELLIX"
; Position of each 16 x 16 sprite cell in units of 8 bytes: 3584 low bytes, then the high bytes
        .incbin "gfx/cellix.bin"

        .segment "CELLS"
; Sprite cells: planes 0-3 one after the other, 2 bytes per line, without the empty lines at the top and bottom (cellhdr.bin tells which)
        .incbin "gfx/cells.bin"

        .segment "POSES"
; Records of the poses: number of blocks, number of sprites; 4 cell numbers (words, $FFFF = none) per block; per sprite 6 bytes: place in the blocks * 2,
; size and mirroring (b0 32 wide, b3 mirrored, b4 32 high), palette 0-2, line, x offset, x offset when the pose is mirrored. Addresses: posetab.bin
        .incbin "gfx/pose.bin"

        .segment "FONT"
; Different characters of the arcade font, 32 bytes each
        .incbin "gfx/font.bin"
        .res $4C00-19040,$FF
; Character 0-1023 -> pattern: 1024 low bytes, 1024 high bytes (fontidx_lo, fontidx_hi)
        .incbin "gfx/fontidx.bin"

        .segment "TITLE"
; Title page: patterns of the dragon
        .incbin "gfx/title_pat.bin"
        .res $2800-9824,$FF
; Letters: sprites of 32 x 32, 512 bytes each
        .incbin "gfx/title_spr.bin"
        .res $3E00-15872,$FF
; Map of the dragon: 32 rows of 30 words
        .incbin "gfx/title_map.bin"
