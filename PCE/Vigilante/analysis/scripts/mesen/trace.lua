-- Log every PRG ROM data read as "pc_offset rom_offset" (same autoplay input as bot.lua) until frame TRACE_TO.
-- Used by trace_diff.py. Loaded on top of bot.lua.
dofile(os.getenv("MESEN_SCRIPT_DIR") .. "/bot.lua")
local from, to = tonumber(os.getenv("TRACE_FROM") or "0"), tonumber(os.getenv("TRACE_TO"))
local out = L.open("trace.txt")
local n = 0
local function phys(b) if b < 0x40 then return b & 0x1F end if b < 0x80 then return 0x20 + (b & 0x0F) end return b end
local frame = 0
emu.addEventCallback(function()
  frame = frame + 1
  if frame >= to then out:close(); emu.stop(0) end
end, emu.eventType.endFrame)
emu.addMemoryCallback(function(addr)
  if frame < from then return end
  local a = emu.convertAddress(addr, emu.memType.pceMemory)
  if not a or a.memType ~= emu.memType.pcePrgRom then return end
  local s = emu.getState()
  local pc = s["cpu.pc"]
  out:write(string.format("%d %X %X\n", frame, phys(s["memoryManager.mpr[" .. (pc >> 13) .. "]"]) * 0x2000 + (pc & 0x1FFF), a.address))
end, emu.callbackType.read, 0, emu.getMemorySize(emu.memType.pcePrgRom) - 1, emu.cpuType.pce, emu.memType.pcePrgRom)
