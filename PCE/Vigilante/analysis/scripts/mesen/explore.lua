-- Press Run a few times, screenshot periodically, log every write to object type bytes.
dofile(os.getenv("MESEN_OUT") .. "/../../scripts/mesen/lib.lua")
local log = L.open("explore_types.tsv")
log:write("frame\tpc\tbank\tslot\tvalue\n")
emu.addMemoryCallback(function(addr, value)
  local pc, s = L.pc()
  log:write(string.format("%d\t$%04X\t%s\t%d\t$%02X\n", L.frame, pc, tostring(L.bank(pc, s)), addr % 0x2000 - 0x911, value))
end, emu.callbackType.write, 0x2911, 0x294F, emu.cpuType.pce, emu.memType.pceMemory)
emu.addEventCallback(function()
  L.frame = L.frame + 1
  local f = L.frame
  if (f >= 400 and f < 406) or (f >= 640 and f < 646) then L.setpad("run") else L.setpad("") end
  if f % 150 == 0 then L.shot(string.format("explore_%04d.png", f)) end
  if f == 1500 then
    local k = {}
    for n in pairs(emu.getState()) do if n:find("mpr") or n:find("[mM]emory") then k[#k + 1] = n end end
    log:write("# keys: ", table.concat(k, " "), "\n"); log:close(); emu.stop(0)
  end
end, emu.eventType.endFrame)
