-- Append the 8 KiB work RAM to <name>.ram at the end of every frame up to TRACE_TO; input as in bot.lua.
dofile(os.getenv("MESEN_SCRIPT_DIR") .. "/bot.lua")
local out = assert(io.open(L.dir .. "/ram.bin", "wb"))
local frame, to = 0, tonumber(os.getenv("TRACE_TO"))
emu.addEventCallback(function()
  frame = frame + 1
  local t = {}
  for a = 0x2000, 0x3FFC, 4 do t[#t + 1] = string.pack("<I4", emu.read32(a, L.MEM) & 0xFFFFFFFF) end
  out:write(table.concat(t))
  if frame >= to then out:close(); emu.stop(0) end
end, emu.eventType.endFrame)
