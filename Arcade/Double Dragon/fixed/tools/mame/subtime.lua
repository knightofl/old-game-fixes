-- sync.lua on the arcade: per pass objects, sprites, time of the sprite CPU (frames), frames of the pass, loop -> prof/subtime.txt
dofile("../tools/mame/sync.lua")
local m = manager.machine; local cpu = m.devices[":maincpu"]; local sp = cpu.spaces["program"]; local fr, last, t0, ts, no, t1 = 0, 0, 0, 0, 0, 0; local F = 1 / 57.444853
local out = io.open("prof/subtime.txt", "w"); local now = function() return m.time:as_double() end
nf = emu.add_machine_frame_notifier(function() fr = fr + 1 end)
a1 = sp:install_write_tap(0x380f, 0x380f, "n", function() t0 = now(); no = sp:read_u8(0x3a1) end)
a2 = sp:install_write_tap(0x0e3e, 0x0e3e, "d", function(o, d) if d == 1 then ts = now() - t0; tn = now() end end)
a3 = sp:install_write_tap(0x380b, 0x380b, "f", function(o, d) local p = cpu.state["PC"].value; if p > 0x8300 and p < 0x8700 then
  out:write(string.format("%04X %d %d %.4f %.4f %d\n", p, no // 2, sp:read_u8(0x21fd), ts / F, (now() - t0) / F, fr - last)); last = fr end end)
