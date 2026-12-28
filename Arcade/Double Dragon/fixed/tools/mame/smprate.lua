-- Port: samples of the opening scene: values written to channel 5 per frame, timer interrupts, bytes read from the sample
local m = manager.machine; local mem = m.devices[":maincpu"].spaces["program"]; local lab = {}
for l in io.lines(os.getenv("K_LBL") or "../pce/build/ddragon.lbl") do local a, k = l:match("^al (%x+) %.(%S+)$"); if a then lab[k] = tonumber(a, 16) end end
local fr, t, sel, n, irq = 0, 0, 0, 0, 0
t2 = mem:install_write_tap(0x1FE800, 0x1FE807, "p", function(o, d) if o == 0x1FE800 then sel = d elseif o == 0x1FE806 and sel == 5 then n = n + 1 end end)
t3 = mem:install_write_tap(0x1FF402, 0x1FF403, "i", function(o, d) irq = irq + 1 end)
t4 = mem:install_write_tap(0x1FEC00, 0x1FEC01, "t", function(o, d) if t > 0 then print("timer", t, string.format("%X %02X", o, d)) end end)
f = emu.add_machine_frame_notifier(function() fr = fr + 1; local on = mem:read_u8(0x1F0026) ~= 0 and mem:read_u8(0x1F03A2) >= 0x80
  for k, x in pairs(m.ioport.ports[":ctrl:joypad2:BUTTONS"].fields) do if k == "P1 Run" then x:set_value((fr > 200 and fr % 100 < 6 and not on) and 1 or 0) end end
  if on or t > 0 then t = t + 1 end; if t > 0 and n > 0 then print(t, "values", n, "acks", irq, string.format("smp %04X bank %02X", mem:read_u8(0x1F0000 + lab.smp) + 256 * mem:read_u8(0x1F0001 + lab.smp), mem:read_u8(0x1F0000 + lab.smp_bk))) end; n, irq = 0, 0
  if t > 130 then m:exit() end end)
