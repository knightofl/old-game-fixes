-- Port: VRAM (64 KB) and RAM (8 KB) at the frames K_AT="99,105" after the start of the game (numbers as in introshot.lua) -> runtime/iv_<frame>.bin
local m = manager.machine; local mem = m.devices[":maincpu"].spaces["program"]; local fr, t, last = 0, 0, 0; local want = {}
for n in os.getenv("K_AT"):gmatch("%d+") do want[tonumber(n)] = true; last = math.max(last, tonumber(n)) end
local dev; for k, d in pairs(m.devices) do if k:find("huc6270") then dev = d end end; local vi; for k, i in pairs(dev.items) do if k:find("vram") then vi = i end end
f = emu.add_machine_frame_notifier(function() fr = fr + 1; local on = mem:read_u8(0x1F0026) ~= 0 and mem:read_u8(0x1F03A2) >= 0x80
  for k, x in pairs(m.ioport.ports[":ctrl:joypad2:BUTTONS"].fields) do if k == "P1 Run" then x:set_value((fr > 200 and fr % 100 < 6 and not on) and 1 or 0) end end
  if on or t > 0 then t = t + 1 end
  if want[t] then local it = emu.item(vi); local o = {}; for a = 0, 0x7fff do local w = it:read(a); o[#o + 1] = string.char(w & 255, w >> 8) end
    for a = 0, 0x1fff do o[#o + 1] = string.char(mem:read_u8(0x1f0000 + a)) end; local h = io.open("iv_" .. t .. ".bin", "wb"); h:write(table.concat(o)); h:close() end
  if t > last then m:exit() end end)
