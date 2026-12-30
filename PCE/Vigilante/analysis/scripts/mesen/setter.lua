-- Log who stores which animation pointer ($67AF/$67E5) and which bank reads it; input as in bot.lua.
dofile(os.getenv("MESEN_SCRIPT_DIR") .. "/bot.lua")
local out = L.open("setter.txt")
local frame, seen = 0, {}
emu.addEventCallback(function()
  frame = frame + 1
  if frame >= tonumber(os.getenv("TRACE_TO")) then out:close(); emu.stop(0) end
end, emu.eventType.endFrame)
local function log(tag)
  local s = emu.getState()
  local sp = s["cpu.sp"]
  local ret = emu.read16(0x2100 + ((sp + 1) & 0xFF), L.MEM)
  local ptr = emu.read16(0x2026, L.MEM)
  local key = string.format("%s ptr=%04X ret=%04X x=%d type=%02X", tag, ptr, ret, s["cpu.x"], L.r(0x2911 - 0x100 + s["cpu.x"]))
  if not seen[key] then seen[key] = true; out:write(frame .. " " .. key .. "\n") end
end
L.on(0x67AF, function() log("set") end)
L.on(0x67E5, function() log("set2") end)
for a, b in pairs({[0x63A9] = 7, [0x63D7] = 8, [0x6439] = 9, [0x7D6F] = 7, [0x5847] = 6}) do
  L.on(a, function() log("use" .. b) end)
end
emu.addMemoryCallback(function(addr, value)
  if value ~= 0xC0 then return end
  local x = addr - 0x2E3C
  local lo = emu.read(0x2DFD + x, L.MEM)
  local s = emu.getState()
  out:write(string.format("%d write x=%d ptr=C0%02X pc=%04X 26=%04X 24=%04X\n", frame, x, lo, s["cpu.pc"],
    emu.read16(0x2026, L.MEM), emu.read16(0x2024, L.MEM)))
end, emu.callbackType.write, 0x2E3C, 0x2E7A, emu.cpuType.pce, emu.memType.pceMemory)
-- ring buffer of the last executed addresses, dumped when C08E reaches a setter
local ring, n = {}, 0
emu.addMemoryCallback(function(addr) n = n + 1; ring[n % 40] = addr end, emu.callbackType.exec, 0x4000, 0xFFFF,
  emu.cpuType.pce, emu.memType.pceMemory)
emu.addMemoryCallback(function(addr, value)
  if value ~= 0xC0 or emu.read(0x2DFD + addr - 0x2E3C, L.MEM) ~= 0x8E or frame < 1190 then return end
  local t = {}
  for k = n - 38, n do t[#t + 1] = string.format("%04X", ring[k % 40] or 0) end
  out:write("path " .. table.concat(t, " ") .. "\n")
end, emu.callbackType.write, 0x2E3C, 0x2E7A, emu.cpuType.pce, emu.memType.pceMemory)
