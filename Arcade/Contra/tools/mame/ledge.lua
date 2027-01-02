-- stage 6, first cliff: walk right to the edge (distance about 2F8, feet about $94), turn left for one frame when the feet leave the ledge, then up. Prints 9013 runs and RESET.
dofile("../tools/mame/lib.lua")
local F = {}; for _, f in pairs(m.ioport.ports[":P1"].fields) do F[f.mask] = f end
local function inp(b) for k = 0, 5 do if F[1 << k] then F[1 << k]:set_value((b & (1 << k)) ~= 0 and 1 or 0) end end end
local n13, last, turned, prev, shown, back = 0, 0, nil, -1, 0, E("K_BACK", 4)
taps[#taps+1] = sp:install_read_tap(0x9013, 0x9013, "w", function() if pc() == 0x9013 then n13 = n13 + 1 end end)
taps[#taps+1] = sp:install_read_tap(0x8000, 0x8000, "r", function() if pc() == 0x8000 and fr > 100 then print("RESET", fr) end end)
hooks[#hooks+1] = function()
  if fr % 60 == 0 and fr > 600 then print(fr, "mode", rd(0x1001), rd(0x1005), rd(0x10c6), string.format("s %02X h %02X feet %02X dist %04X", rd(0x1201), rd(0x1204), rd(0x1206) + 32, rw(0x10b0))) end
  if rd(0x1001) ~= 2 and fr % 60 ~= 0 then end
  if rd(0x1005) ~= 4 or rd(0x10c6) ~= 6 then return end
  local s, h, feet = rd(0x1201), rd(0x1204), rd(0x1206) + 32
  if rd(0x1d40) >= 0xc0 then wr(0x1d40, 0x80) end
  local b = 2; if s == 0 and fr % 40 < 4 and feet > E("K_LOW", 0x98) then b = 34 end
  if s == 1 and prev == 0 and rd(0x1210) < 0x80 and not turned and rw(0x10b0) > 0x100 then turned = fr; print(fr, string.format("walked over an edge: feet %02X h %02X dist %04X", feet, h, rw(0x10b0))) end
  if turned then b = fr - turned < back and 1 or 4; if fr - turned < 40 and (n13 - last > 0 or fr - turned < 6) then print(fr, string.format("s %02X h %02X feet %02X +9 %02X 9013 runs %d", s, h, feet, rd(0x1219), n13 - last)) end; if fr - turned > 60 then turned = nil end end
  last = n13; prev = s; inp(b) end
