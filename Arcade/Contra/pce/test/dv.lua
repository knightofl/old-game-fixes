dofile("../tools/mame/sync.lua")
local at = tonumber(os.getenv("K_DUMP")); local done
subv = emu.add_machine_frame_notifier(function() if n >= at and not done then done = true
  local d = manager.machine.devices[":huc6270"]; local s = emu.item(d.items["0/m_vram"])
  local f = io.open("vram.bin", "wb"); for a = 0, 0x7fff do f:write(string.pack("<I2", s:read(a))) end f:close()
  local c = manager.machine.devices[":huc6260"]; for k, i in pairs(c.items) do local it = emu.item(i); if it.count == 512 then f = io.open("vce.bin", "wb"); for a = 0, 511 do f:write(string.pack("<I2", it:read(a))) end f:close() end end
  f = io.open("ram.bin", "wb"); for a = 0, 0x1fff do f:write(string.char(manager.machine.devices[":maincpu"].spaces["program"]:read_u8(0x1f0000 + a))) end f:close() end end)
