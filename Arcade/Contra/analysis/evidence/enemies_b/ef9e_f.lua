-- forced: just before the check the centre of the player is put so that dx + dy = K_SUM (within 0-255 on both axes); restored at EFA2
dofile("../analysis/evidence/enemies_b/ef9e.lua")
local sum, save = E("K_SUM", 0x105)
taps[#taps+1] = sp:install_read_tap(0xEF88, 0xEF88, "f1", function() if pc() ~= 0xEF88 then return end
  local x, y = st["X"].value, st["Y"].value; local ex, ey = rd(x+9), rd(x+0xa); save = { y, rd(y+0x2a), rd(y+0x2b) }
  local px = ex < 128 and 0xE0 or 0x10; local need = sum - math.abs(ex - px); local py = ey + need <= 0xE8 and ey + need or ey - need
  if py >= 0 and need >= 0 then wr(y+0x2a, px); wr(y+0x2b, py) end end)
local cr, sk = 0, 0
taps[#taps+1] = sp:install_read_tap(0xEFA2, 0xEFA2, "f2", function() if pc() == 0xEFA2 and save then print(string.format("f%d type %02X enemy %02X/%02X player %02X/%02X A=%02X", fr, rd(st["X"].value-0xf), rd(st["X"].value+9), rd(st["X"].value+0xa), rd(save[1]+0x2a), rd(save[1]+0x2b), st["A"].value)); wr(save[1]+0x2a, save[2]); wr(save[1]+0x2b, save[3]) end end)
taps[#taps+1] = sp:install_read_tap(0xEFAA, 0xEFAA, "f3", function() if pc() == 0xEFAA then print("  -> shot") end end)
taps[#taps+1] = sp:install_read_tap(0xEFA4, 0xEFA4, "f4", function() if pc() == 0xEFA4 then print("  -> refused") end end)
