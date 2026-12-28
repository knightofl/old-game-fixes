-- Which instructions read / write the variables that seem unused? Result: log/ramreads*.txt
local cpu = manager.machine.devices[":maincpu"]; local mem = cpu.spaces["program"]
rr = {}; local n, bank, fr = {}, 0, 0
for _, a in ipairs { 0x2a00, 0x2a88, 0x2c00, 0x3030, 0x3034, 0x3136, 0x3176, 0x3200, 0x3201, 0x3202, 0x3356, 0x3359, 0x33da, 0x33f2,
                     0x2a64, 0x2a66, 0x2a69, 0x3132 } do
  local function f(k) return function(o, d)
    if fr < 700 then return end
    local s = string.format("%04X %s pc=%04X", a, k, cpu.state["CURPC"].value); n[s] = n[s] or { 0, {} }
    n[s][1] = n[s][1] + 1; local v = k == "W" and string.format("%02X", d) or "-"; n[s][2][v] = true end end
  rr[#rr + 1] = mem:install_read_tap(a, a, "r", f("R")); rr[#rr + 1] = mem:install_write_tap(a, a, "w", f("W"))
end
rrn = emu.add_machine_frame_notifier(function() fr = fr + 1 end)
rrs = emu.add_machine_stop_notifier(function() local f, t = io.open("log/ramreads" .. (os.getenv("K_TAG") or "") .. ".txt", "w"), {}
  for k, v in pairs(n) do local z = {}; for q in pairs(v[2]) do z[#z + 1] = q end; table.sort(z)
    t[#t + 1] = string.format("%s n=%d values=%s", k, v[1], table.concat(z, ",", 1, math.min(#z, 8))) end
  table.sort(t); f:write(table.concat(t, "\n") .. "\n"); f:close() end)
dofile(os.getenv("K_ROOT") .. "/tools/mame/trace.lua")
