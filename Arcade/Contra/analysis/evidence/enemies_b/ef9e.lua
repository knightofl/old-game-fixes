-- every distance check at EFA2: true 9 bit sum against the 8 bit sum
dofile("../analysis/evidence/enemies_b/log.lua")
local n, wrap, bad = 0, 0, {}; local kinds = {}
taps[#taps+1] = sp:install_read_tap(0xEFA2, 0xEFA2, "efa2", function() if pc() ~= 0xEFA2 then return end
  local x, y = st["X"].value, st["Y"].value; local dx, dy = math.abs(rd(x+9) - rd(y+0x2a)), math.abs(rd(x+0xa) - rd(y+0x2b))
  local a, lim, k = st["A"].value, rd(st["U"].value + st["B"].value), rd(x+0x16) // 2
  n = n + 1; kinds[k] = (kinds[k] or 0) + 1; if dx + dy > 255 then wrap = wrap + 1 end
  if dx + dy > 255 and a < lim then bad[#bad+1] = 1; print(string.format("f%d s%d WRAP type %02X kind %d dx %d dy %d sum %d -> %d < %d: shot refused", fr, rd(0x10c6), rd(x-0xf), k, dx, dy, dx+dy, a, lim)) end end)
stopper2 = emu.add_machine_stop_notifier(function() print("checks", n, "sum over 255", wrap, "refused by the wrap", #bad); for k, v in pairs(kinds) do print("kind", k, v) end end)
