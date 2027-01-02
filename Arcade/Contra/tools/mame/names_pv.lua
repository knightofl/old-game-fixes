-- pvtrace.lua plus a forced name entry (game step 7) at frames 700, 700 + N_EVERY, ...: N_SCORES="p1:p2,.." = place (0-7, 8 = not in the list) whose score each player gets. Forced: scores and the game step.
dofile("../tools/mame/pvtrace.lua")
local L, k, every = {}, 0, E("N_EVERY", 900); for a, b in (os.getenv("N_SCORES") or "0:3"):gmatch("(%d):(%d)") do L[#L + 1] = { tonumber(a), tonumber(b) } end
local function put(p, n) for i = 0, 3 do wr(p + i, n < 8 and rd(0x1124 + 8 * n + i) or 0) end end
local last; hooks[#hooks + 1] = function()
  if fr >= 700 and (fr - 700) % every == 0 and rd(0x1001) == 2 and k < #L then k = k + 1; put(0x107c, L[k][1]); put(0x1088, L[k][2]); wr(0x1005, 7); wr(0x1006, 0); wr(0x1007, 0); print("forced", fr, L[k][1], L[k][2]) end
  local s = rd(0x1005) * 256 + rd(0x1007); if s ~= last then last = s; print(fr, string.format("mode %d step %d sub %d players %d", rd(0x1001), rd(0x1005), rd(0x1007), rd(0x3313))) end end
