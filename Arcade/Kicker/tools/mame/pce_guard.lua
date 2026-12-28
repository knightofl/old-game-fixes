-- loaded by other scripts: reports game code that reads the I/O page or writes the tile map without the helper routines
local cpu = manager.machine.devices[":maincpu"]; local mem = cpu.spaces["program"]; local seen = {}
local function rep(k) if not seen[k] then seen[k] = true; print("GUARD " .. k) end end
g1 = mem:install_read_tap(0x1FE000, 0x1FFFFF, "g1", function(o, d) local p = cpu.state["CURPC"].value; if p < 0xE000 then rep(string.format("read %04X at pc %04X", o - 0x1FE000, p)) end end)
g2 = mem:install_write_tap(0x1FE000, 0x1FFFFF, "g2", function(o, d) local p = cpu.state["CURPC"].value; if p < 0xE000 then rep(string.format("write %04X at pc %04X", o - 0x1FE000, p)) end end)
g3 = mem:install_write_tap(0x1F1800, 0x1F1FFF, "g3", function(o, d) local p = cpu.state["CURPC"].value; if p < 0xE000 then rep(string.format("map write %04X at pc %04X", o - 0x1EE000, p)) end end)
