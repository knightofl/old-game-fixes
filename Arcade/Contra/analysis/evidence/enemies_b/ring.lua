dofile("../analysis/evidence/enemies_b/log.lua")
local U = E("K_UNGOD", 1700)
hooks[#hooks+1] = function() if fr < U then return end; wr(0x1215, rd(0x1215) & 0x7f)
  local s = ""; for x = 0x19c0, 0x1d3f, 0x18 do if rd(x-0x10) & 0x40 ~= 0 and rd(x-0xf) == 0x26 and rd(x+4) < 8 then s = s .. string.format(" ring %02X/%02X", rd(x+9), rd(x+0xa))
    if os.getenv("K_AIMRING") and rd(0x3b2d) > 0 then wr(x-0xc, rd(0x1204)); wr(x-0xa, rd(0x1206)) end end end
  local t = string.format("p1 %02X state %02X boss %02X dead %d", rd(0x1200), rd(0x1201), rd(0x1ad0), rd(0x3b2d)); if t ~= lastt or s ~= "" and fr % 10 == 0 then lastt = t; print("f"..fr, t, string.format("h%02X v%02X", rd(0x123a), rd(0x123b)), s) end end
