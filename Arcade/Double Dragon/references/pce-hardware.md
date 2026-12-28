# PC Engine facts used by the port (pce/)

External documentation, not observations of the arcade ROM. Fetched 2026-12-23.

## Sources
- [P] Charles MacDonald, pcetech.txt: https://raw.githubusercontent.com/asterick/TurboSharp/refs/heads/master/Text/pcetech.txt
- [V] VDC Reference Manual: https://datacrystal.tcrf.net/wiki/VDC_Reference_Manual
- [M] MAME c6280.cpp (PSG), huc6270.cpp (VDC): https://github.com/mamedev/mame/tree/master/src/devices
- [T] forum note on RCR: https://pcengine.proboards.com/thread/343/pc-engine-cdrom-bios-interrupts

## CPU, memory
- Zero page and stack are always logical $2000-$21FF; absolute-only modes such as JMP (abs) need $2000 + address. [P]
- Power-up: MPR7 = 0, the other MPRs are random. Port uses MPR0 = $FF (I/O), MPR1 = $F8 (8 KB RAM). [P]
- Block transfers (TII, TIA) cannot be interrupted; 17 + 6 cycles per byte. [P]
- Timer: counts every 1024 cycles, interrupt on underflow, period = value + 1; stop and start reloads it; $1403 acknowledges. [P]

## Video
- 242 visible lines; VSW + VDS + 2 = first picture line, must be at least 14. Port: 224 x 240 picture. [P]
  Mednafen 1.32.1 agrees with this formula; MAME 0.289 shows the picture 5 lines higher. Port: VDS = $10 fits both.
- RCR: $40 = first picture line. [P] Scroll registers are latched per line; [T] says a change shows on the next line,
  in MAME with the port's code it shows on line RCR - $40. Port uses $40 + 32: at worst the first stage line is one line late.
- 16 sprites of 16 pixels per line, sprite position offset (32, 64), sprite 0 on top. [P]
- Tiles cannot be mirrored; 16 tile palettes and 16 sprite palettes of 16 colours, 9 bit colour (GRB). [P]

## Sound (PSG)
- Tone: f = 3579545 / (32 * period), 12 bit period, 32 samples of 5 bits. Channel volume 1.5 dB per step. [M]
- Noise on channels 4 and 5: new value every 64 * (31 - n) PSG clocks. [M]

## Controllers: 6 button pad (looked up 2026-12-25)
- The pad has two sets of keys and changes between them at every rising edge of CLR. Normal set: directions with SEL high, RUN SEL II I with SEL low.
  Second set: 0000 with SEL high (all four directions "pressed", impossible on a real cross), VI V IV III (b3-b0, 0 = pressed) with SEL low.
- Scan twice per frame and do not assume which scan gives which set. A switch on the pad selects 2 or 6 button mode.
- Sources: https://github.com/pce-devel/PCE_Controller_Info , https://docs.joypad.ai/protocols/PCENGINE , MAME src/devices/bus/pce_ctrl/joypad6.cpp (copy: `mame_pce_joypad6.cpp`).
