; Video, hand written - data

; High byte of the address and bank for each of the 168 screens
screens:.incbin "gfx/screens.bin"
; Palette sets: 6 for objects, 1 for text, 13 for the background, 8 row numbers each
palsets:.incbin "gfx/palsets.bin"
; Rows of 16 colours as in the arcade ROM
palrows:.incbin "gfx/palrows.bin"
; Staff roll
staffrows: .incbin "gfx/credits.bin"
; Letters of the title: y, x (words), block, palette
title_sat: .incbin "gfx/title_sat.bin"
        .align 256
; Address of each pose record, bank; for each of 36 sets: first pose and three colours
poselo: .incbin "gfx/posetab.bin"
posehi = poselo+$400
posebk = poselo+$800
setlo  = poselo+$C00
sethi  = poselo+$C24
setcol = poselo+$C48            ; also from the ROM of the sprite CPU
fontidx_lo = $6C00             ; third bank of the font, see rom_gfx.asm
fontidx_hi = fontidx_lo+$400
        .segment "BSS"
txbuf:  .res 256                ; pattern of a text sprite
font_ok:.res 1                  ; 1 = the font is in VRAM
ttl_new:.res 1                  ; written only
sort_lo:.res 17                 ; sorted objects: depth
sort_hi:.res 17
sort_pl:.res 17                 ; and address
sort_ph:.res 17
txt_end:.res 1                  ; sprites used for text, some of them empty
txt_tail:.res 1
sat_base:.res 1                 ; first sprite behind the figures
dl_n:   .res 1                  ; objects of this picture
wincol: .res 1                  ; column in the window
winrow: .res 1                  ; row in the window
txt_w:  .res 1                  ; columns of the block that are used
crp:    .res 2                  ; row of the staff roll
        .segment "NATIVE"
