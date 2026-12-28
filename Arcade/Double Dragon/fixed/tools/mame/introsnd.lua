-- Both machines: starts a game, prints frame (since start), sound commands, and on the port smp_on changes and writes to PSG channel 5 per frame; also K_DEMO=1: only attract mode
local m = manager.machine; local pce = m.system.name == "pce"; local mem = m.devices[":maincpu"].spaces["program"]; local off = pce and 0x1F0000 or 0; local lab = {}
if pce then for l in io.lines(os.getenv("K_LBL") or "../pce/build/ddragon.lbl") do local a, k = l:match("^al (%x+) %.(%S+)$"); if a then lab[k] = tonumber(a, 16) end end end
local fr, t, sel, dda, last = 0, 0, 0, 0, -1; local P = m.ioport.ports; local max = tonumber(os.getenv("K_TO") or "500")
local function set(p, f, v) for k, x in pairs(P[p].fields) do if k == f then x:set_value(v) end end end
if pce then local a = lab.snd_buf - 0x2000 + off; t1 = mem:install_write_tap(a, a + 7, "s", function(o, d) if t > 0 then print("cmd", t, string.format("%02X", d)) end end)
  t2 = mem:install_write_tap(0x1FE800, 0x1FE807, "p", function(o, d) if o == 0x1FE800 then sel = d elseif o == 0x1FE806 and sel == 5 then dda = dda + 1 elseif o == 0x1FE804 and sel == 5 and t > 0 then print("ch5 ctl", t, string.format("%02X", d)) end end)
else t1 = mem:install_write_tap(0x380e, 0x380e, "s", function(o, d) if t > 0 then print("cmd", t, string.format("%02X", d)) end end) end
f = emu.add_machine_frame_notifier(function() fr = fr + 1; local on = mem:read_u8(off + 0x26) ~= 0 and mem:read_u8(off + 0x3A2) >= 0x80; local q = fr % 200
  if pce then for k, x in pairs(P[":ctrl:joypad2:BUTTONS"].fields) do if k == "P1 Run" then x:set_value((fr > 200 and fr % 100 < 6 and not on) and 1 or 0) end end
  else set(":P2", "Coin 1", (not on and fr > 400 and q < 20) and 1 or 0); set(":P1", "1 Player Start", (not on and fr > 400 and q >= 150 and q < 160) and 1 or 0) end
  if on or t > 0 then if t == 0 then print("start at", m.time:as_double()) end; t = t + 1 end
  if pce and t > 0 and (dda > 0) ~= (last > 0) then print("samples", t, dda) end; last = dda; dda = 0
  if t > max then m:exit() end end)
