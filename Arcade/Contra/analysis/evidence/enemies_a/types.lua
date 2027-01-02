-- coverage + log of every enemy made (type, stage, place), snapshots of each type in every state, own-range events
dofile(os.getenv("K_COV") and "../tools/mame/cov.lua" or "../tools/mame/lib.lua")
local cnt, snapn, seen, q = {}, {}, {}, nil
local scr = m.screens[":screen"]
local TAG = os.getenv("K_TAG")
local function tapx(a, f) taps[#taps+1] = sp:install_read_tap(a, a, "e"..a, function() if pc() == a then f() end end) end
tapx(0xCE7A, function() local t, s = rd(0x3b06), rd(0x10c6); local k = string.format("t%02X s%d", t, s); cnt[k] = (cnt[k] or 0) + 1
  if cnt[k] <= 12 then print(string.format("f%d SPAWN %s h=%02X%02X v=%02X%02X X=%04X used1=%d", fr, k, rd(0x3b02), rd(0x3b03), rd(0x3b04), rd(0x3b05), st["X"].value,
   (function() local n=0; for x=0x1ae0,0x1d38,0x18 do if rd(x-0x10)~=0 then n=n+1 end end return n end)())) end end)
local minfree = { 99, 99 }
for _, a in ipairs({0xCD66,0xCDA5,0xCDE3,0xCE19,0xD4CE,0xCE78}) do local n=0; tapx(a, function() n=n+1; if n<=5 then print(string.format("f%d NOROOM %04X s%d type %02X", fr, a, rd(0x10c6), rd(0x3b06))) end end) end
local maxused = {}
hooks[#hooks+1] = function()
  local s = rd(0x10c6)
  for p = 1, 2 do local n = 0; for x = (p==1 and 0x19c0 or 0x1ae0), (p==1 and 0x1ad0 or 0x1d40), 0x18 do if rd(x-0x10) ~= 0 then n = n + 1 end end
    local k = "pool"..p.." s"..s; if n > (maxused[k] or 0) and rd(0x1005)==4 then maxused[k] = n end end
  for x = 0x19c0, 0x1d3f, 0x18 do local stt = rd(x-0x10); local t = rd(x-0xf); local lay = rd(x+4)
    if stt & 0x80 ~= 0 and rd(x-0xe) < 0x80 and rd(x-0x10+0x18) >= 0 and t <= 0x42 then
      local first = (x == 0x19c0 or true)
      local v = rd(x+3) & 1; local state = rd(x-0xe) + (stt & 4 ~= 0 and 0x40 or 0)
      if v == 0 and rd(x-0xd) == 0 and state > 0 then local k = string.format("%02X_s%d_%02X", t, s, state); seen[k] = (seen[k] or 0) + 1
        if seen[k] == 3 or seen[k] == 14 or seen[k] == 30 then local f = string.format("%s/t%s_%02d.png", "w_enemies_a", k, seen[k]); scr:snapshot(f)
          print(string.format("SNAP %s h=%02X v=%02X hp=%02X var=%02X st=%02X", f, rd(x-0xc), rd(x-0xa), rd(x+0x1a), rd(x+0x16), stt)) end end end end end
hooks[#hooks+1] = function() if fr % 120 == 0 and rd(0x1005) == 4 then print(string.format("f%d s%d/%d dist h=%04X v=%04X lock=%d boss=%d w=%02X", fr, rd(0x10c6), rd(0x10c7), rw(0x10b0), rw(0x10b4), rd(0x10e3), rd(0x3b2d), rd(0x3b61))) end end
emu.add_machine_stop_notifier(function() end)
stopper2 = emu.add_machine_stop_notifier(function() for k, n in pairs(cnt) do print("TOTAL", k, n) end; for k, n in pairs(maxused) do print("MAX", k, n) end end)
