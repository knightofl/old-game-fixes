-- sound commands with frame number, both machines, no input
local m = manager.machine; local pce = m.system.name == "pce"; local sp = m.devices[":maincpu"].spaces["program"]; local fr = 0
n = emu.add_machine_frame_notifier(function() fr = fr + 1 end)
if pce then local a; for l in io.lines(os.getenv("K_LBL") or "../pce/build/ddragon.lbl") do local x, k = l:match("^al (%x+) %.(%S+)$"); if k == "snd_buf" then a = tonumber(x, 16) - 0x2000 + 0x1f0000 end end
  t = sp:install_write_tap(a, a + 7, "s", function(o, d) if fr > 5 then print("cmd", fr, string.format("%02X", d)) end end)
else t = sp:install_write_tap(0x380e, 0x380e, "s", function(o, d) print("cmd", fr, string.format("%02X", d)) end) end
