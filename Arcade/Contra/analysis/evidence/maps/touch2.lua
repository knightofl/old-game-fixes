-- as touch.lua, but follows the instructions of the enemy shot routines after a mark (ring of the last 60 PCs before the reset)
dofile("../analysis/evidence/maps/touch.lua")
local ring, on, fin = {}, false, false
taps[#taps+1] = sp:install_read_tap(0x7946, 0x7946, "on", function() if pc() == 0x7946 and bank == 0 and not on and rd(st["U"].value-0x10) >= 0x80 then local u = st["U"].value; on = true; local s = ""; for i = -16, 7 do s = s .. string.format("%02X", rd(u+i)) end; print("record", s) end end)
taps[#taps+1] = sp:install_read_tap(0x1000, 0xffff, "pcs", function(o) if on and not fin and pc() == o then
  if o == 0x8000 then fin = true; print(table.concat(ring, " ")) return end
  ring[#ring+1] = string.format("%s%s", where(o), (o < 0x6000) and "!" or ""); if #ring > 70 then table.remove(ring, 1) end end end)
