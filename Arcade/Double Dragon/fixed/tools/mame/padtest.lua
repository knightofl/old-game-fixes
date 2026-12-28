-- Port: starts a game, then presses the buttons of K_KEYS="frame:length:Name+Name,.." (frames after the game has started) through the real controller port and
-- prints joy, attack state and pose whenever they change. K_CTRL = MAME slot ("joypad2", "avenue_pad_6"), K_SHOTS="f,f" pictures
local m = manager.machine; local mem = m.devices[":maincpu"].spaces["program"]; local lab = {}
for l in io.lines(os.getenv("K_LBL") or "../pce/build/ddragon.lbl") do local a, k = l:match("^al (%x+) %.(%S+)$"); if a then lab[k] = tonumber(a, 16) end end
local pads = {}; for t, p in pairs(m.ioport.ports) do for k, x in pairs(p.fields) do if t:find("ctrl") and not k:find("%%p") then pads[t .. "|" .. k] = x; if os.getenv("K_LIST") then print(t, k) end end end end
if os.getenv("K_LIST") then m:exit() end
if os.getenv("K_SIX") then for k, x in pairs(pads) do if k:find("Joypad Mode") then x.user_value = 1 end end end
local ev = {}; for a, l, k in (os.getenv("K_KEYS") or ""):gmatch("(%d+):(%d+):([%w+ ]+)") do ev[#ev + 1] = { tonumber(a), tonumber(l), "+" .. k .. "+" } end
local who = os.getenv("K_PORT") or ":ctrl:"
local shots = {}; for n in (os.getenv("K_SHOTS") or ""):gmatch("%d+") do shots[tonumber(n)] = true end
local fr, t, last, stop = 0, 0, "", tonumber(os.getenv("K_MAX") or "900")
f = emu.add_machine_frame_notifier(function() fr = fr + 1
  local on = mem:read_u8(0x1F0026) ~= 0 and mem:read_u8(0x1F03A2) >= 0x80
  if on or t > 0 then t = t + 1 end
  for k, x in pairs(pads) do local port, name = k:match("^(.-)|(.+)$"); name = name:gsub("^P%d+ ", ""):gsub("^Button ", ""); local v = 0
    if port:find(who, 1, true) == 1 or name == "Run" then
      if name == "Run" and not on and t == 0 and fr > 200 and fr % 100 < 6 then v = 1 end
      for _, e in ipairs(ev) do if t >= e[1] and t < e[1] + e[2] and e[3]:find("+" .. name .. "+", 1, true) then v = 1 end end
      if x.type_class ~= "config" and not name:find("Mode") and not name:find("Turbo") and not name:find("Slow") then x:set_value(v) end end end
  if t >= 600 then for e = 0, 8 do mem:write_u8(0x1F045E + 0x55 * e, 0) end end -- nobody disturbs
  if t > 0 then local b = 0x1F0000; local p = 0x3A2; local s = string.format("joy %02X %02X state %02X attack %02X pose %02X face %02X flags %02X", mem:read_u8(b + lab.joy - 0x2000), mem:read_u8(b + lab.joy - 0x1FFF), mem:read_u8(b + p + 0x1B), mem:read_u8(b + p + 0x1E), mem:read_u8(b + p + 2) & 0x7F, mem:read_u8(b + p + 3), mem:read_u8(b + p + 0x18))
    if s ~= last and t >= 600 then print(t, s) end; last = s; if shots[t] then m.video:snapshot() end end
  if t >= stop then m:exit() end end)
