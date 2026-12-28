-- snapshots at given frames: K_AT="600,900,..." with the random player when K_PLAY=1
local m = manager.machine; math.randomseed(tonumber(os.getenv("K_SEED") or 1)); local at = {}
for n in (os.getenv("K_AT") or ""):gmatch("%d+") do at[tonumber(n)] = true end
player = nil; if os.getenv("K_PLAY") == "1" then dofile("../tools/mame/player.lua") end
local fr = 0; local sp = m.devices[":maincpu"].spaces["program"]
n = emu.add_machine_frame_notifier(function() fr = fr + 1; if player then player(fr, m, sp) end; if at[fr] then m.video:snapshot() end end)
