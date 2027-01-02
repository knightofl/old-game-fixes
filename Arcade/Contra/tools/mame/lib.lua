-- shared by the scripts of this directory (dofile). Machine access, bank tracking, automatic play. Environment:
-- K_SERVICE=1 service mode, start buttons pressed in turn; K_DSW="DSW2:18=08,.." DIP switches (port:mask=value)
-- K_PLAY=1 insert coins and play (random, mostly forward and firing); K_TWO=1 two players; K_SEED
-- K_STAGE=n start in stage n (0-7): written to $10C6 (and $1092) when the game loads the first stage; K_KEEP=1 lives stay at 9 (BCD); K_GOD=1 protected players ($+05 b7)
-- K_WEAPON=hex weapon number of +5 (low bits) given all the time; K_WEAK=1 enemies have 1 hit point; K_POKE="frame:ADDR=VAL,.." once, or "*:ADDR=VAL" every frame
E = function(n, d) return tonumber(os.getenv(n) or "") or d end
m = manager.machine; cpu = m.devices[":maincpu"]; sp = cpu.spaces["program"]; st = cpu.state; bank = 0; taps = {}
rd = function(a) return sp:read_u8(a) end; wr = function(a, v) sp:write_u8(a, v) end
rw = function(a) return rd(a) * 256 + rd(a + 1) end
taps[1] = sp:install_write_tap(0x7000, 0x7000, "bank", function(o, d) bank = d end)
pc = function() return st["CURPC"].value end
where = function(p) return (p >= 0x6000 and p < 0x8000) and string.format("b%X:%04X", bank, p) or string.format("%04X", p) end
parse = function(s) local b, a = s:match("^b(%x):(%x+)$"); if b then return tonumber(b, 16), tonumber(a, 16) end return nil, tonumber(s, 16) end
fr = 0
local rs = E("K_SEED", 1) * 7919 + 13; function rnd(k) rs = (rs * 1103515245 + 12345) % 2147483648; return (rs >> 12) % k + 1 end
local P = m.ioport.ports; local function set(port, bit, on) for _, f in pairs(P[port].fields) do if f.mask == bit then f:set_value(on and 1 or 0) end end end
local act = { { t = 0, d = 0 }, { t = 0, d = 0 } }
-- pad bits: 1 left 2 right 4 up 8 down 16 button 1 (fire) 32 button 2 (jump)
local function think(i)
  local a, s, ty = act[i], rd(0x10c6), rd(0x10d4)
  if a.t <= 0 then a.t = rnd(40) + 8; local r = rnd(100); local fwd = (ty == 3) and 2 or 4; a.d = 0
    if ty == 5 then if r < 45 then a.d = 4 elseif r < 65 then a.d = 1 elseif r < 85 then a.d = 2 elseif r < 90 then a.d = 8 end
    elseif ty == 3 then if r < 70 then a.d = 2 elseif r < 80 then a.d = 1 end; r = rnd(100); if r < 15 then a.d = a.d | 4 elseif r < 25 then a.d = a.d | 8 end
    else if r < 30 then a.d = 2 elseif r < 60 then a.d = 1 end; r = rnd(100); if r < 45 then a.d = a.d | 4 elseif r < 52 then a.d = a.d | 8 end end
    a.j = rnd(100) < 45 end
  a.t = a.t - 1
  if ty == 5 and fr % 600 < 480 then -- corridor: line up with a target and fire, else walk forward
    local r = i == 1 and 0x1200 or 0x12c0; local h, best = rd(r + 4)
    for x = 0x19c0, 0x1d3f, 0x18 do if rd(x - 0x10) & 0xc0 == 0xc0 and rd(x + 4) < 8 then local d = rd(x - 0xc) - h; if not best or math.abs(d) < math.abs(best) then best = d end end end
    for x = 0x1660, 0x18ff, 0x48 do if rd(x - 0x10) & 0x40 ~= 0 and not best then best = rd(x - 0xc) - h end end
    if not best and fr % 1500 < 900 then best = 0x78 - h end -- the wall target is in the middle in most rooms
    a.d = 4; if best then a.d = best > 3 and 1 or best < -3 and 2 or 0 end; a.j = fr % 240 > 200 end
  local b = a.d; if fr % 6 < 3 then b = b | 16 end; if a.j and fr % 30 < 4 then b = b | 32 end
  return b end
