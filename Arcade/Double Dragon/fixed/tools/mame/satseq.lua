-- Port: every K_STEP frames VRAM + RAM from the start of the picture with players on (K_MODE=demo: nobody touches the controls; play: sync.lua plays, its variables) -> runtime/sq/NNNNN.bin
local m = manager.machine; local mem = m.devices[":maincpu"].spaces["program"]; local step, max = tonumber(os.getenv("K_STEP") or "4"), tonumber(os.getenv("K_TO") or "1600")
if os.getenv("K_MODE") ~= "demo" then dofile("../tools/mame/sync.lua") end
local dev; for k, d in pairs(m.devices) do if k:find("huc6270") then dev = d end end; local vi; for k, i in pairs(dev.items) do if k:find("vram") then vi = i end end
local t = 0
sq = emu.add_machine_frame_notifier(function() if t == 0 and (mem:read_u8(0x1F03A2) < 0x80 or os.getenv("K_MODE") ~= "demo" and mem:read_u8(0x1F0026) == 0) then return end; t = t + 1
  if t % step == 0 then local it = emu.item(vi); local o = {}; for a = 0, 0x7fff do local w = it:read(a); o[#o + 1] = string.char(w & 255, w >> 8) end
    o[#o + 1] = mem:read_range(0x1F0000, 0x1F1FFF, 8); local h = io.open(string.format("sq/%05d.bin", t), "wb"); h:write(table.concat(o)); h:close() end
  if t >= max then m:exit() end end)
