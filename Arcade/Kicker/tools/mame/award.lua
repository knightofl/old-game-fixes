-- award_points_at ($7AA1): requested score index (A at entry) versus posted index (B at $7B05 minus 1).
local cpu = manager.machine.devices[":maincpu"]; local mem = cpu.spaces["program"]
local f = io.open("log/" .. (os.getenv("K_AWLOG") or "award.txt"), "w"); aw = {}; local req, c = nil, {}
local st = cpu.state
aw[1] = mem:install_read_tap(0x7aa1, 0x7aa1, "in", function(o, d)
  if st["CURPC"].value == 0x7aa1 or st["PC"].value == 0x7aa1 then req = { a = st["A"].value, hurry = mem:read_u8(0x3068), busy = mem:read_u8(0x33c0), combo = mem:read_u8(0x3131) } end end)
aw[2] = mem:install_read_tap(0x7b05, 0x7b05, "out", function(o, d)
  if req then local k = string.format("requested=%d posted=%d hurry=%d popup_busy=%d combo=%d", req.a, st["B"].value, req.hurry, req.busy > 0 and 1 or 0, req.combo)
    c[k] = (c[k] or 0) + 1; req = nil end end)
awstop = emu.add_machine_stop_notifier(function() for k, n in pairs(c) do f:write(n .. " x " .. k .. "\n") end f:close() end)
dofile(os.getenv("K_ROOT") .. "/tools/mame/trace.lua")
