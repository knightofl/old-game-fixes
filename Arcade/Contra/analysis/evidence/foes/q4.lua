-- corridors: free shot records when a walker (type 0) wants to shoot, natural and forced (W_FILL=1: all 8 records taken in that frame)
assert(loadfile("../analysis/evidence/foes/q2.lua", "t", _ENV))()
local fill, track = E("W_FILL", 0) == 1, {}
at(0xb18d, function() local x = R"X"; local n = 0; for y = 0x1540, 0x1600 - 1, 0x18 do if rd(y-0x10) == 0 then n = n + 1 end end; inc("walker shoots, free records " .. n)
  if fill then for y = 0x1540, 0x1600 - 1, 0x18 do if rd(y-0x10) == 0 then wr(y-0x10, 1); wr(y-0xf, 0xff); fillt = fr end end end
  if not track[x] then track[x] = { t = fr, n = 0, h = rd(x-0xc) } end; track[x].n = track[x].n + 1; if n == 0 or fill then say("walker %04X h %02X dir %02X free %d", x, rd(x-0xc), rd(x-3), n) end end)
hooks[#hooks+1] = function() if fillt and fr > fillt then for y = 0x1540, 0x1600 - 1, 0x18 do if rd(y-0x10) == 1 and rd(y-0xf) == 0xff then wr(y-0x10, 0) end end; fillt = nil end
  for x, e in pairs(track) do if rd(x-0x10) == 0 or rd(x-0xf) ~= 0 or rd(x-0xe) > 1 then inc("walkers with " .. e.n .. " shot attempts"); if fill or e.n < 3 then say("walker %04X gone after %d frames, attempts %d, h %02X -> %02X step %02X timer %02X", x, fr - e.t, e.n, e.h, rd(x-0xc), rd(x-0xe), rd(x+5)) end; track[x] = nil end end end
-- middle man of the group
local mid
at(0xb3d5, function() mid = { x = R"X", n = 0 } end)
hooks[#hooks+1] = function() if mid then mid.n = mid.n + 1; if mid.n % 10 == 1 then say("middle man: h %02X step %02X dir %02X vh %04X", rd(mid.x-0xc), rd(mid.x-0xe), rd(mid.x-3), rw(mid.x-2)) end; if rd(mid.x-0x10) == 0 or mid.n > 120 then mid = nil end end end
