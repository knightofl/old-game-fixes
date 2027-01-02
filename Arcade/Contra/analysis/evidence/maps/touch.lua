-- b0:79A2 taken: state before/after; passes of the 796D loop; writes made by 7940/7946; reset detection.  K_BARRIER=frame: normal barrier from that frame (timer long), no K_GOD
dofile("../tools/mame/lib.lua")
local n, inb, log, passes, done = 0, false, {}, 0, false
local function r(t) return st[t].value end
taps[#taps+1] = sp:install_read_tap(0x7939, 0x7939, "t", function() if pc() ~= 0x7939 or bank ~= 0 then return end
  if passes == 0 or true then n = n + 1 end
  if n <= E("K_N", 6) then print(string.format("f%d touch X=%04X U=%04X left=%02X +5=%02X p1=%02X p2=%02X v%d", fr, r"X", r"U", rd(0x1054), rd(r"X"+5), rd(0x1200), rd(0x12c0), rd(0x1d89))) end end)
local hits = 0
taps[#taps+1] = sp:install_read_tap(0x7942, 0x7942, "h", function() if pc() == 0x7942 and bank == 0 then hits = hits + 1; if (r"U" > 0x18e8 or hits <= E("K_H", 40)) then print(string.format("f%d  marks U=%04X (record %04X) status %02X type %02X left=%02X", fr, r"U", r"U"-0x10, rd(r"U"-0x10), rd(r"U"-0xf), rd(0x1054))) end end end)
taps[#taps+1] = sp:install_read_tap(0x8000, 0x8000, "rst", function() if pc() == 0x8000 and fr > 100 and not done then done = true; print("RESET f"..fr.." S="..string.format("%04X", r"S")) end end)
local last = -1
hooks[#hooks+1] = function() local s = rd(0x1d40); if s ~= last then last = s; print(string.format("f%d boss status %02X variant %d dist %04X", fr, s, rd(0x1d89), rw(0x10b0))) end
  if E("K_BARRIER", 0) > 0 and fr >= E("K_BARRIER", 0) and rd(0x1005) == 4 then wr(0x1215, rd(0x1215) | 0x80); if rd(0x121a) < 2 then wr(0x121a, 2) end end end
local sc = {}; hooks[#hooks+1] = function() if fr == E("K_PICK", 0) then wr(0x1232, 0x80); print("f"..fr.." barrier item given") end
  if fr % 10 == 0 and rd(0x1005) == 4 and rd(0x1d40) >= 0x80 then local s = string.format("%04X%04X", rw(0x107c), rw(0x107e)).." "..string.format("%04X%04X", rw(0x1088), rw(0x108a)); if s ~= sc[1] then sc[1] = s; if os.getenv("K_SC") then print("f"..fr.." score "..s.." boss hits left "..rd(0x1d7f).." barrier "..rd(0x121a)) end end end end
stopper = emu.add_machine_stop_notifier(function() print("touches", n, "marks", hits) end)
