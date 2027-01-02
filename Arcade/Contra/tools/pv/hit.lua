-- plain counter of entries of the routines in PV_LIST, with stack top and caller; PV_WITH = scenario
local real, done = dofile, false
dofile = function(p) if p:match("lib%.lua$") then if done then return end; done = true end; return real(p) end
dofile("../tools/mame/lib.lua"); real(os.getenv("PV_WITH"))
local H, last = {}, 0
for l in io.lines(os.getenv("PV_LIST")) do local b, a = l:match("(%S+) (%x+)"); a = tonumber(a, 16); b = b == "-" and -1 or tonumber(b, 16); local e = { a = a, n = 0, t = "" }; H[#H + 1] = e
  taps[#taps + 1] = sp:install_read_tap(a, a, "h" .. a, function() if st["CURPC"].value == a and (b < 0 or b == bank) then e.n = e.n + 1; if e.n < 4 then e.t = e.t .. string.format(" f%d/%04X/%04X", fr, st["S"].value, rw(st["S"].value)) end end end) end
st7 = emu.add_machine_stop_notifier(function() for _, e in ipairs(H) do print(string.format("HIT %04X %d%s", e.a, e.n, e.t)) end end)
