-- shared: shot(name) writes the raw screen (width height, BGRA) to runtime/shots/name.raw
local m = manager.machine
function shot(name)
  local s; for _, x in pairs(m.screens) do s = x end
  local px, w, h = s:pixels(); local f = io.open("shots/" .. name .. ".raw", "wb"); f:write(string.format("%d %d\n", w, h)); f:write(px); f:close()
end
