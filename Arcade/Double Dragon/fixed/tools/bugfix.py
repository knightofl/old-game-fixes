#!/usr/bin/env python3
"""Arcade ROM set with original bugs corrected. src/ is not touched; every fix has the length of the code it replaces, nothing moves.

usage: python3 -I tools/bugfix.py [-o DIR] [NAME ...| all]     default: every fix marked "+" below      list: python3 -I tools/bugfix.py -l
Output: build_fix/ddragon/, or DIR/ddragon/ (complete set, run with tools/mame.sh: K_ROMS=../build_fix). Reasons and measurements: analysis/BUGS.md.
"+" = the error is proven and the intended behaviour is clear. "-" = variant: the behaviour is proven, but that it was not intended is an assumption, or the fix wakes code that never ran.
"""
import glob, os, shutil, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
# name: (default, text, [(address: bN: = bank N, s: = sound CPU, old bytes, new bytes)])
FIX = {
 "extra_life":   ("+", "no extra life for every score event above 990000 points", [("b0:435C", "A661ABA419A7616AE426F5EC613263", "A661ABA419240286FF6AE426F53263")]),
 "detour":       ("+", "enemies walk around an obstacle for 16, 8 or 2 steps instead of 1 to 3", [("b1:4A28", "848F1F89C40F4D2A0150EB0DE70D", "1F89C40F4D2A0150EB0DE70D4F12"), ("b1:4A3A", "E6A6", "A6A6")]),
 "ambush_p2":    ("+", "ambush compares the height of the player who has passed", [("b1:4BC2", "10B303AA", "10B30408")]),
 "ladder_p2":    ("+", "enemy in mode $0F follows player 2 when player 1 is out", [("b1:4ADA", "A684", "A6A4")]),
 "whip_flee":    ("+", "an enemy that flees with the whip frees its record", [("b1:49D0", "81072416EE8841", "EE884181072413")]),
 "name_delete":  ("+", "name entry: delete removes the last letter, not the first", [("b3:6D27", "A7A4", "A7A5")]),
 "ending_frame": ("+", "ending: the woman is not missing for one frame", [("b3:7401", "3261861E178BC1327F", "861E178BC38E096B12")]),
 "hiscore_copy": ("+", "default high score table: copy 30 bytes, not 61", [("b3:6F8C", "C63C", "C61D")]),
 "block_slot":   ("+", "stone blocks of mission 4: the slot of player 2 is freed", [("b5:5923", "C41F", "C45F"), ("b5:5E3E", "841F", "845F")]),
 "roller":       ("+", "roller of the conveyor belt turns evenly", [("b5:5DBF", "8108250D", "8407260D")]),
 "turn_kick":    ("+", "turning jump kick keeps its picture until the landing", [("9694", "8105", "8104")]),
 "get_up":       ("+", "a player who gets up keeps his facing", [("9D12", "A6881F", "7E9007"), ("9007", "0006060007070700060008060806080608", "A6881F10260BDBB609F2102B0BD47E9D1C")]),
 "held_kick":    ("+", "a held enemy of type 3 measures the distance to the other player in x", [("A0B6", "A326", "A324")]),
 "release_flags":("+", "hold flags of a released enemy go into its own record", [("A3F7", "A78816", "A7A816")]),
 "fall_floor":   ("+", "a falling player notices special floors", [("A675", "840F", "84F0")]),
 "sunk_count":   ("+", "items that sink in the water are taken off their counters", [("BEE2", "6F84A68817810626037A0E3739", "CC0000ED043912121212121239")]),
 "drum_flip":    ("+", "a drum rolling left does not flip when it stops", [("BE22", "2031", "200C")]),
 "shaft_count":  ("+", "knife or dynamite lost down the shaft is taken off its counter", [("CD17", "2607", "2007")]),
 "trap_slide":   ("+", "items do not glide over the closed trap door", [("CD0A", "8107", "8104")]),
 "item_score":   ("+", "player 2 gets the points for hits with thrown items", [("b5:67F7", "8493", "84B3")]),
 "wall_holes":   ("+", "broken walls: right flag for the second wall, and no 258 turns per pass that slow down the last fight", [("b0:5B1F", "7F0A928601B70A93", "CC0201FD0A921212"), ("b0:5B37", "02", "00"), ("b0:5B6F", "02000004", "04000006"), ("b5:5DFD", "A6A4", "A621")]),
 "hole_jump":    ("+", "a body facing right falls into a hole where it is, not thousands of pixels away", [("b1:5DA9", "6D022A09DD00", "DD006D022A07")]),
 "step_back":    ("+", "the random decision of an enemy to step back from an attack counts", [("b1:5A79", "108E5ACCA6A59701BDFC0A2742", "CE5ACCA6C59701BDFC0A4D2742")]),
 "game_over":    ("+", "the game ends when the last life is lost in the pass that wins the section", [("883D", "48", "12"), ("8841", "8460", "8420")]),
 "entry_speed":  ("+", "two name entries at once: no extra steps by chance (each still runs twice per pass)", [("8881", "8540", "8500"), ("888F", "8520", "8500")]),
 "duel_stack":   ("+", "final duel lost by player 1: stage end from the main loop, no bytes left on the stack", [("84B1", "BD8550", "121212")]),
 "drum_track":   ("+", "sound: an effect no longer ends track 6 of the music (the drums)", [("s:834F", "8E0009", "8E000A")]),
 "effect_end":   ("+", "sound: the end of an effect stops its own timer, not those of channels 4 and 5", [("s:85B6", "586F855C6F85", "3A3A3A6F8412")]),
 "lost_command": ("+", "sound: a command that arrives while another is executed is kept", [("s:881B", "960A", "D60A")]),
 "event_gap":    ("-", "sound: a key off cannot wipe out an event (never observed)", [("s:83C0", "34021704333502847F2603A7A439", "170435A6A4847F2605A7A4391212")]),
 "operator_m1":  ("-", "sound: operator M1 is keyed on; changes the timbre of the whole game", [("s:87F0", "8AF0", "8A78")]),
 "sample_97":    ("-", "sound: sample 97 starts at its own beginning", [("s:89AC", "B4", "B7")]),
 "fence_climb":  ("-", "after a fall off a ladder the next fence can be climbed sideways", [("8DB7", "84FB", "84F7")]),
 "max_distance": ("-", "limit of the distance between two players tested for >=, not only for =", [("E1C8", "2606", "2506"), ("E1DE", "2606", "2506")]),
 "third_enemy":  ("-", "a third enemy joins in while another one is held (wakes code the original never runs)", [("b1:59F1", "02", "82")]),
 "up_jump":      ("-", "jump with the stick up goes straight up", [("9541", "2504", "2304")]),
 "rock_fall":    ("-", "a rock kicked over an edge falls to the floor below", [("C44C", "6F84", "1212")]),
 "belt_speed":   ("-", "items move with the conveyor belt", [(a, "8604", "8610") for a in ("C035", "C2E3", "C550", "C712", "C847", "CA7A")]),
 "block_level":  ("-", "stone blocks of mission 4: more, not fewer, on harder settings", [("b5:5725", "26DE", "27DE")]),
}
P = [("21j-2-3.25", 0, 0x8000), ("21a-3.24", 0x8000, 0x8000), ("21j-4.23", 0x10000, 0x8000), ("21j-1.26", 0x18000, 0x8000), ("21j-0-1", 0x20000, 0x8000)]
if "-l" in sys.argv: print("\n".join(f"{d} {n:14}{t}" for n, (d, t, _) in FIX.items())); sys.exit()
dest = f"{ROOT}/build_fix"
if sys.argv[1:2] == ["-o"]: dest = os.path.abspath(sys.argv[2]); del sys.argv[1:3]
want = [n for n, f in FIX.items() if f[0] == "+"] if len(sys.argv) < 2 else list(FIX) if sys.argv[1] == "all" else sys.argv[1:]
if set(want) - set(FIX): sys.exit(__doc__)
M = bytearray(b"".join(open(f"{ROOT}/roms/ddragon/{n}", "rb").read() for n, _, _ in P)); used = set()
off = lambda a: 0x18000 + int(a[2:], 16) if a[0] == "s" else int(a[1]) * 0x4000 + int(a[3:], 16) - 0x4000 if a[0] == "b" else 0x10000 + int(a, 16)
for n in want:
    for a, old, new in FIX[n][2]:
        o, x, y = off(a), bytes.fromhex(old), bytes.fromhex(new); assert len(x) == len(y), (n, a)
        if M[o:o + len(x)] != x: sys.exit(f"{n}: other bytes at {a}: {M[o:o + len(x)].hex()}")
        assert not used & set(range(o, o + len(x))), n
        used |= set(range(o, o + len(x))); M[o:o + len(y)] = y
# checksums of the self-test ($B856: three banked ROMs; $B893: $8000-$DFFF). Table and fifth test pattern ($B90F, not used) are found through the labels.
lab = {l.split()[2]: int(l.split()[1], 16) for f in glob.glob(f"{ROOT}/analysis/notes/main/*.notes") for l in open(f) if l.startswith("L ") and ":" not in l.split()[1]}
t = 0x10000 + lab["rom_checksums"]; pat = 0x10000 + lab["selftest_ram_patterns"] + 4
for i in range(3): M[t + i] = sum(M[i * 0x8000:(i + 1) * 0x8000]) & 255
M[pat] = (M[pat] + M[t + 3] - sum(M[0x18000:0x1E000])) & 255; assert sum(M[0x18000:0x1E000]) & 255 == M[t + 3]
out = f"{dest}/ddragon"; shutil.rmtree(out, ignore_errors=True); shutil.copytree(f"{ROOT}/roms/ddragon", out)
for n, o, s in P: open(f"{out}/{n}", "wb").write(M[o:o + s])
print("fixes:", " ".join(want), "->", out)
