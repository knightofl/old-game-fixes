-- Same game on the arcade machine and on the PC Engine port. Arcade run: a random player chases the enemies, its input is
-- written to runtime/play_<TAG>.inp. Port run: that input is replayed. Both write one RAM record per frame in play:
-- round, frame_count (2 bytes), $2800-$3FFF -> runtime/play_<TAG>_<arc|pce>.bin. Compare with tools/playdiff.py
-- K_TAG K_STAGE K_LOOP K_SEED K_MAX (frames), K_CHEAT=1: no damage, time never up, short first wave
local E = function(n, d) return tonumber(os.getenv(n) or "") or d end
local m = manager.machine; local cpu = m.devices[":maincpu"]; local mem = cpu.spaces["program"]; local root = os.getenv("K_ROOT")
dofile(root .. "/tools/mame/shot.lua")
local pce = m.system.name == "pce"; local off = pce and 0x1F0000 - 0x2000 or 0
local tag, stage, loop, cheat, max = os.getenv("K_TAG") or "x", E("K_STAGE", 0), E("K_LOOP", 0), E("K_CHEAT", 1), E("K_MAX", 6000)
local every = E("K_SHOT", 0)
local out = io.open("play_" .. tag .. (pce and "_pce" or "_arc") .. ".bin", "wb")
local function rd(a) return mem:read_u8(a + off) end
local function wr(a, v) mem:write_u8(a + off, v) end
math.randomseed(E("K_SEED", 1))
local inp = {}
if pce then dofile(root .. "/tools/mame/pce_guard.lua"); for l in io.lines("play_" .. tag .. ".inp") do local r, f, v = l:match("(%d+) (%d+) (%d+)"); inp[r * 65536 + f] = tonumber(v) end end
local log = not pce and io.open("play_" .. tag .. ".inp", "w")
local round, last, n, was, forced, want, fr, late = 0, -1, 0, false, false, 0, 0, nil
local lbl = {}; if pce then for l in io.lines((os.getenv("K_BUILD") or os.getenv("K_ROOT") .. "/pce/build") .. "/shaolin.lbl") do local a, s = l:match("^al (%x+) %.(%S+)$"); if a then lbl[s] = tonumber(a, 16) end end end
local dirs = { "P1 Left", "P1 Right", "P1 Up", "P1 Down" }
local function press(b, v) m.ioport.ports[":P1"].fields[b]:set_value(v) end
local function sys(b, v) m.ioport.ports[":SYSTEM"].fields[b]:set_value(v) end
local cur = 1
local function think()                                  -- arcade only
  if fr % 8 == 0 then for _, d in ipairs(dirs) do press(d, 0) end
    local px, py, best, bx, by = rd(0x3104), rd(0x3106), 999, 0, 0
    for i = 0, 4 do local e = 0x31a0 + 0x40 * i
      if rd(e) ~= 0 then local x, y = rd(e + 4), rd(e + 6); local d = math.abs(x - px) + 2 * math.abs(y - py); if d < best then best, bx, by = d, x, y end end end
    local r = math.random(10)
    if best == 999 or r == 1 then press(dirs[math.random(4)], 1)
    elseif math.abs(by - py) > 28 and r <= 6 then press(by > py and "P1 Up" or "P1 Down", 1)
    else press(bx > px and "P1 Right" or "P1 Left", 1) end end
  press("P1 Button 1", fr % 14 < 4 and 1 or 0); press("P1 Button 2", fr % 90 < 4 and 1 or 0)
end
local function sample()
  fr = fr + 1
  if late then shot(string.format("%s_%s_%05d", tag, pce and "pce" or "arc", late)); late = nil end
  local main, sub = rd(0x2A02), rd(0x2A08)
  if main == 2 and sub == 1 and not forced then forced = true
    if stage + loop > 0 then wr(0x2A79, stage); wr(0x2A7A, loop); wr(0x2A7B, math.min(31, loop * 5 + stage + 2)) end end
  if forced and main == 1 then print("game over"); out:close(); if log then log:close() end; m:exit(); return end
  if main ~= 2 or sub ~= 4 then was = false; want = 0
    if not pce then for _, d in ipairs(dirs) do press(d, 0) end; press("P1 Button 1", 0); press("P1 Button 2", 0) end; return end
  local fc = rd(0x2A1F) * 256 + rd(0x2A20)
  if not was then was = true; round = round + 1; last = -1 end
  if fc == last then return end; last = fc; n = n + 1
  if log then log:write(string.format("%d %d %d\n", round, fc, rd(0x2A31))) end
  if cheat == 1 and rd(0x2AC8) == 0 then
    if rd(0x3101) > 0 then wr(0x3101, 0) end
    if rd(0x2A85) < 6 then wr(0x2A85, 0x10) end
    if rd(0x2A9A) == 0 and rd(0x2A87) > 6 then wr(0x2A87, 6) end end
  local t = {}; for a = 0x2800, 0x3FFF do t[#t + 1] = string.char(rd(a)) end
  out:write(string.char(round, fc >> 8, fc & 255), table.concat(t))
  if every > 0 and n % every == 0 then late = n end
  if n >= max then out:close(); if log then log:close() end; m:exit(); return end
  if pce then want = inp[round * 65536 + fc + 1] or 0 else think() end
end
local low = 0x1FF; local work = 0
if pce then stp = emu.add_machine_stop_notifier(function() local d = 0; for a = 0x2100, 0x21FF do if rd(a) ~= 0 then break end; d = d + 1 end
  print(string.format("LOST frames %d, unused stack bytes %d", rd(0x2000 + lbl.lost) + 256 * rd(0x2001 + lbl.lost), d)) end) end
local lf = 0
if pce then
  local a = 0x1F0000 + lbl.vbl_busy; sy = mem:install_write_tap(a, a, "s", function(o, d) if d == 0 and cpu.state["CURPC"].value > 0xE0F0 then sample() end end)
  for _, z in ipairs { lbl.pad_p1 or 0 } do z = z + 0x1F0000; zy = mem:install_write_tap(z, z, "p", function(o, d) if fr > 9 then return 255 - want end end) end
  local pad = 0x1F0000 + lbl.pad_system; local c = 0
  zs = mem:install_write_tap(pad, pad, "q", function(o, d) c = c + 1; if fr > 9 and rd(0x2A02) == 1 and c > 60 and d == 0xFF and not go then go = true; wr(0x2A21, 1); return 0xF7 end end)
else sy = emu.add_machine_frame_notifier(function() lf = lf + 1
    if lf > 700 and rd(0x2A02) == 1 then sys("Coin 1", lf % 200 < 10 and 1 or 0); sys("1 Player Start", (lf % 200 > 100 and lf % 200 < 110) and 1 or 0) elseif lf > 700 then sys("Coin 1", 0); sys("1 Player Start", 0) end
    sample() end) end
