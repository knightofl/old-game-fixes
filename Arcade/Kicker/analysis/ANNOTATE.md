# Annotation job description

Project: disassembly source of the arcade game Kicker / Shao-lin's Road (6809, $6000-$FFFF).
The listing is already complete and rebuilds byte-identically. Your job is only to add meaning:
routine names, comments, RAM variable names and data layout for ONE address range.

## Read first
- references/mame-shaolins-hardware.md   (memory map, sprite / tile format)
- analysis/notes/00_common.notes         (names that already exist; do not rename them)
- src/prg_6000.asm, src/ram.inc          (generated listing; address is in the `; ADDR bytes` column)
- roms/ program image: analysis/maincpu_6000.bin (offset = address - $6000)

## Write exactly one file: the notes file you were given under analysis/notes/
Directive format (hex addresses without $):
    L addr name              label (routine or branch target, or data table) - only inside YOUR range
    R addr name [comment]    name for a RAM address; may be outside your range
    H addr text              header comment line(s) above addr (use `H addr ---- ...` for routines)
    C addr text              end-of-line comment on the instruction / data line at addr
    D addr len type [n]      data layout inside your range: len is HEX byte count,
                             type fcb | fdb | ptr | str, n = bytes (fcb/str) or words (fdb) per line
    S addr file              start a new source file at addr, e.g. `S 74B4 player`
Identifiers: [A-Za-z_][A-Za-z0-9_]*, lower_snake_case, unique across the program; do not use
register names or mnemonics. `ptr` data must be 16-bit pointers (they are emitted as symbolic FDB).
Do not declare D over instructions. Comments are plain text, English.

## Rules
- Interpret from the Ghidra disassembly shown in the listing, not from memory of the game.
  Check opcode semantics against a 6809 reference if unsure.
- A name states what the code does. If the purpose is not established, keep the automatic name,
  or name it by the observable mechanism; prefix a guess with "?" inside the COMMENT
  (never in the identifier). Never present a guess as fact.
- Do not invent original symbol names or claim runtime observation. This is static analysis only.
- Comment what and why (game-level meaning), not the instruction restated.
- Aim: every routine entry (targets of JSR/BSR, dispatch table entries) gets a name or at least
  a header comment; important branches and data tables get comments.
- Do NOT run tools/gen.py, tools/run.sh or Ghidra (other workers run in parallel). Do not edit any
  other file. You may run read-only helpers, e.g. `python3 -I tools/show.py 6000 6100`.
- Validate your file syntax before finishing:
    python3 -I -c 'import sys;sys.path.insert(0,"tools");import gen;print(gen.Notes().problems)'
- Work on your range in slices and append to your file as you go, so partial work survives.

## Final report (keep short)
Subsystem summary of your range (with key addresses), confidence, unresolved questions,
and any suspected error in the listing (code shown as data or the reverse, wrong table size,
dead code).
