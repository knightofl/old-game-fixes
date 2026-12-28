dofile(os.getenv("K_ROOT") .. "/tools/mame/shot.lua")
-- PC Engine port: snapshots every K_SNAP frames, state of the kernel once a second
local m = manager.machine; local cpu = m.devices[":maincpu"]; local mem = cpu.spaces["program"]
local R = 0x1F0000; local fr = 0; local snap = tonumber(os.getenv("K_SNAP") or "120")
local lbl = {}; for l in io.lines((os.getenv("K_BUILD") or os.getenv("K_ROOT") .. "/pce/build") .. "/shaolin.lbl") do local a, n = l:match("^al (%x+) %.(%S+)"); if a then lbl[n] = tonumber(a, 16) end end
for l in io.lines(os.getenv("K_ROOT") .. "/pce/gen/ram.inc") do local n, a = l:match("^(%S+) = %$(%x+)"); if n then lbl[n] = tonumber(a, 16) end end
local function v(n) local a = lbl[n]; if a >= 0x2000 then a = a - 0x2000 end; return mem:read_u8(R + a) end
pl = emu.add_machine_frame_notifier(function() fr = fr + 1
  if fr % 60 == 0 then print(string.format("f%d pc=%04X main=%d attract=%d sub=%d lost=%d frames=%d fc=%02X%02X tasks=%02X/%02X", fr, cpu.state["CURPC"].value,
    v("main_state"), v("attract_state"), v("sub_state"), mem:read_u8(R + lbl.lost), mem:read_u8(R + lbl.frames), mem:read_u8(R + 0xA1F), mem:read_u8(R + 0xA20), mem:read_u8(R+0xA13), mem:read_u8(R+0xA15))) end
  if fr % snap == 0 then shot(string.format("%s%06d", os.getenv("K_TAG") or "pce", fr)) end end)
