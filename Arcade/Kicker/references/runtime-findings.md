# Runtime findings (MAME 0.289, 2026-12-23, user-authorised)

Method: rebuilt ROMs (runtime/roms_rebuilt), headless `tools/mame.sh SCRIPT.lua SECONDS`, tools/mame/*.lua.
The player was a script. RAM was poked: no damage, no time-over, first wave cut to 6 enemies,
and for some runs the starting stage/loop. Logs: runtime/log. Evidence is from MAME, not real hardware.

## Rebuild
- -verifyroms: kicker, shaolins, shaolinb all good. Boots, passes its self-test.
- Played through all 5 stages and bosses into the third loop; two-player game; all 6 test-mode pages.

## Answers
| Question | Result |
|---|---|
| $A620 "demo sequence" | Wrong name. Normal play: first wave cleared -> bonus count -> boss enters. Now run_boss_intro |
| Hazards 8 / 9 | Written only at $B296/$B2D8, from the second loop. On screen: a flying bird and an object it carries |
| Objects tested at $B20D | Flame of the stage 3 and 5 bosses (boss state 9), records $32E0/$3300/$3340 |
| Enemy slot +$13 | Attack style: read at $9194, $933C, $9487 (index for the attack tables) |
| Enemy state $10 | Set at $B185 and $B435 (throwing). $11 at $920C, $12 at $9389/$942B, $13 at $93DF |
| State 6 | Seen only for the boss record ($A3BB), never for an ordinary enemy |
| $315D | Set by the flame ($B262) and by $B067 |
| $3050 records | Doors (visible on screen) |
| $3048/$304B/$304E, $2A64/$2A66/$2A69 | No reads after boot in any run |
| Waiting player's score | $2BC9. The $2BCC code is off by 3; harmless, the block is re-initialised right after |

## Original bugs
- $A053: Y not loaded. First flame frame writes codes 00,00,00 instead of 65,00,00, so a sprite is missing for it.
- $9745: reads unmapped $000F, always 0 in MAME; the branches for 1 and 2 never run. Intended address unknown.
- $B095: mask index is $32A1. Without a boss that is the fifth enemy's state (values 00-12 seen), not difficulty;
  $B392 indexes the same table with difficulty. So the enemy throw rate does not follow difficulty.
  Intent UNKNOWN: the $1F cap fits difficulty, but the game was balanced and shipped with this rate, and boss_state is read
  on purpose just before (states 9 and $B). Treat it as original behaviour, not as a proven bug.

- Hidden 255-life setting ($618A): inverted DSW2=$27 and DSW1=$FF (MAME raw DSW1=0, DSW2=0xD8). Seen: start_lives=$FF, 254 on screen.
- Hidden message ($6461): title screen, P1 up + P2 down held, start 1 pressed twice ->
  "THIS SOFTWARE IS AN ORIGINAL PRODUCT OF KONAMI". Seen on screen.
- Boss state $B: the stage 4 boss throws an iron ball on a chain, 1 to 3 links (records $32E0/$3300/$3340).
- The object the bird carries (hazard type 9) is a rock.

- Score award $7AA1 (original bug): with a popup on screen the previous score index is posted again. The boss bonus
  (index 8, 3000 points) came out as 1000 (5 times) or 200 (once) in 6 of 6 cases. Script: tools/mame/award.lua,
  log runtime/log/award-rebuilt.txt.
- Boss after a hit: cooldown preset is always 7 frames below its limit, independent of the difficulty (static, $9FBC/$A397).
- $959D charge attack (static): the state after a ledge comes from the facing byte (0 or 2), so facing right gives state 0.

## Bug-fix builds (tools/bugfix.py, output build_fix/<fixes>/kicker.zip)
Same scripted play on the original and the fixed ROMs (MAME, headless):
| Fix | Original | Fixed |
|---|---|---|
| flame $A065 | first step code 00 | code 65, small flame visible (runtime/flame-compare.png) |
| score $7AA1 | 22 of 220 awards wrong, boss bonus 6 of 6 wrong | 0 of 220 wrong, 6 of 6 boss bonuses are index 8 |
| throw $B09B | 8 throws in 33921 frames (difficulty 8-30) | 114 in 34254: much harder, so not in the default set |
Score index 8 has no picture of its own (popup_code_tbl gives $5F, as for 200), so only the score is corrected.
Self-test and service mode: 7273 frames identical in both fixed builds. Logs: runtime/log/award-*, throws-*, bugs-*.

## Sound driver check (tools/sound_test.sh, tools/sound_replay.c, tools/mame/psg.lua)
analysis/pseudocode/06_sound.c replays the recorded commands; every byte strobed into the two SN76489A is compared per NMI.
9 runs (normal play, all 5 stages, two players, sound check page): 897224 NMIs, 1902347 chip writes, 0 differences.
Pitfall: the RTS at $A75B also reads $A75C, so an NMI counter on $A75C must test CURPC = $A75C.

## Unused variables (tools/mame/ramreads.lua, 3 runs)
$2A88 always 0 (so $7A5F never takes the $40/$60 branches); $3034 $3136 $3176 only written; $3030 bit 0 never set;
$2A00 $2A64 $2A66 $2A69 not touched in play. $33F2 is counted down twice per frame ($9063 and $90A1).
$3359 is non-zero while the boss flame borrows projectile record 0. $3040/$3141 at $732A/$7333 are tile numbers, not RAM.

## Control latch $0000 bit 2
IRQ enable, 0 also clears the pending IRQ (bit 1 does the same for the NMI). MAME does not model it. Source: jtkicker FPGA core,
https://raw.githubusercontent.com/jotego/jtcores/master/cores/kicker/hdl/jtkicker_main.v (irq_clrn <= cpu_dout[2]).

## Relocation test (tools/relocate.py, tools/reloc_test.sh)
Unused bytes inserted between routines and data blocks; 8 scenarios (idle, test mode, play) compared frame by frame
with the original (video, sprite, colour RAM and hardware writes): identical.
Only dependency found: the 6-byte sound stubs $AEC3-$AF9B must stay contiguous ($B77F-$B791).

## Coverage: 9847 of 10127 instructions executed (97.2 %), list: runtime/cov4.txt
Not executed, by group: code without any static reference ($61FF $641C $6760 $8CDF $8F8D $9923 $A339);
RAM fault screens ($B811-$B851); rare play situations (hitting the fly-by bonus object, falling or flame hit while
holding a weapon, screen-edge clamps); score task indexes 0-3 (no caller found). Forced in some runs: item timer,
time up, flame-hit flag, corrupted ROM/RAM reads for the self-test.

## Assembler check
lwasm 4.23 (sha256 equal to the value in Homebrew's 2024 formula; built locally in runtime/lwtools, not installed)
produces the same 40960 bytes. 4.24/4.25 were avoided: their upstream checksums changed after release.
