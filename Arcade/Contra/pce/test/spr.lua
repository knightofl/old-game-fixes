-- sync.lua 실행에서 K_EVERY(7) 프레임마다 스프라이트 표(VDC 안의 것)와 무늬 VRAM($4380-$7DFF)을 뜬다 -> runtime/spr_<K_TAG>.bin (pce/test/spr.py 가 읽는다)
dofile("../tools/mame/sync.lua")
local d = manager.machine.devices[":huc6270"]; local v = emu.item(d.items["0/m_vram"]); local sr = emu.item(d.items["0/m_sat"])
local ev, last = tonumber(os.getenv("K_EVERY") or 7), -1; local f = io.open("spr_" .. os.getenv("K_TAG") .. ".bin", "wb")
spn = emu.add_machine_frame_notifier(function() local k = n // ev; if n < 1 or k == last or not sr then return end; last = k
  local t = {string.pack("<I2", n)}; for a = 0, 255 do t[#t + 1] = string.pack("<I2", sr:read(a)) end
  for a = 0x4380, 0x7dff do t[#t + 1] = string.pack("<I2", v:read(a)) end; f:write(table.concat(t)); f:flush() end)
