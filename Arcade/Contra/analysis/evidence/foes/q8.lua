assert(loadfile("../analysis/evidence/foes/q6.lua", "t", _ENV))()
local done
hooks[#hooks+1] = function() if not done and rd(0x10d4) == 5 and rd(0x10c7) == 1 and rd(0x1005) < 5 then done = true; wr(0x10b0, 10); wr(0x10b4, 10); wr(0x10e1, 0); say("placed in the last leg of the maze") end end
at(0xb441, function() inc("B441 lob, view " .. string.format("%02X", rd(0x3b1a)) .. " foe type " .. rd(R"X"-0xf)) end)
at(0xb1b4, function() inc("B1B4 natural lob") end)
