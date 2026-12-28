-- Records what tools/sound_replay.c needs, from a reset of the sound CPU on -> K_OUT (default log/sndrec.txt). One event per line, in order:
-- I vv latch value taken by the IRQ | F timer FIRQ | S v ADPCM status read | W rr vv chip write of the main loop | T rr vv chip write of the FIRQ | A p vv ADPCM write
-- M hex.. RAM $0000-$010D between two rounds of the main loop, about every 0.5 s | interrupt and RAM lines end with the number of interrupt points (POINTS below, chip writes) the main loop has passed
-- K_CMDS="01:3,FE:0.5" sends these commands from a parked main CPU (hex:seconds); else K_AI=1 lets sync.lua play (its variables), else player.lua
local E = function(n, d) return tonumber(os.getenv(n) or "") or d end
local m = manager.machine; local cpu = m.devices[":soundcpu"]; local sp, st = cpu.spaces["program"], cpu.state; local pc = st["CURPC"]
local POINTS = { 0x8014, 0x8058, 0x8085, 0x8087, 0x82E5, 0x8311, 0x8319, 0x8332, 0x833C, 0x8345, 0x834D, 0x83A3, 0x83CB, 0x842B, 0x8431, 0x8437, 0x8441, 0x8445, 0x844B,
  0x844F, 0x8451, 0x859C, 0x85B1, 0x85B7, 0x85BA, 0x88E7, 0x88ED, 0x895F, 0x8963 }
local f = io.open(os.getenv("K_OUT") or "log/sndrec.txt", "w"); local on, n, reg, fq = false, 0, 0, 0
rt = {}; local function tap(a, g) rt[#rt + 1] = sp:install_read_tap(a, a, "r" .. a, function(o, d) if pc.value == a then g() end end) end
tap(0x8000, function() on = true; n = 0 end)
for _, a in ipairs(POINTS) do tap(a, function() n = n + 1 end) end
tap(0x8885, function() if not on then return end; fq = fq + 1; f:write("F ", n, "\n") end)
tap(0x8012, function() if not on then return end
  if fq >= 500 then fq = 0; local t = {}; for i = 0, 0x10d do t[#t + 1] = string.format("%02X", sp:read_u8(i)) end; f:write("M ", table.concat(t), " ", n, "\n") end end)
rt[#rt + 1] = sp:install_read_tap(0x1000, 0x1000, "l", function(o, d) if on and pc.value == 0x880D then f:write(string.format("I %02X %d\n", d, n)) end end)
rt[#rt + 1] = sp:install_read_tap(0x1800, 0x1800, "s", function(o, d) if on and pc.value == 0x88F8 then f:write(string.format("S %X\n", d)) end end)
rt[#rt + 1] = sp:install_write_tap(0x2800, 0x2801, "y", function(o, d) if not on then return end
  local irq = pc.value >= 0x8885 and pc.value <= 0x8894
  if o == 0x2800 then reg = d; if not irq then n = n + 1 end else f:write(string.format("%s %02X %02X\n", irq and "T" or "W", reg, d)) end end)
rt[#rt + 1] = sp:install_write_tap(0x3800, 0x3807, "a", function(o, d) if on then n = n + 1; f:write(string.format("A %d %02X\n", o & 7, d)) end end)
rs = emu.add_machine_stop_notifier(function() f:close() end)
local list = os.getenv("K_CMDS")
if list then
  local main = m.devices[":maincpu"]; local ms = main.spaces["program"]; local cmds, i, nxt, fr = {}, 1, 3, 0
  for c, t in list:gmatch("(%x+):([%d.]+)") do cmds[#cmds + 1] = { tonumber(c, 16), tonumber(t) } end
  rn = emu.add_machine_frame_notifier(function() fr = fr + 1; local now = m.time:as_double()
    if fr >= 120 then ms:write_u8(0xf00, 0x20); ms:write_u8(0xf01, 0xfe); main.state["CC"].value = 0x50; main.state["PC"].value = 0xf00 end
    while now >= nxt do if i > #cmds then m:exit(); return end
      ms:write_u8(0x380e, cmds[i][1]); nxt = nxt + cmds[i][2]; i = i + 1; if cmds[i - 1][2] > 0 then break end end end)
elseif E("K_AI", 0) == 1 then dofile("../tools/mame/sync.lua")
else local fr = 0; dofile("../tools/mame/player.lua"); rn = emu.add_machine_frame_notifier(function() fr = fr + 1; player(fr, m) end) end
