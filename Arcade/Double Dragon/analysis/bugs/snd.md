# Sound CPU and sprite CPU

Measured with `tools/mame/chk_sound_bugs.lua`. Run A: K_AI K_KEEP K_WEAK K_TWO, seed 3, 12000 passes from mission 1, 239 s. Run B: the same with seed 5, K_MISSION=3, 7000 passes, 151 s.
The fixes at 834F, 85B6, 87F0, 881B and 83C0 were put into the ROM image in memory together (`tools/mame/chk_sound_fix.lua`, song 07 with 20 effects); music and effects went on running.
Only the effects stated below were measured. How the fixed game sounds was not judged.

## 834F stopping the effect channel stops music track 6 instead
Code: `LDX #$0009` (chan_cmd+7), then the shared tail at 8332 does `CLR -1,X`: address 8 = owner of channel 6. The key off goes to channel 7.
Intended: owner of channel 7 = 0. The other user of the tail (832E) comes with X one past the entry (`LDA ,X+`).
Effect in play: every FM effect (02, 04, 0F-12) and every command FE or FD ends the seventh track of the music, until the next song starts. Its last note gets no key off.
The songs with 7 tracks are 01, 07, 09, 0A, 0B and 0D, which includes the music of all four missions; track 6 uses the voices 40 and 41 in most of them, by the note patterns the drums.
Run A: 12 stops, 2 of them hit a running track 6, which was then missing for 71 of 239 s. Run B: 2 of 5. FE also leaves the sequence of the effect running.
Certainty: proven. With the fix track 6 survives 20 effects and FE (39 key ons in 20 s; without it none).
Fix: 834F 8E 00 09 -> 8E 00 0A

## 85B6 the end of a track clears timers of other channels
Code: `LSLB / CLR B,X / INCB / CLR B,X` with X = gate_timer: index 2 x channel, but the records have 3 bytes.
Intended: stop the gate timer of the own channel. 82EA and 8426 use 3 x channel for the same table.
Effect in play: the end of an effect (channel 7) clears bytes 14 and 15 = ticks of channel 4 and prescaler of channel 5. The notes playing there get no key off in time, run into the next note, and that one has no attack.
Run A: 10 effects ended, 6 times both channels lost a key off. Run B: 2 of 4. In the test with 20 effects: 37 key ons without a key off before them on channels 4 and 5, 25 with the fixes.
Certainty: proven.
Fix: 85B6 58 6F 85 5C 6F 85 -> 3A 3A 3A 6F 84 12   (ABX x 3, CLR ,X, NOP)

## 87F0 operator M1 is never keyed on
Code: `LDA cur_chan / ORA #$F0`, written to YM2151 register 8. The operators are b3-b6; $F0 sets b4-b7, b7 has no function, b3 = M1 stays 0.
Intended: $78, all four. The voices define M1 completely (levels, envelope, feedback; 43 of 46 have feedback, which exists only for M1).
Effect in play: in every note of every song and effect the modulator M1 is silent. Seen in all recorded key ons (F0-F7). No voice uses algorithm 7, so no carrier is missing, only timbre.
Certainty: the behaviour is proven. That it was not meant is likely: the voices may have been tuned by ear on this driver. The fix changes the sound of the whole game.
Fix: 87F0 8A F0 -> 8A 78

## 881B a command that arrives while another is executed is lost
Code: with cmd_cur not 0 the IRQ does `LDA cmd_pending / BEQ store`: the new command in A is replaced by the old pending one, normally 0, and 0 is stored.
Intended: `LDB cmd_pending`: nothing waiting = keep the new command; else the test of A at 881F lets a song or effect replace the waiting one, but not a sample or stop.
Effect in play: starting a song keeps the driver busy for up to 24 ms. Run A: 3 of 378 commands lost, run B: 3 of 285; in both FF, FF and FE, sent while the coin sound 02 was being started. No audible result found there.
Certainty: proven (loss), likely (intention).
Fix: 881B 96 0A -> D6 0A

## 83CB an event can be wiped out by the key off in front of it
Code: the due flags are read at 83A3, the key off waits for the chip, then `STA ,Y` clears the flags with the old value.
Intended: clear only b7. If the timer interrupt sets the event flag in between, it is lost and the track pauses until its tick counter has gone round (256 ticks, 4-7 s).
Effect in play: not seen, 0 cases in 9222 key offs of runs A and B. The key off comes at least one timer period (1 ms) before the event, so the main loop has to be late as well.
Certainty: the gap is proven from the code, never observed.
Fix: 83C0 34 02 17 04 33 35 02 84 7F 26 03 A7 A4 39 -> 17 04 35 A6 A4 84 7F 26 05 A7 A4 39 12 12   (reads the flags after the key off; a gap of a few cycles is left)

## 89AC sample 97 starts inside sample 92
Code: table entry 92 = AF-B7, entry 97 = B4-CE (units of $100 bytes in adpcm2.bin). The other entries of this chip do not overlap.
Intended: probably start B7. B400-B77F is the fading end of sample 92, the loud part of 97 begins at B780.
Effect in play: the sound of a death (b1:4242) comes about 0.23 s late, after a faint rest of another sample; 0.10 s with the fix.
Certainty: likely (from the data, not from listening).
Fix: 89AC B4 -> B7

## Remarks
- 8465/846D: a negative transpose that brings a note below 0 gives the highest note, one that leaves it above the table the lowest; the two limits look exchanged. Voice 39 (transpose $78) uses the upper limit on purpose or by accident: it always plays the highest note.
- 8901: the priority of chip 1 is tested for both chips, because A is 0 after the test before. No effect, all priorities are 0. Run A: 119 samples cut off by a new one.
- 88ED: command 80 makes cmd_cur 0, so the IRQ takes the driver for idle during that sample start. No effect.
- 8338: F8-FC write outside chan_cmd and key on M1 of channels 0-4. The main CPU never sends F0-FC.
- 8052: commands 13-7E are not range checked. The main CPU sends none.
- 84AD: "endless" songs end after 256 passes of loop A (2.7 to 6.3 hours for the songs of the missions).
- Sprite CPU, C10E: a full list (75 sprites) drops the nearest objects, they come last in the order. The most seen in play was 60, with 12 objects.
- Sprite CPU, tables of the sets 03, 08/22, 09/23: 24 pose entries point at coordinate lists instead of pose records. None was drawn in 16 coverage recordings.
- No bug found in the code of the sprite CPU: 2500 frames of play converted by the C version without a difference.
