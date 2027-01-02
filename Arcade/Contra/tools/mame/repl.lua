-- map_replace_blocks($C72D) 호출 기록: 스테이지, 표시 거리(x, y), 교체 번호(3B5C), 타일 주소($10AC). K_PLAY, K_STAGE 등은 lib.lua
dofile("../tools/mame/lib.lua")
local seen, hi = {}, 0
taps[#taps + 1] = sp:install_write_tap(0x10ac, 0x10ad, "ac", function(o, d) local p = pc()
  if p < 0xc76a or p > 0xc772 then return end
  if o == 0x10ac then hi = d; return end
  local dy, dx = rd(0x10b9), rd(0x10b8); if dy > 127 then dy = 256 - dy end; if dx > 127 then dx = 256 - dx end
  local s = string.format("R %d %02X %04X %d %d type %02X", rd(0x10c6), rd(0x3b5c), hi * 256 + d, rw(0x10b0) - dy, rw(0x10b4) - dx, rd(st["X"].value - 0xf))
  if not seen[s] then seen[s] = true; print(s) end end)
hooks[#hooks + 1] = function() if fr % 2400 == 0 then print("end", fr, "stage", rd(0x10c6), rw(0x10b0), rw(0x10b4)) end end
