-- Write the video RAM to vram.bin at frame TRACE_TO; input as in bot.lua. Used to locate a VRAM hash difference.
dofile(os.getenv("MESEN_SCRIPT_DIR") .. "/bot.lua")
local out, frame, to = assert(io.open(L.dir .. "/vram.bin", "wb")), 0, tonumber(os.getenv("TRACE_TO"))
emu.addEventCallback(function()
  frame = frame + 1
  if frame < to then return end
  local t, mt = {}, emu.memType.pceVideoRam
  for a = 0, emu.getMemorySize(mt) - 4, 4 do t[#t + 1] = string.pack("<I4", emu.read32(a, mt) & 0xFFFFFFFF) end
  out:write(table.concat(t)); out:close(); emu.stop(0)
end, emu.eventType.endFrame)
