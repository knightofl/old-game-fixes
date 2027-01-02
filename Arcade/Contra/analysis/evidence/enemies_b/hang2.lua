dofile("../analysis/evidence/enemies_b/log.lua")
local cnt, n, F, done = {}, 0, E("K_FROM", 1013), false; local first = {}
local function t(o) if fr >= F and not done then local p = pc(); if p == o then n = n + 1; local w = where(p); if not cnt[w] then cnt[w] = 0; first[#first+1] = w end; cnt[w] = cnt[w] + 1; if p == 0x8000 then done = true
  local l = {}; for k, v in pairs(cnt) do l[#l+1] = {k, v} end; table.sort(l, function(a, b) return a[2] > b[2] end); for i = 1, 60 do if l[i] then print(l[i][1], l[i][2]) end end; local s = ""; for i = math.max(1, #first - 60), #first do s = s .. " " .. first[i] end; print("last new", s)
  print(string.format("X=%04X Y=%04X U=%04X S=%04X", st["X"].value, st["Y"].value, st["U"].value, st["S"].value)); s = ""; for a = 0x1f80, 0x1fff do s = s .. string.format("%02X", rd(a)) end; print(s) end end end end
taps[#taps+1] = sp:install_read_tap(0x6000, 0xffff, "all", t)
