-- every sound latch write of the main CPU (frame, number), PCs that request $80, fade variables of the sound CPU every 10 frames while fading
dofile("../analysis/evidence/enemies_b/log.lua")
local s2 = m.devices[":audiocpu"].spaces["program"]
local f0 = E("K_SFROM", 0); local run = {}
taps[#taps+1] = sp:install_write_tap(0x001c, 0x001c, "latch", function(o, d) if fr >= f0 then run[#run+1] = string.format("%02X", d) end end)
local lastf
hooks[#hooks+1] = function() if fr < f0 then return end
  local fa, fs, at, tm = s2:read_u8(0x602c), s2:read_u8(0x602d), s2:read_u8(0x602e), s2:read_u8(0x602f)
  local t = string.format("%d %d %02X", fa, fs, at)
  if #run > 0 or t ~= lastf then print(string.format("f%d latch %s | fade_active %d steps %d atten %02X timer %d tune %02X", fr, table.concat(run, " "), fa, fs, at, tm, s2:read_u8(0x6000+0x2b))); run = {}; lastf = t end end
local nq = 0; taps[#taps+1] = sp:install_read_tap(0xE676, 0xE676, "e676", function() if pc() == 0xE676 then nq = nq + 1 end end)
hooks[#hooks+1] = function() if nq > 0 then local d = rw(0x10bc or 0); print(string.format("f%d requests of $80 so far %d", fr, nq)) end; nq = 0 end
