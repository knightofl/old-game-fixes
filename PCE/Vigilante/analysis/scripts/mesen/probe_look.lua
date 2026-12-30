-- BOT_PROBE: screenshot each (type, variant, stage) once it has been on screen for a while, and log damage
-- after subtraction. BOT_WEAPON=1 keeps the nunchaku in hand (to sample weapon damage on bosses).
local out = L.open(BOT_OUT_NAME .. ".look")
local function put(...) out:write(table.concat({...}, " "), "\n"); out:flush() end
local function prg(off, fn)
  emu.addMemoryCallback(fn, emu.callbackType.exec, off, off, emu.cpuType.pce, emu.memType.pcePrgRom)
end
local before
prg(0x239F, function() before = L.r16(0x27C8, 0x27C9) end)
prg(0x23E5, function()
  local s = emu.getState(); put("sub", s["cpu.x"], L.r(0x2911 + s["cpu.x"]), before or -1, L.r16(0x27C8, 0x27C9))
end)
prg(0x48F3, function()
  local s = emu.getState(); local x = s["cpu.x"]
  put("boss", L.r(0x2753), string.format("%02X %d %d %d", L.r(0x2911 + x), s["cpu.y"], L.r(0x27DC), s["cpu.a"]))
end)
local want = {[0xB1] = true, [0xB9] = true, [0xBD] = true, [0xBF] = true, [0xC7] = true,
  [0x8F] = true, [0x91] = true, [0x96] = true, [0x85] = true, [0x99] = true, [0x9B] = true, [0x87] = true,
  [0x83] = true, [0x9D] = true, [0x9F] = true, [0xC5] = true, [0xCF] = true, [0x8D] = true}
local weapon = os.getenv("BOT_WEAPON") == "1"
local age, done = {}, {}
emu.addEventCallback(function()
  if weapon then L.w(0x2757, 1) end
  if not weapon then                         -- remove the grabbing thugs so that the other enemies can be seen
    for i = 0, 62 do local t = L.r(0x2911 + i); if t >= 0xA0 and t <= 0xA3 then L.w(0x2911 + i, 0) end end
  end
  local stage = L.r(0x2753)
  local cam = L.r16(0x204D, 0x204E)    -- camera x, same unit as object x
  for i = 0, 62 do
    local t = L.r(0x2911 + i)
    if want[t] then
      age[i] = (age[i] or 0) + 1
      local v = L.r(0x2D7F + i)
      local k = string.format("%02X_v%d_s%d", t, (t == 0xA1) and 0 or v, stage)
      local sx = ((L.r16(0x2B87 + i, 0x2BC6 + i) - cam) & 0xFFFF) // 32   -- positions are 1/32 pixel
      local n = done[k] or 0
      if not weapon and n < 3 and age[i] % 45 == 30 and sx > 30 and sx < 226 and age[i] >= 60 then
        done[k] = n + 1
        L.shot(string.format("%s_%s_%d_x%d.png", BOT_OUT_NAME, k, n, sx))
      end
    else
      age[i] = 0
    end
  end
end, emu.eventType.endFrame)
