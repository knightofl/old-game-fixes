-- first hardware writes of all CPUs with frame, for finding where two builds part. K_MAX lines -> stdout
local m = manager.machine; local a = m.devices[":maincpu"].spaces["program"]; local s = m.devices[":soundcpu"].spaces["program"]; local n, fr, max = 0, 0, tonumber(os.getenv("K_MAX") or "400"); hk = {}
local function p(t, o, d) n = n + 1; if n <= max then print("hw", fr, t, string.format("%04X=%02X", o, d)) end end
hk[1] = a:install_write_tap(0x3808, 0x380f, "m", function(o, d) p("main", o, d) end); hk[2] = s:install_write_tap(0x2800, 0x2801, "y", function(o, d) p("ym", o, d) end); hk[3] = s:install_write_tap(0x3800, 0x3807, "a", function(o, d) p("adpcm", o, d) end)
hf = emu.add_machine_frame_notifier(function() fr = fr + 1 end)
