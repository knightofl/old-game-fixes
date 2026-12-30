-- Phase 7 probe (BOT_PROBE=this file, with bot.lua): steers towards behaviour that no earlier run reached. Writes <name>.rest
--   exec  addr count first_frame           instruction reached (summary at the end of each 1000 frames)
--   tr    type from to count first_frame   observed state change of an enemy
--   dmg   frame player_state A hp ...       $439F player_apply_damage call and the health after it
--   ev    free text traces around the interesting moments
-- REST_GOAL = crouch | stand | boss1 | hang | deflect
local goal = os.getenv("REST_GOAL")
local out = L.open(BOT_OUT_NAME .. ".rest")
local function put(...) out:write(string.format(...), "\n"); out:flush() end
local function prg(off, fn)
  emu.addMemoryCallback(fn, emu.callbackType.exec, off, off, emu.cpuType.pce, emu.memType.pcePrgRom)
end
local function main(a) return 0x2000 + a - 0x4000 end
local ex = {}
for _, a in ipairs({0x8792, 0x8CFC, 0xB2AA, 0x9C2A, 0x97F1, 0xABD2, 0xABF8, 0xAC31, 0xAC65, 0xAC86, 0xACDB, 0xAAE0,
                    0x5558, 0x557C, 0x55F3, 0x5546, 0x9082, 0x9091}) do
  prg(main(a), function() local e = ex[a]; if e then e[1] = e[1] + 1 else ex[a] = {1, L.frame}; put("first %04X frame %d", a, L.frame) end end)
end
local P, wait_hp
prg(main(0x439F), function()
  if not P then return end
  local s = emu.getState()
  wait_hp = {s["cpu.a"], L.r(0x2911 + P), L.r(0x27C9), L.r(0x27C8)}
end)
prg(main(0x43E5), function()          -- health has been written
  if wait_hp and wait_hp[1] & 0x40 == 0 then
    put("dmg frame %d player %02X A %02X hp %02X%02X -> %02X%02X", L.frame, wait_hp[2], wait_hp[1], wait_hp[3], wait_hp[4], L.r(0x27C9), L.r(0x27C8))
  end
  wait_hp = nil
end)

local WATCH = {[0xB1]=1, [0xB9]=1, [0xBD]=1, [0xBF]=1, [0x91]=1, [0x8F]=1, [0x9B]=1}
local tracing, boss_line, hang_age, injected
local tr, prev, shots = {}, {}, 0
local function X(i) return L.r16(0x2B87 + i, 0x2BC6 + i) // 16 end
local function nearest(p, types)
  local best, bd
  for i = 0, 62 do
    if types[L.r(0x2911 + i)] then
      local d = X(i) - X(p); if not best or math.abs(d) < math.abs(bd) then best, bd = i, d end
    end
  end
  return best, bd
end
local function toward(d) return d > 0 and "right" or "left" end
local function facing(p, d) return (L.r(0x2A8B + p) >= 0x80) == (d < 0) end
local GRUNT, ARMED = {[0xA0]=1}, {[0xB1]=1, [0xB9]=1, [0xBD]=1, [0xBF]=1}

