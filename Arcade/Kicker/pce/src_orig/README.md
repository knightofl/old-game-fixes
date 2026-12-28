# Disassembly of the PC Engine version of Shao-lin's Road

`sh build.sh` (needs ca65 / ld65 of cc65) assembles `shaolin.pce` and compares its checksum with the ROM this source was made from.
Start with `shaolin.asm` (include list), `kernel.asm` (start, interrupts, video, joypad) and `ram.inc` (variables).

Line format:

    eor  #$C0           ; BD93 49 C0        8FCC EORA #$C0   ; flipped screen: toggle both sprite flip bits

    PC Engine code      ; its address and bytes, then the arcade address and 6809 instruction this group replaces ; remark on it

- One 6809 instruction becomes one or several HuC6280 instructions; the arcade column stands at the first of them.
- `loc_XXXX` / `snd_XXXX` are PC Engine addresses. In remarks and in the arcade column all addresses are arcade addresses.
- 6809 A is the CPU's A. B, X, Y, U are zero page variables (`rB`, `rRX`, `rRY`, `rRU`; sound driver: `sB`, `sRX`..). The pointers hold
  the 6809 value minus 80 ($50), so the operand `n,X` becomes `ldy #80+n` / `lda (rRX),y`.
- 16 bit tables and variables keep the byte order of the 6809 (high byte first, `.dbyt`).
- `kernel*.asm` and `sound_chip.asm` were written for the PC Engine and have no arcade column.
- `gfx/*.bin`: tiles, sprites, palettes, attribute and pitch tables (`perlo`, `perhi`: SN76489 period -> PSG period).
- This folder is overwritten by `pce/tools/make_source.py`.
