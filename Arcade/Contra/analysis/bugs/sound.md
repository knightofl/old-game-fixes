# Sound CPU: suspected original bugs

Note: the fixes were later built as source edits (analysis/fixes/fixes.txt, tools/fix.py) and measured in fixed ROM sets under runtime/. Results: docs/suspected-bugs.md. "Fix: none" below means: none of the same length.
Runs: analysis/evidence/sound/bugs.sh with tools/mame/snd.lua, logs analysis/evidence/logs.tar.xz (w_sound/b_*.txt); requests in play: analysis/evidence/logs.tar.xz (w_sound/req_*.txt). 1 tick = 1/500 s (about 2 ms).
Evidence marks: OBSERVED = in the listing or in the running game, INFERRED, UNKNOWN. "forced" = commands were written to the sound latch, or memory was set.
"Tried" = made before the rule of 2026-12-26 with the ROM patched in the emulator's memory only. All other fixes are proposals judged from the listing.

## 805D Commands get lost: one in about 250
Code: the main loop masks the interrupt (805D), writes twice to the acknowledge register (805F, 8062) and unmasks (8065). An interrupt that comes in between is acknowledged without sound_irq having read the latch.
Intended: INFERRED: only a stale request should be cleared. sound_irq acknowledges by itself (8597, 859A), so nothing is needed here.
Effect in play: the sound is missing; the main CPU does not repeat it. OBSERVED: in the logs of all stages 59641 commands were sent and 59403 run, 238 (0.4 %) lost; none of them was a tune. OBSERVED: a command sent at 805D, 805F or 8062 is lost,
one sent at 8065, 8067 or 8070 is run (b_lost*.txt, moment forced). OBSERVED without forcing the moment: command $1E of the play list, lost at tick 36564. INFERRED: a tune or $80 can be lost in the same way (stage without music until the next tune).
Real board: INFERRED the same. OBSERVED in the schematic: the interrupt flip-flop 13D is cleared by any access to 4000-5FFF, the command latch 17B keeps its value. Not measured on hardware.
Certainty: proven (in the emulator). Fix: 805F B7 .. .. B7 .. .. -> 12 12 12 12 12 12 (6 NOPs). Tried: the command at 805F is run (b_fixlost.txt).

