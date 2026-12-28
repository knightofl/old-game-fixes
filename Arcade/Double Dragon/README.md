# Double Dragon (Arcade, 1987) — Reverse-Engineering Notes

**Game:** *Double Dragon* (Technos Japan, 1987)  
**MAME set:** `ddragon` — parent set, World set 1  
**Scope:** static analysis, annotated disassembly, bug research, and supporting tools.

This directory contains research material for the original arcade program. It is not a ROM distribution. Original game ROMs, ROM-derived binary assets, rebuilt ROM images, PC Engine binaries and implementation source, the generated `fixed/` build tree, captured gameplay data, and local Ghidra project databases are intentionally not included. The bug-fix behavior and PC Engine port design are documented in `docs/` and `pce/`.

## Contents

- `analysis/` — CPU/bank maps, analysis state and work log, Ghidra text exports, instruction listings, annotated analysis notes, bug-by-bug evidence, and C-like pseudocode.
- `src/` — generated, commented assembly/disassembly source for the main, sound, and sprite CPUs.
- `docs/` — readable Korean reports covering original-game bugs, the bug-fixed build, and differences in the PC Engine port.
- `references/` — hardware and graphics notes plus references to external technical sources. `mame_ddragon.h` retains its MAME BSD-3-Clause notice.
- `tools/` — scripts used to generate source, inspect coverage and control flow, validate rebuilds, and run tests.
- `pce/` — design and overview documents for the PC Engine port (documentation only; port source and binaries are not included here).

## Main findings recorded in the research

- The arcade program is divided among three CPUs: a 6309-compatible main CPU, an HD63701 sprite CPU, and a 6809 sound CPU.
- The main CPU uses a fixed ROM area and six populated 16 KB banks in the `$4000–$7FFF` window; banks 6 and 7 are not populated in the analyzed set.
- The commented source is generated from the analysis notes. The original six-ROM set was rebuilt and compared byte-for-byte with the source ROM files in the local work environment. The ROM files themselves are not part of this repository directory.
- The `analysis/BUGS.md` index and `analysis/bugs/` reports document observed defects, their evidence, and whether a correction was selected.

## Reproducing locally

The scripts expect a local MAME `ddragon` parent ROM set and the required tools. Place legally obtained ROM files in the expected local working directory (`roms/ddragon/`) before running ROM-dependent extraction or build checks. See `analysis/rom_map.json` for the ROM map and checksums.

Typical source-generation commands:

```sh
python3 -I tools/gen.py main
python3 -I tools/gen.py sound
python3 -I tools/gen.py sub
python3 -I tools/build.py
```

The final build/check command depends on the local ROM files being present. Analysis exports and notes can be read without them.

## Evidence conventions

The research distinguishes **OBSERVED**, **INFERRED**, and **UNKNOWN** conclusions. Address references distinguish the main CPU's fixed area and banked areas, and identify the sound CPU where relevant. See `analysis/STATE.md`, `analysis/ANNOTATE.md`, and `analysis/ANNOTATE2.md` for the detailed conventions and current research state.

## Language

The technical reports and most source comments are written in Korean. File names and code identifiers are preserved from the working project.

