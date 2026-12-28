-- like play.lua, plus the bytes sent to the two sound chips: runtime/snd_<TAG>_<arc|pce>.txt, one line per driver tick
dofile(os.getenv("K_ROOT") .. "/tools/mame/play.lua")
local m = manager.machine; local cpu = m.devices[":maincpu"]; local mem = cpu.spaces["program"]; local pce = m.system.name == "pce"
local f = io.open("snd_" .. os.getenv("K_TAG") .. (pce and "_pce" or "_arc") .. ".txt", "w"); local line; st = {}
local function tick(c) if line and #line > 1 then f:write(table.concat(line, " "), "\n") end; line = { c } end
if pce then
  local lbl = {}; for l in io.lines((os.getenv("K_BUILD") or os.getenv("K_ROOT") .. "/pce/build") .. "/shaolin.lbl") do local a, s = l:match("^al (%x+) %.(%S+)$"); if a then lbl[s] = tonumber(a, 16) end end
  local b, c = 0x1F0000 + lbl.snd_busy, 0x1F0000 - 0x2000 + lbl.sn_chip
  st[1] = mem:install_write_tap(b, b, "b", function(o, d) if d == 1 then tick(mem:read_u8(0x1F0831) ~= 0 and string.format("c%02X", mem:read_u8(0x1F0830)) or "-") end end)
  st[2] = mem:install_write_tap(c, c, "c", function(o, d) if line then line[#line + 1] = string.format("%d%02X", d == 4 and 1 or 2, cpu.state["A"].value) end end)
else
  st[1] = mem:install_read_tap(0xa75c, 0xa75c, "nmi", function(o, d) if cpu.state["CURPC"].value == 0xa75c then tick(mem:read_u8(0x2831) ~= 0 and string.format("c%02X", mem:read_u8(0x2830)) or "-") end end)
  for chip, a in ipairs { 0x800, 0x1000 } do st[#st + 1] = mem:install_write_tap(a, a, "l", function(o, d) if line then line[#line + 1] = string.format("%d%02X", chip, d) end end) end
end
sts = emu.add_machine_stop_notifier(function() f:close() end)