## 82FA Next fade too short after a fade that was cut off
Code: a new tune clears fade_active and fade_atten, but not fade_steps (602D). The next fade counts on from the old number.
Intended: 18 steps, 2.2 s, to $24 = 27 dB (12 steps before the tunes $43 and $48), as after 80AC.
Effect in play: the next fade ends early and louder, the music breaks off. OBSERVED (forced commands): cut after 8 steps, the next fade ended after 10 steps at $14 = 15 dB. OBSERVED in play: stage 2, the jingle $4B cut the fade of the boss after 11 steps
(req_x2.txt, frame 6435), 602D was still 11 when the music of stage 3 started. INFERRED: the next $80 then lasts 7 steps, to $0E = 10.5 dB, instead of 18.
Certainty: proven. Fix: 82F1, the four CLR (12 bytes) -> 8E 00 00 BF 60 36 BF 60 2D 7F 60 2C (LDX #0, STX extra_tracks and queued_tune, STX fade_steps and fade_atten, CLR fade_active). Tried: the second fade has 18 steps (b_fix82fa.txt).

## D0FA Coin sound $3B does not fade
Code: every 5 ticks 1 is added to fx3b_atten, but the sum is not stored.
Intended: INFERRED: a fade by one step every 5 ticks, as in the other effects.
Effect in play: OBSERVED (b_3b.txt): the level goes from 3 to 4 after 5 ticks (TL $0B -> $0C) and stays there until the sound breaks off after 159 ticks. With a fade it would end at TL $2A.
Certainty: code proven, intention likely. Fix: no small one (3 bytes are missing). Rewriting D0ED-D103 in the same 23 bytes is possible: 8E 62 CA 6C 84 A6 84 81 05 26 0C 6F 84 6C 03 A6 03 C6 07 BD F3 E5 12. Tried: fades (b_fix3b.txt).

## 89C2 Drum 11 uses the timer of drum 10
Code: 89C4 stores the length 43 in drum10_timer (60D5); drum11_tick counts drum11_timer (60D6), which nothing sets.
Intended: 43 ticks, as drum 10 does with its own timer.
Effect in play: OBSERVED: the drum lasts what is left in 60D6. Tunes $42 (stage 3), $48 (stage 6) and $49 (ending) use it: key off after 27, 57, 123, 141 or 255 ticks, or the next note cuts it (114, 132, 198 ticks). OBSERVED: hardly audible, because the
drum dies away by itself: recordings with and without the fix (tried: 89C6 = D6) are identical for $42 (35 s); for $48 and $49 the difference is 20 and 29 dB below the music and the level of a 50 ms window changes by about 0.1 dB in the worst windows.
Drum 10 running on another channel would be cut or stretched by it (possible in $49 only): all 96 drum 10 of $49 lasted 86 ticks, so it does not happen.
Certainty: proven, nearly without effect. Fix: 89C6 D5 -> D6.

## 8A04 Drum 12 uses the timer of drum 10
Code: as drum 11: 64 ticks go to 60D5, drum12_tick counts 60D7.
Effect in play: none, no tune uses drum 12 (OBSERVED: tune data; never executed).
Certainty: proven, without effect. Fix: 8A08 D5 -> D7.

## 82F1 New tune does not stop the extra tracks of $49 and $4D
Code: extra_tracks is cleared without stopping channels 0-2; music_start sets up channels 3-7 only.
Intended: silence on channels 0-2, as at 80B9 after a fade.
Effect: OBSERVED (forced): $40 sent 1.2 s after $4D: channels 0-1 play the old tune to its end 4.9 s later, over the new one. In play it does not happen: INFERRED from the listing: $4D belongs to the picture of the attract mode, and a coin there goes back to the
title, which sends $00 (8289) first; $49 is the ending, whose scrolling alone (3004 frames, 50 s) is longer than the tune (44.7 s). OBSERVED: no tune in req_*.txt started while extra tracks played.
Certainty: proven in the code, does not arise in play (except if the $00 is lost, see 805D). Fix: call sound code that stops channels 0-2; tried with a routine in the unused code at 861E (b_fix82f1.txt), no small one.

## 8080 First fade after power on starts slowly
Code: fade_timer is counted down but set only at 8087; after reset it is 0, so the first step takes 256 ticks instead of 60.
Effect in play: OBSERVED (forced commands): first step after 256 ticks (0.5 s), then every 60; the first fade lasts 2.6 s instead of 2.2 s. Only once after power on; afterwards the rest of the last fade is used, at most 60 ticks.
Certainty: proven, harmless. Fix: none of the same length found.

## D280 Sound $3A (name entry): level set for the wrong connection
Code: LDB #$02, but the patch has connection 4 (two carriers).
Effect in play: OBSERVED (b_3a.txt): only C2 gets the level (TL $0F), the carrier C1 keeps $13 of the patch, 4 steps (3 dB) quieter than meant. Recording with the fix (tried): 1.1 dB louder. Nobody would call it wrong.
Certainty: code proven; UNKNOWN whether it is a mistake or was tuned by ear. Fix: D281 02 -> 04.

## 80C3 Command during the start of a waiting tune
Code: 80C6-80C9 write the number of the waiting tune ($43, $48) into cmd_number, the variable of the interrupt. A command that arrives after 8070 in this very tick is overwritten, and cmd_pending makes the tune number run a second time.
Effect: OBSERVED (cmd_pending forced at 80C3): the tune starts, is faded out at once and starts again 1.4 s later; the other command is lost. Not seen in play. INFERRED: a window of about 0.1 ms once per $43 or $48.
Certainty: proven, very rare. Fix: none proposed (the store at 80C9 is needed if music_start reads cmd_number; not checked).

## F403 Last note value $13 instead of $14
Code: note_keycodes ends with $13, the value $14 (E) would follow the pattern.
Effect: none. The chip formula n - (n >> 2) gives the same tone for $13 and $14 (ymfm source, see references/ym2151.md). OBSERVED: a recording of sound $37 with $14 (tried) is identical, sample by sample.
Certainty: refuted.

## A098 Intro of tune $40, channel 7 shorter than the others
Code: 702 ticks against 864. OBSERVED: first repeat at +32672 on channel 7, +32834 on channels 3-6; the loops are all 31968 ticks, so the distance stays.
It is the upbeat G A C, played before every repeat. Certainty: refuted.

## Remarks
- 82B5: $00 does not cancel a waiting tune: $43, then $00: the tune starts all the same (OBSERVED, forced). Not seen in play.
- 831A: $43 or $48 during a running fade sets full volume first, then waits for the rest of the 12 steps (listing 82F7, 831F).
- $43 and $48 wait 1.4 s even when no music plays.
- D1E3: sound $13 does not clear its fade counter: the first volume step can come up to 7 ticks early. Harmless.
- E674 (main CPU): $80 in every frame of the explosion; repeats change nothing while a fade runs (listing).
- $80 fades: OBSERVED: +2 (1.5 dB) every 60 ticks, 18 steps, 2.2 s, then the music stops.
