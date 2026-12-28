-- Logs the YM2151 writes of the songs in K_SONGS (hex list) for K_SECS each -> runtime/ym/<song>.txt: "time reg val", "# loop t1 t2".
-- The main CPU is parked in a loop; the song state (positions, ticks, loop counters) is compared at every key on to find the loop.
local m = manager.machine; local main, snd = m.devices[":maincpu"], m.devices[":soundcpu"]; local ms, ss = main.spaces["program"], snd.spaces["program"]
local songs = {}; for x in os.getenv("K_SONGS"):gmatch("%x+") do songs[#songs + 1] = tonumber(x, 16) end
local secs = tonumber(os.getenv("K_SECS") or "200"); local fr, cur, t0, out, reg, seen, done = 0, 0, 0, nil, 0, nil, true
local function now() return m.time:as_double() end
local function finish(why) if out then out:write("# end ", why, " ", string.format("%.5f", now() - t0), "\n"); out:close(); out = nil; print(string.format("song %02X %s", songs[cur], why)) end; done = true end
taps = {}
taps[1] = ss:install_write_tap(0x2800, 0x2801, "ym", function(o, d)
  if o == 0x2800 then reg = d; return end
  if not out then return end
  out:write(string.format("%.5f %02X %02X\n", now() - t0, reg, d))
  if reg == 8 and d >= 8 and not loop then local t = {}
    for i = 0, 7 do t[#t + 1] = ss:read_u16(0x1b + 2 * i) .. "," .. ss:read_u8(0x2d + 4 * i) .. "," .. ss:read_u8(0xae + 2 * i) .. "," .. ss:read_u8(0xbe + 2 * i) end
    t[#t + 1] = d & 7; local k = table.concat(t, ";")
    if seen[k] then out:write(string.format("# loop %.5f %.5f\n", seen[k], now() - t0)); loop = true; stop = now() + 1 else seen[k] = now() - t0 end end
end)
local wait = 0
n = emu.add_machine_frame_notifier(function() fr = fr + 1
  if fr < 120 then return end
  if fr >= 120 then ms:write_u8(0xf00, 0x20); ms:write_u8(0xf01, 0xfe); main.state["CC"].value = 0x50; main.state["PC"].value = 0xf00 end
  if done then if wait == 0 then ms:write_u8(0x380e, 0xfd); wait = 60 end; wait = wait - 1
    if wait == 1 then cur = cur + 1; if cur > #songs then m:exit(); return end
      out = io.open(string.format("ym/%02X.txt", songs[cur]), "w"); t0 = now(); seen = {}; loop = false; stop = now() + secs; done = false; wait = 0; ms:write_u8(0x380e, songs[cur]) end
    return end
  local act = false; for i = 0, 7 do if ss:read_u8(2 + i) ~= 0 then act = true end end
  if not act and now() - t0 > 0.3 then finish("silent") elseif now() > stop then finish(loop and "loop" or "timeout") end
end)
