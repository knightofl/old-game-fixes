-- BC6F patched: W_FIX=1 sets B = $32 for the right points; plus stage 3 statistics and pictures of right side foes
assert(loadfile("../analysis/evidence/foes/q2.lua", "t", _ENV))()
if E("W_FIX", 0) == 1 then at(0xbc72, function() if st["A"].value == 0xf4 then st["B"].value = 0x32 end end) end
local n = 0
at(0xbbac, function() if rd(0x1059) == 1 then local u = R"U"; n = n + 1; say("right side foe at h %02X v %02X", rd(u-0xc), rd(u-0xa)) end end)
