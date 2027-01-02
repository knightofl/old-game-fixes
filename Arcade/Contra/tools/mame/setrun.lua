-- Behaviour of one MAME set (K_GAME): changes of mode/step/stage/demo, stage time at time-outs and deaths, active player. SR_SNAP="f1,f2" snapshots, SR_RAM="1019,1026" extra bytes to log on change.
dofile("../tools/mame/lib.lua")
local last, snap, ram, old = "", {}, {}, {}
for f in (os.getenv("SR_SNAP") or ""):gmatch("%d+") do snap[tonumber(f)] = true end
for a in (os.getenv("SR_RAM") or ""):gmatch("%x+") do ram[#ram + 1] = tonumber(a, 16) end
hooks[#hooks + 1] = function()
  local s = string.format("mode %d step %d stage %d", rd(0x1001), rd(0x1005), rd(0x10c6))
  if s ~= last then print(string.format("f%d %s | title %02X demo %02X time %02X p1 %02X p2 %02X lives %02X %02X", fr, s, rd(0x1002), rd(0x1000), rd(0x1019), rd(0x1200), rd(0x12c0), rd(0x1081), rd(0x108d))); last = s end
  for _, a in ipairs(ram) do local v = rd(a); if old[a] ~= v then print(string.format("f%d %04X %02X -> %02X (time %02X p1 %02X p2 %02X)", fr, a, old[a] or 0, v, rd(0x1019), rd(0x1200), rd(0x12c0))); old[a] = v end end
  if snap[fr] then m.screens[":screen"]:snapshot("set_" .. os.getenv("K_GAME") .. "_" .. (os.getenv("K_TAG") or "") .. "_" .. fr .. ".png") end end
