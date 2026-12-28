-- forced test: the first lying drum (item kind 0) is put into state $0C (sinks). FIX=1 writes the proposed bytes into the ROM first.
local g = os.getenv
os.getenv = function(n) if n == "K_SET" then return g("K_SETW") end return g(n) end
dofile("../tools/mame/watch.lua")
local rom = manager.machine.memory.regions[":maincpu"]
local function put(a, h) for x in h:gmatch("%x%x") do rom:write_u8(a, tonumber(x, 16)); a = a + 1 end end
if g("FIX") == "1" then put(0xBE22, "200C"); put(0xBEE2, "CC0000ED0439121212121212" .. "39"); put(0xBD6E, "17FF458630A70E3912121212") end
local cpu = manager.machine.devices[":maincpu"]; local sp = cpu.spaces["program"]; local done, last = false, nil
local want = g("FORCE") or "0C"
fx = sp:install_read_tap(0xBC63, 0xBC63, "fx", function(o)
  local x = cpu.state["X"].value; if cpu.state["CURPC"].value ~= 0xBC63 then return end
  if not done and sp:read_u8(x + 0x1b) == 0x85 then done = x; sp:write_u8(x + 0x1b, tonumber(want, 16)); if g("FACE") then sp:write_u8(x + 3, 0x80); sp:write_u8(x + 0xd, 0xc0) end end
  if done == x then print(string.format("pass %s item0_n=%02X on=%02X type=%02X pose=%02X face=%02X step=%02X timer=%02X state=%02X speed=%02X x=%04X", tostring(sync_n), sp:read_u8(0xe39), sp:read_u8(x), sp:read_u8(x+1), sp:read_u8(x+2), sp:read_u8(x+3), sp:read_u8(x+0x18), sp:read_u8(x+0x19), sp:read_u8(x+0x1b), sp:read_u8(x+0xe), sp:read_u16(x+4))) end end)
fy = emu.add_machine_frame_notifier(function() if done and sp:read_u8(done) < 0x80 and not last then last = 1; print("freed at pass", sync_n, "item0_n", sp:read_u8(0xe39)) end end)
