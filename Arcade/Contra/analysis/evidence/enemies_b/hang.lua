dofile("../analysis/evidence/enemies_b/log.lua")
local prevs = {}; local done
hooks[#hooks+1] = function()
  prevs[#prevs+1] = string.format("f%d pc %s S=%04X X=%04X Y=%04X U=%04X D=%02X%02X p1 h%04X v%d%02X st%02X %02X vh%04X vv%04X scroll y%04X fc%02X", fr, where(pc()), st["S"].value, st["X"].value, st["Y"].value, st["U"].value, st["A"].value, st["B"].value, rw(0x1203), rd(0x1213)&1, rd(0x1206), rd(0x1200), rd(0x1201), rw(0x120e), rw(0x1210), rw(0x10b0), rd(0x101f)); if #prevs > 40 then table.remove(prevs, 1) end end
taps[#taps+1] = sp:install_read_tap(0x8000, 0x8000, "rst", function() if pc() == 0x8000 and fr > 100 and not done then done = true; print("RESET at frame", fr); for _, l in ipairs(prevs) do print(l) end
  local s = {}; print("bank", bank) end end)
local c = 0; taps[#taps+1] = sp:install_read_tap(0x9013, 0x9013, "c9013", function() if pc() == 0x9013 then c = c + 1; if c == 1 then print(string.format("f%d 9013 first: h %04X v %04X old h %04X scroll_dy %02X vh %04X", fr, rw(0x1204), rw(0x1206), rw(0x1216), rd(0x10b9), rw(0x120e))) end end end)
hooks[#hooks+1] = function() if c > 0 then print("f"..fr.." 9013 executed "..c); c = 0 end end
local ring = {}
for _, r in ipairs({ {0x1530, 0x1534}, {0x1548, 0x154c} }) do taps[#taps+1] = sp:install_write_tap(r[1], r[2], "w"..r[1], function(o, d) if fr > 900 and not done then ring[#ring+1] = string.format("f%d %04X=%02X by %s X=%04X Y=%04X", fr, o, d, where(pc()), st["X"].value, st["Y"].value) end end) end
taps[#taps+1] = sp:install_read_tap(0x8000, 0x8000, "rst2", function() if pc() == 0x8000 and fr > 900 and #ring > 0 then for i = math.max(1, #ring - 25), #ring do print(ring[i]) end; ring = {} end end)
