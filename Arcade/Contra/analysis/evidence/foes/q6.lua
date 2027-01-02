-- forced: W_ROOM=1 corridor room picture 0B while the throwers (type 3, 6) decide; W_T10=1 spawned type 0 become type $10. Views of the rooms seen
assert(loadfile("../analysis/evidence/foes/q4.lua", "t", _ENV))()
local views, keep, shots = {}, nil, 0
hooks[#hooks+1] = function() if rd(0x10d4) == 5 and rd(0x1005) == 4 then local v = rd(0x3b1a); local k = string.format("stage %d view %02X", rd(0x10c6), v); if not views[k] then views[k] = 1; inc("seen " .. k) end end
  if keep then keep.n = keep.n + 1; local x = keep.x; if keep.n % 8 == 1 then say("thrower %04X h %02X step %02X timer %02X; shot type %02X step %02X at %02X,%02X st %02X", x, rd(x-0xc), rd(x-0xe), rd(x+5), rd(keep.y-0xf), rd(keep.y-0xe), rd(keep.y-0xc), rd(keep.y-0xa), rd(keep.y-0x10)); if shots < 12 then shots = shots + 1; m.video:snapshot() end end; if keep.n > 100 then keep = nil end end end
if E("W_ROOM", 0) == 1 then if E("W_VIEW", 1) == 1 then at(0xb430, function() v0 = rd(0x3b1a); wr(0x3b1a, 0x0b) end); at(0xb435, function() wr(0x3b1a, v0) end) end
  at(0xb441, function() if not keep then keep = { x = R"X", y = R"Y", n = 0 } end end) end
if E("W_T10", 0) == 1 then at(0xbbb8, function() local u = R"U"; if rd(u-0xf) == 0 then wr(u-0xf, 0x10) end end)
  at(0xaf2a, function() local x = R"X"; say("type 10 stops at an edge: h %02X v %02X dir %02X, p1 h %02X", rd(x-0xc), rd(x-0xa), rd(x-3), rd(0x1204)); if shots < 6 then shots = shots + 1; snapin = 40 end end)
  hooks[#hooks+1] = function() if snapin then snapin = snapin - 1; if snapin == 0 then snapin = nil; m.video:snapshot() end end end end
