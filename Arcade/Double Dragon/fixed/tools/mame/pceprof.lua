-- Bus accesses per ROM address of the port between passes K_P1 and K_P2 of a sync.lua run -> prof/pce_<tag>.txt (tools/pceprof.py reads it).
-- The environment of sync.lua applies.
dofile("../tools/mame/sync.lua")
local m = manager.machine; local sp = m.devices[":maincpu"].spaces["program"]; local h, p1, p2 = {}, tonumber(os.getenv("K_P1")), tonumber(os.getenv("K_P2"))
local tag, on, fr = os.getenv("K_TAG"), false, 0
nn = emu.add_machine_frame_notifier(function() local n = _G.sync_n or 0
  if not on and n >= p1 and n < p2 then on = true; t0 = n; pt = sp:install_read_tap(0, 0xfffff, "p", function(o) h[o] = (h[o] or 0) + 1 end) end
  if on then fr = fr + 1 end
  if on and n >= p2 then on = false; pt:remove(); local f = io.open("prof/pce_" .. tag .. ".txt", "w"); f:write(string.format("# %d %d\n", n - t0, fr)); for a, c in pairs(h) do f:write(a, " ", c, "\n") end; f:close(); print("profile", n - t0, "passes", fr, "frames"); m:exit() end
end)
