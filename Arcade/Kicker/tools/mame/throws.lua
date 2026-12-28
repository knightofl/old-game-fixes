-- Counts enemy throws ($B107 marks +$16 of a projectile record) and play frames per difficulty.
local cpu = manager.machine.devices[":maincpu"]; local mem = cpu.spaces["program"]
local f = io.open("log/" .. (os.getenv("K_THLOG") or "throws.txt"), "w"); th = {}; local n, fr = {}, {}
for _, a in ipairs { 0x3356, 0x3376, 0x3396, 0x33b6 } do
  th[#th + 1] = mem:install_write_tap(a, a, "throw", function(o, d)
    local p = cpu.state["CURPC"].value
    if d ~= 0 and p >= 0xb107 and p < 0xb1a0 then local k = mem:read_u8(0x2a7c); n[k] = (n[k] or 0) + 1 end end) end
thn = emu.add_machine_frame_notifier(function() if mem:read_u8(0x2a1e) ~= 0 and mem:read_u8(0x2a08) == 4 then
  local k = mem:read_u8(0x2a7c); fr[k] = (fr[k] or 0) + 1 end end)
ths = emu.add_machine_stop_notifier(function() for k = 0, 31 do if fr[k] then
  f:write(string.format("difficulty=%d frames=%d throws=%d\n", k, fr[k], n[k] or 0)) end end f:close() end)
dofile(os.getenv("K_ROOT") .. "/tools/mame/trace.lua")
