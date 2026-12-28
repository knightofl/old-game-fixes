-- arcade: coin, start, no more input; snapshots at the frames K_AT
local m = manager.machine; local P = m.ioport.ports; local fr = 0; local at = {}; for n in os.getenv("K_AT"):gmatch("%d+") do at[tonumber(n)] = true end
local function set(name, v) for _, p in pairs(P) do for k, f in pairs(p.fields) do if k == name then f:set_value(v) end end end end
n = emu.add_machine_frame_notifier(function() fr = fr + 1
  if fr == 500 then set("Coin 1", 1) elseif fr == 510 then set("Coin 1", 0) elseif fr == 600 then set("1 Player Start", 1) elseif fr == 610 then set("1 Player Start", 0) end
  if at[fr] then m.video:snapshot() end end)
