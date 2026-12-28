local m = manager.machine; math.randomseed(5); local c = m.devices[":maincpu"]; local S = c.state["S"]; local sp = c.spaces["program"]
local lo, pcv = 0xffff, 0; local cp = c.state["CURPC"]
t = sp:install_write_tap(0x0e80, 0x0fff, "s", function(o) if S.value < lo and S.value > 0xe00 and cp.value > 0x8100 then lo = S.value; pcv = cp.value end end)
dofile("../tools/mame/player.lua"); local fr = 0
n = emu.add_machine_frame_notifier(function() fr = fr + 1; player(fr, m, sp) end)
q = emu.add_machine_stop_notifier(function() local f = io.open("log/stk.txt", "w"); f:write(string.format("min S %04X at %04X\n", lo, pcv)); f:close() end)
