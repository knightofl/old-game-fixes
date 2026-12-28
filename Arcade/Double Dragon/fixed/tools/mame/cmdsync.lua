-- sync.lua, plus every sound command with the number of the pass -> log/<K_TAG>.cmd (both machines; compare with tools/cmddiff.py)
dofile("../tools/mame/sync.lua")
local m = manager.machine; local pce = m.system.name == "pce"; local sp = m.devices[":maincpu"].spaces["program"]
local out = io.open("log/" .. os.getenv("K_TAG") .. ".cmd", "w"); local fr = 0
nf = emu.add_machine_frame_notifier(function() fr = fr + 1 end)
local function put(d) if sync_n then out:write(string.format("%d %02X %d\n", sync_n, d, fr)); out:flush() end end
if pce then local a; for l in io.lines(os.getenv("K_LBL") or "../pce/build/ddragon.lbl") do local x, k = l:match("^al (%x+) %.(%S+)$"); if k == "snd_buf" then a = tonumber(x, 16) - 0x2000 + 0x1f0000 end end
  sc = sp:install_write_tap(a, a + 7, "sc", function(o, d) put(d) end)
else sc = sp:install_write_tap(0x380e, 0x380e, "sc", function(o, d) put(d) end) end
