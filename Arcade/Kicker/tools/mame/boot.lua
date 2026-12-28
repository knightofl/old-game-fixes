local mem = manager.machine.devices[":maincpu"].spaces["program"]; local fr, busy, t0 = 0, 0, 0
bn = emu.add_machine_frame_notifier(function() fr = fr + 1
  local b = mem:read_u8(0x2a6a); if b ~= busy then print("busy", b, "frame", fr, "main", mem:read_u8(0x2a02), "sub", mem:read_u8(0x2a08)); busy = b end
  if mem:read_u8(0x2a02) == 1 and not done then done = true; print("first attract frame", fr)
    for a = 0x2a00, 0x2af0, 16 do local s = string.format("%04X:", a); for i = 0, 15 do s = s .. string.format(" %02X", mem:read_u8(a + i)) end print(s) end end end)
