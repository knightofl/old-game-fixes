; kernel_mirror_tables - bank 0, always at $E000, starts at $F200
        .segment "KERNEL"

bat_hi:
        .incbin "bathi.bin"   ; F200, 256 bytes
flip_tab:
        .incbin "fliptab.bin"   ; F300, 512 bytes
