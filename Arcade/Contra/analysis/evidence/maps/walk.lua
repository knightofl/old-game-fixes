-- walks through the base of K_STAGE (forced: cores and lock removed, room change requested through maze_walk/maze_dir as b6:6129 does); snapshot of every new kind of room
dofile("../tools/mame/lib.lua"); local rom = m.memory.regions[":maincpu"]; local last, n, seen, fin = 0, 0, {}, false
local step = { [0] = -64, 64, 4, -4 }; local turn = { [0] = {3,1,2,0}, {2,0,3,1}, {0,3,1,2}, {1,2,0,3} } -- left, back, right, ahead
local back = os.getenv("K_BACK")
hooks[#hooks+1] = function() if rd(0x10d4) ~= 5 or rd(0x1005) ~= 4 or rd(0x10c7) ~= 2 or fin then last = fr; return end
  local p, h = rw(0x10de), rd(0x10e1); local c = function(d) return rom:read_u8(rd(0x10cd) * 0x2000 + p + d - 0x6000) end
  if fr - last == 40 then local v = c(h); n = n + 1; print(string.format("f%d room %d x%d y%d dir%d value %02X plan h %02X v %02X lock %d", fr, n, rd(0x10b4), rd(0x10b0), h, v, rd(0x1ae0-12), rd(0x1ae0-10), rd(0x10e3)))
    if not seen[v] then seen[v] = true; print("  snapshot of value " .. string.format("%02X", v)); m.video:snapshot() end end
  if fr - last < 60 then return end; last = fr
  local t = turn[h]; local v = c(h); if v == 0x8b then print("last room"); fin = true return end
  local d; if back and rd(0x10b4) == 5 and rd(0x10b0) == 5 then d = t[2]; back = nil elseif v >= 3 then d = h elseif c(t[1]) >= 3 then d = t[1]; print("  way out left") elseif c(t[3]) >= 3 then d = t[3]; print("  way out right") else d = t[2]; print("  only back") end
  wr(0x3b20, 0); wr(0x10e3, 0); wr(0x336f, 0); wr(0x10e1, d); wr(0x10e0, 1) end
