-- Phase 6 probe (BOT_PROBE=this file, with bot.lua). Writes <name>.box, unique lines plus a boss defeat trace:
--   box  kind bank ptr type state frame b0 b1 b2 b3     kind A = enemy attack ($E233), H = enemy hurt ($E3AE)
--   hit  kind type state frame ptr                      overlap found ($E481 hurt, $E31E attack)
--   score frame stage type state bcd ret                score_add_bcd ($6B98), ret = return address on the stack
--   bosshp / obj / ev                                   trace after the gauge reaches 0
-- PROBE_BOSSHP=n: once the gauge is full and the boss is $PROBE_AGE frames old, set $27DC=n (one time per stage).
local out = L.open(BOT_OUT_NAME .. ".box")
local seen = {}
local function put(s) out:write(s, "\n"); out:flush() end
local function once(s) if not seen[s] then seen[s] = true; put(s) end end
local function prg(off, fn)
  emu.addMemoryCallback(fn, emu.callbackType.exec, off, off, emu.cpuType.pce, emu.memType.pcePrgRom)
end
local function main(a) return 0x2000 + a - 0x4000 end
local curbox = {}
local function box(kind, zp)
  local s = emu.getState(); local x = s["cpu.x"]
  local p = L.r(0x2000 + zp) + 256 * L.r(0x2001 + zp)
  local bank = s["memoryManager.mpr[" .. (p >> 13) .. "]"] or -1
  local t, st, fr = L.r(0x2911 + x), L.r(0x2D01 + x), L.r(0x2CC2 + x) >> 4
  curbox[kind] = string.format("%02X %d %d %02X %04X", t, st, fr, bank, p)
  once(string.format("box %s %02X %04X %02X %d %d %d %d %d %d", kind, bank, p, t, st, fr,
    L.r(p), L.r(p + 1), L.r(p + 2), L.r(p + 3)))
end
prg(0x0233, function() box("A", 0x24) end)
prg(0x03AE, function() box("H", 0x26) end)
prg(0x031E, function() once("hit A " .. (curbox.A or "?")) end)
prg(0x0481, function() once("hit H " .. (curbox.H or "?") .. string.format(" flags %02X", L.r(0x27C6))) end)
prg(main(0x6B98), function()
  local s = emu.getState(); local x, sp = s["cpu.x"], s["cpu.sp"]
  local ret = L.r(0x2100 + ((sp + 1) & 0xFF)) + 256 * L.r(0x2100 + ((sp + 2) & 0xFF))
  put(string.format("score %d %d %02X %d %02X %04X total %02X%02X", L.frame, L.r(0x2753), L.r(0x2911 + x), L.r(0x2D01 + x),
    L.r(0x2023), ret, L.r(0x2781), L.r(0x2780)))
end)
-- loads that look like a missing '#': what do they read?   io site value
for _, q in ipairs({{0x93FD, 3}, {0xA85D, 3}, {0xA86B, 3}}) do
  prg(main(q[1] + q[2]), function() once(string.format("io %04X %02X", q[1], emu.getState()["cpu.a"])) end)
end
-- PROBE_WEAPON=1: keep the nunchaku.  PROBE_LOW=1: prefer crouching attacks
local weapon, low = os.getenv("PROBE_WEAPON"), os.getenv("PROBE_LOW")
local want, age = tonumber(os.getenv("PROBE_BOSSHP") or ""), tonumber(os.getenv("PROBE_AGE") or "600")
-- steer: walk to the boss and hit it; after the defeat walk to the exit
local dead_dir
function BOT_CHOOSE(P, dir)
  if not P then return nil end
  local x = L.r16(0x2B87 + P, 0x2BC6 + P) // 16
  for i = 0, 62 do
    local t = L.r(0x2911 + i)
    if t == 0x91 or t == 0x96 or t == 0x99 or t == 0x9B then
      if L.r(0x27DC) == 0 then break end
      local d = L.r16(0x2B87 + i, 0x2BC6 + i) // 16 - x
      local to = d > 0 and "right" or "left"
      if math.abs(d) > 46 then return to, math.random(4, 14) end
      if math.abs(d) < 14 and x < 1680 then return (d > 0 and "left" or "right"), 10 end
      if (L.r(0x2A8B + P) >= 0x80) ~= (d < 0) then return to, 2 end
      local r = math.random(10)
      if low then return (r <= 5 and "down i" or r <= 9 and "down ii" or "up " .. to), 3 end
      if t == 0x91 then return (r <= 5 and "i" or r <= 7 and "ii" or "up " .. to), 3 end   -- a crouching kick only trips this one
      if r <= 5 then return "down i", 3 elseif r <= 7 then return "down ii", 3 elseif r <= 9 then return "i", 3 end
      return "up " .. to, 3
    end
    if (t == 0x50 or t == 0x54 or t == 0x58 or t == 0x59 or t == 0x5C) and L.r(0x27DD) >= 0x80 then
      return (L.r16(0x2B87 + i, 0x2BC6 + i) // 16 > x) and "right" or "left", 8
    end
  end
end
local bossframes, done, dead, last, lastev = 0, {}, nil, {}, ""
local BOSS = { [0x91]=1, [0x96]=1, [0x99]=1, [0x9B]=1 }
emu.addEventCallback(function()
  local stage, hp = L.r(0x2753), L.r(0x27DC)
  if weapon then L.w(0x2757, 1) end
  local alive = false
  for i = 0, 62 do if BOSS[L.r(0x2911 + i)] then alive = true end end
  if alive and hp > 0 then bossframes = bossframes + 1 else if not dead then bossframes = 0 end end
  if want and alive and not done[stage] and bossframes > age then done[stage] = true; L.w(0x27DC, want); put("poke " .. L.frame .. " stage " .. stage) end
  if alive and hp == 0 and not dead then dead = L.frame; last = {}; put(string.format("dead %d stage %d", dead, stage)) end
  if dead then
    local d = L.frame - dead
    for i = 0, 62 do
      local t, st = L.r(0x2911 + i), L.r(0x2D01 + i)
      if t < 0x20 then st = 0 elseif t < 0x50 then st = 0 end
      local k = t * 256 + st
      if last[i] ~= k then
        if last[i] or (t ~= 0) then put(string.format("obj +%d slot %d %02X/%d", d, i, t, st)) end
        last[i] = k
      end
    end
    local ev = string.format("ev ca=%02X db=%02X dd=%02X stage=%d timer=%02X hp=%02X%02X", L.r(0x27CA), L.r(0x27DB), L.r(0x27DD), stage, L.r(0x270F), L.r(0x27C9), L.r(0x27C8))
    if ev ~= lastev and (d < 300 or d % 20 == 0) then put("+" .. d .. " " .. ev); lastev = ev end
    if d < 2400 and d % 30 == 0 then L.shot(string.format("%s_dead_s%d_%04d.png", BOT_OUT_NAME, stage, d)) end
    if d >= 3000 then dead = nil; bossframes = 0 end
  end
end, emu.eventType.endFrame)
