-- Record, per NMI, the command taken and every byte strobed into the two sound chips: log/psg.txt
local cpu = manager.machine.devices[":maincpu"]; local mem = cpu.spaces["program"]
local f = io.open("log/psg.txt", "w"); ps = {}; local line, latch = nil, { 0, 0 }
ps[1] = mem:install_read_tap(0xa75c, 0xa75c, "nmi", function(o, d)
  if cpu.state["CURPC"].value ~= 0xa75c then return end   -- the RTS at $A75B also reads this byte
  if line then f:write(table.concat(line, " "), "\n") end
  line = { mem:read_u8(0x2831) ~= 0 and string.format("c%02X", mem:read_u8(0x2830)) or "-" } end)
for chip, a in ipairs { { 0x800, 0x300 }, { 0x1000, 0x400 } } do
  ps[#ps + 1] = mem:install_write_tap(a[1], a[1], "l", function(o, d) latch[chip] = d end)
  ps[#ps + 1] = mem:install_write_tap(a[2], a[2], "s", function(o, d) if line then line[#line + 1] = string.format("%d%02X", chip, latch[chip]) end end)
end
psstop = emu.add_machine_stop_notifier(function() f:close() end)
if os.getenv("K_SOUNDCHECK") then     -- test mode: skip to page 5, which plays every request stub
  local io, fr = manager.machine.ioport.ports, 0; io[":DSW3"].fields["Service Mode"].user_value = 0
  psn = emu.add_machine_frame_notifier(function() fr = fr + 1
    io[":SYSTEM"].fields["1 Player Start"]:set_value((fr > 800 and mem:read_u8(0x2a0d) < 5 and fr % 100 < 8) and 1 or 0) end)
else dofile(os.getenv("K_ROOT") .. "/tools/mame/trace.lua") end
