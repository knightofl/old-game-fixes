-- Runs trace.lua's player and adds probes for the suspected original bugs ($A053, $9745, $B095).
local cpu = manager.machine.devices[":maincpu"]; local mem = cpu.spaces["program"]
local f = io.open("log/" .. (os.getenv("K_BUGLOG") or "bugs.log"), "w"); local c = {}; probes = {}
local function note(s) c[s] = (c[s] or 0) + 1; if c[s] <= 1 then f:write(s .. "\n"); f:flush() end end
for _, a in ipairs { 0x32e8, 0x3308, 0x3348 } do
  probes[#probes + 1] = mem:install_write_tap(a, a, "part", function(o, d, m)
    local pc = cpu.state["CURPC"].value
    if pc >= 0xa065 and pc <= 0xa0e8 then
      note(string.format("fire frame=%d record=%04X code=%02X expected=%02X", mem:read_u8(0x2a51), o - 8, d,
        mem:read_u8(0xe2f6 + 3 * mem:read_u8(0x2a51) + (o == 0x32e8 and 0 or o == 0x3308 and 1 or 2)))) end end)
end
probes[#probes + 1] = mem:install_read_tap(0xe28d, 0xe2ac, "mask", function(o, d, m)
  local pc = cpu.state["CURPC"].value
  if pc >= 0xb000 and pc < 0xc000 then note(string.format("mask pc=%04X index=%02X difficulty=%02X boss_state=%02X", pc, o - 0xe28d,
    mem:read_u8(0x2a7c), mem:read_u8(0x32a1))) end end)
probes[#probes + 1] = mem:install_read_tap(0x000f, 0x000f, "io", function(o, d, m)
  note(string.format("read 000F = %02X, dp_0F = %02X", d, mem:read_u8(0x2a0f))) end)
dofile(os.getenv("K_ROOT") .. "/tools/mame/trace.lua")
