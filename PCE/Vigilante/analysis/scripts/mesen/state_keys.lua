dofile(os.getenv("MESEN_OUT") .. "/../../scripts/mesen/lib.lua")
local n = 0
emu.addEventCallback(function()
  n = n + 1
  if n == 900 then
    local out = L.open("state_keys.txt")
    local t = {}
    for k, v in pairs(emu.getState()) do t[#t + 1] = k .. "=" .. tostring(v) end
    table.sort(t); out:write(table.concat(t, "\n")); out:close(); emu.stop(0)
  end
end, emu.eventType.endFrame)
