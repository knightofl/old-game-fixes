if not rd then dofile("../tools/mame/lib.lua") end; local t = {}
local function tab(w) local s = ""; for a = 0x1120, 0x1167 do if (a - 0x1120) % 8 == 0 then s = s .. " |" end; s = s .. string.format("%02X", rd(a)) end; print("f"..fr, w, s) end
taps[#taps+1] = sp:install_read_tap(0x7AFA, 0x7AFA, "i", function() if pc() == 0x7AFA and bank == 0 and rd(0x100e) == rd(0x100e) then
  if not t.a then tab("table before"); t.a = 1 end; local e = rd(0x115f)
  -- player 1 just above rank 7 (the last), player 2 higher
  for i = 0, 3 do wr(0x107c + i, rd(0x115c + i)); wr(0x1088 + i, rd(0x1124 + 8 * E("K_P2", 3) + i)) end end end)
taps[#taps+1] = sp:install_read_tap(0x7C0E, 0x7C0E, "r", function() if pc() == 0x7C0E and bank == 0 then print(string.format("f%d after insertion of P2: ranks %d %d players %d P1 rec %02X ptr %04X tile %04X", fr, rd(0x3316), rd(0x3317), rd(0x3313), rd(0x3300), rw(0x3301), rw(0x3303))) end end)
taps[#taps+1] = sp:install_write_tap(0x1160, 0x1167, "w", function(o, d) if fr > 600 then print(string.format("f%d write %04X=%02X by %s", fr, o, d, where(pc()))) end end)
local last; hooks[#hooks+1] = function() if fr == 700 then wr(0x1005, 7); wr(0x1006, 0) end; local k = rd(0x1005) * 256 + rd(0x1006); if fr > 700 and k ~= last then last = k; tab(string.format("step %04X players %d", k, rd(0x3313))) end
  if fr > 700 and fr % 60 == 0 and rd(0x1005) == 7 then m.video:snapshot() end end
-- K_STICK: letters are changed too; K_NONE handled by score 0
if os.getenv("K_STICK") then hooks[#hooks+1] = function() if rd(0x1005) == 7 then for i = 1, 2 do for _, f in pairs(m.ioport.ports[":P" .. i].fields) do if f.mask == 1 then f:set_value(fr % 60 < 20 and 1 or 0) end; if f.mask == 2 then f:set_value(fr % 60 > 30 and 1 or 0) end; if f.mask == 16 and fr < 700 + E("K_STICK", 0) then f:set_value(0) end end end end end end
if os.getenv("K_NONE") then taps[#taps+1] = sp:install_read_tap(0x7AFC, 0x7AFC, "z", function() if pc() == 0x7AFC and bank == 0 then for i = 0, 3 do wr(0x107c + i, 0); wr(0x1088 + i, 0) end end end) end
