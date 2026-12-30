-- Combat probe (BOT_PROBE=this file, used with bot.lua). Writes <name>.enemy:
--   dmg  frame stage type state code hp_before      player_apply_damage
--   boss frame stage type state attack old new      boss_take_damage (attack 0 kick,1 punch,2 jump kick,3 weapon)
--   regen frame stage old new
--   hp   frame stage type state hp_before           a "dec obj_hp" site
--   new  frame stage slot type hp variant           a slot got a new type number
--   st   stage type from to                         first time this state change is seen
-- and a screenshot of each enemy type a while after it first appears.
local out = L.open(BOT_OUT_NAME .. ".enemy")
local function prg(off, fn)
  emu.addMemoryCallback(fn, emu.callbackType.exec, off, off, emu.cpuType.pce, emu.memType.pcePrgRom)
end
local function main(a) return 0x2000 + a - 0x4000 end
local function cur() local s = emu.getState(); return s["cpu.a"], s["cpu.x"], s["cpu.y"] end
local function info(x) return L.r(0x2911 + x), L.r(0x2D01 + x) end
local function put(...) out:write(table.concat({...}, " "), "\n"); out:flush() end

prg(main(0x439F), function()
  local a, x = cur(); local t, st = info(x)
  put("dmg", L.frame, L.r(0x2753), string.format("%02X %d %02X %04X", t, st, a, L.r16(0x27C8, 0x27C9)))
end)
prg(main(0x68F3), function()
  local a, x, y = cur(); local t, st = info(x)
  put("boss", L.frame, L.r(0x2753), string.format("%02X %d %d %d %d", t, st, y, L.r(0x27DC), a))
end)
prg(0x1A23, function()
  local a = cur(); put("regen", L.frame, L.r(0x2753), L.r(0x27DC), a)
end)
for _, pc in ipairs({0x86F4, 0x8C7E, 0x97DF, 0x9B95, 0xB253, 0xA2AE, 0xA376, 0xAA83, 0xAC55, 0xAD7F, 0xA8D0, 0xA936,
                     0xC890, 0xDBBB, 0xDC2E, 0xDC9C}) do
  prg(main(pc), function()
    local a, x = cur(); local t, st = info(x)
    put("hp", L.frame, L.r(0x2753), string.format("%02X %d %d", t, st, L.r(0x2EF9 + x)))
  end)
end

local last, lstate, seen, shots, pending = {}, {}, {}, {}, {}
emu.addEventCallback(function()
  local stage = L.r(0x2753)
  for i = 0, 62 do
    local t, st = info(i)
    if t ~= last[i] then
      if t >= 0x50 then
        put("new", L.frame, stage, i, string.format("%02X", t), L.r(0x2EF9 + i), L.r(0x2D7F + i))
        if not shots[t] then shots[t] = 0; pending[#pending + 1] = {t = t, i = i, at = L.frame + 40} end
      end
    elseif t >= 0x80 and st ~= lstate[i] then
      local k = string.format("%d %02X %d %d", stage, t, lstate[i], st)
      if not seen[k] then seen[k] = true; put("st", k) end
    end
    last[i], lstate[i] = t, st
  end
  for n = #pending, 1, -1 do
    local p = pending[n]
    if L.frame >= p.at then
      if L.r(0x2911 + p.i) == p.t then
        L.shot(string.format("%s_type%02X_s%d.png", BOT_OUT_NAME, p.t, stage))
      else shots[p.t] = nil end
      table.remove(pending, n)
    end
  end
end, emu.eventType.endFrame)
