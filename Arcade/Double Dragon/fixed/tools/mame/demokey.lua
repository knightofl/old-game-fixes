-- Port: waits for the attract demo, presses K_KEY ("Run", "Button I" ..) K_AT frames after it began and prints what follows; then RUN every 100 frames if K_GO is set. K_SHOTS="f,f" pictures (frames after the press)
local m = manager.machine; local mem = m.devices[":maincpu"].spaces["program"]; local key, at = os.getenv("K_KEY") or "Run", tonumber(os.getenv("K_AT") or "300"); local lab = {}
for l in io.lines(os.getenv("K_LBL") or "../pce/build/ddragon.lbl") do local a, k = l:match("^al (%x+) %.(%S+)$"); if a then lab[k] = tonumber(a, 16) end end
local shots = {}; for n in (os.getenv("K_SHOTS") or "60,200"):gmatch("%d+") do shots[tonumber(n)] = true end
local t, last = 0, ""; local function press(k, v) for n, x in pairs(m.ioport.ports[":ctrl:joypad2:BUTTONS"].fields) do if n == "P1 " .. k then x:set_value(v) end end end
f = emu.add_machine_frame_notifier(function() local st = mem:read_u8(0x1F03A2)
  if t == 0 and st >= 0x80 and mem:read_u8(0x1F0026) == 0 then t = 1 elseif t > 0 then t = t + 1 end; if t == 0 then return end
  local d = t - at; press(key, (d >= 0 and d < 6) and 1 or 0); if os.getenv("K_GO") and d > 100 then press("Run", d % 100 < 6 and 1 or 0) end
  local s = string.format("in_game %02X p1 %02X mode %02X credits %02X players %02X", mem:read_u8(0x1F0026), st, mem:read_u8(0x1F0000 + lab.vmode - (lab.vmode >= 0x2000 and 0x2000 or 0)), mem:read_u8(0x1F0000 + (lab.credits or 0) % 0x2000), mem:read_u8(0x1F0000 + (lab.player_mask or 0) % 0x2000))
  if s ~= last then print(d, s); last = s end; if shots[d] then m.video:snapshot() end; if d > tonumber(os.getenv("K_TO") or "700") then m:exit() end end)
