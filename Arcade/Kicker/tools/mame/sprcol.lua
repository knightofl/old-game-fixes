-- Which sprite code / colour pairs reach the sprite RAM, and the largest number of sprites per 16 pixel band: log/sprcol*.txt
local mem = manager.machine.devices[":maincpu"].spaces["program"]; local n, mx, fr = {}, 0, 0
sc = emu.add_machine_frame_notifier(function() fr = fr + 1; if fr < 750 then return end
  local line = {}
  for o = 0, 46, 2 do local a, y = mem:read_u8(0x2800 + o), mem:read_u8(0x2801 + o)
    if y ~= 0 then local c, x = mem:read_u8(0x3001 + o), mem:read_u8(0x3000 + o); local k = (a & 15) * 256 + c; n[k] = (n[k] or 0) + 1
      for l = x, x + 15 do line[l] = (line[l] or 0) + 1; if line[l] > mx then mx = line[l] end end end end end)
scs = emu.add_machine_stop_notifier(function() local f = io.open("log/sprcol" .. (os.getenv("K_TAG") or "") .. ".txt", "w"); f:write("max per line " .. mx .. "\n")
  for k, v in pairs(n) do f:write(string.format("%d %02X %d\n", k // 256, k % 256, v)) end f:close() end)
dofile(os.getenv("K_ROOT") .. "/tools/mame/trace.lua")
