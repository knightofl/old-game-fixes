-- up to W_SN crops per type of foe/shot, at least W_GAP frames apart: prints CROP index kind type stage state sub x y ; crop.py cuts them out
dofile("../tools/mame/lib.lua"); local SN, GAP = E("W_SN", 6), E("W_GAP", 14); local n, last, idx = {}, {}, 0
local only = os.getenv("W_ONLY")
hooks[#hooks+1] = function() if rd(0x1001) ~= 2 or rd(0x1005) ~= 4 then return end; local stg, want = rd(0x10c6), false
  local function scan(kind, base, cntr, len) for i = 0, cntr - 1 do local x = base + i * len; local s, t, h, v = rd(x-0x10), rd(x-0xf), rd(x-0xc), rd(x-0xa)
    if s ~= 0 and h > 0x10 and h < 0xe0 and v > 0 and v < 0xd8 and rd(x+3) & 1 == 0 then local q = string.format("%s%02X-%d", kind, t, stg)
      if (not only or q:find(only)) and (n[q] or 0) < SN and fr - (last[q] or -99) >= GAP then n[q] = (n[q] or 0) + 1; last[q] = fr; want = true
        print(string.format("CROP %d %s %02X.%02X %d %d f%d", idx, q, rd(x-0xe), rd(x-0xd), h, v, fr)) end end end end
  scan("foe", 0x1660, 10, 0x48); scan("shot", 0x1540, 12, 0x18)
  if want then m.video:snapshot(); idx = idx + 1 end end
