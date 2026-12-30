-- Smoke test: dump API enum names, controller keys and state keys, then stop.
local out = assert(io.open(os.getenv("MESEN_OUT") .. "/probe.txt", "w"))
local frames = 0
emu.addEventCallback(function()
  frames = frames + 1
  if frames ~= 120 then return end
  for _, n in ipairs({ "memType", "callbackType", "eventType", "cpuType" }) do
    local keys = {}
    for k in pairs(emu[n]) do if n ~= "memType" or k:find("^pce") then keys[#keys + 1] = k end end
    table.sort(keys); out:write(n, ": ", table.concat(keys, " "), "\n")
  end
  local keys = {}
  for k, v in pairs(emu.getInput(0)) do keys[#keys + 1] = k .. "=" .. tostring(v) end
  table.sort(keys); out:write("input: ", table.concat(keys, " "), "\n")
  keys = {}
  for k, v in pairs(emu.getState()) do if k:find("cpu") then keys[#keys + 1] = k .. "=" .. tostring(v) end end
  table.sort(keys); out:write("state: ", table.concat(keys, " "), "\n")
  local png = assert(io.open(os.getenv("MESEN_OUT") .. "/probe.png", "wb")); png:write(emu.takeScreenshot()); png:close()
  out:close(); emu.stop(0)
end, emu.eventType.endFrame)
