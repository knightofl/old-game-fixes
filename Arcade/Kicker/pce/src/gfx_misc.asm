; gfx_misc - banks 12-13, starts at $4000
        .segment "MISC"

palettes:
        .incbin "palettes.bin"   ; 4000, 6144 bytes
gfx_flips:
        .incbin "flips.bin"   ; 5800, 5088 bytes
gfx_vari:
gfx_flips_end:
        .incbin "variants.bin"   ; 6BE0, 384 bytes
gfx_vari_end:
