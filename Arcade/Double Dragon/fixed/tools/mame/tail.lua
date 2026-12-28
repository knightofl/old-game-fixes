-- sync.lua, and from pass K_FROM on a snapshot every K_EVERY frames, K_COUNT times (ending, name entry, staff roll)
dofile("../tools/mame/sync.lua")
local m = manager.machine; local from, every, count = tonumber(os.getenv("K_FROM")), tonumber(os.getenv("K_EVERY")), tonumber(os.getenv("K_COUNT")); local f, c = 0, 0
tt = emu.add_machine_frame_notifier(function() if (_G.sync_n or 0) < from then return end
  f = f + 1; if f % every == 0 then m.video:snapshot(); c = c + 1; if c == 1 then print("first at pass", _G.sync_n) end; if c >= count then print("last at pass", _G.sync_n); m:exit() end end end)
