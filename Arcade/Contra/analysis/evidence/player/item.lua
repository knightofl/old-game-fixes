-- stage 0: kill the flyer as soon as it is well inside, force the item variant K_VAR, let the player collect it; snapshots of the item and of the weapon afterwards
dofile("../tools/mame/lib.lua"); local v, hit, got, n = E("K_VAR", 0), false, false, 0
taps[#taps+1] = sp:install_read_tap(0xd661, 0xd661, "it", function() if pc() == 0xd661 then wr(st["X"].value + 0x16, v) end end)
local item; local function pos(x) return 239 - rd(x-0xc) , rd(x-0xa) + 24 end
taps[#taps+1] = sp:install_read_tap(0x9188, 0x9188, "pk", function() if pc() == 0x9188 then local x = st["X"].value; got = fr; print(fr, string.format("picked up value %02X, weapon before %02X", rd(x+0x22), rd(x+5))) end end)
hooks[#hooks+1] = function() if rd(0x1005) ~= 4 then return end
  for x = 0x19c0, 0x1d3f, 0x18 do if rd(x-0x10) >= 0x40 and rd(x-0xf) == 0 and rd(x+4) < 8 and rd(x-0xe) == 1 and rd(x-0xc) > 0x60 and rd(x-0xc) < 0xa0 and not hit then wr(x-0x10, rd(x-0x10) | 0x20); wr(x+0x1a, 1); hit = fr; print(fr, "flyer hit") end
    if rd(x-0x10) ~= 0 and rd(x-0xf) == 7 and rd(x-0xe) == 1 and not got then item = x; if hit and fr - hit == 16 then local a, b = pos(x); print(fr, string.format("ITEM %d %d", a, b)); m.video:snapshot() end
      if hit and fr - hit > 20 then wr(0x1204, (rd(x-0xc) - 0x10) & 0xff); wr(0x1206, rd(x-0xa) - 0x10) end end end
  if got and fr - got > 40 and rd(0x1201) == 0 and (fr - got) % 6 == 0 and n < 5 then n = n + 1; print(fr, string.format("weapon %02X barrier %02X%02X", rd(0x1215), rd(0x121a), rd(0x121b))); m.video:snapshot() end end
