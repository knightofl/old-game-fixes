-- who writes K_ADDR (offset in RAM, e.g. 0xA05)? prints frame, pc, value, zero page 00-10
local m = manager.machine; local cpu = m.devices[":maincpu"]; local mem = cpu.spaces["program"]; local fr, n = 0, 0
local a = 0x1F0000 + tonumber(os.getenv("K_ADDR")); local z = tonumber(os.getenv("K_LEN") or "1")
fw = emu.add_machine_frame_notifier(function() fr = fr + 1 end)
tp = mem:install_write_tap(a, a + z - 1, "w", function(o, d) n = n + 1; if n < (tonumber(os.getenv("K_N") or "40")) then local s = ""; for i = 0, 17 do s = s .. string.format(" %02X", mem:read_u8(0x1F0000 + i)) end
  print(string.format("f%d %04X=%02X pc=%04X zp%s", fr, o - 0x1F0000, d, cpu.state["CURPC"].value, s)) end end)
