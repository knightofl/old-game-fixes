-- Port: starts a game with RUN and takes a picture of every frame from K_FROM to K_TO after the game has started (in_game set) -> snapshot directory
local m = manager.machine; local mem = m.devices[":maincpu"].spaces["program"]; local E = function(n, d) return tonumber(os.getenv(n) or "") or d end
local a, b = E("K_FROM", 1), E("K_TO", 400); local fr, t = 0, 0; local log = io.open("introshot.txt", "w")
f = emu.add_machine_frame_notifier(function() fr = fr + 1
  local on = mem:read_u8(0x1F0026) ~= 0 and mem:read_u8(0x1F03A2) >= 0x80
  for k, x in pairs(m.ioport.ports[":ctrl:joypad2:BUTTONS"].fields) do if k == "P1 Run" then x:set_value((fr > 200 and fr % 100 < 6 and not on) and 1 or 0) end end
  if on or t > 0 then t = t + 1 end
  if t >= a and t <= b then m.video:snapshot(); log:write(t, " fc ", mem:read_u8(0x1F0051), " cam ", mem:read_u8(0x1F003C) * 256 + mem:read_u8(0x1F003D), " dl_n\n") end
  if t > b then log:close(); m:exit() end end)
