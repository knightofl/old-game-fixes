-- Shared helpers for the Vigilante dynamic checks (loaded with dofile).
L = {}
L.dir = os.getenv("MESEN_OUT")
L.frame = 0
L.MEM = emu.memType.pceDebug
function L.open(name) return assert(io.open(L.dir .. "/" .. name, "w")) end
function L.r(a) return emu.read(a, L.MEM) end
function L.r16(lo, hi) return L.r(lo) + 256 * L.r(hi) end
function L.w(a, v) emu.write(a, v, L.MEM) end
function L.pc() local s = emu.getState(); return s["cpu.pc"], s end
function L.bank(pc, s) return s["memoryManager.mpr[" .. (pc // 0x2000) .. "]"] or s["memoryManager.mpr" .. (pc // 0x2000)] end
function L.shot(name)
  local f = assert(io.open(L.dir .. "/" .. name, "wb")); f:write(emu.takeScreenshot()); f:close()
end
function L.on(pc_addr, fn)
  emu.addMemoryCallback(fn, emu.callbackType.exec, pc_addr, pc_addr, emu.cpuType.pce, emu.memType.pceMemory)
end
-- input: L.pad is the table applied at every poll of port 0
L.pad = {}
function L.setpad(buttons)
  L.pad = { up = false, down = false, left = false, right = false, i = false, ii = false, run = false, select = false }
  for b in buttons:gmatch("%a+") do L.pad[b] = true end
end
L.setpad("")
emu.addEventCallback(function() emu.setInput(L.pad, 0) end, emu.eventType.inputPolled)
