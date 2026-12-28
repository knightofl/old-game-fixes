; vectors - bank 0, starts at $FFF6
        .segment "VECTORS"

        .word irq_none, irq_vdc, irq_timer, irq_none, reset ; FFF6
