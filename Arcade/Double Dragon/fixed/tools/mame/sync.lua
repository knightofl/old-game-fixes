-- Arcade and PC Engine port: one record of $0000-$1FFF per pass of the main loops (write of frame_count) -> runtime/sync_<K_TAG>.bin
-- K_MODE=demo: the first attract demo; play: random fights with the same inputs per pass on both machines. K_MAX passes, K_SEED, K_TWO=1,
-- K_KEEPTO=pass: K_KEEP ends there
-- K_JOY="300-500/16:20" both players press these bits half of every 16 passes
-- K_POKEAT="500:3EB=98,.." (pass:address=value) forces a situation on both machines
-- K_MISSION=1..3, K_KEEP=1 full energy, K_POKE="36=02,37=00" values written at the first pass of a game, K_SHOTS="100,200" snapshots at these passes, K_DUMP="label:bytes,.." memory of the port at them
local m = manager.machine; local cpu = m.devices[":maincpu"]; local mem = cpu.spaces["program"]
local E = function(n, d) return tonumber(os.getenv(n) or "") or d end
local pce = m.system.name == "pce"; local off = pce and 0x1F0000 or 0
local tag = os.getenv("K_TAG") or (pce and "pce" or "arc"); local out = io.open("sync_" .. tag .. ".bin", "wb")
local play = os.getenv("K_MODE") ~= "demo"; local two = E("K_TWO", 0) == 1; local max = E("K_MAX", 1000); local seed = E("K_SEED", 1); local bias = E("K_BIAS", 55)
local shots = {}; for n in (os.getenv("K_SHOTS") or ""):gmatch("%d+") do shots[tonumber(n)] = true end
local n, on, fr = 0, false, 0
local rd = function(a) return mem:read_u8(a + off) end; local wr = function(a, v) mem:write_u8(a + off, v) end

-- inputs: game format b0 down.. see joy: bit values R=8 L=4 U=2 D=1, buttons $10 $20 $40
local rs = seed * 7919 + 13; local function rnd(k) rs = (rs * 1103515245 + 12345) % 2147483648; return (rs >> 12) % k + 1 end
local st = { { t = 0 }, { t = 0 } }; local joy = { 0, 0 }
local function think()
  for i = 1, two and 2 or 1 do local s = st[i]
    if s.t <= 0 then s.t = rnd(35) + 5; local d = 0; local r = rnd(100)
      if r <= bias then d = 8 elseif r <= bias + 15 then d = 4 end
      r = rnd(100); if r <= 20 then d = d | 2 elseif r <= 40 then d = d | 1 end
      s.d = d; s.a = rnd(6) end
    s.t = s.t - 1; local b = s.d; local o = n % 10 < 4
    if o then if s.a == 1 or s.a == 2 or s.a == 5 then b = b | 0x10 end
      if s.a == 3 or s.a == 5 and n % 40 < 10 then b = b | 0x20 end
      if s.a == 4 or s.a == 2 or s.a == 3 then b = b | 0x40 end end
    joy[i] = b end
