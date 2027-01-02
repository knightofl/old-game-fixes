-- forced: giant (boss variant 0/2) throws three at once: +$39 = 1, +$35 = 3; pictures of shot types 1, 9, $A; pictures of foe type 8
local n, m8, seen = 0, 0, {}
hooks[#hooks+1] = function() if rd(0x10c6) ~= 6 or rd(0x1005) ~= 4 then return end
  if rd(0x1d40) >= 0x80 and rd(0x1d89) ~= 1 then wr(0x1d89, 0x02); if fr % 900 > 100 then wr(0x1d7f, 0x20) end; wr(0x1d50 + 0x39, 1); wr(0x1d50 + 0x35, 3) end
  local want
  for x = 0x1540, 0x1659, 0x18 do if rd(x-0x10) ~= 0 and rd(x-0xf) == 9 or rd(x-0xf) == 0xa then inc("shot type " .. rd(x-0xf)) end
    if rd(0x1d40) >= 0x80 and rd(0x1d89) ~= 1 and rd(x-0x10) ~= 0 and rd(x-0xf) == 1 and n < 6 and fr % 10 == 0 then n = n + 1; want = true; say("SHOT1 state %02X at %02X,%02X", rd(x-0xe), rd(x-0xc), rd(x-0xa)) end end
  for x = 0x1660, 0x18ff, 0x48 do if rd(x-0x10) ~= 0 and rd(x-0xf) == 8 and m8 < 3 and fr % 60 == 30 then m8 = m8 + 1; want = true; say("FOE8 st %02X at %02X,%02X code %02X%02X", rd(x-0x10), rd(x-0xc), rd(x-0xa), rd(x-8), rd(x-7)) end end
  if want then m.video:snapshot() end end
at(0xa1a2, function() inc("A1A2 type 1 state 2") end); at(0xa39d, function() inc("A39D type A") end)
