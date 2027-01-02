-- stage 0: drop into the water, dive, swim right; logs state, status (b6 = can be hit), air
dofile("../tools/mame/lib.lua")
local F = {}; for _, f in pairs(m.ioport.ports[":P1"].fields) do F[f.mask] = f end
local function inp(b) for k = 0, 5 do if F[1 << k] then F[1 << k]:set_value((b & (1 << k)) ~= 0 and 1 or 0) end end end
local last, t, dived = "", 0, 0
hooks[#hooks+1] = function() if rd(0x1005) ~= 4 then return end
  local s, b = rd(0x1201), 0; if rd(0x1246) > 0 and E("K_NB",1) == 1 then wr(0x1246, 1) end
  t = t + 1
  if s == 3 then b = (rd(0x122e-0x0) == 0 and t % 20 < 10) and 8 or 0 elseif s == 4 then dived = dived + 1; b = dived > 30 and E("K_DIR", 2) or 0
  elseif s == 0 then b = (t % 40 < 4) and 0x28 or 8 end
  inp(b)
  local z = string.format("state %02X status %02X code %02X", s, rd(0x1200), rd(0x123f))
  if z ~= last then last = z; print(fr, z, string.format("h %02X v %02X air %02X dist %04X in %02X", rd(0x1204), rd(0x1206), rd(0x123c), rw(0x10b0), b)) end
  if s == 4 and dived > 40 and E("K_FOE", 0) == 1 then local u = 0x1660; wr(u-0xf, 6); wr(u-0xc, rd(0x1204)); wr(u-0xa, rd(0x1206)); wr(u-0x10, 0xc0) end
  if s == 4 and dived == 60 then m.video:snapshot() end
end
