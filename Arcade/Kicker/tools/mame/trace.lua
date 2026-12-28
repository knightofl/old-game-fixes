-- Runtime probe: a random-input player, watchpoints on unresolved variables, code coverage.
-- Environment: K_STAGE (0-4), K_LOOP, K_CHEAT=1 (no damage; enemy count cut down), K_SEED, K_TAG,
--              K_TWO=1 (two player start), K_SNAP=frames between snapshots
-- Forced values: only the ones listed above; they are applied by poking RAM and logged as FORCED.
local E = function(n, d) return tonumber(os.getenv(n) or "") or d end
local m = manager.machine
local cpu = m.devices[":maincpu"]
local mem = cpu.spaces["program"]
local stage, loop, cheat, two = E("K_STAGE", 0), E("K_LOOP", 0), E("K_CHEAT", 1), E("K_TWO", 0)
local snap = E("K_SNAP", 0)
math.randomseed(E("K_SEED", 1))
local out = io.open("log/" .. (os.getenv("K_TAG") or "run") .. ".log", "w")
local function pc() return cpu.state["CURPC"].value end
local seen, order, fr = {}, {}, 0
local function hit(kind, addr, val)
  local p = pc()
  if fr < 700 or p == 0x68EF or (p >= 0x6E49 and p < 0x6E7B and not kind:find("score")) then return end  -- boot, scrolling, player swap
  local k = string.format("%s addr=%04X val=%s pc=%04X", kind, addr, val, pc())
  if not seen[k] then
    seen[k] = { n = 0, first = fr, st = mem:read_u8(0x2a79), lp = mem:read_u8(0x2a7a),
                boss = mem:read_u8(0x2a98), bs = mem:read_u8(0x32a1) }
    order[#order + 1] = k
  end
  seen[k].n = seen[k].n + 1
end
taps = {}
local function rd(a, b, name)
  taps[#taps + 1] = mem:install_read_tap(a, b, name, function(o, d, mask) hit("R " .. name, o, "-") end)
end
local function wr(a, b, name, filter)
  taps[#taps + 1] = mem:install_write_tap(a, b, name, function(o, d, mask)
    if not filter or filter(d) then hit("W " .. name, o, string.format("%02X", d)) end end)
end
local function odd_state(d) return d == 6 or d >= 0x10 end
for i = 0, 4 do
  local s = 0x31a0 + 0x40 * i
  wr(s + 1, s + 1, "slot_state" .. i, odd_state)
  rd(s + 0x13, s + 0x13, "slot_13_" .. i)
end
rd(0x2a64, 0x2a64, "pending_ptr"); rd(0x2a66, 0x2a66, "pending_vram"); rd(0x2a69, 0x2a69, "pending_flag")
for _, a in ipairs { 0x3048, 0x304b, 0x304e } do rd(a, a, "layout_pair"); rd(a + 1, a + 1, "layout_pair") end
wr(0x315d, 0x315d, "hit_by_shot", function(d) return d ~= 0 end)
rd(0x000f, 0x000f, "io_000F")
wr(0x3334, 0x3334, "hazard_type"); wr(0x3354, 0x3354, "hazard2_type")
wr(0x32a1, 0x32a1, "boss_state")
wr(0x2bc9, 0x2bcf, "saved_score")
rd(0x2bc9, 0x2bcf, "saved_score")
local cov = {}
taps[#taps + 1] = mem:install_read_tap(0x6000, 0xba3a, "cov", function(o, d, mask)
  if cov[o] then return end
  local p = pc()   -- the self-test reads the whole ROM as data: ignore those reads
  if (p < 0xba01 or p > 0xba0e) or (o >= 0xba01 and o <= 0xba0e) then cov[o] = true end end)

local bad = os.getenv("K_BAD")                    -- "rom" or "ram": corrupt the values the self-test reads
if bad == "rom" then taps[#taps + 1] = mem:install_read_tap(0x6100, 0x6100, "b1", function(o, d) if pc() == 0xba06 then return d ~ 1 end end)
  taps[#taps + 1] = mem:install_read_tap(0x8100, 0x8100, "b2", function(o, d) if pc() == 0xba06 then return d ~ 1 end end)
  taps[#taps + 1] = mem:install_read_tap(0xc100, 0xc100, "b3", function(o, d) if pc() == 0xba06 then return d ~ 1 end end)
elseif bad then local a = tonumber(bad); taps[#taps + 1] = mem:install_read_tap(a, a, "b1", function(o, d) if pc() >= 0xb7d0 and pc() < 0xb910 then return d ~ 1 end end) end
for name, port in pairs { K_DSW1 = ":DSW1", K_DSW2 = ":DSW2", K_DSW3 = ":DSW3" } do   -- raw port values
  local v = tonumber(os.getenv(name) or "")
  if v then for _, f in pairs(m.ioport.ports[port].fields) do f.user_value = v & f.mask end end
end
local function press(tag, name, v)
  if tag == ":P1" then m.ioport.ports[":P2"].fields[name:gsub("P1", "P2")]:set_value(v) end
  return m.ioport.ports[tag].fields[name]:set_value(v)
end
local function press_old(tag, name, v) m.ioport.ports[tag].fields[name]:set_value(v) end
local dirs = { "P1 Left", "P1 Right", "P1 Up", "P1 Down" }
local base, dir, last = 720, 1, ""
notifier = emu.add_machine_frame_notifier(function()
  fr = fr + 1
  if E("K_SERVICE", 0) == 1 then
    m.ioport.ports[":SYSTEM"].fields["1 Player Start"]:set_value((fr > 800 and fr % 400 < 8) and 1 or 0); return end
  if E("K_SECRET", 0) == 1 then                  -- title screen: P1 up + P2 down held, start 1 pressed twice
    m.ioport.ports[":P1"].fields["P1 Up"]:set_value(1); m.ioport.ports[":P2"].fields["P2 Down"]:set_value(1)
    m.ioport.ports[":SYSTEM"].fields["1 Player Start"]:set_value(fr % 20 < 10 and 1 or 0); 
    if mem:read_u8(0x3033) == 2 then hid = (hid or 0) + 1; if hid == 20 then m.video:snapshot() end end; return end
  if E("K_HIDDEN", 0) == 1 and mem:read_u8(0x3033) == 2 then hid = (hid or 0) + 1; if hid == 20 then m.video:snapshot() end end
  if fr < base or E("K_IDLE", 0) == 1 then return end
  local t = (fr - base) % 1500
  if mem:read_u8(0x2a1e) == 0 then               -- no credited game: insert coins and start
    for i = 0, 1 do
      press(":SYSTEM", "Coin 1", (t >= 20 + i * 90 and t < 30 + i * 90) and 1 or 0)
    end
    press(":SYSTEM", two == 1 and "2 Players Start" or "1 Player Start", (t >= 260 and t < 270) and 1 or 0)
    return
  end
  press(":SYSTEM", "Coin 1", 0)
  local sub = mem:read_u8(0x2a08)
  if fr % 8 == 0 then                             -- chase the nearest enemy, with some noise
    for _, d in ipairs(dirs) do press(":P1", d, 0) end
    local px, py, best, bx, by = mem:read_u8(0x3104), mem:read_u8(0x3106), 999, px, py
    for i = 0, 4 do
      local e = 0x31a0 + 0x40 * i
      if mem:read_u8(e) ~= 0 and not (i == 4 and mem:read_u8(0x2a98) == 1) then
        local x, y = mem:read_u8(e + 4), mem:read_u8(e + 6)
        local d = math.abs(x - px) + 2 * math.abs(y - py)
        if d < best then best, bx, by = d, x, y end
      end
    end
    local r = math.random(10)
    if best == 999 or r == 1 then press(":P1", dirs[math.random(4)], 1)
    elseif math.abs(by - py) > 28 and r <= 6 then press(":P1", by > py and "P1 Up" or "P1 Down", 1)
    else press(":P1", bx > px and "P1 Right" or "P1 Left", 1) end
  end
  if E("K_TIMEUP", 0) == 1 and sub == 7 then      -- leave the initials screen alone
    for _, d in ipairs(dirs) do press(":P1", d, 0) end; press(":P1", "P1 Button 1", 0); press(":P1", "P1 Button 2", 0); return end
  if fr % 600 == 0 then out:write(string.format("f%d start_lives=%02X lives=%02X\n", fr, mem:read_u8(0x2a40), mem:read_u8(0x2a80))) end
  if E("K_PASSIVE", 0) == 1 and mem:read_u8(0x2a98) == 1 then   -- boss round: only walk to and fro
    for _, d in ipairs(dirs) do press(":P1", d, 0) end
    press(":P1", (fr // 90) % 2 == 0 and "P1 Left" or "P1 Right", 1); press(":P1", "P1 Button 1", 0); press(":P1", "P1 Button 2", 0)
  else press(":P1", "P1 Button 1", (fr % 14 < 4) and 1 or 0)
  press(":P1", "P1 Button 2", (fr % 90 < 4) and 1 or 0) end
  if cheat == 1 and sub == 4 and mem:read_u8(0x2ac8) == 0 then                 -- no damage, no time over, short first wave
    if mem:read_u8(0x3101) > ({ [0] = 0, 1, 9 })[E("K_ITEM", 0)] then mem:write_u8(0x3101, 0) end
    if E("K_TIMEUP", 0) == 1 then if mem:read_u8(0x2a85) > 2 then mem:write_u8(0x2a85, 2) end
    elseif mem:read_u8(0x2a85) < 6 then mem:write_u8(0x2a85, 0x10) end
    if mem:read_u8(0x2a9a) == 0 and mem:read_u8(0x2a87) > 6 then mem:write_u8(0x2a87, 6) end
  end
  if E("K_SHOT", 0) == 1 and sub == 4 then        -- treat every hit on a held item as a flame hit
    if mem:read_u8(0x3102) > 0 then mem:write_u8(0x315d, 1) end end
  if E("K_ITEM", 0) >= 1 and sub == 4 and mem:read_u8(0x3102) > 0 and mem:read_u8(0x3102) < 0x40 then
    mem:write_u8(0x3102, 0xc0)                    -- held item does not run out
    if not itemlog then itemlog = true; out:write("FORCED held item timer at frame " .. fr .. "\n") end
  end
  if not forced and sub == 1 and mem:read_u8(0x2a02) == 2 and (stage > 0 or loop > 0) then
    mem:write_u8(0x2a79, stage); mem:write_u8(0x2a7a, loop)
    mem:write_u8(0x2a7b, math.min(0x1f, loop * 5 + stage + 2))
    out:write(string.format("FORCED stage=%d loop=%d at frame %d\n", stage, loop, fr)); forced = true
  end
  local s = string.format("sub=%d phase=%d stage=%d loop=%d left=%d boss=%d mid=%d step=%d", sub, mem:read_u8(0x2a9a),
    mem:read_u8(0x2a79), mem:read_u8(0x2a7a), mem:read_u8(0x2a87), mem:read_u8(0x2a98), mem:read_u8(0x2ac8) > 0 and 1 or 0, mem:read_u8(0x2ac9))
  if s ~= last then out:write(string.format("f%d %s\n", fr, s)); last = s end
  -- event snapshots (K_EVT=1): hazard types 8/9, boss state 9 / 11 on any stage
  if E("K_EVT", 0) >= 1 then
    shots = shots or {}
    local function shot(name, cond, gap)
      local c = shots[name] or { n = 0, t = 0 }; shots[name] = c
      if cond and c.n < 4 and fr - c.t > (gap or 25) then
        c.n, c.t = c.n + 1, fr; m.video:snapshot()
        out:write(string.format("SNAP %s f%d stage=%d loop=%d objs:", name, fr, mem:read_u8(0x2a79), mem:read_u8(0x2a7a)))
        for a = 0x3260, 0x3380, 0x20 do if mem:read_u8(a) ~= 0 then out:write(string.format(" %04X(x%02X y%02X c%02X a%02X)", a,
          mem:read_u8(a + 4), mem:read_u8(a + 6), mem:read_u8(a + 8), mem:read_u8(a + 9))) end end
        out:write("\n")
      end
    end
    local bs, b = mem:read_u8(0x32a1), mem:read_u8(0x2a98) == 1
    shot("type8", E("K_EVT", 0) == 1 and mem:read_u8(0x3320) ~= 0 and mem:read_u8(0x3334) == 8 and mem:read_u8(0x3340) == 0)
    shot("type9", E("K_EVT", 0) == 1 and mem:read_u8(0x3340) ~= 0 and mem:read_u8(0x3354) == 9)
    shot("boss9", b and bs == 9 and (E("K_STEP", 2) == 1 and mem:read_u8(0x32a3) == 1 and mem:read_u8(0x32aa) <= 2 or E("K_STEP", 2) ~= 1 and mem:read_u8(0x32a3) >= 2), 8)
    shot("boss11", b and bs == 11 and mem:read_u8(0x32a3) >= 1, 5)
  end
  if snap > 0 and fr % snap == 0 then m.video:snapshot() end
end)
stopper = emu.add_machine_stop_notifier(function()
  out:write("---- events\n")
  for _, k in ipairs(order) do local v = seen[k]
    out:write(string.format("%s n=%d first=f%d stage=%d loop=%d boss=%d bstate=%d\n", k, v.n, v.first, v.st, v.lp, v.boss, v.bs)) end
  out:write("---- coverage\n")
  local a = 0x6000
  while a <= 0xba3a do
    if cov[a] then local b = a; while cov[b + 1] do b = b + 1 end
      out:write(string.format("%04X-%04X\n", a, b)); a = b + 1 else a = a + 1 end
  end
  out:close()
end)
