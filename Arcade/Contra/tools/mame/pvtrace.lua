-- Records calls of routines: registers and memory $0C00-$5FFF at the entry and at the return. PV_LIST = file with lines "bank|- address", PV_N = samples per routine. PV_WITH = scenario script that loads lib.lua itself (relative to runtime/). -> runtime/pv/<K_TAG>.trc   (read by tools/pv.py)
dofile(os.getenv("PV_WITH") or "../tools/mame/lib.lua"); if os.getenv("R_BTN") then dofile("../tools/mame/btn.lua") end
local want, N = {}, E("PV_N", 4); for l in io.lines(os.getenv("PV_LIST")) do local b, a = l:match("(%S+) (%x+)"); a = tonumber(a, 16); want[a] = want[a] or {}; want[a][b == "-" and -1 or tonumber(b, 16)] = { 0, 0, 3 } end
local o = io.open("pv/" .. os.getenv("K_TAG") .. ".trc", "wb"); local L, H = 0x0c00, 0x5fff
local PC, A, B, X, Y, U, S, CC, DP = st["CURPC"], st["A"], st["B"], st["X"], st["Y"], st["U"], st["S"], st["CC"], st["DP"]
local function regs() return string.pack(">BBHHHHB", A.value, B.value, X.value, Y.value, U.value, S.value, CC.value) end
local pend = {}; local rets = {}
local function enter(a, e)
  if #pend >= 6 then for i = #pend, 1, -1 do local q = pend[i]; if fr > q.f + 2 then table.remove(pend, i); rets[q.r] = rets[q.r] - 1; if rets[q.r] == 0 then rets[q.r] = nil end end end end -- routines that never return
  e[1] = e[1] + 1; if e[2] >= N or #pend >= 6 then return end
  if e[1] > 2 and rnd(e[3]) ~= 1 then return end; e[2] = e[2] + 1; e[3] = math.floor(e[3] * 2.2)
  local s = S.value; local r = rw(s); pend[#pend + 1] = { a = a, b = bank, s = s, r = r, f = fr, regs = regs(), io = sp:read_range(0x10, 0x17, 8), m = sp:read_range(L, H, 8) }; rets[r] = (rets[r] or 0) + 1 end
local function leave(p)
  for i = #pend, 1, -1 do local q = pend[i]; if S.value > q.s + 2 or fr > q.f + 2 or (q.r == p and S.value == q.s + 2) then
    table.remove(pend, i); rets[q.r] = rets[q.r] - 1; if rets[q.r] == 0 then rets[q.r] = nil end
    if q.r == p and S.value == q.s + 2 then local n = sp:read_range(L, H, 8); local d = {}
      for k = 1, #n, 32 do local x, y = q.m:sub(k, k + 31), n:sub(k, k + 31); if x ~= y then for j = 1, 32 do if x:byte(j) ~= y:byte(j) then d[#d + 1] = string.pack(">HB", L + k + j - 2, y:byte(j)) end end end end
      o:write(string.pack(">BHBHI4", q.b, q.a, bank, #d, q.f), q.regs, regs(), q.io, q.m, table.concat(d)) end end end end
local function f(a, d) if a ~= PC.value then return end
  if rets[a] then leave(a) end
  local w = want[a]; if w and fr > 60 then local e = w[-1] or w[bank]; if e and (a < 0x8000 and w[bank] or a >= 0x8000 and w[-1]) then enter(a, e) end end end
taps[#taps + 1] = sp:install_read_tap(0x6000, 0xffff, "pv", f)
stop9 = emu.add_machine_stop_notifier(function() o:close() end)
