-- cmdsync.lua plus: K_HIT="b1:49D0,84B1" counts how often these instructions run on the arcade; K_ALIVE="from-to" = K_KEEP only between these passes
dofile("../tools/mame/cmdsync.lua")
local m = manager.machine; local cpu = m.devices[":maincpu"]; local sp = cpu.spaces["program"]
if m.system.name ~= "pce" then hits, ht = {}, {}
  for h in (os.getenv("K_HIT") or ""):gmatch("[^,]+") do local b, a = h:match("^b(%d):(%x+)$"); a = tonumber(a or h, 16); b = tonumber(b)
    ht[#ht + 1] = sp:install_read_tap(a, a, "h" .. h, function(o) if cpu.state["CURPC"].value == a and (not b or sp:read_u8(0x3a) >> 5 == b) then hits[h] = hits[h] or { 0, sync_n }; hits[h][1] = hits[h][1] + 1 end end) end
  hs = emu.add_machine_stop_notifier(function() for h, c in pairs(hits) do print("HIT", h, c[1], "first pass", c[2]) end end) end
