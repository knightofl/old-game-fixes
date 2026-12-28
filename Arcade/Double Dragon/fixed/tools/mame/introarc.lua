-- Arcade: coin, start, then a picture and the draw list for every frame of the opening scene (same frame numbers as introshot.lua)
local m = manager.machine; local mem = m.devices[":maincpu"].spaces["program"]; local fr, t = 0, 0; local P = m.ioport.ports
local function set(p, f, v) for k, x in pairs(P[p].fields) do if k == f then x:set_value(v) end end end
local log = io.open("introarc.txt", "w"); local b = tonumber(os.getenv("K_TO") or "160")
f = emu.add_machine_frame_notifier(function() fr = fr + 1; local q = fr % 200
  local on = mem:read_u8(0x26) ~= 0 and mem:read_u8(0x3A2) >= 0x80
  set(":P2", "Coin 1", (not on and fr > 400 and q < 20) and 1 or 0); set(":P1", "1 Player Start", (not on and fr > 400 and q >= 150 and q < 160) and 1 or 0)
  if on or t > 0 then t = t + 1; if t <= b then m.video:snapshot()
    local s = t .. " fc " .. mem:read_u8(0x51) .. " list"; for i = 0, 31 do s = s .. string.format(" %02X", mem:read_u8(0x381 + i)) end; log:write(s, "\n") else log:close(); m:exit() end end end)
