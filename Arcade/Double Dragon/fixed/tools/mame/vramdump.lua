-- memory $0000-$37FF of the arcade machine at the frames K_AT -> log/<K_TAG>.<frame>.mem
local m = manager.machine; local mem = m.devices[":maincpu"].spaces["program"]; local n = 0; local at = {}; for q in os.getenv("K_AT"):gmatch("%d+") do at[tonumber(q)] = true end
vd = emu.add_machine_frame_notifier(function() n = n + 1; if at[n] then local f = io.open("log/" .. os.getenv("K_TAG") .. "." .. n .. ".mem", "wb"); f:write(mem:read_range(0, 0x37ff, 8)); f:close() end end)