end
KEEP = E("K_KEEP", 0) == 1
-- K_AI=1: hunts the nearest enemy, otherwise walks right; random phases get it over obstacles. K_WEAK=1: one hit kills an enemy
local AI, WEAK = E("K_AI", 0) == 1, E("K_WEAK", 0) == 1; local w16 = function(a) return rd(a) * 256 + rd(a + 1) end
local best, since, wild = 0, 0, 0
local function hunt()
  think()
  if WEAK then for e = 0, 8 do local a = 0x45e + 0x55 * e; if rd(a) >= 0xc0 and rd(a + 0x1f) > 1 and rd(a + 0x1f) < 0x80 then wr(a + 0x1f, 1) end end end
  local place = rd(0x36) * 16777216 + rd(0x37) * 65536 + w16(0xa5f) + w16(0xa62); if math.abs(place - best) > 24 then best = place; since = 0 end; since = since + 1
  if since > 400 and wild <= 0 then wild = 100 + rnd(250); since = 200 end
  if wild > 0 then wild = wild - 1; return end
  for i = 1, two and 2 or 1 do local p = i == 1 and 0x3a2 or 0x400
    local px, py, near, bd = w16(p + 4), w16(p + 6), nil, 1e9
    for e = 0, 8 do local a = 0x45e + 0x55 * e
      if rd(a) >= 0xc0 then local d = math.abs(w16(a + 4) - px) + 2 * math.abs(w16(a + 6) - py); if d < bd and d < 400 then bd = d; near = a end end end
    local b = 0
    if near then local dx, dy = w16(near + 4) - px, w16(near + 6) - py
      if dy > 5 then b = b | 2 elseif dy < -5 then b = b | 1 end
      if dx > 26 then b = b | 8 elseif dx < -26 then b = b | 4
      elseif math.abs(dy) < 12 then if n % 24 < 3 then b = b | (dx > 0 and 8 or 4) end
        if n % 8 < 4 then b = b | ((n // 64) % 3 == 0 and 0x10 or (n // 64) % 3 == 1 and 0x20 or 0x30) end end
    else b = 8; local q = n // 50 % 4; if q == 1 then b = b | 2 elseif q == 3 then b = b | 1 end end
    joy[i] = b end
end
local lab = {}
if pce then for l in io.lines(os.getenv("K_LBL") or "../pce/build/ddragon.lbl") do local a, k = l:match("^al (%x+) %.(%S+)$"); if a then lab[k] = tonumber(a, 16) end end end
local P = m.ioport.ports; local function set(p, f, v) for k, x in pairs(P[p].fields) do if k == f then x:set_value(v) end end end
function sync_on() return on or not play and rd(0x26) == 0 end
local function pass(v)
  local ing = rd(0x26)
  if play and ing == 0 then return end
  if not play and ing ~= 0 then return end
  if not on then on = true
    if play then for i = 0, 3 do wr(0x43 + i, (seed * 37 + i * 91) & 255) end; wr(0x3ea, 0x99); if two then wr(0x448, 0x99) end
      for a, x in (os.getenv("K_POKE") or ""):gmatch("(%x+)=(%x+)") do wr(tonumber(a, 16), tonumber(x, 16)) end end end
  n = n + 1; _G.sync_n = n; for at, x, v in (os.getenv("K_POKEAT") or ""):gmatch("(%d+):(%x+)=(%x+)") do if tonumber(at) == n then wr(tonumber(x, 16), tonumber(v, 16)) end end if play then if AI then hunt() else think() end; if KEEP and n < E("K_KEEPTO", 1e9) then wr(0x3ea, 0x99); if two then wr(0x448, 0x99) end; if rd(0x3c1) > 0 then wr(0x3c1, 0x35) end; if rd(0x41f) > 0 and two then wr(0x41f, 0x35) end end end
  for a, b, w, v in (os.getenv("K_JOY") or ""):gmatch("(%d+)%-(%d+)/(%d+):(%x+)") do if n >= tonumber(a) and n <= tonumber(b) then local on2 = n % tonumber(w) < tonumber(w) // 2; joy[1] = on2 and tonumber(v, 16) or 0; joy[2] = joy[1] end end
  out:write(mem:read_range(off, off + 0x1fff, 8)); if shots[n] then m.video:snapshot(); print("shot", n, "frame", fr)
    for k, l in (os.getenv("K_DUMP") or ""):gmatch("([%w_]+):(%d+)") do local t = {}; local b = lab[k]; for q = 0, l - 1 do t[#t + 1] = string.format("%02X", rd(b - 0x2000 + q)) end; print(k, table.concat(t, " ")) end end
  if n >= max then out:close(); print("passes", n, "frames", fr); on = false; max = 1e9; m:exit() end
end
if out then sy = mem:install_write_tap(off + 0x51, off + 0x51, "s", function(o, d) if max < 1e9 and d ~= 0 or on and max < 1e9 then
  local pc = cpu.state["PC"].value; if pce or pc >= 0x8300 and pc < 0x8700 then pass(d) end end end) end
-- the port uses an empty item list where the arcade has none for mission 3 (wild pointer): the same here
if not pce then it = mem:install_read_tap(0x7981, 0x7982, "it", function(o, d, mask) local pc = cpu.state["PC"].value
  if rd(0xb04) == 3 and pc >= 0x78b3 and pc <= 0x78b7 then return o == 0x7981 and 0x79 or 0x81 end end) end
local mis = E("K_MISSION", 0)
if mis > 0 then mt = mem:install_write_tap(off + 0x36, off + 0x36, "m", function(o, d) if not on and max < 1e9 and n == 0 and d == 0 and rd(0x26) ~= 0 then return mis end end) end
if play then
  if pce then local j = lab.joy - 0x2000 + off
    j1 = mem:install_read_tap(j, j + 1, "j", function(o, d) if on then return joy[o - j + 1] end end)
  else
    j1 = mem:install_read_tap(0x3800, 0x3801, "j", function(o, d) if on then local b = joy[o - 0x3800 + 1]
      local r = (b >> 3 & 1) | (b >> 1 & 2) | (b << 1 & 4) | (b << 3 & 8) | (b & 0x30); return 0xff ~ r end end)
    j2 = mem:install_read_tap(0x3802, 0x3802, "k", function(o, d) if on then return (d | 6) ~ (((joy[1] >> 6 & 1) << 1) | ((joy[2] >> 6 & 1) << 2)) end end)
  end
end
f = emu.add_machine_frame_notifier(function() fr = fr + 1
  if not play or on then return end
  if pce then
    for k, x in pairs(P[":ctrl:joypad2:BUTTONS"].fields) do
      if k == "P1 Run" then x:set_value((fr > 200 and fr % 100 < 6 and (rd(0x26) == 0 or not two)) and 1 or 0) end
      if k == "P1 Select" then x:set_value((two and rd(0x26) ~= 0 and fr % 100 < 6) and 1 or 0) end end
  else local t = fr % 200
    set(":P2", "Coin 1", (fr > 400 and (t < 20 or t >= 60 and t < 80)) and 1 or 0)
    set(":P1", two and "2 Players Start" or "1 Player Start", (fr > 400 and t >= 150 and t < 160) and 1 or 0) end
end)

-- K_FORCE="B4A=03/401-404,.." every write to this address stores the value during these passes, on both machines
forced = {}
for a, v, x, y in (os.getenv("K_FORCE") or ""):gmatch("(%x+)=(%x+)/(%d+)%-(%d+)") do a, v, x, y = tonumber(a, 16) + off, tonumber(v, 16), tonumber(x), tonumber(y)
  forced[#forced + 1] = mem:install_write_tap(a, a, "f" .. a, function(o, d) if on and n >= x and n <= y then return v end end) end
