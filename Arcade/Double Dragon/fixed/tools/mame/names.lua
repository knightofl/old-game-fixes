-- both machines: start a game, give player 1 the score 50000 and no lives, wait for the name entry, enter letters; snapshots from K_FROM every K_EVERY frames
local m = manager.machine; local pce = m.system.name == "pce"; local sp = m.devices[":maincpu"].spaces["program"]; local off = pce and 0x1f0000 or 0; local fr = 0
local function set(name, v) for _, p in pairs(m.ioport.ports) do for k, f in pairs(p.fields) do if k == name then f:set_value(v) end end end end
local keys = pce and { { 500, "P1 Run" }, { 680, "P1 Run" } } or { { 500, "Coin 1" }, { 600, "1 Player Start" } }
local from, every = tonumber(os.getenv("K_FROM")), tonumber(os.getenv("K_EVERY")); local t0; local w = function(a, v) sp:write_u8(off + a, v) end; local shots = 0
local up, but = pce and "P1 Up" or "P1 Up", pce and "P1 Button II" or "P1 Button 1"
n = emu.add_machine_frame_notifier(function() fr = fr + 1
  for _, k in ipairs(keys) do if fr == k[1] then set(k[2], 1) elseif fr == k[1] + 8 then set(k[2], 0) end end
  if fr == 1500 then w(0x3eb, 5); w(0x3ec, 0); w(0x3ed, 0); w(0x3ea, 0); w(0x3c1, 1) end
  if not t0 and fr > 1500 and sp:read_u8(off + 0x3ee) & 0x30 ~= 0 then t0 = fr; print("entry", fr) end
  if t0 then local t = fr - t0
    if t > 120 and t < 400 then local q = t % 80; if q == 1 then set(up, 1) elseif q == 25 then set(up, 0) elseif q == 40 then set(but, 1) elseif q == 46 then set(but, 0) end end
    if t % every == 0 then m.video:snapshot(); shots = shots + 1; if shots == 12 then local s = ""; for a = 0xe73, 0xe90 do s = s .. string.format("%02X ", sp:read_u8(off + a)) end; print(s); m:exit() end end end end)