local pokes, every = {}, {}
for f, a, v in (os.getenv("K_POKE") or ""):gmatch("([%d%*]+):(%x+)=(%x+)") do local t = f == "*" and every or pokes; t[#t + 1] = { tonumber(f), tonumber(a, 16), tonumber(v, 16) } end
local two, stage, started = E("K_TWO", 0) == 1, E("K_STAGE", -1), false
hooks = {}
for port, mask, val in (os.getenv("K_DSW") or ""):gmatch("(%w+):(%x+)=(%x+)") do for _, f in pairs(P[":" .. port].fields) do if f.mask == tonumber(mask, 16) then f.user_value = tonumber(val, 16) end end end
if E("K_SERVICE", 0) == 1 then for _, f in pairs(P[":DSW3"].fields) do if f.mask == 4 then f.user_value = 0 end end end
notifier = emu.add_machine_frame_notifier(function() fr = fr + 1
  for _, p in ipairs(pokes) do if p[1] == fr then wr(p[2], p[3]) end end
  for _, p in ipairs(every) do wr(p[2], p[3]) end
  if E("K_SERVICE", 0) == 1 and fr > 420 then local q = fr % 240; set(":SYSTEM", 8, q < 6); set(":SYSTEM", 16, q > 100 and q < 106 and fr % 960 < 240); set(":SYSTEM", 1, q > 60 and q < 66); set(":P1", 1 << (fr // 30 % 6), q % 30 < 15) end
  if E("K_PLAY", 0) == 1 then
    local mode, step = rd(0x1001), rd(0x1005)
    if mode == 1 then set(":SYSTEM", 1, fr % 40 < 6); set(":SYSTEM", two and 16 or 8, fr % 40 > 25 and fr % 40 < 32 and rd(0x101a) > 1)
    else set(":SYSTEM", 1, step == 6 and fr % 40 < 6); local join = two and step <= 4 and rd(0x1015) & 1 == 0 -- the start button of player 2 starts a game for player 2 only: player 1 joins
      if E("K_ONLY2", 0) == 1 then join = false end; if join then set(":SYSTEM", 1, fr % 40 < 6 and rd(0x101a) < 3) end
      set(":SYSTEM", 8, (step == 6 or join) and fr % 40 > 25 and fr % 40 < 32); set(":SYSTEM", 16, step == 6 and two and fr % 40 > 25 and fr % 40 < 32) end
    if mode == 2 then
      if fr > 395 and stage >= 0 and not started and step == 0 then started = "wait" end
      if started == "wait" and step == 1 then wr(0x10c6, stage); wr(0x1092, stage); started = true end
      if step == 4 then
        for i = 1, two and 2 or 1 do local b = think(i); for k = 0, 5 do set(":P" .. i, 1 << k, b & (1 << k) ~= 0) end
          local r = i == 1 and 0x1210 or 0x12d0
          if E("K_KEEP", 0) == 1 then wr(i == 1 and 0x1081 or 0x108d, 9) end
          if E("K_GOD", 0) == 1 then if rd(r + 5) & 0x80 == 0 then wr(r + 0x22, 0) end; wr(r + 5, rd(r + 5) | 0x80); wr(r + 0xa, 2) end
          if os.getenv("K_WEAPON") then wr(r + 5, rd(r + 5) & 0xe0 | tonumber(os.getenv("K_WEAPON"), 16)) end end
        if E("K_WEAK", 0) == 1 then for x = 0x19c0, 0x1d3f, 0x18 do if rd(x - 0x10) >= 0x40 and rd(x + 0x1a) > 1 and rd(x + 4) > 0 and rd(x + 4) < 8 then wr(x + 0x1a, 1) end end
          for x = 0x1660, 0x1900, 0x48 do if rd(x + 0x2e) > 1 then wr(x + 0x2e, 1) end end; if rd(0x1d7f) > 1 then wr(0x1d7f, 1) end end
      else for i = 1, 2 do for k = 0, 5 do set(":P" .. i, 1 << k, step == 7 and k == 4 and fr % 20 < 5) end end end end end
  for _, h in ipairs(hooks) do h() end end)
