-- coverage of 9FB1-BE4F only (runtime/log/<K_TAG>.cov, same format as cov.lua) + the question file W_Q (functions with at(pc, fn))
dofile("../tools/mame/lib.lua"); local X, H = {}, {}
at = function(a, f) H[a] = H[a] or {}; table.insert(H[a], f) end
R = function(r) return st[r].value end
c = {}; inc = function(k, n) c[k] = (c[k] or 0) + (n or 1) end
rec = function(x, n) local t = {}; for i = -0x10, n or 0xb do t[#t+1] = string.format("%02X", rd(x + i & 0xffff)) end return table.concat(t, " ") end
say = function(...) print(string.format("f%d s%d/%d", fr, rd(0x10c6), rd(0x10c7)), string.format(...)) end
if os.getenv("W_Q") then assert(loadfile("../analysis/evidence/foes/" .. os.getenv("W_Q"), "t", _ENV))() end
taps[#taps+1] = sp:install_read_tap(0x9fb1, 0xbe4f, "q", function(o, v) if st["CURPC"].value == o then X[o] = true; local h = H[o]; if h then for _, f in ipairs(h) do f() end end end end)
stopper = emu.add_machine_stop_notifier(function() local f = io.open("log/" .. (os.getenv("K_TAG") or "run") .. ".cov", "w"); for k in pairs(X) do f:write(string.format("X main - %04X\n", k)) end; f:close()
  local t = {}; for k, n in pairs(c) do t[#t+1] = "TOTAL " .. k .. " " .. n end; table.sort(t); for _, s in ipairs(t) do print(s) end end)
do local last = ""; hooks[#hooks+1] = function() local s = string.format("mode %d step %d stage %d/%d", rd(0x1001), rd(0x1005), rd(0x10c6), rd(0x10c7)); if s ~= last then last = s; print("STEP", fr, s, string.format("scroll %04X %04X lives %02X", rw(0x10b4), rw(0x10b0), rd(0x1081))) end end end
