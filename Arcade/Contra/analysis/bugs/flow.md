# Suspected original bugs: main flow (8000-8B06, b0:6000-6FFF, b0:7007-74F6)

Note: the fixes were later built as source edits (analysis/fixes/fixes.txt, tools/fix.py) and measured in fixed ROM sets under runtime/. Results: docs/suspected-bugs.md. "Fix: none" below means: none of the same length.

Runs: analysis/evidence/flow/run.sh with flow.lua (watch, events, coverage), logs analysis/evidence/logs.tar.xz (w_flow/). "Forced" = RAM was written. No ROM was changed.

## 8675 no extra life after a continue with the setting "one extra life only"
Code (OBSERVED, listing): `bonus_score_reset` advances U by 2 (STD ,U++) and then does CLR 7,U. That is byte 10 of the score record (1082 / 108E), which nobody reads. The flag "extra life given" is byte 8 (1080 / 108C).
Intended (INFERRED): clear the flag, as the twin b0:7150 does at the start of a game with CLR 5,U after the same instruction.
Effect in play (OBSERVED, DIP bonus "40000 only", scores forced, run ex1): the score passes 40000: 1080 = 1, lives 3 -> 4. Continue: score 0, 1080 stays 1. The score passes 40000 again (40500): lives stay 3.
With the settings "30000 / 70000" and "40000 / 80000" the flag is not looked at (70E8), there is no effect.
Certainty: proven.
Fix (on paper): 8675 6F 47 -> 6F 45. The byte sum of ROM 18A must stay 5106 or the power-on test restarts for ever: raise the unused third checksum word by the same amount, 80EB 8A -> 8C.

## b0:69F3 credit number: old second digit is not erased
Code (OBSERVED): the blanking writes two lines at columns 0, 2 and 4 (STD with steps of $40), not columns 0-5 of one line.
Intended (INFERRED): blank all cells of the number.
Effect in play: forced in the title (run txt): 10 credits, then 9: the screen shows CREDIT 90. In normal play the number is drawn only in the title and in the ranking and can only grow while it is visible; a start clears the screen (OBSERVED).
Certainty: proven, without effect in play.

## b0:694A high score drawn two columns too far right
Code (OBSERVED): `draw_high_score` uses number_draw_10 at the address where commands 4 and 10 use number_draw.
Effect in play: none, commands 0600 and 0603 are never requested (all requests in the listing: 0601, 0602 at 707F and 70BF; none of 9 runs showed another one). Forced (run txt): 25800 moves two columns to the right, and after the next normal drawing it reads 2580000.
Certainty: proven, code never executed.

## b0:62ED two names for the work RAM
Code (OBSERVED): the message for a bad work RAM says 13D BAD, the normal list (seen on the screen) says RAM 18C O K for the same memory.
Which one is right: neither for the board of the schematic (OBSERVED in the drawing: the 6264 at $1000-$1FFF is 18B, 13D is an LS74). INFERRED: 18C belongs to another board revision. Source: references/schematic_facts.md.
Effect in play: only a wrong name on a defective board.
Certainty: likely (one of the two is wrong).

## Refuted or harmless
- 85CA: the sprite list is built a second time by mode_game. OBSERVED: in run cont 6000 ran once for every 821F, 848E and 85CA (4532 = 205 + 2935 + 1392). Same records, same buffer, same result; only time is lost.
- 87A0: bank 0 is left selected before the demo script (bank 6) may be read. OBSERVED: player 2 joins at call 302; script 1 is read at calls 280 and 355 (ROM data), both demo loops behave alike. No wrong byte is read.
- b0:68F4: the number colour (command 3) is ignored. OBSERVED: a forced 0303 changes nothing; the game requests only 0300, so nothing is lost.
- b0:705D: a credit could be taken from an active player without effect. Cannot happen: an active player has pN_joined set; it is cleared only at 7343 on the continue screen (game_step 6), and there 706B lets everybody in.
- b0:6128: shadow bytes stored with DP = 0 go to 00F1-00FD, where MAME maps no device. All of $10xx is cleared by the RAM test and set again at 650B-651B. No effect.
- 813D: command 7 would jump into the text FREE PLAY. Never requested: the listing has no such request, and none ran in 9 runs.
- 8A6E (OBSERVED in the listing): not a bug but a check. If the word b0:6232 is 0, BEQ to itself inside the interrupt; only the watchdog ends it (MAME: 310 ms). It runs in every frame of a corridor stage (type 5: stages 1 and 4). All 10 sets have the same test; in gryzor and gryzor1 other code lies at that address and the word is 4FCE, still not 0. INFERRED: aimed at copies with the power-on tests blanked out. The intent stays unproven.
  The word is F220, two bytes of the palette RAM test. INFERRED: aimed at copies whose power-on tests were cut out and overwritten with 0; they start normally and then reset in the first corridor. A copy with any other bytes there passes. The hang itself was not produced (it needs a changed ROM).

## Remarks
- 824E: credit_event is cleared in the title only with exactly one credit. OBSERVED: with two credits the next picture step ends at once (8410) and the title is shown a second time.
- 8725: waits for 3399 = 0. OBSERVED: only the clear loops write it (field -7 of the first enemy generator, 33A0).
- 87E1: the end mark of demo script 1 is not reached: both players are dead after 2280 frames of the demo step at the latest.
- 8764: b6 of the coin port is on from the end of a game until the attract mode starts its next round (b0:728A). OBSERVED in the schematic: the latch 9D takes only DB0-DB5, so b6 drives nothing. b2 goes to the connector pin END and is only ever cleared.
- 8A2C: with stage_time $FF (needs 65280 frames) the counter holds.
- b0:60D3: $3F is written to offset 6 of the 007452 before every access. Neither MAME nor the chip analysis (https://github.com/furrtek/SiliconRE/tree/master/Konami/007452) knows a register there.
- 80E6: the ROM sums include the table of the expected sums; the third word (868A) is not compared and is free to balance a change.
- b0:71BB: requests commands $0B and 8, which do nothing.
- 000E: the $3F written before each divider access opens the math registers of the 007452 (OBSERVED in the chip analysis and the wiring; MAME does not model the lock). Not superfluous on a real board (INFERRED).
