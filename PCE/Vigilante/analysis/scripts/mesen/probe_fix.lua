-- Phase 8 probe (BOT_PROBE=this file, with bot.lua): measures the behaviour changed by the bug fixes, on the original and the fixed ROM.
-- Works on both because every instruction outside the fixes has the same address. Runs probe_box.lua too (<name>.box). Writes <name>.fix:
--   dwell type state next count min median max    frames an enemy spent in a state before it went to `next`
--   val   site value count                        values seen at a site
--   ev    text
-- FIX_KEY=left|right|up: press this key after 120 frames of hanging in the stage 5 gap. FIX_INJECT=hex state: one hit event there.
dofile(os.getenv("MESEN_SCRIPT_DIR") .. "/probe_box.lua")
local out = L.open(BOT_OUT_NAME .. ".fix")
local function put(...) out:write(string.format(...), "\n"); out:flush() end
local function prg(a, fn)
  local off = 0x2000 + a - 0x4000
  emu.addMemoryCallback(fn, emu.callbackType.exec, off, off, emu.cpuType.pce, emu.memType.pcePrgRom)
end
local vals = {}
local function val(site, v) local k = site .. " " .. v; vals[k] = (vals[k] or 0) + 1 end
local function X() return emu.getState()["cpu.x"] end
local function signed(v) return v >= 0x80 and v - 0x100 or v end
prg(0xA86E, function() val("boss1_recovery_counter", string.format("%02X", emu.getState()["cpu.a"])) end)
prg(0xA3A9, function() val("riser_fall_vel_y", signed(L.r(0x2B48 + X()))) end)
prg(0x9316, function() val("biker_brake_vel_y", signed(L.r(0x2B48 + X()))) end)
prg(0x9400, function() val("biker_score_index", string.format("%02X", emu.getState()["cpu.a"])) end)
prg(0x8E89, function() local x = X(); val("gunman_zone_left_own_x", L.r(0x2EF9 + x) == L.r(0x2B87 + x) and "yes" or "no") end)

local key, inject = os.getenv("FIX_KEY"), tonumber(os.getenv("FIX_INJECT") or "", 16)
local age, injected, prev_state, watch = 0, false, nil, 0
local steer, b3 = BOT_CHOOSE, os.getenv("FIX_B3")       -- still|follow: do not attack the stage 3 boss, stand still or stay close to it
function BOT_CHOOSE(p, dir)
  if b3 and p then
    for i = 0, 62 do
      if L.r(0x2911 + i) == 0x99 and L.r(0x2D7F + i) == 0 and L.r(0x27DC) > 0 then
        local d = (L.r16(0x2B87 + i, 0x2BC6 + i) - L.r16(0x2B87 + p, 0x2BC6 + p)) // 16
        local s = L.r(0x2D01 + i)
        local far = (b3 == "follow" or s == 28 or s == 0) and 45 or 1000
        if math.abs(d) > far then return d > 0 and "right" or "left", 5 end
        return "", 1
      end
    end
  end
  if (key or inject) and p then
    local st = L.r(0x2911 + p)
    if st >= 0x3C and st <= 0x3E then return (key and age > 120 and age < 180) and key or "down", 1 end
  end
  return steer(p, dir)
end
local track, dwell = {}, {}
emu.addEventCallback(function()
  local p
  for i = 0, 62 do
    local t, s = L.r(0x2911 + i), L.r(0x2D01 + i)
    if t >= 0x20 and t < 0x50 then p = i end
    local q = track[i]
    local enemy = t >= 0x80 and t < 0xD0 or t == 0x12
    if t == 0x12 then s = 0 end
    if q and (q[1] ~= t or q[2] ~= s) then
      local k = string.format("%02X %d %s", q[1], q[2], q[1] == t and tostring(s) or "end")
      dwell[k] = dwell[k] or {}; table.insert(dwell[k], L.frame - q[3]); q = nil
    end
    track[i] = enemy and (q or {t, s, L.frame}) or nil
  end
  if p then
    local st = L.r(0x2911 + p)
    age = st == 0x3E and age + 1 or 0
    if st ~= prev_state and ((st >= 0x3C and st <= 0x3F) or (prev_state and prev_state >= 0x3C and prev_state <= 0x3F)) then
      put("ev frame %d player %02X -> %02X dir %s hp %02X%02X hang %d", L.frame, prev_state or 0, st, L.r(0x2A8B + p) >= 0x80 and "left" or "right", L.r(0x27C9), L.r(0x27C8), age)
    end
    prev_state = st
    if inject and not injected and st == inject then
      watch = watch + 1
      if watch == 12 then injected = L.frame; BOT_NOGOD = true; L.w(0x27D6, L.r(0x27D6) | 1) end
    end
    if injected and L.frame - injected < 8 then put("ev inject +%d state %02X hp %02X%02X", L.frame - injected, st, L.r(0x27C9), L.r(0x27C8)) end
  end
  if L.frame % 6000 == 0 then put("ev frame %d paused %02X", L.frame, L.r(0x2707)) end
  if L.frame % 2000 == 0 then
    local f = L.open(BOT_OUT_NAME .. ".dwell")
    for k, t in pairs(dwell) do
      table.sort(t); f:write(string.format("dwell %s %d %d %d %d\n", k, #t, t[1], t[(#t + 1) // 2], t[#t]))
    end
    for k, n in pairs(vals) do f:write(string.format("val %s %d\n", k, n)) end
    f:close()
  end
end, emu.eventType.endFrame)
-- one line per state change of the stage 3 boss: distance to the player, x, wall flag
local b3prev
emu.addEventCallback(function()
  if not b3 then return end
  local p, b
  for i = 0, 62 do
    local t = L.r(0x2911 + i)
    if t >= 0x20 and t < 0x50 then p = i elseif t == 0x99 and L.r(0x2D7F + i) == 0 then b = i end
  end
  if p and b and L.r(0x2D01 + b) ~= b3prev then
    b3prev = L.r(0x2D01 + b)
    local x = L.r16(0x2B87 + b, 0x2BC6 + b) // 16
    put("b3 frame %d state %d x %d distance %d wall %d", L.frame, b3prev, x, math.abs(x - L.r16(0x2B87 + p, 0x2BC6 + p) // 16), L.r(0x2D40 + b) >> 3 & 1)
  end
end, emu.eventType.endFrame)
-- loading time: when the flow object (slot 0) changes its number
local flow
emu.addEventCallback(function()
  local t = L.r(0x2911)
  if t ~= flow then flow = t; put("flow %02X frame %d stage %d", t, L.frame, L.r(0x2753)) end
end, emu.eventType.endFrame)
