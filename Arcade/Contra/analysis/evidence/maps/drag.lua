-- does the third boss (CA0) still live when the B item (EE0) comes?  stage 6, start scroll near CA0 not possible: first two bosses removed by status 0, third kept at $1C hits. No barrier; player kept alive by blinking off/on is NOT used: lives stay (K_KEEP)
dofile("../tools/mame/lib.lua"); local lastd = 0
hooks[#hooks+1] = function() if rd(0x1005) ~= 4 or rd(0x10c6) ~= 6 then return end
  local d = rw(0x10b0); if d < 0xc80 then if d > 0x120 then for a = 0x1d40, 0x1d9f do wr(a, 0) end end elseif rd(0x1d40) ~= 0 and d < 0x1100 then wr(0x1d7f, 0x1c) end
  wr(0x1246, 100); if rd(0x1200) & 0x40 ~= 0 then wr(0x1200, rd(0x1200) & 0xbf) end
  if d >= 0xc80 and fr % 30 == 0 and d < 0x1100 then print(string.format("f%d dist %04X boss st %02X state %02X act %02X h %02X v %02X time %02X | player h %02X weapon %02X", fr, d, rd(0x1d40), rd(0x1d41), rd(0x1d42), rd(0x1d44), rd(0x1d46), rd(0x1d9f), rd(0x1204), rd(0x1215))) end
  for x = 0x19c0, 0x1d3f, 0x18 do if rd(x-0x10) ~= 0 and rd(x-0xf) == 7 and d > 0xc80 and d < 0x1100 and fr % 10 == 0 then print(string.format("f%d item variant %d gives %02X h %02X dist %04X", fr, rd(x+0x16), rd(x+0x17), rd(x-0xc), d)) end end end
