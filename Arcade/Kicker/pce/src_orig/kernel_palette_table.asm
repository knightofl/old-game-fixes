; kernel_palette_table - bank 0, always at $E000, starts at $FDA6
        .segment "KERNEL"

paltab:
        .word palettes, palettes+$400, palettes+$800, palettes+$C00, palettes+$1000, palettes+$1400 ; FDA6