function BOT_CHOOSE(p, dir)
  P = p; if not p then return nil end
  local st = L.r(0x2911 + p)
  if goal == "hang" then
    if st >= 0x3C and st <= 0x3E then return "down", 4 end
    return nil
  end
  if st >= 0x28 and st <= 0x2A then return (math.random(2) == 1 and "left" or "right"), 1 end
  if goal == "boss1" then
    if L.frame % 4 == 0 and tracing and L.frame < tracing then put("t %d player %02X/%02X x %d dir %02X boss %s", L.frame, st, L.r(0x27C6), X(p), L.r(0x2A8B + p), tostring(boss_line)) end
    local b, d = nearest(p, {[0x91]=1})
    if not b then return nil end
    local s, a = L.r(0x2D01 + b), math.abs(d)
    if s < 6 then                                       -- the clubman comes first; short actions only
      local c, e = nearest(p, {[0xB9]=1})
      if not c then return "", 1 end
      if math.abs(e) > 30 or not facing(p, e) then return toward(e), 5 end
      return "ii", 2
    end
    local go = facing(p, d) and a <= 34
    if s == 12 or s == 26 then if go then return "i", 2 end return toward(d), 5 end           -- standing kick at the bounce height
    if s == 17 or s == 18 then if a > 26 then return toward(d), 5 end return "", 1 end
    if s == 21 or s == 22 then if a > 24 then return toward(d), 5 end if not facing(p, d) then return toward(d), 3 end if st == 0x22 then return "down ii", 2 end return "down", 1 end
    if s == 19 or s == 15 or s == 16 then if a <= 44 and facing(p, d) then if st == 0x22 then return "down i", 2 end return "down", 1 end return toward(d), 5 end
    if s == 8 then return "", 1 end                    -- stand: a crouching player draws the low attack 9
    if s == 10 or s == 7 then                           -- stay outside the grab range (32 px)
      if a < 44 and X(p) > 1500 and X(p) < 1690 then return d > 0 and "left" or "right", 5 end
      return "", 1
    end
    if a > 60 then return toward(d), 5 end
    return "", 1
  end
  if goal == "deflect" then
    L.w(0x2757, 1)
    local b, d = nearest(p, {[0x8F]=1})
    if b and math.abs(d) < 60 then return (facing(p, d) and "ii" or toward(d) .. " ii"), 2 end
    local e, f = nearest(p, {[0xBD]=1})
    if e then return "", 1 end
    return nil
  end
  if goal == "perch" then                               -- jump attack at a stickman that is still on the ledge
    for i = 0, 62 do
      if L.r(0x2911 + i) == 0xBF and L.r(0x2D01 + i) <= 15 and L.r16(0x2C05 + i, 0x2C44 + i) > 0x0C00 then
        local d = X(i) - X(p); local a = math.abs(d)
        if a < 90 then
          if a > 30 then return "up " .. toward(d), 2 end
          return (st == 0x2D or st == 0x2E) and (math.random(2) == 1 and "ii" or "i") or "up", 2
        end
      end
    end
    return nil
  end
  if goal == "crouch2" then                            -- the gunman and the clubman, crouch first and punch then
    local e, d = nearest(p, {[0xB9]=1, [0xBD]=1})
    if e and math.abs(d) < 120 and L.r(0x2D01 + e) > 0 then
      if math.abs(d) > 28 or not facing(p, d) then return toward(d), 4 end
      if st == 0x22 then return "down ii", 2 end
      return "down", 1
    end
    return nil
  end
  local g, gd = nearest(p, GRUNT)
  local e, d = nearest(p, ARMED)
  if e and math.abs(d) < 110 and (not g or math.abs(gd) > 26 or math.abs(d) < 26) then
    local a = math.abs(d)
    if a > 26 then return toward(d), 2 end
    if not facing(p, d) then return toward(d), 2 end
    if goal == "stand" then return (math.random(3) == 1 and "up ii" or "ii"), 3 end
    return "down ii", 3
  end
  if g and math.abs(gd) < 34 then
    if not facing(p, gd) then return toward(gd), 2 end
    return "i", 3
  end
  return nil
end

emu.addEventCallback(function()
  for i = 0, 62 do
    local t = L.r(0x2911 + i)
    if WATCH[t] then
      local s = L.r(0x2D01 + i)
      if t == 0x91 then boss_line = s .. "@" .. X(i) .. " cnt " .. L.r(0x2CC2 + i); if s == 19 and not tracing then tracing = L.frame + 200 end end
      local q = prev[i]
      if q and q[1] == t and q[2] ~= s then
        local k = string.format("%02X %d %d", t, q[2], s)
        if tr[k] then tr[k][1] = tr[k][1] + 1 else
          tr[k] = {1, L.frame}
          put("tr %s frame %d player %02X/%02X hp4 %d boss %d", k, L.frame, P and L.r(0x2911 + P) or 0, L.r(0x27C6), L.r(0x2EF9 + i), L.r(0x27DC))
          if (t == 0x91 and (s == 17 or s == 21 or s == 22 or s == 26 or s == 18)) or (t == 0xB1 and s == 6) then L.shot(BOT_OUT_NAME .. "_" .. k:gsub(" ", "_") .. ".png") end
        end
      end
      prev[i] = {t, s}
    else prev[i] = nil end
  end
  if goal == "hang" and P then
    local st = L.r(0x2911 + P)
    if st >= 0x3C and st <= 0x3F and st ~= shots then shots = st; put("ev frame %d state %02X x %d hp %02X", L.frame, st, X(P), L.r(0x27C9)) end
  end
  if os.getenv("REST_INJECT") and P and L.r(0x2911 + P) == tonumber(os.getenv("REST_INJECT"), 16) and not injected then
    hang_age = (hang_age or 0) + 1
    if hang_age == 12 then injected = true; BOT_NOGOD = true; L.w(0x27D6, L.r(0x27D6) | 1); put("inject frame %d state %02X hp %02X: hit_events |= 1", L.frame, L.r(0x2911 + P), L.r(0x27C9)) end
  end
  if goal == "hang" and P and L.r(0x2911 + P) == 0x3E and L.frame % 400 == 0 then      -- who is near the hanging player?
    local t = {}
    for i = 0, 62 do
      local k = L.r(0x2911 + i)
      if k >= 0x80 then t[#t + 1] = string.format("%02X/%d@%d", k, L.r(0x2D01 + i), X(i) - X(P)) end
    end
    put("near %d db %02X da %02X: %s", L.frame, L.r(0x27DB), L.r(0x27DA), table.concat(t, " "))
  end
  if L.frame % 1000 == 0 then
    for a, e in pairs(ex) do put("exec %04X %d %d", a, e[1], e[2]) end
    for k, e in pairs(tr) do put("count %s %d", k, e[1]) end
  end
end, emu.eventType.endFrame)
