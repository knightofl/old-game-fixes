-- (1) who creates object type $30, (2) object dispatch order per frame, (3) save a gameplay savestate.
dofile(os.getenv("MESEN_OUT") .. "/../../scripts/mesen/lib.lua")
local log = L.open("spawn_order.txt")
local function stack(n)
  local s = emu.getState()
  local t = {}
  for i = 1, n do t[#t + 1] = string.format("%02X", L.r(0x2100 + (s["cpu.sp"] + i) % 256)) end
  return table.concat(t, " "), s
end
L.on(0xE4DB, function()
  local st, s = stack(8)
  log:write(string.format("E4DB frame=%d A=$%02X X=%d stack=%s mpr2=%s mpr3=%s mpr4=%s mpr5=%s mpr6=%s\n", L.frame, s["cpu.a"], s["cpu.x"], st,
    s["memoryManager.mpr[2]"], s["memoryManager.mpr[3]"], s["memoryManager.mpr[4]"], s["memoryManager.mpr[5]"], s["memoryManager.mpr[6]"]))
end)
local order = {}
L.on(0xE7D4, function()
  if L.frame >= 1700 and L.frame <= 2600 and L.frame % 100 < 3 then
    local s = emu.getState(); local x = s["cpu.x"]
    order[#order + 1] = string.format("%d:$%02X", x, L.r(0x2911 + x))
  end
end)
local saved = false
L.on(0xE7B7, function()
  if L.frame == 1700 and not saved then
    saved = true
    local f = assert(io.open(L.dir .. "/stage1.state", "wb")); f:write(emu.createSavestate()); f:close()
  end
end)
emu.addEventCallback(function()
  if #order > 0 then log:write(string.format("ORDER frame=%d %s\n", L.frame, table.concat(order, " "))); order = {} end
  L.frame = L.frame + 1
  local f = L.frame
  if (f >= 400 and f < 406) or (f >= 640 and f < 646) then L.setpad("run") else L.setpad("") end
  if f == 1700 then L.shot("stage1_1700.png") end
  if f == 2600 then L.shot("stage1_2600.png"); log:close(); emu.stop(0) end
end, emu.eventType.endFrame)
