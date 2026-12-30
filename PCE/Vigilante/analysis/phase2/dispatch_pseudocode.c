/*
 * Hand-reconstructed from the HuC6280 disassembly (listing.txt), not decompiler output.
 * Names are address based; comments marked INFERRED are interpretation.
 * ZP $xx in the listing is logical $20xx.
 */

/* ---- job queue: 256-byte ring at $2811, records of 4 bytes ---------------- */
void sub_E1AA_enqueue(void)              /* E1AA-E1C6 */
{
    uint8_t y = q_write_45;              /* no full check observed */
    ram_2811[y++] = zp_24;               /* handler low  */
    ram_2811[y++] = zp_25;               /* handler high */
    ram_2811[y++] = zp_22;               /* arg 0 */
    ram_2811[y++] = zp_23;               /* arg 1 */
    q_write_45 = y;                      /* 8-bit wrap */
}

void sub_E188_dequeue(void)              /* E188-E1A9 */
{
    while (q_read_46 == q_write_45)
        ;                                /* empty: spin (filled by the VBlank IRQ) */
    uint8_t y = q_read_46;
    zp_24 = ram_2811[y++];
    zp_25 = ram_2811[y++];
    zp_22 = ram_2811[y++];
    zp_23 = ram_2811[y++];
    q_read_46 = y;
}

void main_loop(void)                     /* E58B-E594 */
{
    for (;;) {
        sub_E188_dequeue();
        (*(void (**)(void))0x2024)();    /* $E58A is pushed so RTS re-enters the loop */
    }
}

void job_E87A(void)                      /* consumes the following record */
{
    sub_E188_dequeue();
    ram_2911[zp_24] = zp_22;             /* object handler number */
    ram_2950[zp_24] &= 0xBF;
}

/* ---- VBlank part of IRQ1 ($E74F-$E7B6) ------------------------------------ */
void irq1_vblank(void)
{
    /* re-entry guard zp_04, VDC register writes omitted */
    ram_2216 = 0xFF;
    sub_F802_read_pads();                /* may JMP $E521 (reset) on one button combo */
    if (ram_2708 && !zp_0B && zp_0A && zp_67 == 0x08)
        ram_2707 ^= 0xFF;                /* INFERRED: pause toggle */
    sub_E61B_save_and_map_banks_1_5();
    memcpy((void *)0x2028, (void *)0x2022, 6);   /* save vectors $2022/$2024/$2026 */
    sub_E597_frame();
    memcpy((void *)0x2022, (void *)0x2028, 6);
    zp_04--;
    sub_E640_restore_banks();
}

/* ---- object update list --------------------------------------------------- */
void sub_E7B7_update_objects(void)
{
    uint8_t x = 0;
    do {
        sub_E7D4_dispatch(x);            /* handlers preserve X */
        uint8_t y = ram_2950[x] & 0x1F;
        uint8_t next = ram_298F[x];
        ram_3131[y] = x;                 /* INFERRED: last object per group */
        ram_220E = x;                    /* previous object, used for unlinking */
        x = next;
    } while (ram_2950[x] & 0x1F);
}

void sub_E7D4_dispatch(uint8_t x)
{
    ram_220F = ((uint16_t *)0x6C80)[ram_2911[x]];   /* 256 entries, bank 2 */
    (*(void (**)(void))0x220F)();
}

/* ---- per-object state machine --------------------------------------------- */
/* caller: zp_26/27 = state table; JMP $6386 */
void sub_6386_state_dispatch(uint8_t x)
{
    uint8_t off = ram_2D01[x] << 1;      /* Y is preserved around this */
    zp_22 = mem[ptr_26 + off];
    zp_23 = mem[ptr_26 + off + 1];
    (*(void (**)(void))0x2022)();
}
