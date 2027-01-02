assert(loadfile("../analysis/evidence/foes/q2.lua", "t", _ENV))()
-- A859 against a protected player: what happens to the player record
local watch
at(0xa884, function() watch = 6; inc("A884 frogman hits, protected=" .. (rd(R"U"+5) >> 7)); say("frogman hits player %04X: %s", R"U", rec(R"U")) end)
hooks[#hooks+1] = function() if watch then watch = watch - 1; if watch % 3 == 0 then say("  player record after it: %s", rec(0x1210)) end; if watch == 0 then watch = nil end end end
-- shield gunner: frames from the first death to the release of the record, number of restarts
local d = {}
at(0xad34, function() local x = R"X"; d[x] = d[x] or { t = fr, n = 0 }; d[x].n = d[x].n + 1 end)
hooks[#hooks+1] = function() for x, e in pairs(d) do if rd(x-0x10) == 0 or rd(x-0xf) ~= 0xc then say("shield gunner %04X gone after %d frames, %d hits on the weak point", x, fr - e.t, e.n); d[x] = nil end end end
